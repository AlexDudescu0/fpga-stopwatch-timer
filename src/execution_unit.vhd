
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity execution_unit is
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
end execution_unit;

architecture Behavioral of execution_unit is
component clock_divider_gen is
    Generic (PERIOD: natural := 1000);     -- number of ms for the period
    Port (  rst: in STD_LOGIC;             -- default for 1000ms period
            clk_in : in STD_LOGIC;
            clk_out : out STD_LOGIC);
end component;
component stopwatch_counter is
    Port ( Rst : in STD_LOGIC;
           Clk : in STD_LOGIC;
           En : in STD_LOGIC;
           Q : out STD_LOGIC_VECTOR (3 downto 0);
           Terminal : out STD_LOGIC);
end component;
component timer_counter is
    Generic (
        ROLLOVER_VALUE: STD_LOGIC_VECTOR (3 downto 0) := "1001"
    );
    Port (
        Rst: in STD_LOGIC;
        Clk: in STD_LOGIC;
        En: in STD_LOGIC;
        Load: in STD_LOGIC;
        D: in STD_LOGIC_VECTOR (3 downto 0);
        Q: out STD_LOGIC_VECTOR (3 downto 0);
        Terminal: out STD_LOGIC
    );
end component;
component lap_register is
    Port ( Rst : in STD_LOGIC;
           Clk : in STD_LOGIC;
           Load : in STD_LOGIC;
           D : in STD_LOGIC_VECTOR (15 downto 0);
           Q : out STD_LOGIC_VECTOR (15 downto 0));
end component;
component BCD_counter is
    Generic (
        ROLLOVER_VALUE: STD_LOGIC_VECTOR (3 downto 0) := "1001"
    );
    Port ( Rst : in STD_LOGIC;
           Clk : in STD_LOGIC;
           Enable : in STD_LOGIC;
           EnUP : in STD_LOGIC;
           EnDown : in STD_LOGIC;
           Q: out STD_LOGIC_VECTOR (3 downto 0);
           Terminal : out STD_LOGIC);
end component;
component ssd_driver is
    Port ( Rst : in STD_LOGIC;
           Clk : in STD_LOGIC;
           Data: in STD_LOGIC_VECTOR (31 downto 0);
           Cathodes : out STD_LOGIC_VECTOR (7 downto 0);
           Anodes : out STD_LOGIC_VECTOR (7 downto 0));
end component;

signal clk_stopwatch, clk_timer, mt_term, mh_term, su_term, st_term, su2_term, st2_term, mu_term, mint_term: std_logic;
signal sec_bcd_1_term, sec_bcd_2_term, min_bcd_1_term, min_bcd_2_term: std_logic;
signal q_mt, q_mh, q_su, q_st, q_su2, q_st2, q_mu, q_mint, d_su2, d_st2, d_mu, d_mint: std_logic_vector (3 downto 0);
signal q_reg, stopwatch_data, timer_data: std_logic_vector (15 downto 0);
signal ss_data, blinker: std_logic_vector (31 downto 0);

signal clk_timer_prev : std_logic := '0';
signal timer_tick : std_logic;
signal timer_pulse: std_logic;

begin

process(Clk)
begin
    if rising_edge(Clk) then
        clk_timer_prev <= clk_timer;
    end if;
end process;
-- This pulses HIGH for exactly one 10ns cycle per second
timer_tick <= '1' when (clk_timer = '1' and clk_timer_prev = '0') else '0';
timer_pulse <= EnableSU2 and timer_tick;

stopwatch_data <= q_st & q_su & q_mh & q_mt;
timer_data <= q_mint & q_mu & q_st2 & q_su2 when (EnableMinBCD = '0' and EnableSecBCD = '0') else d_mint & d_mu & d_st2 & d_su2;
blinker <= x"0000" & x"8888" when clk_timer = '1' else (others => '0');


CLK10MS: clock_divider_gen generic map (10) port map (
    rst => Rst,
    clk_in => Clk,
    clk_out => clk_stopwatch
);
CLK1S: clock_divider_gen generic map (1000) port map (
    rst => Rst,
    clk_in => Clk,
    clk_out => clk_timer
);
MT: stopwatch_counter port map (
    Rst => ResetMT,
    Clk => clk_stopwatch,
    En => EnableMT,
    Q => q_mt,
    Terminal => mt_term
);

MH: stopwatch_counter port map (
    Rst => ResetMH,
    Clk => clk_stopwatch,
    En => mt_term,
    Q => q_mh,
    Terminal => mh_term
);

SU: stopwatch_counter port map (
    Rst => ResetSU,
    Clk => clk_stopwatch,
    En => mh_term,
    Q => q_su,
    Terminal => su_term
);
ST: stopwatch_counter port map (
    Rst => ResetST,
    Clk => clk_stopwatch,
    En => su_term,
    Q => q_st,
    Terminal => st_term
);
LapReg: lap_register port map (
    Rst => ResetLapReg,
    Clk => Clk,
    Load => LoadLapReg,
    D => stopwatch_data,
    Q => q_reg
);
SU2: timer_counter generic map ("1001") port map (
    Rst => ResetSU2,
    Clk => Clk,
    En => timer_pulse,
    Load => LoadSU2,
    D => d_su2,
    Q => q_su2,
    Terminal => su2_term
);
ST2: timer_counter generic map ("0101") port map (
    Rst => ResetST2,
    Clk => Clk,
    En => su2_term,
    Load => LoadST2,
    D => d_st2,
    Q => q_st2,
    Terminal => st2_term
);
MU: timer_counter generic map ("1001") port map (
    Rst => ResetMU,
    Clk => Clk,
    En => st2_term,
    Load => LoadMU,
    D => d_mu,
    Q => q_mu,
    Terminal => mu_term
);
MinT: timer_counter generic map ("0101") port map (
    Rst => ResetMinT,
    Clk => Clk,
    En => mu_term,
    Load => LoadMinT,
    D => d_mint,
    Q => q_mint,
    Terminal => mint_term
);
SecBCD1: BCD_counter generic map ("1001") port map (
    Rst => ResetSecBCD,
    Clk => Clk,
    Enable => EnableSecBCD,
    EnUp => EnableUp,
    EnDown => EnableDown,
    Q => d_su2,
    Terminal => sec_bcd_1_term
);
SecBCD2: BCD_counter generic map ("0101") port map (
    Rst => ResetSecBCD,
    Clk => Clk,
    Enable => sec_bcd_1_term,
    EnUp => EnableUp,
    EnDown => EnableDown,
    Q => d_st2,
    Terminal => sec_bcd_2_term
);
MinBCD1: BCD_counter generic map ("1001") port map (
    Rst => ResetMinBCD,
    Clk => Clk,
    Enable => EnableMinBCD,
    EnUp => EnableUp,
    EnDown => EnableDown,
    Q => d_mu,
    Terminal => min_bcd_1_term
);
MinBCD2: BCD_counter generic map ("0101") port map (
    Rst => ResetMinBCD,
    Clk => Clk,
    Enable => min_bcd_1_term,
    EnUp => EnableUp,
    EnDown => EnableDown,
    Q => d_mint,
    Terminal => min_bcd_2_term
);
SSD: ssd_driver port map (
    Rst => Rst,
    Clk => Clk,
    Data => ss_data,
    Cathodes => Cathodes,
    Anodes => Anodes
);

StopwatchDone <= st_term;
TimerDone <= '1' when (q_mint = "0000" and q_mu = "0000" and q_st2 = "0000" and q_su2 = "0000") else '0';

with DisplayMode select ss_data <=
    x"0000" & stopwatch_data when "00",
    q_reg & stopwatch_data when "01",
    x"0000" & timer_data when "10",
    blinker when "11",
    (others => '0') when others;
    

end Behavioral;