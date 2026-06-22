// =============================================================
// fifo_sequences.sv  -  激励序列
// 写序列：连续产生 N 个写事务；读序列：连续产生 N 个读事务。
// virtual sequence 协调读写两侧（高级，先把单侧跑通）。
// =============================================================

// ---------- 写序列 ----------
class fifo_wr_seq extends uvm_sequence #(fifo_seq_item);
  `uvm_object_utils(fifo_wr_seq)
  rand int unsigned n = 20;

  function new(string name = "fifo_wr_seq");
    super.new(name);
  endfunction

  task body();
    repeat (n) begin
      `uvm_do_with(req, { dir == fifo_seq_item::WRITE; })
      // TODO(学习点6)：如需定向场景（如连续满写），可在这里加 with 约束
    end
  endtask
endclass

// ---------- 读序列 ----------
class fifo_rd_seq extends uvm_sequence #(fifo_seq_item);
  `uvm_object_utils(fifo_rd_seq)
  rand int unsigned n = 20;

  function new(string name = "fifo_rd_seq");
    super.new(name);
  endfunction

  task body();
    repeat (n) begin
      `uvm_do_with(req, { dir == fifo_seq_item::READ; })
    end
  endtask
endclass

// ---------- virtual sequence（协调读写，进阶） ----------
// TODO(学习点7-进阶)：写一个 vseq，在两个 sequencer 上 fork 出
// 写序列与读序列，制造“写快于读 / 读快于写 / 同速”三种工况。
