-- ir.vhd : 16-bit instruction register, spilt its fields
-- instruction format : [15:0] opcode | [11:10] Rd | {9:8] Rs | [7:0] addr/imm

library ieee;
use ieee.std_logic_1164.all;
use work.cpu_pkg.all;

entity ir is 
  port( clk   : in std_logic;
        rst   : in std_logic;
        ir_load   : in std_logic;   -- '1' = copy d into the register on the edge
        d     : in instr_t;  -- instruction from the ROM
        opcode  : out opcode_t;  -- bits 15..12
        rd    : out reg_sel_t;  -- bits 11 10 destination register
        rs    : out reg_sel_t;  -- bits  9 8  source register
        imm   : out word_t );   -- bits  7......0  address or immediate value
end ir;

architecture behavioral of ir is
  signal instr : instr_t := (others => '0');
  begin
    process(clk)
    begin
      if rising_edge(clk) then
        if rst = '1' then 
          instr <= (others => '0');    -- 0000 = NOP
        elsif ir_load = '1' then
          instr <= d;
        end if;
      end if;
    end process;
    
    -- splitting into fields is only wiring : no logic is generated here
    opcode <= instr(15 downto 12);
    rd     <= instr(11 downto 10);
    rs     <= instr(9 downto 8);
    imm    <= instr(7 downto 0);
end behavioral;