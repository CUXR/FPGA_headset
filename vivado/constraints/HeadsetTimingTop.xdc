# Off-chip 100 MHz oscillator.
set_property PACKAGE_PIN N14 [get_ports {clk_100}]
set_property IOSTANDARD LVCMOS33 [get_ports {clk_100}]
create_clock -period 10.000 -name sys_clk [get_ports {clk_100}]

# Off-chip reset button, active low.
set_property PACKAGE_PIN P6 [get_ports {rst_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {rst_n}]
