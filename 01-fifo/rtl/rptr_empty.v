// =============================================================
// rptr_empty.v  -  读指针生成 + 空标志
// 二进制指针做加法、转格雷码跨域；空 = 读格雷指针 == 同步过来的写指针
// =============================================================
module rptr_empty #(
  parameter ASIZE = 4
)(
  output reg             rempty,
  output [ASIZE-1:0]     raddr,     // 存储器物理地址
  output reg [ASIZE:0]   rptr,      // 格雷码读指针（送到写域）
  input  [ASIZE:0]       rq2_wptr,  // 同步过来的写指针
  input                  rinc,
  input                  rclk,
  input                  rrst_n
);
  reg  [ASIZE:0] rbin;              // 二进制读指针
  wire [ASIZE:0] rgraynext, rbinnext;
  wire           rempty_val;

  // 二进制与格雷指针寄存器
  always @(posedge rclk or negedge rrst_n)
    if (!rrst_n) {rbin, rptr} <= 0;
    else         {rbin, rptr} <= {rbinnext, rgraynext};

  assign raddr     = rbin[ASIZE-1:0];
  assign rbinnext  = rbin + (rinc & ~rempty);
  assign rgraynext = (rbinnext >> 1) ^ rbinnext;   // 二进制 -> 格雷

  // 空：下一拍读格雷指针等于同步过来的写指针
  assign rempty_val = (rgraynext == rq2_wptr);

  always @(posedge rclk or negedge rrst_n)
    if (!rrst_n) rempty <= 1'b1;
    else         rempty <= rempty_val;

endmodule
