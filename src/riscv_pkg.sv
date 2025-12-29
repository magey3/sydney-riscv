import types_pkg::*;

package riscv_pkg;
  typedef enum logic [2:0] {
    INST_UNKNOWN,
    INST_R_TYPE,
    INST_I_TYPE,
    INST_S_TYPE,
    INST_B_TYPE,
    INST_U_TYPE,
    INST_J_TYPE
  } inst_format_e;

  typedef enum logic [6:0] {
    OP_UNKNOWN = 0,
    OP_ALU_R = 'b0110011,
    OP_ALU_I = 'b0010011,
    OP_LOAD = 'b0000011,
    OP_STORE = 'b0100011,
    OP_BRANCH = 'b1100011,
    OP_JAL = 'b1101111,
    OP_JALR = 'b1100111,
    OP_LUI = 'b0110111,
    OP_AUIPC = 'b0010111,
    OP_ENV = 'b1110011
  } rv32i_opcode_t;

  typedef enum logic [7:0] {
    // R-type
    INST_ADD  = 8'h00,
    INST_SUB  = 8'h01,
    INST_XOR  = 8'h02,
    INST_OR   = 8'h03,
    INST_AND  = 8'h04,
    INST_SLL  = 8'h05,
    INST_SRL  = 8'h06,
    INST_SRA  = 8'h07,
    INST_SLT  = 8'h08,
    INST_SLTU = 8'h09,

    // Itype ALU
    INST_ADDI  = 8'h10,
    INST_XORI  = 8'h11,
    INST_ORI   = 8'h12,
    INST_ANDI  = 8'h13,
    INST_SLLI  = 8'h14,
    INST_SRLI  = 8'h15,
    INST_SRAI  = 8'h16,
    INST_SLTI  = 8'h17,
    INST_SLTIU = 8'h18,

    // Loads
    INST_LB  = 8'h20,
    INST_LH  = 8'h21,
    INST_LW  = 8'h22,
    INST_LBU = 8'h23,
    INST_LHU = 8'h24,

    // Stores
    INST_SB = 8'h25,
    INST_SH = 8'h26,
    INST_SW = 8'h27,

    // Branches
    INST_BEQ  = 8'h30,
    INST_BNE  = 8'h31,
    INST_BLT  = 8'h32,
    INST_BGE  = 8'h33,
    INST_BLTU = 8'h34,
    INST_BGEU = 8'h35,

    // Jmps
    INST_JAL  = 8'h40,
    INST_JALR = 8'h41,

    // Uper-immediate
    INST_LUI   = 8'h50,
    INST_AUIPC = 8'h51,

    // Sstem
    INST_ECALL  = 8'h60,
    INST_EBREAK = 8'h61,

    INST_INVALID
  } instruction_e;

  function automatic inst_format_e get_inst_format(input logic [6:0] opcode);
    unique case (opcode)
      'b0110011: return INST_R_TYPE;
      'b0010011, 'b0010011, 'b0000011, 'b1100111, 'b1110011: return INST_I_TYPE;
      'b0100011: return INST_S_TYPE;
      'b1100011: return INST_B_TYPE;
      'b1101111: return INST_J_TYPE;
      'b0110111, 'b0010111: return INST_U_TYPE;
    endcase
  endfunction


  function automatic string instruction_name(instruction_e inst);
    case (inst)
      INST_ADD:  return "INST_ADD";
      INST_SUB:  return "INST_SUB";
      INST_XOR:  return "INST_XOR";
      INST_OR:   return "INST_OR";
      INST_AND:  return "INST_AND";
      INST_SLL:  return "INST_SLL";
      INST_SRL:  return "INST_SRL";
      INST_SRA:  return "INST_SRA";
      INST_SLT:  return "INST_SLT";
      INST_SLTU: return "INST_SLTU";

      INST_ADDI:  return "INST_ADDI";
      INST_XORI:  return "INST_XORI";
      INST_ORI:   return "INST_ORI";
      INST_ANDI:  return "INST_ANDI";
      INST_SLLI:  return "INST_SLLI";
      INST_SRLI:  return "INST_SRLI";
      INST_SRAI:  return "INST_SRAI";
      INST_SLTI:  return "INST_SLTI";
      INST_SLTIU: return "INST_SLTIU";

      INST_LB:  return "INST_LB";
      INST_LH:  return "INST_LH";
      INST_LW:  return "INST_LW";
      INST_LBU: return "INST_LBU";
      INST_LHU: return "INST_LHU";

      INST_SB: return "INST_SB";
      INST_SH: return "INST_SH";
      INST_SW: return "INST_SW";

      INST_BEQ:  return "INST_BEQ";
      INST_BNE:  return "INST_BNE";
      INST_BLT:  return "INST_BLT";
      INST_BGE:  return "INST_BGE";
      INST_BLTU: return "INST_BLTU";
      INST_BGEU: return "INST_BGEU";

      INST_JAL:  return "INST_JAL";
      INST_JALR: return "INST_JALR";

      INST_LUI:   return "INST_LUI";
      INST_AUIPC: return "INST_AUIPC";

      INST_ECALL:  return "INST_ECALL";
      INST_EBREAK: return "INST_EBREAK";

      default: return "INST_INVALID";
    endcase
  endfunction
endpackage
