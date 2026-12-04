## Calculate - Nexys4 DDR (Lab H Week 4, up to end of Part 2)

## ---------------- Part 1 ----------------
## Inputs - Switches
set_property PACKAGE_PIN J15 [get_ports A0]       ;# SW0
set_property PACKAGE_PIN L16 [get_ports A1]       ;# SW1
set_property PACKAGE_PIN M13 [get_ports B0]       ;# SW2
set_property PACKAGE_PIN R15 [get_ports B1]       ;# SW3
set_property PACKAGE_PIN V10 [get_ports Add_Sub]  ;# SW15

## Outputs - LEDs
set_property PACKAGE_PIN H17 [get_ports S0out]    ;# LD0
set_property PACKAGE_PIN K15 [get_ports S1out]    ;# LD1
set_property PACKAGE_PIN J13 [get_ports C2out]    ;# LD2
set_property PACKAGE_PIN R18 [get_ports Sign]     ;# LD4

set_property IOSTANDARD LVCMOS33 [get_ports {A1 A0 B1 B0 Add_Sub Sign C2out S1out S0out}]

## ---------------- Part 2, Step 3f ----------------
## 7-Segment Display #0 - segments (active-low)
set_property PACKAGE_PIN T10 [get_ports SegA]     ;# CA
set_property PACKAGE_PIN R10 [get_ports SegB]     ;# CB
set_property PACKAGE_PIN K16 [get_ports SegC]     ;# CC
set_property PACKAGE_PIN K13 [get_ports SegD]     ;# CD
set_property PACKAGE_PIN P15 [get_ports SegE]     ;# CE
set_property PACKAGE_PIN T11 [get_ports SegF]     ;# CF
set_property PACKAGE_PIN L18 [get_ports SegG]     ;# CG

set_property IOSTANDARD LVCMOS33 [get_ports {SegA SegB SegC SegD SegE SegF SegG}]

## ---------------- Part 2, Step 4c ----------------
## Anodes 1-7 (driven to 1 to turn those digits off)
set_property PACKAGE_PIN J18 [get_ports Anode1]   ;# AN1
set_property PACKAGE_PIN T9  [get_ports Anode2]   ;# AN2
set_property PACKAGE_PIN J14 [get_ports Anode3]   ;# AN3
set_property PACKAGE_PIN P14 [get_ports Anode4]   ;# AN4
set_property PACKAGE_PIN T14 [get_ports Anode5]   ;# AN5
set_property PACKAGE_PIN K2  [get_ports Anode6]   ;# AN6
set_property PACKAGE_PIN U13 [get_ports Anode7]   ;# AN7

set_property IOSTANDARD LVCMOS33 [get_ports {Anode1 Anode2 Anode3 Anode4 Anode5 Anode6 Anode7}]