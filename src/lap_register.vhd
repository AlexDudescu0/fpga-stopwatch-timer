
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity lap_register is
    Port ( Rst : in STD_LOGIC;
           Clk : in STD_LOGIC;
           Load : in STD_LOGIC;
           D : in STD_LOGIC_VECTOR (15 downto 0);
           Q : out STD_LOGIC_VECTOR (15 downto 0));
end lap_register;

architecture Behavioral of lap_register is
signal q_temp: std_logic_vector (15 downto 0) := "0000000000000000";

begin
process (Clk)
begin
    if rising_edge(Clk) then
        if Rst = '1' then
            q_temp <= "0000000000000000";
        elsif Load = '1' then
            q_temp <= D;
        end if;
    end if;
end process;

Q <= q_temp;


end Behavioral;
