
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity BCD_counter is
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
end BCD_counter;

architecture Behavioral of BCD_counter is
signal count: std_logic_vector(3 downto 0) := "0000";

begin
process (Clk)
begin
    if rising_edge(Clk) then
        if Rst = '1' then
            count <= "0000";
        elsif Enable = '1' then
            if EnUP = '1' then
                if count = ROLLOVER_VALUE then
                    count <= "0000";
                else
                    count <= count + 1;
                end if;
            elsif EnDown = '1' then
                if count = "0000" then
                    count <= ROLLOVER_VALUE;
                else
                    count <= count - 1;
                end if;
            end if;
        end if;
    end if;
end process;

Q <= count;
Terminal <= '1' when (Enable = '1' and ((EnUp = '1' and count = ROLLOVER_VALUE) or (EnDown = '1'and count = "0000"))) else '0';


end Behavioral;
