`timescale 1ns / 1ps
`default_nettype none

// All the filters live side by side here and work at the same time.
// The switches just choose whose answer we show.
// Each filter takes 2 clocks, so switching never moves the picture.

module filter_engine
    (   input  wire         i_clk,
        input  wire [9:0]   i_x,
        input  wire         i_top, i_bottom, i_left, i_right,
        input  wire [11:0]  i_pix,
        input  wire [3:0]   i_mode,
        output wire [11:0]  o_orig,
        output reg  [11:0]  o_pix
    );

    // work out brightness once and store it with the colour
    wire [3:0] w_luma;
    rgb2gray to_gray (.i_rgb(i_pix), .o_y(w_luma));

    wire [15:0] p00, p01, p02, p10, p11, p12, p20, p21, p22;
    // the pixel and its 8 neighbours
    window3x3 #(.WIDTH(16)) window
    (   .i_clk(i_clk), .i_x(i_x), .i_data({w_luma, i_pix}),
        .i_top(i_top), .i_bottom(i_bottom), .i_left(i_left), .i_right(i_right),
        .p00(p00), .p01(p01), .p02(p02), .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22) );

    wire [11:0] w_centre = p11[11:0];

    // hold the untouched pixel for 2 clocks too
    reg [11:0] r_orig1, r_orig2;
    always @(posedge i_clk) begin
        r_orig1 <= w_centre;
        r_orig2 <= r_orig1;
    end
    assign o_orig = r_orig2;

    // filters that only need one pixel
    wire [11:0] w_gray, w_neg, w_sepia, w_thr, w_post;
    filt_grayscale u_gray  (.i_clk(i_clk), .i_rgb(w_centre), .o_rgb(w_gray));
    filt_negative  u_neg   (.i_clk(i_clk), .i_rgb(w_centre), .o_rgb(w_neg));
    filt_sepia     u_sepia (.i_clk(i_clk), .i_rgb(w_centre), .o_rgb(w_sepia));
    filt_threshold u_thr   (.i_clk(i_clk), .i_rgb(w_centre), .o_rgb(w_thr));
    filt_posterize u_post  (.i_clk(i_clk), .i_rgb(w_centre), .o_rgb(w_post));

    // these need neighbours, one copy each for red, green and blue
    wire [11:0] w_box;
    filt_box_blur u_box_blur_r
    (   .i_clk(i_clk), .o_pix(w_box[11:8]),
        .p00(p00[11:8]), .p01(p01[11:8]), .p02(p02[11:8]),
        .p10(p10[11:8]), .p11(p11[11:8]), .p12(p12[11:8]),
        .p20(p20[11:8]), .p21(p21[11:8]), .p22(p22[11:8]) );
    filt_box_blur u_box_blur_g
    (   .i_clk(i_clk), .o_pix(w_box[7:4]),
        .p00(p00[7:4]), .p01(p01[7:4]), .p02(p02[7:4]),
        .p10(p10[7:4]), .p11(p11[7:4]), .p12(p12[7:4]),
        .p20(p20[7:4]), .p21(p21[7:4]), .p22(p22[7:4]) );
    filt_box_blur u_box_blur_b
    (   .i_clk(i_clk), .o_pix(w_box[3:0]),
        .p00(p00[3:0]), .p01(p01[3:0]), .p02(p02[3:0]),
        .p10(p10[3:0]), .p11(p11[3:0]), .p12(p12[3:0]),
        .p20(p20[3:0]), .p21(p21[3:0]), .p22(p22[3:0]) );

    wire [11:0] w_gauss;
    filt_gaussian u_gaussian_r
    (   .i_clk(i_clk), .o_pix(w_gauss[11:8]),
        .p00(p00[11:8]), .p01(p01[11:8]), .p02(p02[11:8]),
        .p10(p10[11:8]), .p11(p11[11:8]), .p12(p12[11:8]),
        .p20(p20[11:8]), .p21(p21[11:8]), .p22(p22[11:8]) );
    filt_gaussian u_gaussian_g
    (   .i_clk(i_clk), .o_pix(w_gauss[7:4]),
        .p00(p00[7:4]), .p01(p01[7:4]), .p02(p02[7:4]),
        .p10(p10[7:4]), .p11(p11[7:4]), .p12(p12[7:4]),
        .p20(p20[7:4]), .p21(p21[7:4]), .p22(p22[7:4]) );
    filt_gaussian u_gaussian_b
    (   .i_clk(i_clk), .o_pix(w_gauss[3:0]),
        .p00(p00[3:0]), .p01(p01[3:0]), .p02(p02[3:0]),
        .p10(p10[3:0]), .p11(p11[3:0]), .p12(p12[3:0]),
        .p20(p20[3:0]), .p21(p21[3:0]), .p22(p22[3:0]) );

    wire [11:0] w_sharp;
    filt_sharpen u_sharpen_r
    (   .i_clk(i_clk), .o_pix(w_sharp[11:8]),
        .p00(p00[11:8]), .p01(p01[11:8]), .p02(p02[11:8]),
        .p10(p10[11:8]), .p11(p11[11:8]), .p12(p12[11:8]),
        .p20(p20[11:8]), .p21(p21[11:8]), .p22(p22[11:8]) );
    filt_sharpen u_sharpen_g
    (   .i_clk(i_clk), .o_pix(w_sharp[7:4]),
        .p00(p00[7:4]), .p01(p01[7:4]), .p02(p02[7:4]),
        .p10(p10[7:4]), .p11(p11[7:4]), .p12(p12[7:4]),
        .p20(p20[7:4]), .p21(p21[7:4]), .p22(p22[7:4]) );
    filt_sharpen u_sharpen_b
    (   .i_clk(i_clk), .o_pix(w_sharp[3:0]),
        .p00(p00[3:0]), .p01(p01[3:0]), .p02(p02[3:0]),
        .p10(p10[3:0]), .p11(p11[3:0]), .p12(p12[3:0]),
        .p20(p20[3:0]), .p21(p21[3:0]), .p22(p22[3:0]) );

    // median cleans noise; the edge filters only look at brightness
    wire [11:0] w_med;
    filt_median u_median_r
    (   .i_clk(i_clk), .o_pix(w_med[11:8]),
        .p00(p00[11:8]), .p01(p01[11:8]), .p02(p02[11:8]),
        .p10(p10[11:8]), .p11(p11[11:8]), .p12(p12[11:8]),
        .p20(p20[11:8]), .p21(p21[11:8]), .p22(p22[11:8]) );
    filt_median u_median_g
    (   .i_clk(i_clk), .o_pix(w_med[7:4]),
        .p00(p00[7:4]), .p01(p01[7:4]), .p02(p02[7:4]),
        .p10(p10[7:4]), .p11(p11[7:4]), .p12(p12[7:4]),
        .p20(p20[7:4]), .p21(p21[7:4]), .p22(p22[7:4]) );
    filt_median u_median_b
    (   .i_clk(i_clk), .o_pix(w_med[3:0]),
        .p00(p00[3:0]), .p01(p01[3:0]), .p02(p02[3:0]),
        .p10(p10[3:0]), .p11(p11[3:0]), .p12(p12[3:0]),
        .p20(p20[3:0]), .p21(p21[3:0]), .p22(p22[3:0]) );

    wire [3:0] w_sobel;
    filt_sobel u_sobel
    (   .i_clk(i_clk), .o_pix(w_sobel),
        .p00(p00[15:12]), .p01(p01[15:12]), .p02(p02[15:12]),
        .p10(p10[15:12]), .p11(p11[15:12]), .p12(p12[15:12]),
        .p20(p20[15:12]), .p21(p21[15:12]), .p22(p22[15:12]) );

    wire [3:0] w_lap;
    filt_laplacian u_laplacian
    (   .i_clk(i_clk), .o_pix(w_lap),
        .p00(p00[15:12]), .p01(p01[15:12]), .p02(p02[15:12]),
        .p10(p10[15:12]), .p11(p11[15:12]), .p12(p12[15:12]),
        .p20(p20[15:12]), .p21(p21[15:12]), .p22(p22[15:12]) );

    wire [3:0] w_emb;
    filt_emboss u_emboss
    (   .i_clk(i_clk), .o_pix(w_emb),
        .p00(p00[15:12]), .p01(p01[15:12]), .p02(p02[15:12]),
        .p10(p10[15:12]), .p11(p11[15:12]), .p12(p12[15:12]),
        .p20(p20[15:12]), .p21(p21[15:12]), .p22(p22[15:12]) );

    // cartoon reuses the blur and the edges from above
    wire [11:0] w_toon;
    filt_cartoon u_cartoon (.i_smooth(w_gauss), .i_edge(w_sobel), .o_rgb(w_toon));

    // pick one
    always @(*)
        case (i_mode)
            4'd1 :  o_pix = w_gray;
            4'd2 :  o_pix = w_neg;
            4'd3 :  o_pix = w_sepia;
            4'd4 :  o_pix = w_thr;
            4'd5 :  o_pix = w_post;
            4'd8 :  o_pix = w_box;
            4'd9 :  o_pix = w_gauss;
            4'd10:  o_pix = w_med;
            4'd11:  o_pix = w_sharp;
            4'd12:  o_pix = {3{w_sobel}};
            4'd13:  o_pix = {3{w_lap}};
            4'd14:  o_pix = {3{w_emb}};
            4'd15:  o_pix = w_toon;
            default: o_pix = o_orig;
        endcase

endmodule
