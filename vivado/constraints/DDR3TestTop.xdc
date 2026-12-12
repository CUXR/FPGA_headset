# ==================================================
# System Clock
# ==================================================

set_property PACKAGE_PIN N14 [get_ports {i_clk_100}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_clk_100}]
# The 100 MHz clock on i_clk_100 is created by the clk_wiz_100_200 IP constraints.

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