transcript off
onbreak {quit -force}
onerror {quit -force}
transcript on

asim +access +r +m+HDMI_BLOCK  -L xil_defaultlib -L axi_lite_ipif_v3_0_4 -L v_tc_v6_2_12 -L v_vid_in_axi4s_v5_0_8 -L v_axi4s_vid_out_v4_0_21 -L proc_sys_reset_v5_0_17 -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.HDMI_BLOCK xil_defaultlib.glbl

do {HDMI_BLOCK.udo}

run 1000ns

endsim

quit -force
