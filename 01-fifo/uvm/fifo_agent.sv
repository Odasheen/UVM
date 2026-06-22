// =============================================================
// fifo_agent.sv  -  agent（写域、读域各例化一个，用 is_wr 区分）
// 一个 agent = sequencer + driver + monitor 的打包。
// 这里 build_phase 根据 is_wr 选择 wr_driver 还是 rd_driver。
// 基本是完成态，理解结构即可。
// =============================================================
class fifo_agent extends uvm_agent;
  `uvm_component_utils(fifo_agent)

  bit is_wr = 1;                    // 1=写 agent，0=读 agent
  fifo_sequencer  sqr;
  uvm_driver #(fifo_seq_item) drv;  // 用基类句柄，运行时指向 wr/rd 具体类型
  fifo_monitor    mon;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    void'(uvm_config_db#(bit)::get(this, "", "is_wr", is_wr));

    sqr = fifo_sequencer::type_id::create("sqr", this);
    mon = fifo_monitor::type_id::create("mon", this);
    // 把 is_wr 透传给 monitor
    uvm_config_db#(bit)::set(this, "mon", "is_wr", is_wr);

    if (is_wr) drv = fifo_wr_driver::type_id::create("drv", this);
    else       drv = fifo_rd_driver::type_id::create("drv", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    drv.seq_item_port.connect(sqr.seq_item_export);
  endfunction
endclass
