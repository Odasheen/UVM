// =============================================================
// fifo_sequencer.sv  -  sequencer（写域、读域各一个，类型相同）
// 基本无需改动；它是 sequence 与 driver 之间的“调度员”。
// =============================================================
typedef uvm_sequencer #(fifo_seq_item) fifo_sequencer;
