`timescale 1ns / 1ps
`default_nettype none

// Laplacian: compare the centre with all 8 neighbours at once.
// Finds edges in every direction, but it also picks up noise easily.

module filt_laplacian
    (   input  wire       i_clk,
        input  wire [3:0] p00, p01, p02,
        input  wire [3:0] p10, p11, p12,
        input  wire [3:0] p20, p21, p22,
        output reg  [3:0] o_pix
    );
    wire signed [8:0] centre = {5'd0,p11};
    wire signed [8:0] ring   = $signed({5'd0,p00} + p01 + p02 + p10 + p12 + p20 + p21 + p22);
    reg signed [8:0] r_v;
    wire [9:0] w_abs = (r_v < 0) ? -r_v : r_v;
    always @(posedge i_clk) begin
        r_v   <= (centre <<< 3) - ring;
        o_pix <= (w_abs > 10'd15) ? 4'd15 : w_abs[3:0];
    end
endmodule
