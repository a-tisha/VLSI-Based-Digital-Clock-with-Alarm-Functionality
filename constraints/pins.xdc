## Master Physical Oscillator Port Connection Setup
set_property PACKAGE_PIN W5 [get_ports clk_50m]
set_property IOSTANDARD LVCMOS33 [get_ports clk_50m]

## Primary Master Hardware System Reset Button
set_property PACKAGE_PIN U18 [get_ports rst_btn]
set_property IOSTANDARD LVCMOS33 [get_ports rst_btn]

## Display Driver Component Anode Control Lines Mappings
set_property PACKAGE_PIN W4 [get_ports {an[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[3]}]
set_property PACKAGE_PIN V4 [get_ports {an[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[2]}]

## Hardware Audio Output Buzzer Line Interface Hook
set_property PACKAGE_PIN A14 [get_ports buzzer]
set_property IOSTANDARD LVCMOS33 [get_ports buzzer]