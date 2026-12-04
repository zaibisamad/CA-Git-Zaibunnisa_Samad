`timescale 1ns / 1ps
module mux2(
    input  [31:0] In0,
    input  [31:0] In1,
    input         PCSrc,
    output [31:0] Out
);
    assign Out = PCSrc ? In1 : In0;
endmodule