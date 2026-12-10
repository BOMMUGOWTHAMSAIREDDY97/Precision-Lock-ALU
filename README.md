# Precision-Lock ALU

## Precision-Change Telemetry and Configurable Arithmetic Datapath using Verilog and SKY130HD

A complete RTL-to-GDSII VLSI project implementing a signed 16-bit arithmetic datapath (`precision_lock_system_opt`) with automatic signed 8-bit operand eligibility detection, 8-bit/16-bit dynamic precision selection with 16-bit overflow fallback, and hardware precision-transition telemetry on the open-source SKY130HD standard-cell library.

![Precision-Lock ALU RTL Architecture](docs/precision_lock_rtl.svg)

---

## Project Features

- **Signed 16-bit Arithmetic (`ADD` / `SUB`)**: Supports signed 16-bit addition (`operation = 2'b00`) and subtraction (`operation = 2'b01`); invalid opcodes (`2'b10`, `2'b11`) deterministically return `result = 16'sd0` with `precision_mode = 1'b0`.
- **Automatic Signed 8-bit Operand Detection**: Checks sign-extension uniformity across upper bits (`[15:8] == {8{operand[7]}}`) to detect when both inputs lie within `[-128, 127]`.
- **16-bit Fallback on 8-bit Overflow**: Evaluates the 9-bit signed reduced result in parallel; selects the sign-extended 8-bit result (`precision_mode = 1'b1`) only when both operands fit in signed 8-bit and the reduced result remains within `[-128, 127]`, otherwise falling back to the full 16-bit result (`precision_mode = 1'b0`).
- **Precision Transition Telemetry**: Synchronous profiler tracking total valid operations, 8-bit operations, 16-bit operations, and precision-mode switches between consecutive valid operations.
- **Saturating 16-bit Counters**: All counters saturate at `16'hFFFF` to prevent wraparound on long workloads.
- **Physical-Design Optimized Architecture**: Includes both the full telemetry RTL (`precision_lock_system` with combinational integer percentage division) and the physical-design RTL (`precision_lock_system_opt`), which removes the divider from the synthesized datapath.

---

## Architecture

![Precision-Lock System Top-Level Diagram](docs/precision_lock_paper_wide.svg)

### 1. Precision Detector (`precision_detector`)
- **Source**: [`rtl/precision_detector.v`](rtl/precision_detector.v)
- **Inputs**: `operand_a [15:0]`, `operand_b [15:0]` (signed)
- **Output**: `precision_8_candidate`
- **Behavior**: Asserts `precision_8_candidate` combinationally when both `operand_a` and `operand_b` are sign-extended 8-bit integers (`[-128, 127]`).

![Precision Detector Schematic](docs/precision_detector.png)

### 2. Precision-Lock ALU (`precision_lock_alu`)
- **Source**: [`rtl/precision_lock_alu.v`](rtl/precision_lock_alu.v)
- **Inputs**: `operand_a [15:0]`, `operand_b [15:0]` (signed), `operation [1:0]`
- **Outputs**: `result [15:0]` (signed), `precision_mode`
- **Behavior**:
  - `2'b00` (Addition) and `2'b01` (Subtraction) compute a 9-bit signed `reduced_result` on `[7:0]` and a 16-bit `full_result`.
  - If `operands_fit_8` is true and `-128 <= reduced_result <= 127`, drives `result = {{8{reduced_result[7]}}, reduced_result[7:0]}` and `precision_mode = 1'b1`.
  - Otherwise, drives `result = full_result` and `precision_mode = 1'b0`.

### 3. Precision Transition Profiler (`precision_transition_profiler` & `precision_transition_profiler_opt`)
- **Sources**: [`rtl/precision_transition_profiler.v`](rtl/precision_transition_profiler.v), [`rtl/precision_transition_profiler_opt.v`](rtl/precision_transition_profiler_opt.v)
- **Inputs**: `clk`, `reset` (async active-high), `operation_valid`, `precision_mode`
- **Outputs**: `total_count [15:0]`, `count_8bit [15:0]`, `count_16bit [15:0]`, `transition_count [15:0]` (plus `percentage_8bit [6:0]` and `percentage_16bit [6:0]` in the non-`_opt` module)
- **Behavior**: Updates counters only on rising `clk` when `operation_valid` is asserted; uses `previous_mode` and `previous_mode_valid` so the first valid operation after reset is never counted as a transition.

### 4. Integrated System (`precision_lock_system` & `precision_lock_system_opt`)
- **Sources**: [`rtl/precision_lock_system.v`](rtl/precision_lock_system.v), [`rtl/precision_lock_system_opt.v`](rtl/precision_lock_system_opt.v)
- Connects `precision_detector`, `precision_lock_alu`, and the profiler into a unified system. `precision_lock_system_opt` is the physical-design top module taken through synthesis, PnR, extraction, DRC, and LVS.

### 5. Conventional 16-bit Baseline (`conventional_16bit_alu` & comparison wrappers)
- **Sources**: [`rtl/conventional_16bit_alu.v`](rtl/conventional_16bit_alu.v), [`physical_design/comparison/`](physical_design/comparison/)
- Provides a standard 16-bit add/sub baseline (`conventional_alu_compare_top` and `conventional_alu_system_baseline`) for area, timing, and VCD-annotated power comparisons.

---

## Tools and Technologies

| Category | Tool / Technology | Role in Flow |
|---|---|---|
| **HDL** | Verilog-2005 | RTL design and testbenches |
| **Linting** | Verilator (`--lint-only -Wall`) | Static width, timescale, and unused-signal checks |
| **Simulation & Waveforms** | Icarus Verilog (`iverilog` / `vvp`), GTKWave | RTL, gate-level, and 4,107-operation VCD generation |
| **Synthesis & LEC** | Yosys + ABC | RTL synthesis, SKY130HD mapping, and formal equivalence (`equiv_induct` / `equiv_simple`) |
| **Physical Design & STA** | OpenROAD / OpenROAD-flow-scripts | Floorplan, placement, CTS, routing, RC extraction (SPEF), timing, IR drop, and power |
| **Signoff Verification** | KLayout (`0.28.16`) | DRC (FEOL, BEOL, OFFGRID) and LVS extraction/comparison |
| **Technology PDK** | SKY130HD (`sky130_fd_sc_hd__tt_025C_1v80`) | Standard-cell library, LEF/LIB/CDL/GDS |

---

## Project Structure

```text
Precision_Lock_ALU/
├── rtl/                                  # Golden RTL modules (ALU, detector, profilers, system tops, baseline)
├── testbench/                            # Module, system, baseline, and gate-level Verilog testbenches
├── simulation/
│   ├── gtkwave_images/                   # Captured GTKWave waveform screenshots
│   └── waveforms/                        # Generated VCD simulation dumps
├── synthesis/                            # Yosys synthesis netlists and reports
├── physical_design/
│   ├── config/                           # OpenROAD config.mk and constraint.sdc (20 ns clock)
│   ├── src/                              # Physical-design RTL sources (synced with rtl/)
│   ├── synthesis/                        # Stand-alone ALU comparison synthesis scripts & mapped netlists
│   ├── comparison/                       # Baseline vs Precision-Lock comparison wrappers
│   ├── reports/                          # OpenROAD 6_finish.rpt, power logs, power summary, synth comparison logs
│   ├── final_outputs/                    # Signoff GDS, ODB, DEF, gate-level Verilog, SDC, and SPEF
│   ├── images/                           # OpenROAD layout renders (placement, routing, clocks, IR drop, etc.)
│   └── verification/
│       ├── drc/                          # KLayout SKY130HD DRC rule deck, logs, and .lyrdb databases
│       └── lvs/                          # KLayout LVS script, reference CDL builder, extracted netlist, .lyrdb
├── experiments/
│   ├── baseline_v1/                      # Core ALU comparison VCDs, OpenROAD reports, and backups
│   └── full_system_validation/           # 4,107-op gate-level validation, sanitized cell library, power logs
├── docs/                                 # Architecture SVGs, top-level render, and component list
└── paper_figures/                        # Publication-ready physical design figures
```

---

## Physical Design Results

All physical design metrics below are taken from [`physical_design/reports/6_finish.rpt`](physical_design/reports/6_finish.rpt), [`physical_design/reports/power_summary.txt`](physical_design/reports/power_summary.txt), and [`experiments/full_system_validation/full_system_vcd_power.log`](experiments/full_system_validation/full_system_vcd_power.log) (`precision_lock_system_opt`, SKY130HD `TT`, 25 °C, 1.8 V):

| Parameter | Result |
|---|---:|
| Technology | SKY130HD (`sky130_fd_sc_hd__tt_025C_1v80`) |
| Die area | 117.65 µm × 117.65 µm (13,841.52 µm²) |
| Reported standard-cell design area | 6,978 µm² (54% utilization) |
| Placed instances | 2,018 total (719 active cells, 172 tap cells, 1,127 fill cells) |
| Sequential cells (`dfrtp_1`) | 66 |
| Signal nets / Extracted RC nets | 805 nets in DEF / 770 `D_NET`s in SPEF |
| Clock period constraint | 20.00 ns (50 MHz) |
| Reported minimum clock period | 8.42 ns |
| Corresponding estimated `fmax` | 118.78 MHz |
| Setup / Hold / Slew / Cap / Fanout violations | 0 / 0 / 0 / 0 / 0 |
| Worst setup slack / Setup skew | 11.58 ns / 0.01 ns |
| Worst-case IR drop (`VDD` / `VSS`) | 4.59 × 10⁻⁵ V / 5.87 × 10⁻⁵ V (0.00%) |
| Post-route power (5-op gate-level VCD) | 0.460 mW (Seq: 0.145 mW, Comb: 0.168 mW, Clk: 0.147 mW, Leak: 3.12 nW) |
| Post-route power (4,107-op full-system VCD) | 0.544 mW (Seq: 0.147 mW, Comb: 0.250 mW, Clk: 0.147 mW, Leak: 3.05 nW) |

### Core Datapath Comparison (`experiments/baseline_v1/`)

| Metric | Conventional 16-bit Core (`conventional_alu_core_compare`) | Precision-Lock Core (`precision_lock_core_compare`) |
|---|---:|---:|
| Reported design area | 1,720 µm² (61% util) | 2,846 µm² (52% util) |
| Minimum clock period / `fmax` | 7.65 ns / 130.69 MHz | 8.43 ns / 118.61 MHz |
| Setup / Hold violations | 0 / 0 | 0 / 0 |
| VCD-annotated total power | 0.289 mW | 0.355 mW |

> **Note**: Timing and power figures come from OpenROAD/OpenSTA post-route reports using extracted SPEF parasitics and VCD activity annotation (`2,534` annotated pins, `0` unannotated), not measured silicon.

---

## Final Physical Design Files

The [`physical_design/final_outputs/`](physical_design/final_outputs/) directory contains the signoff physical deliverables for `precision_lock_system_opt`:

- [`6_final.gds`](physical_design/final_outputs/6_final.gds): Final GDSII layout (`117.65 µm × 117.65 µm`, 82 cells, 121 top-level pin labels across `met2`, `met3`, and `met5`)
- [`6_final.odb`](physical_design/final_outputs/6_final.odb): OpenROAD physical design database
- [`6_final.def`](physical_design/final_outputs/6_final.def): Placed and routed DEF (2,018 components, 121 pins, 805 nets, `VDD`/`VSS` power grid)
- [`6_final.v`](physical_design/final_outputs/6_final.v): Post-route gate-level Verilog netlist (719 standard-cell instances, 0 unconnected pins)
- [`6_final.sdc`](physical_design/final_outputs/6_final.sdc): Final propagated-clock timing constraints (`core_clock` = 20.0 ns, 2.0 ns I/O delays)
- [`6_final.spef`](physical_design/final_outputs/6_final.spef): Extracted RC parasitic network (770 `D_NET`s)

---

## Verification

### 1. RTL Lint & Source Synchronization
All RTL modules in `rtl/` and `physical_design/src/` pass `verilator --lint-only -Wall` with **0 warnings and 0 errors**, and shared sources between `rtl/` and `physical_design/src/` are identical.

```bash
verilator --lint-only -Wall rtl/precision_lock_system_opt.v rtl/precision_detector.v rtl/precision_lock_alu.v rtl/precision_transition_profiler_opt.v
verilator --lint-only -Wall rtl/precision_lock_system.v rtl/precision_detector.v rtl/precision_lock_alu.v rtl/precision_transition_profiler.v
verilator --lint-only -Wall rtl/conventional_16bit_alu.v
```

### 2. RTL Unit & System Testbenches (`iverilog` / `vvp`)
All 7 RTL testbenches pass with 0 failures:
- `testbench/precision_detector_tb.v`: **8 / 8 PASS**
- `testbench/precision_lock_alu_tb.v`: **15 / 15 PASS**
- `testbench/precision_transition_profiler_tb.v`: **3 / 3 PASS**
- `testbench/precision_transition_profiler_opt_tb.v`: **2 / 2 PASS**
- `testbench/precision_lock_system_tb.v`: **6 / 6 PASS**
- `testbench/precision_lock_system_opt_tb.v`: **4 / 4 PASS**
- `testbench/conventional_16bit_alu_tb.v`: **10 / 10 PASS**

Waveforms are saved in [`simulation/waveforms/`](simulation/waveforms/).

### 3. Gate-Level & Full-System Post-Route Simulation
Using the standalone SKY130HD simulation library in [`experiments/full_system_validation/sky130_fd_sc_hd_sanitized.v`](experiments/full_system_validation/sky130_fd_sc_hd_sanitized.v) against [`physical_design/final_outputs/6_final.v`](physical_design/final_outputs/6_final.v):

```bash
# Directed gate-level test (4/4 checks PASS)
iverilog -DFUNCTIONAL -DUNIT_DELAY="#1" -o /tmp/gate_tb.vvp \
  experiments/full_system_validation/sky130_fd_sc_hd_sanitized.v \
  physical_design/final_outputs/6_final.v \
  testbench/precision_lock_system_opt_gate_tb.v && vvp /tmp/gate_tb.vvp

# 4,107-operation full-system gate-level validation (0 mismatches)
iverilog -DFUNCTIONAL -DUNIT_DELAY="#1" -o /tmp/full_sys.vvp \
  experiments/full_system_validation/sky130_fd_sc_hd_sanitized.v \
  physical_design/final_outputs/6_final.v \
  experiments/full_system_validation/full_system_power_tb.v && vvp /tmp/full_sys.vvp
```

Full-system validation summary: **4,107 operations tested**, **0 arithmetic mismatches**, `total_count = 4107`, `count_8bit = 1537`, `count_16bit = 2570`, `transition_count = 657` (**PASS**).

### 4. Formal Equivalence Checking (Yosys)
Yosys `equiv_induct` / `equiv_simple` proves formal equivalence across:
- `rtl/precision_lock_system_opt.v` vs `synthesis/precision_lock_system_opt_synth.v` (**PASS**)
- `rtl/precision_lock_system_opt.v` vs `physical_design/final_outputs/6_final.v` (**PASS**)
- `rtl/precision_lock_alu.v` vs `physical_design/synthesis/precision_lock_alu_mapped.v` (**PASS**)
- `rtl/conventional_16bit_alu.v` vs `physical_design/synthesis/conventional_alu_mapped.v` (**PASS**)

### 5. Physical Signoff: DRC & LVS (KLayout)
- **DRC** ([`physical_design/verification/drc/README.md`](physical_design/verification/drc/README.md)):
  - Initial BEOL + OFFGRID (`precision_lock_drc.lyrdb`, 166 categories): **0 violation markers**
  - Full FEOL + BEOL + OFFGRID (`sky130hd_feol_enabled.lydrc` -> `precision_lock_feol_background.lyrdb`, 426 categories): **0 violation markers**
- **LVS** ([`physical_design/verification/lvs/lvs_signoff.log`](physical_design/verification/lvs/lvs_signoff.log)):
  - Verified [`6_final.gds`](physical_design/final_outputs/6_final.gds) against [`precision_lock_system_opt_reference.cdl`](physical_design/verification/lvs/precision_lock_system_opt_reference.cdl) via KLayout: **121 / 121 top-level pins connected**, **`INFO : Congratulations! Netlists match.`**

---

## Physical Design Visual Results

### Top-Level Architecture View
![Precision-Lock Top-Level View](docs/precision_lock_top.png)

### Final Placement
![Final Placement](physical_design/images/final_placement.webp.png)

### Final Routing
![Final Routing](physical_design/images/final_routing.webp.png)

### Clock Distribution
![Clock Distribution](physical_design/images/final_clocks.webp.png)

### IR Drop Analysis
![IR Drop Analysis](physical_design/images/final_ir_drop.webp.png)

### Routing Congestion
![Routing Congestion](physical_design/images/final_congestion.webp.png)

### Timing Resizer Buffering
![Resizer View](physical_design/images/final_resizer.webp.png)

### Worst Timing Path
![Worst Timing Path](physical_design/images/final_worst_path.webp.png)

### Complete Physical Design View
![Complete Physical Design](physical_design/images/final_all.webp.png)

---

## GTKWave Simulation Results

### Integrated Precision-Lock ALU System Waveform
Demonstrates the five-operation test sequence from [`testbench/precision_lock_system_tb.v`](testbench/precision_lock_system_tb.v):
`25 + 50 = 75` (`8-bit`), `100 + 50 = 150` (`16-bit`), `20 + 10 = 30` (`8-bit`), `300 + 100 = 400` (`16-bit`), and `80 - 20 = 60` (`8-bit`), resulting in `total_count = 5`, `count_8bit = 3` (`60%`), `count_16bit = 2` (`40%`), and `transition_count = 4`.

![Precision-Lock ALU GTKWave Simulation](simulation/gtkwave_images/precision_lock_system_waveform.png)

---

## Author

**BOMMU GOWTHAM SAI REDDY**

---

## License

No license has been assigned yet.
