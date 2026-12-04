
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity cu_sim is
--  Port ( );
end cu_sim;

architecture Behavioral of cu_sim is
component control_unit is
    Port ( FuncSelect : in STD_LOGIC;
           Start : in STD_LOGIC;
           Stop : in STD_LOGIC;
           Lap_Pause : in STD_LOGIC;
           Reset : in STD_LOGIC;
           Clk : in STD_LOGIC;
           SetTime : in STD_LOGIC;
           Inc : in STD_LOGIC;
           Dec : in STD_LOGIC;
           StopwatchDone : in STD_LOGIC;
           TimerDone : in STD_LOGIC;
           EnableMT : out STD_LOGIC;
           ResetMT : out STD_LOGIC;
           ResetMH : out STD_LOGIC;
           ResetSU : out STD_LOGIC;
           ResetST : out STD_LOGIC;
           ResetLapReg : out STD_LOGIC;
           LoadLapReg : out STD_LOGIC;
           ResetSU2 : out STD_LOGIC;
           EnableSU2 : out STD_LOGIC;
           ResetST2 : out STD_LOGIC;
           ResetMU : out STD_LOGIC;
           ResetMinT : out STD_LOGIC;
           LoadSU2 : out STD_LOGIC;
           LoadST2 : out STD_LOGIC;
           LoadMU : out STD_LOGIC;
           LoadMinT : out STD_LOGIC;
           ResetMinBCD : out STD_LOGIC;
           EnableMinBCD : out STD_LOGIC;
           ResetSecBCD : out STD_LOGIC;
           EnableSecBCD : out STD_LOGIC;
           EnableUp : out STD_LOGIC;
           EnableDown : out STD_LOGIC);
end component;
signal funcSel, start, stop, lapPause, rst, clk, setTime, inc, dec, stopwDone, tmrDone, enMT, rstMT, rstMH, rstSU, rstST, rstLR, loadLR: std_logic := '0';
signal rstSU2, enSU2, rstST2, rstMU, rstMinT, loadSU2, loadST2, loadMU, loadMinT, rstMinBCD, enMinBCD, rstSecBCD, enSecBCD, enUp, enDown: std_logic := '0';
constant clk_period: time := 10ns;
begin
cu: control_unit port map (
        FuncSelect => funcSel,
        Start => start,
        Stop => stop,
        Lap_Pause => lapPause,
        Reset => rst,
        Clk => clk,
        SetTime => setTime,
        Inc => inc,
        Dec => dec,
        StopwatchDone => stopwDone,
        TimerDone => tmrDone,
        EnableMT => enMT,
        ResetMT => rstMT,
        ResetMH => rstMH,
        ResetSU => rstSU,
        ResetST => rstST,
        ResetLapReg => rstLR,
        LoadLapReg => loadLR,
        ResetSU2 => rstSU2,
        EnableSU2 => enSU2,
        ResetST2 => rstST2,
        ResetMU => rstMU,
        ResetMinT => rstMinT,
        LoadSU2 => loadSU2,
        LoadST2 => loadST2,
        LoadMU => loadMU,
        LoadMinT => loadMinT,
        ResetMinBCD => rstMinBCD,
        EnableMinBCD => enMinBCD,
        ResetSecBCD => rstSecBCD,
        EnableSecBCD => enSecBCD,
        EnableUp => enUp,
        EnableDown => enDown
    );

clk_process: process
begin
    clk <= '0';
    wait for clk_period / 2;
    clk <= '1';
    wait for clk_period / 2;
end process;

simul_process: process
begin
    --starting count-up
    wait until falling_edge(clk);
    start <= '1';
    
    --stopping count-up
    wait until falling_edge(clk);
    stop <= '1';
    start <= '0';
    
    --restarting count-up
    wait until falling_edge(clk);
    start <= '1';
    stop <= '0';
    
    --lapping
    wait until falling_edge(clk);
    lapPause <= '1';
    
    --finishing count-up
    wait until falling_edge(clk);
    stopwDone <= '1';
    
    --selecting timer
    wait until falling_edge(clk);
    funcSel <= '1';
    
    --setting time
    wait until falling_edge(clk);
    setTime <= '1';
    
    --starting count-down
    wait until falling_edge(clk);
    start <= '1';
    
    --stopping count-down
    wait until falling_edge(clk);
    stop <= '1';
    start <= '0';
    
    --restarting count-down
    wait until falling_edge(clk);
    stop <= '0';
    start <= '1';
    
    --pausing count-down
    wait until falling_edge(clk);
    lapPause <= '1';
    
    --keeping the timer paused for another clock cycle
    wait until falling_edge(clk);
    lapPause <= '0';
    
    --unpausing the timer
    wait until falling_edge(clk);
    lapPause <= '1';    
    
    --finishing count-down
    wait until falling_edge(clk);
    tmrDone <= '1';

    wait;
    
end process;

end Behavioral;
