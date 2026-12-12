`timescale 1ns/1ps

module DDR3TestTop (
    input  logic        i_clk_100,
    output logic [3:0]  led,

    // Physical DDR3 interface
    output logic [13:0] ddr3_addr,
    output logic [2:0]  ddr3_ba,
    output logic        ddr3_cas_n,
    output logic [0:0]  ddr3_ck_n,
    output logic [0:0]  ddr3_ck_p,
    output logic [0:0]  ddr3_cke,
    output logic        ddr3_ras_n,
    output logic        ddr3_reset_n,
    output logic        ddr3_we_n,
    inout  wire [15:0]  ddr3_dq,
    inout  wire [1:0]   ddr3_dqs_n,
    inout  wire [1:0]   ddr3_dqs_p,
    output logic [0:0]  ddr3_cs_n,
    output logic [1:0]  ddr3_dm,
    output logic [0:0]  ddr3_odt
);

    logic clk_100;
    logic clk_200;
    logic clk_locked;

    logic ui_clk;
    logic ui_clk_rst;
    logic init_done;

    clk_wiz_100_200 u_clk_wiz (
        .clk_in1  (i_clk_100),
        .reset    (1'b0),
        .clk_out1 (clk_100),
        .clk_out2 (clk_200),
        .locked   (clk_locked)
    );

    DDR3Controller u_ddr3_controller (
        .sys_clk     (clk_100),
        .ref_clk     (clk_200),
        .sys_rst     (!clk_locked),

        .o_init_done (init_done),
        .ui_clk      (ui_clk),
        .ui_clk_rst  (ui_clk_rst),

        // No memory requests yet
        .i_req_valid (1'b0),
        .o_req_ready (),
        .i_req_read  (1'b0),
        .i_req_addr  (28'b0),
        .i_req_data  (128'b0),
        .i_req_mask  (16'b0),

        .o_rd_data   (),
        .o_rd_valid  (),

        // Physical DDR3 interface
        .ddr3_addr    (ddr3_addr),
        .ddr3_ba      (ddr3_ba),
        .ddr3_cas_n   (ddr3_cas_n),
        .ddr3_ck_n    (ddr3_ck_n),
        .ddr3_ck_p    (ddr3_ck_p),
        .ddr3_cke     (ddr3_cke),
        .ddr3_ras_n   (ddr3_ras_n),
        .ddr3_reset_n (ddr3_reset_n),
        .ddr3_we_n    (ddr3_we_n),
        .ddr3_dq      (ddr3_dq),
        .ddr3_dqs_n   (ddr3_dqs_n),
        .ddr3_dqs_p   (ddr3_dqs_p),
        .ddr3_cs_n    (ddr3_cs_n),
        .ddr3_dm      (ddr3_dm),
        .ddr3_odt     (ddr3_odt)
    );

    logic [26:0] heartbeat;

    always_ff @(posedge ui_clk) begin
        if (ui_clk_rst)
            heartbeat <= '0;
        else
            heartbeat <= heartbeat + 1'b1;
    end

    assign led[0] = clk_locked;
    assign led[1] = init_done;
    assign led[2] = !ui_clk_rst;
    assign led[3] = heartbeat[26];

    
    ila_0 ila (
        .clk    (ui_clk),
        .probe0 (ui_clk_rst),
        .probe1 (init_done),
        .probe2 (heartbeat)
    );

endmodule