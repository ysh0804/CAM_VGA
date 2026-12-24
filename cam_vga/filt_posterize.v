`timescale 1ns / 1ps
`default_nettype none

// Posterize: keep only the top 2 bits of each colour, so there are just 4 shades.
// The bits are repeated so that white stays full white.

module filt_posterize
    (   input  wire        i_clk,
        input  wire [11:0] i_rgb,
        output reg  [11:0] o_rgb
    );
    reg [11:0] r_in;
    always @(posedge i_clk) begin
        r_in  <= i_rgb;
        o_rgb <= { {2{r_in[11:10]}}, {2{r_in[7:6]}}, {2{r_in[3:2]}} };
    end
endmodule
