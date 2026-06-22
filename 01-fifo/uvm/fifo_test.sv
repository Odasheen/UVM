// =============================================================
// fifo_test.sv  -  测试（顶层场景）
// base_test 建环境；具体 test 启动读写序列。
// 不同 test = 不同场景，这就是“定向 + 随机”用例的落点。
// =============================================================
class fifo_base_test extends uvm_test;
  `uvm_component_utils(fifo_base_test)

  fifo_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = fifo_env::type_id::create("env", this);
  endfunction
endclass

// ---------- 冒烟测试：同时跑写序列和读序列 ----------
class fifo_smoke_test extends fifo_base_test;
  `uvm_component_utils(fifo_smoke_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    fifo_wr_seq wseq;
    fifo_rd_seq rseq;
    phase.raise_objection(this);

    wseq = fifo_wr_seq::type_id::create("wseq");
    rseq = fifo_rd_seq::type_id::create("rseq");
    void'(wseq.randomize() with { n == 30; });
    void'(rseq.randomize() with { n == 30; });

    // 写、读两侧并行启动（各自的 sequencer）
    fork
      wseq.start(env.wr_agent.sqr);
      rseq.start(env.rd_agent.sqr);
    join

    phase.drop_objection(this);
  endtask
endclass

// TODO(学习点10)：再写几个定向 test
//  - 满写测试：写快于读，逼出 wfull
//  - 空读测试：读快于写，逼出 rempty
//  - 复位中读写：run 中途拉低 wrst_n/rrst_n
