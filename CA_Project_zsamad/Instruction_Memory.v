`timescale 1ns / 1ps
module Instruction_Memory(
    input  [31:0] Inst_Address,
    output reg [31:0] Instruction
);
    reg [7:0] InstructionMemory [255:0];
    integer k;

    initial begin
        for (k = 0; k < 256; k = k + 1)
            InstructionMemory[k] = 8'h00;

        {InstructionMemory[3],InstructionMemory[2],InstructionMemory[1],InstructionMemory[0]} = 32'h30000493; // 0x00 addi s1,x0,0x300 (switch addr)
        {InstructionMemory[7],InstructionMemory[6],InstructionMemory[5],InstructionMemory[4]} = 32'h20000913; // 0x04 addi s2,x0,0x200 (LED addr)
        {InstructionMemory[11],InstructionMemory[10],InstructionMemory[9],InstructionMemory[8]} = 32'h1F000113; // 0x08 addi sp,x0,0x1F0
        {InstructionMemory[15],InstructionMemory[14],InstructionMemory[13],InstructionMemory[12]} = 32'h00092023; // 0x0C sw x0,0(s2) clear LEDs
        {InstructionMemory[19],InstructionMemory[18],InstructionMemory[17],InstructionMemory[16]} = 32'h00500293; // 0x10 addi t0,x0,5
        {InstructionMemory[23],InstructionMemory[22],InstructionMemory[21],InstructionMemory[20]} = 32'h00A00313; // 0x14 addi t1,x0,10
        {InstructionMemory[27],InstructionMemory[26],InstructionMemory[25],InstructionMemory[24]} = 32'h0062C3B3; // 0x18 xor t2,t0,t1 (=15)
        {InstructionMemory[31],InstructionMemory[30],InstructionMemory[29],InstructionMemory[28]} = 32'h00792023; // 0x1C sw t2,0(s2) LEDs=000F
        {InstructionMemory[35],InstructionMemory[34],InstructionMemory[33],InstructionMemory[32]} = 32'h00F3CE13; // 0x20 xori t3,t2,15 (=0)
        {InstructionMemory[39],InstructionMemory[38],InstructionMemory[37],InstructionMemory[36]} = 32'h01C92023; // 0x24 sw t3,0(s2) LEDs=0000
        {InstructionMemory[43],InstructionMemory[42],InstructionMemory[41],InstructionMemory[40]} = 32'hFF000293; // 0x28 addi t0,x0,-16
        {InstructionMemory[47],InstructionMemory[46],InstructionMemory[45],InstructionMemory[44]} = 32'h4062DEB3; // 0x2C sra t4,t0,t1 (-16>>10 = -1)
        {InstructionMemory[51],InstructionMemory[50],InstructionMemory[49],InstructionMemory[48]} = 32'h01D92023; // 0x30 sw t4,0(s2) LEDs=FFFF
        {InstructionMemory[55],InstructionMemory[54],InstructionMemory[53],InstructionMemory[52]} = 32'h0004A283; // 0x34 WAIT: lw t0,0(s1)
        {InstructionMemory[59],InstructionMemory[58],InstructionMemory[57],InstructionMemory[56]} = 32'hFE028EE3; // 0x38 beq t0,x0,WAIT (-4)
        {InstructionMemory[63],InstructionMemory[62],InstructionMemory[61],InstructionMemory[60]} = 32'h008000EF; // 0x3C jal ra,SUB (+8 -> 0x44)
        {InstructionMemory[67],InstructionMemory[66],InstructionMemory[65],InstructionMemory[64]} = 32'hFE000AE3; // 0x40 beq x0,x0,WAIT (-12 -> 0x34)
        {InstructionMemory[71],InstructionMemory[70],InstructionMemory[69],InstructionMemory[68]} = 32'hFF810113; // 0x44 SUB: addi sp,sp,-8
        {InstructionMemory[75],InstructionMemory[74],InstructionMemory[73],InstructionMemory[72]} = 32'h00112223; // 0x48 sw ra,4(sp)
        {InstructionMemory[79],InstructionMemory[78],InstructionMemory[77],InstructionMemory[76]} = 32'h00812023; // 0x4C sw s0,0(sp)
        {InstructionMemory[83],InstructionMemory[82],InstructionMemory[81],InstructionMemory[80]} = 32'h00028413; // 0x50 addi s0,t0,0
        {InstructionMemory[87],InstructionMemory[86],InstructionMemory[85],InstructionMemory[84]} = 32'h00000513; // 0x54 addi a0,x0,0 (sum=0)
        {InstructionMemory[91],InstructionMemory[90],InstructionMemory[89],InstructionMemory[88]} = 32'h02040263; // 0x58 SUM_LOOP: beq s0,x0,DONE (+36 -> 0x7C)
        {InstructionMemory[95],InstructionMemory[94],InstructionMemory[93],InstructionMemory[92]} = 32'h00850533; // 0x5C add a0,a0,s0
        {InstructionMemory[99],InstructionMemory[98],InstructionMemory[97],InstructionMemory[96]} = 32'h00892023; // 0x60 sw s0,0(s2) show counter
        {InstructionMemory[103],InstructionMemory[102],InstructionMemory[101],InstructionMemory[100]} = 32'h07A00313; // 0x64 addi t1,x0,122
        {InstructionMemory[107],InstructionMemory[106],InstructionMemory[105],InstructionMemory[104]} = 32'h00C31313; // 0x68 slli t1,t1,12
        {InstructionMemory[111],InstructionMemory[110],InstructionMemory[109],InstructionMemory[108]} = 32'hFFF30313; // 0x6C DELAY: addi t1,t1,-1
        {InstructionMemory[115],InstructionMemory[114],InstructionMemory[113],InstructionMemory[112]} = 32'hFE031EE3; // 0x70 bne t1,x0,DELAY
        {InstructionMemory[119],InstructionMemory[118],InstructionMemory[117],InstructionMemory[116]} = 32'hFFF40413; // 0x74 addi s0,s0,-1
        {InstructionMemory[123],InstructionMemory[122],InstructionMemory[121],InstructionMemory[120]} = 32'hFE0000E3; // 0x78 beq x0,x0,SUM_LOOP (-32)
        {InstructionMemory[127],InstructionMemory[126],InstructionMemory[125],InstructionMemory[124]} = 32'h00A92023; // 0x7C DONE: sw a0,0(s2) show SUM
        {InstructionMemory[131],InstructionMemory[130],InstructionMemory[129],InstructionMemory[128]} = 32'h07A00313; // 0x80 addi t1,x0,122
        {InstructionMemory[135],InstructionMemory[134],InstructionMemory[133],InstructionMemory[132]} = 32'h00C31313; // 0x84 slli t1,t1,12
        {InstructionMemory[139],InstructionMemory[138],InstructionMemory[137],InstructionMemory[136]} = 32'hFFF30313; // 0x88 FINAL_DELAY: addi t1,t1,-1
        {InstructionMemory[143],InstructionMemory[142],InstructionMemory[141],InstructionMemory[140]} = 32'hFE031EE3; // 0x8C bne t1,x0,FINAL_DELAY
        {InstructionMemory[147],InstructionMemory[146],InstructionMemory[145],InstructionMemory[144]} = 32'h00012403; // 0x90 lw s0,0(sp)
        {InstructionMemory[151],InstructionMemory[150],InstructionMemory[149],InstructionMemory[148]} = 32'h00412083; // 0x94 lw ra,4(sp)
        {InstructionMemory[155],InstructionMemory[154],InstructionMemory[153],InstructionMemory[152]} = 32'h00810113; // 0x98 addi sp,sp,8
        {InstructionMemory[159],InstructionMemory[158],InstructionMemory[157],InstructionMemory[156]} = 32'h00008067; // 0x9C jalr x0,ra,0 (return)
    end

    always @(Inst_Address) begin
        Instruction[31:24] = InstructionMemory[Inst_Address + 3];
        Instruction[23:16] = InstructionMemory[Inst_Address + 2];
        Instruction[15:8]  = InstructionMemory[Inst_Address + 1];
        Instruction[7:0]   = InstructionMemory[Inst_Address];
    end
endmodule