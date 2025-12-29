import types_pkg::*;

module main (
    input logic clk_i,
    input logic rst_ni,

    // Instruction memory bus
    output u32 imem_addr_o,
    input  u32 imem_data_i,

    // Data memory bus
    output logic dmem_we_o,
    output u32   dmem_addr_o,
    input  u32   dmem_data_i,
    output u32   dmem_data_o
);

  u32 pc;
  logic register_file_we;
  logic branch_taken;
  logic jump_taken;
  logic alu_valid;
  logic is_load;
  instruction_e instruction;

  reg_index rs1_index;
  reg_index rs2_index;
  reg_index rd_index;

  u32 rs1_data;
  u32 rs2_data;
  u32 rd_data;
  u32 imm;

  u32 alu_result;
  u32 branch_target;
  u32 load_result;
  u32 jump_target;
  u32 jump_rd_data;

  decoder instruction_decoder (
      .raw_instruction(imem_data_i),
      .decoded_instruction_o(instruction),
      .rs1_index_o(rs1_index),
      .rs2_index_o(rs2_index),
      .rd_index_o(rd_index),
      .imm_o(imm)
  );

  registers regs (
      .clk_i (clk_i),
      .rst_ni(rst_ni),

      .rs1_index_i(rs1_index),
      .rs2_index_i(rs2_index),
      .rd_index_i (rd_index),

      .rs1_data_o(rs1_data),
      .rs2_data_o(rs2_data),
      .rd_data_i(rd_data),
      .we_i(register_file_we)
  );

  alu alu_core (
      .instruction_i(instruction),
      .pc_i(pc),
      .rs1_data_i(rs1_data),
      .rs2_data_i(rs2_data),
      .imm_i(imm),
      .alu_result_o(alu_result),
      .alu_valid_o(alu_valid)
  );

  branch_resolver branch_core (
      .instruction_i(instruction),
      .pc_i(pc),
      .rs1_data_i(rs1_data),
      .rs2_data_i(rs2_data),
      .imm_i(imm),

      .branch_taken_o (branch_taken),
      .branch_target_o(branch_target)
  );

  jump_resolver jr (
      .instruction_i(instruction),
      .pc_i(pc),
      .rs1_data_i(rs1_data),
      .imm_i(imm),
      .jump_taken_o(jump_taken),
      .jump_target_o(jump_target),
      .rd_data_o(jump_rd_data)
  );

  mmu memory_management_unit (
      .instruction_i(instruction),

      .rs1_data_i(rs1_data),
      .rs2_data_i(rs2_data),
      .imm_i(imm),

      .rd_data_o(load_result),
      .is_load_o(is_load),

      .dmem_we_o  (dmem_we_o),
      .dmem_addr_o(dmem_addr_o),
      .dmem_data_i(dmem_data_i),
      .dmem_data_o(dmem_data_o)
  );

  assign imem_addr_o = pc;

  always_comb begin
    register_file_we = 1'b0;
    rd_data = 32'h0;

    if (alu_valid) begin
      rd_data = alu_result;
      register_file_we = 1'b1;
    end else if (is_load) begin
      rd_data = load_result;
      register_file_we = 1'b1;
    end else if (jump_taken) begin
      rd_data = jump_rd_data;
      register_file_we = 1'b1;
    end
  end

  always_ff @(posedge clk_i, negedge rst_ni) begin
    if (!rst_ni) begin
      pc <= 32'h8000_0000;
    end else begin
      if (branch_taken) begin
        pc <= branch_target;
      end else if (jump_taken) begin
        pc <= jump_target;
      end else begin
        pc <= pc + 32'd4;
      end
    end
  end

endmodule
