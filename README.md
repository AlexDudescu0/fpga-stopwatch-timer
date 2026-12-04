\# FPGA Stopwatch \& Countdown Timer (VHDL)



A multifunctional digital timekeeping system implemented in VHDL on the \*\*Digilent Nexys A7-100T\*\* FPGA (`xa7a100tcsg324-2I`). The design uses a strictly synchronous Control Unit / Execution Unit (CU/EU) architecture to provide both a high-precision stopwatch with lap capture and a programmable countdown timer.



\---



\## Features



\* \*\*Stopwatch Mode (`SS:hh`)\*\*

&#x20; \* Counts up from `00.00` to `99.99` (seconds and hundredths of a second) with automatic rollover.

&#x20; \* \*\*Lap Capture:\*\* Freezes the current split time on the left 4 digits of the 7-segment display while the live timer continues running on the right 4 digits.

\* \*\*Countdown Timer Mode (`MM:SS`)\*\*

&#x20; \* Configurable up to `99:59` with independent minute and second adjustment (`0–59` rollover).

&#x20; \* \*\*Pause / Resume \& Abort:\*\* Pause mid-countdown or reset back to the originally configured time.

&#x20; \* \*\*Visual Alarm:\*\* Flashes `8888` at 2 Hz on the active display when the countdown reaches `00:00`.



\---



\## System Architecture



The design avoids expensive hardware division (such as Double-Dabble binary-to-BCD conversion) by using \*\*synchronous cascaded Modulo-N BCD counters\*\* driven by single-cycle `Terminal` enable flags and synchronous resets.



```mermaid

graph LR

&#x20;   subgraph Inputs

&#x20;       BTN\[Buttons: Start, Stop, Lap/Pause/Set, Inc, Dec]

&#x20;       SW\[Switches: SW0 Reset, SW1 FuncSel]

&#x20;       CLK\[100 MHz System Clock]

&#x20;   end



&#x20;   BTN --> MPG\[Button Debouncer / MPG]

&#x20;   CLK --> DIV\[Clock Dividers: 100Hz \& 2Hz]

&#x20;   

&#x20;   MPG --> CU\[Control Unit FSM]

&#x20;   SW --> CU

&#x20;   CLK --> CU



&#x20;   CU -- Control \& Load Signals --> EU\[Execution Unit]

&#x20;   DIV --> EU

&#x20;   EU -- Status Flags: StopwatchDone, TimerDone --> CU



&#x20;   EU --> MUX\[DisplayMode Multiplexer]

&#x20;   MUX --> SSD\[8-Digit 7-Segment Driver]

&#x20;   SSD --> DISP\[Anodes \& Cathodes]

```



\### Repository Structure

\* `src/` — Synthesizable VHDL modules (`top\_level.vhd`, `control\_unit.vhd`, `execution\_unit.vhd`, counters, debouncer, and 7-segment driver).

\* `sim/` — VHDL testbenches (`cu\_sim.vhd`, `project\_sim.vhd`).

\* `constraints/` — Pin mappings for the Nexys A7-100T (`constraint.xdc`).

\* `build\_project.tcl` — Vivado script to automatically reconstruct the project.



\---



\## Hardware Controls (Nexys A7-100T)



| Control | Mapping | Function |

| :--- | :--- | :--- |

| \*\*SW0\*\* | System Reset | \*\*UP:\*\* Holds system in reset (blank display). \*\*DOWN:\*\* Normal operation. |

| \*\*SW1\*\* | Mode Select (`FuncSel`) | \*\*DOWN (`0`):\*\* Stopwatch Mode. \*\*UP (`1`):\*\* Timer Mode. |

| \*\*BTNL\*\* | Start | Starts the stopwatch or timer countdown. |

| \*\*BTNR\*\* | Stop | Halts the stopwatch (clears lap) or aborts the timer back to the set value. |

| \*\*BTNC\*\* | Lap / Pause / Set | \*\*Stopwatch:\*\* Captures lap time.<br>\*\*Timer (Setup):\*\* Cycles `Idle → Set Minutes → Set Seconds → Armed`.<br>\*\*Timer (Running):\*\* Pauses / resumes countdown. |

| \*\*BTNU\*\* | Increment (`Inc`) | Increments minutes or seconds during Timer setup. |

| \*\*BTND\*\* | Decrement (`Dec`) | Decrements minutes or seconds during Timer setup. |



\---



\## Quick Start



\### 1. Stopwatch Mode

1\. Ensure \*\*SW0\*\* is `DOWN` and \*\*SW1\*\* is `DOWN` (`0000` displayed on the right 4 digits).

2\. Press \*\*BTNL\*\* to start counting.

3\. Press \*\*BTNC\*\* at any time to freeze a lap time on the left 4 digits.

4\. Press \*\*BTNR\*\* to stop, or toggle \*\*SW0\*\* (`UP` then `DOWN`) to reset to zero.



\### 2. Timer Mode

1\. Ensure \*\*SW0\*\* is `DOWN` and flip \*\*SW1\*\* `UP`.

2\. Press \*\*BTNC\*\* once, then use \*\*BTNU / BTND\*\* to set \*\*Minutes\*\*.

3\. Press \*\*BTNC\*\* a second time, then use \*\*BTNU / BTND\*\* to set \*\*Seconds\*\*.

4\. Press \*\*BTNC\*\* a third time to lock in the time, then press \*\*BTNL\*\* to start.

5\. When the `8888` blinking alarm triggers at `00:00`, toggle \*\*SW0\*\* (`UP` then `DOWN`) to clear it.



\---



\## Building in Vivado



To recreate the Vivado project locally without binary project clutter:

1\. Open \*\*Vivado\*\* (tested on v2025.2).

2\. In the \*\*Tcl Console\*\*, navigate to the root of this repository (`cd <path-to-repo>`).

3\. Run:

&#x20;  ```tcl

&#x20;  source build\_project.tcl

&#x20;  ```

4\. Run Synthesis, Implementation, and Generate Bitstream to program your Nexys A7 board.

