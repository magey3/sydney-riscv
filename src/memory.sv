// ---------------------------------------------------------------------------
// Simple unified memory
// ---------------------------------------------------------------------------
module memory #(
    parameter logic [31:0] MEM_SIZE = 32768,
    parameter logic [31:0] MEM_BASE = 32'h8000_0000
) (
    input logic clk_i,
    input logic rst_ni,

    // Instruction fetch (read-only)
    input  logic [31:0] imem_addr_i,
    output logic [31:0] imem_data_o,

    // Data interface
    input  logic        dmem_we_i,
    input  logic [31:0] dmem_addr_i,
    input  logic [31:0] dmem_wdata_i,
    output logic [31:0] dmem_rdata_o
);

  // unified word-addressable memory
  logic [31:0] mem[MEM_SIZE];

  // Convert byte address to word index
  function automatic int addr_to_index(input logic [31:0] addr);
    return (addr - MEM_BASE) >> 2;
  endfunction

  // synchronous write
  always_ff @(posedge clk_i) begin
    if (dmem_we_i) begin
      mem[addr_to_index(dmem_addr_i)] <= dmem_wdata_i;
    end
  end

  // instruction fetch (word-aligned)
  assign imem_data_o  = mem[addr_to_index(imem_addr_i)];
  assign dmem_rdata_o = mem[addr_to_index(dmem_addr_i)];

endmodule
