`timescale 1ns / 1ps
`default_nettype none

// Collects pixels from the camera. Each pixel arrives as two bytes,
//     first:  xxxx RRRR
//     second: GGGG BBBB
// and we join them into one 12-bit value. We skip the first frame after setup,
// then start writing at address 0 on every new frame.

module cam_capture
    (   input  wire         i_pclk,
        input  wire         i_vsync,
        input  wire         i_href,
        input  wire [7:0]   i_D,
        input  wire         i_cam_done,
        output reg  [18:0]  o_pix_addr,
        output reg  [11:0]  o_pix_data,
        output reg          o_wr
    );

    localparam PIXELS = 640*480;

    // register the camera signals once before using them
    reg [7:0] r_d;
    reg       r_href, r1_vsync, r2_vsync;
    reg       r1_done, r2_done;

    initial {r_d, r_href, r1_vsync, r2_vsync, r1_done, r2_done} = 0;

    always @(posedge i_pclk) begin
        r_d      <= i_D;
        r_href   <= i_href;
        r1_vsync <= i_vsync;
        r2_vsync <= r1_vsync;
        r1_done  <= i_cam_done;
        r2_done  <= r1_done;
    end

    // VSYNC tells us when a frame begins and ends
    wire frame_start = (r1_vsync == 1'b0) && (r2_vsync == 1'b1);
    wire frame_done  = (r1_vsync == 1'b1) && (r2_vsync == 1'b0);

    localparam [1:0] WAIT = 2'd0, IDLE = 2'd1, CAPTURE = 2'd2;

    reg [1:0]  state;
    reg        r_half;
    reg [7:0]  r_first;
    reg [18:0] r_cnt;

    initial begin
        state = WAIT; r_half = 0; r_first = 0; r_cnt = 0;
        o_pix_addr = 0; o_pix_data = 0; o_wr = 0;
    end

    always @(posedge i_pclk) begin
        o_wr <= 1'b0;
        case (state)
            WAIT: begin
                if (frame_start && r2_done) state <= IDLE;
            end
            IDLE: begin
                r_cnt  <= 0;
                r_half <= 1'b0;
                if (frame_start) state <= CAPTURE;
            end
            CAPTURE: begin
                if (frame_done) state <= IDLE;
                else if (r_href) begin
                    if (!r_half) begin
                        r_first <= r_d;
                        r_half <= 1'b1;
                    end
                    else begin
                        r_half     <= 1'b0;
                        o_pix_data <= {r_first[3:0], r_d};
                        o_pix_addr <= r_cnt;
                        o_wr       <= (r_cnt < PIXELS);
                        if (r_cnt < PIXELS) r_cnt <= r_cnt + 1'b1;
                    end
                end
                else r_half <= 1'b0;
            end
            default: state <= WAIT;
        endcase
    end

endmodule
