-- clk_div.vhd
-- Clock divider: generates a one-cycle "tick" pulse every DIV clock cycles.
-- With a 100 MHz clock and DIV = 100_000_000, the tick occurs every 1 s.
library ieee;
use ieee.std_logic_1164.all;

entity clk_div is
  generic (DIV : positive := 100_000_000);  -- clock cycles per tick
  port (clk  : in  std_logic;
        rst  : in  std_logic;
        tick : out std_logic);
end entity;

architecture rtl of clk_div is
  signal cnt : natural range 0 to DIV - 1 := 0;
begin
  process(clk, rst)
  begin
    if rst = '1' then
      cnt  <= 0;
      tick <= '0';
    elsif rising_edge(clk) then
      if cnt = DIV - 1 then
        cnt  <= 0;
        tick <= '1';  -- one second has elapsed
      else
        cnt  <= cnt + 1;
        tick <= '0';
      end if;
    end if;
  end process;
end architecture;
