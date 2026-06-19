# 🗜️ VLSI-Based Digital Clock with Alarm Functionality

[cite_start]A parameterizable, low-power digital clock timebase core and hardware scheduler engineered in synthesizable Verilog to process real-time timekeeping tracking alongside flexible visual user interface states[cite: 1504, 1506]. [cite_start]This system integrates advanced front-end hardware design structures—including **Single-Clock Domain Enable Generators**, **Dual-Flip-Flop Input Metastability Protections**, and a **Context-Steered User Interface State Controller**—to achieve robust timing margins, lower dynamic switching power, and flicker-free multiplexed seven-segment configurations on layout fabrics[cite: 1507, 1876, 2247]. [cite_start]This project serves as a comprehensive portfolio piece demonstrating advanced digital design principles, power-performance-area (PPA) trade-offs, and rigorous simulation-based hardware verification[cite: 1514, 1876].

---

## 🚀 Overview

[cite_start]In modern IoT edge nodes, wearables, smart home appliances, and automotive cluster networks, local timebases and hardware schedulers are critical elements[cite: 1875]. [cite_start]In these power-sensitive and reliability-first domains, minimizing switching noise and maintaining deterministic local execution loops without soft-processor overhead are vital key performance indicators (KPIs)[cite: 1876, 2247].

[cite_start]Traditional simple clock designs often use gated clock lines or ripple counters to slow down high-frequency oscillator inputs[cite: 1892]. [cite_start]This introduces severe clock skew hazards, glitching anomalies, and multi-frequency Clock Domain Crossing (CDC) synchronization pain across the design datapath[cite: 1892].

[cite_start]This project solves this design challenge by executing a multi-layered, single-clock-domain priority micro-architecture cascade[cite: 1888, 1891]:

1. [cite_start]**Synchronous Clock-Enable Ticks:** Rather than dividing raw clock nets directly, the design uses a single master oscillator split internally into specific clock-enable strobes (1 kHz and 1 Hz) to eliminate clock tree skew and significantly drop dynamic power consumption[cite: 1891, 1892, 2247].
2. [cite_start]**Tactile Metastability Protection:** Raw tactile pushbuttons pass through dual-stage flip-flop synchronizers paired with strict stable sampling counters to completely filter mechanical contact bounce and prevent metastable states from entering the logic core[cite: 1912, 1918].
3. [cite_start]**Context-Steered UI FSM Core:** Real-time user modifications route through a robust state machine that maps physical button pulses dynamically across standard clock registers, alarm schedules, and display formats based on the current context[cite: 2097, 2109, 2121].

### ✨ Key Features
* [cite_start]**Parameterizable Architecture Core:** Fully parameterizable design configuration allowing the system baseline to adapt to custom input oscillator values (e.g., 50 MHz) seamlessly[cite: 1506, 1882].
* [cite_start]**Advanced Automation Modes:** Integrated support for four explicit menu states managed by an interface FSM: regular `VIEW` mode, `SET_TIME` calibration, `SET_ALARM` scheduling, and 12/24-hour display format switching[cite: 1506, 2109].
* [cite_start]**Real-World Alarm Scheduler:** Hardwired digital comparators continuously analyze the live time arrays against alarm registers, prompting a 60-second auto-stop ring interval paired with a 5-minute snooze loop layout[cite: 1506, 1886, 2016].
* [cite_start]**Flicker-Free Display Driver:** Merges look-ahead binary dividers with an active-low segment decoder array running a 250 Hz digit-scanning loop to ensure steady visual performance[cite: 1507, 2062, 2072].
* [cite_start]**Self-Checking Verification Rigor:** Paired with a comprehensive stimulus testbench that exercises extreme rollover boundaries, executes manual button edits, and dumps Value Change Dumps (`.vcd`) to analyze switching safety[cite: 1507, 1619, 2201].

---

## 🛠️ Tech Stack
* **Language Framework:** Verilog HDL (IEEE 1364-2001 Standard Compliant)
* [cite_start]**Verification & Simulation Core:** Icarus Verilog Compiler (`iverilog`), GTKWave Visual Signal Tracer [cite: 1507]
* [cite_start]**Synthesis & Implementation Suite:** Yosys Open RTL Synthesis Engine Suite / AMD Xilinx Vivado (Targeting Artix-7 Topologies) [cite: 1507, 2234]

---

## 🏗️ Project Structure
```text
VLSI-Digital-Clock-Alarm/
├── rtl/                        # Synthesizable Register-Transfer Level Modules [cite: 1695]
│   ├── clk_en.v                # Single-clock strobe generator scaling baseline ticks [cite: 1888, 1894]
│   ├── debounce_sync.v         # Asynchronous pulse conditioners and toggle noise filters [cite: 1888, 1914]
│   ├── time_core.v             # Carry-lookahead calendar counters tracking HH:MM:SS roll-overs [cite: 1888, 1937]
│   ├── alarm_fsm.v             # Hardwired alarm comparators managing auto-cutoff and snooze loops [cite: 1888, 1985]
│   ├── buzzer.v                # Pulse Width Modulation square acoustic wave frequency generator [cite: 1888, 2031]
│   ├── seg_mux.v               # 4-digit common-anode 7-segment display scanner and visual decoder [cite: 1888, 2056]
│   ├── ui_fsm.v                # Context-steered tactile menu system navigation core [cite: 1888, 2101]
│   └── top.v                   # Synthesizable structural top-level system master interconnect wrapper [cite: 1888, 2141]
├── tb/                         # Functional Verification & Test Stimulus Suites [cite: 1696]
│   └── clock_tb.v              # Automated self-checking simulation verification test harness [cite: 1507, 2201]
├── constraints/                # Target Floorplanning Board Resource Map Constraints [cite: 1697]
│   └── pins.xdc                # Vivado Xilinx hardware physical pin mapping configuration rules [cite: 1507, 2234]
├── simulation/                 # Local Sandbox Holding Compiled Logic Snapshots [cite: 1698]
│   └── clock_sim               # Executable compilation runtime snapshot binary [cite: 2201]
├── waveforms/                  # Storage Sandbox for Value Change Dump System Logs [cite: 1699]
│   └── clock.vcd               # Exported simulation timing tracks for wave analysis [cite: 1507, 2214]
├── reports/                    # Circuit utilization data and inferred area summaries [cite: 1700]
├── images/                     # Visual presentation captures and portfolio assets [cite: 1701]
├── docs/                       # Specifications and technical interview reference indexes [cite: 1702]
├── requirements.txt            # Operational python linting environment blueprints [cite: 1507]
└── .gitignore                  # Custom tool tracking exclusion metrics [cite: 1704]