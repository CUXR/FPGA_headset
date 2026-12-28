`ifndef DEBUG_TOP_SV
`define DEBUG_TOP_SV

`timescale 1ns/1ps

module DebugTop #(
    parameter int CLK_HZ = 100_000_000,
    parameter int BAUD   = 1_000_000
) (
    input  logic clk,
    input  logic rst,

    // UART
    input  logic i_rx,
    output logic o_tx
);
    // UART bytes
    logic [7:0] rx_data;
    logic       rx_valid;
    logic       rx_error;

    logic [7:0] tx_data;
    logic       tx_valid;
    logic       tx_ready;

    // Register request
    logic        req_valid;
    logic        req_ready;
    logic        req_write;
    logic [7:0]  req_addr;
    logic [31:0] req_wdata;

    // Register response
    logic        rsp_valid;
    logic        rsp_ready;
    logic [7:0]  rsp_status;
    logic [31:0] rsp_data;

    UartRx #(
        .CLK_HZ (CLK_HZ),
        .BAUD   (BAUD)
    ) uart_rx (
        .clk             (clk),
        .rst             (rst),
        .i_rx            (i_rx),
        .o_data          (rx_data),
        .o_data_valid    (rx_valid),
        .o_framing_error (rx_error)
    );

    UartTx #(
        .CLK_HZ (CLK_HZ),
        .BAUD   (BAUD)
    ) uart_tx (
        .clk          (clk),
        .rst          (rst),
        .i_data       (tx_data),
        .i_data_valid (tx_valid),
        .o_data_ready (tx_ready),
        .o_tx         (o_tx)
    );

    DebugCommandDecoder #(
        .RX_TIMEOUT_CYCLES (CLK_HZ / 50)
    ) command_decoder (
        .clk                (clk),
        .rst                (rst),
        .i_rx_data          (rx_data),
        .i_rx_valid         (rx_valid),
        .i_rx_framing_error (rx_error),
        .o_tx_data          (tx_data),
        .o_tx_valid         (tx_valid),
        .i_tx_ready         (tx_ready),
        .o_req_valid        (req_valid),
        .i_req_ready        (req_ready),
        .o_req_write        (req_write),
        .o_req_addr         (req_addr),
        .o_req_wdata        (req_wdata),
        .i_rsp_valid        (rsp_valid),
        .o_rsp_ready        (rsp_ready),
        .i_rsp_status       (rsp_status),
        .i_rsp_data         (rsp_data)
    );

    DebugRegisters register_bank (
        .clk          (clk),
        .rst          (rst),
        .i_req_valid  (req_valid),
        .o_req_ready  (req_ready),
        .i_req_write  (req_write),
        .i_req_addr   (req_addr),
        .i_req_wdata  (req_wdata),
        .o_rsp_valid  (rsp_valid),
        .i_rsp_ready  (rsp_ready),
        .o_rsp_status (rsp_status),
        .o_rsp_data   (rsp_data)
    );

endmodule

`endif // DEBUG_TOP_SV
