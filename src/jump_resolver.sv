import types_pkg::*;
import riscv_pkg::*;

module jump_resolver (
    input instruction_e instruction_i,

    input u32 pc_i,
    input u32 rs1_data_i,
    input u32 imm_i,

    output u32 rd_data_o,

    output u32   jump_target_o,
    output logic jump_taken_o
);

  assign rd_data_o = pc_i + 32'd4;

  always_comb begin
    jump_target_o = 32'b0;
    jump_taken_o  = 1'b0;

    unique case (instruction_i)
      INST_JAL: begin
        jump_target_o = pc_i + $signed(imm_i);
        jump_taken_o  = 1'b1;
      end
      INST_JALR: begin
        jump_target_o = (rs1_data_i + $signed(imm_i)) & ~32'd1;
        jump_taken_o  = 1'b1;
      end
    endcase
  end

endmodule
