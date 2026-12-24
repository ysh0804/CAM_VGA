`timescale 1ns / 1ps
`default_nettype none

// Colour to brightness. Our eyes notice green the most and blue the least,
// so the weights are roughly 30% red, 59% green, 11% blue (out of 256).

module rgb2gray
    (   input  wire [11:0] i_rgb,
        output wire [3:0]  o_y
    );
    wire [11:0] w_sum = i_rgb[11:8] * 8'd77 + i_rgb[7:4] * 8'd150 + i_rgb[3:0] * 8'd29;
    assign o_y = w_sum[11:8];
endmodule
