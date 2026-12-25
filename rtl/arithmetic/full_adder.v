// ==========================================
// FORGECORE-A1
// Component: Full Adder
// Stage: A1.1
// Language: Verilog
// ==========================================

// A full adder adds three binary inputs:
// A, B and Cin.

module full_adder (
    input A,       // First binary input
    input B,       // Second binary input
    input Cin,     // Carry input

    output Sum,    // Sum result
    output Cout    // Carry output
);

    // Calculate the sum
    assign Sum = A ^ B ^ Cin;

    // Calculate the carry output
    assign Cout = (A & B) | (A & Cin) | (B & Cin);

endmodule

// ==========================================
// End of FORGECORE-A1 Full Adder
// ==========================================
