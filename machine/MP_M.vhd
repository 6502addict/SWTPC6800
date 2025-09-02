library ieee;
	use ieee.std_logic_1164.all;
	use ieee.numeric_std.all;

entity MP_8M IS
	port	(
		mp8m_board      : in  std_logic_vector(2 downto 0);
		mp8m_reset_n    : in  std_logic := '1';
		mp8m_clk_cpu    : in  std_logic;
		mp8m_address    : in  std_logic_vector(15 downto 0);
		mp8m_data_in    : in  std_logic_vector(7 downto 0);
		mp8m_data_out   : out std_logic_vector(7 downto 0);
		mp8m_vma        : in  std_logic;
		mp8m_rw         : in  std_logic
	);
end MP_8M;

architecture rtl of MP_8M is

component ram8k IS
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

signal ram8k_cs_n  : std_logic;


begin
	ram: ram8k       port map (reset_n  => mp8m_reset_n,
	                           clk_cpu  => mp8m_clk_cpu,
										address  => mp8m_address,
										data_in  => mp8m_data_in,
										data_out => mp8m_data_out,
										cs_n     => ram8k_cs_n,
										rw       => mp8m_rw);
										
									
	ram8k_cs_n  <= '0' when mp8m_vma = '1' and mp8m_address(15 downto 13)  = mp8m_board else '1';  										
	
end rtl;
