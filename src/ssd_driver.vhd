library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

entity ssd_driver is
    Port ( Rst : in STD_LOGIC;
           Clk : in STD_LOGIC;
           Data: in STD_LOGIC_VECTOR (31 downto 0);
           Cathodes : out STD_LOGIC_VECTOR (7 downto 0);
           Anodes : out STD_LOGIC_VECTOR (7 downto 0));
end ssd_driver;

architecture Behavioral of ssd_driver is

component clock_divider_gen is
    Generic (PERIOD: natural := 1000);     -- number of ms for the period
    Port (  rst: in STD_LOGIC;             -- default for 1000ms period
            clk_in : in STD_LOGIC;
            clk_out : out STD_LOGIC);
end component;

component ssd_7seg is
    Port ( DataIn : in STD_LOGIC_VECTOR (3 downto 0);
           SegOut : out STD_LOGIC_VECTOR (7 downto 0));
end component;
-- new clock signal for the slwoer clock
signal clk_aux: std_logic:= '0';
-- auxiliars for the anodes and cathodes
signal cathodes_data: STD_LOGIC_VECTOR (3 downto 0) := "0000";
-- signal for counting the anodes
signal counter: natural range 1 to 8 := 1;
begin

divider: clock_divider_gen generic map (2) port map (rst, clk, clk_aux);
converter: ssd_7seg port map (cathodes_data, Cathodes);

process (rst, clk_aux)
begin
    if rst = '1' then
        counter <= 1;
    elsif rising_edge(clk_aux) then
        if counter < 8 then
            counter <= counter + 1;
        else
            counter <= 1;
        end if;
    end if;
end process;


Anodes <= not x"01" when counter = 1 else
          not x"02" when counter = 2 else
          not x"04" when counter = 3 else
          not x"08" when counter = 4 else
          not x"10" when counter = 5 else
          not x"20" when counter = 6 else
          not x"40" when counter = 7 else
          not x"80" when counter = 8 else
          not x"00";
              
cathodes_data <= Data(31 downto 28) when counter = 1 else
                 Data(27 downto 24) when counter = 2 else
                 Data(23 downto 20) when counter = 3 else
                 Data(19 downto 16) when counter = 4 else
                 Data(15 downto 12) when counter = 5 else
                 Data(11 downto 8)  when counter = 6 else
                 Data(7 downto 4)   when counter = 7 else
                 Data(3 downto 0)   when counter = 8 else
                 "0000";


end Behavioral;
