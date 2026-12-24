`timescale 1ns / 1ps
`default_nettype none

// Cartoon: smooth flat colours with black outlines.
// Reuses the gaussian blur and the sobel edges, so it costs very little extra.

module filt_cartoon
    (   input  wire [11:0] i_smooth,
        input  wire [3:0]  i_edge,
        output wire [11:0] o_rgb
    );
    wire [11:0] w_flat = { {2{i_smooth[11:10]}}, {2{i_smooth[7:6]}}, {2{i_smooth[3:2]}} };
    assign o_rgb = (i_edge > 4'd10) ? 12'h000 : w_flat;
endmodule
