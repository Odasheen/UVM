// =============================================================
// tb_top.sv  -  仿真顶层（module）
// 职责：产生两个时钟、例化接口与 DUT、把 vif 塞进 config_db、run_test。
// EDA Playground 上这是 testbench 面板的最底部内容。
// =============================================================
`timescale 1ns/1ps
module tb_top;
  import uvm_pkg::*;
  import fifo_pkg::*;
  `include "uvm_macros.svh"

  logic wclk = 0, rclk = 0;
  always #5 wclk = ~wclk;   // 写时钟 100MHz
  always #7 rclk = ~rclk;   // 读时钟 ~71MHz（异频，制造 CDC）

  // 接口
  async_fifo_if #(.DSIZE(8)) intf (.wclk(wclk), .rclk(rclk));

  // DUT（黄金 RTL，放在 design 面板）
  async_fifo #(.DSIZE(8), .ASIZE(4)) dut (
    .rdata (intf.rdata),
    .rempty(intf.rempty),
    .rinc  (intf.rinc),
    .rclk  (rclk),
    .rrst_n(intf.rrst_n),
    .wfull (intf.wfull),
    .wdata (intf.wdata),
    .winc  (intf.winc),
    .wclk  (wclk),
    .wrst_n(intf.wrst_n)
  );

  // 复位：两个域分别复位再释放
  initial begin
    intf.wrst_n = 0; intf.rrst_n = 0;
    intf.winc = 0; intf.wdata = 0; intf.rinc = 0;
    repeat (4) @(posedge wclk);
    intf.wrst_n = 1;
    repeat (4) @(posedge rclk);
    intf.rrst_n = 1;
  end

  // 把接口交给 UVM（学习点：config_db 顶层 set，组件里 get）
  initial begin
    uvm_config_db#(virtual async_fifo_if)::set(null, "*", "vif", intf);
    run_test("fifo_smoke_test");
  end

  // 波形
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_top);
  end
endmodule
