`ifndef FRAME_READER_SV
`define FRAME_READER_SV

`timescale 1ns/1ps

module FrameReader #(
    parameter int H_RES             = 1280,
    parameter int V_RES             = 720,
    parameter int ADDR_W            = 28,
    parameter int READ_FIFO_DEPTH   = 512,
    parameter int READ_FIFO_COUNT_W = $clog2(READ_FIFO_DEPTH + 1)
)(
    input logic clk,
    input logic rst,

    // Memory read request
    output logic              o_read_valid,
    input  logic              i_read_ready,
    output logic [ADDR_W-1:0] o_read_addr,

    // Memory read response
    input  logic [127:0] i_ddr_rd_data,
    input  logic         i_ddr_rd_valid,
    
    // Display stream
    output logic                         o_display_valid,
    input  logic                         i_display_ready,
    output logic [127:0]                 o_display_data,
    input  logic [READ_FIFO_COUNT_W-1:0] i_display_count,

    // Frame
    input  logic [ADDR_W-1:0] i_frame_base,
    input  logic              i_read_enable,
    output logic              o_frame_end,
    output logic              o_reads_idle,

    // Arbitration
    output logic o_refill_start,
    output logic o_refill_done
);
    // Parameters
    localparam int PIXELS_BURST = 8;
    localparam int FRAME_PIXELS = H_RES * V_RES;
    localparam int FRAME_BURSTS = FRAME_PIXELS / PIXELS_BURST;

    localparam int BURST_CNT_W = $clog2(FRAME_BURSTS);

    localparam int READ_LOW_WM  = READ_FIFO_DEPTH / 4;
    localparam int READ_HIGH_WM = READ_FIFO_DEPTH * 3 / 4;

    assign o_display_valid = i_ddr_rd_valid;
    assign o_display_data  = i_ddr_rd_data;

    logic                         read_accept;
    logic [BURST_CNT_W-1:0]       read_count;
    logic [READ_FIFO_COUNT_W-1:0] outstanding_reads;
    logic [READ_FIFO_COUNT_W:0]   reserved_count;
    logic                         read_allowed;
    logic                         read_pending;

    assign o_read_valid = !rst && (read_pending || read_allowed);
    assign o_read_addr  = i_frame_base + (ADDR_W'(read_count) << 3);
    assign read_accept  = o_read_valid && i_read_ready;

    always_ff @(posedge clk) begin
        if (rst) begin
            read_count <= '0;
        end else if (o_frame_end) begin
            read_count <= '0;
        end else if (read_accept) begin
            read_count <= read_count + 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            outstanding_reads <= '0;
        end else if (read_accept && !i_ddr_rd_valid) begin
            outstanding_reads <= outstanding_reads + 1'b1;
        end else if (!read_accept && i_ddr_rd_valid) begin
            outstanding_reads <= outstanding_reads - 1'b1;
        end
    end

    assign reserved_count = {1'b0, i_display_count} 
                          + {1'b0, outstanding_reads}
                          + read_pending;

    assign read_allowed = i_read_enable && (reserved_count < READ_HIGH_WM);

    always_ff @(posedge clk) begin
        if (rst) begin
            read_pending <= 1'b0;
        end else if (read_accept) begin
            read_pending <= 1'b0;
        end else if (o_read_valid && !i_read_ready) begin
            read_pending <= 1'b1;
        end
    end

    // Frame
    assign o_frame_end  = read_accept && (read_count == FRAME_BURSTS - 1);
    assign o_reads_idle = !o_read_valid && (outstanding_reads == 0);

    // Arbitration
    assign o_refill_start = i_read_enable && (i_display_count <= READ_LOW_WM);
    assign o_refill_done = !i_read_enable || (reserved_count >= READ_HIGH_WM);

endmodule

`endif  // FRAME_READER_SV