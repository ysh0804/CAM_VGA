`timescale 1ns / 1ps
`default_nettype none

// Gaussian blur: like the box blur, but the middle counts more.
//     1 2 1
//     2 4 2    then divide by 16
//     1 2 1
// Every weight is a power of two, so shifting is enough.

module filt_gaussian
    (   input  wire       i_clk,
        input  wire [3:0] p00, p01, p02,
        input  wire [3:0] p10, p11, p12,
        input  wire [3:0] p20, p21, p22,
        output reg  [3:0] o_pix
    );
    reg [8:0] r_sum;
    always @(posedge i_clk) begin
        r_sum <= {5'd0,p00} + p02 + p20 + p22
               + (({5'd0,p01} + p10 + p12 + p21) << 1)
               + ({5'd0,p11} << 2)
               + 9'd8;
        o_pix <= r_sum[7:4];
    end
endmodule
