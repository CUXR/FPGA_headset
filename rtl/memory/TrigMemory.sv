`ifndef TRIG_MEMORY_SV
`define TRIG_MEMORY_SV

`timescale 1ns/1ps

module TrigMemory #(
    parameter int ANGLE_W = 12,
    parameter int FRAC_W  = 10,
    parameter int SIN_W   = FRAC_W + 2,
    parameter int ADDR_W  = ANGLE_W - 2,
    parameter MEM_FILE    = "quarter_sin.mem"
) (
    input logic clk,
    input logic rst,

    input  logic                    i_sin_read_en,
    input  logic [ADDR_W-1:0]       i_sin_read_addr,
    output logic signed [SIN_W-1:0] o_sin_data,
    output logic                    o_sin_valid,

    input  logic                    i_cos_read_en,
    input  logic [ADDR_W-1:0]       i_cos_read_addr,
    output logic signed [SIN_W-1:0] o_cos_data,
    output logic                    o_cos_valid
);

    localparam int TABLE_DEPTH = 1 << ADDR_W;

    (* rom_style = "block" *) logic signed [SIN_W-1:0] sin_table [0:TABLE_DEPTH-1];

    initial begin
        $readmemh(MEM_FILE, sin_table);
    end

    always_ff @(posedge clk) begin
        if (!rst && i_sin_read_en)
            o_sin_data <= sin_table[i_sin_read_addr];
        if (!rst && i_cos_read_en)
            o_cos_data <= sin_table[i_cos_read_addr];

        if (rst) begin
            o_sin_valid <= 1'b0;
            o_cos_valid <= 1'b0;
        end else begin
            o_sin_valid <= i_sin_read_en;
            o_cos_valid <= i_cos_read_en;
        end
    end

endmodule

`endif // TRIG_MEMORY_SV
