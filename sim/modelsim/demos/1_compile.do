# Step 1: Compile all 21 RTL VHDL-93 modules and 20 testbenches
catch {quit -sim}
if {![file exists work]} {
    vlib work
}
vcom -93 -work work -f sim/filelist.f
puts "=== Compile complete: 41 VHDL-93 files compiled ==="
