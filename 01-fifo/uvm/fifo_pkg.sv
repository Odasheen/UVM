// =============================================================
// fifo_pkg.sv  -  把所有 UVM 类打包，方便 import
// EDA Playground 上：本文件放 testbench 面板顶部，按顺序 include。
// 顺序很重要：被依赖的先 include。
// =============================================================
package fifo_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "fifo_seq_item.sv"
  `include "fifo_sequencer.sv"
  `include "fifo_wr_driver.sv"
  `include "fifo_rd_driver.sv"
  `include "fifo_monitor.sv"
  `include "fifo_agent.sv"
  `include "fifo_sequences.sv"
  `include "fifo_scoreboard.sv"
  `include "fifo_coverage.sv"
  `include "fifo_env.sv"
  `include "fifo_test.sv"
endpackage
