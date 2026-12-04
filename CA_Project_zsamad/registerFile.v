`timescale 1ns / 1ps
module registerFile(
    input  [31:0] WriteData,
    input  [4:0]  RS1, RS2, RD,
    input         RegWrite,
    input         Clk, Reset,
    output reg [31:0] ReadData1,
    output reg [31:0] ReadData2
);
    reg [31:0] array [31:0];
    integer i;

    initial begin
        for (i = 0; i < 32; i = i + 1)
            array[i] = 32'b0;
        array[2] = 32'h1F0;  // sp = 0x1F0
    end

    always @(posedge Clk) begin
        if (RegWrite && RD != 5'b00000)
            array[RD] <= WriteData;
    end

    always @(*) begin
        if (Reset) begin
            ReadData1 <= 32'b0;
            ReadData2 <= 32'b0;
        end else begin
            ReadData1 <= array[RS1];
            ReadData2 <= array[RS2];
        end
    end
endmodule