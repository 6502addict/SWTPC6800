library ieee;
	use ieee.std_logic_1164.all;
	use ieee.numeric_std.all;

entity MP_A IS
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
end MP_A;

architecture rtl of MP_A is
component cpu68 is
	port (	
		clk:	    in  std_logic;
		rst:	    in  std_logic;
		rw:	    out std_logic;
		vma:	    out std_logic;
		address:	 out std_logic_vector(15 downto 0);
	   data_in:	 in  std_logic_vector(7 downto 0);
	   data_out: out std_logic_vector(7 downto 0);
		hold:     in  std_logic;
		halt:     in  std_logic;
		irq:      in  std_logic;
		nmi:      in  std_logic;
		test_alu: out std_logic_vector(15 downto 0);
		test_cc:  out std_logic_vector(7 downto 0)
	);
end component;

component clock18432 is
	port (
		inclk0		: in  std_logic  := '0';
		c0				: out std_logic
	);
end component;

component swtbug
	PORT
	(
		address		: IN STD_LOGIC_VECTOR (9 DOWNTO 0);
		clock		: IN STD_LOGIC  := '1';
		rden		: IN STD_LOGIC  := '1';
		q		: OUT STD_LOGIC_VECTOR (7 DOWNTO 0)
	);
end component;  

component mc6810
	PORT
	(
		address	: IN STD_LOGIC_VECTOR (6 DOWNTO 0);
		clock		: IN STD_LOGIC  := '1';
		data		: IN STD_LOGIC_VECTOR (7 DOWNTO 0);
		rden		: IN STD_LOGIC  := '1';
		wren		: IN STD_LOGIC ;
		q		   : OUT STD_LOGIC_VECTOR (7 DOWNTO 0)
	);
end component;

component mc14411 IS
	port	(
		reset_n      :  in   std_logic;
		clock_serial :  in   std_logic;
		rs           :  in   std_logic_vector(1 downto 0);
		f            :  out  std_logic_vector(16 downto 1)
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

signal reset_n         : std_logic;    

signal clk_cpu         : std_logic;
signal clock_serial    : std_logic;
signal address         : std_logic_vector(15 downto 0);
signal baudrate        : std_logic_vector(16 downto 1);
signal rw              : std_logic;
signal vma             : std_logic;
signal swtbug_rden     : std_logic;
signal mc6810_rden     : std_logic;
signal mc6810_wren     : std_logic;
signal data_out_swtbug : std_logic_vector(7 downto 0);
signal data_out_mc6810 : std_logic_vector(7 downto 0);
signal data_in_cpu     : std_logic_vector(7 downto 0);
signal data_out_cpu    : std_logic_vector(7 downto 0);

begin

	pll0: clock18432  port map (inclk0	=> mpa_clk_in,
									    c0	   => clock_serial);

	m14:  mc14411     port map (reset_n      => mpa_reset_n,
									    clock_serial => clock_serial,
										 rs           => "10",
										 f            => baudrate);

	cr: mc6810         port map (address   => address(6 downto 0),
										  clock	   => clk_cpu,
										  data	   => data_out_cpu,
										  rden	   => mc6810_rden,
										  wren	   => mc6810_wren,
										  q		   => data_out_mc6810);
										  
	ro: swtbug         port map (address   => address(9 downto 0),
										  clock     => clk_cpu,
										  rden      => swtbug_rden,
										  q         => data_out_swtbug);
										  
	cp: cpu68           port map (clk      => clk_cpu,
											rst      => not mpa_reset_n,
											rw       => rw,
											vma      => vma,
											address  => address,
											data_in  => data_in_cpu,
											data_out => data_out_cpu,
											hold     => '0',
											halt     => '0', --not mpa_halt_n,
											irq      => not mpa_irq_n,
											nmi      => not mpa_nmi_n,
											test_alu => open,
											test_cc  => open);


											
   mc6810_rden <= '1' when rw = '1' and vma = '1' and address(15 downto 12) = x"A"   and mpa_6810 = '1'    else '0';  -- A000.AFFF
   mc6810_wren <= '1' when rw = '0' and vma = '1' and address(15 downto 12) = x"A"   and mpa_6810 = '1'    else '0';  -- A000.AFFF
   swtbug_rden <= '1' when rw = '1' and vma = '1' and address(15 downto 13) = "111"                        else '0';  -- E000.FFFF
   
	
	data_in_cpu <=	data_out_mc6810 when rw = '1' and vma = '1' and address(15 downto 12) = x"A"  and mpa_6810 = '1' else 
						data_out_swtbug when rw = '1' and vma = '1' and address(15 downto 13) = "111"                    else 
					   mpa_data_in;	


	clk_cpu <= baudrate(BAUD_HALF);
	
						
	mpa_address  <= address;
	mpa_rw       <= rw;
	mpa_vma      <= vma;
	mpa_clk_cpu  <= clk_cpu;
	mpa_baudrate <= baudrate;
   mpa_data_out <= data_out_cpu;
end rtl;


