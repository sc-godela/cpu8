-- reg_file.vhd : 4 x 8-bit register file (R0..R3)
--   1 write port  (synchronous: happens on the rising clock edge)
--   2 read ports  (asynchronous: output changes as soon as the address does)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.cpu_pkg.all;

entity reg_file is
  port ( clk     : in  std_logic;
         rst     : in  std_logic;    -- synchronous reset: clears all registers
         we      : in  std_logic;    -- write enable: '1' = write on this clock edge
         waddr   : in  reg_sel_t;    -- which register to write
         wdata   : in  word_t;       -- value to write
         raddr_a : in  reg_sel_t;    -- read port A: which register
         raddr_b : in  reg_sel_t;    -- read port B: which register
         rdata_a : out word_t;       -- read port A: value
         rdata_b : out word_t );     -- read port B: value
end reg_file;

architecture behavioral of reg_file is
  type reg_array_t is array (0 to 3) of word_t;          -- 4 registers of 8-bits
  signal regs : reg_array_t := (others =>( others=>'0'));
  begin
    -- write: only on the rising clock edge, only when we ='1'
    process(clk)
      begin
        if rising_edge(clk) then
          if rst = '1' then
            regs <= (others=> (others => '0'));
          elsif we = '1' then
            regs(to_integer(unsigned(waddr))) <= wdata;
          end if;
        end if;
    end process;
    
  -- read: plain combinational lookups (no clock)
  rdata_a <= regs(to_integer(unsigned(raddr_a)));
  rdata_b <= regs(to_integer(unsigned(raddr_b)));
end behavioral;