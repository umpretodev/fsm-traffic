-- fsm_traffic.vhd (top level)
-- Connects the clock divider, the input conditioning, the state machine and the LEDs.
-- led(2:0) = light 1, led(5:3) = light 2, led(8:6) = light 3
-- In each group: bit 0 green, bit 1 yellow, bit 2 red.
--
-- Controls:
--   rst  (BTN0): asynchronous reset, goes to the safe state
--   run  (SW0) : '1' = automatic, one state per second; '0' = paused
--   step (BTN1): while paused, each press advances one state
library ieee;
use ieee.std_logic_1164.all;

entity fsm_traffic is
  generic (DIV : positive := 100_000_000;  -- 1 s with a 100 MHz clock
           DB  : positive := 1_000_000);   -- 10 ms button debounce
  port (clk  : in  std_logic;
        rst  : in  std_logic;
        run  : in  std_logic;
        step : in  std_logic;
        led  : out std_logic_vector(8 downto 0));
end entity;

architecture structural of fsm_traffic is
  signal sec_tick   : std_logic;  -- one pulse per second
  signal step_pulse : std_logic;  -- one pulse per button press
  signal run_sync   : std_logic;  -- synchronized run switch
  signal fsm_tick   : std_logic;  -- event that advances the state machine
  signal light1, light2, light3 : std_logic_vector(2 downto 0);
begin
  u_div : entity work.clk_div
    generic map (DIV => DIV)
    port map (clk => clk, rst => rst, tick => sec_tick);

  u_run : entity work.sync_2ff
    port map (clk => clk, rst => rst, d_in => run, d_out => run_sync);

  u_step : entity work.button_pulse
    generic map (DB => DB)
    port map (clk => clk, rst => rst, btn => step, pulse => step_pulse);

  -- tick selection: automatic every second, or one step per press while paused
  fsm_tick <= sec_tick when run_sync = '1' else step_pulse;

  u_fsm : entity work.traffic_fsm
    port map (clk => clk, rst => rst, tick => fsm_tick,
              light1 => light1, light2 => light2, light3 => light3);

  led <= light3 & light2 & light1;
end architecture;
