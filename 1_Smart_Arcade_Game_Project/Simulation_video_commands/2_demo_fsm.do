# Step 2: Master Game FSM showcase (tb_game_fsm)
catch {quit -sim}
vsim -t ns work.tb_game_fsm
add wave /tb_game_fsm/clk /tb_game_fsm/rst_n /tb_game_fsm/sw_on /tb_game_fsm/sw_mode /tb_game_fsm/start_p /tb_game_fsm/reset_score_p /tb_game_fsm/tick_1s /tb_game_fsm/timeout_p /tb_game_fsm/state /tb_game_fsm/mode
add wave -radix unsigned /tb_game_fsm/time_left /tb_game_fsm/lives
add wave /tb_game_fsm/new_round_p /tb_game_fsm/clear_score_p /tb_game_fsm/game_over_p
configure wave -signalnamewidth 1
run -all
wave zoom full
