`timescale 1ns / 1ps
`default_nettype none

// Switches can change at any moment, so pass them through two flip-flops first,
// and only use the new value when told to (between frames).

module switch_sync
    #(  parameter WIDTH = 5 )
    (   input  wire             i_clk,
        input  wire             i_rstn,
        input  wire             i_update,
        input  wire [WIDTH-1:0] i_sw,
        output reg  [WIDTH-1:0] o_sw
    );
    reg [WIDTH-1:0] r1, r2;
    always @(posedge i_clk or negedge i_rstn)
        if (!i_rstn) begin r1 <= 0; r2 <= 0; o_sw <= 0; end
        else begin
            r1 <= i_sw;
            r2 <= r1;
            if (i_update) o_sw <= r2;
        end
endmodule
