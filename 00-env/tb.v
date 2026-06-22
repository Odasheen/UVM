module tb;
  reg clk = 0, rst_n = 0;
  wire [3:0] cnt;
  counter u_cnt(.clk(clk), .rst_n(rst_n), .cnt(cnt));

  always #5 clk = ~clk;          // 时钟

  initial begin
    $dumpfile("wave.vcd");        // 生成波形文件
    $dumpvars(0, tb);
    #12 rst_n = 1;                // 释放复位
    #100 $finish;
  end
endmodule