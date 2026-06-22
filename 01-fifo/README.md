# 项目一 · 异步 FIFO 的 UVM 验证 —— 详细学习指南

> 配套：《狄逸涵_DV转型项目施工图.md》项目一 + 《从零到DV学习作战手册》阶段 3–5
> 本指南解决：**这个项目从头到尾每一步具体做什么、怎么跑、怎么算过关**
> 你的现状：已跑通 `00-env/` 的 counter（本地工具链 OK）。下一步就是它。

---

## 0. 一句话定位

你要做的事：**自己写一个异步 FIFO 的 RTL（DUT），再用 SystemVerilog/UVM 搭一套验证环境去把它验明白**，并做到「覆盖率收敛 + 能讲 debug 故事 + 注 bug 能抓住」这三条含金量线。

为什么第一个练它：跨时钟域（CDC）是 DV 面试高频考点，异步 FIFO 一个项目同时压中 **CDC + 覆盖率 + 断言 + scoreboard**，比烂大街的同步 FIFO 高一档。

工具分工（**很重要，别搞混**）：
- **本地 WSL2 + iverilog**：只跑 `tb_rtl/` 的纯 Verilog 冒烟测试，验证 RTL 本身对不对。iverilog **不支持 UVM**。
- **EDA Playground（在线）**：跑 `uvm/` 的整套 UVM 环境。原生支持 UVM，零安装。

---

## 1. 这个文件夹里已经有什么

我已经给你把脚手架搭好了，结构如下。**RTL 是完整可用的黄金参考；UVM 是带 `TODO(学习点N)` 的骨架，核心逻辑留给你填**——填的过程就是学习。

```
01-fifo/
├── README.md            ← 你正在看的指南
├── rtl/                 ← DUT：完整异步 FIFO（已验证，先读懂别改）
│   ├── async_fifo.v       顶层
│   ├── fifo_mem.v         双口存储
│   ├── sync_r2w.v         读指针→写域 两级同步器
│   ├── sync_w2r.v         写指针→读域 两级同步器
│   ├── rptr_empty.v       读指针 + 空标志（格雷码）
│   └── wptr_full.v        写指针 + 满标志（格雷码）
├── tb_rtl/
│   └── tb_async_fifo.v    本地冒烟 TB（纯 Verilog，iverilog 跑）
├── sim/
│   └── Makefile           本地仿真：make / make wave / make clean
└── uvm/                 ← UVM 八件套骨架（在 EDA Playground 跑）
    ├── async_fifo_if.sv   接口（完成态）
    ├── fifo_seq_item.sv   事务对象
    ├── fifo_sequencer.sv  sequencer（typedef）
    ├── fifo_wr_driver.sv  写驱动   ← TODO 学习点2
    ├── fifo_rd_driver.sv  读驱动   ← TODO 学习点3
    ├── fifo_monitor.sv    监视器   ← TODO 学习点4、5
    ├── fifo_agent.sv      agent（完成态）
    ├── fifo_sequences.sv  序列     ← TODO 学习点6、7
    ├── fifo_scoreboard.sv 记分板   ← TODO 学习点8
    ├── fifo_coverage.sv   覆盖率   ← TODO 学习点9
    ├── fifo_env.sv        环境（完成态）
    ├── fifo_test.sv       测试     ← TODO 学习点10
    ├── fifo_pkg.sv        打包
    ├── tb_top.sv          仿真顶层
    └── RUN_ON_EDA.md      ★ 怎么在 EDA Playground 跑，先看它
```

---

## 2. 前置知识（最小够用，别等学完再动手）

施工图原则：**边做边查，带着具体目标学，效率最高**。下面是「卡到才补」的清单，不是「先全学完」。

碰到 driver/monitor 时补：SV 的 **class/OOP、virtual interface、clocking block**。
碰到 sequence 时补：**`uvm_do` 宏、约束随机 `randomize/constraint`**。
碰到 scoreboard 时补：**analysis_port / analysis_imp、SV 队列 `[$]`**。
碰到 coverage 时补：**covergroup / coverpoint / cross / bins**。
最容易卡的三个 UVM 机制（重点搞懂，施工图也点名了）：**`config_db` 传参、factory override、TLM 通信**。

教材就两本，都不要通读，当字典查：
- Chris Spear《SystemVerilog for Verification》——查 SV 语法
- 张强《UVM 实战》——查 UVM 框架
- 在线：ChipVerify（最实用）、Verification Academy UVM Cookbook

---

## 3. 里程碑路线图（M0→M7，按顺序推）

> 总工期参考施工图：**2–3 周**。前几个里程碑快，M4 之后才是肉。
> 每过一个里程碑就 `git commit` 一次，留下成长轨迹。

| 里程碑 | 目标 | 在哪跑 | 验收标准 |
|---|---|---|---|
| M0 | 读懂黄金 RTL | 看代码 | 能口述格雷码/两级同步器为什么能防 CDC |
| M1 | 本地冒烟跑通 RTL | WSL iverilog | `make` 打印 SMOKE TEST PASSED，波形正常 |
| M2 | EDA Playground 跑通最小 UVM | 在线 | 一个 UVM hello-world 能 Run 出 UVM_INFO |
| M3 | 填 driver，能打波形 | 在线 | EPWave 看到 winc/wdata/rinc 真的在动 |
| M4 | 填 monitor + scoreboard | 在线 | 自检通过：写=读、错误=0 |
| M5 | 填 coverage，收敛≥95% | 在线 | 功能覆盖率 ≥95%，代码覆盖率达标 |
| M6 | 注入 3 个 bug 全抓到 | 在线 | 每个 bug 都让 scoreboard/断言报错 |
| M7 | 缝 AI + 写简历 | 在线+本地 | LLM 生成边界用例闭环，简历填上真实数字 |

---

### M0 · 读懂黄金 RTL（半天）

先**只读不改** `rtl/`，对照施工图的接口信号 `wclk/wrst_n/winc/wdata/wfull` 与 `rclk/rrst_n/rinc/rdata/rempty`。

要能回答（面试会问）：
- 为什么用**格雷码指针**跨时钟域？（一次只翻 1 位，避免多位同时变化采到中间态）
- 为什么要**两级同步器**？（降低亚稳态传播概率）
- **满**和**空**怎么判？（空：读格雷指针 == 同步过来的写指针；满：写格雷指针 == 读指针高两位取反后拼接，即"绕了一圈追上"）

> 这一步是你 debug 和面试讲故事的根。读不懂就去查《UVM 实战》前面的 FIFO 章节或 Cummings 的经典 paper《Simulation and Synthesis Techniques for Asynchronous FIFO Design》。

---

### M1 · 本地冒烟跑通 RTL（半天）

证明 DUT 本身是对的，再去搭 UVM——否则 UVM 报错你分不清是 DUT 还是 TB 的锅。

```bash
cd ~/ic-dv/01-fifo/sim
make            # 编译+运行，看到 SMOKE TEST PASSED 就过
make wave       # 用 gtkwave 看波形（可选）
```

**验收**：终端打印 `SMOKE TEST PASSED  写入=N 读回=N 错误=0`。
看波形重点：写满时 `wfull` 拉高后 `winc` 被背压；读空时 `rempty` 拉高。

> 卡壳排查：`iverilog -g2012` 已在 Makefile 里；若报 `command not found` 说明工具没装，回手册阶段 1.1 补装 `iverilog gtkwave`。

---

### M2 · EDA Playground 跑通最小 UVM hello-world（半天～1 天）

**先别碰我们的环境**，先用官方最小例子确认你会用 Playground、UVM 能 Run。步骤见 `uvm/RUN_ON_EDA.md` 第一节，或施工图项目一第一个里程碑。

**验收**：Run 后 Log 里出现 `UVM_INFO ... hello`，无 `UVM_FATAL`。
跑通 = 你已经在用业界真实仿真器跑 UVM 了。

---

### M3 · 填两个 driver，让激励真正打到 DUT（2–3 天）

打开 `uvm/fifo_wr_driver.sv` 和 `fifo_rd_driver.sv`，完成 `TODO(学习点2/3)`：把「一个事务」翻译成「具体波形」。

写 driver 要点：
- 复位释放后再驱动；
- 处理**背压**：`wfull` 时不能写、`rempty` 时不能读；
- 用 clocking block（`vif.wr_drv_cb`）推进时钟、驱动信号。

把 `uvm/` 三个文件（接口、包、顶层）按 `RUN_ON_EDA.md` 贴进 Playground，把 `rtl/` 六个文件贴进 Design 面板，Run。

**验收**：EPWave 波形里 `winc/wdata/rinc` 在动，`wfull/rempty` 有正常起伏。此时 scoreboard 还没填，先不看比对结果。

---

### M4 · 填 monitor + scoreboard，建立自检（3–4 天，最关键）

这是验证的心脏。
1. `fifo_monitor.sv`（学习点4、5）：被动观察，**只看不驱动**。写域：`winc && !wfull` 时抓 `wdata`；读域：`rinc && !rempty` 时抓 `rdata`。抓到就 `ap.write(tr)` 广播。
2. `fifo_scoreboard.sv`（学习点8）：写 monitor 的数据 push 进 SV 队列（软件参考 FIFO），读 monitor 的数据 pop 出期望值逐个比对。

**验收**：Log 里 scoreboard `check_phase` 打印 `写=N 读=N 错误=0`，且结束时参考队列残留为 0。这意味着你的 TB「能判对错」了。

> 含金量线①「能讲 debug 故事」就从这里开始攒：跑的过程中大概率会先报错，记录你怎么定位「是 DUT 的 bug 还是 TB 的 bug」——这段经历面试金贵。

---

### M5 · 填 coverage，把覆盖率收敛到 ≥95%（2–3 天）

`fifo_coverage.sv`（学习点9）：定义功能覆盖项。施工图要求至少覆盖：
- **满 / 空 / 将满 / 将空** 四个边界状态；
- **写快于读 / 读快于写 / 读写同速** 三种工况；
- **复位发生在读/写过程中**。

跑出覆盖率报告，看哪些 bin 没命中 → 回到 `fifo_sequences.sv` / `fifo_test.sv` 加定向用例或调随机约束去补。这就是**覆盖率闭环**。

**验收**：功能覆盖率 ≥ 95%，代码覆盖率（line/toggle）达标，且你能讲清「哪条线漏了、怎么补上的」。

> 含金量线②「覆盖率闭环」完成。

---

### M6 · 注入 3 个 bug，证明 TB 有效（1–2 天）

**这一步是碾压自学者的杀招**。把黄金 RTL 复制一份，故意埋 bug，证明你的 TB 抓得住：

建议的 3 个 bug（难度递增）：
1. **改满判定**：把 `wptr_full.v` 的满条件少取反一位 → 会**溢出丢数**，scoreboard 应报数据不匹配或队列异常。
2. **去掉一级同步器**：把 `sync_w2r.v` 改成单级 → CDC 隐患，极端频率比下偶发错。
3. **格雷码转换写错**：把 `rgraynext` 的异或去掉 → 空判定失效，scoreboard 报 underflow。

每个 bug 都要记录：**现象 → 怎么定位 → 哪个检查器（scoreboard/断言）抓到的**。

**验收**：3 个 bug 全部被 TB 抓到（报 `UVM_ERROR`），且你能复述定位过程。
> 含金量线③「注 bug 验证 TB 有效性」完成。三条线齐了，这个项目就「不水」了。

进阶（加分）：在 `uvm/` 里加 **SVA 断言**——空时不能 read、满时不能 write、不丢数据/不重复数据、指针跨域同步正确。断言能更早、更精准地定位 bug。

---

### M7 · 缝 AI + 落地简历（1–2 天）

施工图的招牌打法：**每个项目都塞进 LLM**。第一个项目最易落地的一刀：
- 用 LLM **生成极端读写时序序列**：把接口和约束喂给它，让它产出「最容易触发满/空/绕回」的事务序列，转成 `fifo_sequences.sv` 里的定向用例。
- 进阶：把覆盖率报告喂给 LLM 做**覆盖盲区分析**，让它反推「还该补哪些场景」——这是项目三王牌的预演。

**简历模板**（填进你跑出来的真实数字）：
> 基于 SystemVerilog/UVM 搭建异步 FIFO 验证环境，针对跨时钟域设计格雷码指针与两级同步器；采用约束随机激励 + SVA 断言，功能覆盖率收敛至 __%、代码覆盖率 __%；通过故障注入验证 testbench 有效性（注入 3 个 bug 全部捕获），并引入 LLM 自动生成边界时序用例。

---

## 4. 含金量三条线（验收总闸，缺一即"水项目"）

1. **覆盖率闭环**（M5）：讲清定义了哪些功能覆盖项 → 怎么收敛到 95%+ → 代码覆盖率漏在哪、怎么补。
2. **一个能讲的 debug 故事**（M4/M6）：怎么定位一个失败、怎么判断是 DUT bug 还是 TB bug。
3. **故意注入 bug 验证 TB 有效性**（M6）：自己写 RTL → 埋 bug → 证明 TB 抓得到。

---

## 5. 常见坑（提前避雷）

- **想在本地 iverilog 跑 UVM** → 跑不了，iverilog 不支持 UVM，UVM 一律上 EDA Playground。
- **一次把所有 TODO 全填完再 Run** → 一定崩。按 M3→M4→M5 顺序，每填一块 Run 一次。
- **monitor 里去驱动信号** → monitor 只能看，不能驱动；驱动是 driver 的事。
- **两个时钟同频** → 那就退化成同步 FIFO 了，CDC 的价值没了。`tb_top.sv` 已设成 5ns / 7ns 异频，别改回同频。
- **scoreboard 不做收尾自检** → 跑完要检查队列残留=0，否则丢数/多读看不出来。
- **复位只复位一个域** → 异步 FIFO 两个域要各自复位再释放，否则指针不一致。
- **去啃 UVM 库源码** → 别。建框架印象 + 抠三大机制（config_db/factory/TLM）即可。

---

## 6. 推进节奏建议

- 第 1 周：M0–M4（读懂 RTL、本地冒烟、Playground 跑通、driver+monitor+scoreboard 自检通过）。
- 第 2 周：M5–M6（覆盖率收敛、注 bug、加断言）。
- 第 2–3 周收尾：M7（缝 AI、写简历），然后进**项目二 SPI/APB/RAL**。

每个里程碑做完：
```bash
cd ~/ic-dv
git add -A
git commit -m "01-fifo: 完成 M4 monitor+scoreboard 自检通过"
```

---

**下一步（现在就做）**：M1。进 `sim/` 跑 `make`，看到 `SMOKE TEST PASSED` 就正式开工了。
