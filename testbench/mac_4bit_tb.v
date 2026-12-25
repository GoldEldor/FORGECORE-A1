`timescale 1ns/1ps

// FORGECORE-A1
// Component: 4-bit MAC testbench
// Stage: A3.1

module mac_4bit_tb;

    reg [3:0] A;
    reg [3:0] B;
    reg [7:0] Accumulator;

    wire [7:0] Result;
    reg [7:0] Expected;

    integer a, b, c;
    integer errors;
    integer tests;

    reg [7:0] accumulator_values [0:3];

    mac_4bit uut (
        .A(A),
        .B(B),
        .Accumulator(Accumulator),
        .Result(Result)
    );

    initial begin
        errors = 0;
        tests = 0;

        accumulator_values[0] = 8'd0;
        accumulator_values[1] = 8'd1;
        accumulator_values[2] = 8'd100;
        accumulator_values[3] = 8'd255;

        for (c = 0; c < 4; c = c + 1) begin
            for (a = 0; a < 16; a = a + 1) begin
                for (b = 0; b < 16; b = b + 1) begin
                    A = a;
                    B = b;
                    Accumulator = accumulator_values[c];
                    #1;
                    Expected = (A * B) + Accumulator;
                    tests = tests + 1;

                    if (Result !== Expected) begin
                        errors = errors + 1;
                        $display(
                            "FAIL: A=%d B=%d Acc=%d Result=%d Expected=%d",
                            A, B, Accumulator, Result, Expected
                        );
                    end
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
