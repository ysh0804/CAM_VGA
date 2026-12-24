`timescale 1ns / 1ps
`default_nettype none

// Median: take the middle value of the 9. A stray white or black dot never
// ends up in the middle, so noise disappears and edges stay sharp.
// We sort each column, then combine the three columns.

module filt_median
    (   input  wire       i_clk,
        input  wire [3:0] p00, p01, p02,
        input  wire [3:0] p10, p11, p12,
        input  wire [3:0] p20, p21, p22,
        output reg  [3:0] o_pix
    );
    wire [3:0] lo0, md0, hi0, lo1, md1, hi1, lo2, md2, hi2;
    sort3 col0 (.a(p00), .b(p10), .c(p20), .lo(lo0), .mid(md0), .hi(hi0));
    sort3 col1 (.a(p01), .b(p11), .c(p21), .lo(lo1), .mid(md1), .hi(hi1));
    sort3 col2 (.a(p02), .b(p12), .c(p22), .lo(lo2), .mid(md2), .hi(hi2));

    reg [3:0] r_lo0, r_md0, r_hi0, r_lo1, r_md1, r_hi1, r_lo2, r_md2, r_hi2;
    always @(posedge i_clk) begin
        {r_lo0, r_md0, r_hi0} <= {lo0, md0, hi0};
        {r_lo1, r_md1, r_hi1} <= {lo1, md1, hi1};
        {r_lo2, r_md2, r_hi2} <= {lo2, md2, hi2};
    end

    // biggest of the lows, middle of the middles, smallest of the highs
    wire [3:0] max_lo, mid_md, min_hi, median;
    sort3 lows  (.a(r_lo0), .b(r_lo1), .c(r_lo2), .lo(), .mid(), .hi(max_lo));
    sort3 mids  (.a(r_md0), .b(r_md1), .c(r_md2), .lo(), .mid(mid_md), .hi());
    sort3 highs (.a(r_hi0), .b(r_hi1), .c(r_hi2), .lo(min_hi), .mid(), .hi());
    sort3 last  (.a(max_lo), .b(mid_md), .c(min_hi), .lo(), .mid(median), .hi());

    always @(posedge i_clk)
        o_pix <= median;
endmodule
