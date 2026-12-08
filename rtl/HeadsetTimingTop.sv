// Wrapper for synthesis and timing analysis with a 100 MHz board clock.

`include "HeadsetTop.sv"

`timescale 1ns/1ps

module HeadsetTimingTop (
    input  logic        clk_100,
    input  logic        rst_n,  // Off-chip reset button (active low)
    output logic [15:0] result_check,
    output logic        result_valid,
    output logic        frame_ready
);
    localparam int DATA_W = 18;
    localparam int OBJECT_ID_W = 3;
    localparam int H_RES = 1280;
    localparam int V_RES = 720;
    localparam int X_W = $clog2(H_RES);
    localparam int Y_W = $clog2(V_RES);

    logic clk_200;
    logic rst;
    logic clock_locked;
    logic clock_reset;
    logic core_rst = 1'b1;

    // The board button is active low; internal resets are active high.
    assign rst = !rst_n;

    clk_wiz_100_200 clock_wizard (
        .clk_out1 (clk_200),
        .reset    (rst),
        .locked   (clock_locked),
        .clk_in1  (clk_100)
    );

    // Assert reset asynchronously; release it on the generated clock.
    assign clock_reset = rst || !clock_locked;

    (* ASYNC_REG = "TRUE" *) logic [1:0] reset_sync = 2'b11;

    always_ff @(posedge clk_200 or posedge clock_reset) begin
        if (clock_reset) begin
            reset_sync <= 2'b11;
        end else begin
            reset_sync <= {reset_sync[0], 1'b0};
        end
    end

    // Separate distribution register so Vivado can replicate the reset driver.
    // Only the synchronizer above needs ASYNC_REG.
    always_ff @(posedge clk_200 or posedge clock_reset) begin
        if (clock_reset) begin
            core_rst <= 1'b1;
        end else begin
            core_rst <= reset_sync[1];
        end
    end

    logic [X_W-1:0] pixel_x;
    logic [Y_W-1:0] pixel_y;
    logic [OBJECT_ID_W-1:0] pixel_object_id;
    logic [15:0]    pixel_color;
    logic           pixel_valid;
    logic [15:0]    next_result_check;

    HeadsetTop #(
        .H_RES(H_RES),
        .V_RES(V_RES),
        .DATA_W(DATA_W),
        .OBJECT_ID_W(OBJECT_ID_W)
    ) headset_top (
        .clk              (clk_200),
        .rst              (core_rst),
        .i_frame_valid    (!core_rst),
        .o_frame_ready    (frame_ready),
        .o_pixel_x        (pixel_x),
        .o_pixel_y        (pixel_y),
        .o_pixel_object_id(pixel_object_id),
        .o_pixel_color    (pixel_color),
        .o_pixel_valid    (pixel_valid),
        .i_pixel_ready    (1'b1)
    );

    // Fold every output data bit into a small, observable result.
    always_comb begin
        next_result_check = pixel_color;
        for (int bit_index = 0; bit_index < X_W; bit_index ++) begin
            next_result_check[bit_index % 16] ^= pixel_x[bit_index];
        end
        for (int bit_index = 0; bit_index < Y_W; bit_index ++) begin
            next_result_check[(X_W + bit_index) % 16] ^= pixel_y[bit_index];
        end
        for (int bit_index = 0; bit_index < OBJECT_ID_W; bit_index ++) begin
            next_result_check[bit_index % 16] ^= pixel_object_id[bit_index];
        end
    end

    always_ff @(posedge clk_200) begin
        if (core_rst) begin
            result_check <= '0;
            result_valid <= 1'b0;
        end else begin
            result_valid <= pixel_valid;
            if (pixel_valid) begin
                result_check <= next_result_check;
            end
        end
    end
endmodule
