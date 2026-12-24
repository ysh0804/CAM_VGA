`timescale 1ns / 1ps
`default_nettype none

// Grayscale: put the brightness on red, green and blue.

module filt_grayscale
    (   input  wire        i_clk,
        input  wire [11:0] i_rgb,
        output reg  [11:0] o_rgb
    );
    wire [3:0] w_y;
    rgb2gray conv (.i_rgb(i_rgb), .o_y(w_y));

    reg [3:0] r_y;
    always @(posedge i_clk) begin
        r_y   <= w_y;
        o_rgb <= {3{r_y}};
    end
endmodule
