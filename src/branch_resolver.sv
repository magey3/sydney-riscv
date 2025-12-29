import types_pkg::*;
import riscv_pkg::*;

module branch_resolver (
    input instruction_e instruction_i,

    input u32 pc_i,
    input u32 rs1_data_i,
    input u32 rs2_data_i,
    input u32 imm_i,

    output u32   branch_target_o,
    output logic branch_taken_o
);

  assign branch_target_o = pc_i + imm_i;

  always_comb begin
    unique case (instruction_i)
      INST_BEQ:  branch_taken_o = rs1_data_i == rs2_data_i;
      INST_BNE:  branch_taken_o = rs1_data_i != rs2_data_i;
      INST_BLT:  branch_taken_o = $signed(rs1_data_i) < $signed(rs2_data_i);
      INST_BGE:  branch_taken_o = $signed(rs1_data_i) >= $signed(rs2_data_i);
      INST_BLTU: branch_taken_o = rs1_data_i < rs2_data_i;
      INST_BGEU: branch_taken_o = rs1_data_i >= rs2_data_i;

      default: branch_taken_o = 1'b0;
    endcase
  end

endmodule
