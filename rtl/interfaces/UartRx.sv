`ifndef UART_RX_SV
`define UART_RX_SV

`timescale 1ns/1ps

module UartRx#(
    parameter int CLK_HZ = 100_000_000,
    parameter int BAUD   = 1_000_000
) (
    input  logic       clk,
    input  logic       rst,

    input  logic       i_rx,

    output logic [7:0] o_data,
    output logic       o_data_valid,
    output logic       o_framing_error
);
    localparam int CLKS_PER_BIT = CLK_HZ / BAUD;
    localparam int COUNT_W = $clog2(CLKS_PER_BIT);

    localparam logic [2:0] STATE_WAIT_IDLE = 3'b000;
    localparam logic [2:0] STATE_IDLE      = 3'b001;
    localparam logic [2:0] STATE_START     = 3'b010;
    localparam logic [2:0] STATE_DATA      = 3'b011;
    localparam logic [2:0] STATE_STOP      = 3'b100;

    (* ASYNC_REG = "TRUE" *) logic rx_sync_1;
    (* ASYNC_REG = "TRUE" *) logic rx_sync_2;
    logic rx;

    always_ff @(posedge clk) begin
        if (rst) begin
            rx_sync_1 <= 1'b1;
            rx_sync_2 <= 1'b1;
        end else begin
            rx_sync_1 <= i_rx;
            rx_sync_2 <= rx_sync_1;
        end
    end

    assign rx = rx_sync_2;

    logic [2:0] state;
    logic [2:0] next_state;

    // Control signals
    logic       reset_baud_counter;
    logic       data_counter_start;
    logic       data_counter_en;

    // Status signals
    logic       baud_count_half;
    logic       baud_count_full;

    // Baud counter
    logic [COUNT_W-1:0] baud_counter;

    always_ff @(posedge clk) begin
        if (rst || reset_baud_counter) begin
            baud_counter <= '0;
        end else begin
            baud_counter <= baud_counter + 1'b1;
        end
    end

    assign baud_count_half = (baud_counter == COUNT_W'(CLKS_PER_BIT / 2 - 1));
    assign baud_count_full = (baud_counter == COUNT_W'(CLKS_PER_BIT - 1));

    // Data counter
    logic [2:0] data_counter;

    always_ff @(posedge clk) begin
        if (rst || data_counter_start) begin
            data_counter <= '0;
            o_data       <= '0;
        end else if (data_counter_en && baud_count_full) begin
            data_counter         <= data_counter + 1'b1;
            o_data[data_counter] <= rx;
        end
    end

    // -------------------------------------------------------------------------
    // FSM
    // -------------------------------------------------------------------------

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= STATE_WAIT_IDLE;
        end else begin
            state <= next_state;
        end
    end

    always_comb begin
        next_state         = state;
        reset_baud_counter = 1'b0;
        data_counter_start = 1'b0;
        data_counter_en    = 1'b0;

        o_data_valid       = 1'b0;
        o_framing_error    = 1'b0;

        case (state)
            STATE_WAIT_IDLE: begin
                if (rx == 1'b1) begin
                    next_state = STATE_IDLE;
                end
            end
            STATE_IDLE: begin
                if (rx == 1'b0) begin
                    next_state         = STATE_START;
                    reset_baud_counter = 1'b1;
                end
            end
            STATE_START: begin
                if (baud_count_half) begin
                    reset_baud_counter = 1'b1;
                    if (rx == 1'b0) begin
                        next_state         = STATE_DATA;
                        data_counter_start = 1'b1;
                    end else begin
                        next_state = STATE_IDLE;
                    end
                end
            end
            STATE_DATA: begin
                data_counter_en = 1'b1;

                if (baud_count_full) begin
                    reset_baud_counter = 1'b1;
                    if (data_counter == 3'd7)
                        next_state = STATE_STOP;
                end
            end
            STATE_STOP: begin
                if (baud_count_full) begin
                    reset_baud_counter = 1'b1;
                    if (rx == 1'b1) begin
                        next_state = STATE_IDLE;
                        o_data_valid = 1'b1;
                    end else begin
                        next_state      = STATE_WAIT_IDLE;
                        o_framing_error = 1'b1;
                    end
                end
            end
            default: begin
                next_state = STATE_WAIT_IDLE;
                reset_baud_counter = 1'b1;
            end
        endcase
    end

endmodule

`endif // UART_RX_SV
