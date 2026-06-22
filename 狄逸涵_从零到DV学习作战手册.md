# 狄逸涵 · 从零到 DV 学习作战手册

> 配套文件：《狄逸涵_DV转型项目施工图.md》（具体做哪些项目）
> 本手册解决：**用什么软件 + 从头到尾怎么学**
> 当前环境：已安装 WSL2，直接在 WSL2 的 Ubuntu 里起步，不用装虚拟机

---

## 软件总览（分三层，按需才上，别一开始全装）

| 层 | 软件 | 什么时候用 | 备注 |
|---|---|---|---|
| 第 0 层 | **WSL2 + Ubuntu**（已装） | 全程 | EDA 全在 Linux 跑，面试默认你会 |
| 第 1 层 | **EDA Playground**（网页，免费） | 学 SV/UVM 全程 | 在线挂真实 VCS/Xcelium/Questa，原生支持 UVM，零安装 |
| 第 1 层 | **Icarus Verilog + GTKWave**（WSL2 本地，免费） | 阶段 2 练 Verilog | 跑纯 Verilog/基础仿真、看波形；**不支持 UVM** |
| 第 2 层 | **Questa 免费版** | 项目做大、想本地跑 UVM | 免费版对完整 UVM 有限制，可选；多数人全程留在 EDA Playground |
| 第 3 层 | **VCS + Verdi** | 进公司后 | 业界主力，需正版，学习阶段拿不到不影响 |

> **别用的**：Vivado（FPGA 工具，学 UVM 绕路）、Verilator（免费但不支持 UVM）。仅在"可选项目四 FPGA 原型"时才用 Vivado。

一句话：**学习期 80% 时间只用一个浏览器标签页（EDA Playground）+ WSL2 终端。** 进公司前不为正版工具花一分钱。

---

## 阶段 1 · 搭环境（3–5 天）——现在就做

目标：让工具链转起来，建立"我能让代码跑出波形"的正反馈。**不求懂，只求跑通。**

### 1.1 配置 WSL2 环境（逐条执行）

```bash
# 更新系统
sudo apt update && sudo apt upgrade -y

# 基础工具 + 本地 Verilog 仿真器
sudo apt install -y build-essential git vim make iverilog gtkwave

# 配置 Git（换成你自己的）
git config --global user.name "你的名字"
git config --global user.email "你的邮箱"
git config --global init.defaultBranch main

# 建项目目录结构
mkdir -p ~/ic-dv/{00-env,01-fifo,02-spi,03-dma}
cd ~/ic-dv && git init
```

> GTKWave 是图形界面，新版 WSL2（Windows 11）自带 WSLg，`gtkwave xxx.vcd` 会直接弹窗。若弹不出来，先确认 Windows 已更新到带 WSLg 的版本。

### 1.2 本地跑通第一个 Verilog 仿真（验证工具链）

把下面两个文件存到 `~/ic-dv/00-env/`：

**counter.v**（一个 4 位计数器）
```verilog
module counter(input clk, input rst_n, output reg [3:0] cnt);
  always @(posedge clk or negedge rst_n)
    if (!rst_n) cnt <= 4'd0;
    else        cnt <= cnt + 4'd1;
endmodule
```

**tb.v**（testbench）
```verilog
module tb;
  reg clk = 0, rst_n = 0;
  wire [3:0] cnt;
  counter u_cnt(.clk(clk), .rst_n(rst_n), .cnt(cnt));

  always #5 clk = ~clk;          // 时钟

  initial begin
    $dumpfile("wave.vcd");        // 生成波形文件
    $dumpvars(0, tb);
    #12 rst_n = 1;                // 释放复位
    #100 $finish;
  end
endmodule
```

编译、运行、看波形：
```bash
cd ~/ic-dv/00-env
iverilog -o sim tb.v counter.v   # 编译
vvp sim                          # 运行，生成 wave.vcd
gtkwave wave.vcd                 # 弹出波形窗口，把 cnt 拖进波形区
```

看到 `cnt` 从 0 数到 15 循环 = 工具链活了。

### 1.3 注册 EDA Playground，跑通第一个 UVM hello world

1. 浏览器打开 **edaplayground.com**，注册账号（免费）。
2. 左侧面板：Testbench + Design 选 **SystemVerilog/UVM**，Tools & Simulators 选一个（如 **Synopsys VCS**），勾选 UVM 版本。
3. 从顶部 **Examples → UVM** 里加载任意一个最小示例（或搜 "UVM hello world" 模板粘贴进去）。
4. 点 **Run**，下方看到打印输出；勾选 "Open EPWave after run" 可看波形。

跑通 = 你已经在用业界真实仿真器跑 UVM 了。

### 1.4 练 Linux/vim/Git 基本功（穿插着练）

- Linux：`cd ls pwd mkdir cp mv rm cat grep find` + 管道 `|` + 重定向 `>`
- vim：`i` 插入、`Esc` 退出、`:wq` 保存退出、`dd` 删行、`/` 搜索（够用即可）
- Git：`git add . / git commit -m "msg" / git log / git status`，每做完一点就提交一次

### 阶段 1 打勾清单
- [ ] WSL2 装好 git/vim/make/iverilog/gtkwave
- [ ] Git 配好 name/email
- [ ] 本地用 iverilog 跑通 counter，gtkwave 看到波形
- [ ] 注册 EDA Playground，跑通一个 UVM hello world
- [ ] 会 Git 提交，项目目录已 `git init`

---

## 阶段 2 · 数电 + Verilog 回炉（1–2 周，你有底子，只补盲点）

目标：能熟练写时序逻辑、状态机、FIFO，理解跨时钟域。

- 读物：夏宇闻《Verilog 数字系统设计》——扫盲点，不通读
- 练习（在 WSL2 用 iverilog 本地做）：
  - [ ] 写一个三段式状态机并仿真
  - [ ] 写一个同步 FIFO 并仿真
  - [ ] 理解亚稳态、两级同步器、格雷码（为项目一的异步 FIFO 铺路）

---

## 阶段 3 · SystemVerilog 验证特性（4–6 周，关键）

目标：掌握写 testbench 的 SV 能力。**每学一个特性就在 EDA Playground 写小例子验证，别只看书。**

- 读物：Chris Spear《SystemVerilog for Verification》（标准教材）
- 五个重点：
  - [ ] 类与面向对象（OOP，后面 UVM 的 factory/callback 靠它）
  - [ ] 随机化与约束（`randomize` / `constraint`）
  - [ ] 功能覆盖率（`covergroup` / `coverpoint` / `cross`）
  - [ ] `interface` + clocking block
  - [ ] 虚方法、句柄、`mailbox`/`semaphore`
- 你的优势：有 C/Python 底子，OOP 上手比纯硬件背景的人快

---

## 阶段 4 · UVM 框架（6–8 周，核心）

目标：跑通完整 UVM 链路，搞懂三大易卡机制。**不要读 UVM 库源码。**

- 读物：张强《UVM 实战》（先给完整框架建立整体印象，再抠细节）
- 在线：Verification Academy（UVM Cookbook + 视频）、ChipVerify（基础实用）、Verification Guide
- 必须跑通的全链路：
  - [ ] driver / monitor / sequencer / sequence
  - [ ] scoreboard / agent / env / test
- 三个最容易卡的机制（重点搞懂）：
  - [ ] `config_db` 参数传递
  - [ ] factory override
  - [ ] TLM 通信（`analysis_port` / `uvm_tlm_fifo`）

---

## 阶段 5 · 在项目里把上面全部用掉（对照施工图）

> **学和做是交叉的**：不是阶段 3、4 学完才开始项目一，而是为了做项目一去查 SV/UVM，带着具体目标学，效率高、不易半途而废。

按施工图顺序推进：
- [ ] 项目一：异步 FIFO 的 UVM 验证（2–3 周）
- [ ] 项目二：SPI/APB/RAL（3–4 周）
- [ ] 项目三：AI 增强 DMA/MAC + 回归自动化（6–8 周）——**重仓打磨，这是打 AMD/NVIDIA 的子弹**
- [ ] 可选项目四：FPGA 原型（这里才用 Vivado）

---

## 资源汇总

| 类型 | 资源 |
|---|---|
| 仿真（在线，学 UVM） | EDA Playground（edaplayground.com） |
| 仿真（本地，练 Verilog） | Icarus Verilog + GTKWave（WSL2 apt 安装） |
| SV 教材 | 《SystemVerilog for Verification》（Chris Spear） |
| UVM 教材 | 《UVM 实战》（张强） |
| Verilog 教材 | 《Verilog 数字系统设计》（夏宇闻） |
| 在线学习站 | Verification Academy、ChipVerify、Verification Guide |
| 刷题 | 牛客网 Verilog 篇 |

---

## 一句话路径

**环境（WSL2 + EDA Playground）→ 补 Verilog → 学 SV 验证特性 → 学 UVM → 边学边做三个项目。**

本周唯一任务：完成阶段 1 的五个打勾项。做完，你就正式上路了。
