-- tb_rom.vhd : checks that the ROM returns the program word at each address
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.cpu_pkg.all;

entity tb_rom is
end tb_rom;

architecture sim of tb_rom is
  signal addr : addr_t := (others => '0');
  signal data : instr_t;

  type expect_t is array (0 to 11) of instr_t;
  constant EXPECTED : expect_t := (
    x"3003", x"3401", x"3800", x"4800", x"5100", x"B007",
    x"A003", x"2810", x"1C10", x"9400", x"0000", x"F000");
begin
  dut : entity work.rom port map (addr => addr, data => data);

  process
    variable errors, tests : integer := 0;
  begin
    for i in EXPECTED'range loop
      addr <= std_logic_vector(to_unsigned(i, ADDR_WIDTH));
      wait for 10 ns;
      tests := tests + 1;
      if data /= EXPECTED(i) then
        report "address " & integer'image(i) & " FAILED" severity error;
        errors := errors + 1;
      end if;
    end loop;

    -- an address outside the program must read as NOP (0000)
    addr <= x"80"; wait for 10 ns;
    tests := tests + 1;
    if data /= x"0000" then
      report "unused address FAILED" severity error;
      errors := errors + 1;
    end if;

    if errors = 0 then
      report "PASS: all " & integer'image(tests) & " ROM tests passed" severity note;
    else
      report "FAIL: " & integer'image(errors) & " of " & integer'image(tests) & " tests failed" severity error;
    end if;
    wait;
  end process;
end sim;