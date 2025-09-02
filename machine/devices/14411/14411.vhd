library ieee;
	use ieee.std_logic_1164.all;
	use ieee.numeric_std.all;

entity mc14411 IS
	port	(
		reset_n      :  in   std_logic;
		clock_serial :  in   std_logic;
		rs           :  in   std_logic_vector(1 downto 0);
		f            :  out  std_logic_vector(16 downto 1)
	);
end mc14411;

architecture rtl of mc14411 is

component d_ff is
	port (clk    : in  std_logic;
		   preset : in  std_logic;
		   clear  : in  std_logic;
		   d		 : in  std_logic;
			q      : out std_logic;
		   qbar   : out std_logic);
end component;

component clock_divider IS
	generic (divider : integer := 4);
	port	(
		reset    : in  std_logic := '1';
		clk_in   : in  std_logic;
		clk_out  : out std_logic
	);
end component;


--signal clock_serial      : std_logic;
signal clock_half_serial : std_logic;
signal clock_x1          : std_logic;
signal clock_x2          : std_logic;
signal clock_x4          : std_logic;
signal clock_x8          : std_logic;
signal clock_x16         : std_logic;
signal clock_x32         : std_logic;
signal clock_x64         : std_logic;
signal d0_feedback       : std_logic;
signal d1_feedback       : std_logic;
signal d2_feedback       : std_logic;
signal d3_feedback       : std_logic;
signal d4_feedback       : std_logic;
signal d5_feedback       : std_logic;
signal d6_feedback       : std_logic;
signal d7_feedback       : std_logic;
signal d8_feedback       : std_logic;
signal d9_feedback       : std_logic;
signal d10_feedback      : std_logic;
signal d11_feedback      : std_logic;
signal d12_feedback      : std_logic;
signal d13_feedback      : std_logic;
signal d14_feedback      : std_logic;
signal d15_feedback      : std_logic;

signal clock_9600        : std_logic;
signal clock_7200        : std_logic;
signal clock_4800        : std_logic;
signal clock_3600        : std_logic;
signal clock_2400        : std_logic;
signal clock_1800        : std_logic;
signal clock_1200        : std_logic;
signal clock_600         : std_logic;
signal clock_300         : std_logic;
signal clock_200         : std_logic;
signal clock_150         : std_logic;
signal clock_134_5       : std_logic;
signal clock_109_9       : std_logic;
signal clock_75          : std_logic;

signal clock_7200_64     : std_logic;
signal clock_7200_16     : std_logic;
signal clock_7200_8      : std_logic;
signal clock_7200_1      : std_logic;

begin


--	pll1: mc14411pll      port map (areset => not reset_n,
--							    		     inclk0	=> clk_in,
--									        c0	   => clock_serial);
--									        c1	   => clock_x64)
											  
	c0:     clock_divider generic map (divider => 3)
								    port map (reset   => '1',
												  clk_in  => clock_serial,
												  clk_out => clock_x64);
											  
	
	d0:    d_ff           port map (clk    => clock_serial,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d0_feedback,
											  q      => clock_half_serial,
											  qbar   => d0_feedback);

	
	d1:    d_ff            port map (clk    => clock_x64,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d1_feedback,
											  q      => clock_x32,
											  qbar   => d1_feedback);
  
	d2:    d_ff            port map (clk    => clock_x32,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d2_feedback,
											  q      => clock_x16,
											  qbar   => d2_feedback);

	d3:    d_ff            port map (clk    => clock_x16,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d3_feedback,
											  q      => clock_x8,
											  qbar   => d3_feedback);

	d4:    d_ff            port map (clk    => clock_x8,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d4_feedback,
											  q      => clock_x4,
											  qbar   => d4_feedback);
		
	d5:    d_ff            port map (clk    => clock_x4,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d5_feedback,
											  q      => clock_x2,
											  qbar   => d5_feedback);
	
	d6:    d_ff            port map (clk    => clock_x2,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d6_feedback,
											  q      => clock_x1,
											  qbar   => d6_feedback);

   clock_9600 <= clock_x64 when rs = "11" else
				     clock_x16 when rs = "10" else
				     clock_x8  when rs = "01" else
				     clock_x1;
					  
	f(1)  <= clock_9600;
	f(2)  <= clock_7200;
	f(3)  <= clock_4800;
	f(4)  <= clock_3600;
	f(5)  <= clock_2400;
	f(6)  <= clock_1800;
	f(7)  <= clock_1200;
	f(8)  <= clock_600;
	f(9)  <= clock_300;
	f(10) <= clock_200;
	f(11) <= clock_150;
	f(12) <= clock_134_5; 
	f(13) <= clock_109_9;
	f(14) <= clock_75;
   f(15) <= clock_half_serial;
	f(16) <= clock_serial;
	

   d7:    d_ff           port map (clk    => clock_9600,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d7_feedback,
											  q      => clock_4800,
											  qbar   => d7_feedback);
	
   d8:    d_ff           port map (clk    => clock_4800,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d8_feedback,
											  q      => clock_2400,
											  qbar   => d8_feedback);

   d9:    d_ff          port map (clk    => clock_2400,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d9_feedback,
											  q      => clock_1200,
											  qbar   => d9_feedback);

   d10:    d_ff          port map (clk    => clock_1200,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d10_feedback,
											  q      => clock_600,
											  qbar   => d10_feedback);

   d11:    d_ff          port map (clk    => clock_600,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d11_feedback,
											  q      => clock_300,
											  qbar   => d11_feedback);
											  
   d12:    d_ff          port map (clk    => clock_300,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d12_feedback,
											  q      => clock_150,
											  qbar   => d12_feedback);
											  
											  
   d13:    d_ff          port map (clk    => clock_150,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d13_feedback,
											  q      => clock_75,
											  qbar   => d13_feedback);
											  
	c1:     clock_divider generic map (divider => 1843200/460800)
								    port map (reset   => '1',
												  clk_in  => clock_serial,
												  clk_out => clock_7200_64);

	c2:     clock_divider generic map (divider => 460800/115200)
								    port map (reset   => '1',
												  clk_in  => clock_7200_64,
												  clk_out => clock_7200_16);
	
	c3:     clock_divider generic map (divider => 115200/57600)
								    port map (reset   => '1',
												  clk_in  => clock_7200_16,
												  clk_out => clock_7200_8);
												  
	c4:     clock_divider generic map (divider => 57600/7200)
								    port map (reset   => '1',
												  clk_in  => clock_7200_16,
												  clk_out => clock_7200_1);

  clock_7200 <=  clock_7200_64 when rs = "11" else
				     clock_7200_16 when rs = "10" else
				     clock_7200_8  when rs = "01" else
				     clock_7200_1;

   d14:    d_ff           port map (clk    => clock_7200,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d14_feedback,
											  q      => clock_3600,
											  qbar   => d14_feedback);
	
   d15:    d_ff           port map (clk    => clock_3600,
											  preset => '1',
											  clear  => '1',
									 		  d		=> d15_feedback,
											  q      => clock_1800,
											  qbar   => d15_feedback);

	c5:     clock_divider generic map (divider => 48)
								    port map (reset   => '1',
												  clk_in  => clock_9600,
												  clk_out => clock_200);

	c6:     clock_divider generic map (divider => 71)
								    port map (reset   => '1',
												  clk_in  => clock_9600,
												  clk_out => clock_134_5);
	
	c7:     clock_divider generic map (divider => 87)
								    port map (reset   => '1',
												  clk_in  => clock_9600,
												  clk_out => clock_109_9);
												 
											  
end rtl;

