// =============================================================
// async_fifo_if.sv  -  接口（连接 DUT 与 UVM 环境）
// 异步 FIFO 有两个时钟域，所以接口里两套时钟/复位都带上。
// driver/monitor 通过 virtual interface 访问这些信号。
// 这个文件基本是“完成态”，你只需理解，不用大改。
// =============================================================
interface async_fifo_if #(parameter DSIZE = 8) (
  input logic wclk,
  input logic rclk
);
  // 写域
  logic              wrst_n;
  logic              winc;
  logic [DSIZE-1:0]  wdata;
  logic              wfull;
  // 读域
  logic              rrst_n;
  logic              rinc;
  logic [DSIZE-1:0]  rdata;
  logic              rempty;

  // 写时钟域 clocking block（driver 用 driver_cb，monitor 用 mon_cb）
  clocking wr_drv_cb @(posedge wclk);
    default input #1step output #1;
    output winc, wdata;
    input  wfull;
  endclocking

  clocking wr_mon_cb @(posedge wclk);
    default input #1step;
    input winc, wdata, wfull;
  endclocking

  // 读时钟域 clocking block
  clocking rd_drv_cb @(posedge rclk);
    default input #1step output #1;
    output rinc;
    input  rdata, rempty;
  endclocking

  clocking rd_mon_cb @(posedge rclk);
    default input #1step;
    input rinc, rdata, rempty;
  endclocking
endinterface
