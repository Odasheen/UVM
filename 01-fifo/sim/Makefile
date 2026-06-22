# =============================================================
# Makefile  -  本地 iverilog 冒烟仿真（仅 RTL + 纯 Verilog TB）
# UVM 不在这里跑！UVM 用 EDA Playground（见 ../uvm/RUN_ON_EDA.md）
# 用法：
#   make        编译并运行冒烟测试
#   make wave   跑完后用 gtkwave 打开波形
#   make clean  清理
# =============================================================

RTL  := ../rtl/async_fifo.v ../rtl/fifo_mem.v ../rtl/sync_r2w.v \
        ../rtl/sync_w2r.v ../rtl/rptr_empty.v ../rtl/wptr_full.v
TB   := ../tb_rtl/tb_async_fifo.v
TOP  := tb_async_fifo
SIM  := sim.out

.PHONY: all run wave clean

all: run

run: $(SIM)
	vvp $(SIM)

$(SIM): $(RTL) $(TB)
	iverilog -g2012 -o $(SIM) -s $(TOP) $(TB) $(RTL)

wave: run
	gtkwave wave.vcd &

clean:
	rm -f $(SIM) wave.vcd
