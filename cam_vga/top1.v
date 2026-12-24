`timescale 1ns / 1ps
`default_nettype none

// Camera -> frame buffer -> filters -> VGA, on the Nexys A7-100T.
//
// The frame buffer always holds the plain camera picture. Filters are applied
// only while reading it out, so flipping a switch changes the screen right away
// and the camera never has to be set up again.
//
// SW3..SW0  pick the filter (0 to 15)
// SW15      split screen: original on the left, filtered on the right
// BTNC      reset (this also sets up the camera again)

module top1
    #(  parameter AUTO_START = 1,
        parameter AUTO_DELAY = 5_000_000
    )
    (   input  wire        i_top_clk,
        input  wire        i_top_rst,
        input  wire        i_top_cam_start,
        input  wire [3:0]  i_top_filter,
        input  wire        i_top_split,
        output wire        o_top_cam_done,
        output wire [1:0]  o_top_dbg,

        input  wire        i_top_pclk,
        input  wire [7:0]  i_top_pix_byte,
        input  wire        i_top_pix_vsync,
        input  wire        i_top_pix_href,
        output wire        o_top_reset,
        output wire        o_top_pwdn,
        output wire        o_top_xclk,
        inout  wire        o_top_siod,
        output wire        o_top_sioc,

        output wire [3:0]  o_top_vga_red,
        output wire [3:0]  o_top_vga_green,
        output wire [3:0]  o_top_vga_blue,
        output wire        o_top_vga_vsync,
        output wire        o_top_vga_hsync
    );

    wire w_clk25m, w_locked, w_pclk;

    // make the 25 MHz clocks for VGA and the camera
    clk_gen clock_gen
    (   .i_clk100(i_top_clk  ),
        .o_clk25(w_clk25m    ),
        .o_xclk(o_top_xclk   ),
        .o_locked(w_locked   )
    );

    // the camera sends its own clock, put it on a clock buffer
    BUFG bufg_pclk (.I(i_top_pclk), .O(w_pclk));

    // Reset. It kicks in immediately, but is released in step with each clock.
    wire w_rst_btn_db;
    debouncer #(.DELAY(240_000)) top_btn_db
    (   .i_clk(i_top_clk        ),
        .i_btn_in(~i_top_rst    ),
        .o_btn_db(w_rst_btn_db  )
    );

    wire w_rstn_async = w_rst_btn_db & w_locked;

    reg r1_rstn_top_clk, r2_rstn_top_clk;
    reg r1_rstn_pclk,    r2_rstn_pclk;
    reg r1_rstn_clk25m,  r2_rstn_clk25m;

    always @(posedge i_top_clk or negedge w_rstn_async)
        if (!w_rstn_async) {r2_rstn_top_clk, r1_rstn_top_clk} <= 2'b00;
        else               {r2_rstn_top_clk, r1_rstn_top_clk} <= {r1_rstn_top_clk, 1'b1};

    always @(posedge w_clk25m or negedge w_rstn_async)
        if (!w_rstn_async) {r2_rstn_clk25m, r1_rstn_clk25m} <= 2'b00;
        else               {r2_rstn_clk25m, r1_rstn_clk25m} <= {r1_rstn_clk25m, 1'b1};

    always @(posedge w_pclk or negedge w_rstn_async)
        if (!w_rstn_async) {r2_rstn_pclk, r1_rstn_pclk} <= 2'b00;
        else               {r2_rstn_pclk, r1_rstn_pclk} <= {r1_rstn_pclk, 1'b1};

    // wait about 50 ms after power-up, then configure the camera by itself
    reg [22:0] r_auto_cnt;
    reg        r_auto_start;
    always @(posedge i_top_clk)
        if (!r2_rstn_top_clk) begin
            r_auto_cnt   <= 0;
            r_auto_start <= 1'b0;
        end
        else if (!r_auto_start) begin
            r_auto_cnt <= r_auto_cnt + 1'b1;
            if (r_auto_cnt == AUTO_DELAY) r_auto_start <= 1'b1;
        end

    wire w_cam_start = i_top_cam_start | ((AUTO_START != 0) & r_auto_start);

    wire [11:0] w_pix_data;
    wire [18:0] w_pix_waddr;
    wire        w_pix_wr;

    cam_top
    #(  .CAM_CONFIG_CLK(100_000_000)    )
    OV7670_cam
    (   .i_clk(i_top_clk                ),
        .i_rstn_clk(r2_rstn_top_clk     ),
        .i_rstn_pclk(r2_rstn_pclk       ),

        .i_cam_start(w_cam_start        ),
        .o_cam_done(o_top_cam_done      ),

        .i_pclk(w_pclk                  ),
        .i_pix_byte(i_top_pix_byte      ),
        .i_vsync(i_top_pix_vsync        ),
        .i_href(i_top_pix_href          ),
        .o_reset(o_top_reset            ),
        .o_pwdn(o_top_pwdn              ),
        .o_siod(o_top_siod              ),
        .o_sioc(o_top_sioc              ),

        .o_pix_wr(w_pix_wr              ),
        .o_pix_data(w_pix_data          ),
        .o_pix_addr(w_pix_waddr         )
    );

    wire [18:0] w_pix_raddr;
    wire [11:0] w_bram_rdata;

    // one full frame: camera writes on its clock, VGA reads on 25 MHz
    mem_bram
    #(  .WIDTH(12            ),
        .DEPTH(640*480       )  )
    pixel_memory
    (   .i_wclk(w_pclk       ),
        .i_wr(w_pix_wr       ),
        .i_wr_addr(w_pix_waddr),
        .i_bram_en(1'b1      ),
        .i_bram_data(w_pix_data),

        .i_rclk(w_clk25m     ),
        .i_rd(1'b1           ),
        .i_rd_addr(w_pix_raddr),
        .o_bram_data(w_bram_rdata)
    );

    vga_top display_interface
    (   .i_clk25m(w_clk25m              ),
        .i_rstn_clk25m(r2_rstn_clk25m   ),
        .i_filter(i_top_filter          ),
        .i_split(i_top_split            ),

        .o_VGA_x(                       ),
        .o_VGA_y(                       ),
        .o_VGA_vsync(o_top_vga_vsync    ),
        .o_VGA_hsync(o_top_vga_hsync    ),
        .o_VGA_video(                   ),

        .o_VGA_red(o_top_vga_red        ),
        .o_VGA_green(o_top_vga_green    ),
        .o_VGA_blue(o_top_vga_blue      ),

        .i_pix_data(w_bram_rdata        ),
        .o_pix_addr(w_pix_raddr         )
    );

    // two blinking LEDs, handy to see whether the camera is alive
    reg [23:0] r_pclk_cnt = 0;
    reg        r1_vs = 0, r2_vs = 0, r_frame_tog = 0;
    always @(posedge w_pclk) begin
        r_pclk_cnt <= r_pclk_cnt + 1'b1;
        {r2_vs, r1_vs} <= {r1_vs, i_top_pix_vsync};
        if (!r1_vs && r2_vs) r_frame_tog <= ~r_frame_tog;
    end
    assign o_top_dbg = {r_frame_tog, r_pclk_cnt[23]};

endmodule
