`ifndef PERSPECTIVE_DIVIDE_SV
`define PERSPECTIVE_DIVIDE_SV

`timescale 1ns/1ps

module PerspectiveDivide #(
    parameter int DATA_W      = 18,
    parameter int FRAC_W      = 10,
    parameter int OBJECT_ID_W = 3
) (
    input  logic clk,
    input  logic rst,

    input  logic signed [DATA_W-1:0] i_vertex_1 [0:3],
    input  logic signed [DATA_W-1:0] i_vertex_2 [0:3],
    input  logic [OBJECT_ID_W-1:0]   i_object_id,
    input  logic [15:0]              i_color,
    input  logic                     i_line_valid,
    output logic                     o_line_ready,

    // [17] |  [16]   |   [15:0]
    // sign | integer | fractional
    output logic signed [DATA_W-1:0] o_vertex_1 [0:2], // Q2.16
    output logic signed [DATA_W-1:0] o_vertex_2 [0:2], // Q2.16
    output logic [OBJECT_ID_W-1:0]   o_object_id,
    output logic [15:0]              o_color,
    output logic                     o_line_valid,
    input  logic                     i_line_ready
);

    // -------------------------------------------------------------------------
    // Stage 1 - dividers
    // -------------------------------------------------------------------------

    logic [2:0]             stage1_vertex1_divisor_ready;
    logic [2:0]             stage1_vertex2_divisor_ready;
    logic [2:0]             stage1_vertex1_dividend_ready;
    logic [2:0]             stage1_vertex2_dividend_ready;
    logic [2:0]             stage1_vertex1_output_valid;
    logic [2:0]             stage1_vertex2_output_valid;
    logic                   stage1_input_valid;
    logic                   stage1_divider_ready;
    logic [39:0]            stage1_divider_result [0:5];
    logic [OBJECT_ID_W-1:0] stage1_object_id;
    logic [15:0]            stage1_color;
    logic                   stage1_valid;
    logic                   stage1_ready;

    // Submit the line to all operand channels together.
    assign stage1_ready = i_line_ready &&
                          (&stage1_vertex1_divisor_ready) && (&stage1_vertex2_divisor_ready) &&
                          (&stage1_vertex1_dividend_ready) && (&stage1_vertex2_dividend_ready);
    assign o_line_ready = !rst && stage1_ready;
    assign stage1_input_valid = i_line_valid && o_line_ready;

    // Consume all six results together.
    assign stage1_valid = !rst && (&stage1_vertex1_output_valid) && (&stage1_vertex2_output_valid);
    assign stage1_divider_ready = stage2_ready && stage1_valid;

    div_s18_meta vertex1_x_div (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage1_input_valid),
        .s_axis_divisor_tready  (stage1_vertex1_divisor_ready[0]),
        .s_axis_divisor_tdata   (i_vertex_1[3]),
        .s_axis_dividend_tvalid (stage1_input_valid),
        .s_axis_dividend_tready (stage1_vertex1_dividend_ready[0]),
        .s_axis_dividend_tuser  ({i_object_id, i_color}),
        .s_axis_dividend_tdata  (i_vertex_1[0]),
        .m_axis_dout_tvalid     (stage1_vertex1_output_valid[0]),
        .m_axis_dout_tready     (stage1_divider_ready),
        .m_axis_dout_tuser      ({stage1_object_id, stage1_color}),
        .m_axis_dout_tdata      (stage1_divider_result[0])
    );

    div_s18 vertex1_y_div (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage1_input_valid),
        .s_axis_divisor_tready  (stage1_vertex1_divisor_ready[1]),
        .s_axis_divisor_tdata   (i_vertex_1[3]),
        .s_axis_dividend_tvalid (stage1_input_valid),
        .s_axis_dividend_tready (stage1_vertex1_dividend_ready[1]),
        .s_axis_dividend_tdata  (i_vertex_1[1]),
        .m_axis_dout_tvalid     (stage1_vertex1_output_valid[1]),
        .m_axis_dout_tready     (stage1_divider_ready),
        .m_axis_dout_tdata      (stage1_divider_result[1])
    );

    div_s18 vertex1_z_div (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage1_input_valid),
        .s_axis_divisor_tready  (stage1_vertex1_divisor_ready[2]),
        .s_axis_divisor_tdata   (i_vertex_1[3]),
        .s_axis_dividend_tvalid (stage1_input_valid),
        .s_axis_dividend_tready (stage1_vertex1_dividend_ready[2]),
        .s_axis_dividend_tdata  (i_vertex_1[2]),
        .m_axis_dout_tvalid     (stage1_vertex1_output_valid[2]),
        .m_axis_dout_tready     (stage1_divider_ready),
        .m_axis_dout_tdata      (stage1_divider_result[2])
    );

    div_s18 vertex2_x_div (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage1_input_valid),
        .s_axis_divisor_tready  (stage1_vertex2_divisor_ready[0]),
        .s_axis_divisor_tdata   (i_vertex_2[3]),
        .s_axis_dividend_tvalid (stage1_input_valid),
        .s_axis_dividend_tready (stage1_vertex2_dividend_ready[0]),
        .s_axis_dividend_tdata  (i_vertex_2[0]),
        .m_axis_dout_tvalid     (stage1_vertex2_output_valid[0]),
        .m_axis_dout_tready     (stage1_divider_ready),
        .m_axis_dout_tdata      (stage1_divider_result[3])
    );

    div_s18 vertex2_y_div (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage1_input_valid),
        .s_axis_divisor_tready  (stage1_vertex2_divisor_ready[1]),
        .s_axis_divisor_tdata   (i_vertex_2[3]),
        .s_axis_dividend_tvalid (stage1_input_valid),
        .s_axis_dividend_tready (stage1_vertex2_dividend_ready[1]),
        .s_axis_dividend_tdata  (i_vertex_2[1]),
        .m_axis_dout_tvalid     (stage1_vertex2_output_valid[1]),
        .m_axis_dout_tready     (stage1_divider_ready),
        .m_axis_dout_tdata      (stage1_divider_result[4])
    );

    div_s18 vertex2_z_div (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage1_input_valid),
        .s_axis_divisor_tready  (stage1_vertex2_divisor_ready[2]),
        .s_axis_divisor_tdata   (i_vertex_2[3]),
        .s_axis_dividend_tvalid (stage1_input_valid),
        .s_axis_dividend_tready (stage1_vertex2_dividend_ready[2]),
        .s_axis_dividend_tdata  (i_vertex_2[2]),
        .m_axis_dout_tvalid     (stage1_vertex2_output_valid[2]),
        .m_axis_dout_tready     (stage1_divider_ready),
        .m_axis_dout_tdata      (stage1_divider_result[5])
    );

    // -------------------------------------------------------------------------
    // Stage 2 - convert to Q2.16 and register the output
    // -------------------------------------------------------------------------

    logic signed [DATA_W-1:0] stage2_vertex_1 [0:2];
    logic signed [DATA_W-1:0] stage2_vertex_2 [0:2];
    logic [OBJECT_ID_W-1:0]   stage2_object_id;
    logic [15:0]              stage2_color;
    logic                     stage2_valid;
    logic                     stage2_ready;

    logic signed [DATA_W-1:0] stage2_next_vertex_1 [0:2];
    logic signed [DATA_W-1:0] stage2_next_vertex_2 [0:2];
    logic signed [17:0]       stage2_whole [0:5];
    logic signed [17:0]       stage2_fraction [0:5];

    // stage 2 empty - accept a line
    // stage 2 full and output ready - accept a line
    // stage 2 full and output not ready - do not accept a line
    assign stage2_ready = !stage2_valid || i_line_ready;

    // The AMD divider is kinda stupid. You gotta add the fractional part back
    // to the whole part after.
    always_comb begin
        for (int i = 0; i < 6; i++) begin
            stage2_whole[i] = $signed(stage1_divider_result[i][34:17]);
            stage2_fraction[i] = {stage1_divider_result[i][16], stage1_divider_result[i][16:0]};
        end

        for (int i = 0; i < 3; i++) begin
            stage2_next_vertex_1[i] = (stage2_whole[i] <<< 16) + stage2_fraction[i];
            stage2_next_vertex_2[i] = (stage2_whole[i+3] <<< 16) + stage2_fraction[i+3];
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            stage2_valid     <= 1'b0;
            stage2_object_id <= '0;
            stage2_color     <= '0;
            for (int i = 0; i < 3; i++) begin
                stage2_vertex_1[i] <= '0;
                stage2_vertex_2[i] <= '0;
            end
        end else if (stage2_ready) begin
            stage2_valid <= stage1_valid;
            if (stage1_valid) begin
                stage2_object_id <= stage1_object_id;
                stage2_color     <= stage1_color;
                for (int i = 0; i < 3; i++) begin
                    stage2_vertex_1[i] <= stage2_next_vertex_1[i];
                    stage2_vertex_2[i] <= stage2_next_vertex_2[i];
                end
            end
        end
    end

    // Output
    assign o_vertex_1[0] = stage2_vertex_1[0];
    assign o_vertex_1[1] = stage2_vertex_1[1];
    assign o_vertex_1[2] = stage2_vertex_1[2];

    assign o_vertex_2[0] = stage2_vertex_2[0];
    assign o_vertex_2[1] = stage2_vertex_2[1];
    assign o_vertex_2[2] = stage2_vertex_2[2];

    assign o_object_id = stage2_object_id;
    assign o_color     = stage2_color;
    assign o_line_valid = stage2_valid && !rst;

endmodule

`endif // PERSPECTIVE_DIVIDE_SV
