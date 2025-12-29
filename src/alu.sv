import types_pkg::*;
import riscv_pkg::*;

module alu (
    input instruction_e instruction_i,

    input u32 pc_i,

    input u32 rs1_data_i,
    input u32 rs2_data_i,
    input u32 imm_i,

    output u32   alu_result_o,
    output logic alu_valid_o
);

  // Aliases for brevity
  u32 a, b, res, imm;
  assign a = rs1_data_i;
  assign b = rs2_data_i;
  assign imm = imm_i;
  assign alu_result_o = res;

  always_comb begin
    alu_valid_o = 1;

    unique case (instruction_i)
      // RD = RS1 OP RS2
      INST_ADD:  res = a + b;
      INST_SUB:  res = a - b;
      INST_XOR:  res = a ^ b;
      INST_OR:   res = a | b;
      INST_AND:  res = a & b;
      INST_SLL:  res = a << b[4:0];
      INST_SRL:  res = a >> b[4:0];
      INST_SRA:  res = $signed(a) >>> b[4:0];
      INST_SLT:  res = 32'({31'd0, $signed(a) < $signed(b)});
      INST_SLTU: res = 32'({31'd0, a < b});

      // RD = RS1 OP IMM
      INST_ADDI:  res = a + imm;
      INST_XORI:  res = a ^ imm;
      INST_ORI:   res = a | imm;
      INST_ANDI:  res = a & imm;
      INST_SLLI:  res = a << imm[4:0];
      INST_SRLI:  res = a >> imm[4:0];
      INST_SRAI:  res = $signed(a) >>> imm[4:0];
      INST_SLTI:  res = 32'({31'd0, $signed(a) < $signed(imm)});
      INST_SLTIU: res = 32'({31'd0, a < imm});

      INST_AUIPC: res = pc_i + $signed(imm);

      default: begin
        res = 32'd0;
        alu_valid_o = 0;
      end
    endcase
  end

endmodule
