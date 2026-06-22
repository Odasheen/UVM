// =============================================================
// sync_r2w.v  -  把读指针(rptr)两级同步到写时钟域
// 两级触发器降低亚稳态概率（CDC 关键）
// =============================================================
module sync_r2w #(
  parameter ASIZE = 4
)(
  output reg [ASIZE:0] wq2_rptr,  // 第二级输出，供判满使用
  input  [ASIZE:0]     rptr,      // 读时钟域来的格雷码读指针
  input                wclk,
  input                wrst_n
);
  reg [ASIZE:0] wq1_rptr;         // 第一级

  always @(posedge wclk or negedge wrst_n)
    if (!wrst_n) {wq2_rptr, wq1_rptr} <= 0;
    else         {wq2_rptr, wq1_rptr} <= {wq1_rptr, rptr};

endmodule
