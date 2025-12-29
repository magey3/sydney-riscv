import types_pkg::*;

module cpu (
    input logic clk_i,
    input logic rst_ni,
    mem_if mem
);
  u8 memory[4096];
  integer i;

  // Memory model
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      for (i = 0; i < 4096; i++) memory[i] <= '0;
    end else if (mem.write) begin
      memory[mem.addr]   <= mem.wdata[7:0];
      memory[mem.addr+1] <= mem.wdata[15:8];
      memory[mem.addr+2] <= mem.wdata[23:16];
      memory[mem.addr+3] <= mem.wdata[31:24];
    end else begin
      mem.rdata <= {memory[mem.addr+3], memory[mem.addr+2], memory[mem.addr+1], memory[mem.addr]};
    end
  end

  main core (
      .clk_i(clk_i),
      .rst_ni(rst_ni),
      .mem(mem)
  );
endmodule
