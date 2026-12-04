`timescale 1ns / 1ps
module ALU_control(
    input  [1:0] ALUOp,
    input  [3:0] Funct,      
    output reg [3:0] Operation
);
    always @(*) begin
        if (ALUOp == 2'b00) begin
            case (Funct[2:0])   
                3'b000: Operation = 4'b0010; 
                3'b001: Operation = 4'b1000; 
                3'b100: Operation = 4'b0100; 
                3'b101: Operation = (Funct[3]) ? 4'b0111 : 4'b0101; 
                3'b110: Operation = 4'b0001; 
                3'b111: Operation = 4'b0000; 
                default: Operation = 4'b0010;
            endcase
        end
        else if (ALUOp == 2'b01)
            Operation = 4'b0110;
        else if (ALUOp == 2'b10) begin
            case (Funct)
                4'b0000: Operation = 4'b0010; 
                4'b1000: Operation = 4'b0110; 
                4'b0111: Operation = 4'b0000; 
                4'b0110: Operation = 4'b0001; 
                4'b0001: Operation = 4'b1000; 
                4'b0100: Operation = 4'b0100; 
                4'b0101: Operation = 4'b0101; 
                4'b1101: Operation = 4'b0111; 
                default: Operation = 4'b0010;
            endcase
        end
        else if (ALUOp == 2'b11) begin
            Operation = 4'b0010; // FIXED: LUI performs ADD (0 + Imm)
        end
        else
            Operation = 4'b0010;
    end
endmodule  