## ============================================================================
##  Basys3 XDC  –  Fixed-Point Fraction Calculator
##  NOTE: Pin locations are for the standard Basys3 (xc7a35tcpg236-1).
##        For simulation only (xc7a12ticsg325-1L) this file is NOT required,
##        but is provided for future synthesis / implementation on real HW.
## ============================================================================

## ----- Clock ----------------------------------------------------------------
set_property PACKAGE_PIN W5  [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]

## ----- Switches  sw[13:0] ---------------------------------------------------
set_property PACKAGE_PIN V17 [get_ports {sw[0]}]
set_property PACKAGE_PIN V16 [get_ports {sw[1]}]
set_property PACKAGE_PIN W16 [get_ports {sw[2]}]
set_property PACKAGE_PIN W17 [get_ports {sw[3]}]
set_property PACKAGE_PIN W15 [get_ports {sw[4]}]
set_property PACKAGE_PIN V15 [get_ports {sw[5]}]
set_property PACKAGE_PIN W14 [get_ports {sw[6]}]
set_property PACKAGE_PIN W13 [get_ports {sw[7]}]
set_property PACKAGE_PIN V2  [get_ports {sw[8]}]
set_property PACKAGE_PIN T3  [get_ports {sw[9]}]
set_property PACKAGE_PIN T2  [get_ports {sw[10]}]
set_property PACKAGE_PIN R3  [get_ports {sw[11]}]
set_property PACKAGE_PIN W2  [get_ports {sw[12]}]
set_property PACKAGE_PIN U1  [get_ports {sw[13]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw[*]}]

## ----- Buttons --------------------------------------------------------------
set_property PACKAGE_PIN U18 [get_ports btnC]
set_property PACKAGE_PIN T17 [get_ports btnR]
set_property IOSTANDARD LVCMOS33 [get_ports btnC]
set_property IOSTANDARD LVCMOS33 [get_ports btnR]

## ----- 7-Segment Display  (active-low cathodes) ----------------------------
##  seg[6]=a  seg[5]=b  seg[4]=c  seg[3]=d  seg[2]=e  seg[1]=f  seg[0]=g
set_property PACKAGE_PIN W7  [get_ports {seg[6]}]
set_property PACKAGE_PIN W6  [get_ports {seg[5]}]
set_property PACKAGE_PIN U8  [get_ports {seg[4]}]
set_property PACKAGE_PIN V8  [get_ports {seg[3]}]
set_property PACKAGE_PIN U5  [get_ports {seg[2]}]
set_property PACKAGE_PIN V5  [get_ports {seg[1]}]
set_property PACKAGE_PIN U7  [get_ports {seg[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[*]}]

## Decimal point
set_property PACKAGE_PIN V7  [get_ports dp]
set_property IOSTANDARD LVCMOS33 [get_ports dp]

## Anodes (active low)
set_property PACKAGE_PIN U2  [get_ports {an[0]}]
set_property PACKAGE_PIN U4  [get_ports {an[1]}]
set_property PACKAGE_PIN V4  [get_ports {an[2]}]
set_property PACKAGE_PIN W4  [get_ports {an[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[*]}]

## ----- LEDs (state indicators) ----------------------------------------------
set_property PACKAGE_PIN U16 [get_ports {led[0]}]
set_property PACKAGE_PIN E19 [get_ports {led[1]}]
set_property PACKAGE_PIN U19 [get_ports {led[2]}]
set_property PACKAGE_PIN V19 [get_ports {led[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[*]}]
