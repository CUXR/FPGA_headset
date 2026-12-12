`timescale 1ns/1ps

module HeadsetTimingTop (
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
        .H_RES(H_RES),
        .V_RES(V_RES),
        .DATA_W(DATA_W),
        .OBJECT_ID_W(OBJECT_ID_W)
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