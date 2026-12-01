-- pc.vhd : 8-bit program counter
--   rst     = 1 : PC <- 0
--   pc_load = 1 : PC <- d        (jump; has priority over increment)
--   pc_inc  = 1 : PC <- PC + 1   (next instruction)
--   both 0      : PC keeps its value

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.cpu_pkg.all;

entity pc is
  port ( clk     : in  std_logic;
         rst     : in  std_logic;   -- synchronous reset
         pc_inc  : in  std_logic;   -- step to the next instruction
         pc_load : in  std_logic;   -- load a jump address
         d       : in  addr_t;      -- jump address (from IR[7:0])
         q       : out addr_t );    -- current PC, goes to the ROM address
end pc;

architecture behavioral of pc is
  signal count : unsigned(ADDR_WIDTH-1 downto 0) := (others => '0');
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        count <= (others => '0');
      elsif pc_load = '1' then
        count <= unsigned(d);
      elsif pc_inc = '1' then
        count <= count + 1;          -- 255 + 1 wraps to 0
      end if;
    end if;
  end process;

  q <= std_logic_vector(count);      -- an out port cannot be read, so we keep 'count' inside
end behavioral;