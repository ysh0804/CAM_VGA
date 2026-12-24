`timescale 1ns / 1ps
`default_nettype none

// Sobel edges: how much does brightness change left-to-right (gx)
// and top-to-bottom (gy)? A big change means there is an edge.

module filt_sobel
    (   input  wire       i_clk,
        input  wire [3:0] p00, p01, p02,
        input  wire [3:0] p10, p11, p12,
        input  wire [3:0] p20, p21, p22,
        output reg  [3:0] o_pix
    );
    wire signed [8:0] a = {5'd0,p00}, b = {5'd0,p01}, c = {5'd0,p02},
                      d = {5'd0,p10},                 f = {5'd0,p12},
                      g = {5'd0,p20}, h = {5'd0,p21}, k = {5'd0,p22};
    reg signed [8:0] r_gx, r_gy;
    // adding the sizes is a cheap stand-in for the square root formula
    wire [9:0] w_ax = (r_gx < 0) ? -r_gx : r_gx;
    wire [9:0] w_ay = (r_gy < 0) ? -r_gy : r_gy;
    wire [9:0] w_mag = w_ax + w_ay;
    always @(posedge i_clk) begin
        r_gx  <= (c + (f <<< 1) + k) - (a + (d <<< 1) + g);
        r_gy  <= (g + (h <<< 1) + k) - (a + (b <<< 1) + c);
        o_pix <= (w_mag > 10'd15) ? 4'd15 : w_mag[3:0];
    end
endmodule
