import types_pkg::*;

module registers (
    input logic clk_i,
    input logic rst_ni,

    input reg_index rs1_index_i,
    output u32 rs1_data_o,

    input reg_index rs2_index_i,
    output u32 rs2_data_o,

    input u32 rd_data_i,
    input reg_index rd_index_i,
    input logic we_i
);
  u32 registers[32];

  assign registers[0] = 32'd0;
  assign rs1_data_o   = registers[rs1_index_i];
  assign rs2_data_o   = registers[rs2_index_i];

  always_ff @(posedge clk_i, negedge rst_ni) begin
    if (!rst_ni) begin
      for (int i = 1; i < 32; i++) registers[i] <= 32'd0;
    end else begin
      if (we_i && rd_index_i != 5'd0) begin
        registers[rd_index_i] <= rd_data_i;
      end
    end
  end
endmodule
