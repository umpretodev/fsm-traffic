-- tb_fsm_traffic.vhd
-- Self-checking testbench. Uses small DIV and DB values to simulate quickly:
-- each "second" becomes DIV clock cycles and the debounce time DB cycles.
library ieee;
use ieee.std_logic_1164.all;

entity tb_fsm_traffic is
end entity;

architecture sim of tb_fsm_traffic is
  constant DIV : positive := 5;
  constant DB  : positive := 3;
  constant T   : time := 10 ns;  -- 100 MHz clock

  signal clk  : std_logic := '0';
  signal rst  : std_logic := '1';
  signal run  : std_logic := '1';
  signal step : std_logic := '0';
  signal led  : std_logic_vector(8 downto 0);
  signal done : boolean := false;

  -- expected LED patterns: light3 & light2 & light1 (red, yellow, green)
  constant ALL_RED : std_logic_vector(8 downto 0) := "100100100";
  type seq_t is array (0 to 5) of std_logic_vector(8 downto 0);
  constant SEQ : seq_t := ("100100001",   -- 0: L1_GREEN
                           "100100010",   -- 1: L1_YELLOW
                           "100001100",   -- 2: L2_GREEN
                           "100010100",   -- 3: L2_YELLOW
                           "001100100",   -- 4: L3_GREEN
                           "010100100");  -- 5: L3_YELLOW
begin
  dut : entity work.fsm_traffic
    generic map (DIV => DIV, DB => DB)
    port map (clk => clk, rst => rst, run => run, step => step, led => led);

  clk <= not clk after T / 2 when not done else '0';

  stim : process
    variable errors : integer := 0;
    variable cycles : integer;
    variable prev   : std_logic_vector(8 downto 0);

    procedure fail(msg : string) is
    begin
      report msg severity error;
      errors := errors + 1;
    end procedure;

    -- T4 and T5: checked on every clock cycle
    procedure check_invariants is
      variable open_count : integer := 0;
      variable l          : std_logic_vector(2 downto 0);
      variable lit        : integer;
    begin
      for k in 0 to 2 loop
        l := led(3 * k + 2 downto 3 * k);
        lit := 0;
        for b in 0 to 2 loop
          if l(b) = '1' then lit := lit + 1; end if;
        end loop;
        if lit /= 1 then
          fail("T5 single lamp: light " & integer'image(k + 1) & " has " & integer'image(lit) & " colors on");
        end if;
        if l /= "100" then open_count := open_count + 1; end if;
      end loop;
      if open_count > 1 then
        fail("T4 exclusion: " & integer'image(open_count) & " lights open at the same time");
      end if;
    end procedure;

    procedure cycle is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
      check_invariants;
    end procedure;

    -- presses the step button with bounces on both edges
    -- and counts how many times the LED pattern changed during the press
    procedure press(changes : inout integer) is
      procedure watch is
      begin
        prev := led;
        cycle;
        if led /= prev then changes := changes + 1; end if;
      end procedure;
    begin
      changes := 0;
      for b in 1 to 3 loop          -- bouncing on press
        step <= '1'; watch; step <= '0'; watch;
      end loop;
      step <= '1';
      for k in 1 to 4 * DB loop watch; end loop;   -- held down
      for b in 1 to 3 loop          -- bouncing on release
        step <= '0'; watch; step <= '1'; watch;
      end loop;
      step <= '0';
      for k in 1 to 4 * DB loop watch; end loop;   -- released
    end procedure;

    -- waits for the LED pattern to change and counts how many cycles it lasted
    procedure next_change(dur : inout integer) is
    begin
      prev := led;
      dur := 0;
      loop
        cycle;
        dur := dur + 1;
        exit when led /= prev or dur > 10 * DIV;
      end loop;
    end procedure;
  begin
    -- T1: while reset is active, all lights are red
    for i in 1 to 3 loop
      cycle;
      if led /= ALL_RED then fail("T1 reset: LEDs not in the safe state"); end if;
    end loop;

    -- T2: after reset is released, stays in the safe state for at least one "second"
    rst <= '0';
    next_change(cycles);
    if cycles < DIV then fail("T2 safe state: lasted only " & integer'image(cycles) & " cycles"); end if;

    -- T3 and T6: two full laps, in order, each state lasting DIV cycles
    for lap in 1 to 2 loop
      for i in 0 to 5 loop
        if led /= SEQ(i) then
          fail("T3 sequence: wrong state at step " & integer'image(i) & " on lap " & integer'image(lap));
        end if;
        next_change(cycles);
        if cycles /= DIV then
          fail("T6 timing: step " & integer'image(i) & " lasted " & integer'image(cycles) & " cycles");
        end if;
      end loop;
    end loop;

    -- T7: reset in the middle of the cycle (during L2_YELLOW) returns to the safe state at once
    while led /= SEQ(3) loop cycle; end loop;
    wait for 3 ns;
    rst <= '1';
    wait for 1 ns;  -- without waiting for a clock edge
    if led /= ALL_RED then fail("T7 mid-cycle reset: did not return to the safe state"); end if;
    cycle;
    rst <= '0';
    next_change(cycles);
    if led /= SEQ(0) then fail("T7 mid-cycle reset: L1_GREEN did not follow the safe state"); end if;

    -- T8: run = 0 pauses the machine
    if led /= SEQ(0) then fail("T8 pause: expected L1_GREEN before pausing"); end if;
    run <= '0';
    for k in 1 to 4 * DIV loop cycle; end loop;
    if led /= SEQ(0) then fail("T8 pause: state changed while paused"); end if;

    -- T9: while paused, each press (with bounces) advances exactly one state
    for i in 1 to 3 loop
      press(cycles);
      if cycles /= 1 then
        fail("T9 step: press " & integer'image(i) & " changed the state " & integer'image(cycles) & " times");
      end if;
      if led /= SEQ(i) then
        fail("T9 step: wrong state after press " & integer'image(i));
      end if;
    end loop;

    -- T10: run = 1 resumes automatic mode, one state per second
    run <= '1';
    next_change(cycles);
    if cycles > DIV + 3 or led /= SEQ(4) then fail("T10 resume: did not resume automatically"); end if;
    next_change(cycles);
    if cycles /= DIV or led /= SEQ(5) then fail("T10 resume: wrong timing after resuming"); end if;

    if errors = 0 then
      report "RESULT: all tests passed" severity note;
    else
      report "RESULT: " & integer'image(errors) & " failure(s)" severity error;
    end if;
    done <= true;
    wait;
  end process;
end architecture;
