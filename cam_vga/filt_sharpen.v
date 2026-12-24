`timescale 1ns / 1ps
`default_nettype none

// Sharpen: push the centre away from its neighbours.
//      0 -1  0
//     -1  5 -1
//      0 -1  0

module filt_sharpen
    (   input  wire       i_clk,
        input  wire [3:0] p00, p01, p02,
        input  wire [3:0] p10, p11, p12,
        input  wire [3:0] p20, p21, p22,
        output reg  [3:0] o_pix
    );
    wire signed [8:0] c = {5'd0,p11}, n = {5'd0,p01}, s = {5'd0,p21}, w = {5'd0,p10}, e = {5'd0,p12};
    // this can go below 0 or above 15, so compute signed and clamp
    reg signed [8:0] r_v;
    always @(posedge i_clk) begin
        r_v   <= (c <<< 2) + c - n - s - w - e;
        o_pix <= (r_v < 0) ? 4'd0 : (r_v > 15) ? 4'd15 : r_v[3:0];
    end
endmodule
