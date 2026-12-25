`timescale 1ns/1ps

// ==========================================
// FORGECORE-A1
// Component: 4-bit Adder Testbench
// Stage: A1.3
// Language: Verilog
// ==========================================

// Exhaustively tests every pair of 4-bit inputs
// with both possible initial carry values.

module adder_4bit_tb;

    reg [3:0] A;
    reg [3:0] B;
    reg Cin;

    wire [3:0] Sum;
    wire Cout;

    reg [4:0] expected;
    integer a_value;
    integer b_value;
    integer cin_value;
    integer tests;
    integer errors;

    // Device under test
    adder_4bit uut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    initial begin
        tests = 0;
        errors = 0;

        for (a_value = 0; a_value < 16; a_value = a_value + 1) begin
            for (b_value = 0; b_value < 16; b_value = b_value + 1) begin
                for (cin_value = 0; cin_value < 2; cin_value = cin_value + 1) begin
                    A = a_value;
                    B = b_value;
                    Cin = cin_value;
                    #1;

                    // The expected result is 5 bits:
                    // {Cout, Sum}
                    expected = A + B + Cin;
                    tests = tests + 1;

                    if ({Cout, Sum} !== expected) begin
                        $display(
                            "FAIL: A=%b B=%b Cin=%b | got %b_%b expected %b",
                            A, B, Cin, Cout, Sum, expected
                        );
                        errors = errors + 1;
                    end
                end
            end
        end

        $display("--------------------------------");
        $display("Tests run: %0d", tests);
        $display("Errors: %0d", errors);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED");

        $finish;
    end

endmodule

// ==========================================
// End of FORGECORE-A1 4-bit Adder Testbench
// ==========================================
