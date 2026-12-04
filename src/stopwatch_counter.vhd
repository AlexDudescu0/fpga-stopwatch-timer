
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity stopwatch_counter is
    Port ( Rst : in STD_LOGIC;
           Clk : in STD_LOGIC;
           En : in STD_LOGIC;
           Q : out STD_LOGIC_VECTOR (3 downto 0);
           Terminal : out STD_LOGIC);
end stopwatch_counter;

architecture Behavioral of stopwatch_counter is
signal count: std_logic_vector (3 downto 0) := "0000";
begin
process (Clk)
begin
    if rising_edge(Clk) then
        if Rst = '1' then
            count <= "0000";
        elsif En = '1' then
            if count = "1001" then
                count <= "0000";
            else
                count <= count + 1;
            end if;
        end if;
    end if;
end process;

Q <= count;
Terminal <= '1' when (count = "1001" and En = '1') else '0';


end Behavioral;
