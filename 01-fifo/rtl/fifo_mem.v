// =============================================================
// fifo_mem.v  -  FIFO 双口存储体
// 写口在 wclk 域，读口组合读出（异步读）
// =============================================================
module fifo_mem #(
  parameter DSIZE = 8,
  parameter ASIZE = 4
)(
  output [DSIZE-1:0] rdata,
  input  [DSIZE-1:0] wdata,
  input  [ASIZE-1:0] waddr,
  input  [ASIZE-1:0] raddr,
  input              wclken,   // = winc
  input              wfull,
  input              wclk
);
  localparam DEPTH = 1 << ASIZE;

  reg [DSIZE-1:0] mem [0:DEPTH-1];

  // 组合读：地址变化即出数据
  assign rdata = mem[raddr];

  // 同步写：使能且未满时写入
  always @(posedge wclk)
    if (wclken && !wfull)
      mem[waddr] <= wdata;

endmodule
