`timescale 1ns / 1ps
module Branch_unit(
    input  [2:0] funct3,
    input  [31:0] ReadData1, ReadData2,
    output reg branchSel
);
    initial branchSel = 0;

    always @(*) begin
        case (funct3)
            3'b000: branchSel = (ReadData1 == ReadData2) ? 1 : 0;
            3'b001: branchSel = (ReadData1 != ReadData2) ? 1 : 0;
            3'b100: branchSel = ($signed(ReadData1) <  $signed(ReadData2)) ? 1 : 0; // BLT SIGNED
            3'b101: branchSel = ($signed(ReadData1) >= $signed(ReadData2)) ? 1 : 0; // BGE SIGNED
            3'b110: branchSel = (ReadData1 <  ReadData2) ? 1 : 0;
            3'b111: branchSel = (ReadData1 >= ReadData2) ? 1 : 0;
            default: branchSel = 0;
        endcase
    end
endmodule