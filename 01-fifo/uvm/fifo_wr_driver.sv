// =============================================================
// fifo_wr_driver.sv  -  写驱动器
// 职责：从 sequencer 拿写事务，按 wr_drv_cb 时序把 winc/wdata 打到接口上。
// 这是核心学习点之一：你要把“一个事务”翻译成“具体波形”。
// =============================================================
class fifo_wr_driver extends uvm_driver #(fifo_seq_item);
  `uvm_component_utils(fifo_wr_driver)

  virtual async_fifo_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // 从 config_db 取 virtual interface（学习点：config_db 传参）
    if (!uvm_config_db#(virtual async_fifo_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "wr_driver 没拿到 virtual interface")
  endfunction

  task run_phase(uvm_phase phase);
    // 复位期间先把输出拉低
    vif.wr_drv_cb.winc  <= 0;
    vif.wr_drv_cb.wdata <= 0;
    @(posedge vif.wrst_n);   // 等写域复位释放

    forever begin
      seq_item_port.get_next_item(req);

      // TODO(学习点2)：实现写时序
      //  1) 插入 req.idle_cycles 个空闲拍（winc=0）
      //  2) 如果 wfull==1，要等到不满再写（背压处理）
      //  3) 拉 winc=1 一拍，同时给 wdata=req.wdata
      //  4) 写完拉回 winc=0
      // 提示：用 @(vif.wr_drv_cb); 推进时钟；用 vif.wr_drv_cb.wfull 读满标志

      seq_item_port.item_done();
    end
  endtask
endclass
