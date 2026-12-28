`ifndef UART_TX_SV
`define UART_TX_SV

`timescale 1ns/1ps

module UartTx#(
    parameter int CLK_HZ = 100_000_000,
    parameter int BAUD   = 1_000_000
) (
    input  logic       clk,
    input  logic       rst,

    input  logic [7:0] i_data,
    input  logic       i_data_valid,
    output logic       o_data_ready,

    output logic       o_tx
);
    localparam int CLKS_PER_BIT = (BAUD > 0) ? CLK_HZ / BAUD : 0;
    localparam int COUNT_W = (CLKS_PER_BIT > 1) ? $clog2(CLKS_PER_BIT) : 1;

    // Control signals
    logic reset_baud_counter;
    logic reset_data_counter;
    logic tx_start;
    logic tx_data;

    // Status signals
    logic baud_count_full;
    logic data_count_full;

    // Data register
    logic [7:0] data;

    always_ff @(posedge clk) begin
        if (rst) begin
            data <= '0;
        end else if (i_data_valid && o_data_ready) begin
            data <= i_data;
        end
    end

    always_comb begin
        o_tx = 1'b1;

        if (tx_start) begin
            o_tx = 1'b0;
        end else if (tx_data) begin
            o_tx = data[data_counter];
        end
    end

    // Baud counter
    logic [COUNT_W-1:0] baud_counter;

    always_ff @(posedge clk) begin
        if (rst || reset_baud_counter) begin
            baud_counter <= '0;
        end else begin
            baud_counter <= baud_counter + 1'b1;
        end
    end

    assign baud_count_full = (baud_counter == COUNT_W'(CLKS_PER_BIT - 1));

    // Data counter
    logic [2:0] data_counter;

    always_ff @(posedge clk) begin
        if (rst || reset_data_counter) begin
            data_counter <= '0;
        end else if (tx_data && baud_count_full) begin
            data_counter <= data_counter + 1'b1;
        end
    end

    assign data_count_full = (data_counter == 3'd7);

    // -------------------------------------------------------------------------
    // FSM
    // -------------------------------------------------------------------------

    localparam logic [1:0] STATE_IDLE  = 2'b00;
    localparam logic [1:0] STATE_START = 2'b01;
    localparam logic [1:0] STATE_DATA  = 2'b10;
    localparam logic [1:0] STATE_STOP  = 2'b11;

    logic [1:0] state;
    logic [1:0] next_state;

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= STATE_IDLE;
        end else begin
            state <= next_state;
        end
    end

    always_comb begin
        next_state         = state;

        reset_baud_counter = 1'b0;
        reset_data_counter = 1'b0;
        tx_start           = 1'b0;
        tx_data            = 1'b0;

        o_data_ready       = 1'b0;

        case (state)
            STATE_IDLE: begin
                o_data_ready       = !rst;
                reset_baud_counter = 1'b1;
                reset_data_counter = 1'b1;

                if (i_data_valid && o_data_ready) begin
                    next_state         = STATE_START;
                end
            end
            STATE_START: begin
                tx_start = 1'b1;

                if (baud_count_full) begin
                    next_state         = STATE_DATA;
                    reset_baud_counter = 1'b1;
                    reset_data_counter = 1'b1;
                end
            end
            STATE_DATA: begin
                tx_data = 1'b1;

                if (baud_count_full) begin
                    reset_baud_counter = 1'b1;
                    if (data_count_full) begin
                        next_state = STATE_STOP;
                    end
                end
            end
            STATE_STOP: begin
                if (baud_count_full) begin
                    next_state         = STATE_IDLE;
                    reset_baud_counter = 1'b1;
                end
            end
            default: begin
                next_state = STATE_IDLE;
                reset_baud_counter = 1'b1;
            end
        endcase
    end

endmodule

`endif // UART_TX_SV
