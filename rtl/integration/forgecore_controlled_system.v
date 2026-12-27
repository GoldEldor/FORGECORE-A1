 \`timescale 1ns/1ps

// FULL ADDER
module full_adder(
    input A, B, Cin,
    output Sum, Cout
);
    assign Sum = A ^ B ^ Cin;
    assign Cout = (A & B) | (A & Cin) | (B & Cin);
endmodule

// 4-BIT ADDER
module adder_4bit(
    input [3:0] A, B,
    input Cin,
    output [3:0] Sum,
    output Cout
);
    wire [2:0] C;
    full_adder F0(A[0],B[0],Cin,Sum[0],C[0]);
    full_adder F1(A[1],B[1],C[0],Sum[1],C[1]);
    full_adder F2(A[2],B[2],C[1],Sum[2],C[2]);
    full_adder F3(A[3],B[3],C[2],Sum[3],Cout);
endmodule

// MULTIPLIER
module multiplier_4bit(
    input [3:0] A, B,
    output [7:0] Product
);
    assign Product = A * B;
endmodule

// MAC
module mac_4bit(
    input [3:0] A, B,
    input [7:0] Accumulator,
    output [7:0] Result
);
    wire [7:0] Product;
    multiplier_4bit M(.A(A), .B(B), .Product(Product));
    assign Result = Product + Accumulator;
endmodule

// ARITHMETIC CORE
module forgecore_arithmetic_core(
    input [1:0] operation,
    input [3:0] A, B,
    input Cin,
    input [7:0] Accumulator,
    output reg [7:0] Result,
    output reg Carry_out
);
    wire [3:0] Sum;
    wire Add_carry;
    wire [7:0] Product;
    wire [7:0] MAC_result;

    adder_4bit ADD(.A(A), .B(B), .Cin(Cin), .Sum(Sum), .Cout(Add_carry));
    multiplier_4bit MUL(.A(A), .B(B), .Product(Product));
    mac_4bit MAC(.A(A), .B(B), .Accumulator(Accumulator), .Result(MAC_result));

    always @(*) begin
        Result = 0;
        Carry_out = 0;
        case(operation)
            2'b00: begin
                Result = {3'b000,Add_carry,Sum};
                Carry_out = Add_carry;
            end
            2'b01: Result = Product;
            2'b10: Result = MAC_result;
            default: begin
                Result = 0;
                Carry_out = 0;
            end
        endcase
    end
endmodule

// PROCESSING ELEMENT
module forgecore_processing_element(
    input [1:0] operation,
    input [3:0] A, B,
    input Cin,
    input [7:0] Accumulator,
    output [7:0] Result,
    output Carry_out
);
    forgecore_arithmetic_core CORE(
        .operation(operation), .A(A), .B(B), .Cin(Cin),
        .Accumulator(Accumulator), .Result(Result), .Carry_out(Carry_out)
    );
endmodule

// 2x2 PROCESSING ARRAY
module forgecore_processing_array_2x2(
    input [1:0] operation,
    input [3:0] A0, A1,
    input [3:0] B0, B1,
    input Cin,
    input [7:0] Acc00, Acc01,
    input [7:0] Acc10, Acc11,
    output [7:0] result00, result01,
    output [7:0] result10, result11,
    output carry00, carry01,
    output carry10, carry11
);
    forgecore_processing_element PE00(operation,A0,B0,Cin,Acc00,result00,carry00);
    forgecore_processing_element PE01(operation,A0,B1,Cin,Acc01,result01,carry01);
    forgecore_processing_element PE10(operation,A1,B0,Cin,Acc10,result10,carry10);
    forgecore_processing_element PE11(operation,A1,B1,Cin,Acc11,result11,carry11);
endmodule

// A7.3 CONTROL UNIT + PROCESSING ARRAY
module forgecore_controlled_system(
    input clk,
    input reset,
    input start,
    input [1:0] operation,
    input [3:0] A0, A1,
    input [3:0] B0, B1,
    input Cin,
    input [7:0] Acc00, Acc01,
    input [7:0] Acc10, Acc11,
    output reg [7:0] result00, result01,
    output reg [7:0] result10, result11,
    output reg carry00, carry01,
    output reg carry10, carry11,
    output busy,
    output done
);
    localparam IDLE = 2'b00;
    localparam EXECUTE = 2'b01;
    localparam COMPLETE = 2'b10;

    reg [1:0] state;
    reg [1:0] saved_operation;
    reg [3:0] saved_A0, saved_A1;
    reg [3:0] saved_B0, saved_B1;
    reg saved_Cin;
    reg [7:0] saved_Acc00, saved_Acc01;
    reg [7:0] saved_Acc10, saved_Acc11;

    wire [7:0] array00, array01, array10, array11;
    wire array_carry00, array_carry01, array_carry10, array_carry11;

    assign busy = (state != IDLE);
    assign done = (state == COMPLETE);

    forgecore_processing_array_2x2 ARRAY(
        .operation(saved_operation),
        .A0(saved_A0), .A1(saved_A1),
        .B0(saved_B0), .B1(saved_B1),
        .Cin(saved_Cin),
        .Acc00(saved_Acc00), .Acc01(saved_Acc01),
        .Acc10(saved_Acc10), .Acc11(saved_Acc11),
        .result00(array00), .result01(array01),
        .result10(array10), .result11(array11),
        .carry00(array_carry00), .carry01(array_carry01),
        .carry10(array_carry10), .carry11(array_carry11)
    );

    always @(posedge clk or posedge reset) begin
        if(reset) begin
            state <= IDLE;
            saved_operation <= 0;
            saved_A0 <= 0; saved_A1 <= 0;
            saved_B0 <= 0; saved_B1 <= 0;
            saved_Cin <= 0;
            saved_Acc00 <= 0; saved_Acc01 <= 0;
            saved_Acc10 <= 0; saved_Acc11 <= 0;
            result00 <= 0; result01 <= 0;
            result10 <= 0; result11 <= 0;
            carry00 <= 0; carry01 <= 0;
            carry10 <= 0; carry11 <= 0;
        end else begin
            case(state)
                IDLE: begin
                    if(start) begin
                        saved_operation <= operation;
                        saved_A0 <= A0; saved_A1 <= A1;
                        saved_B0 <= B0; saved_B1 <= B1;
                        saved_Cin <= Cin;
                        saved_Acc00 <= Acc00; saved_Acc01 <= Acc01;
                        saved_Acc10 <= Acc10; saved_Acc11 <= Acc11;
                        state <= EXECUTE;
                    end
                end
                EXECUTE: begin
                    result00 <= array00; result01 <= array01;
                    result10 <= array10; result11 <= array11;
                    carry00 <= array_carry00; carry01 <= array_carry01;
                    carry10 <= array_carry10; carry11 <= array_carry11;
                    state <= COMPLETE;
                end
                COMPLETE: state <= IDLE;
                default: state <= IDLE;
            endcase
        end
    end
endmodule
