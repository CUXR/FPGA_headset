// Chat fixed some wire sizing issues here

`ifndef LINE_RASTERIZER_SV
`define LINE_RASTERIZER_SV

`timescale 1ns/1ps

module LineRasterizer #(
    parameter int OBJECT_ID_W = 3,
    parameter int HEIGHT      = 720,
    parameter int WIDTH       = 1280,

    parameter int X_W         = $clog2(WIDTH),
    parameter int Y_W         = $clog2(HEIGHT)
) (
    input  logic clk,
    input  logic rst,

    input  logic [X_W-1:0]         i_x_1,
    input  logic [Y_W-1:0]         i_y_1,
    input  logic [X_W-1:0]         i_x_2,
    input  logic [Y_W-1:0]         i_y_2,
    input  logic [OBJECT_ID_W-1:0] i_object_id,
    input  logic [15:0]            i_color,
    input  logic                   i_line_valid,
    output logic                   o_line_ready,

    output logic [X_W-1:0]         o_pixel_x,
    output logic [Y_W-1:0]         o_pixel_y,
    output logic [OBJECT_ID_W-1:0] o_object_id,
    output logic [15:0]            o_color,
    output logic                   o_pixel_valid,
    output logic                   o_line_done,
    input  logic                   i_pixel_ready
);
    localparam int ERR_W = ((X_W > Y_W) ? X_W : Y_W) + 2;

    localparam logic [1:0] STATE_IDLE = 2'b00;
    localparam logic [1:0] STATE_INIT = 2'b01;
    localparam logic [1:0] STATE_DRAW = 2'b10;

    logic [1:0] state;
    logic [1:0] next_state;

    logic [X_W-1:0]          idle_dx;
    logic [Y_W-1:0]          idle_dy;
    logic                    idle_step_x;
    logic                    idle_step_y;

    assign idle_dx     = (i_x_2 >= i_x_1) ? i_x_2 - i_x_1 : i_x_1 - i_x_2;
    assign idle_dy     = (i_y_2 >= i_y_1) ? i_y_2 - i_y_1 : i_y_1 - i_y_2;
    assign idle_step_x = (i_x_1 < i_x_2) ? 1'b1 : 1'b0;
    assign idle_step_y = (i_y_1 < i_y_2) ? 1'b1 : 1'b0;

    logic [X_W-1:0]          current_x;
    logic [Y_W-1:0]          current_y;
    logic [X_W-1:0]          target_x;
    logic [Y_W-1:0]          target_y;
    logic [X_W-1:0]          dx;
    logic signed [ERR_W:0]   dx_ext;
    logic [Y_W-1:0]          dy;
    logic signed [ERR_W:0]   dy_ext;
    logic                    step_x;
    logic                    step_y;
    logic [15:0]             color;
    logic [OBJECT_ID_W-1:0]  object_id;
    logic signed [ERR_W-1:0] error;
    logic signed [ERR_W-1:0] delta_both;
    logic signed [ERR_W:0]   doubled_error;
    logic                    move_x;
    logic                    move_y;

    assign dx_ext        = (ERR_W + 1)'($signed({1'b0, dx}));
    assign dy_ext        = (ERR_W + 1)'($signed({1'b0, dy}));
    assign doubled_error = $signed({error[ERR_W-1], error}) <<< 1;
    assign move_x        = (doubled_error >= -dy_ext);
    assign move_y        = (doubled_error <= dx_ext);

    
    logic [X_W-1:0]          next_x;
    logic [Y_W-1:0]          next_y;

    logic signed [ERR_W-1:0] next_error;
    logic signed [ERR_W-1:0] error_x;
    logic signed [ERR_W-1:0] error_y;
    logic signed [ERR_W-1:0] error_xy;

    assign error_x  = error - ERR_W'(dy_ext);
    assign error_y  = error + ERR_W'(dx_ext);
    assign error_xy = error + delta_both;

    // Next pixel logic
    always_comb begin
        next_x = current_x;
        next_y = current_y;

        if (move_x) begin
            // Move in correct direction
            next_x = step_x ? current_x + 1'b1 : current_x - 1'b1;
        end

        if (move_y) begin
            // Move in correct direction
            next_y = step_y ? current_y + 1'b1 : current_y - 1'b1;
        end

        case ({move_y, move_x})
            2'b00: next_error = error;
            2'b01: next_error = error_x;
            2'b10: next_error = error_y;
            2'b11: next_error = error_xy;
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            current_x  <= '0;
            current_y  <= '0;
            target_x   <= '0;
            target_y   <= '0;
            dx         <= '0;
            dy         <= '0;
            step_x     <= '0;
            step_y     <= '0;
            color      <= '0;
            object_id  <= '0;
            error      <= '0;
            delta_both <= '0;
        end else if (o_line_ready && i_line_valid) begin
            current_x <= i_x_1;
            current_y <= i_y_1;
            target_x  <= i_x_2;
            target_y  <= i_y_2;
            dx        <= idle_dx;
            dy        <= idle_dy;
            step_x    <= idle_step_x;
            step_y    <= idle_step_y;
            color     <= i_color;
            object_id <= i_object_id;
        end else if (state == STATE_INIT) begin
            // Was giving timing issues. Moved to own cycle.
            error      <= ERR_W'(dx_ext) - ERR_W'(dy_ext);
            delta_both <= ERR_W'(dx_ext) - ERR_W'(dy_ext);
        end else if (o_pixel_valid && i_pixel_ready) begin
            if (!(current_x == target_x && current_y == target_y)) begin
                current_x <= next_x;
                current_y <= next_y;
                error     <= next_error;
            end
        end
    end

    assign o_pixel_x     = current_x;
    assign o_pixel_y     = current_y;
    assign o_color       = color;
    assign o_object_id   = object_id;
    assign o_line_done   = !rst && o_pixel_valid && i_pixel_ready
                         && current_x == target_x && current_y == target_y;

    // -------------------------------------------------------------------------
    // FSM
    // -------------------------------------------------------------------------

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= STATE_IDLE;
        end else begin
            state <= next_state;
        end
    end

    always_comb begin
        next_state = state;

        case (state)
            STATE_IDLE: begin
                o_line_ready = !rst;
                o_pixel_valid = 1'b0;

                if (o_line_ready && i_line_valid) begin
                    next_state = STATE_INIT;
                end
            end
            STATE_INIT: begin
                o_line_ready  = 1'b0;
                o_pixel_valid = 1'b0;

                next_state = STATE_DRAW;
            end
            STATE_DRAW: begin
                o_line_ready  = 1'b0;
                o_pixel_valid = !rst;

                if (o_pixel_valid && i_pixel_ready && 
                    current_x == target_x && current_y == target_y) begin
                    
                    next_state = STATE_IDLE;
                end
            end
            default: begin
                next_state = STATE_IDLE;
                o_line_ready  = 1'b0;
                o_pixel_valid = 1'b0;
            end
        endcase
    end


endmodule

`endif // LINE_RASTERIZER_SV
