`timescale 1ns/1ps

`ifndef RESET_SYNC_SV
`define RESET_SYNC_SV

module ResetSync #(
    parameter int STAGES = 2  // Must be at least 2.
) (
    input  logic clk,
    input  logic i_rst,
    output logic o_rst
);
    (* ASYNC_REG = "TRUE" *) logic [STAGES-1:0] sync_regs = '1;

    always_ff @(posedge clk or posedge i_rst) begin
        if (i_rst)
            sync_regs <= '1;
        else
            sync_regs <= {sync_regs[STAGES-2:0], 1'b0};
    end

    assign o_rst = sync_regs[STAGES-1];
endmodule

`endif  // RESET_SYNC_SV
