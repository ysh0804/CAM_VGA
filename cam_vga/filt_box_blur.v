`timescale 1ns / 1ps
`default_nettype none

// Box blur: average of the 9 pixels.
// Dividing is expensive in hardware; times 57 then divide by 512 gives the same answer.

module filt_box_blur
    (   input  wire       i_clk,
        input  wire [3:0] p00, p01, p02,
        input  wire [3:0] p10, p11, p12,
        input  wire [3:0] p20, p21, p22,
        output reg  [3:0] o_pix
    );
    reg [7:0] r_sum;
    wire [13:0] w_scaled = r_sum * 6'd57;
    always @(posedge i_clk) begin
        r_sum <= {4'd0,p00} + p01 + p02 + p10 + p11 + p12 + p20 + p21 + p22;
        o_pix <= w_scaled[12:9];
    end
endmodule
