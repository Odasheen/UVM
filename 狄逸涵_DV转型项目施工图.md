# 狄逸涵 · DV 转型项目施工图

> 目标岗位：外企 DV（Synopsys/Cadence/Intel/Qualcomm → 冲刺 AMD/NVIDIA）
> 核心打法：项目 1、2 证明"会标准 DV"，项目 3 证明"是别人替代不了的 DV"（AI 辅助验证 + 硬件 debug 长板）
> 工具：先用 **EDA Playground**（在线免费、原生支持 UVM）起步；本地补 **Questa 免费版**；调试看波形会用 **Verdi**（进公司有）。**不要用 Vivado/Verilator 学 UVM**。

---

## 通用原则（决定项目"含金量"的三条线）

每个项目都要做到这三点，否则就是"水项目"：

1. **覆盖率闭环**：能讲清"定义了哪些功能覆盖项 → 怎么收敛到 95%+ → 代码覆盖率漏在哪、怎么补"。
2. **一个能讲的 debug 故事**：怎么定位一个失败、怎么判断是 DUT 的 bug 还是 testbench 的 bug。
3. **故意注入 bug 验证 testbench 有效性**：自己写 RTL → 埋几个 bug → 证明你的 testbench 能抓到。这一句话能让你在面试里碾压 90% 的自学者。

> **AI 长板缝合法**：每个项目都想办法塞进"用 LLM 生成测试用例/约束、做覆盖盲区分析、自动诊断失败 log"。这是你区别于所有应届生的招牌。

---

## 项目一 · 异步 FIFO 的 UVM 验证（敲门砖｜2–3 周）

**为什么是它**：跨时钟域（CDC）是 DV 面试高频考点；一个项目同时覆盖 CDC + 覆盖率 + 断言。比烂大街的同步 FIFO 高一个档次。

**DUT（你自己写 RTL）**
- 异步 FIFO：读写两个独立时钟域
- 格雷码读写指针 + 两级同步器（处理亚稳态）
- 接口信号：`wclk/wrst_n/winc/wdata/wfull`，`rclk/rrst_n/rinc/rdata/rempty`

**验证环境（完整 UVM 八件套）**
- write_agent / read_agent（各自 driver、monitor、sequencer）
- env + scoreboard（参考模型用一个 SV 队列建模 FIFO 行为，比对 DUT 输出）
- virtual sequence 协调读写两侧

**测试用例（定向 + 约束随机）**
- 定向：满写、空读、复位中读写
- 随机：不同读写时钟频率比、不同 burst 长度、随机 idle

**功能覆盖项（covergroup 至少覆盖）**
- 满 / 空 / 将满 / 将空 四个边界状态
- 写快于读、读快于写、读写同速 三种工况
- 复位发生在读/写过程中

**断言（SVA）**
- 空时不能 read、满时不能 write
- 不丢数据、不重复数据
- 指针跨时钟域同步正确

**里程碑（打勾）**
- [ ] EDA Playground 跑通一个最小 UVM hello-world testbench
- [ ] 写完异步 FIFO RTL 并能单独仿真
- [ ] 搭完 UVM 环境，scoreboard 能比对
- [ ] 功能覆盖率收敛 ≥ 95%，代码覆盖率达标
- [ ] 注入 3 个 bug，testbench 全部抓到
- [ ] 缝 AI：用 LLM 生成极端读写时序序列

**简历模板（填真实数字）**
> 基于 SystemVerilog/UVM 搭建异步 FIFO 验证环境，针对跨时钟域设计格雷码指针与两级同步器；采用约束随机激励 + SVA 断言，功能覆盖率收敛至 __%、代码覆盖率 __%；通过故障注入验证 testbench 有效性，并引入 LLM 自动生成边界时序用例。

---

## 项目二 · SPI/I2C 主控制器 + APB 寄存器配置 + RAL（你的强项区｜3–4 周）

**为什么是它**：一次性覆盖 **总线协议（APB）+ 寄存器抽象层（RAL）+ 真实外设 + 参考模型**——全是 DV 招聘硬通货。而且你做嵌入式时对 SPI/I2C 波形级行为了如指掌，能写出别人写不好的参考模型，面试有底气。

**DUT（你自己写 RTL）**
- 一个通过 APB 寄存器配置的 SPI 主控制器（或 I2C）
- 寄存器：控制寄存器（使能/分频/模式）、状态寄存器、TX/RX FIFO、中断寄存器

**验证环境**
- APB agent（driver 驱动配置时序，monitor 抓总线事务）
- SPI agent（充当从设备，回数据）
- **RAL 寄存器模型**：建模所有寄存器，做读写 + mirror 校验 + 后门访问
- scoreboard：参考模型按 SPI 协议时序算出预期输出，比对 DUT

**测试用例**
- 寄存器读写、复位默认值检查、只读位/只写位行为
- 不同 SPI 模式（CPOL/CPHA 四种组合）、不同分频
- FIFO 满/空、中断触发与清除
- 随机配置 + 随机数据流

**功能覆盖项**
- 四种 SPI 模式全覆盖
- 各寄存器各 bit 的读写
- FIFO 边界、中断各来源

**里程碑（打勾）**
- [ ] SPI/I2C 主控 RTL + APB 接口写完
- [ ] APB agent + RAL 模型搭好，能配置 DUT
- [ ] 参考模型按协议时序算对预期
- [ ] 覆盖率收敛，寄存器覆盖率 100%
- [ ] 注入 bug 验证；记录一个完整 debug 故事
- [ ] 缝 AI：用 LLM 根据寄存器 spec 自动生成寄存器测试序列

**简历模板**
> 搭建 APB + SPI 主控制器 UVM 验证环境，构建 RAL 寄存器模型实现寄存器读写、mirror 校验与后门访问；开发基于 SPI 协议时序的参考模型与 scoreboard，定向 + 随机用例 __ 条，功能覆盖率 __%、寄存器覆盖率 100%。

---

## 项目三 · AI 增强的 DMA / 小型 MAC 阵列验证 + 回归自动化（差异化王牌｜6–8 周）

**为什么是它**：这是直接打 AMD/NVIDIA/寒武纪的项目。UVM 本身做扎实，但**真正的卖点在方法学层**——把你现有的"LLM 生成测试用例 + 测试 Skill"经验翻译成 DV 语言，含金量最高、最难被复制。

**DUT（二选一）**
- 选 A：DMA 控制器（多通道、descriptor、可配置 burst）——更通用
- 选 B：简单 systolic MAC 阵列 / 卷积数据通路——直接呼应 AI 芯片公司

**验证环境（标准 UVM）**
- 总线 agent（AXI-Lite 或 APB 配置 + AXI 数据搬运）
- scoreboard + 参考模型
- RAL（如有寄存器）

**方法学层（王牌，重点经营）**
- LLM 自动生成约束随机测试序列与边界 case
- 喂覆盖率报告给 LLM → 覆盖盲区分析 → 反推该补哪些场景
- 自动化失败日志诊断：log 自动分类、定位首次出错点
- Python + Makefile + Git 搭回归框架，批量回归 + 覆盖率自动汇总

**里程碑（打勾）**
- [ ] DUT RTL 写完并能仿真
- [ ] UVM 环境 + 参考模型 + scoreboard 完成
- [ ] 回归框架跑通批量用例
- [ ] LLM 覆盖盲区分析跑出一轮"补 case"闭环
- [ ] 失败 log 自动诊断 demo 可用
- [ ] 整理成可讲的"AI for Verification"故事

**简历模板**
> 基于 UVM 验证 DMA / MAC 阵列 IP，自研 AI 辅助验证流程：LLM 自动生成约束随机激励与覆盖盲区分析、自动化失败日志诊断；结合 Python 回归框架实现 __ 条用例批量回归与覆盖率自动汇总，用例编写效率提升 __%。

---

## 可选项目四 · FPGA 原型验证（放大硅后/bring-up 长板｜按需）

> **这里才用到 Vivado。** 加分项，别让它挡在前三个项目前面。

把项目二/三验证过的 IP 用 Vivado 综合到 FPGA 上跑真实硬件，做 FPGA 原型功能验证，并把**仿真阶段覆盖率与 FPGA 实测做关联**。讲出"我既能 pre-silicon 用 UVM 验、也能 FPGA 原型 bring-up、还能把两边对应起来"——正是 AMD 硅后/复合岗喜欢的背景。

**简历模板**
> 将验证过的 IP 经 Vivado 综合至 FPGA 平台完成原型 bring-up 与功能验证，建立 pre-silicon 仿真覆盖率与 FPGA 实测的关联分析，打通仿真—原型—硅后验证链路。

---

## 总时间线（参考）

| 阶段 | 周次 | 内容 |
|---|---|---|
| 准备 | 第 0–1 周 | EDA Playground 跑通最小 UVM；数电/Verilog 快速回炉盲点 |
| 项目一 | 第 1–4 周 | 异步 FIFO（边学 SV/UVM 边做） |
| 项目二 | 第 4–8 周 | SPI/APB/RAL |
| 项目三 | 第 8–16 周 | AI 增强 DMA/MAC + 回归 |
| 可选四 | 之后 | FPGA 原型（想打硅后复合岗再做） |

学习读物：Chris Spear《SystemVerilog for Verification》（SV 语法）+ 张强《UVM 实战》（UVM 入门）+ Verification Academy / ChipVerify（在线）。**不要去啃 UVM 库源码。**

---

## 简历落地动作

- [ ] 三个项目做完后，做一版**专投 DV 的简历**：把数字验证项目提到项目经历最前面，弱化纯嵌入式项目
- [ ] 关键词命中 ATS：SystemVerilog、UVM、覆盖率驱动、约束随机、RAL、SVA、回归测试、AXI/APB、AI for verification
- [ ] 投递：Synopsys/Cadence/Intel/Qualcomm 为主战场（WLB 好、是跳板），AMD/NVIDIA 为冲刺目标，内推优先
