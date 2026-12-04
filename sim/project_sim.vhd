
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity project_sim is
--  Port ( );
end project_sim;

architecture Behavioral of project_sim is

component top_level is
    Port ( Reset : in STD_LOGIC;
           Clk : in STD_LOGIC;
           FuncSel : in STD_LOGIC;
           Start : in STD_LOGIC;
           Stop : in STD_LOGIC;
           Lap_Pause_Set_Time : in STD_LOGIC;
           Inc : in STD_LOGIC;
           Dec : in STD_LOGIC;
           Anodes : out STD_LOGIC_VECTOR (7 downto 0);
           Cathodes : out STD_LOGIC_VECTOR (7 downto 0));
end component;

signal reset, clk, func_sel, start, stop, lap_pause_set_time, inc, dec: std_logic;
signal anodes, cathodes: std_logic_vector (7 downto 0);

constant clk_period : time := 10ns;

begin

TOP: top_level port map (
    Reset => reset,
    Clk => clk,
    FuncSel => func_sel,
    Start => start,
    Stop => stop,
    Lap_Pause_Set_Time => lap_pause_set_time,
    Inc => inc,
    Dec => dec,
    Anodes => anodes,
    Cathodes => cathodes
);

clk_process :process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;
    

stim_process: process
    begin
        -- =========================================
        -- INITIALIZATION
        -- =========================================
        reset <= '1';
        func_sel <= '0'; -- Start in Stopwatch mode
        start <= '0';
        stop <= '0';
        lap_pause_set_time <= '0';
        inc <= '0';
        dec <= '0';
        wait for clk_period * 2;
        
        wait until falling_edge(clk);
        reset <= '0';
        wait for clk_period * 2;

        -- =========================================
        -- PART 1: STOPWATCH TESTING
        -- =========================================
        -- Start Stopwatch
        wait until falling_edge(clk);
        start <= '1'; wait for clk_period; start <= '0';
        
        -- Let it run for a bit
        wait for clk_period * 100;
        
        -- Lap Stopwatch (Freezes display, background continues)
        wait until falling_edge(clk);
        lap_pause_set_time <= '1'; wait for clk_period; lap_pause_set_time <= '0';
        
        -- Wait and observe Lap frozen (ss_data left side) while right side continues
        wait for clk_period * 100;
        
        -- Stop Stopwatch (Returns to STOPWATCH_SEL, clears Lap)
        wait until falling_edge(clk);
        stop <= '1'; wait for clk_period; stop <= '0';
        wait for clk_period * 20;

        -- =========================================
        -- PART 2: TRANSITION TO TIMER
        -- =========================================
        -- Reset to go back to IDLE, flip FuncSel to Timer, release Reset
        wait until falling_edge(clk);
        reset <= '1'; 
        wait for clk_period * 2;
        func_sel <= '1'; 
        wait for clk_period * 2;
        reset <= '0';
        wait for clk_period * 5;

        -- =========================================
        -- PART 3: SETTING THE TIMER (to 3 seconds)
        -- =========================================
        -- Press SetTime to enter SETTING_MINUTES
        wait until falling_edge(clk);
        lap_pause_set_time <= '1'; wait for clk_period; lap_pause_set_time <= '0';
        wait for clk_period * 5;
        
        -- Press SetTime to skip Minutes -> enter SETTING_SECONDS
        wait until falling_edge(clk);
        lap_pause_set_time <= '1'; wait for clk_period; lap_pause_set_time <= '0';
        wait for clk_period * 5;
        
        -- Press 'Inc' 3 times to set timer to 00:03
        for i in 1 to 3 loop
            wait until falling_edge(clk);
            inc <= '1'; wait for clk_period; inc <= '0';
            wait for clk_period * 5;
        end loop;
        
        -- Press SetTime to confirm -> enter TIMER_CONFIRMED
        wait until falling_edge(clk);
        lap_pause_set_time <= '1'; wait for clk_period; lap_pause_set_time <= '0';
        wait for clk_period * 10;

        -- =========================================
        -- PART 4: RUNNING THE TIMER
        -- =========================================
        -- Start the Timer
        wait until falling_edge(clk);
        start <= '1'; wait for clk_period; start <= '0';
        
        -- Let it count down 1 second (1000 clock cycles with your speedup)
        wait for clk_period * 1000;
        
        -- Pause the Timer
        wait until falling_edge(clk);
        lap_pause_set_time <= '1'; wait for clk_period; lap_pause_set_time <= '0';
        
        -- Observe it paused for half a second
        wait for clk_period * 500;
        
        -- Resume the Timer
        wait until falling_edge(clk);
        lap_pause_set_time <= '1'; wait for clk_period; lap_pause_set_time <= '0';
        
        -- Wait for it to finish the remaining 2 seconds and hit BLINKING
        -- (Giving it plenty of time to reach 00:00)
        wait for clk_period * 6000;
        
        -- Reset the system to clear the alarm
        wait until falling_edge(clk);
        reset <= '1'; wait for clk_period; reset <= '0';

        -- End simulation
        wait;
    end process;


end Behavioral;
