// =============================================================
// fifo_seq_item.sv  -  事务对象（一次读或一次写的激励单元）
// 这是 UVM 数据流的“原子”，driver 拿它去打波形，monitor 拿它回报。
// =============================================================
class fifo_seq_item extends uvm_sequence_item;

  // 方向：写事务还是读事务
  typedef enum {WRITE, READ} dir_e;
  rand dir_e            dir;

  // 写事务用：写入数据
  rand bit [7:0]        wdata;

  // 读事务回报用（monitor 填）：读回数据
  bit [7:0]             rdata;

  // 随机空闲拍数（让激励更真实，制造不同读写速率）
  rand int unsigned     idle_cycles;

  `uvm_object_utils_begin(fifo_seq_item)
    `uvm_field_enum(dir_e, dir, UVM_ALL_ON)
    `uvm_field_int(wdata,       UVM_ALL_ON)
    `uvm_field_int(rdata,       UVM_ALL_ON)
    `uvm_field_int(idle_cycles, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "fifo_seq_item");
    super.new(name);
  endfunction

  // TODO(学习点1)：加约束。例如 idle_cycles 范围、按方向约束等。
  constraint c_idle { idle_cycles inside {[0:3]}; }

endclass
