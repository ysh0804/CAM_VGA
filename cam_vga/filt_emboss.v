`timescale 1ns / 1ps
`default_nettype none

// Emboss: subtract the top-left side from the bottom-right side and add gray.
// Flat areas turn gray and edges look raised.

module filt_emboss
    (   input  wire       i_clk,
        input  wire [3:0] p00, p01, p02,
        input  wire [3:0] p10, p11, p12,
        input  wire [3:0] p20, p21, p22,
        output reg  [3:0] o_pix
    );
    wire signed [8:0] a = {5'd0,p00}, b = {5'd0,p01}, d = {5'd0,p10},
                      f = {5'd0,p12}, h = {5'd0,p21}, k = {5'd0,p22};
    reg signed [8:0] r_v;
    always @(posedge i_clk) begin
        r_v   <= 9'sd8 + (k <<< 1) - (a <<< 1) + f + h - b - d;
        o_pix <= (r_v < 0) ? 4'd0 : (r_v > 15) ? 4'd15 : r_v[3:0];
    end
endmodule
