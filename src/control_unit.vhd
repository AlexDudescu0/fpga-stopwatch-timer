
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity control_unit is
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
           EnableDown : out STD_LOGIC;
           DisplayMode: out STD_LOGIC_VECTOR (1 downto 0));
end control_unit;

architecture Behavioral of control_unit is
type STATES_TYPE is (IDLE, STOPWATCH_SEL, STOPWATCH_COUNT, TIMER_SEL, SETTING_MINUTES, SETTING_SECONDS, TIMER_CONFIRMED, TIMER_COUNT, TIMER_PAUSED,
                     BLINKING);
component MPG is
    Port ( btn : in STD_LOGIC;
           clk : in STD_LOGIC;
           en : out STD_LOGIC);
end component;
signal state: STATES_TYPE := IDLE;
signal lap_showing: std_logic := '0';
signal en_inc, en_dec: std_logic;

begin
UP: MPG port map (
    btn => Inc,
    clk => Clk,
    en => en_inc
);
DOWN: MPG port map (
    btn => Dec,
    clk => Clk,
    en => en_dec
);
process (Reset, Clk)
begin
    if Reset = '1' then
        state <= IDLE;
    elsif rising_edge(Clk) then
        case state is
            when IDLE =>
                if FuncSelect = '1' then
                    state <= TIMER_SEL;
                else
                    state <= STOPWATCH_SEL;
                end if;
            when STOPWATCH_SEL =>
                lap_showing <= '0';
                if Start = '1' then
                    state <= STOPWATCH_COUNT;
                else
                    state <= STOPWATCH_SEL;
                end if;
            when STOPWATCH_COUNT =>
                if Lap_Pause = '1' then
                    lap_showing <= '1';
                end if;
                if StopwatchDone = '1' then
                    state <= IDLE;
                elsif Stop = '1' then
                    state <= STOPWATCH_SEL;
                else
                    state <= STOPWATCH_COUNT;
                end if;
            when TIMER_SEL =>
                if SetTime = '1' then
                    state <= SETTING_MINUTES;
                else
                    state <= TIMER_SEL;
                end if;
            when SETTING_MINUTES =>
                if SetTime = '1' then
                    state <= SETTING_SECONDS;
                else
                    state <= SETTING_MINUTES;
                end if;
            when SETTING_SECONDS =>
                if SetTime = '1' then
                    state <= TIMER_CONFIRMED;
                else
                    state <= SETTING_SECONDS;
                end if;
            when TIMER_CONFIRMED =>
                if Start = '1' then
                    state <= TIMER_COUNT;
                else
                    state <= TIMER_CONFIRMED;
                end if;
            when TIMER_COUNT =>
                if TimerDone = '1' then
                    state <= BLINKING;
                elsif Stop = '1' then
                    state <= TIMER_CONFIRMED;
                elsif Lap_Pause = '1' then
                    state <= TIMER_PAUSED;
                else
                    state <= TIMER_COUNT;
                end if;
            when TIMER_PAUSED =>
                if Lap_Pause = '1' then
                    state <= TIMER_COUNT;
                else
                    state <= TIMER_PAUSED;
                end if;
            when BLINKING =>
                if Reset = '1' then
                    state <= IDLE;
                else
                    state <= BLINKING;
                end if;
            when others =>
                state <= IDLE;
        end case;
    end if;
end process;

process (Reset, state, Lap_Pause, lap_showing)
begin
   -- DEFAULT VALUES FOR EVERY SIGNAL
    ResetMT <= '1';
    ResetMH <= '1';
    ResetSU <= '1';
    ResetST <= '1';
    ResetLapReg <= '1';
    ResetSU2 <= '1';
    ResetST2 <= '1';
    ResetMU <= '1';
    ResetMinT <= '1';
    ResetMinBCD <= '1';
    ResetSecBCD <= '1';
    
    EnableMT <= '0';
    EnableSU2 <= '0';
    EnableMinBCD <= '0';
    EnableSecBCD <= '0';
    
    LoadLapReg <= '0';
    LoadSU2 <= '0';
    LoadST2 <= '0';
    LoadMU <= '0';
    LoadMinT <= '0';
    
    DisplayMode <= "00";

    -- If Reset is '1' the defaults can stay active
    if Reset = '0' then 
        case state is
            when IDLE =>
                null; 
                
            when STOPWATCH_SEL =>
                ResetMT <= '0';
                ResetMH <= '0';
                ResetSU <= '0';
                ResetST <= '0';
                ResetLapReg <= '0';

            when STOPWATCH_COUNT =>
                ResetMT <= '0';
                ResetMH <= '0';
                ResetSU <= '0';
                ResetST <= '0';
                ResetLapReg <= '0';
                EnableMT <= '1';
                
                if Lap_Pause = '1' then
                    LoadLapReg <= '1';
                end if;
                
                if lap_showing = '1' or Lap_Pause = '1' then
                    DisplayMode <= "01";
                end if;

            when TIMER_SEL =>
                ResetSU2 <= '0';
                ResetST2 <= '0';
                ResetMU <= '0';
                ResetMinT <= '0';
                ResetMinBCD <= '0';
                ResetSecBCD <= '0';
                DisplayMode <= "10";

            when SETTING_MINUTES =>
                ResetSU2 <= '0';
                ResetST2 <= '0';
                ResetMU <= '0';
                ResetMinT <= '0';
                ResetMinBCD <= '0';
                ResetSecBCD <= '0';
                EnableMinBCD <= '1';
                DisplayMode <= "10";

            when SETTING_SECONDS =>
                ResetSU2 <= '0';
                ResetST2 <= '0';
                ResetMU <= '0';
                ResetMinT <= '0';
                ResetMinBCD <= '0';
                ResetSecBCD <= '0';
                EnableSecBCD <= '1';
                DisplayMode <= "10";

            when TIMER_CONFIRMED =>
                ResetSU2 <= '0';
                ResetST2 <= '0';
                ResetMU <= '0';
                ResetMinT <= '0';
                ResetMinBCD <= '0';
                ResetSecBCD <= '0';
                LoadSU2 <= '1';
                LoadST2 <= '1';
                LoadMU <= '1';
                LoadMinT <= '1';
                DisplayMode <= "10";

            when TIMER_COUNT =>
                ResetSU2 <= '0';
                ResetST2 <= '0';
                ResetMU <= '0';
                ResetMinT <= '0';
                ResetMinBCD <= '0';
                ResetSecBCD <= '0';
                EnableSU2 <= '1';
                DisplayMode <= "10";

            when TIMER_PAUSED =>
                ResetSU2 <= '0';
                ResetST2 <= '0';
                ResetMU <= '0';
                ResetMinT <= '0';
                ResetMinBCD <= '0';
                ResetSecBCD <= '0';
                DisplayMode <= "10";

            when BLINKING =>
                DisplayMode <= "11";

            when OTHERS =>
                null; 
                  
        end case;
    end if;
end process;

EnableUp <= en_inc; --changed from en_inc for simulation
EnableDown <= en_dec; -- changed from en_dec for simulation

end Behavioral;
