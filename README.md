# Lasicoon — FPGA Smart Laser-Turret Arcade Game

![VHDL-93](https://img.shields.io/badge/HDL-VHDL--93-blue)
![FPGA](https://img.shields.io/badge/FPGA-Terasic%20DE10--Lite%20(MAX%2010)-red)
![Arduino](https://img.shields.io/badge/Sensor%20Bridge-Arduino%20Uno-00979D)
![Testbenches](https://img.shields.io/badge/Verification-20%20VHDL%20Testbenches-brightgreen)
![Quartus](https://img.shields.io/badge/Synthesis-Quartus%20Prime%20Lite-orange)

A physical **laser-turret arcade shooting gallery** engineered on an **Intel MAX 10 FPGA (Terasic DE10-Lite)** paired with an **Arduino Uno** analog sensor bridge. All game state, 38 kHz IR modulation, servo PWM generation, hit/streak scoring, adaptive night-mode detection, and multi-tone audio synthesis run in **pure, synthesis-verified VHDL-93 RTL** — using zero soft-core CPUs, zero memory blocks, and only **5% of the FPGA's logic elements**.

---

## Key Features

- **2-Axis Motorized Turret & IR Optics:** Analog joystick controls a pan/tilt SG90 servo turret (`50 Hz` PWM) equipped with a red laser sight and a `38 kHz` modulated `940 nm` IR emitter (`150 ms` burst window, `400 ms` cooldown).
- **4 Motorized Pop-Up Targets:** Each target pairs a `TSOP1738` IR receiver with an SG90 rotator servo, driven by an LFSR-randomized target scheduler.
- **Two Distinct Game Modes:**
  - **Mode 1 — Timed Arcade:** `60`-second countdown (`ROUND_SECONDS = 60`). Score as many hits as possible before time runs out.
  - **Mode 2 — Survival ("Targets Shoot Back"):** Start with `3` lives (`LIVES_START = 3`). Targets pop up for `3.0 s` initially and speed up by `300 ms` every `3` hits (down to `1.2 s`). Missing a target before it times out costs a life.
- **Adaptive Night Mode (2x Hard-Shot Bonus):** An LDR light sensor calibrates a 16-sample room baseline during `S_READY`. When ambient light drops below `(baseline - MARGIN)` with hysteresis, Night Mode activates — disabling the laser sight and awarding **2 pts** per hit instead of **1 pt**.
- **Streak Multiplier & High-Score Persistence:** Hitting all `4` unique targets within a `10 s` window awards a **+3 pt** streak bonus (`PTS_STREAK = 3`). Separate high scores (`000`–`999`) are tracked per mode.
- **On-Board Telemetry & Piezo Audio:** `HEX5..HEX0` 7-segment displays show countdown, score/high-score, and active mode; `LEDR[6:0]` indicate lives, night mode, hit, miss, and streak events; a passive piezo buzzer plays distinct multi-tone melodies for hits, misses, timeouts, streaks, and game over.

---

## System Architecture

```mermaid
flowchart LR
    subgraph Arduino["Arduino Uno (Analog Bridge)"]
        JOY["2-Axis Joystick (A1, A2)"]
        LDR["LDR Light Sensor (A0)"]
        UART_TX["SoftwareSerial TX (9600 baud)\n{0xFF, x, y, ldr}"]
        JOY --> UART_TX
        LDR --> UART_TX
    end

    subgraph FPGA["Terasic DE10-Lite (Intel MAX 10 — 50 MHz RTL)"]
        direction TB
        RX["uart_rx + sensor_frame_parser"]
        DEC["joystick_decoder + night_mode"]
        FSM["game_fsm + streak_tracker + scoring_engine"]
        TUR["turret_ctrl + servo_pwm"]
        SHOOT["ir_burst_tx + hit_detector"]
        TARG["lfsr_rng + target_scheduler + target_servo_ctrl"]
        OUT["seven_seg_driver + status_leds + audio_gen"]

        RX --> DEC
        DEC --> TUR
        DEC --> FSM
        SHOOT --> FSM
        TARG --> FSM
        FSM --> OUT
    end

    subgraph HW["Physical Arcade Hardware"]
        SERVOS["2x Turret SG90 Servos\n+ 4x Target SG90 Servos"]
        OPTICS["38 kHz IR LED + Laser Sight\n+ 4x TSOP1738 Receivers"]
        IO["7-Seg (HEX5..0), LEDR[6:0],\nFire Button, Piezo Buzzer"]
    end

    UART_TX -->|"3.3V Divider -> GPIO[0]"| RX
    TUR --> SERVOS
    TARG --> SERVOS
    SHOOT <--> OPTICS
    OUT --> IO
```

---

## FPGA Resource Utilization

Synthesized and fitted in **Quartus Prime 25.1 Lite** targeting **Intel MAX 10 (`10M50DAF484C7G`)** at `50 MHz`:

| Resource | Used | Available | Utilization |
| :--- | :---: | :---: | :---: |
| Total Logic Elements | 2,255 | 49,760 | 5% |
| Dedicated Logic Registers | 747 | 49,760 | 2% |
| Total I/O Pins | 107 | 360 | 30% |
| Embedded Memory Bits | 0 | 1,677,312 | 0% |
| Embedded Multipliers (DSP) | 0 | 288 | 0% |
| PLLs | 0 | 4 | 0% |

---

## Repository Structure

```text
lasicoon/
├── fpga/
│   ├── quartus/                  # Quartus Prime project (arcade_game.qpf, .qsf, .sdc)
│   └── src/
│       ├── top_level.vhd         # Structural top-level wiring DE10-Lite I/O & GPIO
│       ├── common/               # game_pkg, tick_gen, servo_pwm, lfsr_rng
│       ├── input/                # input_sync_debounce, uart_rx, sensor_frame_parser,
│       │                         # joystick_decoder, night_mode
│       ├── shooter/              # ir_burst_tx (38 kHz), hit_detector
│       ├── turret/               # turret_ctrl (pan/tilt positioning)
│       ├── targets/              # target_scheduler, target_servo_ctrl
│       ├── game/                 # game_fsm, streak_tracker, scoring_engine
│       └── output/               # seven_seg_driver, status_leds, audio_gen
├── sim/
│   ├── tb/                       # 20 self-checking VHDL-93 unit & integration testbenches
│   ├── filelist.f                # Ordered compilation list (21 RTL + 20 TB files)
│   ├── tb_list.txt               # List of all 20 testbench entities
│   ├── ghdl/run_all.sh           # GHDL batch compile & simulation runner
│   └── modelsim/
│       ├── run_all.do            # ModelSim batch runner
│       └── demos/                # Waveform showcase scripts (FSM, scoring, top-level)
├── arduino/
│   └── sensor_reader/
│       └── sensor_reader.ino     # 9600-baud UART sensor frame streamer
├── docs/
│   └── pin_assignment.md         # Complete DE10-Lite pinout, GPIO map & power rail rules
└── part1_clock/                  # CSEN605 Part 1: VHDL Digital Clock + ModelSim waveform
```

---

## Getting Started

### 1. Run All 20 VHDL Simulations
**Using ModelSim** (from repository root):
```tcl
do sim/modelsim/run_all.do
```
Or run interactive waveform demos for the FSM, scoring engine, or full top-level integration using the scripts in [sim/modelsim/demos/](sim/modelsim/demos/).

**Using GHDL** (from repository root):
```bash
./sim/ghdl/run_all.sh
```

### 2. Synthesize & Program the DE10-Lite
1. Open [fpga/quartus/arcade_game.qpf](fpga/quartus/arcade_game.qpf) in Intel Quartus Prime.
2. Run **Compile Design** (Analysis & Synthesis, Fitter, Assembler, Timing Analyzer).
3. Program the board via **Quartus Programmer** (`USB-Blaster`).
4. Wire external peripherals following [docs/pin_assignment.md](docs/pin_assignment.md) (keep Turret `5V` Rail A and Target `5V` Rail B isolated with a common `GND` bus).

### 3. Flash the Arduino Sensor Bridge
Open [arduino/sensor_reader/sensor_reader.ino](arduino/sensor_reader/sensor_reader.ino) in the Arduino IDE and upload it to an Arduino Uno.

---

## Verification

All **20 VHDL-93 testbenches** in [sim/tb/](sim/tb/) use self-checking assertions covering:
- **Common & Timing:** `tb_tick_gen`, `tb_servo_pwm`, `tb_lfsr_rng`
- **Input & UART Link:** `tb_input_sync_debounce`, `tb_uart_rx`, `tb_sensor_frame_parser`, `tb_joystick_decoder`, `tb_night_mode`
- **Shooter & Turret:** `tb_ir_burst_tx`, `tb_hit_detector`, `tb_turret_ctrl`
- **Targets & Game Logic:** `tb_target_servo_ctrl`, `tb_target_scheduler`, `tb_game_fsm`, `tb_streak_tracker`, `tb_scoring_engine`
- **Outputs & Integration:** `tb_seven_seg_driver`, `tb_status_leds`, `tb_audio_gen`, `tb_top_level`
