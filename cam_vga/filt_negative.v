`timescale 1ns / 1ps
`default_nettype none

// Negative: 15 - value. With 4 bits that is just flipping them.

module filt_negative
    (   input  wire        i_clk,
        input  wire [11:0] i_rgb,
        output reg  [11:0] o_rgb
    );
    reg [11:0] r_in;
    always @(posedge i_clk) begin
        r_in  <= i_rgb;
        o_rgb <= ~r_in;
    end
endmodule
