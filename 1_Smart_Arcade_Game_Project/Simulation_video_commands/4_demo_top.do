# Step 4: Full-System Top-Level Integration showcase (tb_top_level)
catch {quit -sim}
vsim -t ns work.tb_top_level
add wave /tb_top_level/SW(0) /tb_top_level/SW(1) /tb_top_level/KEY(0) /tb_top_level/KEY(1) /tb_top_level/uart_tx_tb /tb_top_level/fire_btn_n_tb
add wave -radix hex /tb_top_level/HEX0 /tb_top_level/HEX1 /tb_top_level/HEX4 /tb_top_level/HEX5
add wave /tb_top_level/GPIO(2) /tb_top_level/GPIO(3) /tb_top_level/GPIO(4) /tb_top_level/GPIO(15)
configure wave -signalnamewidth 1
run -all
wave zoom full
