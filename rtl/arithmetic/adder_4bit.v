// ==========================================
// FORGECORE-A1
// Component: 4-bit Ripple-Carry Adder
// Stage: A1.2
// Language: Verilog
// ==========================================

// This module connects four reusable full adders.
// Each carry output feeds the next full adder.

module adder_4bit (
    input  [3:0] A,       // First 4-bit number
    input  [3:0] B,       // Second 4-bit number
    input        Cin,     // Initial carry input

    output [3:0] Sum,     // 4-bit sum result
    output       Cout     // Final carry output
);

    // Carry wires between the four full adders
    wire [2:0] C;

    // Bit 0: first full adder
    full_adder FA0 (
        .A(A[0]),
        .B(B[0]),
        .Cin(Cin),
        .Sum(Sum[0]),
        .Cout(C[0])
    );

    // Bit 1: second full adder
    full_adder FA1 (
        .A(A[1]),
        .B(B[1]),
        .Cin(C[0]),
        .Sum(Sum[1]),
        .Cout(C[1])
    );

    // Bit 2: third full adder
    full_adder FA2 (
        .A(A[2]),
        .B(B[2]),
        .Cin(C[1]),
        .Sum(Sum[2]),
        .Cout(C[2])
    );

    // Bit 3: fourth full adder
    full_adder FA3 (
        .A(A[3]),
        .B(B[3]),
        .Cin(C[2]),
        .Sum(Sum[3]),
        .Cout(Cout)
    );

endmodule

// ==========================================
// End of FORGECORE-A1 4-bit Adder
// ==========================================
