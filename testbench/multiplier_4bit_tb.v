`timescale 1ns/1ps

// FORGECORE-A1 - 4-bit unsigned multiplier testbench
// Exhaustively checks all 16 x 16 input combinations.

module multiplier_4bit_tb;

    reg [3:0] A;
    reg [3:0] B;
    wire [7:0] Product;
    reg [7:0] expected;

    integer a, b;
    integer errors;
    integer tests;

    multiplier_4bit uut (
        .A(A),
        .B(B),
        .Product(Product)
    );

    initial begin
        errors = 0;
        tests = 0;

        for (a = 0; a < 16; a = a + 1) begin
            for (b = 0; b < 16; b = b + 1) begin
                A = a;
                B = b;
                #1;
                expected = A * B;
                tests = tests + 1;

                if (Product !== expected) begin
                    errors = errors + 1;
                    $display("FAIL: A=%d B=%d Product=%d Expected=%d",
                             A, B, Product, expected);
                end
            end
        end

        $display("Tests run: %d", tests);
        $display("Errors: %d", errors);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");

        $finish;
    end

endmodule
