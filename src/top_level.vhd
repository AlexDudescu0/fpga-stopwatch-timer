
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity top_level is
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
end top_level;

architecture Behavioral of top_level is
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
           EnableDown : out STD_LOGIC;
           DisplayMode: out STD_LOGIC_VECTOR (1 downto 0));
end component;
component execution_unit is
    Port ( 
           Rst: in STD_LOGIC;
           Clk: in STD_LOGIC;
           DisplayMode: in STD_LOGIC_VECTOR (1 downto 0);
           EnableMT : in STD_LOGIC;
           ResetMT : in STD_LOGIC;
           ResetMH : in STD_LOGIC;
           ResetSU : in STD_LOGIC;
           ResetST : in STD_LOGIC;
           ResetLapReg : in STD_LOGIC;
           LoadLapReg : in STD_LOGIC;
           ResetSU2 : in STD_LOGIC;
           EnableSU2 : in STD_LOGIC;
           ResetST2 : in STD_LOGIC;
           ResetMU : in STD_LOGIC;
           ResetMinT : in STD_LOGIC;
           LoadSU2 : in STD_LOGIC;
           LoadST2 : in STD_LOGIC;
           LoadMU : in STD_LOGIC;
           LoadMinT : in STD_LOGIC;
           ResetMinBCD : in STD_LOGIC;
           EnableMinBCD : in STD_LOGIC;
           ResetSecBCD : in STD_LOGIC;
           EnableSecBCD : in STD_LOGIC;
           EnableUp : in STD_LOGIC;
           EnableDown : in STD_LOGIC;
           StopwatchDone: out STD_LOGIC;
           TimerDone: out STD_LOGIC;
           Cathodes : out STD_LOGIC_VECTOR (7 downto 0);
           Anodes : out STD_LOGIC_VECTOR (7 downto 0));
end component;
component MPG is
    Port ( btn : in STD_LOGIC;
           clk : in STD_LOGIC;
           en : out STD_LOGIC);
end component;

signal btn_start, btn_stop, btn_aux, btn_inc, btn_dec: std_logic;
signal stopwatch_done, timer_done: std_logic;
signal en_mt, rst_mt, rst_mh, rst_su, rst_st, rst_lr, load_lr, rst_su2, en_su2, rst_st2, rst_mu, rst_mint: std_logic;
signal load_su2, load_st2, load_mu, load_mint, rst_min_bcd, rst_sec_bcd, en_min_bcd, en_sec_bcd: std_logic;
signal display_mode: std_logic_vector (1 downto 0);

begin
BTN_LEFT: MPG port map (
    btn => Start,
    clk => Clk,
    en => btn_start
);
BTN_RIGHT: MPG port map (
    btn => Stop,
    clk => Clk,
    en => btn_stop
);
BTN_C: MPG port map (
    btn => Lap_Pause_Set_Time,
    clk => Clk,
    en => btn_aux
);
CU: control_unit port map (
    FuncSelect => FuncSel,
    Start => btn_start, --changed from btn_start for simulation
    Stop => btn_stop, -- changed from btn_stop for simulation
    Lap_Pause => btn_aux, -- changed from btn_aux for simulation
    Reset => Reset,
    Clk => Clk,
    SetTime => btn_aux, -- changed from btn_aux for simulation
    Inc => Inc,
    Dec => Dec,
    StopwatchDone => stopwatch_done,
    TimerDone => timer_done,
    EnableMT => en_mt,
    ResetMT => rst_mt,
    ResetMH => rst_mh,
    ResetSU => rst_su,
    ResetST => rst_st,
    ResetLapReg => rst_lr,
    LoadLapReg => load_lr,
    ResetSU2 => rst_su2,
    EnableSU2 => en_su2,
    ResetST2 => rst_st2,
    ResetMU => rst_mu,
    ResetMinT => rst_mint,
    LoadSU2 => load_su2,
    LoadST2 => load_st2,
    LoadMU => load_mu,
    LoadMinT => load_mint,
    ResetMinBCD => rst_min_bcd,
    EnableMinBCD => en_min_bcd,
    ResetSecBCD => rst_sec_bcd,
    EnableSecBCD => en_sec_bcd,
    EnableUp => btn_inc,
    EnableDown => btn_dec,
    DisplayMode => display_mode
);
EU: execution_unit port map (
    Rst => Reset,
    Clk => Clk,
    DisplayMode => display_mode,
    EnableMT => en_mt,
    ResetMT => rst_mt,
    ResetMH => rst_mh,
    ResetSU => rst_su,
    ResetST => rst_st,
    ResetLapReg => rst_lr,
    LoadLapReg => load_lr,
    ResetSU2 => rst_su2,
    EnableSU2 => en_su2,
    ResetST2 => rst_st2,
    ResetMU => rst_mu,
    ResetMinT => rst_mint,
    LoadSU2 => load_su2,
    LoadST2 => load_st2,
    LoadMU => load_mu,
    LoadMinT => load_mint,
    ResetMinBCD => rst_min_bcd,
    EnableMinBCD => en_min_bcd,
    ResetSecBCD => rst_sec_bcd,
    EnableSecBCD => en_sec_bcd,
    EnableUp => btn_inc,
    EnableDown => btn_dec,
    StopwatchDone => stopwatch_done,
    TimerDone => timer_done,
    Cathodes => Cathodes,
    Anodes => Anodes
);


end Behavioral;
