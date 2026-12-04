`timescale 1ns / 1ps
module ALU_32_bit(
    input  [31:0] a,
    input  [31:0] b,
    input  [3:0]  ALUOp,
    output reg [31:0] Result,
    output Zero
);
    always @(ALUOp, a, b) begin
        case (ALUOp)
            4'b0000: Result = a & b;
            4'b0001: Result = a | b;
            4'b0010: Result = a + b;
            4'b0110: Result = a - b;
            4'b1100: Result = ~a & ~b;
            4'b1000: Result = a << b[4:0];              // shift amount: 5 bits (0-31)
            4'b0100: Result = a ^ b;
            4'b0101: Result = a >> b[4:0];
            4'b0111: Result = $signed(a) >>> b[4:0];    // SRA
            default: Result = 32'b0;
        endcase
    end
    assign Zero = (Result == 0);
endmodule