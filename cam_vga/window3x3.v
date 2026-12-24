`timescale 1ns / 1ps
`default_nettype none

// Turns a stream of pixels into a 3x3 square.
// Two line buffers give us three rows, and three registers per row give three columns.
// p00 is top-left, p11 is the centre, p22 is bottom-right.

module window3x3
    #(  parameter WIDTH = 16 )
    (   input  wire             i_clk,
        input  wire [9:0]       i_x,
        input  wire [WIDTH-1:0] i_data,
        input  wire             i_top,
        input  wire             i_bottom,
        input  wire             i_left,
        input  wire             i_right,
        output wire [WIDTH-1:0] p00, p01, p02,
        output wire [WIDTH-1:0] p10, p11, p12,
        output wire [WIDTH-1:0] p20, p21, p22
    );
    wire             w_wr = (i_x < 10'd640);
    wire [WIDTH-1:0] w_mid, w_old;

    line_buffer #(.WIDTH(WIDTH)) line1 (.i_clk(i_clk), .i_wr(w_wr), .i_x(i_x), .i_data(i_data), .o_data(w_mid));
    line_buffer #(.WIDTH(WIDTH)) line2 (.i_clk(i_clk), .i_wr(w_wr), .i_x(i_x), .i_data(w_mid),  .o_data(w_old));

    reg [WIDTH-1:0] r00, r01, r02, r10, r11, r12, r20, r21, r22;
    always @(posedge i_clk) begin
        r00 <= r01;  r01 <= r02;  r02 <= w_old;
        r10 <= r11;  r11 <= r12;  r12 <= w_mid;
        r20 <= r21;  r21 <= r22;  r22 <= i_data;
    end

    // at the top or bottom edge there is no neighbour, so repeat the centre row
    wire [WIDTH-1:0] a0 = i_top    ? r10 : r00, a1 = i_top    ? r11 : r01, a2 = i_top    ? r12 : r02;
    wire [WIDTH-1:0] c0 = i_bottom ? r10 : r20, c1 = i_bottom ? r11 : r21, c2 = i_bottom ? r12 : r22;

    // same idea for the left and right edges
    assign p00 = i_left ? a1  : a0,   p01 = a1,   p02 = i_right ? a1  : a2;
    assign p10 = i_left ? r11 : r10,  p11 = r11,  p12 = i_right ? r11 : r12;
    assign p20 = i_left ? c1  : c0,   p21 = c1,   p22 = i_right ? c1  : c2;
endmodule
