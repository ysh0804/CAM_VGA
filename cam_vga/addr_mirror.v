`timescale 1ns / 1ps
`default_nettype none

// Mirror: read every line backwards.

module addr_mirror
    (   input  wire [9:0] i_x,
        output wire [9:0] o_x
    );
    assign o_x = 10'd639 - i_x;
endmodule
