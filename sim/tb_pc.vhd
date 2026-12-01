-- tb_pc.vhd : self-checking testbench for the program counter
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.cpu_pkg.all;

entity tb_pc is
end tb_pc;

architecture sim of tb_pc is
  signal clk     : std_logic := '0';
  signal rst     : std_logic := '0';
  signal pc_inc  : std_logic := '0';
  signal pc_load : std_logic := '0';
  signal d, q    : addr_t := (others => '0');
  signal done    : boolean := false;
  constant T     : time := 10 ns;
begin
  dut : entity work.pc
    port map (clk => clk, rst => rst, pc_inc => pc_inc, pc_load => pc_load, d => d, q => q);

  clk <= not clk after T/2 when not done else '0';

  process
    variable errors, tests : integer := 0;

    procedure tick is                      -- wait for one rising edge
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;

    procedure check (name : string; exp : integer) is
    begin
      tests := tests + 1;
      if to_integer(unsigned(q)) /= exp then
        report name & " FAILED: PC = " & integer'image(to_integer(unsigned(q)))
               & ", expected " & integer'image(exp) severity error;
        errors := errors + 1;
      end if;
    end procedure;
  begin
    rst <= '1'; tick; rst <= '0';
    check("reset", 0);

    pc_inc <= '1'; tick; check("inc 1", 1);
    tick; check("inc 2", 2);
    tick; check("inc 3", 3);
    pc_inc <= '0';

    tick; check("hold (no inc, no load)", 3);

    d <= x"40"; pc_load <= '1'; tick; check("load 0x40", 64);
    pc_load <= '0';

    d <= x"10"; pc_load <= '1'; pc_inc <= '1'; tick;
    check("load wins over inc", 16);
    pc_load <= '0';

    tick; check("inc after load", 17);
    pc_inc <= '0';

    d <= x"FF"; pc_load <= '1'; tick; pc_load <= '0';
    pc_inc <= '1'; tick; pc_inc <= '0';
    check("255 + 1 wraps to 0", 0);

    pc_inc <= '1'; tick; tick; pc_inc <= '0';
    rst <= '1'; tick; rst <= '0';
    check("reset again", 0);

    if errors = 0 then
      report "PASS: all " & integer'image(tests) & " PC tests passed" severity note;
    else
      report "FAIL: " & integer'image(errors) & " of " & integer'image(tests) & " tests failed" severity error;
    end if;
    done <= true;
    wait;
  end process;
end sim;