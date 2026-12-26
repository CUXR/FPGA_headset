`ifndef ANGLE_TO_SIN_COS_SV
`define ANGLE_TO_SIN_COS_SV

`timescale 1ns/1ps

module AngleToSinCos #(
    parameter int DATA_W  = 18,
    parameter int FRAC_W  = 10,
    parameter int ANGLE_W = 12,
    parameter int SIN_W   = FRAC_W + 2,
    parameter int ADDR_W  = ANGLE_W - 2
) (
    input  logic clk,
    input  logic rst,

    input  logic                     i_angle_valid,
    output logic                     o_angle_ready,
    input  logic [ANGLE_W-1:0]       i_angle,

    output logic                     o_sin_cos_valid,
    input  logic                     i_sin_cos_ready,
    output logic signed [DATA_W-1:0] o_sin,
    output logic signed [DATA_W-1:0] o_cos
);
    localparam logic signed [DATA_W-1:0] ONE = DATA_W'(1 << FRAC_W);

    logic [ADDR_W:0]   reflected;

    logic [1:0]        stage0_quadrant;
    logic [ADDR_W-1:0] stage0_sin_addr;
    logic [ADDR_W-1:0] stage0_cos_addr;
    logic              stage0_cos_90;

    assign reflected = (ADDR_W + 1)'(1 << ADDR_W) - {1'b0, i_angle[ADDR_W-1:0]};

    assign stage0_quadrant = i_angle[ANGLE_W-1:ADDR_W];
    assign stage0_sin_addr = i_angle[ADDR_W-1:0];
    assign stage0_cos_addr = reflected[ADDR_W-1:0];
    assign stage0_cos_90   = reflected[ADDR_W];

    // Stage 1
    logic              stage1_valid;
    logic              stage1_ready;
    logic [1:0]        stage1_quadrant;
    logic [ADDR_W-1:0] stage1_sin_addr;
    logic [ADDR_W-1:0] stage1_cos_addr;
    logic              stage1_cos_90;

    assign stage1_ready  = !stage1_valid || stage2_ready;
    assign o_angle_ready = !rst && stage1_ready;

    always_ff @(posedge clk) begin
        if (rst) begin
            stage1_valid    <= 1'b0;
            stage1_sin_addr <= '0;
            stage1_cos_addr <= '0;
            stage1_quadrant <= '0;
            stage1_cos_90   <= 1'b0;
        end else if (stage1_ready) begin
            stage1_valid <= i_angle_valid;

            if (i_angle_valid) begin
                stage1_quadrant <= stage0_quadrant;
                stage1_sin_addr <= stage0_sin_addr;
                stage1_cos_addr <= stage0_cos_addr;
                stage1_cos_90   <= stage0_cos_90;
            end
        end
    end

    // Stage 2
    logic                    stage2_valid;
    logic                    stage2_ready;
    logic [1:0]              stage2_quadrant;
    logic signed [SIN_W-1:0] stage2_sin_data;
    logic signed [SIN_W-1:0] stage2_cos_data;
    logic                    stage2_cos_90;

    logic stage2_read_en;

    assign stage2_ready   = !stage2_valid || stage3_ready;
    assign stage2_read_en = !rst && stage1_valid && stage2_ready;

    TrigMemory#(
        .ANGLE_W (ANGLE_W),
        .FRAC_W  (FRAC_W),
        .SIN_W   (SIN_W),
        .ADDR_W  (ADDR_W)
    ) trig_mem (
        .clk             (clk),
        .rst             (rst),

        .i_sin_read_en   (stage2_read_en),
        .i_sin_read_addr (stage1_sin_addr),
        .o_sin_data      (stage2_sin_data),
        .o_sin_valid     (),

        .i_cos_read_en   (stage2_read_en),
        .i_cos_read_addr (stage1_cos_addr),
        .o_cos_data      (stage2_cos_data),
        .o_cos_valid     ()
    );

    always_ff @(posedge clk) begin
        if (rst) begin
            stage2_valid    <= 1'b0;
            stage2_quadrant <= '0;
            stage2_cos_90   <= 1'b0;
        end else if (stage2_ready) begin
            stage2_valid <= stage1_valid;

            if (stage1_valid) begin
                stage2_quadrant <= stage1_quadrant;
                stage2_cos_90   <= stage1_cos_90;
            end
        end
    end

    // Stage 3
    logic                     stage3_valid;
    logic                     stage3_ready;
    logic signed [DATA_W-1:0] sin_magnitude;
    logic signed [DATA_W-1:0] cos_magnitude;

    assign stage3_ready = !stage3_valid || i_sin_cos_ready;
    assign o_sin_cos_valid = !rst && stage3_valid;

    assign sin_magnitude = DATA_W'($signed(stage2_sin_data));
    assign cos_magnitude = stage2_cos_90
                         ? ONE : DATA_W'($signed(stage2_cos_data));

    always_ff @(posedge clk) begin
        if (rst) begin
            stage3_valid <= 1'b0;
            o_sin        <= '0;
            o_cos        <= '0;
        end else if (stage3_ready) begin
            stage3_valid <= stage2_valid;

            if (stage2_valid) begin
                case (stage2_quadrant)
                    2'd0: begin
                        o_sin <= sin_magnitude;
                        o_cos <= cos_magnitude;
                    end
                    2'd1: begin
                        o_sin <= cos_magnitude;
                        o_cos <= -sin_magnitude;
                    end
                    2'd2: begin
                        o_sin <= -sin_magnitude;
                        o_cos <= -cos_magnitude;
                    end
                    2'd3: begin
                        o_sin <= -cos_magnitude;
                        o_cos <= sin_magnitude;
                    end
                endcase
            end
        end
    end


endmodule

`endif // ANGLE_TO_SIN_COS_SV
