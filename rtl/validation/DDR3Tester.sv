`timescale 1ns/1ps

// Destructive test. All request and response signals use the MIG UI clock.
module DDR3Tester #(
    parameter integer WORDS = 1024, // 128..65536, tested words per sweep
    parameter integer MAX_OUTSTANDING = 16, // >=1
    parameter integer TIMEOUT_CYCLES = 1000000 // 10 ms at 100 MHz
)(
    input logic clk, rst, i_init_done,
    output logic o_req_valid,
    input logic i_req_ready,
    output logic o_req_read,
    output logic [27:0] o_req_addr,
    output logic [127:0] o_req_data,
    output logic [15:0] o_req_mask,
    input logic [127:0] i_rd_data,
    input logic i_rd_valid,
    output logic o_write_seen, o_read_seen, o_pass, o_fail,
    output logic [3:0] o_test_id, o_state, o_error,
    output logic [27:0] o_failed_addr,
    output logic [127:0] o_expected, o_actual,
    output logic [31:0] o_suites, o_writes, o_reads, o_responses,
    output logic [31:0] o_cycles, o_stalls, o_outstanding
);
    typedef enum logic [3:0] {WAIT_INIT, FILL, MASK, CHECK,
        MIX_READ, MIX_WRITE, MIX_DRAIN, MIX_CHECK, FAILED} state_t;
    state_t state;
    logic [31:0] issued, returned, mixed_written, watchdog;
    logic [31:0] read_limit;
    logic [31:0] nwords;
    logic [27:0] expected_addr;
    logic [127:0] expected_data;
    logic accept, read_accept, write_accept, response_expected;
    logic read_phase, bad_response, timeout;

    // Addresses are in 16-bit MIG units, eight units per burst.
    // 256 MiB x16 DDR3: 24 bits of burst index, 27 bits of word address.
    function automatic logic [27:0] addr_for(input logic [3:0] id,
        input logic [31:0] idx, input logic second_region);
        logic [23:0] block;
        begin
            // Odd multiplier makes this a non-repeating permutation modulo 2^24.
            if (id == 6) block = 24'(idx * 32'h009E3779);
            else if (second_region) block = 24'h400000 + idx[23:0];
            else block = idx[23:0];
            addr_for = {1'b0, block, 3'b000};
        end
    endfunction

    function automatic logic [127:0] pattern(input logic [3:0] id,
        input logic [31:0] idx, input logic second_region);
        logic [31:0] tag;
        begin
            tag = idx ^ (second_region ? 32'hBADC0FFE : 32'h13579BDF);
            case (id)
                0: pattern = '0;
                1: pattern = '1;
                2: pattern = idx[0] ? {16{8'h55}} : {16{8'hAA}};
                3: pattern = 128'b1 << idx[6:0];
                5: pattern = '1;
                default: pattern = {tag, ~tag, tag ^ 32'hA5A55A5A,
                                    tag ^ 32'h5A5AA5A5};
            endcase
        end
    endfunction

    function automatic logic [127:0] masked_pattern(input logic [31:0] idx);
        logic [127:0] value;
        begin
            value = '1;
            value[idx[2:0]*16 +: 16] = 16'hF800;
            masked_pattern = value;
        end
    endfunction

    assign o_state = state;
    assign nwords = (o_test_id == 3) ? 32'd128 : WORDS;
    assign read_limit = (o_test_id >= 7) ? MAX_OUTSTANDING : 1;
    assign o_outstanding = read_phase ? issued - returned : 32'd0;
    assign read_phase = state == CHECK || state == MIX_READ ||
                        state == MIX_WRITE || state == MIX_DRAIN || state == MIX_CHECK;

    always_comb begin
        o_req_valid = 1'b0;
        o_req_read = 1'b0;
        o_req_addr = addr_for(o_test_id, issued, 1'b0);
        o_req_data = pattern(o_test_id, issued, 1'b0);
        o_req_mask = '0;
        case (state)
            FILL: o_req_valid = 1'b1;
            MASK: begin
                o_req_valid = 1'b1;
                o_req_data = {8{16'hF800}};
                o_req_mask = ~(16'h0003 << (issued[2:0]*2));
            end
            CHECK, MIX_CHECK: begin
                o_req_read = 1'b1;
                o_req_addr = addr_for(o_test_id, issued, state == MIX_CHECK);
                o_req_valid = issued < nwords && o_outstanding < read_limit;
            end
            MIX_READ: begin
                o_req_read = 1'b1;
                o_req_valid = issued < nwords && o_outstanding < read_limit;
            end
            MIX_WRITE: begin
                o_req_valid = 1'b1;
                o_req_addr = addr_for(o_test_id, mixed_written, 1'b1);
                o_req_data = pattern(o_test_id, mixed_written, 1'b1);
            end
            default: ;
        endcase
        if (rst || !i_init_done) o_req_valid = 1'b0;
    end

    assign accept = o_req_valid && i_req_ready;
    assign read_accept = accept && o_req_read;
    assign write_accept = accept && !o_req_read;
    assign response_expected = read_phase && ((returned < issued) || read_accept);
    assign expected_addr = addr_for(o_test_id, returned, state == MIX_CHECK);
    assign expected_data = (o_test_id == 5) ? masked_pattern(returned) :
                           pattern(o_test_id, returned, state == MIX_CHECK);
    assign bad_response = i_rd_valid && (!response_expected || i_rd_data != expected_data);
    assign timeout = state != WAIT_INIT && state != FAILED &&
                     !accept && !i_rd_valid && watchdog >= TIMEOUT_CYCLES-1;

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= WAIT_INIT;
            o_test_id <= 0;
            issued <= 0; returned <= 0; mixed_written <= 0; watchdog <= 0;
            o_write_seen <= 0; o_read_seen <= 0; o_pass <= 0; o_fail <= 0;
            o_error <= 0; o_failed_addr <= 0; o_expected <= 0; o_actual <= 0;
            o_suites <= 0; o_writes <= 0; o_reads <= 0; o_responses <= 0;
            o_cycles <= 0; o_stalls <= 0;
        end else if (state != FAILED) begin
            o_cycles <= o_cycles + 1;
            if (o_req_valid && !i_req_ready) o_stalls <= o_stalls + 1;
            if (write_accept) begin o_write_seen <= 1; o_writes <= o_writes + 1; end
            if (read_accept) o_reads <= o_reads + 1;
            if (i_rd_valid) begin o_read_seen <= 1; o_responses <= o_responses + 1; end
            if (accept || i_rd_valid || state == WAIT_INIT) watchdog <= 0;
            else watchdog <= watchdog + 1;

            if (bad_response || timeout || (state != WAIT_INIT && !i_init_done)) begin
                state <= FAILED; o_fail <= 1; o_pass <= 0;
                o_error <= bad_response ? (response_expected ? 4'd1 : 4'd2) :
                           timeout ? 4'd3 : 4'd4;
                o_failed_addr <= (bad_response || (!o_req_valid && read_phase)) ?
                                 expected_addr : o_req_addr;
                o_expected <= expected_data; o_actual <= i_rd_data;
            end else begin
                if (read_accept) issued <= issued + 1;
                if (i_rd_valid && response_expected) returned <= returned + 1;
                case (state)
                    WAIT_INIT: if (i_init_done) state <= FILL;
                    FILL, MASK: if (write_accept) begin
                        if (issued == nwords-1) begin
                            issued <= 0; returned <= 0;
                            if (state == FILL && o_test_id == 5) state <= MASK;
                            else if (o_test_id == 8) begin state <= MIX_READ; mixed_written <= 0; end
                            else state <= CHECK;
                        end else issued <= issued + 1;
                    end
                    CHECK, MIX_CHECK: if (i_rd_valid && returned == nwords-1) begin
                        issued <= 0; returned <= 0;
                        if (o_test_id == 8) begin
                            o_suites <= o_suites + 1; o_pass <= 1; o_test_id <= 0;
                        end else o_test_id <= o_test_id + 1;
                        state <= FILL;
                    end
                    MIX_READ: if (read_accept) state <= MIX_WRITE;
                    MIX_WRITE: if (write_accept) begin
                        mixed_written <= mixed_written + 1;
                        if (mixed_written == nwords-1) state <= MIX_DRAIN;
                        else state <= MIX_READ;
                    end
                    MIX_DRAIN: if (returned == nwords) begin
                        issued <= 0; returned <= 0; state <= MIX_CHECK;
                    end
                    default: state <= FAILED;
                endcase
            end
        end
    end
endmodule
