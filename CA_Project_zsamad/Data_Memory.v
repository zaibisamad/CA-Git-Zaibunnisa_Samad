`timescale 1ns / 1ps
module Data_Memory(
    input  [31:0] Memory_Address,
    input  [31:0] Write_Data,
    input         clk,
    input         MemWrite,
    input         MemRead,
    input  [15:0] sw,
    output reg [31:0] ReadData,
    output reg [15:0] led_out
);
    // 512 bytes of data memory (0x000 - 0x1FF), LUT RAM
    (* ram_style = "distributed" *) reg [7:0] DataMemory [511:0];
    integer i;

    initial begin
        for (i = 0; i < 512; i = i + 1)
            DataMemory[i] = 8'h00;
        led_out = 16'h0000;
    end

    always @(posedge clk) begin
        if (MemWrite) begin
            case (Memory_Address)
                32'h200: led_out <= Write_Data[15:0];      // memory-mapped LEDs
                default: begin
                    DataMemory[Memory_Address]   <= Write_Data[7:0];
                    DataMemory[Memory_Address+1] <= Write_Data[15:8];
                    DataMemory[Memory_Address+2] <= Write_Data[23:16];
                    DataMemory[Memory_Address+3] <= Write_Data[31:24];
                end
            endcase
        end
    end

    always @(*) begin
        if (MemRead) begin
            case (Memory_Address)
                32'h300: ReadData = {16'b0, sw};           // memory-mapped switches
                32'h200: ReadData = {16'b0, led_out};
                default: begin
                    ReadData[7:0]   = DataMemory[Memory_Address];
                    ReadData[15:8]  = DataMemory[Memory_Address+1];
                    ReadData[23:16] = DataMemory[Memory_Address+2];
                    ReadData[31:24] = DataMemory[Memory_Address+3];
                end
            endcase
        end else
            ReadData = 32'b0;
    end
endmodule