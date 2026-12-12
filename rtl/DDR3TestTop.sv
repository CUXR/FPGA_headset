`timescale 1ns/1ps

module DDR3TestTop (
    input  logic        i_clk_100,
    output logic [7:0]  led,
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
    logic clk_100, clk_200, clk_locked;
    logic ui_clk, ui_clk_rst, init_done;
    logic req_valid, req_ready, req_read, rd_valid;
    logic [27:0] req_addr, failed_addr;
    logic [127:0] req_data, rd_data, expected_data, actual_data;
    logic [15:0] req_mask;
    logic write_seen, read_seen, test_pass, test_fail;
    logic [3:0] test_id, test_state, error_code;
    logic [31:0] suites, writes, reads, responses, cycles, stalls, outstanding;
    logic [26:0] heartbeat;

    clk_wiz_100_200 u_clk_wiz (
        .clk_in1(i_clk_100), .reset(1'b0),
        .clk_out1(clk_100), .clk_out2(clk_200), .locked(clk_locked)
    );

    DDR3Controller u_ddr3_controller (
        .sys_clk(clk_100), .ref_clk(clk_200), .sys_rst(!clk_locked),
        .o_init_done(init_done), .ui_clk(ui_clk), .ui_clk_rst(ui_clk_rst),
        .i_req_valid(req_valid), .o_req_ready(req_ready),
        .i_req_read(req_read), .i_req_addr(req_addr),
        .i_req_data(req_data), .i_req_mask(req_mask),
        .o_rd_data(rd_data), .o_rd_valid(rd_valid),
        .ddr3_addr(ddr3_addr), .ddr3_ba(ddr3_ba),
        .ddr3_cas_n(ddr3_cas_n), .ddr3_ck_n(ddr3_ck_n),
        .ddr3_ck_p(ddr3_ck_p), .ddr3_cke(ddr3_cke),
        .ddr3_ras_n(ddr3_ras_n), .ddr3_reset_n(ddr3_reset_n),
        .ddr3_we_n(ddr3_we_n), .ddr3_dq(ddr3_dq),
        .ddr3_dqs_n(ddr3_dqs_n), .ddr3_dqs_p(ddr3_dqs_p),
        .ddr3_cs_n(ddr3_cs_n), .ddr3_dm(ddr3_dm), .ddr3_odt(ddr3_odt)
    );

    DDR3Tester u_tester (
        .clk(ui_clk), .rst(ui_clk_rst), .i_init_done(init_done),
        .o_req_valid(req_valid), .i_req_ready(req_ready),
        .o_req_read(req_read), .o_req_addr(req_addr),
        .o_req_data(req_data), .o_req_mask(req_mask),
        .i_rd_data(rd_data), .i_rd_valid(rd_valid),
        .o_write_seen(write_seen), .o_read_seen(read_seen),
        .o_pass(test_pass), .o_fail(test_fail),
        .o_test_id(test_id), .o_state(test_state), .o_error(error_code),
        .o_failed_addr(failed_addr), .o_expected(expected_data), .o_actual(actual_data),
        .o_suites(suites), .o_writes(writes), .o_reads(reads),
        .o_responses(responses), .o_cycles(cycles), .o_stalls(stalls),
        .o_outstanding(outstanding)
    );

    always_ff @(posedge ui_clk) begin
        if (ui_clk_rst) heartbeat <= '0;
        else heartbeat <= heartbeat + 1'b1;
    end
    assign led[0] = clk_locked;
    assign led[1] = init_done;
    assign led[2] = !ui_clk_rst;
    assign led[3] = heartbeat[26];
    assign led[4] = write_seen;
    assign led[5] = read_seen;
    assign led[6] = test_pass;
    assign led[7] = test_fail;

    // Re-customize ila_0: five probes, widths 24, 72, 128, 128, 480.
    // Leave ILA disabled for a first LED-only build if desired.
`ifndef DDR3_NO_ILA
    ila_0 ila (
        .clk(ui_clk),
        .probe0({test_id, test_state, error_code, 2'b00,
                 ui_clk_rst, init_done, write_seen, read_seen, test_pass,
                 test_fail, req_valid, req_ready, req_read, rd_valid}),
        .probe1({failed_addr, req_addr, req_mask}),
        .probe2(req_data),
        .probe3(rd_data),
        .probe4({expected_data, actual_data, suites, writes, reads, responses, cycles, stalls, outstanding})
    );
`endif
endmodule
