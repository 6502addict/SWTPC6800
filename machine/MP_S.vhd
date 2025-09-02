library ieee;
	use ieee.std_logic_1164.all;
	use ieee.numeric_std.all;

entity MP_S IS
	port	(
		mps_slot       : in  std_logic_vector(2 downto 0);
		mps_reset_n    : in  std_logic := '1';
		mps_clk_cpu    : in  std_logic;
		mps_address    : in  std_logic_vector(15 downto 0);
		mps_data_in    : in  std_logic_vector(7 downto 0);
		mps_data_out   : out std_logic_vector(7 downto 0);
		mps_irq_n      : out std_logic := '1';
		mps_vma        : in  std_logic;
		mps_rw         : in  std_logic;
		mps_acia_rxclk : in  std_logic;
		mps_acia_txclk : in  std_logic;
		mps_acia_rx    : in  std_logic;
		mps_acia_tx    : out std_logic
	);
end MP_S;

architecture rtl of MP_S is
component miniUART is
  port (
     --
	  -- CPU signals
	  --
     clk      : in  Std_Logic;  -- System Clock
     rst      : in  Std_Logic;  -- Reset input (active high)
     cs       : in  Std_Logic;  -- miniUART Chip Select
     rw       : in  Std_Logic;  -- Read / Not Write
     irq      : out Std_Logic;  -- Interrupt
     Addr     : in  Std_Logic;  -- Register Select
     DataIn   : in  Std_Logic_Vector(7 downto 0); -- Data Bus In 
     DataOut  : out Std_Logic_Vector(7 downto 0); -- Data Bus Out
     --
	  -- Uart Signals
	  --
     RxC      : in  Std_Logic;  -- Receive Baud Clock
     TxC      : in  Std_Logic;  -- Transmit Baud Clock
     RxD      : in  Std_Logic;  -- Receive Data
     TxD      : out Std_Logic;  -- Transmit Data
	  DCD_n    : in  Std_Logic;  -- Data Carrier Detect
     CTS_n    : in  Std_Logic;  -- Clear To Send
     RTS_n    : out Std_Logic );  -- Request To send
end component; 

signal acia_CS         : std_logic;


begin
	ca: miniUART        port map (clk      => mps_clk_cpu, 
											rst      => not mps_reset_n,
											cs       => acia_cs,
											addr     => mps_address(0),
											rw       => mps_rw,
											dataIn   => mps_data_in,
											dataOut  => mps_data_out,
											irq      => mps_irq_n,
											RxC      => mps_acia_rxclk,
											TxC   	=> mps_acia_txclk,
											RxD   	=> mps_acia_rx,
											TxD      => mps_acia_tx,
											DCD_n 	=> '0',
											CTS_n 	=> '0',
											RTS_n 	=> open);

	acia_cs     <= '1' when mps_vma = '1' and mps_address(15 downto 2)  = "10000000000" & mps_slot else '0'; 								

	
end rtl;
