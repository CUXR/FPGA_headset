`ifndef VIEWPORT_TRANSFORM_SV
`define VIEWPORT_TRANSFORM_SV

`timescale 1ns/1ps

module ViewportTransform #(
    parameter int DATA_W      = 18,
    parameter int OBJECT_ID_W = 3,
    parameter int HEIGHT      = 720,
    parameter int WIDTH       = 1280,

    parameter int X_W         = $clog2(WIDTH),
    parameter int Y_W         = $clog2(HEIGHT)
) (
    input  logic clk,
    input  logic rst,

    input  logic signed [DATA_W-1:0] i_vertex_1 [0:1], // Q2.16
    input  logic signed [DATA_W-1:0] i_vertex_2 [0:1], // Q2.16
    input  logic [OBJECT_ID_W-1:0]   i_object_id,
    input  logic [15:0]              i_color,
    input  logic                     i_line_valid,
    output logic                     o_line_ready,

    output logic [X_W-1:0]           o_x_1,
    output logic [Y_W-1:0]           o_y_1,
    output logic [X_W-1:0]           o_x_2,
    output logic [Y_W-1:0]           o_y_2,
    output logic [OBJECT_ID_W-1:0]   o_object_id,
    output logic [15:0]              o_color,
    output logic                     o_line_valid,
    input  logic                     i_line_ready
);

    localparam logic signed [DATA_W:0] ONE = (DATA_W+1)'(1) << 16;

    // -------------------------------------------------------------------------
    // Stage 1 - +/- 1.0
    // -------------------------------------------------------------------------

    // Valid Q2.16 NDC inputs produce unsigned offsets in [0, 131072].
    logic [DATA_W-1:0]        stage1_vertex_1x_offset;
    logic [DATA_W-1:0]        stage1_vertex_1y_offset;
    logic [DATA_W-1:0]        stage1_vertex_2x_offset;
    logic [DATA_W-1:0]        stage1_vertex_2y_offset;
    logic [OBJECT_ID_W-1:0]   stage1_object_id;
    logic [15:0]              stage1_color;
    logic                     stage1_valid;
    logic                     stage1_ready;

    logic [DATA_W-1:0] vertex_1x_offset;
    logic [DATA_W-1:0] vertex_1y_offset;
    logic [DATA_W-1:0] vertex_2x_offset;
    logic [DATA_W-1:0] vertex_2y_offset;

    assign stage1_ready = !stage1_valid || stage2_ready;
    assign o_line_ready = !rst && stage1_ready;

    assign vertex_1x_offset = $unsigned(DATA_W'(
        ONE + $signed({i_vertex_1[0][DATA_W-1], i_vertex_1[0]})));
    assign vertex_1y_offset = $unsigned(DATA_W'(
        ONE - $signed({i_vertex_1[1][DATA_W-1], i_vertex_1[1]})));
    assign vertex_2x_offset = $unsigned(DATA_W'(
        ONE + $signed({i_vertex_2[0][DATA_W-1], i_vertex_2[0]})));
    assign vertex_2y_offset = $unsigned(DATA_W'(
        ONE - $signed({i_vertex_2[1][DATA_W-1], i_vertex_2[1]})));

    always_ff @(posedge clk) begin
        if (rst) begin
            stage1_vertex_1x_offset <= '0;
            stage1_vertex_1y_offset <= '0;
            stage1_vertex_2x_offset <= '0;
            stage1_vertex_2y_offset <= '0;
            stage1_object_id        <= '0;
            stage1_color            <= '0;
            stage1_valid            <= 1'b0;
        end else if (stage1_ready) begin
            stage1_valid <= i_line_valid;
            if (i_line_valid) begin
                stage1_vertex_1x_offset <= vertex_1x_offset;
                stage1_vertex_1y_offset <= vertex_1y_offset;
                stage1_vertex_2x_offset <= vertex_2x_offset;
                stage1_vertex_2y_offset <= vertex_2y_offset;
                stage1_object_id        <= i_object_id;
                stage1_color            <= i_color;
            end
        end
    end

    // -------------------------------------------------------------------------
    // Stage 2 - multiply
    // -------------------------------------------------------------------------

    localparam logic [X_W-1:0] X_SCALE = X_W'(WIDTH-1);
    localparam logic [Y_W-1:0] Y_SCALE = Y_W'(HEIGHT-1);

    localparam int X_PROD_W = DATA_W + X_W;
    localparam int Y_PROD_W = DATA_W + Y_W;

    logic [X_PROD_W-1:0]    stage2_vertex_1x_product;
    logic [Y_PROD_W-1:0]    stage2_vertex_1y_product;
    logic [X_PROD_W-1:0]    stage2_vertex_2x_product;
    logic [Y_PROD_W-1:0]    stage2_vertex_2y_product;
    logic [OBJECT_ID_W-1:0] stage2_object_id;
    logic [15:0]            stage2_color;
    logic                   stage2_valid;
    logic                   stage2_ready;
    
    assign stage2_ready = !stage2_valid || stage3_ready;

    always_ff @(posedge clk) begin
        if (rst) begin
            stage2_vertex_1x_product <= '0;
            stage2_vertex_1y_product <= '0;
            stage2_vertex_2x_product <= '0;
            stage2_vertex_2y_product <= '0;
            stage2_object_id         <= '0;
            stage2_color             <= '0;
            stage2_valid             <= 1'b0;
        end else if (stage2_ready) begin
            stage2_valid <= stage1_valid;
            if (stage1_valid) begin
                stage2_vertex_1x_product <= stage1_vertex_1x_offset * X_SCALE;
                stage2_vertex_1y_product <= stage1_vertex_1y_offset * Y_SCALE;
                stage2_vertex_2x_product <= stage1_vertex_2x_offset * X_SCALE;
                stage2_vertex_2y_product <= stage1_vertex_2y_offset * Y_SCALE;
                stage2_object_id         <= stage1_object_id;
                stage2_color             <= stage1_color;
            end
        end
    end

    // -------------------------------------------------------------------------
    // Stage 3 - round and truncate
    // -------------------------------------------------------------------------

    logic [X_W-1:0]         stage3_x_1;
    logic [Y_W-1:0]         stage3_y_1;
    logic [X_W-1:0]         stage3_x_2;
    logic [Y_W-1:0]         stage3_y_2;
    logic [OBJECT_ID_W-1:0] stage3_object_id;
    logic [15:0]            stage3_color;
    logic                   stage3_valid;
    logic                   stage3_ready;

    // stage 3 empty - accept a vector
    // stage 3 full and output ready - accept a vector
    // stage 3 full and output not ready - do not accept a vector
    assign stage3_ready = !stage3_valid || i_line_ready;

    always_ff @(posedge clk) begin
        if (rst) begin
            stage3_valid     <= 1'b0;
            stage3_x_1       <= '0;
            stage3_y_1       <= '0;
            stage3_x_2       <= '0;
            stage3_y_2       <= '0;
            stage3_object_id <= '0;
            stage3_color     <= '0;
        end else if (stage3_ready) begin
            stage3_valid <= stage2_valid;

            if (stage2_valid) begin
                // Add half a pixel, then remove 16 fractional bits and divide by 2.
                stage3_x_1 <= X_W'(
                    (stage2_vertex_1x_product + X_PROD_W'(65536)) >> 17);
                stage3_y_1 <= Y_W'(
                    (stage2_vertex_1y_product + Y_PROD_W'(65536)) >> 17);
                stage3_x_2 <= X_W'(
                    (stage2_vertex_2x_product + X_PROD_W'(65536)) >> 17);
                stage3_y_2 <= Y_W'(
                    (stage2_vertex_2y_product + Y_PROD_W'(65536)) >> 17);

                // Metadata
                stage3_object_id <= stage2_object_id;
                stage3_color     <= stage2_color;
            end
        end
    end

    // Output
    assign o_x_1 = stage3_x_1;
    assign o_y_1 = stage3_y_1;
    assign o_x_2 = stage3_x_2;
    assign o_y_2 = stage3_y_2;

    assign o_object_id  = stage3_object_id;
    assign o_color      = stage3_color;
    assign o_line_valid = stage3_valid && !rst;

endmodule

`endif // VIEWPORT_TRANSFORM_SV
