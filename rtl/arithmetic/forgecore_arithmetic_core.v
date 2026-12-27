`timescale 1ns/1ps

module full_adder (
    input A,
    input B,
    input Cin,
    output Sum,
    output Cout
);
    assign Sum = A ^ B ^ Cin;
    assign Cout = (A & B) | (A & Cin) | (B & Cin);
endmodule

module adder_4bit (
    input [3:0] A,
    input [3:0] B,
    input Cin,
    output [3:0] Sum,
    output Cout
);
    wire [2:0] C;
    full_adder FA0(A[0], B[0], Cin,  Sum[0], C[0]);
    full_adder FA1(A[1], B[1], C[0], Sum[1], C[1]);
    full_adder FA2(A[2], B[2], C[1], Sum[2], C[2]);
    full_adder FA3(A[3], B[3], C[2], Sum[3], Cout);
endmodule

module multiplier_4bit (
    input [3:0] A,
    input [3:0] B,
    output [7:0] Product
);
    assign Product = A * B;
endmodule

module mac_4bit (
    input [3:0] A,
    input [3:0] B,
    input [7:0] Accumulator,
    output [7:0] Result
);
    wire [7:0] Product;
    multiplier_4bit multiplier_inst (
        .A(A),
        .B(B),
        .Product(Product)
    );
    assign Result = Product + Accumulator;
endmodule

module forgecore_arithmetic_core (
    input [1:0] operation,
    input [3:0] A,
    input [3:0] B,
    input Cin,
    input [7:0] Accumulator,
    output reg [7:0] Result,
    output reg Carry_out
);
    wire [3:0] Sum;
    wire Add_carry;
    wire [7:0] Product;
    wire [7:0] MAC_result;

    adder_4bit adder (
        .A(A), .B(B), .Cin(Cin),
        .Sum(Sum), .Cout(Add_carry)
    );

    multiplier_4bit multiplier (
        .A(A), .B(B), .Product(Product)
    );

    mac_4bit mac (
        .A(A), .B(B), .Accumulator(Accumulator),
        .Result(MAC_result)
    );

    always @(*) begin
        Result = 8'b0;
        Carry_out = 1'b0;
        case (operation)
            2'b00: begin
                Result = {3'b000, Add_carry, Sum};
                Carry_out = Add_carry;
            end
            2'b01: Result = Product;
            2'b10: Result = MAC_result;
            default: begin
                Result = 8'b0;
                Carry_out = 1'b0;
            end
        endcase
    end
endmodule
