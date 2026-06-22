// =============================================================
// fifo_monitor.sv  -  监视器（写域/读域共用，用 is_wr 区分）
// 职责：被动观察接口波形，把“真实发生的读/写”打包成事务，
//       通过 analysis_port 广播给 scoreboard 和 coverage。
// 这是核心学习点：monitor 不驱动信号，只“看”。
// =============================================================
class fifo_monitor extends uvm_monitor;
  `uvm_component_utils(fifo_monitor)

  virtual async_fifo_if vif;
  bit is_wr;   // 1=写域监视器，0=读域监视器（build 时由 config_db 设）

  uvm_analysis_port #(fifo_seq_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual async_fifo_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "monitor 没拿到 virtual interface")
    void'(uvm_config_db#(bit)::get(this, "", "is_wr", is_wr));
  endfunction

  task run_phase(uvm_phase phase);
    if (is_wr) mon_write();
    else       mon_read();
  endtask

  // 监视写域：每拍若 winc==1 且 wfull==0，说明一个数真的写进去了
  task mon_write();
    fifo_seq_item tr;
    @(posedge vif.wrst_n);
    forever begin
      @(vif.wr_mon_cb);
      // TODO(学习点4)：当 winc==1 且 wfull==0 时，
      //   new 一个 tr，dir=WRITE，tr.wdata = vif.wr_mon_cb.wdata，
      //   然后 ap.write(tr); 广播出去
    end
  endtask

  // 监视读域：每拍若 rinc==1 且 rempty==0，说明一个数真的被读出来了
  task mon_read();
    fifo_seq_item tr;
    @(posedge vif.rrst_n);
    forever begin
      @(vif.rd_mon_cb);
      // TODO(学习点5)：当 rinc==1 且 rempty==0 时，
      //   new 一个 tr，dir=READ，tr.rdata = vif.rd_mon_cb.rdata，
      //   然后 ap.write(tr); 广播出去
      // 注意：本设计是组合读，rdata 与 rinc 同拍有效
    end
  endtask
endclass
