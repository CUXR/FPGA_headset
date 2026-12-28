`ifndef DEBUG_COMMAND_DECODER_SV
`define DEBUG_COMMAND_DECODER_SV

`timescale 1ns/1ps

module DebugCommandDecoder #(
    parameter int RX_TIMEOUT_CYCLES = 2_000_000
) (
    input  logic        clk,
    input  logic        rst,

    // RX
    input  logic [7:0]  i_rx_data,
    input  logic        i_rx_valid,
    input  logic        i_rx_framing_error,

    // TX
    output logic [7:0]  o_tx_data,
    output logic        o_tx_valid,
    input  logic        i_tx_ready,

    // Register request
    output logic        o_req_valid,
    input  logic        i_req_ready,
    output logic        o_req_write,       // 1 = write, 0 = read
    output logic [7:0]  o_req_addr,
    output logic [31:0] o_req_wdata,

    // Register response
    input  logic        i_rsp_valid,
    output logic        o_rsp_ready,
    input  logic [7:0]  i_rsp_status,
    input  logic [31:0] i_rsp_data
);
    localparam int TIMEOUT_W = $clog2(RX_TIMEOUT_CYCLES);

    // Control singals
    logic receive_data;
    logic reset_receive_data;
    logic receive_response;
    logic load_checksum_error;
    logic load_command_error;
    logic transmit_data;

    // Status signals
    logic checksum_equal;
    logic command_valid;
    logic sync_received;
    logic receive_complete;
    logic receive_timeout;
    logic transmit_complete;

    // -------------------------------------------------------------------------
    // Datapath
    // -------------------------------------------------------------------------

    logic [63:0] data;
    logic [7:0]  sequence_number;
    logic [7:0]  command;
    logic [7:0]  address;
    logic [31:0] write_data;
    logic [7:0]  checksum;
    logic [7:0]  calc_checksum;

    logic [2:0]           data_counter;
    logic [5:0]           data_start;
    logic [TIMEOUT_W-1:0] timeout_counter;

    assign sequence_number = data[7:0];
    assign command         = data[15:8];
    assign address         = data[23:16];
    assign write_data      = data[55:24];
    assign checksum        = data[63:56];
    assign data_start      = {data_counter, 3'b000};

    always_ff @(posedge clk) begin
        if (rst || reset_receive_data) begin
            data          <= '0;
            data_counter  <= '0;
            calc_checksum <= 8'hA5;
        end else if (receive_data && i_rx_valid && !i_rx_framing_error) begin
            data[data_start +: 8] <= i_rx_data;
            if (data_counter != 3'd7) begin
                data_counter  <= data_counter + 1'b1;
                calc_checksum <= calc_checksum ^ i_rx_data;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (rst || !receive_data || i_rx_valid || i_rx_framing_error) begin
            timeout_counter <= '0;
        end else if (!receive_timeout) begin
            timeout_counter <= timeout_counter + 1'b1;
        end
    end

    assign checksum_equal   = (checksum == calc_checksum);
    assign command_valid    = (command == 8'h01 || command == 8'h02);
    assign sync_received    = i_rx_valid && !i_rx_framing_error && i_rx_data == 8'hA5;
    assign receive_complete = i_rx_valid && data_counter == 3'd7;
    assign receive_timeout  = !i_rx_valid &&
                              timeout_counter == TIMEOUT_W'(RX_TIMEOUT_CYCLES - 1);

    // STATE_ISSUE_REQUEST
    assign o_req_write = (command == 8'h02);
    assign o_req_addr  = address;
    assign o_req_wdata = write_data;

    // STATE_WAIT_REGISTER_RESPONSE
    logic [7:0]  rsp_status;
    logic [31:0] rsp_data;

    always_ff @(posedge clk) begin
        if (rst) begin
            rsp_status <= '0;
            rsp_data   <= '0;
        end else if (load_checksum_error) begin
            rsp_status <= 8'h03;
            rsp_data   <= '0;
        end else if (load_command_error) begin
            rsp_status <= 8'h01;
            rsp_data   <= '0;
        end else if (receive_response) begin
            rsp_status <= i_rsp_status;
            rsp_data   <= (i_rsp_status == 8'h00) ? i_rsp_data : 32'b0;
        end
    end

    logic [7:0]  rsp_checksum;
    logic [71:0] tx_data;
    logic [3:0]  tx_counter;
    logic [6:0]  tx_start;

    assign rsp_checksum = 8'h5A ^ sequence_number ^ rsp_status ^ address ^
                          rsp_data[7:0] ^ rsp_data[15:8] ^
                          rsp_data[23:16] ^ rsp_data[31:24];
    assign tx_data = {rsp_checksum, rsp_data, address, rsp_status,
                      sequence_number, 8'h5A};
    assign tx_start = {tx_counter, 3'b000};
    assign o_tx_data = tx_data[tx_start +: 8];
    assign o_tx_valid = transmit_data;
    assign transmit_complete = (tx_counter == 4'd8);

    always_ff @(posedge clk) begin
        if (rst || !transmit_data) begin
            tx_counter <= '0;
        end else if (i_tx_ready && !transmit_complete) begin
            tx_counter <= tx_counter + 1'b1;
        end
    end

    // -------------------------------------------------------------------------
    // Control
    // -------------------------------------------------------------------------

    localparam logic [2:0] STATE_WAIT_SYNC              = 3'b000;
    localparam logic [2:0] STATE_RECEIVE                = 3'b001;
    localparam logic [2:0] STATE_VALIDATE               = 3'b010;
    localparam logic [2:0] STATE_ISSUE_REQUEST          = 3'b011;
    localparam logic [2:0] STATE_WAIT_REGISTER_RESPONSE = 3'b100;
    localparam logic [2:0] STATE_SEND_RESPONSE          = 3'b101;

    logic [2:0] state;
    logic [2:0] next_state;

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= STATE_WAIT_SYNC;
        end else begin
            state <= next_state;
        end
    end

    always_comb begin
        next_state          = state;

        receive_data        = 1'b0;
        reset_receive_data  = 1'b0;
        receive_response    = 1'b0;
        load_checksum_error = 1'b0;
        load_command_error  = 1'b0;
        transmit_data       = 1'b0;

        o_req_valid         = 1'b0;
        o_rsp_ready         = 1'b0;

        case (state)
            STATE_WAIT_SYNC: begin
                reset_receive_data = 1'b1;
                if (sync_received) begin
                    next_state = STATE_RECEIVE;
                end
            end
            STATE_RECEIVE: begin
                receive_data = 1'b1;
                if (i_rx_framing_error || receive_timeout) begin
                    next_state = STATE_WAIT_SYNC;
                end else if (receive_complete) begin
                    next_state = STATE_VALIDATE;
                end
            end
            STATE_VALIDATE: begin
                if (!checksum_equal) begin
                    load_checksum_error = 1'b1;
                    next_state = STATE_SEND_RESPONSE;
                end else if (!command_valid) begin
                    load_command_error = 1'b1;
                    next_state = STATE_SEND_RESPONSE;
                end else begin
                    next_state = STATE_ISSUE_REQUEST;
                end
            end
            STATE_ISSUE_REQUEST: begin
                o_req_valid = !rst;

                if (i_req_ready) begin
                    next_state = STATE_WAIT_REGISTER_RESPONSE;
                end
            end
            STATE_WAIT_REGISTER_RESPONSE: begin
                o_rsp_ready = !rst;

                if (i_rsp_valid && o_rsp_ready) begin
                    receive_response = 1'b1;
                    next_state = STATE_SEND_RESPONSE;
                end
            end
            STATE_SEND_RESPONSE: begin
                transmit_data = !rst;

                if (i_tx_ready && transmit_complete) begin
                    next_state = STATE_WAIT_SYNC;
                end
            end
            default: begin
                next_state = STATE_WAIT_SYNC;
            end
        endcase
    end

endmodule

`endif // DEBUG_COMMAND_DECODER_SV
