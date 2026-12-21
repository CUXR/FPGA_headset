`timescale 1ns/1ps

module tb_RendererTop;
    logic               clk = 1'b0;
    logic               rst = 1'b1;
    logic               i_frame_valid = 1'b0;
    logic               o_frame_ready;
    logic [10:0]        o_pixel_x;
    logic [9:0]         o_pixel_y;
    logic [2:0]         o_pixel_object_id;
    logic [15:0]        o_pixel_color;
    logic               o_pixel_valid;
    logic               i_pixel_ready = 1'b1;
    logic               o_pixel_eof;

    always #2.5 clk = ~clk;  // 200 MHz

    RendererTop dut (.*);

    // Packed aliases make the controller's unpacked input ports visible in VCD.
    // [2] = X, [1] = Y, [0] = Z.
    logic [2:0][17:0] sc_camera_translation;
    logic [2:0][17:0] sc_camera_sin;
    logic [2:0][17:0] sc_camera_cos;

    assign sc_camera_translation = {dut.scene_controller.i_camera_translation[0],
                                    dut.scene_controller.i_camera_translation[1],
                                    dut.scene_controller.i_camera_translation[2]};
    assign sc_camera_sin = {dut.scene_controller.i_camera_sin[0],
                            dut.scene_controller.i_camera_sin[1],
                            dut.scene_controller.i_camera_sin[2]};
    assign sc_camera_cos = {dut.scene_controller.i_camera_cos[0],
                            dut.scene_controller.i_camera_cos[1],
                            dut.scene_controller.i_camera_cos[2]};


    string waves_file;

    initial begin
        if (!$value$plusargs("WAVES=%s", waves_file)) begin
            waves_file = "RendererTop.vcd";
        end
        $dumpfile(waves_file);
        $dumpvars(0, tb_RendererTop);
        // Icarus requires explicit dumps for unpacked-array elements.
        $dumpvars(0, dut.default_camera_translation[0], dut.default_camera_translation[1], dut.default_camera_translation[2]);
        $dumpvars(0, dut.default_camera_sin[0], dut.default_camera_sin[1], dut.default_camera_sin[2]);
        $dumpvars(0, dut.default_camera_cos[0], dut.default_camera_cos[1], dut.default_camera_cos[2]);
        $dumpvars(0, dut.scene_controller.o_vvp_camera_translation[0], dut.scene_controller.o_vvp_camera_translation[1], dut.scene_controller.o_vvp_camera_translation[2]);
        $dumpvars(0, dut.scene_controller.o_vvp_camera_sin[0], dut.scene_controller.o_vvp_camera_sin[1], dut.scene_controller.o_vvp_camera_sin[2]);
        $dumpvars(0, dut.scene_controller.o_vvp_camera_cos[0], dut.scene_controller.o_vvp_camera_cos[1], dut.scene_controller.o_vvp_camera_cos[2]);

        repeat (40) @(negedge clk);
        rst = 1'b0;
        @(negedge clk);
        i_frame_valid = 1'b1;
        @(negedge clk);
        i_frame_valid = 1'b0;

        #1000000;
        $finish;
    end
endmodule
