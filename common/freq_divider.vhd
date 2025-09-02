library ieee;
	use ieee.std_logic_1164.all;
	use ieee.numeric_std.all;

entity freq_divider IS
	port	(
		reset    : in  std_logic := '1';
		clk_in   : in  std_logic;
		clk_out  : out std_logic;
		divider  : in  integer 
		);
end freq_divider;

architecture rtl of freq_divider is

signal cnt : integer;
begin
	process (clk_in, reset)
	begin
		if reset = '0' then
			cnt <= 0;
		elsif (rising_edge(clk_in)) then
			if cnt < (divider / 2) then
				clk_out <= '0';
			else	
				clk_out <= '1';
			end if;
			if cnt = divider -1 then
				cnt <= 0;
			else	
				cnt <= cnt + 1;
			end if;
		end if;
	end process;
end rtl;