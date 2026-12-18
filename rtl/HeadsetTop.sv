`timescale 1ns/1ps

module HeadsetTop (
    input  logic        clk_100, // Off-chip
    input  logic        rst_n,   // Off-chip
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
    localparam int READ_FIFO_DEPTH = 512;
    localparam int READ_FIFO_COUNT_W = $clog2(READ_FIFO_DEPTH + 1);

    logic clk_200;
    logic rst;
    logic clk_200_locked;

    // clk_200 generator
    clk_wiz_100_200 clock_wizard (
        .clk_out1 (clk_200),
        .reset    (rst),
        .locked   (clk_200_locked),
        .clk_in1  (clk_100)
    );

    RendererTop #(
        .H_RES       (H_RES),
        .V_RES       (V_RES),
        .DATA_W      (DATA_W),
        .OBJECT_ID_W (OBJECT_ID_W)
    ) headset_top (
        .clk              (clk_200),
        .rst              (),
        .i_frame_valid    (),
        .o_frame_ready    (),
        .o_pixel_x        (),
        .o_pixel_y        (),
        .o_pixel_object_id(),
        .o_pixel_color    (),
        .o_pixel_valid    (),
        .i_pixel_ready    ()
    );

    // FIFO

    // FrameBuffer
    FrameBuffer #(
        .H_RES             (H_RES),
        .V_RES             (V_RES),
        .X_W               (X_W),
        .Y_W               (Y_W),
        .READ_FIFO_DEPTH   (READ_FIFO_DEPTH),
        .READ_FIFO_COUNT_W (READ_FIFO_COUNT_W)
    ) frame_buffer (
        .clk             (),
        .rst             (),

        .i_pixel_valid   (),
        .o_pixel_ready   (),
        .i_pixel_x       (),
        .i_pixel_y       (),
        .i_pixel_color   (),
        .i_pixel_eof     (),

        .o_display_valid (),
        .i_display_ready (),
        .o_display_data  (),
        .i_display_count (),

        .o_ddr_valid     (),
        .i_ddr_ready     (),
        .o_ddr_read      (),
        .o_ddr_addr      (),
        .o_ddr_data      (),
        .o_ddr_mask      (),

        .i_ddr_rd_data   (),
        .i_ddr_rd_valid  (),

        .o_frame_start   (),
        .o_missed_frame  ()
    );

    // FIFO

    HDMI_BLOCK hdmi_block (
        .clk_100         (),
        .TMDS_Clk_p      (),
        .TMDS_Clk_n      (),
        .TMDS_Data_p     (),
        .TMDS_Data_n     (),
        .pix_clk         (),
        .pix_aresetn     (),
        .video_in_tdata  (),
        .video_in_tvalid (),
        .video_in_tready (),
        .video_in_tlast  (),
        .video_in_tuser  ()
    );

endmodule
