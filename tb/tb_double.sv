
`timescale 1ns / 1ps

module tb_double;

  import types_pkg::*;
  import riscv_pkg::*;

  logic clk;
  logic rst_ni;

  // DUT ⇆ memories
  u32   imem_addr;
  u32   imem_data;
  logic dmem_we;
  u32   dmem_addr;
  u32   dmem_data_i;
  u32   dmem_data_o;

  // Instantiate DUT
  main dut (
      .clk_i(clk),
      .rst_ni(rst_ni),
      .imem_addr_o(imem_addr),
      .imem_data_i(imem_data),
      .dmem_we_o(dmem_we),
      .dmem_addr_o(dmem_addr),
      .dmem_data_i(dmem_data_i),
      .dmem_data_o(dmem_data_o)
  );

  // --- Simple behavioral instruction/data memory -----
  localparam IMEM_WORDS = 16;
  localparam DMEM_WORDS = 16;

  u32 imem[0:IMEM_WORDS-1];
  u32 dmem[0:DMEM_WORDS-1];

  // instruction memory
  always_comb imem_data = imem[imem_addr[5:2]];

  // data memory
  assign dmem_data_i = dmem[dmem_addr[5:2]];

  always_ff @(posedge clk) begin
    if (dmem_we) dmem[dmem_addr[5:2]] <= dmem_data_o;
  end

  // --- Clock ---
  initial clk = 0;
  always #5 clk = ~clk;  // 100 MHz

  // --- Program setup ---
  // We'll assume a basic RV32I encoding for:
  //   LW  x1, 0(x0)
  //   ADD x2, x1, x1
  //   SW  x2, 4(x0)
  //   BEQ x0, x0, -4   (infinite loop)
  initial begin
    // instruction encodings (RV32I)
    // opcode map according to base ISA
    imem[0] = 32'b000000000000_00000_010_00001_0000011;  // LW  x1,0(x0)
    imem[1] = 32'b0000000_00001_00001_000_00010_0110011;  // ADD x2,x1,x1
    imem[2] = 32'b0000000_00010_00000_010_00100_0100011;  // SW  x2,4(x0)
    imem[3] = 32'b1111111_00000_00000_000_00000_1100011;  // BEQ x0,x0,-4
    for (int i = 4; i < IMEM_WORDS; i++) imem[i] = 32'h00000013;  // NOP

    // preload data memory
    for (int j = 0; j < DMEM_WORDS; j++) dmem[j] = 32'd0;
    dmem[0] = 32'd21;  // input number at address 0x0

    rst_ni  = 0;
    repeat (3) @(posedge clk);
    rst_ni = 1;

    // run for a while
    repeat (40) @(posedge clk);

    $display("Input value : %0d", dmem[0]);
    $display("Output value: %0d", dmem[1]);  // address 4
    if (dmem[1] == 2 * dmem[0]) $display("SUCCESS: The processor doubled the number!");
    else $display("FAIL: Expected %0d, got %0d", 2 * dmem[0], dmem[1]);

    $finish;
  end

endmodule
