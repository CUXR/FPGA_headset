`ifndef DEBUG_REGISTERS_SV
`define DEBUG_REGISTERS_SV

`timescale 1ns/1ps

module DebugRegisters (
    input logic clk,
    input logic rst,

    input  logic        i_req_valid,
    output logic        o_req_ready,
    input  logic        i_req_write,
    input  logic [7:0]  i_req_addr,
    input  logic [31:0] i_req_wdata,

    output logic        o_rsp_valid,
    input  logic        i_rsp_ready,
    output logic [7:0]  o_rsp_status,
    output logic [31:0] o_rsp_data
);
    localparam logic [7:0] REG_BUILD_ID         = 8'h00;
    localparam logic [7:0] REG_PROTOCOL_VERSION = 8'h01;
    localparam logic [7:0] REG_SCRATCH          = 8'h02;
    localparam logic [7:0] REG_STATUS           = 8'h03;
    localparam logic [7:0] REG_CONFIG           = 8'h04;

    logic [255:0] valid;
    logic [255:0] writable;
    logic [31:0]  reset_value [0:255];

    initial begin
        valid    = '0;
        writable = '0;
        for (int address = 0; address < 256; address++)
            reset_value[address] = '0;

        // BUILD_ID
        valid[REG_BUILD_ID]       = 1'b1;
        writable[REG_BUILD_ID]    = 1'b0;
        reset_value[REG_BUILD_ID] = 32'h00000001;

        // PROTOCOL_VERSION
        valid[REG_PROTOCOL_VERSION]       = 1'b1;
        writable[REG_PROTOCOL_VERSION]    = 1'b0;
        reset_value[REG_PROTOCOL_VERSION] = 32'h00000001;

        // SCRATCH
        valid[REG_SCRATCH]       = 1'b1;
        writable[REG_SCRATCH]    = 1'b1;
        reset_value[REG_SCRATCH] = '0;

        // STATUS
        valid[REG_STATUS]       = 1'b1;
        writable[REG_STATUS]    = 1'b0;
        reset_value[REG_STATUS] = '0;

        // CONFIG
        valid[REG_CONFIG]       = 1'b1;
        writable[REG_CONFIG]    = 1'b1;
        reset_value[REG_CONFIG] = '0;
    end

    // Control signals
    logic initialize_registers;
    logic execute_request;

    // Status signals
    logic initialize_complete;
    logic address_valid;
    logic address_writable;

    // Datapath
    (* ram_style = "block" *) logic [31:0] registers [0:255];
    logic [7:0]  initialize_address;
    logic [31:0] initialize_data;
    logic [31:0] read_data;
    logic [31:0] response_data;
    logic read_response;
    logic write_request;

    assign initialize_data     = reset_value[initialize_address];
    assign initialize_complete = (initialize_address == 8'hFF);
    assign address_valid       = valid[i_req_addr];
    assign address_writable    = writable[i_req_addr];
    assign write_request       = execute_request && i_req_write &&
                                 address_valid && address_writable;
    assign o_rsp_data          = read_response ? read_data : response_data;

    always_ff @(posedge clk) begin
        if (rst) begin
            initialize_address <= '0;
        end else if (initialize_registers && !initialize_complete) begin
            initialize_address <= initialize_address + 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst) begin
            if (initialize_registers)
                registers[initialize_address] <= initialize_data;
            else if (write_request)
                registers[i_req_addr] <= i_req_wdata;
        end
    end

    always_ff @(posedge clk) begin
        if (execute_request && address_valid && !i_req_write)
            read_data <= registers[i_req_addr];
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            read_response <= 1'b0;
            response_data <= '0;
            o_rsp_status  <= '0;
        end else if (execute_request) begin
            read_response <= !i_req_write && address_valid;
            response_data <= '0;
            if (!address_valid) begin
                o_rsp_status <= 8'h02;
            end else if (i_req_write && !address_writable) begin
                o_rsp_status <= 8'h04;
            end else begin
                o_rsp_status <= 8'h00;
                if (i_req_write)
                    response_data <= i_req_wdata;
            end
        end
    end

    // Control
    localparam logic [1:0] STATE_INITIALIZE = 2'b00;
    localparam logic [1:0] STATE_IDLE       = 2'b01;
    localparam logic [1:0] STATE_RESPONSE   = 2'b10;

    logic [1:0] state;
    logic [1:0] next_state;

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= STATE_INITIALIZE;
        end else begin
            state <= next_state;
        end
    end

    always_comb begin
        next_state           = state;
        initialize_registers = 1'b0;
        execute_request      = 1'b0;
        o_req_ready          = 1'b0;
        o_rsp_valid          = 1'b0;

        case (state)
            STATE_INITIALIZE: begin
                initialize_registers = 1'b1;
                if (initialize_complete)
                    next_state = STATE_IDLE;
            end
            STATE_IDLE: begin
                o_req_ready = !rst;
                if (i_req_valid && o_req_ready) begin
                    execute_request = 1'b1;
                    next_state = STATE_RESPONSE;
                end
            end
            STATE_RESPONSE: begin
                o_rsp_valid = !rst;
                if (o_rsp_valid && i_rsp_ready)
                    next_state = STATE_IDLE;
            end
            default: begin
                next_state = STATE_INITIALIZE;
            end
        endcase
    end

endmodule

`endif  // DEBUG_REGISTERS_SV
