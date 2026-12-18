`ifndef FRAME_WRITER_SV
`define FRAME_WRITER_SV

`timescale 1ns/1ps

module FrameWriter #(
    parameter int H_RES             = 1280,
    parameter int V_RES             = 720,
    parameter int X_W               = $clog2(H_RES),
    parameter int Y_W               = $clog2(V_RES),
    parameter int ADDR_W            = 28
)(
    input logic clk,
    input logic rst,

    // Incoming pixels
    input  logic           i_pixel_valid,
    output logic           o_pixel_ready,
    input  logic [X_W-1:0] i_pixel_x,
    input  logic [Y_W-1:0] i_pixel_y,
    input  logic [15:0]    i_pixel_color,
    input  logic           i_pixel_eof,

    // Memory write requests
    output logic              o_write_valid,
    input  logic              i_write_ready,
    output logic [ADDR_W-1:0] o_write_addr,
    output logic [127:0]      o_write_data,
    output logic [15:0]       o_write_mask,

    // Frame control
    input logic [ADDR_W-1:0] i_frame_base,
    input  logic             i_swap,
    output logic             o_frame_start,
    output logic             o_frame_complete
);
    // Parameters
    localparam int PIXELS_BURST = 8;
    localparam int FRAME_PIXELS = H_RES * V_RES;
    localparam int FRAME_BURSTS = FRAME_PIXELS / PIXELS_BURST;

    localparam int BURST_CNT_W = $clog2(FRAME_BURSTS);

    // Handshakes
    logic write_accept;
    assign write_accept = o_write_valid && i_write_ready;

    // Pixel streaming
    logic [ADDR_W-1:0] pixel_index;
    logic [ADDR_W-1:0] pixel_addr;
    logic [2:0]        pixel_lane;  // Where in the address the pixel is stored
    logic [127:0]      pixel_data;
    logic [15:0]       pixel_mask;

    assign pixel_index = ADDR_W'(i_pixel_y) * H_RES + ADDR_W'(i_pixel_x);
    assign pixel_addr = i_frame_base + {pixel_index[ADDR_W-1:3], 3'b000};
    assign pixel_lane = pixel_index[2:0];

    assign pixel_data = {8{i_pixel_color}};
    assign pixel_mask = ~(16'h0003 << {pixel_lane, 1'b0});

    // Clearing
    logic [BURST_CNT_W-1:0] clear_count;
    logic [ADDR_W-1:0]      clear_addr;
    // logic [127:0]           clear_data;
    // logic [15:0]            clear_mask;
    logic                   clear_accept;
    logic                   clear_done;

    assign clear_addr = i_frame_base + (ADDR_W'(clear_count) << 3);
    // assign clear_data = 128'b0;
    // assign clear_mask = 16'b0;

    assign clear_accept = write_accept && (write_state == STATE_CLEAR);
    assign clear_done   = clear_accept && (clear_count == FRAME_BURSTS - 1);

    always_ff @(posedge clk) begin
        if (rst) begin
            clear_count <= '0;
        end else if (clear_done) begin
            clear_count <= '0;
        end else if (clear_accept) begin
            // Only increments while writing, doesn't move if reading
            clear_count <= clear_count + 1'b1;
        end
    end

    // -------------------------------------------------------------------------
    // State machine
    // -------------------------------------------------------------------------

    localparam [1:0] STATE_CLEAR     = 2'b00;
    localparam [1:0] STATE_STREAM    = 2'b01;
    localparam [1:0] STATE_WAIT_SWAP = 2'b10;

    logic [1:0] write_state;
    logic [1:0] write_state_next;

    always_ff @(posedge clk) begin
        if (rst) begin
            write_state <= STATE_CLEAR;
        end else begin
            write_state <= write_state_next;
        end
    end

    always_comb begin
        write_state_next = write_state;
        
        o_pixel_ready    = 1'b0;
        o_write_valid    = 1'b0;
        o_write_addr     = '0;
        o_write_data     = '0;
        o_write_mask     = '0;
        o_frame_start    = 1'b0;
        o_frame_complete = 1'b0;

        case (write_state)
            STATE_CLEAR: begin
                o_write_valid = !rst && 1'b1;
                o_write_addr  = clear_addr;
                o_write_data  = 128'b0;
                o_write_mask  = 16'b0;

                if (clear_done) begin
                    o_frame_start    = 1'b1;
                    write_state_next = STATE_STREAM;
                end
            end
            STATE_STREAM: begin
                o_write_valid = i_pixel_valid && !i_pixel_eof;
                o_write_addr  = pixel_addr;
                o_write_data  = pixel_data;
                o_write_mask  = pixel_mask;

                // Can accept EOF even if memory isn't ready
                o_pixel_ready = i_pixel_eof || i_write_ready;

                if (i_pixel_valid && o_pixel_ready && i_pixel_eof) begin
                    write_state_next = STATE_WAIT_SWAP;
                end
            end
            STATE_WAIT_SWAP: begin
                o_frame_complete = 1'b1;

                if (i_swap) begin
                    write_state_next = STATE_CLEAR;
                end
            end
            default: begin
                write_state_next = STATE_CLEAR;
            end
        endcase
    end
endmodule

`endif // FRAME_WRITER_SV
