`timescale 1ns / 1ps
module branchAdder(
    input  [31:0] PC,
    input  [31:0] Imm,
    output [31:0] BranchTarget
);
    assign BranchTarget = PC + (Imm << 1);
endmodule