`timescale 1ns / 1ps
import types_pkg::*;

module tb_prog;

  // signals
  logic clk;
  logic rst_n;

  u32 imem_addr, imem_data;
  logic dmem_we;
  u32   dmem_addr;
  u32 dmem_wdata, dmem_rdata;

  // runtime-configurable parameters
  u32 MemBase;
  u32 MemSize;
  u32 BeginSig;
  u32 EndSig;
  u32 ToHostAddr;
  string InitFile;
  string SigFile;

  // instantiate DUT and memory
  main dut (
      .clk_i(clk),
      .rst_ni(rst_n),
      .imem_addr_o(imem_addr),
      .imem_data_i(imem_data),
      .dmem_we_o(dmem_we),
      .dmem_addr_o(dmem_addr),
      .dmem_data_i(dmem_rdata),
      .dmem_data_o(dmem_wdata)
  );

  memory mem (
      .clk_i(clk),
      .rst_ni(rst_n),
      .imem_addr_i(imem_addr),
      .imem_data_o(imem_data),
      .dmem_we_i(dmem_we),
      .dmem_addr_i(dmem_addr),
      .dmem_wdata_i(dmem_wdata),
      .dmem_rdata_o(dmem_rdata)
  );

  // clock generation
  always #5 clk = ~clk;
  initial clk = 0;

  // reset sequence
  initial begin
    rst_n = 0;
    repeat (5) @(posedge clk);
    rst_n = 1;
  end

  // read all +args at simulation start
  initial begin
    if (!$value$plusargs("memorybase=%h", MemBase)) MemBase = 32'h80000000;
    if (!$value$plusargs("memorysize=%h", MemSize)) MemSize = 32'h00100000;
    if (!$value$plusargs("beginsig=%h", BeginSig)) BeginSig = 32'h00000000;
    if (!$value$plusargs("endsig=%h", EndSig)) EndSig = 32'h00000000;
    if (!$value$plusargs("tohostaddr=%h", ToHostAddr)) ToHostAddr = 32'h00000000;
    if (!$value$plusargs("initfile=%s", InitFile)) InitFile = "default.bin";
    if (!$value$plusargs("sigfile=%s", SigFile)) SigFile = "signature.dump";

    $display("Memory base : 0x%08x", MemBase);
    $display("Memory size : 0x%08x", MemSize);
    $display("Begin sig   : 0x%08x", BeginSig);
    $display("End sig     : 0x%08x", EndSig);
    $display("ToHost addr : 0x%08x", ToHostAddr);
    $display("Init file   : %0s", InitFile);
    $display("Sig file    : %0s", SigFile);
  end

  // load memory once args are captured
  initial begin
    $display("Loading memory contents into testbench from %0s", InitFile);
    $readmemh(InitFile, mem.mem);
  end

  task static dump_signature_hex;
    integer start_idx;
    integer end_idx;
    begin
      start_idx = (BeginSig - MemBase) >> 2;
      end_idx   = ((EndSig - MemBase) >> 2) - 1;

      $display("Dumping signature [0x%08x .. 0x%08x) → %0s (indices %0d..%0d)", BeginSig, EndSig,
               SigFile, start_idx, end_idx);

      // write the signature region in hex to SigFile
      $writememh(SigFile, mem.mem, start_idx, end_idx);

      $display("Signature dump complete");
    end
  endtask


  always @(posedge clk) begin
    $display("#%h: %s (rs1: %h, rs2: %h, imm: %h -> rd: %h)",  //
             dut.pc,  //
             instruction_name(dut.instruction),  //
             dut.rs1_data,  //
             dut.rs2_data,  //
             dut.imm,  //
             dut.rd_data  //
    );
  end


  always @(posedge clk) begin
    if (rst_n && dmem_we && (dmem_addr == ToHostAddr)) begin
      $display("[%0t] Write to ToHostAddr detected (0x%08x), dumping signature...", $time,
               dmem_wdata);
      dump_signature_hex();
      $finish;
    end
  end

  // timeout in case DUT hangs
  initial begin
    #10000000;
    $display("Timeout reached, ending simulation");
    dump_signature_hex();
    $finish;
  end

endmodule
