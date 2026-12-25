`timescale 1ns/1ps

// FORGECORE-A1
// Component: 4-bit Multiply-Accumulate
// Stage: A3.1

module mac_4bit (
    input  [3:0] A,
    input  [3:0] B,
    input  [7:0] Accumulator,
    output [7:0] Result
);

    wire [7:0] Product;

    assign Product = A * B;
    assign Result = Product + Accumulator;

endmodule
