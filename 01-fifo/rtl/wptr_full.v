// =============================================================
// wptr_full.v  -  写指针生成 + 满标志
// 满判定：下一拍写格雷指针 == 读指针高两位取反后拼接（绕回判断）
// =============================================================
module wptr_full #(
  parameter ASIZE = 4
)(
  output reg             wfull,
  output [ASIZE-1:0]     waddr,     // 存储器物理地址
  output reg [ASIZE:0]   wptr,      // 格雷码写指针（送到读域）
  input  [ASIZE:0]       wq2_rptr,  // 同步过来的读指针
  input                  winc,
  input                  wclk,
  input                  wrst_n
);
  reg  [ASIZE:0] wbin;              // 二进制写指针
  wire [ASIZE:0] wgraynext, wbinnext;
  wire           wfull_val;

  always @(posedge wclk or negedge wrst_n)
    if (!wrst_n) {wbin, wptr} <= 0;
    else         {wbin, wptr} <= {wbinnext, wgraynext};

  assign waddr     = wbin[ASIZE-1:0];
  assign wbinnext  = wbin + (winc & ~wfull);
  assign wgraynext = (wbinnext >> 1) ^ wbinnext;   // 二进制 -> 格雷

  // 满：下一拍写格雷指针 等于 读格雷指针(高两位取反) —— 绕了一圈追上
  assign wfull_val = (wgraynext ==
                      {~wq2_rptr[ASIZE:ASIZE-1], wq2_rptr[ASIZE-2:0]});

  always @(posedge wclk or negedge wrst_n)
    if (!wrst_n) wfull <= 1'b0;
    else         wfull <= wfull_val;

endmodule
