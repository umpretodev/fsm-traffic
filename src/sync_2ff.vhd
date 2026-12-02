-- sync_2ff.vhd
-- Two flip-flop synchronizer for an asynchronous input (e.g. a switch).
-- Reduces the risk of metastability before the signal is used by the logic.
library ieee;
use ieee.std_logic_1164.all;

entity sync_2ff is
  port (clk   : in  std_logic;
        rst   : in  std_logic;
        d_in  : in  std_logic;
        d_out : out std_logic);
end entity;

architecture rtl of sync_2ff is
  signal ff : std_logic_vector(1 downto 0);
begin
  process(clk, rst)
  begin
    if rst = '1' then
      ff <= (others => '0');
    elsif rising_edge(clk) then
      ff <= ff(0) & d_in;  -- shift the input through two flip-flops
    end if;
  end process;

  d_out <= ff(1);
end architecture;
