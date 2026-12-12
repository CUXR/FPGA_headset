`timescale 1ns/1ps
`default_nettype none

// Reusable SystemVerilog module for the Alchitry Au V2 35T memory interface.
// Requires the existing clk_wiz_0 and mig_7series_0 IP cores.
// No transactions are generated here: the application drives app_* inputs.
// Bidirectional DDR3 pads intentionally remain wire nets.
// All app_* signals are synchronous to the OUTPUT ui_clk.
// See au_ddr3_interface_usage.md for handshakes and address units.
module au_ddr3_interface (
    input logic         clk,       // Board oscillator: 100 MHz
    input logic         rst_n,     // Board reset button: active low

    // Connect these directly to the parent top-level DDR3 ports.
    output logic [13:0]  ddr3_addr,
    output logic [2:0]   ddr3_ba,
    output logic         ddr3_cas_n,
    output logic [0:0]   ddr3_ck_n,
    output logic [0:0]   ddr3_ck_p,
    output logic [0:0]   ddr3_cke,
    output logic         ddr3_ras_n,
    output logic         ddr3_reset_n,
    output logic         ddr3_we_n,
    inout  wire [15:0]  ddr3_dq,
    inout  wire [1:0]   ddr3_dqs_n,
    inout  wire [1:0]   ddr3_dqs_p,
    output logic [0:0]   ddr3_cs_n,
    output logic [1:0]   ddr3_dm,
    output logic [0:0]   ddr3_odt,

    // Clock/reset/status for the application using this interface.
    output logic         ui_clk,
    output logic         ui_clk_sync_rst,
    output logic         init_calib_complete,
    output logic         clocks_locked,
    output logic         memory_ready,

    // Command channel. Accepted on ui_clk when app_en && app_rdy.
    // app_cmd: 000=write, 001=read. app_addr[2:0] must be zero.
    input logic [27:0]  app_addr,
    input logic [2:0]   app_cmd,
    input logic         app_en,
    output logic         app_rdy,

    // Independent write-data channel; one 128-bit beat per burst.
    // Accepted when app_wdf_wren && app_wdf_rdy. Assert end with each beat.
    input logic [127:0] app_wdf_data,
    input logic [15:0]  app_wdf_mask, // 0=write byte; 1=preserve byte
    input logic         app_wdf_wren,
    input logic         app_wdf_end,
    output logic         app_wdf_rdy,

    // Read response channel. No backpressure: capture every valid beat.
    output logic [127:0] app_rd_data,
    output logic         app_rd_data_valid,
    output logic         app_rd_data_end
);
    logic clk_100, clk_200;

    assign memory_ready = init_calib_complete && !ui_clk_sync_rst;

    clk_wiz_0 u_clocks (
        .clk_in1(clk), .resetn(rst_n), .locked(clocks_locked),
        .clk_out1(clk_100), .clk_out2(clk_200)
    );

    mig_7series_0 u_mig (
        .ddr3_addr(ddr3_addr), .ddr3_ba(ddr3_ba),
        .ddr3_cas_n(ddr3_cas_n), .ddr3_ck_n(ddr3_ck_n),
        .ddr3_ck_p(ddr3_ck_p), .ddr3_cke(ddr3_cke),
        .ddr3_ras_n(ddr3_ras_n), .ddr3_reset_n(ddr3_reset_n),
        .ddr3_we_n(ddr3_we_n), .ddr3_dq(ddr3_dq),
        .ddr3_dqs_n(ddr3_dqs_n), .ddr3_dqs_p(ddr3_dqs_p),
        .ddr3_cs_n(ddr3_cs_n), .ddr3_dm(ddr3_dm), .ddr3_odt(ddr3_odt),
        .init_calib_complete(init_calib_complete),
        .app_addr(app_addr), .app_cmd(app_cmd), .app_en(app_en),
        .app_wdf_data(app_wdf_data), .app_wdf_end(app_wdf_end),
        .app_wdf_wren(app_wdf_wren), .app_wdf_mask(app_wdf_mask),
        .app_rd_data(app_rd_data), .app_rd_data_end(app_rd_data_end),
        .app_rd_data_valid(app_rd_data_valid),
        .app_rdy(app_rdy), .app_wdf_rdy(app_wdf_rdy),
        .app_sr_req(1'b0), .app_ref_req(1'b0), .app_zq_req(1'b0),
        .app_sr_active(), .app_ref_ack(), .app_zq_ack(),
        .ui_clk(ui_clk), .ui_clk_sync_rst(ui_clk_sync_rst),
        .sys_clk_i(clk_100), .clk_ref_i(clk_200),
        .sys_rst(~clocks_locked) // MIG must be configured ACTIVE HIGH
    );
endmodule
`default_nettype wire
