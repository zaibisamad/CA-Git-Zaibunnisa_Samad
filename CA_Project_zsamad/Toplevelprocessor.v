`timescale 1ns / 1ps

module TopLevelProcessor(
    input clk,
    input reset,
    input [15:0] sw,
    output [15:0] led
);
    wire [31:0] PC_Out, PC_Plus4, BranchTarget, PC_Next;
    wire [31:0] JumpTarget, JALRTarget, PC_After_Branch, PC_After_Jump;
    wire [31:0] Instruction;
    wire [6:0]  opcode, funct7;
    wire [4:0]  RS1, RS2, RD;
    wire [2:0]  funct3;
    wire [3:0]  Funct, Operation;
    wire [31:0] ImmData, ALU_B_In, ALU_Result, ReadData1, ReadData2, WriteData, ReadData;
    wire        Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite, Jump, JumpReg;
    wire [1:0]  ALUOp;
    wire        Zero, BranchSelect, PCSrc;
    wire [31:0] WB_Normal_Out; // For jump write-back

    // ---- IF ----
    pcAdder      PCA (.PC(PC_Out), .PC_Plus4(PC_Plus4));
    branchAdder  BRA (.PC(PC_Out), .Imm(ImmData), .BranchTarget(BranchTarget));

    // JAL uses a real Adder to do PC + Imm, not pcAdder (+4)
    Adder        JAL_ADDER (.a(PC_Out), .b(ImmData), .out(JumpTarget));
    Adder        JALR_ADDER (.a(ReadData1), .b(ImmData), .out(JALRTarget));

    assign PCSrc = Branch & BranchSelect;
    mux2 PC_MUX_BRANCH (.In0(PC_Plus4), .In1(BranchTarget), .PCSrc(PCSrc), .Out(PC_After_Branch));
    mux2 PC_MUX_JAL (.In0(PC_After_Branch), .In1(JumpTarget), .PCSrc(Jump), .Out(PC_After_Jump));
    mux2 PC_MUX_JALR (.In0(PC_After_Jump), .In1(JALRTarget), .PCSrc(JumpReg), .Out(PC_Next));

    ProgramCounter PC_REG (.clk(clk), .reset(reset), .PC_In(PC_Next), .PC_Out(PC_Out));
    Instruction_Memory IM (.Inst_Address(PC_Out), .Instruction(Instruction));

    // ---- ID ----
    instruction_parser IP (.instruction(Instruction), .opcode(opcode), .rd(RD), .funct3(funct3), .rs1(RS1), .rs2(RS2), .funct7(funct7));
    immGen IG (.instruction(Instruction), .imm_data(ImmData));
    control_unit CU (.Opcode(opcode), .Branch(Branch), .MemRead(MemRead), .MemtoReg(MemtoReg), .ALUOp(ALUOp), .MemWrite(MemWrite), .ALUSrc(ALUSrc), .RegWrite(RegWrite), .Jump(Jump), .JumpReg(JumpReg));
    registerFile RF (.WriteData(WriteData), .RS1(RS1), .RS2(RS2), .RD(RD), .RegWrite(RegWrite), .Clk(clk), .Reset(reset), .ReadData1(ReadData1), .ReadData2(ReadData2));
    Branch_unit BU (.funct3(funct3), .ReadData1(ReadData1), .ReadData2(ReadData2), .branchSel(BranchSelect));

    // ---- EX ----
    mux ALU_SRC_MUX (.a(ReadData2), .b(ImmData), .sel(ALUSrc), .data_out(ALU_B_In));
    assign Funct = {Instruction[30], Instruction[14:12]};
    ALU_control ALUC (.ALUOp(ALUOp), .Funct(Funct), .Operation(Operation));
    ALU_32_bit  ALU  (.a(ReadData1), .b(ALU_B_In), .ALUOp(Operation), .Result(ALU_Result), .Zero(Zero));

    // ---- MEM ----
    Data_Memory DM (.Memory_Address(ALU_Result), .Write_Data(ReadData2), .clk(clk), .MemWrite(MemWrite), .MemRead(MemRead), .sw(sw), .ReadData(ReadData), .led_out(led));

    // ---- WB ----
    mux WB_MUX_NORMAL (.a(ALU_Result), .b(ReadData), .sel(MemtoReg), .data_out(WB_Normal_Out));
    // If Jump or JumpReg, write PC+4 to rd (return address)
    mux WB_MUX_JUMP (.a(WB_Normal_Out), .b(PC_Plus4), .sel(Jump | JumpReg), .data_out(WriteData));

endmodule