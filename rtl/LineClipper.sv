`ifndef LINE_CLIPPER_SV
`define LINE_CLIPPER_SV

`timescale 1ns/1ps

module LineClipper #(
    parameter int DATA_W      = 18,
    parameter int FRAC_W      = 10,
    parameter int OBJECT_ID_W = 3,
    parameter int T_FRAC_W    = 16
) (
    input  logic clk,
    input  logic rst,

    input  logic signed [DATA_W-1:0] i_vertex_1 [0:3],
    input  logic signed [DATA_W-1:0] i_vertex_2 [0:3],
    input  logic [OBJECT_ID_W-1:0]   i_object_id,
    input  logic [15:0]              i_color,
    input  logic                     i_line_valid,
    output logic                     o_line_ready,

    output logic signed [DATA_W-1:0] o_vertex_1 [0:3],
    output logic signed [DATA_W-1:0] o_vertex_2 [0:3],
    output logic [OBJECT_ID_W-1:0]   o_object_id,
    output logic [15:0]              o_color,
    output logic                     o_line_valid,
    input  logic                     i_line_ready
);

    logic  input_accept;
    assign input_accept = i_line_valid && o_line_ready;

    // -------------------------------------------------------------------------
    // Stage 1 - input
    // -------------------------------------------------------------------------

    logic signed [DATA_W:0]   stage1_gA [0:5];
    logic signed [DATA_W:0]   stage1_gB [0:5];
    logic signed [DATA_W:0]   stage1_delta [0:3];
    logic signed [DATA_W-1:0] stage1_vertex_A [0:3];
    logic [OBJECT_ID_W-1:0]   stage1_object_id;
    logic [15:0]              stage1_color;
    logic                     stage1_valid;
    logic                     stage1_ready;

    logic signed [DATA_W:0] ax, ay, az, aw;
    logic signed [DATA_W:0] bx, by, bz, bw;

    logic signed [DATA_W:0] gA [0:5];
    logic signed [DATA_W:0] gB [0:5];
    logic signed [DATA_W:0] delta [0:3];

    // stage 1 empty - accept a vector
    // stage 1 full and stage 2 ready - accept a vector
    // stage 1 full and stage 2 not ready - do not accept a vector
    assign stage1_ready = !stage1_valid || stage2_ready;
    assign o_line_ready = !rst && stage1_ready;  // Chat said add !rst

    always_comb begin
        ax = {i_vertex_1[0][DATA_W-1], i_vertex_1[0]};
        ay = {i_vertex_1[1][DATA_W-1], i_vertex_1[1]};
        az = {i_vertex_1[2][DATA_W-1], i_vertex_1[2]};
        aw = {i_vertex_1[3][DATA_W-1], i_vertex_1[3]};

        bx = {i_vertex_2[0][DATA_W-1], i_vertex_2[0]};
        by = {i_vertex_2[1][DATA_W-1], i_vertex_2[1]};
        bz = {i_vertex_2[2][DATA_W-1], i_vertex_2[2]};
        bw = {i_vertex_2[3][DATA_W-1], i_vertex_2[3]};

        gA[0] = aw + ax;
        gA[1] = aw - ax;
        gA[2] = aw + ay;
        gA[3] = aw - ay;
        gA[4] = az;
        gA[5] = aw - az;

        gB[0] = bw + bx;
        gB[1] = bw - bx;
        gB[2] = bw + by;
        gB[3] = bw - by;
        gB[4] = bz;
        gB[5] = bw - bz;

        for (int i = 0; i < 4; i ++) begin
            delta[i] = i_vertex_2[i] - i_vertex_1[i];
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            stage1_valid <= 1'b0;

            for (int i = 0; i < 6; i ++) begin
                stage1_gA[i] <= '0;
                stage1_gB[i] <= '0;
            end
            for (int i = 0; i < 4; i ++) begin
                stage1_delta[i]    <= '0;
                stage1_vertex_A[i] <= '0;
            end
            stage1_object_id <= '0;
            stage1_color     <= '0;
        end else if (stage1_ready) begin
            stage1_valid <= i_line_valid;

            if (i_line_valid) begin
                for (int i = 0; i < 6; i ++) begin
                    stage1_gA[i] <= gA[i];
                    stage1_gB[i] <= gB[i];
                end
                for (int i = 0; i < 4; i ++) begin
                    stage1_delta[i]    <= delta[i];
                    stage1_vertex_A[i] <= i_vertex_1[i];
                end
                stage1_object_id <= i_object_id;
                stage1_color     <= i_color;
            end
        end
    end

    // -------------------------------------------------------------------------
    // Stage 2
    // -------------------------------------------------------------------------

    logic [5:0]               stage2_enter;  // One bit per boundary
    logic [5:0]               stage2_exit;   // One bit per boundary
    logic                     stage2_reject; // Any boundary has both outside
    logic [DATA_W+1:0]        stage2_numerator [0:5];
    logic [DATA_W+1:0]        stage2_denominator [0:5];
    logic signed [DATA_W:0]   stage2_delta [0:3];
    logic signed [DATA_W-1:0] stage2_vertex_A [0:3];
    logic [OBJECT_ID_W-1:0]   stage2_object_id;
    logic [15:0]              stage2_color;
    logic                     stage2_valid;
    logic                     stage2_ready;

    logic [DATA_W:0] abs_gA [0:5];
    logic [DATA_W:0] abs_gB [0:5];
    logic [5:0]      a_out;
    logic [5:0]      b_out;
    logic [5:0]      enter;
    logic [5:0]      exit;
    logic            reject;
    logic [5:0]      crossing;

    // stage 2 empty - accept a vector
    // stage 2 full and stage 3 ready - accept a vector
    // stage 2 full and stage 3 not ready - do not accept a vector
    assign stage2_ready = !stage2_valid || stage3_ready;

    always_comb begin
        for (int i = 0; i < 6; i ++) begin
            abs_gA[i]   = (stage1_gA[i] < 0) ? -stage1_gA[i] : stage1_gA[i];
            abs_gB[i]   = (stage1_gB[i] < 0) ? -stage1_gB[i] : stage1_gB[i];

            a_out[i]    = (stage1_gA[i] < 0);
            b_out[i]    = (stage1_gB[i] < 0);

            enter[i]    = a_out[i] && !b_out[i];
            exit[i]     = !a_out[i] && b_out[i];

            crossing[i] = a_out[i] ^ b_out[i];  // XOR
        end

        reject = 
            a_out[0] && b_out[0] ||
            a_out[1] && b_out[1] ||
            a_out[2] && b_out[2] ||
            a_out[3] && b_out[3] ||
            a_out[4] && b_out[4] ||
            a_out[5] && b_out[5];
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            stage2_valid  <= 1'b0;

            stage2_enter  <= '0;
            stage2_exit   <= '0;
            stage2_reject <= '0;
            for (int i = 0; i < 6; i ++) begin   
                stage2_numerator[i]   <= '0;
                stage2_denominator[i] <= '0;
            end
            for (int i = 0; i < 4; i ++) begin
                stage2_delta[i]    <= '0;
                stage2_vertex_A[i] <= '0;
            end
            stage2_object_id <= '0;
            stage2_color     <= '0;
        end else if (stage2_ready) begin
            stage2_valid <= stage1_valid;

            if (stage1_valid) begin
                for (int i = 0; i < 6; i ++) begin
                    stage2_enter[i] <= enter[i];
                    stage2_exit[i]  <= exit[i];
                end

                stage2_reject <= reject;

                for (int i = 0; i < 6; i ++) begin
                    if (crossing[i]) begin
                        stage2_numerator[i]   <= {1'b0, abs_gA[i]};
                        stage2_denominator[i] <= 
                            {1'b0, abs_gA[i]} + {1'b0, abs_gB[i]};
                    end else begin
                        stage2_numerator[i]   <= '0;
                        stage2_denominator[i] <= 1'b1;
                    end
                end

                for (int i = 0; i < 4; i ++) begin
                    stage2_delta[i]    <= stage1_delta[i];
                    stage2_vertex_A[i] <= stage1_vertex_A[i];
                end

                stage2_object_id <= stage1_object_id;
                stage2_color     <= stage1_color;
            end
        end
    end
    
    // -------------------------------------------------------------------------
    // Stage 3
    // -------------------------------------------------------------------------

    logic        stage3_valid;
    logic        stage3_ready;

    logic [5:0]  stage3_divisor_valid;
    logic [5:0]  stage3_divisor_ready;
    logic [5:0]  stage3_divisor_sent;
    logic [5:0]  stage3_divisor_accept;

    logic [5:0]  stage3_dividend_valid;
    logic [5:0]  stage3_dividend_ready;
    logic [5:0]  stage3_dividend_sent;
    logic [5:0]  stage3_dividend_accept;

    // Metadata
    logic [5:0]               stage3_enter;
    logic [5:0]               stage3_exit;
    logic                     stage3_reject;
    logic signed [DATA_W:0]   stage3_delta [0:3];
    logic signed [DATA_W-1:0] stage3_vertex_A [0:3];
    logic [OBJECT_ID_W-1:0]   stage3_object_id;
    logic [15:0]              stage3_color;

    // 180. Must change IP if anything changes here.
    localparam int META_W = 6 + 6 + 1 + 4*(DATA_W+1) +
                           4*DATA_W + OBJECT_ID_W + 16;
    logic [META_W-1:0] stage2_metadata;
    logic [META_W-1:0] stage3_metadata;

    assign stage2_metadata = {
        stage2_enter, stage2_exit, stage2_reject,
        stage2_delta[0], stage2_delta[1],
        stage2_delta[2], stage2_delta[3],
        stage2_vertex_A[0], stage2_vertex_A[1],
        stage2_vertex_A[2], stage2_vertex_A[3],
        stage2_object_id, stage2_color
    };

    assign {
        stage3_enter, stage3_exit, stage3_reject,
        stage3_delta[0], stage3_delta[1],
        stage3_delta[2], stage3_delta[3],
        stage3_vertex_A[0], stage3_vertex_A[1],
        stage3_vertex_A[2], stage3_vertex_A[3],
        stage3_object_id, stage3_color
    } = stage3_metadata;

    logic        stage3_input_done;

    // stage 2 must be valid and the divisor must not have been sent to the
    // divider yet.
    assign stage3_divisor_valid =
        {6{!rst && stage2_valid}} & ~stage3_divisor_sent;  // Chat said add !rst
    assign stage3_divisor_accept = stage3_divisor_valid & stage3_divisor_ready;

    assign stage3_dividend_valid =
        {6{!rst && stage2_valid}} & ~stage3_dividend_sent; // Chat said add !rst
    assign stage3_dividend_accept = stage3_dividend_valid & stage3_dividend_ready;

    // already sent or sending on current cycle.
    // Chat simplified this.
    assign stage3_ready =
        !rst &&
        (&(stage3_divisor_sent  | stage3_divisor_accept)) &&
        (&(stage3_dividend_sent | stage3_dividend_accept));

    assign stage3_input_done = stage2_valid && stage3_ready;

    always_ff @(posedge clk) begin
        if (rst) begin
            stage3_divisor_sent  <= '0;
            stage3_dividend_sent <= '0;
        end else if (stage3_input_done) begin
            // Preparing for next input
            stage3_divisor_sent  <= '0;
            stage3_dividend_sent <= '0;
        end else begin
            for (int i = 0; i < 6; i ++) begin
                if (stage3_divisor_valid[i] && stage3_divisor_ready[i]) begin
                    stage3_divisor_sent[i] <= 1'b1;
                end

                if (stage3_dividend_valid[i] && stage3_dividend_ready[i]) begin
                    stage3_dividend_sent[i] <= 1'b1;
                end
            end
        end
    end

    // The divider packs its integer and fractional result into whole bytes.
    localparam int DIV_RESULT_W = 40;
    logic [5:0]              stage3_divider_ready;
    logic [5:0]              stage3_divider_valid;
    logic [DIV_RESULT_W-1:0] stage3_divider_result [0:5];

    // This divider also streams the metadata through tuser.
    div_u20_meta left_divider_meta (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage3_divisor_valid[0]),
        .s_axis_divisor_tready  (stage3_divisor_ready[0]),
        .s_axis_divisor_tuser   (stage2_metadata),
        .s_axis_divisor_tdata   (24'(stage2_denominator[0])),
        .s_axis_dividend_tvalid (stage3_dividend_valid[0]),
        .s_axis_dividend_tready (stage3_dividend_ready[0]),
        .s_axis_dividend_tdata  (24'(stage2_numerator[0])),
        .m_axis_dout_tvalid     (stage3_divider_valid[0]),
        .m_axis_dout_tready     (stage3_divider_ready[0]),
        .m_axis_dout_tuser      (stage3_metadata),
        .m_axis_dout_tdata      (stage3_divider_result[0])
    );

    div_u20 right_divider (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage3_divisor_valid[1]),
        .s_axis_divisor_tready  (stage3_divisor_ready[1]),
        .s_axis_divisor_tdata   (24'(stage2_denominator[1])),
        .s_axis_dividend_tvalid (stage3_dividend_valid[1]),
        .s_axis_dividend_tready (stage3_dividend_ready[1]),
        .s_axis_dividend_tdata  (24'(stage2_numerator[1])),
        .m_axis_dout_tvalid     (stage3_divider_valid[1]),
        .m_axis_dout_tready     (stage3_divider_ready[1]),
        .m_axis_dout_tdata      (stage3_divider_result[1])
    );

    div_u20 bottom_divider (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage3_divisor_valid[2]),
        .s_axis_divisor_tready  (stage3_divisor_ready[2]),
        .s_axis_divisor_tdata   (24'(stage2_denominator[2])),
        .s_axis_dividend_tvalid (stage3_dividend_valid[2]),
        .s_axis_dividend_tready (stage3_dividend_ready[2]),
        .s_axis_dividend_tdata  (24'(stage2_numerator[2])),
        .m_axis_dout_tvalid     (stage3_divider_valid[2]),
        .m_axis_dout_tready     (stage3_divider_ready[2]),
        .m_axis_dout_tdata      (stage3_divider_result[2])
    );

    div_u20 top_divider (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage3_divisor_valid[3]),
        .s_axis_divisor_tready  (stage3_divisor_ready[3]),
        .s_axis_divisor_tdata   (24'(stage2_denominator[3])),
        .s_axis_dividend_tvalid (stage3_dividend_valid[3]),
        .s_axis_dividend_tready (stage3_dividend_ready[3]),
        .s_axis_dividend_tdata  (24'(stage2_numerator[3])),
        .m_axis_dout_tvalid     (stage3_divider_valid[3]),
        .m_axis_dout_tready     (stage3_divider_ready[3]),
        .m_axis_dout_tdata      (stage3_divider_result[3])
    );

    div_u20 near_divider (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage3_divisor_valid[4]),
        .s_axis_divisor_tready  (stage3_divisor_ready[4]),
        .s_axis_divisor_tdata   (24'(stage2_denominator[4])),
        .s_axis_dividend_tvalid (stage3_dividend_valid[4]),
        .s_axis_dividend_tready (stage3_dividend_ready[4]),
        .s_axis_dividend_tdata  (24'(stage2_numerator[4])),
        .m_axis_dout_tvalid     (stage3_divider_valid[4]),
        .m_axis_dout_tready     (stage3_divider_ready[4]),
        .m_axis_dout_tdata      (stage3_divider_result[4])
    );

    div_u20 far_divider (
        .aclk                   (clk),
        .aresetn                (!rst),
        .s_axis_divisor_tvalid  (stage3_divisor_valid[5]),
        .s_axis_divisor_tready  (stage3_divisor_ready[5]),
        .s_axis_divisor_tdata   (24'(stage2_denominator[5])),
        .s_axis_dividend_tvalid (stage3_dividend_valid[5]),
        .s_axis_dividend_tready (stage3_dividend_ready[5]),
        .s_axis_dividend_tdata  (24'(stage2_numerator[5])),
        .m_axis_dout_tvalid     (stage3_divider_valid[5]),
        .m_axis_dout_tready     (stage3_divider_ready[5]),
        .m_axis_dout_tdata      (stage3_divider_result[5])
    );

    // All need to be valid to move to the next stage
    assign stage3_valid = !rst &&
        stage3_divider_valid[0] &&
        stage3_divider_valid[1] &&
        stage3_divider_valid[2] &&
        stage3_divider_valid[3] &&
        stage3_divider_valid[4] &&
        stage3_divider_valid[5];

    assign stage3_divider_ready[0] = stage3_valid && stage4_ready;
    assign stage3_divider_ready[1] = stage3_valid && stage4_ready;
    assign stage3_divider_ready[2] = stage3_valid && stage4_ready;
    assign stage3_divider_ready[3] = stage3_valid && stage4_ready;
    assign stage3_divider_ready[4] = stage3_valid && stage4_ready;
    assign stage3_divider_ready[5] = stage3_valid && stage4_ready;

    // -------------------------------------------------------------------------
    // Stage 4 - extract each divider's t
    // -------------------------------------------------------------------------

    localparam logic [T_FRAC_W:0] T_ZERO = '0;
    localparam logic [T_FRAC_W:0] T_ONE  = {1'b1, {T_FRAC_W{1'b0}}};

    logic [T_FRAC_W:0]        stage4_entry_t [0:5];
    logic [T_FRAC_W:0]        stage4_exit_t [0:5];
    logic                     stage4_reject;
    logic signed [DATA_W:0]   stage4_delta [0:3];
    logic signed [DATA_W-1:0] stage4_vertex_A [0:3];
    logic [OBJECT_ID_W-1:0]   stage4_object_id;
    logic [15:0]              stage4_color;
    logic                     stage4_valid;
    logic                     stage4_ready;

    logic [T_FRAC_W:0] entry_t [0:5];
    logic [T_FRAC_W:0] exit_t [0:5];

    // stage 4 empty - accept a vector
    // stage 4 full and stage 5a ready - accept a vector
    // stage 4 full and stage 5a not ready - do not accept a vector
    assign stage4_ready = !stage4_valid || stage5a_ready;

    always_comb begin
        for (int i = 0; i < 6; i ++) begin
            entry_t[i] = stage3_enter[i] ? stage3_divider_result[i][T_FRAC_W:0] : T_ZERO;
            exit_t[i]  = stage3_exit[i]  ? stage3_divider_result[i][T_FRAC_W:0] : T_ONE;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            stage4_valid   <= 1'b0;
            for (int i = 0; i < 6; i++) begin
                stage4_entry_t[i] <= '0;
                stage4_exit_t[i]  <= '0;
            end
            stage4_reject    <= 1'b0;
            stage4_object_id <= '0;
            stage4_color     <= '0;
            for (int i = 0; i < 4; i++) begin
                stage4_delta[i]    <= '0;
                stage4_vertex_A[i] <= '0;
            end
        end else if (stage4_ready) begin
            stage4_valid   <= stage3_valid;
            if (stage3_valid) begin
                for (int i = 0; i < 6; i ++) begin
                    stage4_entry_t[i] <= entry_t[i];
                    stage4_exit_t[i]  <= exit_t[i];
                end

                // Metadata
                stage4_reject    <= stage3_reject;
                stage4_object_id <= stage3_object_id;
                stage4_color     <= stage3_color;
                for (int i = 0; i < 4; i++) begin
                    stage4_delta[i]    <= stage3_delta[i];
                    stage4_vertex_A[i] <= stage3_vertex_A[i];
                end
            end
        end
    end
    // -------------------------------------------------------------------------
    // Stage 5a - compare entry and exit candidates in pairs
    // -------------------------------------------------------------------------

    logic [T_FRAC_W:0]        stage5a_max_entry_01;
    logic [T_FRAC_W:0]        stage5a_max_entry_23;
    logic [T_FRAC_W:0]        stage5a_max_entry_45;
    logic [T_FRAC_W:0]        stage5a_min_exit_01;
    logic [T_FRAC_W:0]        stage5a_min_exit_23;
    logic [T_FRAC_W:0]        stage5a_min_exit_45;
    logic                     stage5a_reject;
    logic signed [DATA_W:0]   stage5a_delta [0:3];
    logic signed [DATA_W-1:0] stage5a_vertex_A [0:3];
    logic [OBJECT_ID_W-1:0]   stage5a_object_id;
    logic [15:0]              stage5a_color;
    logic                     stage5a_valid;
    logic                     stage5a_ready;

    // stage 5a empty - accept a vector
    // stage 5a full and stage 5b ready - accept a vector
    // stage 5a full and stage 5b not ready - do not accept a vector
    assign stage5a_ready = !stage5a_valid || stage5b_ready;

    always_ff @(posedge clk) begin
        if (rst) begin
            stage5a_valid        <= 1'b0;
            stage5a_max_entry_01 <= '0;
            stage5a_max_entry_23 <= '0;
            stage5a_max_entry_45 <= '0;
            stage5a_min_exit_01  <= '0;
            stage5a_min_exit_23  <= '0;
            stage5a_min_exit_45  <= '0;
            stage5a_reject       <= 1'b0;
            stage5a_object_id    <= '0;
            stage5a_color        <= '0;
            for (int i = 0; i < 4; i++) begin
                stage5a_delta[i]    <= '0;
                stage5a_vertex_A[i] <= '0;
            end
        end else if (stage5a_ready) begin
            stage5a_valid <= stage4_valid;
            if (stage4_valid) begin
                stage5a_max_entry_01 <= (stage4_entry_t[0] > stage4_entry_t[1]) ? stage4_entry_t[0] : stage4_entry_t[1];
                stage5a_max_entry_23 <= (stage4_entry_t[2] > stage4_entry_t[3]) ? stage4_entry_t[2] : stage4_entry_t[3];
                stage5a_max_entry_45 <= (stage4_entry_t[4] > stage4_entry_t[5]) ? stage4_entry_t[4] : stage4_entry_t[5];
                stage5a_min_exit_01 <= (stage4_exit_t[0] < stage4_exit_t[1]) ? stage4_exit_t[0] : stage4_exit_t[1];
                stage5a_min_exit_23 <= (stage4_exit_t[2] < stage4_exit_t[3]) ? stage4_exit_t[2] : stage4_exit_t[3];
                stage5a_min_exit_45 <= (stage4_exit_t[4] < stage4_exit_t[5]) ? stage4_exit_t[4] : stage4_exit_t[5];

                // Metadata
                stage5a_reject    <= stage4_reject;
                stage5a_object_id <= stage4_object_id;
                stage5a_color     <= stage4_color;
                for (int i = 0; i < 4; i++) begin
                    stage5a_delta[i]    <= stage4_delta[i];
                    stage5a_vertex_A[i] <= stage4_vertex_A[i];
                end
            end
        end
    end

    // -------------------------------------------------------------------------
    // Stage 5b - find max entry and min exit from the three pair winners
    // -------------------------------------------------------------------------

    logic [T_FRAC_W:0]        stage5b_max_entry_t;
    logic [T_FRAC_W:0]        stage5b_min_exit_t;
    logic                     stage5b_reject;
    logic signed [DATA_W:0]   stage5b_delta [0:3];
    logic signed [DATA_W-1:0] stage5b_vertex_A [0:3];
    logic [OBJECT_ID_W-1:0]   stage5b_object_id;
    logic [15:0]              stage5b_color;
    logic                     stage5b_valid;
    logic                     stage5b_ready;

    logic [T_FRAC_W:0] max_entry_0123;
    logic [T_FRAC_W:0] max_entry_t;
    logic [T_FRAC_W:0] min_exit_0123;
    logic [T_FRAC_W:0] min_exit_t;

    // stage 5b empty - accept a vector
    // stage 5b full and stage 6 ready - accept a vector
    // stage 5b full and stage 6 not ready - do not accept a vector
    assign stage5b_ready = !stage5b_valid || stage6_ready;

    always_comb begin
        max_entry_0123 = (stage5a_max_entry_01 > stage5a_max_entry_23) ? stage5a_max_entry_01 : stage5a_max_entry_23;
        max_entry_t    = (max_entry_0123 > stage5a_max_entry_45) ? max_entry_0123 : stage5a_max_entry_45;

        min_exit_0123  = (stage5a_min_exit_01 < stage5a_min_exit_23) ? stage5a_min_exit_01 : stage5a_min_exit_23;
        min_exit_t     = (min_exit_0123 < stage5a_min_exit_45) ? min_exit_0123 : stage5a_min_exit_45;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            stage5b_valid       <= 1'b0;
            stage5b_max_entry_t <= '0;
            stage5b_min_exit_t  <= '0;
            stage5b_reject      <= 1'b0;
            stage5b_object_id   <= '0;
            stage5b_color       <= '0;
            for (int i = 0; i < 4; i++) begin
                stage5b_delta[i]    <= '0;
                stage5b_vertex_A[i] <= '0;
            end
        end else if (stage5b_ready) begin
            stage5b_valid <= stage5a_valid;
            if (stage5a_valid) begin
                stage5b_max_entry_t <= max_entry_t;
                stage5b_min_exit_t  <= min_exit_t;

                // Metadata
                stage5b_reject    <= stage5a_reject;
                stage5b_object_id <= stage5a_object_id;
                stage5b_color     <= stage5a_color;
                for (int i = 0; i < 4; i++) begin
                    stage5b_delta[i]    <= stage5a_delta[i];
                    stage5b_vertex_A[i] <= stage5a_vertex_A[i];
                end
            end
        end
    end

    // -------------------------------------------------------------------------
    // Stage 6 - discard if t_enter > t_exit
    // -------------------------------------------------------------------------
    
    logic [T_FRAC_W:0]        stage6_max_entry_t;
    logic [T_FRAC_W:0]        stage6_min_exit_t;
    logic signed [DATA_W:0]   stage6_delta [0:3];
    logic signed [DATA_W-1:0] stage6_vertex_A [0:3];
    logic [OBJECT_ID_W-1:0]   stage6_object_id;
    logic [15:0]              stage6_color;
    logic                     stage6_valid;
    logic                     stage6_ready;

    logic discard;

    assign stage6_ready = !stage6_valid || stage7_ready;
    assign discard = stage5b_reject || (stage5b_max_entry_t > stage5b_min_exit_t);

    always_ff @(posedge clk) begin
        if (rst) begin
            stage6_valid       <= 1'b0;
            stage6_max_entry_t <= '0;
            stage6_min_exit_t  <= '0;

            stage6_object_id   <= '0;
            stage6_color       <= '0;
            for (int i = 0; i < 4; i++) begin
                stage6_delta[i]    <= '0;
                stage6_vertex_A[i] <= '0;
            end
        end else if (stage6_ready) begin
            stage6_valid <= stage5b_valid && !discard;

            if (stage5b_valid && !discard) begin
                stage6_max_entry_t <= stage5b_max_entry_t;
                stage6_min_exit_t  <= stage5b_min_exit_t;
                // Metadata
                stage6_object_id <= stage5b_object_id;
                stage6_color     <= stage5b_color;
                for (int i = 0; i < 4; i++) begin
                    stage6_delta[i]    <= stage5b_delta[i];
                    stage6_vertex_A[i] <= stage5b_vertex_A[i];
                end
            end
        end
    end

    // -------------------------------------------------------------------------
    // Stage 7 - calculate t_enter * delta and t_exit * delta
    // -------------------------------------------------------------------------

    localparam int CLIP_PROD_W = (DATA_W + 1) + (T_FRAC_W + 1);

    logic signed [CLIP_PROD_W-1:0] stage7_enter_prod [0:3];
    logic signed [CLIP_PROD_W-1:0] stage7_exit_prod [0:3];
    logic signed [DATA_W-1:0]      stage7_vertex_A [0:3];
    logic [OBJECT_ID_W-1:0]        stage7_object_id;
    logic [15:0]                   stage7_color;
    logic                          stage7_valid;
    logic                          stage7_ready;

    // The multiplier IP has two pipeline registers. Its clock enable also
    // advances both valid and metadata registers, so stalls keep them aligned.
    logic signed [DATA_W-1:0] stage7_pipe_vertex_A [0:3];
    logic [OBJECT_ID_W-1:0]   stage7_pipe_object_id;
    logic [15:0]              stage7_pipe_color;
    logic                     stage7_pipe_valid;

    assign stage7_ready = !rst && (!stage7_valid || stage8_ready);

    always_ff @(posedge clk) begin
        if (rst) begin
            stage7_pipe_valid     <= 1'b0;
            stage7_pipe_object_id <= '0;
            stage7_pipe_color     <= '0;
            stage7_valid          <= 1'b0;
            stage7_object_id      <= '0;
            stage7_color          <= '0;
            for (int i = 0; i < 4; i++) begin
                stage7_pipe_vertex_A[i] <= '0;
                stage7_vertex_A[i]      <= '0;
            end
        end else if (stage7_ready) begin
            stage7_pipe_valid <= stage6_valid;
            stage7_valid      <= stage7_pipe_valid;

            if (stage6_valid) begin
                stage7_pipe_object_id <= stage6_object_id;
                stage7_pipe_color     <= stage6_color;
                for (int i = 0; i < 4; i++) begin
                    stage7_pipe_vertex_A[i] <= stage6_vertex_A[i];
                end
            end

            if (stage7_pipe_valid) begin
                stage7_object_id <= stage7_pipe_object_id;
                stage7_color     <= stage7_pipe_color;
                for (int i = 0; i < 4; i++) begin
                    stage7_vertex_A[i] <= stage7_pipe_vertex_A[i];
                end
            end
        end
    end

    // Signed delta times unsigned t, with a full 36-bit signed product.
    mult_s19_u17 enter_x_multiplier (
        .CLK  (clk),
        .A    (stage6_delta[0]),
        .B    (stage6_max_entry_t),
        .CE   (stage7_ready),
        .SCLR (rst),
        .P    (stage7_enter_prod[0])
    );

    mult_s19_u17 enter_y_multiplier (
        .CLK  (clk),
        .A    (stage6_delta[1]),
        .B    (stage6_max_entry_t),
        .CE   (stage7_ready),
        .SCLR (rst),
        .P    (stage7_enter_prod[1])
    );

    mult_s19_u17 enter_z_multiplier (
        .CLK  (clk),
        .A    (stage6_delta[2]),
        .B    (stage6_max_entry_t),
        .CE   (stage7_ready),
        .SCLR (rst),
        .P    (stage7_enter_prod[2])
    );

    mult_s19_u17 enter_w_multiplier (
        .CLK  (clk),
        .A    (stage6_delta[3]),
        .B    (stage6_max_entry_t),
        .CE   (stage7_ready),
        .SCLR (rst),
        .P    (stage7_enter_prod[3])
    );

    mult_s19_u17 exit_x_multiplier (
        .CLK  (clk),
        .A    (stage6_delta[0]),
        .B    (stage6_min_exit_t),
        .CE   (stage7_ready),
        .SCLR (rst),
        .P    (stage7_exit_prod[0])
    );

    mult_s19_u17 exit_y_multiplier (
        .CLK  (clk),
        .A    (stage6_delta[1]),
        .B    (stage6_min_exit_t),
        .CE   (stage7_ready),
        .SCLR (rst),
        .P    (stage7_exit_prod[1])
    );

    mult_s19_u17 exit_z_multiplier (
        .CLK  (clk),
        .A    (stage6_delta[2]),
        .B    (stage6_min_exit_t),
        .CE   (stage7_ready),
        .SCLR (rst),
        .P    (stage7_exit_prod[2])
    );

    mult_s19_u17 exit_w_multiplier (
        .CLK  (clk),
        .A    (stage6_delta[3]),
        .B    (stage6_min_exit_t),
        .CE   (stage7_ready),
        .SCLR (rst),
        .P    (stage7_exit_prod[3])
    );

    // -------------------------------------------------------------------------
    // Stage 8 - add A to each product to get new vertices
    // -------------------------------------------------------------------------

    // Keep one extra bit for the signed clamp comparisons in stage 9.
    logic signed [DATA_W:0]   stage8_vertex_1 [0:3];
    logic signed [DATA_W:0]   stage8_vertex_2 [0:3];
    logic [OBJECT_ID_W-1:0]   stage8_object_id;
    logic [15:0]              stage8_color;
    logic                     stage8_valid;
    logic                     stage8_ready;

    // stage 8 empty - accept a vector
    // stage 8 full and stage 9 ready - accept a vector
    // stage 8 full and stage 9 not ready - do not accept a vector
    assign stage8_ready = !stage8_valid || stage9_ready;

    always_ff @(posedge clk) begin
        if (rst) begin
            stage8_valid     <= 1'b0;
            stage8_object_id <= '0;
            stage8_color     <= '0;
            for (int i = 0; i < 4; i++) begin
                stage8_vertex_1[i] <= '0;
                stage8_vertex_2[i] <= '0;
            end
        end else if (stage8_ready) begin
            stage8_valid <= stage7_valid;

            if (stage7_valid) begin
                for (int i = 0; i < 4; i++) begin
                    stage8_vertex_1[i] <= (DATA_W+1)'(
                        $signed(stage7_vertex_A[i]) +
                        (stage7_enter_prod[i] >>> T_FRAC_W));
                    stage8_vertex_2[i] <= (DATA_W+1)'(
                        $signed(stage7_vertex_A[i]) +
                        (stage7_exit_prod[i] >>> T_FRAC_W));
                end

                // Metadata
                stage8_object_id <= stage7_object_id;
                stage8_color     <= stage7_color;
            end
        end
    end

    // -------------------------------------------------------------------------
    // Stage 9 - clamp to the clip boundaries
    // -------------------------------------------------------------------------

    logic signed [DATA_W-1:0] stage9_vertex_1 [0:3];
    logic signed [DATA_W-1:0] stage9_vertex_2 [0:3];
    logic [OBJECT_ID_W-1:0]   stage9_object_id;
    logic [15:0]              stage9_color;
    logic                     stage9_valid;
    logic                     stage9_ready;

    logic signed [DATA_W:0] clamped_vertex_1 [0:3];
    logic signed [DATA_W:0] clamped_vertex_2 [0:3];

    // stage 9 empty - accept a vector
    // stage 9 full and output ready - accept a vector
    // stage 9 full and output not ready - do not accept a vector
    assign stage9_ready = !stage9_valid || i_line_ready;

    always_comb begin
        for (int i = 0; i < 4; i++) begin
            clamped_vertex_1[i] = stage8_vertex_1[i];
            clamped_vertex_2[i] = stage8_vertex_2[i];
        end

        // x and y must be between -w and w.
        for (int i = 0; i < 2; i++) begin
            if (stage8_vertex_1[i] < -stage8_vertex_1[3])
                clamped_vertex_1[i] = -stage8_vertex_1[3];
            else if (stage8_vertex_1[i] > stage8_vertex_1[3])
                clamped_vertex_1[i] = stage8_vertex_1[3];

            if (stage8_vertex_2[i] < -stage8_vertex_2[3])
                clamped_vertex_2[i] = -stage8_vertex_2[3];
            else if (stage8_vertex_2[i] > stage8_vertex_2[3])
                clamped_vertex_2[i] = stage8_vertex_2[3];
        end

        // z must be between 0 and w. Leave w unchanged.
        if (stage8_vertex_1[2] < 0)
            clamped_vertex_1[2] = '0;
        else if (stage8_vertex_1[2] > stage8_vertex_1[3])
            clamped_vertex_1[2] = stage8_vertex_1[3];

        if (stage8_vertex_2[2] < 0)
            clamped_vertex_2[2] = '0;
        else if (stage8_vertex_2[2] > stage8_vertex_2[3])
            clamped_vertex_2[2] = stage8_vertex_2[3];
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            stage9_valid     <= 1'b0;
            stage9_object_id <= '0;
            stage9_color     <= '0;
            for (int i = 0; i < 4; i++) begin
                stage9_vertex_1[i] <= '0;
                stage9_vertex_2[i] <= '0;
            end
        end else if (stage9_ready) begin
            stage9_valid <= stage8_valid;

            if (stage8_valid) begin
                for (int i = 0; i < 4; i++) begin
                    stage9_vertex_1[i] <= DATA_W'(clamped_vertex_1[i]);
                    stage9_vertex_2[i] <= DATA_W'(clamped_vertex_2[i]);
                end

                // Metadata
                stage9_object_id <= stage8_object_id;
                stage9_color     <= stage8_color;
            end
        end
    end

    // Output
    assign o_vertex_1[0] = stage9_vertex_1[0];
    assign o_vertex_1[1] = stage9_vertex_1[1];
    assign o_vertex_1[2] = stage9_vertex_1[2];
    assign o_vertex_1[3] = stage9_vertex_1[3];

    assign o_vertex_2[0] = stage9_vertex_2[0];
    assign o_vertex_2[1] = stage9_vertex_2[1];
    assign o_vertex_2[2] = stage9_vertex_2[2];
    assign o_vertex_2[3] = stage9_vertex_2[3];

    assign o_object_id = stage9_object_id;
    assign o_color     = stage9_color;
    assign o_line_valid = stage9_valid && !rst;

endmodule

`endif // LINE_CLIPPER_SV
