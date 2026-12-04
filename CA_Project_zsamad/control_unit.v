`timescale 1ns / 1ps
module control_unit(
    input  [6:0] Opcode,
    output reg   Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite, Jump, JumpReg,
    output reg [1:0] ALUOp
);
    always @(*) begin
        Jump = 0; JumpReg = 0;
        case (Opcode)
            7'b0110011: begin ALUSrc=0; MemtoReg=0; RegWrite=1; MemRead=0; MemWrite=0; Branch=0; ALUOp=2'b10; end
            7'b0000011: begin ALUSrc=1; MemtoReg=1; RegWrite=1; MemRead=1; MemWrite=0; Branch=0; ALUOp=2'b00; end
            7'b0100011: begin ALUSrc=1; MemtoReg=1'bx; RegWrite=0; MemRead=0; MemWrite=1; Branch=0; ALUOp=2'b00; end
            7'b1100011: begin ALUSrc=0; MemtoReg=1'bx; RegWrite=0; MemRead=0; MemWrite=0; Branch=1; ALUOp=2'b01; end
            7'b0010011: begin ALUSrc=1; MemtoReg=0; RegWrite=1; MemRead=0; MemWrite=0; Branch=0; ALUOp=2'b00; end
            // FIXED: LUI gets ALUOp = 2'b11
            7'b0110111: begin ALUSrc=1; MemtoReg=0; RegWrite=1; MemRead=0; MemWrite=0; Branch=0; ALUOp=2'b11; end
            7'b1101111: begin ALUSrc=0; MemtoReg=0; RegWrite=1; MemRead=0; MemWrite=0; Branch=0; ALUOp=2'b00; Jump=1; end
            7'b1100111: begin ALUSrc=1; MemtoReg=0; RegWrite=1; MemRead=0; MemWrite=0; Branch=0; ALUOp=2'b00; Jump=1; JumpReg=1; end
            default: begin ALUSrc=0; MemtoReg=0; RegWrite=0; MemRead=0; MemWrite=0; Branch=0; ALUOp=2'b00; end
        endcase
    end
endmodule