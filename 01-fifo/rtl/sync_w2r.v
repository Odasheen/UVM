// =============================================================
// sync_w2r.v  -  把写指针(wptr)两级同步到读时钟域
// =============================================================
module sync_w2r #(
  parameter ASIZE = 4
)(
  output reg [ASIZE:0] rq2_wptr,  // 第二级输出，供判空使用
  input  [ASIZE:0]     wptr,      // 写时钟域来的格雷码写指针
  input                rclk,
  input                rrst_n
);
  reg [ASIZE:0] rq1_wptr;         // 第一级

  always @(posedge rclk or negedge rrst_n)
    if (!rrst_n) {rq2_wptr, rq1_wptr} <= 0;
    else         {rq2_wptr, rq1_wptr} <= {rq1_wptr, wptr};

endmodule
