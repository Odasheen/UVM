// =============================================================
// async_fifo.v  -  顶层异步 FIFO（黄金 DUT，已验证正确）
// 经典 Clifford Cummings 结构：格雷码指针 + 两级同步器
// 参数：DSIZE 数据位宽，ASIZE 地址位宽（深度 = 2^ASIZE）
// 默认 8 位宽、16 深
// =============================================================
module async_fifo #(
  parameter DSIZE = 8,
  parameter ASIZE = 4
)(
  // 读时钟域
  output [DSIZE-1:0] rdata,    // 读出数据
  output             rempty,   // 空标志
  input              rinc,     // 读使能
  input              rclk,     // 读时钟
  input              rrst_n,   // 读域复位（低有效）
  // 写时钟域
  output             wfull,    // 满标志
  input  [DSIZE-1:0] wdata,    // 写入数据
  input              winc,     // 写使能
  input              wclk,     // 写时钟
  input              wrst_n    // 写域复位（低有效）
);

  wire [ASIZE-1:0] waddr, raddr;        // 存储器物理地址（二进制）
  wire [ASIZE:0]   wptr,  rptr;         // 格雷码指针（多 1 位用于绕回判断）
  wire [ASIZE:0]   wq2_rptr, rq2_wptr;  // 跨时钟域同步后的对侧指针

  // 读指针 -> 写时钟域（判满用）
  sync_r2w #(ASIZE) u_sync_r2w (
    .wq2_rptr(wq2_rptr), .rptr(rptr), .wclk(wclk), .wrst_n(wrst_n));

  // 写指针 -> 读时钟域（判空用）
  sync_w2r #(ASIZE) u_sync_w2r (
    .rq2_wptr(rq2_wptr), .wptr(wptr), .rclk(rclk), .rrst_n(rrst_n));

  // 双口存储
  fifo_mem #(DSIZE, ASIZE) u_fifo_mem (
    .rdata(rdata), .wdata(wdata), .waddr(waddr), .raddr(raddr),
    .wclken(winc), .wfull(wfull), .wclk(wclk));

  // 读指针 + 空标志生成
  rptr_empty #(ASIZE) u_rptr_empty (
    .rempty(rempty), .raddr(raddr), .rptr(rptr),
    .rq2_wptr(rq2_wptr), .rinc(rinc), .rclk(rclk), .rrst_n(rrst_n));

  // 写指针 + 满标志生成
  wptr_full #(ASIZE) u_wptr_full (
    .wfull(wfull), .waddr(waddr), .wptr(wptr),
    .wq2_rptr(wq2_rptr), .winc(winc), .wclk(wclk), .wrst_n(wrst_n));

endmodule
