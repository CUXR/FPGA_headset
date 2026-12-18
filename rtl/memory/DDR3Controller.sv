`ifndef DDR3_CONTROLLER_SV
`define DDR3_CONTROLLER_SV

`timescale 1ns/1ps

module DDR3Controller (
    input  logic         sys_clk,
    input  logic         sys_rst,
    input  logic         ref_clk,

    output logic         o_init_done,

    output logic         ui_clk,
    output logic         ui_clk_rst,

    input  logic         i_req_valid,
    output logic         o_req_ready,
    input  logic         i_req_read,
    input  logic [27:0]  i_req_addr,
    input  logic [127:0] i_req_data,
    input  logic [15:0]  i_req_mask,

    output logic [127:0] o_rd_data,
    output logic         o_rd_valid,

    // DDR3 interface
    output logic [13:0]  ddr3_addr,
    output logic [2:0]   ddr3_ba,
    output logic         ddr3_cas_n,
    output logic [0:0]   ddr3_ck_n,
    output logic [0:0]   ddr3_ck_p,
    output logic [0:0]   ddr3_cke,
    output logic         ddr3_ras_n,
    output logic         ddr3_reset_n,
    output logic         ddr3_we_n,
    inout  wire [15:0]   ddr3_dq,
    inout  wire [1:0]    ddr3_dqs_n,
    inout  wire [1:0]    ddr3_dqs_p,
    output logic [0:0]   ddr3_cs_n,
    output logic [1:0]   ddr3_dm,
    output logic [0:0]   ddr3_odt
);
    logic       mem_ready;
    logic [2:0] app_cmd;
    logic       app_rdy;
    logic       app_wdf_rdy;
    logic       app_en;
    logic       app_wdf_wren;

    assign mem_ready = o_init_done && !ui_clk_rst;
    assign app_cmd = {2'b00, i_req_read};
    assign o_req_ready = mem_ready && app_rdy && (i_req_read || app_wdf_rdy);
    assign app_en = i_req_valid && o_req_ready;
    assign app_wdf_wren = app_en && !i_req_read;

    mig_7series_0 u_mig_7series_0 (
        // Memory interface ports
        .ddr3_addr           (ddr3_addr),    // output [13:0]
        .ddr3_ba             (ddr3_ba),      // output [2:0]
        .ddr3_cas_n          (ddr3_cas_n),   // output
        .ddr3_ck_n           (ddr3_ck_n),    // output [0:0]
        .ddr3_ck_p           (ddr3_ck_p),    // output [0:0]
        .ddr3_cke            (ddr3_cke),     // output [0:0]
        .ddr3_ras_n          (ddr3_ras_n),   // output
        .ddr3_reset_n        (ddr3_reset_n), // output
        .ddr3_we_n           (ddr3_we_n),    // output
        .ddr3_dq             (ddr3_dq),      // inout [15:0]
        .ddr3_dqs_n          (ddr3_dqs_n),   // inout [1:0]
        .ddr3_dqs_p          (ddr3_dqs_p),   // inout [1:0]
        .ddr3_cs_n           (ddr3_cs_n),    // output [0:0]
        .ddr3_dm             (ddr3_dm),      // output [1:0]
        .ddr3_odt            (ddr3_odt),     // output [0:0]

        .init_calib_complete (o_init_done), // output

        // Application interface ports
        .app_addr            (i_req_addr), // input [27:0]
        .app_cmd             (app_cmd),    // input [2:0]
        .app_en              (app_en),     // input
        .app_rdy             (app_rdy),    // output

        .app_wdf_data        (i_req_data),   // input [127:0]
        .app_wdf_mask        (i_req_mask),   // input [15:0]
        .app_wdf_wren        (app_wdf_wren), // input
        .app_wdf_end         (app_wdf_wren), // input
        .app_wdf_rdy         (app_wdf_rdy),  // output

        .app_rd_data         (o_rd_data),  // output [127:0]
        .app_rd_data_valid   (o_rd_valid), // output
        .app_rd_data_end     (),           // output

        .app_sr_req          (1'b0), // input
        .app_ref_req         (1'b0), // input
        .app_zq_req          (1'b0), // input
        .app_sr_active       (),     // output
        .app_ref_ack         (),     // output
        .app_zq_ack          (),     // output

        // Clock Ports
        .sys_clk_i           (sys_clk),    // input
        .clk_ref_i           (ref_clk),    // input
        .sys_rst             (sys_rst),    // input
        .ui_clk              (ui_clk),     // output
        .ui_clk_sync_rst     (ui_clk_rst)  // output
    );

endmodule

`endif  // DDR3_CONTROLLER_SV
