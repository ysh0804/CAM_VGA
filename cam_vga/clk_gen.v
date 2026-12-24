`timescale 1ns / 1ps
`default_nettype none

/*
 *  100 MHz -> 25 MHz for VGA pixel clock and camera XCLK.
 *  Uses an MMCM primitive directly, so no Clocking Wizard IP is needed.
 *  XCLK is forwarded through an ODDR (clean clock-to-pin path).
 */
module clk_gen
    (   input  wire i_clk100,
        output wire o_clk25,
        output wire o_xclk,
        output wire o_locked
    );

    wire w_clkfb, w_clkfb_b, w_clk25_u;

    MMCME2_BASE #(
        .BANDWIDTH       ("OPTIMIZED"),
        .CLKIN1_PERIOD   (10.0),
        .DIVCLK_DIVIDE   (1),
        .CLKFBOUT_MULT_F (8.0),      // VCO = 100 MHz * 8 = 800 MHz
        .CLKOUT0_DIVIDE_F(32.0),     // 800 / 32 = 25 MHz
        .STARTUP_WAIT    ("FALSE")
    ) u_mmcm (
        .CLKIN1  (i_clk100),
        .CLKFBIN (w_clkfb_b),
        .CLKFBOUT(w_clkfb),
        .CLKOUT0 (w_clk25_u),
        .LOCKED  (o_locked),
        .PWRDWN  (1'b0),
        .RST     (1'b0)
    );

    BUFG u_bufg_fb (.I(w_clkfb),   .O(w_clkfb_b));
    BUFG u_bufg_25 (.I(w_clk25_u), .O(o_clk25));

    ODDR #(.DDR_CLK_EDGE("SAME_EDGE"), .INIT(1'b0), .SRTYPE("SYNC")) u_xclk (
        .Q(o_xclk), .C(o_clk25), .CE(1'b1), .D1(1'b1), .D2(1'b0), .R(1'b0), .S(1'b0));

endmodule
