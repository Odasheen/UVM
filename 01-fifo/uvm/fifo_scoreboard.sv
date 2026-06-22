// =============================================================
// fifo_scoreboard.sv  -  记分板（参考模型 + 比对）
// 思路：写 monitor 来的数据 push 进一个 SV 队列（软件 FIFO 参考模型）；
//       读 monitor 来的数据，从队列 pop 出期望值，逐个比对。
// 这是验证“正确性”的核心，也是你 debug 故事的来源。
// =============================================================
`uvm_analysis_imp_decl(_wr)
`uvm_analysis_imp_decl(_rd)

class fifo_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(fifo_scoreboard)

  // 两个独立 analysis_imp，分别收写/读 monitor
  uvm_analysis_imp_wr #(fifo_seq_item, fifo_scoreboard) wr_imp;
  uvm_analysis_imp_rd #(fifo_seq_item, fifo_scoreboard) rd_imp;

  bit [7:0] ref_q[$];   // 软件参考 FIFO
  int       n_wr, n_rd, n_err;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    wr_imp = new("wr_imp", this);
    rd_imp = new("rd_imp", this);
  endfunction

  // 写 monitor 回调：入队
  function void write_wr(fifo_seq_item tr);
    ref_q.push_back(tr.wdata);
    n_wr++;
  endfunction

  // 读 monitor 回调：出队比对
  function void write_rd(fifo_seq_item tr);
    bit [7:0] exp;
    n_rd++;
    // TODO(学习点8)：实现比对
    //  1) 若 ref_q 为空却来了读数据 -> underflow 错误，`uvm_error
    //  2) exp = ref_q.pop_front();
    //  3) 若 exp !== tr.rdata -> 数据不匹配，n_err++，`uvm_error
    //     否则 `uvm_info 打印 PASS
  endfunction

  // 收尾自检：跑完后队列应清空（写=读），否则有残留/丢数
  function void check_phase(uvm_phase phase);
    if (ref_q.size() != 0)
      `uvm_warning("SB", $sformatf("结束时参考队列还剩 %0d 个未读", ref_q.size()))
    `uvm_info("SB", $sformatf("写=%0d 读=%0d 错误=%0d", n_wr, n_rd, n_err), UVM_LOW)
  endfunction
endclass
