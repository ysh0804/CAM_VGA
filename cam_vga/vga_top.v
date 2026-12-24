`timescale 1ns / 1ps
`default_nettype none

// Reads the picture out of memory, runs the filter and drives the VGA pins.
//
// Data takes a few clocks to get through memory and the filters, so we ask for
// each pixel a little before the screen needs it. That way nothing looks shifted.

module vga_top
    (   input  wire         i_clk25m,
        input  wire         i_rstn_clk25m,
        input  wire [3:0]   i_filter,
        input  wire         i_split,

        output wire [9:0]   o_VGA_x,
        output wire [9:0]   o_VGA_y,
        output reg          o_VGA_vsync,
        output reg          o_VGA_hsync,
        output wire         o_VGA_video,
        output reg  [3:0]   o_VGA_red,
        output reg  [3:0]   o_VGA_green,
        output reg  [3:0]   o_VGA_blue,

        input  wire [11:0]  i_pix_data,
        output reg  [18:0]  o_pix_addr
    );

    // how many pixels early we read
    localparam [9:0] LEAD = 10'd6;

    wire [9:0] x, y;
    wire       w_hsync, w_vsync;

    // screen position counters and sync pulses
    vga_driver
    #(  .hDisp(640), .hFp(16), .hPulse(96), .hBp(48),
        .vDisp(480), .vFp(10), .vPulse(2),  .vBp(33)    )
    vga_timing_signals
    (   .i_clk(i_clk25m), .i_rstn(i_rstn_clk25m),
        .o_x_counter(x), .o_y_counter(y),
        .o_video(o_VGA_video), .o_vsync(w_vsync), .o_hsync(w_hsync) );

    assign o_VGA_x = x;
    assign o_VGA_y = y;

    wire [3:0] r_mode;
    wire       r_split;
    // only take new switch values between frames, so no half-and-half picture
    switch_sync #(.WIDTH(5)) switches
    (   .i_clk(i_clk25m), .i_rstn(i_rstn_clk25m),
        .i_update(x == 10'd0 && y == 10'd490),
        .i_sw({i_split, i_filter}), .o_sw({r_split, r_mode}) );

    // the position we are fetching, which runs ahead of the screen
    wire [10:0] x_sum  = x + LEAD;
    wire        x_wrap = (x_sum >= 11'd800);
    wire [9:0]  fx     = x_wrap ? x_sum - 11'd800 : x_sum;
    wire [10:0] y_sum  = y + x_wrap + 10'd1;
    wire [9:0]  fy     = (y_sum >= 11'd525) ? y_sum - 11'd525 : y_sum;

    wire [9:0] mir_x, pix_x, pix_y;
    // mirror and pixelate just read a different pixel
    addr_mirror   u_mirror   (.i_x(fx), .o_x(mir_x));
    addr_pixelate u_pixelate (.i_x(fx), .i_y(fy), .o_x(pix_x), .o_y(pix_y));

    wire apply = !r_split || (fx >= 10'd320);
    reg [9:0] rx, ry;
    always @(*) begin
        rx = fx;
        ry = fy;
        if (apply && r_mode == 4'd6) begin rx = pix_x; ry = pix_y; end
        if (apply && r_mode == 4'd7) rx = mir_x;
    end

    // y * 640 is the same as y*512 + y*128, so no multiplier needed
    wire        in_frame = (fx < 10'd640) && (fy < 10'd480);
    wire [18:0] addr     = {ry, 9'd0} + {ry, 7'd0} + rx;

    always @(posedge i_clk25m)
        o_pix_addr <= in_frame ? addr : 19'd0;

    wire [11:0] w_orig, w_filt;

    // delay the column by 2 so it lines up with the pixel coming out of memory
    reg [9:0] r_x1, r_x2;
    always @(posedge i_clk25m) begin
        r_x1 <= fx;
        r_x2 <= r_x1;
    end

    // column in the middle of the 3x3 window, used to spot the left and right edges
    wire [9:0] w_centre_x = (x >= 10'd798) ? x - 10'd798 : x + 10'd2;

    filter_engine filters
    (   .i_clk(i_clk25m), .i_x(r_x2), .i_pix(i_pix_data),
        .i_top(y_sum == 11'd1 || y_sum == 11'd526),
        .i_bottom(fy == 10'd480),
        .i_left(w_centre_x == 10'd0),
        .i_right(w_centre_x == 10'd639),
        .i_mode(r_mode), .o_orig(w_orig), .o_pix(w_filt) );

    wire w_box, w_ink;
    // filter name in the top-left corner
    osd_label label (.i_x(x), .i_y(y), .i_mode(r_mode), .o_box(w_box), .o_ink(w_ink));

    // decide what finally goes to the screen
    reg [11:0] w_rgb;
    always @(*) begin
        w_rgb = w_filt;
        if (r_split && x < 10'd320) w_rgb = w_orig;
        if (r_split && (x == 10'd319 || x == 10'd320)) w_rgb = 12'hFFF;
        if (w_box) w_rgb = w_ink ? 12'hFF0 : 12'h000;
        if (!o_VGA_video) w_rgb = 12'h000;
    end

    // register colour and sync together so they stay lined up
    always @(posedge i_clk25m) begin
        {o_VGA_red, o_VGA_green, o_VGA_blue} <= w_rgb;
        o_VGA_hsync <= w_hsync;
        o_VGA_vsync <= w_vsync;
    end

endmodule
