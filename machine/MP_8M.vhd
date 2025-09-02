library ieee;
	use ieee.std_logic_1164.all;
	use ieee.numeric_std.all;

entity MP_M IS
	port	(
		mpm_board      : in  std_logic_vector(3 downto 0);
		mpm_reset_n    : in  std_logic := '1';
		mpm_clk_cpu    : in  std_logic;
		mpm_address    : in  std_logic_vector(15 downto 0);
		mpm_data_in    : in  std_logic_vector(7 downto 0);
		mpm_data_out   : out std_logic_vector(7 downto 0);
		mpm_vma        : in  std_logic;
		mpm_rw         : in  std_logic
	);
end MP_M;

architecture rtl of MP_M is

component ram4k IS
	port	(
		reset_n    : in  std_logic := '1';
		clk_cpu    : in  std_logic;
		address    : in  std_logic_vector(15 downto 0);
		data_in    : in  std_logic_vector(7 downto 0);
		data_out   : out std_logic_vector(7 downto 0);
		cs_n       : in  std_logic;
		rw         : in  std_logic
	);
end component;

signal ram4k_cs_n  : std_logic;


begin
	ram: ram4k       port map (reset_n  => mpm_reset_n,
	                           clk_cpu  => mpm_clk_cpu,
										address  => mpm_address,
										data_in  => mpm_data_in,
										data_out => mpm_data_out,
										cs_n     => ram4k_cs_n,
										rw       => mpm_rw);
										
									
	ram4k_cs_n  <= '0' when mpm_vma = '1' and mpm_address(15 downto 12)  = mpm_board else '1';  										
	
end rtl;
