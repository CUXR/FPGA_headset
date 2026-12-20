`ifndef FRAME_BUFFER_SV
`define FRAME_BUFFER_SV

`timescale 1ns/1ps

module FrameBuffer #(
    parameter int H_RES       = 1280,
    parameter int V_RES       = 720,
    parameter int X_W         = $clog2(H_RES),
    parameter int Y_W         = $clog2(V_RES),

    parameter int READ_FIFO_DEPTH   = 512,
    parameter int READ_FIFO_COUNT_W = $clog2(READ_FIFO_DEPTH + 1)
    
)(
    input  logic clk,  // ui_clk (100MHz)
    input  logic rst,  

    // Incoming pixel stream
    input  logic                   i_pixel_valid,
    output logic                   o_pixel_ready,
    input  logic [X_W-1:0]         i_pixel_x,
    input  logic [Y_W-1:0]         i_pixel_y,
    input  logic [15:0]            i_pixel_color,
    input  logic                   i_pixel_eof,

    // Outgoing pixel stream
    output logic                         o_display_valid,
    input  logic                         i_display_ready,
    output logic [127:0]                 o_display_data,
    input  logic [READ_FIFO_COUNT_W-1:0] i_display_count,

    // DDR3 request interface
    output logic         o_ddr_valid,
    input  logic         i_ddr_ready,
    output logic         o_ddr_read,
    output logic [27:0]  o_ddr_addr,
    output logic [127:0] o_ddr_data,
    output logic [15:0]  o_ddr_mask,

    // DDR3 response interface
    input  logic [127:0] i_ddr_rd_data,
    input  logic         i_ddr_rd_valid,

    // Frame control
    output logic         o_frame_start,
    output logic         o_missed_frame
);
    // -------------------------------------------------------------------------
    // Parameters
    // -------------------------------------------------------------------------

    localparam int ADDR_W       = 28;
    localparam int FRAME_PIXELS = H_RES * V_RES;

    localparam logic [ADDR_W-1:0] FRAME_0_BASE = '0;
    localparam logic [ADDR_W-1:0] FRAME_1_BASE = FRAME_PIXELS;

    // Connections
    logic              write_valid;
    logic              write_ready;
    logic [ADDR_W-1:0] write_addr;
    logic [127:0]      write_data;
    logic [15:0]       write_mask;

    logic              read_valid;
    logic              read_ready;
    logic [ADDR_W-1:0] read_addr;

    logic              refill_start;
    logic              refill_done;

    // Frame buffer selection
    logic write_frame;
    logic read_frame;

    logic [ADDR_W-1:0] write_base;
    logic [ADDR_W-1:0] read_base;

    logic frame_swap;
    logic frame_complete;

    logic read_enable;
    logic read_frame_end;
    logic reads_idle;

    logic front_valid;
    logic swap_pending;
    logic frame_started;

    assign read_frame = !write_frame;
    assign write_base = write_frame ? FRAME_1_BASE : FRAME_0_BASE;
    assign read_base  = read_frame  ? FRAME_1_BASE : FRAME_0_BASE;

    assign read_enable = front_valid && !swap_pending;
    assign frame_swap = !rst && frame_complete 
                     && (!front_valid || swap_pending) && reads_idle;
    assign o_frame_start = !rst && (!frame_started || frame_swap);

    always_ff @(posedge clk) begin
        if (rst) begin
            write_frame    <= 1'b0;
            front_valid    <= 1'b0;
            swap_pending   <= 1'b0;
            frame_started  <= 1'b0;
            o_missed_frame <= 1'b0;
        end else begin
            frame_started <= 1'b1;
            if (read_frame_end) begin
                if (frame_complete) begin
                    swap_pending <= 1'b1;
                end else begin
                    o_missed_frame <= 1'b1;
                end
            end

            if (frame_swap) begin
                write_frame  <= !write_frame;
                front_valid  <= 1'b1;
                swap_pending <= 1'b0;
            end
        end
    end

    FrameWriter#(
        .H_RES  (H_RES),
        .V_RES  (V_RES),
        .ADDR_W (ADDR_W)
    ) writer (
        .clk              (clk),
        .rst              (rst),

        .i_pixel_valid    (i_pixel_valid),
        .o_pixel_ready    (o_pixel_ready),
        .i_pixel_x        (i_pixel_x),
        .i_pixel_y        (i_pixel_y),
        .i_pixel_color    (i_pixel_color),
        .i_pixel_eof      (i_pixel_eof),

        .o_write_valid    (write_valid),
        .i_write_ready    (write_ready),
        .o_write_addr     (write_addr),
        .o_write_data     (write_data),
        .o_write_mask     (write_mask),

        .i_frame_base     (write_base),
        .i_swap           (frame_swap),
        .o_frame_complete (frame_complete)
    );

    FrameReader#(
        .H_RES             (H_RES),
        .V_RES             (V_RES),
        .ADDR_W            (ADDR_W),
        .READ_FIFO_DEPTH   (READ_FIFO_DEPTH),
        .READ_FIFO_COUNT_W (READ_FIFO_COUNT_W)
    ) reader (
        .clk             (clk),
        .rst             (rst),

        .o_read_valid    (read_valid),
        .i_read_ready    (read_ready),
        .o_read_addr     (read_addr),

        .i_ddr_rd_data   (i_ddr_rd_data),
        .i_ddr_rd_valid  (i_ddr_rd_valid),

        .o_display_valid (o_display_valid),
        .i_display_ready (i_display_ready),
        .o_display_data  (o_display_data),
        .i_display_count (i_display_count),

        .i_frame_base    (read_base),
        .i_read_enable   (read_enable),
        .o_frame_end     (read_frame_end),
        .o_reads_idle    (reads_idle),

        .o_refill_start  (refill_start),
        .o_refill_done   (refill_done)
    );

    MemoryArbiter#(
        .ADDR_W (ADDR_W)
    ) arbiter (
        .clk            (clk),
        .rst            (rst),

        .i_refill_start (refill_start),
        .i_refill_done  (refill_done),

        .i_write_valid  (write_valid),
        .o_write_ready  (write_ready),
        .i_write_addr   (write_addr),
        .i_write_data   (write_data),
        .i_write_mask   (write_mask),
        
        .i_read_valid   (read_valid),
        .o_read_ready   (read_ready),
        .i_read_addr    (read_addr),
        
        .o_ddr_valid    (o_ddr_valid),
        .i_ddr_ready    (i_ddr_ready),
        .o_ddr_read     (o_ddr_read),
        .o_ddr_addr     (o_ddr_addr),
        .o_ddr_data     (o_ddr_data),
        .o_ddr_mask     (o_ddr_mask)
    );

endmodule

`endif  // FRAME_BUFFER_SV
