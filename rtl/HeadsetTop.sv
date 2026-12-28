`timescale 1ns/1ps

module HeadsetTop (
    input  logic        clk_100, // Off-chip
    input  logic        rst_n,   // Off-chip

    // DDR3 interface
    output logic [13:0] ddr3_addr,
    output logic [2:0]  ddr3_ba,
    output logic        ddr3_cas_n,
    output logic [0:0]  ddr3_ck_n,
    output logic [0:0]  ddr3_ck_p,
    output logic [0:0]  ddr3_cke,
    output logic        ddr3_ras_n,
    output logic        ddr3_reset_n,
    output logic        ddr3_we_n,
    inout  wire [15:0]  ddr3_dq,
    inout  wire [1:0]   ddr3_dqs_n,
    inout  wire [1:0]   ddr3_dqs_p,
    output logic [0:0]  ddr3_cs_n,
    output logic [1:0]  ddr3_dm,
    output logic [0:0]  ddr3_odt,

    // HDMI interface
    output logic        TMDS_Clk_p,
    output logic        TMDS_Clk_n,
    output logic [2:0]  TMDS_Data_p,
    output logic [2:0]  TMDS_Data_n,

    // Validation
    output logic [7:0]  led,

    // UART
    input  logic        usb_rx,
    output logic        usb_tx
);
    localparam int DATA_W = 18;
    localparam int FRAC_W = 10;
    localparam int ANGLE_W = 12;
    localparam logic [31:0] CAMERA_SPIN_STEP = 32'd2;
    localparam int OBJECT_ID_W = 3;
    localparam int H_RES = 1280;
    localparam int V_RES = 720;
    localparam int X_W = $clog2(H_RES);
    localparam int Y_W = $clog2(V_RES);
    localparam int READ_FIFO_DEPTH = 512;
    localparam int READ_FIFO_COUNT_W = $clog2(READ_FIFO_DEPTH + 1);

    logic clk_100_internal;
    logic clk_200;
    logic rst;
    logic clk_200_locked;

    assign rst = !rst_n;

    // clk_200 generator
    clk_wiz_100_200 clock_wizard (
        .clk_out1 (clk_100_internal),
        .clk_out2 (clk_200),
        .reset    (rst),
        .locked   (clk_200_locked),
        .clk_in1  (clk_100)
    );

    logic                   renderer_eof;
    logic [X_W-1:0]         renderer_pixel_x;
    logic [Y_W-1:0]         renderer_pixel_y;
    logic [OBJECT_ID_W-1:0] renderer_pixel_object_id;
    logic [15:0]            renderer_pixel_color;
    logic                   renderer_pixel_valid;
    logic                   renderer_pixel_ready;
    logic                   renderer_frame_valid;
    logic                   renderer_frame_ready;

    logic renderer_rst;
    logic [31:0] camera_spin_phase;
    wire [ANGLE_W-1:0] camera_angle [0:2];

    assign camera_angle[0] = '0;
    assign camera_angle[1] = camera_spin_phase[31 -: ANGLE_W];
    assign camera_angle[2] = '0;

    always_ff @(posedge clk_200) begin
        if (renderer_rst)
            camera_spin_phase <= '0;
        else
            camera_spin_phase <= camera_spin_phase + CAMERA_SPIN_STEP;
    end

    logic [40:0] renderer_fifo_din;
    logic        renderer_fifo_wr_en;
    logic        renderer_fifo_full;
    logic        renderer_fifo_wr_rst_busy;

    logic [40:0] renderer_fifo_dout;
    logic        renderer_fifo_rd_en;
    logic        renderer_fifo_empty;
    logic        renderer_fifo_rd_rst_busy;

    logic renderer_fifo_rst;

    RendererTop #(
        .H_RES       (H_RES),
        .V_RES       (V_RES),
        .DATA_W      (DATA_W),
        .FRAC_W      (FRAC_W),
        .ANGLE_W     (ANGLE_W),
        .OBJECT_ID_W (OBJECT_ID_W)
    ) renderer_top (
        .clk               (clk_200),
        .rst               (renderer_rst),
        .i_frame_valid     (renderer_frame_valid),
        .o_frame_ready     (renderer_frame_ready),
        .i_camera_angle    (camera_angle),
        .o_pixel_x         (renderer_pixel_x),
        .o_pixel_y         (renderer_pixel_y),
        .o_pixel_object_id (renderer_pixel_object_id),
        .o_pixel_color     (renderer_pixel_color),
        .o_pixel_valid     (renderer_pixel_valid),
        .o_pixel_eof       (renderer_eof),
        .i_pixel_ready     (renderer_pixel_ready)
    );

    assign renderer_fifo_din = {
        renderer_eof, 
        renderer_pixel_x, 
        renderer_pixel_y, 
        renderer_pixel_object_id,
        renderer_pixel_color };

    assign renderer_fifo_wr_en  = 
        renderer_pixel_valid && renderer_pixel_ready;

    assign renderer_pixel_ready = 
        !renderer_rst && !renderer_fifo_full && !renderer_fifo_wr_rst_busy;


    logic         ui_clk;
    logic         ui_clk_rst;
    logic         ddr_rst;
    logic         ddr_init_done;
    logic         fb_rst;
    logic         frame_pipeline_reset;

    ResetSync #(.STAGES(8)) renderer_fifo_reset_sync (
        .clk   (ui_clk),
        .i_rst (rst || !clk_200_locked || ui_clk_rst),
        .o_rst (renderer_fifo_rst)
    );

    // FIFO
    renderer_fifo renderer_fifo (
        .rst         (renderer_fifo_rst),
        .wr_clk      (clk_200),
        .rd_clk      (ui_clk),
        .din         (renderer_fifo_din),
        .wr_en       (renderer_fifo_wr_en),
        .rd_en       (renderer_fifo_rd_en),
        .dout        (renderer_fifo_dout),
        .full        (renderer_fifo_full),
        .empty       (renderer_fifo_empty),
        .wr_rst_busy (renderer_fifo_wr_rst_busy),
        .rd_rst_busy (renderer_fifo_rd_rst_busy)
    );

    ResetSync ddr_reset_sync (
        .clk   (clk_100_internal),
        .i_rst (rst || !clk_200_locked),
        .o_rst (ddr_rst)
    );

    logic [15:0] display_fifo_dout;
    logic        display_fifo_wr_en;
    logic        display_fifo_rd_en;
    logic        display_fifo_full;
    logic        display_fifo_empty;
    logic        display_fifo_wr_rst_busy;
    logic        display_fifo_rd_rst_busy;
    logic        display_fifo_rst;

    // chat helped with this bs
    assign frame_pipeline_reset = rst || !clk_200_locked || ui_clk_rst
                                || !ddr_init_done || renderer_fifo_rst || display_fifo_rst
                                || renderer_fifo_wr_rst_busy || renderer_fifo_rd_rst_busy
                                || display_fifo_wr_rst_busy;

    ResetSync renderer_reset_sync (
        .clk   (clk_200),
        .i_rst (frame_pipeline_reset),
        .o_rst (renderer_rst)
    );

    ResetSync framebuffer_reset_sync (
        .clk   (ui_clk),
        .i_rst (frame_pipeline_reset),
        .o_rst (fb_rst)
    );

    logic                   fb_pixel_eof;
    logic [X_W-1:0]         fb_pixel_x;
    logic [Y_W-1:0]         fb_pixel_y;
    logic [OBJECT_ID_W-1:0] fb_pixel_object_id;
    logic [15:0]            fb_pixel_color;
    logic                   fb_pixel_valid;
    logic                   fb_pixel_ready;

    logic         ddr_valid;
    logic         ddr_ready;
    logic         ddr_read;
    logic [27:0]  ddr_addr;
    logic [127:0] ddr_data;
    logic [15:0]  ddr_mask;

    logic [127:0] ddr_rd_data;
    logic         ddr_rd_valid;

    logic [127:0]                 fb_display_data;
    logic                         fb_display_valid;
    logic                         fb_display_ready;
    logic [READ_FIFO_COUNT_W-1:0] fb_display_count;
    logic                         fb_frame_start;

    logic                         missed_frame;

    CDCHandshake frame_start_cdc (
        .src_clk     (ui_clk),
        .src_rst     (fb_rst),
        .i_src_valid (fb_frame_start),
        .dst_clk     (clk_200),
        .dst_rst     (renderer_rst),
        .o_dst_valid (renderer_frame_valid),
        .i_dst_ready (renderer_frame_ready)
    );

    assign {
        fb_pixel_eof,
        fb_pixel_x,
        fb_pixel_y,
        fb_pixel_object_id,
        fb_pixel_color } = renderer_fifo_dout;

    assign fb_pixel_valid =
        !fb_rst && !renderer_fifo_empty && !renderer_fifo_rd_rst_busy;

    assign renderer_fifo_rd_en =
        fb_pixel_valid && fb_pixel_ready;

    // FrameBuffer
    FrameBuffer #(
        .H_RES             (H_RES),
        .V_RES             (V_RES),
        .X_W               (X_W),
        .Y_W               (Y_W),
        .READ_FIFO_DEPTH   (READ_FIFO_DEPTH),
        .READ_FIFO_COUNT_W (READ_FIFO_COUNT_W)
    ) frame_buffer (
        .clk             (ui_clk),
        .rst             (fb_rst),

        .i_pixel_valid   (fb_pixel_valid),
        .o_pixel_ready   (fb_pixel_ready),
        .i_pixel_x       (fb_pixel_x),
        .i_pixel_y       (fb_pixel_y),
        .i_pixel_color   (fb_pixel_color),
        .i_pixel_eof     (fb_pixel_eof),

        .o_display_valid (fb_display_valid),
        .i_display_ready (fb_display_ready),
        .o_display_data  (fb_display_data),
        .i_display_count (fb_display_count),

        .o_ddr_valid     (ddr_valid),
        .i_ddr_ready     (ddr_ready),
        .o_ddr_read      (ddr_read),
        .o_ddr_addr      (ddr_addr),
        .o_ddr_data      (ddr_data),
        .o_ddr_mask      (ddr_mask),

        .i_ddr_rd_data   (ddr_rd_data),
        .i_ddr_rd_valid  (ddr_rd_valid),

        .o_frame_start   (fb_frame_start),
        .o_missed_frame  (missed_frame)
    );

    // DDR3 Controller
    DDR3Controller ddr3 (
        .sys_clk      (clk_100_internal),
        .sys_rst      (ddr_rst),
        .ref_clk      (clk_200),

        .o_init_done  (ddr_init_done),

        .ui_clk       (ui_clk),
        .ui_clk_rst   (ui_clk_rst),

        .i_req_valid  (ddr_valid),
        .o_req_ready  (ddr_ready),
        .i_req_read   (ddr_read),
        .i_req_addr   (ddr_addr),
        .i_req_data   (ddr_data),
        .i_req_mask   (ddr_mask),

        .o_rd_data    (ddr_rd_data),
        .o_rd_valid   (ddr_rd_valid),

        .ddr3_addr    (ddr3_addr),
        .ddr3_ba      (ddr3_ba),
        .ddr3_cas_n   (ddr3_cas_n),
        .ddr3_ck_n    (ddr3_ck_n),
        .ddr3_ck_p    (ddr3_ck_p),
        .ddr3_cke     (ddr3_cke),
        .ddr3_ras_n   (ddr3_ras_n),
        .ddr3_reset_n (ddr3_reset_n),
        .ddr3_we_n    (ddr3_we_n),
        .ddr3_dq      (ddr3_dq),
        .ddr3_dqs_n   (ddr3_dqs_n),
        .ddr3_dqs_p   (ddr3_dqs_p),
        .ddr3_cs_n    (ddr3_cs_n),
        .ddr3_dm      (ddr3_dm),
        .ddr3_odt     (ddr3_odt)
    );

    logic           pix_clk;
    logic           pix_aresetn;
    ResetSync #(.STAGES(8)) display_fifo_reset_sync (
        .clk   (pix_clk),
        .i_rst (rst || ui_clk_rst || !pix_aresetn),
        .o_rst (display_fifo_rst)
    );

    logic [127:0] display_fifo_din;

    // FIFO Generator outputs the most significant pixel first.
    always_comb begin
        for (int i = 0; i < 8; i++) begin
            display_fifo_din[127 - i*16 -: 16] = fb_display_data[i*16 +: 16];
        end

    end
    assign fb_display_ready =
        !fb_rst && !display_fifo_full && !display_fifo_wr_rst_busy;

    assign display_fifo_wr_en = fb_display_valid && fb_display_ready;

    // FIFO
    display_fifo display_fifo (
        .rst           (display_fifo_rst),
        .wr_clk        (ui_clk),
        .rd_clk        (pix_clk),
        .din           (display_fifo_din),
        .wr_en         (display_fifo_wr_en),
        .rd_en         (display_fifo_rd_en),
        .dout          (display_fifo_dout),
        .full          (display_fifo_full),
        .empty         (display_fifo_empty),
        .wr_data_count (fb_display_count),
        .wr_rst_busy   (display_fifo_wr_rst_busy),
        .rd_rst_busy   (display_fifo_rd_rst_busy)
    );

    logic           display_rst;
    logic           hdmi_pixel_valid;
    logic           hdmi_pixel_ready;
    logic [23:0]    hdmi_pixel_data;
    logic           hdmi_pixel_last;
    logic           hdmi_pixel_user;
    logic [X_W-1:0] display_x;
    logic [Y_W-1:0] display_y;

    ResetSync display_reset_sync (
        .clk   (pix_clk),
        .i_rst (rst || !pix_aresetn || display_fifo_rst
                || display_fifo_rd_rst_busy),
        .o_rst (display_rst)
    );

    assign hdmi_pixel_valid = !display_rst
                           && !display_fifo_empty && !display_fifo_rd_rst_busy;

    assign display_fifo_rd_en = hdmi_pixel_valid && hdmi_pixel_ready;

    assign hdmi_pixel_data = {
        // Red
        display_fifo_dout[15:11], display_fifo_dout[15:13],

        // Blue
        display_fifo_dout[4:0],   display_fifo_dout[4:2],

        // Green
        display_fifo_dout[10:5],  display_fifo_dout[10:9]
    };

    assign hdmi_pixel_last = (display_x == H_RES - 1);
    assign hdmi_pixel_user = (display_x == 0 && display_y == 0);

    always_ff @(posedge pix_clk) begin
        if (display_rst) begin
            display_x <= '0;
            display_y <= '0;
        end else if (hdmi_pixel_valid && hdmi_pixel_ready) begin
            if (display_x == H_RES - 1) begin
                display_x <= '0;
                if (display_y == V_RES - 1)
                    display_y <= '0;
                else
                    display_y <= display_y + 1'b1;
            end else begin
                display_x <= display_x + 1'b1;
            end
        end
    end

    // HDMI
    HDMI_BLOCK hdmi_block (
        .clk_100         (clk_100_internal),
        .TMDS_Clk_p      (TMDS_Clk_p),
        .TMDS_Clk_n      (TMDS_Clk_n),
        .TMDS_Data_p     (TMDS_Data_p),
        .TMDS_Data_n     (TMDS_Data_n),
        .pix_clk         (pix_clk),
        .pix_aresetn     (pix_aresetn),
        .video_in_tdata  (hdmi_pixel_data),
        .video_in_tvalid (hdmi_pixel_valid),
        .video_in_tready (hdmi_pixel_ready),
        .video_in_tlast  (hdmi_pixel_last),
        .video_in_tuser  (hdmi_pixel_user)
    );

    // Validation / Debug
    logic renderer_started;
    logic ddr_read_seen;

    assign led[0] = clk_200_locked;

    assign led[1] = ddr_init_done;
    assign led[2] = renderer_started;

    always_ff @(posedge clk_200) begin
        if (renderer_rst)
            renderer_started <= 1'b0;
        else if (renderer_frame_valid && renderer_frame_ready)
            renderer_started <= 1'b1;
    end

    logic [5:0] renderer_frame_count;

    always_ff @(posedge clk_200) begin
        if (renderer_rst)
            renderer_frame_count <= '0;
        else if (renderer_fifo_wr_en && renderer_eof)
            renderer_frame_count <= renderer_frame_count + 1'b1;
    end

    assign led[3] = renderer_frame_count[5];
    assign led[4] = ddr_read_seen;

    always_ff @(posedge ui_clk) begin
        if (fb_rst)
            ddr_read_seen <= 1'b0;
        else if (ddr_rd_valid)
            ddr_read_seen <= 1'b1;
    end

    logic [5:0] framebuffer_frame_count;

    always_ff @(posedge ui_clk) begin
        if (fb_rst)
            framebuffer_frame_count <= '0;
        else if (fb_frame_start)
            framebuffer_frame_count <= framebuffer_frame_count + 1'b1;
    end

    assign led[5] = framebuffer_frame_count[5];

    logic [5:0] hdmi_frame_count;

    always_ff @(posedge pix_clk) begin
        if (display_rst)
            hdmi_frame_count <= '0;
        else if (display_fifo_rd_en && hdmi_pixel_user)
            hdmi_frame_count <= hdmi_frame_count + 1'b1;
    end

    assign led[6] = hdmi_frame_count[5];

    assign led[7] = missed_frame;

    logic debug_rst;

    ResetSync debug_reset_sync (
        .clk   (clk_100_internal),
        .i_rst (rst || !clk_200_locked),
        .o_rst (debug_rst)
    );

    DebugTop debug_top (
        .clk  (clk_100_internal),
        .rst  (debug_rst),
        .i_rx (usb_rx),
        .o_tx (usb_tx)
    );

endmodule
