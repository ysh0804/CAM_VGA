`timescale 1ns / 1ps
`default_nettype none

// Puts three numbers in order. The median filter is built out of these.

module sort3
    (   input  wire [3:0] a, b, c,
        output wire [3:0] lo, mid, hi
    );
    wire [3:0] s0 = (a < b) ? a : b;
    wire [3:0] s1 = (a < b) ? b : a;
    wire [3:0] s2 = (s1 < c) ? s1 : c;
    assign hi  = (s1 < c) ? c  : s1;
    assign lo  = (s0 < s2) ? s0 : s2;
    assign mid = (s0 < s2) ? s2 : s0;
endmodule
