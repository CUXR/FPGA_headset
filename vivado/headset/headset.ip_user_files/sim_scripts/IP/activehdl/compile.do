transcript off
onbreak {quit -force}
onerror {quit -force}
transcript on

vlib work
vlib activehdl/xil_defaultlib
vlib activehdl/axi_lite_ipif_v3_0_4
vlib activehdl/v_tc_v6_2_12
vlib activehdl/v_vid_in_axi4s_v5_0_8
vlib activehdl/v_axi4s_vid_out_v4_0_21
vlib activehdl/proc_sys_reset_v5_0_17

vmap xil_defaultlib activehdl/xil_defaultlib
vmap axi_lite_ipif_v3_0_4 activehdl/axi_lite_ipif_v3_0_4
vmap v_tc_v6_2_12 activehdl/v_tc_v6_2_12
vmap v_vid_in_axi4s_v5_0_8 activehdl/v_vid_in_axi4s_v5_0_8
vmap v_axi4s_vid_out_v4_0_21 activehdl/v_axi4s_vid_out_v4_0_21
vmap proc_sys_reset_v5_0_17 activehdl/proc_sys_reset_v5_0_17

vlog -work xil_defaultlib  -v2k5 "+incdir+../../../../../IP/ipshared/ee6d" "+incdir+../../../../../../../../../../AMDDesignTools/2026.1/Vivado/data/rsb/busdef" -l xil_defaultlib -l axi_lite_ipif_v3_0_4 -l v_tc_v6_2_12 -l v_vid_in_axi4s_v5_0_8 -l v_axi4s_vid_out_v4_0_21 -l proc_sys_reset_v5_0_17 \
"../../../../../../../../FPGA Headset.gen/sources_1/bd/HDMI_BLOCK/ip/HDMI_BLOCK_clk_wiz_0_0/HDMI_BLOCK_clk_wiz_0_0_clk_wiz.v" \
"../../../../../../../../FPGA Headset.gen/sources_1/bd/HDMI_BLOCK/ip/HDMI_BLOCK_clk_wiz_0_0/HDMI_BLOCK_clk_wiz_0_0.v" \

vcom -work axi_lite_ipif_v3_0_4 -93  \
"../../../../../IP/ipshared/66ea/hdl/axi_lite_ipif_v3_0_vh_rfs.vhd" \

vcom -work v_tc_v6_2_12 -93  \
"../../../../../IP/ipshared/8f91/hdl/v_tc_v6_2_vh_rfs.vhd" \

vcom -work xil_defaultlib -93  \
"../../../../../../../../FPGA Headset.gen/sources_1/bd/HDMI_BLOCK/ip/HDMI_BLOCK_v_tc_0_0/sim/HDMI_BLOCK_v_tc_0_0.vhd" \

vlog -work v_vid_in_axi4s_v5_0_8  -v2k5 "+incdir+../../../../../IP/ipshared/ee6d" "+incdir+../../../../../../../../../../AMDDesignTools/2026.1/Vivado/data/rsb/busdef" -l xil_defaultlib -l axi_lite_ipif_v3_0_4 -l v_tc_v6_2_12 -l v_vid_in_axi4s_v5_0_8 -l v_axi4s_vid_out_v4_0_21 -l proc_sys_reset_v5_0_17 \
"../../../../../IP/ipshared/6bf0/hdl/v_vid_in_axi4s_v5_0_rfs.v" \

vlog -work v_axi4s_vid_out_v4_0_21  -v2k5 "+incdir+../../../../../IP/ipshared/ee6d" "+incdir+../../../../../../../../../../AMDDesignTools/2026.1/Vivado/data/rsb/busdef" -l xil_defaultlib -l axi_lite_ipif_v3_0_4 -l v_tc_v6_2_12 -l v_vid_in_axi4s_v5_0_8 -l v_axi4s_vid_out_v4_0_21 -l proc_sys_reset_v5_0_17 \
"../../../../../IP/ipshared/b9d5/hdl/v_axi4s_vid_out_v4_0_rfs.v" \

vlog -work xil_defaultlib  -v2k5 "+incdir+../../../../../IP/ipshared/ee6d" "+incdir+../../../../../../../../../../AMDDesignTools/2026.1/Vivado/data/rsb/busdef" -l xil_defaultlib -l axi_lite_ipif_v3_0_4 -l v_tc_v6_2_12 -l v_vid_in_axi4s_v5_0_8 -l v_axi4s_vid_out_v4_0_21 -l proc_sys_reset_v5_0_17 \
"../../../../../../../../FPGA Headset.gen/sources_1/bd/HDMI_BLOCK/ip/HDMI_BLOCK_v_axi4s_vid_out_0_0/sim/HDMI_BLOCK_v_axi4s_vid_out_0_0.v" \

vcom -work proc_sys_reset_v5_0_17 -93  \
"../../../../../IP/ipshared/9438/hdl/proc_sys_reset_v5_0_rfs.vhd" \

vcom -work xil_defaultlib -93  \
"../../../../../../../../FPGA Headset.gen/sources_1/bd/HDMI_BLOCK/ip/HDMI_BLOCK_proc_sys_reset_0_0/sim/HDMI_BLOCK_proc_sys_reset_0_0.vhd" \
"../../../../../IP/ipshared/d57c/src/ClockGen.vhd" \
"../../../../../IP/ipshared/d57c/src/SyncAsync.vhd" \
"../../../../../IP/ipshared/d57c/src/SyncAsyncReset.vhd" \
"../../../../../IP/ipshared/d57c/src/DVI_Constants.vhd" \
"../../../../../IP/ipshared/d57c/src/OutputSERDES.vhd" \
"../../../../../IP/ipshared/d57c/src/TMDS_Encoder.vhd" \
"../../../../../IP/ipshared/d57c/src/rgb2dvi.vhd" \
"../../../../../../../../FPGA Headset.gen/sources_1/bd/HDMI_BLOCK/ip/HDMI_BLOCK_rgb2dvi_0_1_1/sim/HDMI_BLOCK_rgb2dvi_0_1.vhd" \
"../../../../../../../../FPGA Headset.gen/sources_1/bd/HDMI_BLOCK/ip/HDMI_BLOCK_proc_sys_reset_1_0/sim/HDMI_BLOCK_proc_sys_reset_1_0.vhd" \

vlog -work xil_defaultlib  -sv2k12 "+incdir+../../../../../IP/ipshared/ee6d" "+incdir+../../../../../../../../../../AMDDesignTools/2026.1/Vivado/data/rsb/busdef" -l xil_defaultlib -l axi_lite_ipif_v3_0_4 -l v_tc_v6_2_12 -l v_vid_in_axi4s_v5_0_8 -l v_axi4s_vid_out_v4_0_21 -l proc_sys_reset_v5_0_17 \
"../../../../../../../../FPGA Headset.gen/sources_1/bd/HDMI_BLOCK/ip/HDMI_BLOCK_hdmi_axi_test_source_0_0/sim/HDMI_BLOCK_hdmi_axi_test_source_0_0.sv" \

vlog -work xil_defaultlib  -v2k5 "+incdir+../../../../../IP/ipshared/ee6d" "+incdir+../../../../../../../../../../AMDDesignTools/2026.1/Vivado/data/rsb/busdef" -l xil_defaultlib -l axi_lite_ipif_v3_0_4 -l v_tc_v6_2_12 -l v_vid_in_axi4s_v5_0_8 -l v_axi4s_vid_out_v4_0_21 -l proc_sys_reset_v5_0_17 \
"../../../../../../../../FPGA Headset.gen/sources_1/bd/HDMI_BLOCK/sim/HDMI_BLOCK.v" \

vlog -work xil_defaultlib \
"glbl.v"

