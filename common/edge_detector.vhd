library ieee;
	use ieee.std_logic_1164.all;
library altera;
	use altera.altera_primitives_components.all;

entity edge_detector is
	port (
		clock   : in  std_logic;
		input   : in  std_logic;
		rise    : out std_logic;
		fall    : out std_logic);
end edge_detector;

architecture rtl of edge_detector is

	signal s0 : std_logic;
	signal s1 : std_logic;
	signal s2 : std_logic;
begin
	dff0 :  DFF port map (clk => clock,
							    clrn => '1',
								 prn => '1',
								 d   => input,
								 q   => s0);

   dff1 :  DFF port map (clk => clock,
							    clrn => '1',
								 prn => '1',
								 d   => s0,
								 q   => s1);
								 
	dff2 :  DFF port map (clk => clock,
							    clrn => '1',
								 prn => '1',
								 d   => s1,
								 q   => s2);
								 
	rise <= not (s1 and not s2);
	fall <= not (s2 and not s1);

end rtl;


