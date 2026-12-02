-- traffic_fsm.vhd
-- Moore state machine that controls three traffic lights.
-- Each output has 3 bits: (2) red, (1) yellow, (0) green.
library ieee;
use ieee.std_logic_1164.all;

entity traffic_fsm is
  port (clk    : in  std_logic;
        rst    : in  std_logic;  -- asynchronous reset: goes to the safe state
        tick   : in  std_logic;  -- 1 s pulse from the clock divider
        light1 : out std_logic_vector(2 downto 0);
        light2 : out std_logic_vector(2 downto 0);
        light3 : out std_logic_vector(2 downto 0));
end entity;

architecture rtl of traffic_fsm is
  -- SAFE:      all lights red (safe initialization)
  -- Lx_GREEN:  light x green, the others red
  -- Lx_YELLOW: light x yellow, the others red
  type state_t is (SAFE,
                   L1_GREEN, L1_YELLOW,
                   L2_GREEN, L2_YELLOW,
                   L3_GREEN, L3_YELLOW);
  signal state, next_state : state_t;

  constant RED    : std_logic_vector(2 downto 0) := "100";
  constant YELLOW : std_logic_vector(2 downto 0) := "010";
  constant GREEN  : std_logic_vector(2 downto 0) := "001";
begin

  -- Synchronous part: stores the current state
  sync_proc : process(clk, rst)
  begin
    if rst = '1' then
      state <= SAFE;
    elsif rising_edge(clk) then
      state <= next_state;
    end if;
  end process;

  -- Combinational part: next state and outputs
  comb_proc : process(state, tick)
  begin
    -- default values: stay in the current state, all red (avoids latches)
    next_state <= state;
    light1 <= RED;
    light2 <= RED;
    light3 <= RED;

    case state is
      when SAFE =>
        if tick = '1' then next_state <= L1_GREEN; end if;
      when L1_GREEN =>
        light1 <= GREEN;
        if tick = '1' then next_state <= L1_YELLOW; end if;
      when L1_YELLOW =>
        light1 <= YELLOW;
        if tick = '1' then next_state <= L2_GREEN; end if;
      when L2_GREEN =>
        light2 <= GREEN;
        if tick = '1' then next_state <= L2_YELLOW; end if;
      when L2_YELLOW =>
        light2 <= YELLOW;
        if tick = '1' then next_state <= L3_GREEN; end if;
      when L3_GREEN =>
        light3 <= GREEN;
        if tick = '1' then next_state <= L3_YELLOW; end if;
      when L3_YELLOW =>
        light3 <= YELLOW;
        if tick = '1' then next_state <= L1_GREEN; end if;
    end case;
  end process;

end architecture;
