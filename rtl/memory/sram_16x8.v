`timescale 1ns/1ps

module sram_16x8 (
    input clk,
    input reset,
    input write_enable,
    input [3:0] address,
    input [7:0] data_in,
    output [7:0] data_out
);

    reg [7:0] memory [0:15];
    integer i;

    // Reset and synchronous writing
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 16; i = i + 1)
                memory[i] <= 8'b0;
        end
        else if (write_enable) begin
            memory[address] <= data_in;
        end
    end

    // Asynchronous reading
    assign data_out = memory[address];

endmodule
