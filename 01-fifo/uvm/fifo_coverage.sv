// =============================================================
// fifo_coverage.sv  -  功能覆盖率收集器
// 订阅 monitor 广播，采样满/空/将满/将空等边界状态。
// 覆盖率闭环是“含金量三条线”之一，面试必问。
// =============================================================
class fifo_coverage extends uvm_subscriber #(fifo_seq_item);
  `uvm_component_utils(fifo_coverage)

  virtual async_fifo_if vif;
  fifo_seq_item tr;

  // TODO(学习点9)：定义功能覆盖项
  // 提示：covergroup 里采样 wfull / rempty，以及“将满/将空”（需从指针差推算）。
  covergroup cg_flags;
    option.per_instance = 1;
    cp_wfull:  coverpoint vif.wfull   { bins full0 = {0}; bins full1 = {1}; }
    cp_rempty: coverpoint vif.rempty  { bins emp0  = {0}; bins emp1  = {1}; }
    // TODO：加 cross、加“将满/将空”、加“复位中读写”等覆盖点
    // cx: cross cp_wfull, cp_rempty;
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    cg_flags = new();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual async_fifo_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "coverage 没拿到 virtual interface")
  endfunction

  // 每收到一个事务就采样一次（也可以改成在时钟边沿持续采样）
  function void write(fifo_seq_item t);
    tr = t;
    cg_flags.sample();
  endfunction
endclass
