`timescale 1ns/1ps

// FORGECORE-A1 - Full Adder Testbench
// Tests all 8 possible combinations of A, B and Cin.

module full_adder_tb;

    reg A;
    reg B;
    reg Cin;

    wire Sum;
    wire Cout;

    reg [1:0] expected;
    integer i;
    integer errors;

    // Device under test
    full_adder uut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    initial begin
        errors = 0;
        $display("A B Cin | Sum Cout | Result");
        $display("-----------------------------");

        for (i = 0; i < 8; i = i + 1) begin
            {A, B, Cin} = i;
            #1;

            // A + B + Cin gives {Cout, Sum}
            expected = A + B + Cin;

            if ({Cout, Sum} !== expected) begin
                $display("%b %b  %b  |  %b    %b   | FAIL (expected %b)", A, B, Cin, Sum, Cout, expected);
                errors = errors + 1;
            end else begin
                $display("%b %b  %b  |  %b    %b   | PASS", A, B, Cin, Sum, Cout);
            end
        end

        if (errors == 0)
            $display("\nALL 8 TESTS PASSED");
        else
            $display("\n%d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
