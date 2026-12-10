# FPGA Stopwatch & Countdown Timer (VHDL)

A multifunctional digital timekeeping system implemented in VHDL on the **Digilent Nexys A7-100T** FPGA (`xa7a100tcsg324-2I`). The design uses a strictly synchronous Control Unit / Execution Unit (CU/EU) architecture to provide both a high-precision stopwatch with lap capture and a programmable countdown timer. Developed for the Digital Systems Design laboratory at the Technical University of Cluj-Napoca

---

## Features

* **Stopwatch Mode (`SS:hh`)**
  * Counts up from `00.00` to `99.99` (seconds and hundredths of a second) with automatic rollover.
  * **Lap Capture:** Freezes the current split time on the left 4 digits of the 7-segment display while the live timer continues running on the right 4 digits.
* **Countdown Timer Mode (`MM:SS`)**
  * Configurable up to `99:59` with independent minute and second adjustment (`0–59` rollover).
  * **Pause / Resume & Abort:** Pause mid-countdown or reset back to the originally configured time.
  * **Visual Alarm:** Flashes `8888` at 2 Hz on the active display when the countdown reaches `00:00`.

---

## System Architecture

The design avoids expensive hardware division (such as Double-Dabble binary-to-BCD conversion) by using **synchronous cascaded Modulo-N BCD counters** driven by single-cycle `Terminal` enable flags and synchronous resets.

```mermaid
graph LR
    subgraph Inputs
        BTN[Buttons: Start, Stop, Lap/Pause/Set, Inc, Dec]
        SW[Switches: SW0 Reset, SW1 FuncSel]
        CLK[100 MHz System Clock]
    end

    BTN --> MPG[Button Debouncer / MPG]
    CLK --> DIV[Clock Dividers: 100Hz & 2Hz]
    
    MPG --> CU[Control Unit FSM]
    SW --> CU
    CLK --> CU

    CU -- Control & Load Signals --> EU[Execution Unit]
    DIV --> EU
    EU -- Status Flags: StopwatchDone, TimerDone --> CU

    EU --> MUX[DisplayMode Multiplexer]
    MUX --> SSD[8-Digit 7-Segment Driver]
    SSD --> DISP[Anodes & Cathodes]
```

### Repository Structure
* `src/` — Synthesizable VHDL modules (`top_level.vhd`, `control_unit.vhd`, `execution_unit.vhd`, counters, debouncer, and 7-segment driver).
* `sim/` — VHDL testbenches (`cu_sim.vhd`, `project_sim.vhd`).
* `constraints/` — Pin mappings for the Nexys A7-100T (`constraint.xdc`).
* `build_project.tcl` — Vivado script to automatically reconstruct the project.

---

## Hardware Controls (Nexys A7-100T)

| Control | Mapping | Function |
| :--- | :--- | :--- |
| **SW0** | System Reset | **UP:** Holds system in reset (blank display). **DOWN:** Normal operation. |
| **SW1** | Mode Select (`FuncSel`) | **DOWN (`0`):** Stopwatch Mode. **UP (`1`):** Timer Mode. |
| **BTNL** | Start | Starts the stopwatch or timer countdown. |
| **BTNR** | Stop | Halts the stopwatch (clears lap) or aborts the timer back to the set value. |
| **BTNC** | Lap / Pause / Set | **Stopwatch:** Captures lap time.<br>**Timer (Setup):** Cycles `Idle → Set Minutes → Set Seconds → Armed`.<br>**Timer (Running):** Pauses / resumes countdown. |
| **BTNU** | Increment (`Inc`) | Increments minutes or seconds during Timer setup. |
| **BTND** | Decrement (`Dec`) | Decrements minutes or seconds during Timer setup. |

---

## Quick Start

### 1. Stopwatch Mode
1. Ensure **SW0** is `DOWN` and **SW1** is `DOWN` (`0000` displayed on the right 4 digits).
2. Press **BTNL** to start counting.
3. Press **BTNC** at any time to freeze a lap time on the left 4 digits.
4. Press **BTNR** to stop, or toggle **SW0** (`UP` then `DOWN`) to reset to zero.

### 2. Timer Mode
1. Ensure **SW0** is `DOWN` and flip **SW1** `UP`.
2. Press **BTNC** once, then use **BTNU / BTND** to set **Minutes**.
3. Press **BTNC** a second time, then use **BTNU / BTND** to set **Seconds**.
4. Press **BTNC** a third time to lock in the time, then press **BTNL** to start.
5. When the `8888` blinking alarm triggers at `00:00`, toggle **SW0** (`UP` then `DOWN`) to clear it.

---

## Building in Vivado

To recreate the Vivado project locally without binary project clutter:
1. Open **Vivado** (tested on v2025.2).
2. In the **Tcl Console**, navigate to the root of this repository (`cd <path-to-repo>`).
3. Run:
   ```tcl
   source build_project.tcl
   ```
4. Run Synthesis, Implementation, and Generate Bitstream to program your Nexys A7 board.
