`timescale 1ns/1ps

`ifndef CDC_HANDSHAKE_SV
`define CDC_HANDSHAKE_SV

module CDCHandshake (
    input  logic src_clk,
    input  logic src_rst,
    input  logic i_src_valid,
    input  logic dst_clk,
    input  logic dst_rst,
    output logic o_dst_valid,
    input  logic i_dst_ready
);
    logic req_toggle;
    (* ASYNC_REG = "TRUE" *) logic [1:0] req_sync;
    logic accepted_toggle;

    always_ff @(posedge src_clk or posedge src_rst) begin
        if (src_rst)
            req_toggle <= 1'b0;
        else if (i_src_valid)
            req_toggle <= !req_toggle;
    end

    always_ff @(posedge dst_clk or posedge dst_rst) begin
        if (dst_rst) begin
            req_sync        <= '0;
            accepted_toggle <= 1'b0;
        end else begin
            req_sync <= {req_sync[0], req_toggle};
            if (o_dst_valid && i_dst_ready)
                accepted_toggle <= req_sync[1];
        end
    end

    assign o_dst_valid = !dst_rst && (req_sync[1] != accepted_toggle);
endmodule

`endif
