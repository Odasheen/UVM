// =============================================================
// fifo_env.sv  -  环境（把所有组件搭起来并连线）
// 包含：写 agent、读 agent、scoreboard、coverage。
// connect_phase 里把 monitor 的 analysis_port 接到 scoreboard / coverage。
// =============================================================
class fifo_env extends uvm_env;
  `uvm_component_utils(fifo_env)

  fifo_agent      wr_agent;
  fifo_agent      rd_agent;
  fifo_scoreboard sb;
  fifo_coverage   cov;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    wr_agent = fifo_agent::type_id::create("wr_agent", this);
    rd_agent = fifo_agent::type_id::create("rd_agent", this);
    sb       = fifo_scoreboard::type_id::create("sb", this);
    cov      = fifo_coverage::type_id::create("cov", this);

    // 告诉两个 agent 各自的身份
    uvm_config_db#(bit)::set(this, "wr_agent", "is_wr", 1);
    uvm_config_db#(bit)::set(this, "rd_agent", "is_wr", 0);
  endfunction

  function void connect_phase(uvm_phase phase);
    // 写 monitor -> scoreboard 写口 + coverage
    wr_agent.mon.ap.connect(sb.wr_imp);
    wr_agent.mon.ap.connect(cov.analysis_export);
    // 读 monitor -> scoreboard 读口
    rd_agent.mon.ap.connect(sb.rd_imp);
  endfunction
endclass
