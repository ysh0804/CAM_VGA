`timescale 1ns / 1ps
`default_nettype none

// Sepia, the old-photo look. Each new colour is a mix of the old three.
// The numbers are the usual sepia weights times 256.

module filt_sepia
    (   input  wire        i_clk,
        input  wire [11:0] i_rgb,
        output reg  [11:0] o_rgb
    );
    wire [3:0] r = i_rgb[11:8], g = i_rgb[7:4], b = i_rgb[3:0];

    reg [13:0] s_r, s_g, s_b;
    always @(posedge i_clk) begin
        s_r <= r * 8'd101 + g * 8'd197 + b * 8'd48;
        s_g <= r * 8'd89  + g * 8'd176 + b * 8'd43;
        s_b <= r * 8'd70  + g * 8'd137 + b * 8'd34;

        // if the mix goes past 15, hold it at 15
        o_rgb[11:8] <= (s_r[13:12] != 0) ? 4'd15 : s_r[11:8];
        o_rgb[7:4]  <= (s_g[13:12] != 0) ? 4'd15 : s_g[11:8];
        o_rgb[3:0]  <= (s_b[13:12] != 0) ? 4'd15 : s_b[11:8];
    end
endmodule
