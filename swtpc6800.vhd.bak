library IEEE;
	use IEEE.std_logic_1164.all;
   use ieee.numeric_std.all; 

entity swtpc6800 is
	port (
		ADC_CLK_10      :	in	    std_logic;
		MAX10_CLK1_50   :	in     std_logic;
		MAX10_CLK2_50   :	in     std_logic;

		DRAM_ADDR       :	out    std_logic_vector(12 downto 0);
		DRAM_BA         :	out    std_logic_vector(1 downto 0);
		DRAM_CAS_N      :	out    std_logic;
		DRAM_CKE        :	out    std_logic;
		DRAM_CLK        :	out    std_logic;
		DRAM_CS_N       :	out    std_logic;
		DRAM_DQ         :	inout  std_logic_vector(15 downto 0);
		DRAM_LDQM       :	out    std_logic;
		DRAM_RAS_N      :	out	 std_logic;
		DRAM_UDQM       :	out    std_logic;
		DRAM_WE_N       :	out	 std_logic;

		HEX0				 :	out    std_logic_vector(7 downto 0);
		HEX1				 :	out    std_logic_vector(7 downto 0);
		HEX2				 :	out    std_logic_vector(7 downto 0);
		HEX3				 :	out    std_logic_vector(7 downto 0);
		HEX4				 :	out    std_logic_vector(7 downto 0);
		HEX5				 :	out    std_logic_vector(7 downto 0);

		KEY				 :	in		 std_logic_vector(1 downto 0);

		LEDR				 :	out	 std_logic_vector(9 downto 0);

		SW					 :	in		 std_logic_vector(9 downto 0);
		
		VGA_B				 :	out	 std_logic_vector(3 downto 0);
		VGA_G				 :	out    std_logic_vector(3 downto 0);
		VGA_HS			 :	out	 std_logic;
		VGA_R				 : out	 std_logic_vector(3 downto 0);
		VGA_VS			 :	out	 std_logic;
		
		GSENSOR_CS_N	 :	out	 std_logic;
		GSENSOR_INT		 :	in		 std_logic_vector(2 downto 1);
		GSENSOR_SCLK	 : out    std_logic;
		GSENSOR_SDI		 :	inout  std_logic;
		GSENSOR_SDO	 	 :	inout  std_logic;

		ARDUINO_IO		 : inout  std_logic_vector(15 downto 0);
		ARDUINO_RESET_N : inout  std_logic;

		GPIO            :	inout  std_logic_vector(35 downto 0)
  );
end swtpc6800;

architecture top of swtpc6800 is

component clock_divider IS
	generic (divider : integer := 4);
	port	(
		reset    : in  std_logic := '1';
		clk_in   : in  std_logic;
		clk_out  : out std_logic
	);
end component;

component hexdisplay IS
	port	(
		data     : in  std_logic_vector(23 downto 0);
		dig0		: out std_logic_vector(7 downto 0);
		dig1		: out std_logic_vector(7 downto 0);
		dig2		: out std_logic_vector(7 downto 0);
		dig3		: out std_logic_vector(7 downto 0);
		dig4		: out std_logic_vector(7 downto 0);
		dig5		: out std_logic_vector(7 downto 0)
	);
end component;

component main_pll is
	port (
		areset		: in  std_logic  := '0';
		inclk0		: in  std_logic  := '0';
		c0				: out std_logic
	);
end component;

component MP_A IS
	port	(
		mpa_reset_n  : in  std_logic := '1';
		mpa_clk_in   : in  std_logic;
		mpa_clk_cpu  : out std_logic;
		mpa_address  : out std_logic_vector(15 downto 0);
		mpa_data_in  : in  std_logic_vector(7 downto 0);
		mpa_data_out : out std_logic_vector(7 downto 0);
		mpa_nmi_n    : in  std_logic;
		mpa_irq_n    : in  std_logic;
		mpa_vma      : out std_logic;
		mpa_rw       : out std_logic;
		mpa_halt_n   : in  std_logic;
		mpa_baudrate : out std_logic_vector(16 downto 1);
		mpa_6810     : in  std_logic
	);
end component;

component MP_S IS
	port	(
		mps_slot       : in  std_logic_vector(2 downto 0);
		mps_reset_n    : in  std_logic := '1';
		mps_clk_cpu    : in  std_logic;
		mps_address    : in  std_logic_vector(15 downto 0);
		mps_data_in    : in  std_logic_vector(7 downto 0);
		mps_data_out   : out std_logic_vector(7 downto 0);
		mps_irq_n      : out  std_logic;
		mps_vma        : in  std_logic;
		mps_rw         : in  std_logic;
		mps_acia_rxclk : in  std_logic;
		mps_acia_txclk : in  std_logic;
		mps_acia_rx    : in  std_logic;
		mps_acia_tx    : out std_logic
	);
end component;

component MP_M IS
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
end component;

component MP_8M IS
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
end component;

component DC_1 IS
	port	(
		dc1_slot       : in  std_logic_vector(2 downto 0);
		dc1_ud3        : in  std_logic_vector(2 downto 0);
		dc1_reset_n    : in  std_logic := '1';
		dc1_clk        : in  std_logic;
		dc1_address    : in  std_logic_vector(15 downto 0);
		dc1_data_in    : in  std_logic_vector(7 downto 0);
		dc1_data_out   : out std_logic_vector(7 downto 0);
		dc1_irq_n      : out std_logic;
		dc1_vma        : in  std_logic;
		dc1_rw         : in  std_logic;
		dc1_display    : out std_logic_vector(23 downto 0);
		dc1_leds       : out std_logic_vector(9 downto 0);
		dc1_sw         : in  std_logic_vector(9 downto 0)
		);
end component;


signal display         : std_logic_vector (23 downto 0);
signal reset_n         : std_logic := '0';    

signal serial_clock    : std_logic;
signal cpu_clock       : std_logic;
signal acia_clock      : std_logic;
signal address         : std_logic_vector(15 downto 0);
signal baudrate        : std_logic_vector(16 downto 1);

signal rw              : std_logic;
signal vma             : std_logic;

signal ram_rden        : std_logic;
signal ram_wren        : std_logic;
signal acia_rx         : std_logic;
signal acia_tx         : std_logic;
signal data_out_ram    : std_logic_vector(7 downto 0);
signal data_out_acia   : std_logic_vector(7 downto 0);
signal data_in_mpa     : std_logic_vector(7 downto 0);
signal data_out_mpa    : std_logic_vector(7 downto 0);
signal data_out_mps    : std_logic_vector(7 downto 0);
signal data_out_mp8m0  : std_logic_vector(7 downto 0);
signal data_out_mp8m1  : std_logic_vector(7 downto 0);
signal data_out_mp8m2  : std_logic_vector(7 downto 0);
signal data_out_mp8m3  : std_logic_vector(7 downto 0);
signal data_out_mpma   : std_logic_vector(7 downto 0);
signal data_out_mpmb   : std_logic_vector(7 downto 0);
signal data_out_dc1    : std_logic_vector(7 downto 0);

begin								   
   u2: hexdisplay     port map (data  => display,
							  			  dig0  => hex0,
										  dig1  => hex1,
										  dig2  => hex2,
										  dig3  => hex3,
										  dig4  => hex4,
										  dig5  => hex5);
										 
	SS50_0: MP_A       port map  (mpa_reset_n  => reset_n,
		                           mpa_clk_in   => MAX10_CLK1_50,
		                           mpa_clk_cpu  => cpu_clock,
		                           mpa_address  => address,
		                           mpa_data_in  => data_in_mpa,
		                           mpa_data_out => data_out_mpa,
		                           mpa_nmi_n    => '1',
		                           mpa_irq_n    => '1',
		                           mpa_vma      => vma,
		                           mpa_rw       => rw,
		                           mpa_halt_n   => '1',
		                           mpa_baudrate => baudrate,
											mpa_6810     => '0');
											
											
	SS50_1: MP_8M     port map   (mp8m_board      => "000",
											mp8m_reset_n    => reset_n,
									   	mp8m_clk_cpu    => cpu_clock,
										   mp8m_address    => address,
										   mp8m_data_in    => data_out_mpa,
									   	mp8m_data_out   => data_out_mp8m0,
									   	mp8m_vma        => vma,
									   	mp8m_rw         => rw);
											
	SS50_2: MP_8M     port map   (mp8m_board      => "001",
											mp8m_reset_n    => reset_n,
									   	mp8m_clk_cpu    => cpu_clock,
										   mp8m_address    => address,
										   mp8m_data_in    => data_out_mpa,
									   	mp8m_data_out   => data_out_mp8m1,
									   	mp8m_vma        => vma,
									   	mp8m_rw         => rw);

	SS50_3: MP_8M    port map    (mp8m_board      => "010",
											mp8m_reset_n    => reset_n,
									   	mp8m_clk_cpu    => cpu_clock,
										   mp8m_address    => address,
										   mp8m_data_in    => data_out_mpa,
									   	mp8m_data_out   => data_out_mp8m2,
									   	mp8m_vma        => vma,
									   	mp8m_rw         => rw);

	SS50_4: MP_8M    port map    (mp8m_board      => "011",
											mp8m_reset_n    => reset_n,
									   	mp8m_clk_cpu    => cpu_clock,
										   mp8m_address    => address,
										   mp8m_data_in    => data_out_mpa,
									   	mp8m_data_out   => data_out_mp8m3,
									   	mp8m_vma        => vma,
									   	mp8m_rw         => rw);
											
	SS50_5: MP_M     port map    (mpm_board      => "1010",
											mpm_reset_n    => reset_n,
									   	mpm_clk_cpu    => cpu_clock,
										   mpm_address    => address,
										   mpm_data_in    => data_out_mpa,
									   	mpm_data_out   => data_out_mpma,
									   	mpm_vma        => vma,
									   	mpm_rw         => rw);

	SS50_6: MP_M     port map    (mpm_board      => "1011",
											mpm_reset_n    => reset_n,
									   	mpm_clk_cpu    => cpu_clock,
										   mpm_address    => address,
										   mpm_data_in    => data_out_mpa,
									   	mpm_data_out   => data_out_mpmb,
									   	mpm_vma        => vma,
									   	mpm_rw         => rw);

	SS30_1: MP_S	 port map	  (mps_slot        => "001",
	                              mps_reset_n     => reset_n,
											mps_clk_cpu     => cpu_clock,
										   mps_address     => address,
											mps_data_in     => data_out_mpa,
											mps_data_out    => data_out_mps,
											mps_irq_n       => open,
											mps_vma         => vma,
											mps_rw          => rw,
											mps_acia_rxclk  => baudrate(1),
											mps_acia_txclk  => baudrate(1),
											mps_acia_rx     => acia_rx,
											mps_acia_tx     => acia_tx);
											
-- on SS30_5  wire to connect the board select to UD3
											
	SS30_6: DC_1	 port map	  (dc1_slot		    => "110",
											dc1_ud3         => "101",
											dc1_reset_n     => reset_n,
											dc1_clk         => cpu_clock,
											dc1_address     => address,
											dc1_data_in     => data_out_mpa,
											dc1_data_out    => data_out_dc1,
											dc1_vma         => vma,
											dc1_rw          => rw,
											dc1_display     => display,
											dc1_leds        => LEDR,
											dc1_sw          => SW);

	reset_n <= KEY(1);

	data_in_mpa <= data_out_mp8m0  when rw = '1' and vma = '1' and address(15 downto 13) = "000"                 else   -- ram 0000-1FFF
	               data_out_mp8m1  when rw = '1' and vma = '1' and address(15 downto 13) = "001"                 else   -- ram 2000-3FFF
	               data_out_mp8m2  when rw = '1' and vma = '1' and address(15 downto 13) = "010"                 else   -- ram 4000-5FFF
	               data_out_mp8m3  when rw = '1' and vma = '1' and address(15 downto 13) = "011"                 else   -- ram 6000-7FFF
	               data_out_mpma   when rw = '1' and vma = '1' and address(15 downto 12) = "1010"                else   -- ram A000-AFFF
	               data_out_mpmb   when rw = '1' and vma = '1' and address(15 downto 12) = "1011"                else   -- ram B000-BFFF
						data_out_mps    when rw = '1' and vma = '1' and address(15 downto 2)  = "10000000000" & "001" else   -- acia slot 1
						data_out_dc1    when rw = '1' and vma = '1' and address(15 downto 2)  = "10000000000" & "101" else   -- dc1 slot 5
						data_out_dc1    when rw = '1' and vma = '1' and address(15 downto 2)  = "10000000000" & "110" else   -- dc1 slot 6
			         address(15 downto 8);

						
	acia_rx <= ARDUINO_IO(0);
	ARDUINO_IO(1) <= acia_tx;
	
--	LEDR(0) <= reset_n;
end top;
