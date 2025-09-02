library ieee;
	use ieee.std_logic_1164.all;
	use ieee.numeric_std.all;

entity ram8k IS
	port	(
		reset_n    : in  std_logic := '1';
		clk_cpu    : in  std_logic;
		address    : in  std_logic_vector(15 downto 0);
		data_in    : in  std_logic_vector(7 downto 0);
		data_out   : out std_logic_vector(7 downto 0);
		cs_n       : in  std_logic;
		rw         : in  std_logic
	);
end ram8k;

architecture rtl of ram8k is

component ram8
	PORT
	(
		address  : IN STD_LOGIC_VECTOR (12 DOWNTO 0);
		clock		: IN STD_LOGIC  := '1';
		data		: IN STD_LOGIC_VECTOR (7 DOWNTO 0);
		rden		: IN STD_LOGIC  := '1';
		wren		: IN STD_LOGIC ;
		q		   : OUT STD_LOGIC_VECTOR (7 DOWNTO 0)
	);
end component;   


signal ram_rden  : std_logic;
signal ram_wren  : std_logic;


begin
	
	ram: ram8       port map (address => address(12 downto 0),
								 	  clock   => clk_cpu,
									  data    => data_in,
									  rden    => ram_rden,
									  wren    => ram_wren,
									  q       => data_out);
									
	ram_rden     <= '1' when cs_n = '0' and rw = '1' else '0'; 									
	ram_wren     <= '1' when cs_n = '0' and rw = '0' else '0'; 									
	
end rtl;
