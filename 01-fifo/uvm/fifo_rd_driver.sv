// =============================================================
// fifo_rd_driver.sv  -  读驱动器
// 职责：从 sequencer 拿读事务，按 rd_drv_cb 时序拉 rinc 去读数据。
// 注意空标志 rempty 的背压：空的时候不能读。
// =============================================================
class fifo_rd_driver extends uvm_driver #(fifo_seq_item);
  `uvm_component_utils(fifo_rd_driver)

  virtual async_fifo_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual async_fifo_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "rd_driver 没拿到 virtual interface")
  endfunction

  task run_phase(uvm_phase phase);
    vif.rd_drv_cb.rinc <= 0;
    @(posedge vif.rrst_n);   // 等读域复位释放

    forever begin
      seq_item_port.get_next_item(req);

      // TODO(学习点3)：实现读时序
      //  1) 插入 req.idle_cycles 个空闲拍（rinc=0）
      //  2) 如果 rempty==1，要等到非空再读（背压处理）
      //  3) 拉 rinc=1 一拍发起读
      //  4) 读完拉回 rinc=0
      // 说明：数据比对交给 monitor + scoreboard，这里只管发读命令

      seq_item_port.item_done();
    end
  endtask
endclass
