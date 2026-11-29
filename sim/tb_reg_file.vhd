-- tb_reg_file.vhd : self-checking testbench for the register file
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.cpu_pkg.all;

entity tb_reg_file is
end tb_reg_file;

architecture sim of tb_reg_file is
  signal clk     : std_logic := '0';
  signal rst     : std_logic := '0';
  signal we      : std_logic := '0';
  signal waddr   : reg_sel_t := "00";
  signal wdata   : word_t    := (others => '0');
  signal raddr_a : reg_sel_t := "00";
  signal raddr_b : reg_sel_t := "00";
  signal rdata_a : word_t;
  signal rdata_b : word_t;
  signal done    : boolean := false;

  constant T : time := 10 ns;   -- clock period
begin
  dut : entity work.reg_file
    port map (clk => clk, rst => rst, we => we, waddr => waddr, wdata => wdata,
              raddr_a => raddr_a, raddr_b => raddr_b,
              rdata_a => rdata_a, rdata_b => rdata_b);

  -- clock: toggles every 5 ns until the test is done
  clk <= not clk after T/2 when not done else '0';

  process
    variable errors : integer := 0;
    variable tests  : integer := 0;

    -- check one read port against an expected value
    procedure check (name : string; got, exp : word_t) is
    begin
      tests := tests + 1;
      if got /= exp then
        report name & " FAILED: got " & integer'image(to_integer(unsigned(got)))
               & ", expected " & integer'image(to_integer(unsigned(exp)))
               severity error;
        errors := errors + 1;
      end if;
    end procedure;

    -- write one register, wait for the clock edge
    procedure write_reg (r : reg_sel_t; v : word_t) is
    begin
      waddr <= r; wdata <= v; we <= '1';
      wait until rising_edge(clk);
      wait for 1 ns;
      we <= '0';
    end procedure;

  begin
    -- 1. reset: all registers become 0
    rst <= '1';
    wait until rising_edge(clk);
    wait for 1 ns;
    rst <= '0';
    raddr_a <= "00"; raddr_b <= "11"; wait for 1 ns;
    check("reset R0", rdata_a, x"00");
    check("reset R3", rdata_b, x"00");

    -- 2. write a different value into each register
    write_reg("00", x"11");
    write_reg("01", x"22");
    write_reg("10", x"33");
    write_reg("11", x"44");

    -- 3. read every register on both ports
    raddr_a <= "00"; raddr_b <= "01"; wait for 1 ns;
    check("R0 on port A", rdata_a, x"11");
    check("R1 on port B", rdata_b, x"22");
    raddr_a <= "10"; raddr_b <= "11"; wait for 1 ns;
    check("R2 on port A", rdata_a, x"33");
    check("R3 on port B", rdata_b, x"44");

    -- 4. both ports reading the same register
    raddr_a <= "01"; raddr_b <= "01"; wait for 1 ns;
    check("R1 on both A", rdata_a, x"22");
    check("R1 on both B", rdata_b, x"22");

    -- 5. we = '0': no write must happen
    waddr <= "00"; wdata <= x"FF"; we <= '0';
    wait until rising_edge(clk);
    wait for 1 ns;
    raddr_a <= "00"; wait for 1 ns;
    check("R0 unchanged when we=0", rdata_a, x"11");

    -- 6. overwrite one register, others must keep their values
    write_reg("10", x"AB");
    raddr_a <= "10"; raddr_b <= "11"; wait for 1 ns;
    check("R2 overwritten", rdata_a, x"AB");
    check("R3 untouched", rdata_b, x"44");

    -- 7. reset again clears everything
    rst <= '1';
    wait until rising_edge(clk);
    wait for 1 ns;
    rst <= '0';
    raddr_a <= "01"; raddr_b <= "10"; wait for 1 ns;
    check("R1 after 2nd reset", rdata_a, x"00");
    check("R2 after 2nd reset", rdata_b, x"00");

    if errors = 0 then
      report "PASS: all " & integer'image(tests) & " register file tests passed" severity note;
    else
      report "FAIL: " & integer'image(errors) & " of " & integer'image(tests)
             & " tests failed" severity error;
    end if;
    done <= true;
    wait;
  end process;
end sim;