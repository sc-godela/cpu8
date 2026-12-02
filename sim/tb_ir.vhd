-- tb_ir.vhd : self-checking for the instruction register

library ieee;
use ieee.std_logic_1164.all;
use work.cpu_pkg.all;

entity tb_ir is
end tb_ir;

architecture sim of tb_ir is
  signal clk   : std_logic := '0';
  signal rst   : std_logic := '0';
  signal ir_load   : std_logic := '0';
  signal d     : instr_t := (others => '0');
  signal opcode  : opcode_t;
  signal rd, rs  : reg_sel_t;
  signal imm     : word_t;
  signal done    : boolean := false;
  constant T     : time := 10 ns;
begin
  dut : entity work.ir
    port map (clk => clk,rst => rst, ir_load => ir_load, d => d, opcode => opcode, rd=>rd, rs => rs, imm => imm);
  
  clk <= not clk after T/2 when not done else '0';
  
  process
    variable errors, tests : integer := 0;
    
    procedure tick is 
    begin 
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;
    
     -- compare all four fields at once
    procedure check (name : string; e_op : opcode_t; e_rd, e_rs : reg_sel_t; e_imm : word_t) is
    begin
      tests := tests + 1;
      if opcode /= e_op or rd /= e_rd or rs /= e_rs or imm /= e_imm then
        report name & " FAILED" severity error;
        errors := errors + 1;
      end if;
    end procedure;
  begin
    rst <= '1'; tick; rst <= '0';
    check("reset gives NOP", "0000", "00", "00", x"00");

    d <= x"4600"; ir_load <= '1'; tick; ir_load <= '0';      -- ADD R1, R2
    check("ADD R1,R2", OP_ADD, "01", "10", x"00");

    d <= x"3405"; ir_load <= '1'; tick; ir_load <= '0';      -- LDI R1, 5
    check("LDI R1,5", OP_LDI, "01", "00", x"05");

    d <= x"F000"; tick;                                       -- ir_load = 0
    check("hold when ir_load = 0", OP_LDI, "01", "00", x"05");

    d <= x"2C10"; ir_load <= '1'; tick; ir_load <= '0';      -- STORE R3, 16
    check("STORE R3,16", OP_STORE, "11", "00", x"10");

    rst <= '1'; tick; rst <= '0';
    check("reset again", "0000", "00", "00", x"00");

    if errors = 0 then
      report "PASS: all " & integer'image(tests) & " IR tests passed" severity note;
    else
      report "FAIL: " & integer'image(errors) & " of " & integer'image(tests) & " tests failed" severity error;
    end if;
    done <= true;
    wait;
  end process;
end sim;