`timescale 1ns / 1ps
module Top_FPGA(
    input clk_100m, // Board's 100 MHz clock
    input reset,
    input [15:0] sw,
    output [15:0] led
);
    reg [6:0] counter = 0;
    reg clk_1m_reg = 0;
    
    // Divide 100MHz by 100 to get 1MHz (toggle every 50 cycles)
    always @(posedge clk_100m) begin
        if (counter == 49) begin
            counter <= 0;
            clk_1m_reg <= ~clk_1m_reg;
        end else begin
            counter <= counter + 1;
        end
    end
    
    wire clk_1m;
    BUFG bufg_inst (.I(clk_1m_reg), .O(clk_1m));

    // Synchronize inputs to the 1 MHz clock domain
    reg [1:0] reset_sync = 2'b11;
    reg [15:0] sw_sync_1 = 0, sw_sync_2 = 0;
    always @(posedge clk_1m) begin
        reset_sync <= {reset_sync[0], reset};
        sw_sync_1 <= sw;
        sw_sync_2 <= sw_sync_1;
    end

    TopLevelProcessor cpu (
        .clk(clk_1m),
        .reset(reset_sync[1]),
        .sw(sw_sync_2),
        .led(led)
    );
endmodule