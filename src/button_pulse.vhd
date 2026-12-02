-- button_pulse.vhd
-- Turns a mechanical push button into a single one-cycle pulse per press:
--   1. synchronizes the input (two flip-flops),
--   2. debounces it (the level must stay stable for DB clock cycles),
--   3. detects the rising edge of the debounced level.
-- With a 100 MHz clock and DB = 1_000_000, the debounce time is 10 ms.
library ieee;
use ieee.std_logic_1164.all;

entity button_pulse is
  generic (DB : positive := 1_000_000);  -- debounce time in clock cycles
  port (clk   : in  std_logic;
        rst   : in  std_logic;
        btn   : in  std_logic;
        pulse : out std_logic);
end entity;

architecture rtl of button_pulse is
  signal sync   : std_logic_vector(1 downto 0);
  signal stable : std_logic;                 -- debounced button level
  signal prev   : std_logic;                 -- stable level one cycle ago
  signal cnt    : natural range 0 to DB - 1;
begin
  process(clk, rst)
  begin
    if rst = '1' then
      sync   <= (others => '0');
      stable <= '0';
      prev   <= '0';
      cnt    <= 0;
    elsif rising_edge(clk) then
      sync <= sync(0) & btn;
      prev <= stable;

      if sync(1) /= stable then
        -- input differs from the accepted level: count how long it stays so
        if cnt = DB - 1 then
          stable <= sync(1);  -- stable long enough: accept the new level
          cnt    <= 0;
        else
          cnt <= cnt + 1;
        end if;
      else
        cnt <= 0;             -- bounce detected: restart the count
      end if;
    end if;
  end process;

  -- rising edge of the debounced level: one pulse per press
  pulse <= stable and not prev;
end architecture;
