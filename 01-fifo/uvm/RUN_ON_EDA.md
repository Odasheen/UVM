# 在 EDA Playground 上把这套 UVM 跑起来

> iverilog **不支持 UVM**，所以 UVM 环境必须在 EDA Playground（在线、原生支持 UVM）跑。
> 本地 iverilog 只用来跑 `../tb_rtl/` 的冒烟测试，证明 RTL 本身没问题。

## 一、面板设置（左侧 Tools & Simulators）
- Framework：选 **UVM 1.2**（或 1.1d）
- Simulator：选 **Synopsys VCS** 或 **Aldec Riviera-PRO**（任选其一）
- 勾选 **Open EPWave after run**（跑完看波形）

## 二、把文件贴进两个面板

EDA Playground 只有「Design」和「Testbench」两个面板。这样分：

**Design（左面板）** —— 放 DUT 全部 RTL（6 个 .v 顺序无所谓，工具自己解析）：
```
async_fifo.v  fifo_mem.v  sync_r2w.v  sync_w2r.v  rptr_empty.v  wptr_full.v
```
> 小技巧：可以把 6 个文件内容直接首尾拼到一个面板里。

**Testbench（右面板）** —— 放接口 + 包 + 顶层。按这个顺序：
```
1) async_fifo_if.sv      // 接口
2) fifo_pkg.sv           // 包（内部已 include 所有 UVM 类）
3) tb_top.sv             // 顶层 module
```
> 如果工具不支持多文件，把这三段按顺序拼进同一个面板即可。
> `fifo_pkg.sv` 里的 `include` 依赖各 .sv 在同目录——在 Playground 上改成把各类源码直接写进包体，或用 Playground 的「Add File」分文件上传。

## 三、点 Run，看三件事
1. **Log**：有没有 `UVM_FATAL/UVM_ERROR`；`UVM_INFO ... TEST DONE` 正常结束。
2. **scoreboard 汇报**：`check_phase` 打印的 写=/读=/错误= 数字。
3. **EPWave 波形**：确认 winc/wfull/rinc/rempty/wdata/rdata 的时序符合预期。

## 四、循序渐进（别一次全开）
脚手架里有很多 `TODO(学习点N)`。建议顺序：
1. 先填 **wr_driver / rd_driver**（学习点2、3）→ 能打波形
2. 再填 **monitor**（学习点4、5）→ analysis_port 有事务流出
3. 再填 **scoreboard 比对**（学习点8）→ 自检通过
4. 再填 **coverage**（学习点9）→ 看覆盖率报告
5. 最后做定向 test、virtual sequence、注 bug、缝 AI

每填一块就 Run 一次，红了立刻查，别攒着。
