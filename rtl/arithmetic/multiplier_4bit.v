`timescale 1ns/1ps

// FORGECORE-A1
// Component: 4-bit unsigned multiplier
// Stage: A2.1

module multiplier_4bit (
    input  [3:0] A,
    input  [3:0] B,
    output [7:0] Product
);

    wire [7:0] PP0;
    wire [7:0] PP1;
    wire [7:0] PP2;
    wire [7:0] PP3;

    assign PP0 = {4'b0000, (A & {4{B[0]}})};
    assign PP1 = {3'b000, (A & {4{B[1]}}), 1'b0};
    assign PP2 = {2'b00, (A & {4{B[2]}}), 2'b00};
    assign PP3 = {1'b0, (A & {4{B[3]}}), 3'b000};

    assign Product = PP0 + PP1 + PP2 + PP3;

endmodule
