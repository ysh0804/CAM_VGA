`timescale 1ns / 1ps
`default_nettype none

// Pixelate: every pixel in an 8x8 block copies one pixel near its middle.

module addr_pixelate
    (   input  wire [9:0] i_x, i_y,
        output wire [9:0] o_x, o_y
    );
    assign o_x = {i_x[9:3], 3'd4};
    assign o_y = {i_y[9:3], 3'd4};
endmodule
