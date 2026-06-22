// =============================================================
// tb_async_fifo.v  -  本地冒烟 testbench（纯 Verilog，iverilog 可跑）
// 目的：在碰 UVM 之前，先证明黄金 RTL 自己是对的。
// 做法：写时钟更快，连续写一批数据；读时钟较慢，读回比对。
// 自检：用一个软件 FIFO（队列）做参考模型，逐个比对读出值。
// 注意：这是“快速冒烟”，不是完整验证；完整验证在 uvm/ 里用 UVM 做。
// =============================================================
`timescale 1ns/1ps
module tb_async_fifo;

  localparam DSIZE = 8;
  localparam ASIZE = 4;
  localparam DEPTH = 1 << ASIZE;

  // DUT 接口
  reg  [DSIZE-1:0] wdata;
  reg              winc, wclk, wrst_n;
  reg              rinc, rclk, rrst_n;
  wire [DSIZE-1:0] rdata;
  wire             wfull, rempty;

  async_fifo #(DSIZE, ASIZE) dut (
    .rdata(rdata), .rempty(rempty), .rinc(rinc),
    .rclk(rclk), .rrst_n(rrst_n),
    .wfull(wfull), .wdata(wdata), .winc(winc),
    .wclk(wclk), .wrst_n(wrst_n));

  // 两个独立时钟：写 10ns 周期，读 14ns 周期（不同频）
  initial wclk = 0;  always #5 wclk = ~wclk;
  initial rclk = 0;  always #7 rclk = ~rclk;

  // 参考模型：用一个简单队列保存期望被读回的数据
  reg [DSIZE-1:0] model_q [0:1023];
  integer wr_ptr = 0;   // 写入了多少
  integer rd_ptr = 0;   // 读回了多少
  integer errors = 0;

  // ---------------- 写进程 ----------------
  initial begin
    wdata = 0; winc = 0; wrst_n = 0;
    repeat (3) @(posedge wclk);
    wrst_n = 1;
    @(posedge wclk);

    // 连续尝试写 40 个（超过深度，故意触发满，验证背压）
    repeat (40) begin
      @(posedge wclk);
      if (!wfull) begin
        winc  <= 1'b1;
        wdata <= $random;
      end else begin
        winc  <= 1'b0;  // 满了就别写
      end
    end
    @(posedge wclk) winc <= 1'b0;
  end

  // 把“真正写进去”的数据记进参考模型（与 DUT 同一拍判断）
  always @(posedge wclk)
    if (wrst_n && winc && !wfull) begin
      model_q[wr_ptr] = wdata;
      wr_ptr = wr_ptr + 1;
    end

  // ---------------- 读进程 ----------------
  initial begin
    rinc = 0; rrst_n = 0;
    repeat (3) @(posedge rclk);
    rrst_n = 1;
    @(posedge rclk);

    // 持续读，直到读够 40 个有效数据或超时
    while (rd_ptr < 40) begin
      @(posedge rclk);
      if (!rempty) rinc <= 1'b1;
      else         rinc <= 1'b0;
    end
    rinc <= 1'b0;
  end

  // 读比对：rinc 且非空的下一拍，rdata 有效（这里用组合读，当拍即有效）
  always @(posedge rclk)
    if (rrst_n && rinc && !rempty) begin
      if (rdata !== model_q[rd_ptr]) begin
        $display("[%0t] ERROR  idx=%0d  exp=%h  got=%h",
                  $time, rd_ptr, model_q[rd_ptr], rdata);
        errors = errors + 1;
      end else begin
        $display("[%0t] OK     idx=%0d  data=%h", $time, rd_ptr, rdata);
      end
      rd_ptr = rd_ptr + 1;
    end

  // ---------------- 收尾 ----------------
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_async_fifo);
    #4000;
    $display("==================================================");
    if (errors == 0 && rd_ptr >= 1)
      $display("SMOKE TEST PASSED  写入=%0d 读回=%0d 错误=0", wr_ptr, rd_ptr);
    else
      $display("SMOKE TEST FAILED  写入=%0d 读回=%0d 错误=%0d", wr_ptr, rd_ptr, errors);
    $display("==================================================");
    $finish;
  end

endmodule
