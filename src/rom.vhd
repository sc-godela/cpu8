--  rom.vhd : 256 x 16 bit program ROM (combinational read)
--    The Program : add 3+2+1 in a loop, store the sum at RAM[16],
--    load it back into R3, invert R1, then Halt.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.cpu_pkg.all;

entity rom is 
  port ( addr : in addr_t;
         data : out instr_t);
end rom;

architecture behavioral of rom is
  type rom_t is array (0 to 255) of instr_t;
  constant PROGRAM : rom_t := (
    --             opcode Rd Rs addr/imm
    0  => x"3003",  -- LDI R0, 3    counter = 3
    1  => x"3401",  -- LDI R1, 1    step =1
    2  => x"3800",  -- LDI   R2, 0     sum     = 0
    3  => x"4800",  -- ADD   R2, R0    loop: sum = sum + counter
    4  => x"5100",  -- SUB   R0, R1    counter = counter - 1  (sets Z)
    5  => x"B007",  -- JZ    7         if counter = 0, leave the loop
    6  => x"A003",  -- JMP   3         otherwise repeat
    7  => x"2810",  -- STORE R2, 16    RAM[16] = sum = 6
    8  => x"1C10",  -- LOAD  R3, 16    R3 = RAM[16] = 6
    9  => x"9400",  -- NOT   R1        R1 = not 1 = 0xFE
    10 => x"0000",  -- NOP
    11 => x"F000",  -- HALT
    others => x"0000"    -- every other address : NOP
    );
  begin
    data <= PROGRAM(to_integer(unsigned(addr)));
end behavioral;