library ieee;
	use ieee. std_logic_1164.all;
--	use ieee. std_logic_arith.all;
--	use ieee. std_logic_unsigned.all;
 
entity SR_FF is
	port(
		s       : in  std_logic;
		r       : in  std_logic;
		clk     : in  std_logic;
		q       : out std_logic;
		qbar    : out std_logic
	);
end SR_FF;
 
Architecture behavioral of SR_FF is
begin

process(clk)
	variable t : std_logic;
	begin
		if rising_edge(clk) then
			if ((s ='0') and (r = '0')) then
				t := t;
			elsif ((s = '1') and (r='1')) then
				t := 'Z';
			elsif ((S='0') and (R='1')) then
				t := '0';
			else
				t := '1';
			end if;
		end if;
	q <= t;
	qbar <= not t;
end process;

end behavioral;