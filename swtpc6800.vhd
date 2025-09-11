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

constant BAUD_9600  : integer :=  1;
constant BAUD_7200  : integer :=  2;
constant BAUD_4800  : integer :=  3;
constant BAUD_3600  : integer :=  4;
constant BAUD_2400  : integer :=  5;
constant BAUD_1800  : integer :=  6;
constant BAUD_1200  : integer :=  7;
constant BAUD_600   : integer :=  8;
constant BAUD_300   : integer :=  9;
constant BAUD_200   : integer :=  10;
constant BAUD_150   : integer :=  11;
constant BAUD_134_5 : integer :=  12;
constant BAUD_109_9 : integer :=  13;
constant BAUD_75    : integer :=  14;
constant BAUD_HALF  : integer :=  15;
constant BAUD_FULL  : integer :=  16;

constant IO_BASE    : std_logic_vector (15 downto 0) :=  x"8000"; -- base of i/o addresses
constant MP_S0_SLOT : std_logic_vector (2 downto 0)  :=  "001";   -- mp-s slot 1
constant MP_S1_SLOT : std_logic_vector (2 downto 0)  :=  "000";   -- mp-s slot 0
constant DC1_5_SLOT : std_logic_vector (2 downto 0)  :=  "101";   -- dc-1 slot 5
constant DC1_6_SLOT : std_logic_vector (2 downto 0)  :=  "110";   -- dc-1 slot 6

signal display      : std_logic_vector (23 downto 0);
signal reset_n      : std_logic := '0';    

signal serial_clock : std_logic;
signal cpu_clock    : std_logic;
signal acia_clock   : std_logic;
signal address_bus  : std_logic_vector(15 downto 0);  -- address bus from the MP-A board
signal data_bus     : std_logic_vector(7  downto 0);  -- data bus connected to the entry of all boards    
signal baudrate     : std_logic_vector(16 downto 1);  

signal rw           : std_logic;
signal vma          : std_logic;

signal acia0_rx     : std_logic;
signal acia0_tx     : std_logic;
signal acia1_rx     : std_logic;
signal acia1_tx     : std_logic;

signal mpa_data     : std_logic_vector(7 downto 0);   -- data coming out of the        MP-A CPU board
signal mps0_data    : std_logic_vector(7 downto 0);   -- data coming out of the first  MP-S Serial board
signal mps1_data    : std_logic_vector(7 downto 0);   -- data coming out of the second MP-S Serial board
signal mp8m0_data   : std_logic_vector(7 downto 0);   -- data coming out of the first  MP-8M Memory board
signal mp8m1_data   : std_logic_vector(7 downto 0);   -- data coming out of the second MP-8M Memory board
signal mp8m2_data   : std_logic_vector(7 downto 0);   -- data coming out of the third  MP-8M Memory board
signal mp8m3_data   : std_logic_vector(7 downto 0);   -- data coming out of the third  MP-8M Memory board
signal mpma_data    : std_logic_vector(7 downto 0);   -- data coming out of the first  MP-M  Memory board
signal mpmb_data    : std_logic_vector(7 downto 0);   -- data coming out of the second MP-M  Memory board
--signal dc1_data     : std_logic_vector(7 downto 0);   -- data coming out of the        DC-1  Floppy board (not working)

-- chip selects
signal mp8m0_cs_n   : std_logic; -- first  MP-8M  memory board  $0000-$1FFF
signal mp8m1_cs_n   : std_logic; -- second MP-8M  memory board  $2000-$3FFF
signal mp8m2_cs_n   : std_logic; -- third  MP-8M  memory board  $4000-$5FFF
signal mp8m3_cs_n   : std_logic; -- fourth MP-8M  memory board  $6000-$7FFF
signal mpma_cs_n    : std_logic; -- first  MP-M   memory board  $A000-$AFFF upper memory patch applied
signal mpmb_cs_n    : std_logic; -- second MP-M   memory board  $B000-$BFFF upper memory patch applied
signal mps0_cs_n    : std_logic; -- MP-S slot 1
signal mps1_cs_n    : std_logic; -- MP-S slot 2
--signal dc1_5_cs_n   : std_logic; -- dc1 slot 5
--signal dc1_6_cs_n   : std_logic; -- dc1 slot 6


begin								   
   u2: hexdisplay     port map (data  => display,
							  			  dig0  => hex0,
										  dig1  => hex1,
										  dig2  => hex2,
										  dig3  => hex3,
										  dig4  => hex4,
										  dig5  => hex5);
										  
-- instantiaton for the MP-A 6800 CPU BOARD with mc6810 disabled										  
	SS50_0: MP_A       port map  (mpa_reset_n  => reset_n,
		                           mpa_clk_in   => MAX10_CLK1_50,
		                           mpa_clk_cpu  => cpu_clock,
		                           mpa_address  => address_bus,
		                           mpa_data_in  => data_bus,
		                           mpa_data_out => mpa_data,
		                           mpa_nmi_n    => '1',
		                           mpa_irq_n    => '1',
		                           mpa_vma      => vma,
		                           mpa_rw       => rw,
		                           mpa_halt_n   => '1',
		                           mpa_baudrate => baudrate,
											mpa_6810     => '0');
											
-- instantiaton of a first MP-8M memory board mapped between $0000 and $1FFF
	SS50_1: MP_8M     port map   (mp8m_board      => "000",
											mp8m_reset_n    => reset_n,
									   	mp8m_clk_cpu    => cpu_clock,
										   mp8m_address    => address_bus,
										   mp8m_data_in    => data_bus,
									   	mp8m_data_out   => mp8m0_data,
									   	mp8m_vma        => vma,
									   	mp8m_rw         => rw);

-- instantiaton of a second MP-8M memory board mapped between $2000 and $3FFF
	SS50_2: MP_8M     port map   (mp8m_board      => "001",
											mp8m_reset_n    => reset_n,
									   	mp8m_clk_cpu    => cpu_clock,
										   mp8m_address    => address_bus,
										   mp8m_data_in    => data_bus,
									   	mp8m_data_out   => mp8m1_data,
									   	mp8m_vma        => vma,
									   	mp8m_rw         => rw);

-- instantiaton of a third MP-8M memory board mapped between $4000 and $5FFF
	SS50_3: MP_8M    port map    (mp8m_board      => "010",
											mp8m_reset_n    => reset_n,
									   	mp8m_clk_cpu    => cpu_clock,
										   mp8m_address    => address_bus,
										   mp8m_data_in    => data_bus,
									   	mp8m_data_out   => mp8m2_data,
									   	mp8m_vma        => vma,
									   	mp8m_rw         => rw);

-- instantiaton of a fourth MP-8M memory board mapped between $6000 and $7FFF
	SS50_4: MP_8M    port map    (mp8m_board      => "011",
											mp8m_reset_n    => reset_n,
									   	mp8m_clk_cpu    => cpu_clock,
										   mp8m_address    => address_bus,
										   mp8m_data_in    => data_bus,
									   	mp8m_data_out   => mp8m3_data,
									   	mp8m_vma        => vma,
									   	mp8m_rw         => rw);
											 
-- instantiaton of a MP-M memory board mapped between $A000 and $AFFF  works as a MP-M with upper memory patch applied
	SS50_5: MP_M     port map    (mpm_board      => "1010",
											mpm_reset_n    => reset_n,
									   	mpm_clk_cpu    => cpu_clock,
										   mpm_address    => address_bus,
										   mpm_data_in    => data_bus,
									   	mpm_data_out   => mpma_data,
									   	mpm_vma        => vma,
									   	mpm_rw         => rw);

-- instantiaton of a MP-M memory board mapped between $B000 and $BFFF  works as a MP-M with upper memory patch applied
	SS50_6: MP_M     port map    (mpm_board      => "1011",
											mpm_reset_n    => reset_n,
									   	mpm_clk_cpu    => cpu_clock,
										   mpm_address    => address_bus,
										   mpm_data_in    => data_bus,
									   	mpm_data_out   => mpmb_data,
									   	mpm_vma        => vma,
									   	mpm_rw         => rw);

-- instantiaton of a MP-S serial board in slot 1
	SS30_1: MP_S	 port map	  (mps_slot        => MP_S0_SLOT,
	                              mps_reset_n     => reset_n,
											mps_clk_cpu     => cpu_clock,
										   mps_address     => address_bus,
											mps_data_in     => data_bus,
											mps_data_out    => mps0_data,
											mps_irq_n       => open,
											mps_vma         => vma,
											mps_rw          => rw,
											mps_acia_rxclk  => baudrate(BAUD_9600),
											mps_acia_txclk  => baudrate(BAUD_9600),
											mps_acia_rx     => acia0_rx,
											mps_acia_tx     => acia0_tx);

-- instantiaton of a MP-S serial board in slot 2
	SS30_2: MP_S	 port map	  (mps_slot        => MP_S1_SLOT,
	                              mps_reset_n     => reset_n,
											mps_clk_cpu     => cpu_clock,
										   mps_address     => address_bus,
											mps_data_in     => data_bus,
											mps_data_out    => mps1_data,
											mps_irq_n       => open,
											mps_vma         => vma,
											mps_rw          => rw,
											mps_acia_rxclk  => baudrate(BAUD_9600),
											mps_acia_txclk  => baudrate(BAUD_9600),
											mps_acia_rx     => acia1_rx,
											mps_acia_tx     => acia1_tx);

											
-- on SS30_5  wire to connect the board select to UD3
-- work in progress not working 
--	SS30_6: DC_1	 port map	  (dc1_slot		    => "110",
--											dc1_ud3         => "101",
--											dc1_reset_n     => reset_n,
--											dc1_clk         => cpu_clock,
--											dc1_address     => address_bus,
--											dc1_data_in     => data_bus,
--											dc1_data_out    => dc1_data,
--											dc1_vma         => vma,
--											dc1_rw          => rw,
--											dc1_display     => display,
--											dc1_leds        => LEDR,
--											dc1_sw          => SW);

	reset_n <= KEY(1);
	
	
	-- SS50 BUS CHIP SELECTS
	mp8m0_cs_n <= '0' when vma='1' and address_bus(15 downto 13) = "000"                             else '1';   -- ram 0000-1FFF
	mp8m1_cs_n <= '0' when vma='1' and address_bus(15 downto 13) = "001"                             else '1';   -- ram 2000-3FFF
	mp8m2_cs_n <= '0' when vma='1' and address_bus(15 downto 13) = "010"                             else '1';   -- ram 4000-5FFF
	mp8m3_cs_n <= '0' when vma='1' and address_bus(15 downto 13) = "011"                             else '1';   -- ram 6000-7FFF
	mpma_cs_n  <= '0' when vma='1' and address_bus(15 downto 12) = "1010"                            else '1';   -- ram A000-AFFF
	mpmb_cs_n  <= '0' when vma='1' and address_bus(15 downto 12) = "1011"                            else '1';   -- ram B000-BFFF 

	-- SS30 BUS CHIP SELECTS
   mps0_cs_n  <= '0' when vma='1' and address_bus(15 downto 2)  = IO_BASE(15 downto 5) & MP_S0_SLOT else '1';   -- acia slot 1
   mps1_cs_n  <= '0' when vma='1' and address_bus(15 downto 2)  = IO_BASE(15 downto 5) & MP_S1_SLOT else '1';   -- acia slot 2
--	dc1_5_cs_n <= '0' when vma='1' and address_bus(15 downto 2)  = IO_BASE(15 downto 5) & DC1_5_SLOT else '1';   -- dc1 slot 5
--	dc1_6_cs_n <= '0' when vma='1' and address_bus(15 downto 2)  = IO_BASE(15 downto 5) & DC1_6_SLOT else '1';   -- dc1 slot 6
	
-- multiplexor to return the data from the different board toward the cpu board
	data_bus <= mpa_data    when rw = '0'                      else
	            mp8m0_data  when rw = '1' and mp8m0_cs_n = '0' else   -- ram 0000-1FFF
	            mp8m1_data  when rw = '1' and mp8m1_cs_n = '0' else   -- ram 2000-3FFF
	            mp8m2_data  when rw = '1' and mp8m2_cs_n = '0' else   -- ram 4000-5FFF
	            mp8m3_data  when rw = '1' and mp8m3_cs_n = '0' else   -- ram 6000-7FFF
	            mpma_data   when rw = '1' and mpma_cs_n  = '0' else   -- ram A000-AFFF
	            mpmb_data   when rw = '1' and mpmb_cs_n  = '0' else   -- ram B000-BFFF
				   mps0_data   when rw = '1' and mps0_cs_n  = '0' else   -- acia slot 1
				   mps1_data   when rw = '1' and mps1_cs_n  = '0' else   -- acia slot 1
--					dc1_data    when rw = '1' and dc1_5_cs_n = '0' else   -- dc1 slot 5
--					dc1_data    when rw = '1' and dc1_6_cs_n = '0' else   -- dc1 slot 6
			      address_bus(15 downto 8);  -- not this represent the void when nothing is present on the bus
						
	acia0_rx <= ARDUINO_IO(0);
	ARDUINO_IO(1) <= acia0_tx;
	acia1_rx <= ARDUINO_IO(2);
	ARDUINO_IO(3) <= acia1_tx;
	
	display(23 downto 8) <= address_bus;
	display(7 downto 0)  <= data_bus;
--	LEDR(0) <= reset_n;
end top;
