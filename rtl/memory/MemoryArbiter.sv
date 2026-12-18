`ifndef MEMORY_ARBITER_SV
`define MEMORY_ARBITER_SV

`timescale 1ns/1ps

module MemoryArbiter #(
    parameter int ADDR_W = 28
) (
    input logic clk,
    input logic rst,

    // from FrameReader
    input logic i_refill_start,
    input logic i_refill_done,

    // from FrameWriter
    input  logic              i_write_valid,
    output logic              o_write_ready,
    input  logic [ADDR_W-1:0] i_write_addr,
    input  logic [127:0]      i_write_data,
    input  logic [15:0]       i_write_mask,

    // from FrameReader
    input  logic              i_read_valid,
    output logic              o_read_ready,
    input  logic [ADDR_W-1:0] i_read_addr,

    // to DDR3Controller
    output logic              o_ddr_valid,
    input  logic              i_ddr_ready,
    output logic              o_ddr_read,
    output logic [ADDR_W-1:0] o_ddr_addr,
    output logic [127:0]      o_ddr_data,
    output logic [15:0]       o_ddr_mask
);

    // Actual arbitration. Refill FIFO when almost empty,
    // write when almost full
    logic read_mode;

    always_ff @(posedge clk) begin
        if (rst) begin
            read_mode <= 1'b1;
        end else if (i_refill_done) begin
            read_mode <= 1'b0;
        end else if (i_refill_start) begin
            read_mode <= 1'b1;
        end
    end

    // Locking stuff
    // Can't say 'read ready' or 'write ready' and then switch it up before 
    // it accepts 

    logic request_locked;
    logic locked_read;
    logic ddr_accept;

    assign ddr_accept = o_ddr_valid && i_ddr_ready;

    always_ff @(posedge clk) begin
        if (rst) begin
            request_locked <= 1'b0;
            locked_read    <= 1'b0;
        end else if (ddr_accept) begin
            request_locked <= 1'b0;
        end else if (o_ddr_valid && !i_ddr_ready) begin
            request_locked <= 1'b1;
            locked_read    <= select_read;
        end
    end

    logic select_read;

    always_comb begin
        if (request_locked) begin
            select_read = locked_read;
        end else if (read_mode) begin
            select_read = i_read_valid;
        end else begin
            select_read = i_read_valid && !i_write_valid;
        end
    end

    always_comb begin
        o_ddr_read = select_read;

        if (rst) begin
            o_ddr_valid = 1'b0;
            o_ddr_addr  = '0;
            o_ddr_data  = '0;
            o_ddr_mask  = '0;
        end else if (select_read) begin
            o_ddr_valid = i_read_valid;
            o_ddr_addr  = i_read_addr;
            o_ddr_data  = '0;
            o_ddr_mask  = '0;
        end else begin
            o_ddr_valid = i_write_valid;
            o_ddr_addr  = i_write_addr;
            o_ddr_data  = i_write_data;
            o_ddr_mask  = i_write_mask;
        end
    end

    assign o_read_ready = !rst && select_read && i_ddr_ready;
    assign o_write_ready = !rst && !select_read && i_ddr_ready;

endmodule

`endif  // MEMORY_ARBITER_SV