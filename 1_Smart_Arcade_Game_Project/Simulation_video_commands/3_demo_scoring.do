# Step 3: Scoring & High-Score Persistence showcase (tb_scoring_engine)
catch {quit -sim}
vsim -t ns work.tb_scoring_engine
add wave /tb_scoring_engine/clk /tb_scoring_engine/rst_n /tb_scoring_engine/mode /tb_scoring_engine/hit_p /tb_scoring_engine/shot_hard /tb_scoring_engine/streak_p /tb_scoring_engine/clear_score_p /tb_scoring_engine/new_round_p /tb_scoring_engine/game_over_p
add wave -radix unsigned /tb_scoring_engine/score /tb_scoring_engine/high_score
configure wave -signalnamewidth 1
run -all
wave zoom full
