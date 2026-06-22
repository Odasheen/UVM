module counter(input clk, input rst_n, output reg [3:0] cnt);
  always @(posedge clk or negedge rst_n)
    if (!rst_n) cnt <= 4'd0;
    else        cnt <= cnt + 4'd1;
endmodule