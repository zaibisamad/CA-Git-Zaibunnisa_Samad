`timescale 1ns / 1ps
module immGen(
    input  [31:0] instruction,
    output reg [31:0] imm_data
);
    always @(*) begin
        case (instruction[6:0])
            7'b0110111: imm_data = {instruction[31:12], 12'b0}; // LUI
            7'b1101111: imm_data = {{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0}; // JAL
            7'b1100111: imm_data = {{20{instruction[31]}}, instruction[31:20]}; // JALR (I-type)
            default: begin
                case (instruction[6:5])
                    2'b00 : imm_data = {{20{instruction[31]}}, instruction[31:20]}; // I-type (lw, addi, xori ...)
                    2'b01 : imm_data = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]}; // S-type
                    2'b11 : imm_data = {{20{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8]}; // B-type (imm[12:1])
                    default: imm_data = 32'b0;
                endcase
            end
        endcase
    end
endmodule