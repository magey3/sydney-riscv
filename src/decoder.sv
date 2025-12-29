import types_pkg::*;
import riscv_pkg::*;

module decoder (
    input logic [31:0] raw_instruction,

    output instruction_e decoded_instruction_o,
    output reg_index rs1_index_o,
    output reg_index rs2_index_o,
    output reg_index rd_index_o,
    output u32 imm_o
);

  // Temporary decoded fields
  logic [6:0] opcode;
  logic [2:0] funct3;
  logic [6:0] funct7;

  instruction_e inst;
  u32 imm;
  reg_index rd;
  reg_index rs1;
  reg_index rs2;

  // Decode the base fields
  always_comb begin
    opcode = raw_instruction[6:0];
    rd     = raw_instruction[11:7];
    funct3 = raw_instruction[14:12];
    rs1    = raw_instruction[19:15];
    rs2    = raw_instruction[24:20];
    funct7 = raw_instruction[31:25];


    unique casez ({
      opcode, funct3, funct7
    })
      {OP_ALU_R, 3'h0, 7'h00} : inst = INST_ADD;
      {OP_ALU_R, 3'h0, 7'h20} : inst = INST_SUB;
      {OP_ALU_R, 3'h4, 7'h00} : inst = INST_XOR;
      {OP_ALU_R, 3'h6, 7'h00} : inst = INST_OR;
      {OP_ALU_R, 3'h7, 7'h00} : inst = INST_AND;
      {OP_ALU_R, 3'h1, 7'h00} : inst = INST_SLL;
      {OP_ALU_R, 3'h5, 7'h00} : inst = INST_SRL;
      {OP_ALU_R, 3'h5, 7'h20} : inst = INST_SRA;
      {OP_ALU_R, 3'h2, 7'h00} : inst = INST_SLT;
      {OP_ALU_R, 3'h3, 7'h00} : inst = INST_SLTU;

      {OP_ALU_I, 3'h0, 7'h??} : inst = INST_ADDI;
      {OP_ALU_I, 3'h4, 7'h??} : inst = INST_XORI;
      {OP_ALU_I, 3'h6, 7'h??} : inst = INST_ORI;
      {OP_ALU_I, 3'h7, 7'h??} : inst = INST_ANDI;
      {OP_ALU_I, 3'h1, 7'h00} : inst = INST_SLLI;
      {OP_ALU_I, 3'h5, 7'h00} : inst = INST_SRLI;
      {OP_ALU_I, 3'h5, 7'h20} : inst = INST_SRAI;
      {OP_ALU_I, 3'h2, 7'h??} : inst = INST_SLTI;
      {OP_ALU_I, 3'h3, 7'h??} : inst = INST_SLTIU;

      {OP_LOAD, 3'h0, 7'h??} : inst = INST_LB;
      {OP_LOAD, 3'h1, 7'h??} : inst = INST_LH;
      {OP_LOAD, 3'h2, 7'h??} : inst = INST_LW;
      {OP_LOAD, 3'h4, 7'h??} : inst = INST_LBU;
      {OP_LOAD, 3'h5, 7'h??} : inst = INST_LHU;

      {OP_STORE, 3'h0, 7'h??} : inst = INST_SB;
      {OP_STORE, 3'h1, 7'h??} : inst = INST_SH;
      {OP_STORE, 3'h2, 7'h??} : inst = INST_SW;

      {OP_BRANCH, 3'h0, 7'h??} : inst = INST_BEQ;
      {OP_BRANCH, 3'h1, 7'h??} : inst = INST_BNE;
      {OP_BRANCH, 3'h4, 7'h??} : inst = INST_BLT;
      {OP_BRANCH, 3'h5, 7'h??} : inst = INST_BGE;
      {OP_BRANCH, 3'h6, 7'h??} : inst = INST_BLTU;
      {OP_BRANCH, 3'h7, 7'h??} : inst = INST_BGEU;

      {OP_JAL, 3'h?, 7'h??} : inst = INST_JAL;

      {OP_JALR, 3'h0, 7'h??} : inst = INST_JALR;

      {OP_LUI, 3'h?, 7'h??} :   inst = INST_LUI;
      {OP_AUIPC, 3'h?, 7'h??} : inst = INST_AUIPC;

      {
        OP_ENV, 3'h0, 7'h??
      } : begin
        case (raw_instruction[31:20])
          12'h000: inst = INST_ECALL;
          12'h001: inst = INST_EBREAK;
          default: inst = INST_INVALID;
        endcase
      end
      default: inst = INST_INVALID;
    endcase

    unique case (get_inst_format(
        opcode
    ))
      // R-type: no immediate
      INST_R_TYPE: imm = 0;

      // I-type: e.g., ADDI, LW, JALR
      INST_I_TYPE: imm = {{20{raw_instruction[31]}}, raw_instruction[31:20]};

      // S-type: e.g., SW, SH, SB
      INST_S_TYPE: imm = {{20{raw_instruction[31]}}, raw_instruction[31:25], raw_instruction[11:7]};

      // B-type: e.g., BEQ, BNE, BLT, etc.
      INST_B_TYPE:
      imm = {
        {20{raw_instruction[31]}},
        raw_instruction[7],
        raw_instruction[30:25],
        raw_instruction[11:8],
        1'b0
      };

      // U-type: LUI, AUIPC
      INST_U_TYPE: imm = {raw_instruction[31:12], {12{1'b0}}};

      // J-type: JAL
      INST_J_TYPE:
      imm = {
        {11{raw_instruction[31]}},
        raw_instruction[31],
        raw_instruction[19:12],
        raw_instruction[20],
        raw_instruction[30:21],
        1'b0
      };
    endcase

    decoded_instruction_o = inst;
    rd_index_o = rd;
    rs1_index_o = rs1;
    rs2_index_o = rs2;
    imm_o = imm;

  end

endmodule
