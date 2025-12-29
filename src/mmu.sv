import types_pkg::*;
import riscv_pkg::*;

module mmu (
    input instruction_e instruction_i,

    input u32 rs1_data_i,
    input u32 rs2_data_i,
    input u32 imm_i,

    output u32   rd_data_o,
    output logic is_load_o,

    output logic dmem_we_o,
    output u32   dmem_addr_o,
    input  u32   dmem_data_i,
    output u32   dmem_data_o
);

  u32 required_address;
  logic [1:0] byte_offset;
  u32 mask_sb, mask_sh;

  assign required_address = rs1_data_i + imm_i;
  assign byte_offset      = required_address[1:0];
  assign dmem_addr_o      = {required_address[31:2], 2'b00};

  assign mask_sb          = ~(32'hFF << (byte_offset * 8));
  assign mask_sh          = ~(32'hFFFF << (byte_offset * 8));

  always_comb begin
    rd_data_o   = '0;
    is_load_o   = 1'b0;
    dmem_we_o   = 1'b0;
    dmem_data_o = '0;

    unique case (instruction_i)
      INST_LB: begin
        rd_data_o = $signed((dmem_data_i >> (byte_offset * 8)) & 8'hFF);
        is_load_o = 1'b1;
      end
      INST_LH: begin
        rd_data_o = $signed((dmem_data_i >> (byte_offset * 8)) & 16'hFFFF);
        is_load_o = 1'b1;
      end
      INST_LW: begin
        rd_data_o = dmem_data_i;
        is_load_o = 1'b1;
      end
      INST_LBU: begin
        rd_data_o = (dmem_data_i >> (byte_offset * 8)) & 8'hFF;
        is_load_o = 1'b1;
      end
      INST_LHU: begin
        rd_data_o = (dmem_data_i >> (byte_offset * 8)) & 16'hFFFF;
        is_load_o = 1'b1;
      end

      INST_LUI: begin
        rd_data_o = imm_i;
        is_load_o = 1'b1;
      end

      INST_SB: begin
        dmem_we_o   = 1'b1;
        dmem_data_o = (dmem_data_i & mask_sb) | ((rs2_data_i & 8'hFF) << (byte_offset * 8));
      end

      INST_SH: begin
        dmem_we_o   = 1'b1;
        dmem_data_o = (dmem_data_i & mask_sh) | ((rs2_data_i & 16'hFFFF) << (byte_offset * 8));
      end

      INST_SW: begin
        dmem_we_o   = 1'b1;
        dmem_data_o = rs2_data_i;
      end

      default: ;  // do nothing
    endcase
  end

endmodule
