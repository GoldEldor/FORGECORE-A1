`timescale 1ns/1ps

module full_adder(input A, B, Cin, output Sum, Cout);
    assign Sum = A ^ B ^ Cin;
    assign Cout = (A & B) | (A & Cin) | (B & Cin);
endmodule

module adder_4bit(input [3:0] A, B, input Cin,
                  output [3:0] Sum, output Cout);
    wire [2:0] C;
    full_adder F0(A[0],B[0],Cin,Sum[0],C[0]);
    full_adder F1(A[1],B[1],C[0],Sum[1],C[1]);
    full_adder F2(A[2],B[2],C[1],Sum[2],C[2]);
    full_adder F3(A[3],B[3],C[2],Sum[3],Cout);
endmodule

module multiplier_4bit(input [3:0] A, B, output [7:0] Product);
    assign Product = A * B;
endmodule

module mac_4bit(input [3:0] A, B, input [7:0] Accumulator,
                output [7:0] Result);
    wire [7:0] Product;
    multiplier_4bit M(.A(A), .B(B), .Product(Product));
    assign Result = Product + Accumulator;
endmodule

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

    adder_4bit ADD(.A(A), .B(B), .Cin(Cin),
                   .Sum(Sum), .Cout(Add_carry));
    multiplier_4bit MUL(.A(A), .B(B), .Product(Product));
    mac_4bit MAC(.A(A), .B(B),
                 .Accumulator(Accumulator), .Result(MAC_result));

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
        .Accumulator(Accumulator),
        .Result(Result), .Carry_out(Carry_out)
    );
endmodule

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

module forgecore_controlled_system(
    input clk, reset, start,
    input [1:0] operation,
    input [3:0] A0, A1, B0, B1,
    input Cin,
    input [7:0] Acc00, Acc01, Acc10, Acc11,
    output reg [7:0] result00, result01, result10, result11,
    output reg carry00, carry01, carry10, carry11,
    output busy, done
);
    localparam IDLE = 2'b00;
    localparam EXECUTE = 2'b01;
    localparam COMPLETE = 2'b10;

    reg [1:0] state;
    reg [1:0] saved_operation;
    reg [3:0] saved_A0, saved_A1, saved_B0, saved_B1;
    reg saved_Cin;
    reg [7:0] saved_Acc00, saved_Acc01, saved_Acc10, saved_Acc11;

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
                IDLE: if(start) begin
                    saved_operation <= operation;
                    saved_A0 <= A0; saved_A1 <= A1;
                    saved_B0 <= B0; saved_B1 <= B1;
                    saved_Cin <= Cin;
                    saved_Acc00 <= Acc00; saved_Acc01 <= Acc01;
                    saved_Acc10 <= Acc10; saved_Acc11 <= Acc11;
                    state <= EXECUTE;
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

module sram_16x8(
    input clk, reset, write_enable,
    input [3:0] address,
    input [7:0] data_in,
    output [7:0] data_out
);
    reg [7:0] memory [0:15];
    integer i;
    always @(posedge clk) begin
        if(reset) begin
            for(i=0;i<16;i=i+1) memory[i] <= 8'b0;
        end else if(write_enable) begin
            memory[address] <= data_in;
        end
    end
    assign data_out = memory[address];
endmodule

module memory_controller(
    input clk, reset, request, write_request,
    input [3:0] address,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output busy, done
);
    localparam IDLE = 2'b00;
    localparam ACCESS = 2'b01;
    localparam COMPLETE = 2'b10;

    reg [1:0] state;
    reg saved_write;
    reg [3:0] saved_address;
    reg [7:0] saved_data;
    wire [7:0] memory_data;
    wire memory_write_enable;

    assign memory_write_enable = (state == ACCESS) && saved_write;
    assign busy = (state == ACCESS);
    assign done = (state == COMPLETE);

    sram_16x8 memory_unit(
        .clk(clk), .reset(reset),
        .write_enable(memory_write_enable),
        .address(saved_address),
        .data_in(saved_data),
        .data_out(memory_data)
    );

    always @(posedge clk) begin
        if(reset) begin
            state <= IDLE;
            saved_write <= 0;
            saved_address <= 0;
            saved_data <= 0;
            data_out <= 0;
        end else begin
            case(state)
                IDLE: if(request) begin
                    saved_write <= write_request;
                    saved_address <= address;
                    saved_data <= data_in;
                    state <= ACCESS;
                end
                ACCESS: begin
                    if(!saved_write) data_out <= memory_data;
                    state <= COMPLETE;
                end
                COMPLETE: state <= IDLE;
                default: state <= IDLE;
            endcase
        end
    end
endmodule

module forgecore_full_system(
    input clk, reset,
    input start,
    input [1:0] operation,
    input [3:0] A0, A1, B0, B1,
    input Cin,
    input [7:0] Acc00, Acc01, Acc10, Acc11,
    output [7:0] result00, result01, result10, result11,
    output carry00, carry01, carry10, carry11,
    output compute_busy, compute_done,
    input memory_request, memory_write,
    input [3:0] memory_address,
    input [7:0] memory_data_in,
    output [7:0] memory_data_out,
    output memory_busy, memory_done
);
    forgecore_controlled_system processor(
        .clk(clk), .reset(reset), .start(start),
        .operation(operation),
        .A0(A0), .A1(A1), .B0(B0), .B1(B1), .Cin(Cin),
        .Acc00(Acc00), .Acc01(Acc01), .Acc10(Acc10), .Acc11(Acc11),
        .result00(result00), .result01(result01),
        .result10(result10), .result11(result11),
        .carry00(carry00), .carry01(carry01),
        .carry10(carry10), .carry11(carry11),
        .busy(compute_busy), .done(compute_done)
    );

    memory_controller memory(
        .clk(clk), .reset(reset),
        .request(memory_request), .write_request(memory_write),
        .address(memory_address), .data_in(memory_data_in),
        .data_out(memory_data_out),
        .busy(memory_busy), .done(memory_done)
    );
endmodule
