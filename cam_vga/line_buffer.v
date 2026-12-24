`timescale 1ns / 1ps
`default_nettype none

// Remembers one line of the picture. Read a column and you get the pixel
// from the line above; on the clock edge the new pixel takes its place.

module line_buffer
    #(  parameter WIDTH = 16 )
    (   input  wire             i_clk,
        input  wire             i_wr,
        input  wire [9:0]       i_x,
        input  wire [WIDTH-1:0] i_data,
        output wire [WIDTH-1:0] o_data
    );
    (* ram_style = "distributed" *) reg [WIDTH-1:0] ram [0:1023];

    assign o_data = ram[i_x];

    always @(posedge i_clk)
        if (i_wr) ram[i_x] <= i_data;
endmodule
