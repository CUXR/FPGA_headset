# ==================================================
# System Clock
# ==================================================

set_property PACKAGE_PIN N14     [get_ports {clk_100}]
set_property IOSTANDARD LVCMOS33 [get_ports {clk_100}]

# ==================================================
# Reset Button (Active Low)
# ==================================================

set_property PACKAGE_PIN P6      [get_ports {rst_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {rst_n}]

# ==================================================
# HDMI Port 2 (X2)
# ==================================================

set_property PACKAGE_PIN F5 [get_ports {TMDS_Clk_p}]
set_property PACKAGE_PIN E5 [get_ports {TMDS_Clk_n}]

set_property PACKAGE_PIN B4 [get_ports {TMDS_Data_p[0]}]
set_property PACKAGE_PIN A3 [get_ports {TMDS_Data_n[0]}]

set_property PACKAGE_PIN A5 [get_ports {TMDS_Data_p[1]}]
set_property PACKAGE_PIN A4 [get_ports {TMDS_Data_n[1]}]

set_property PACKAGE_PIN E2 [get_ports {TMDS_Data_p[2]}]
set_property PACKAGE_PIN D1 [get_ports {TMDS_Data_n[2]}]

set_property IOSTANDARD TMDS_33 [get_ports {TMDS_Clk_p TMDS_Clk_n}]
set_property IOSTANDARD TMDS_33 [get_ports {TMDS_Data_p[*] TMDS_Data_n[*]}]

# ==================================================
# Onboard LEDs
# ==================================================

set_property PACKAGE_PIN K13     [get_ports {led[0]}]
set_property PACKAGE_PIN K12     [get_ports {led[1]}]
set_property PACKAGE_PIN L14     [get_ports {led[2]}]
set_property PACKAGE_PIN L13     [get_ports {led[3]}]
set_property PACKAGE_PIN M15     [get_ports {led[4]}]
set_property PACKAGE_PIN M14     [get_ports {led[5]}]
set_property PACKAGE_PIN M12     [get_ports {led[6]}]
set_property PACKAGE_PIN P14     [get_ports {led[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[*]}]

# ==================================================
# UART
# ==================================================

set_property PACKAGE_PIN P15     [get_ports {usb_rx}]
set_property PACKAGE_PIN P16     [get_ports {usb_tx}]
set_property IOSTANDARD LVCMOS33 [get_ports {usb_rx usb_tx}]

# ==================================================
# False Paths
# ================================================== 

set_false_path -to [get_pins -hier -filter {
    NAME =~ *_reset_sync/sync_regs_reg*/PRE ||
    NAME =~ *_reset_sync/dist_reg_reg*/PRE
}]
