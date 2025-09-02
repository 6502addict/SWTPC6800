library ieee;
	use ieee.std_logic_1164.all;
	use ieee.numeric_std.all;

entity DC_1 IS
	port	(
		dc1_slot       : in  std_logic_vector(2 downto 0);
		dc1_ud3        : in  std_logic_vector(2 downto 0);
		dc1_reset_n    : in  std_logic := '1';
		dc1_clk        : in  std_logic;
		dc1_address    : in  std_logic_vector(15 downto 0);
		dc1_data_in    : in  std_logic_vector(7 downto 0);
		dc1_data_out   : out std_logic_vector(7 downto 0);
		dc1_irq_n      : out std_logic := '1';
		dc1_vma        : in  std_logic;
		dc1_rw         : in  std_logic;
		dc1_display    : out std_logic_vector(23 downto 0);
		dc1_leds       : out std_logic_vector(9 downto 0);
		dc1_sw         : in  std_logic_vector(9 downto 0)
		);
end DC_1;

architecture rtl of DC_1 is

component FD1771 is
  port (
  reset_n  :  in  std_logic;
  clk      :  in  std_logic;
  rd_n     :  in  std_logic;
  wr_n     :  in  std_logic;
  cs_n     :  in  std_logic;
  drvsel   :  in  std_logic_vector(3 downto 0);
  address  :  in  std_logic_vector(1 downto 0);
  data_in  :  in  std_logic_vector(7 downto 0);
  data_out :  out std_logic_vector(7 downto 0);
  drq      :  out std_logic;
  irq      :  out std_logic;
  display  :  out std_logic_vector(23 downto 0);
  leds     :  out std_logic_vector(9 downto 0);
  sw       :  in  std_logic_vector(9 downto 0)
  );
 end component;
 
signal data_out_fd1771   : std_logic_vector(7 downto 0);
signal data_out_drvsel   : std_logic_vector(7 downto 0);
signal fd1771_cs_n       : std_logic;
signal fd1771_rd_n       : std_logic;
signal fd1771_wr_n       : std_logic; 

signal drvsel            : std_logic_vector(3 downto 0) := x"0";

begin
	fd: FD1771	 		  port map (reset_n         => dc1_reset_n,
											clk             => dc1_clk,
											rd_n            => fd1771_rd_n,
											wr_n            => fd1771_wr_n,
											cs_n            => fd1771_cs_n,
											drvsel          => drvsel,
											address         => dc1_address(1 downto 0),
											data_in         => dc1_data_in,
											data_out        => data_out_fd1771,
											drq             => open,
											irq             => dc1_irq_n,
											display         => dc1_display,
											leds            => dc1_leds,
											sw              => dc1_sw);											

										

	fd1771_wr_n   <= dc1_rw;			
	fd1771_rd_n   <= not dc1_rw;		
	fd1771_cs_n   <= '0' when  dc1_vma = '1' and dc1_address(15 downto 2)  = "10000000000" & dc1_slot else '1';	

	dc1_data_out <= data_out_fd1771  when dc1_rw = '1' and dc1_vma = '1' and dc1_address(15 downto 2)  = "10000000000" & dc1_slot  else   -- dc1 slot 6
			          "0000" & drvsel  when dc1_rw = '1' and dc1_vma = '1' and dc1_address(15 downto 2)  = "10000000000" & dc1_ud3   else   -- dc1 slot 5
			          x"FF";

   process(dc1_reset_n, dc1_clk, dc1_address, dc1_vma, dc1_rw, dc1_data_in, dc1_ud3)
		begin
			if dc1_reset_n = '0' then
				drvsel <= "0000"; 
			elsif rising_edge(dc1_clk) and dc1_rw = '0' and dc1_vma = '1' and dc1_address(15 downto 2)  = "10000000000" & dc1_ud3 then
			   drvsel <= dc1_data_in(3 downto 0);
			end if;
	end process;
	
end rtl;
