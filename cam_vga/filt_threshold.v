`timescale 1ns / 1ps
`default_nettype none

// Threshold: bright pixels turn white, the rest black.
// The top bit of the brightness already tells us if it is 8 or more.

module filt_threshold
    (   input  wire        i_clk,
        input  wire [11:0] i_rgb,
        output reg  [11:0] o_rgb
    );
    wire [3:0] w_y;
    rgb2gray conv (.i_rgb(i_rgb), .o_y(w_y));

    reg r_white;
    always @(posedge i_clk) begin
        r_white <= w_y[3];
        o_rgb   <= {12{r_white}};
    end
endmodule
