onbreak {quit -f}
onerror {quit -f}

vsim -voptargs="+acc"  -L xil_defaultlib -L axi_lite_ipif_v3_0_4 -L v_tc_v6_2_12 -L v_vid_in_axi4s_v5_0_8 -L v_axi4s_vid_out_v4_0_21 -L proc_sys_reset_v5_0_17 -L unisims_ver -L unimacro_ver -L secureip -lib xil_defaultlib xil_defaultlib.HDMI_BLOCK xil_defaultlib.glbl

set NumericStdNoWarnings 1
set StdArithNoWarnings 1

do {wave.do}

view wave
view structure
view signals

do {HDMI_BLOCK.udo}

run 1000ns

quit -force
