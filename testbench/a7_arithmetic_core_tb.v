`timescale 1ns/1ps

module testbench;

    reg [1:0] operation;
    reg [3:0] A, B;
    reg Cin;
    reg [7:0] Accumulator;

    wire [7:0] Result;
    wire Carry_out;

    integer tests = 0;
    integer errors = 0;

    forgecore_arithmetic_core dut (
        .operation(operation),
        .A(A),
        .B(B),
        .Cin(Cin),
        .Accumulator(Accumulator),
        .Result(Result),
        .Carry_out(Carry_out)
    );

    task check_result;
        input [1:0] op;
        input [3:0] a;
        input [3:0] b;
        input cin;
        input [7:0] acc;
        input [7:0] expected;
        input expected_carry;

        begin
            operation = op;
            A = a;
            B = b;
            Cin = cin;
            Accumulator = acc;

            #5;
            tests = tests + 1;

            if (Result !== expected ||
                Carry_out !== expected_carry) begin
                errors = errors + 1;
                $display(
                    "ERROR: OP=%b A=%d B=%d Expected=%h Got=%h Carry=%b",
                    op, a, b, expected, Result, Carry_out
                );
            end
        end
    endtask

    initial begin

        operation = 0;
        A = 0;
        B = 0;
        Cin = 0;
        Accumulator = 0;

        // ADDITION TESTS
        $display("Testing addition...");

        check_result(0, 3, 4, 0, 0, 7, 0);
        check_result(0, 15, 1, 0, 0, 16, 1);
        check_result(0, 7, 8, 1, 0, 16, 1);
        check_result(0, 0, 0, 0, 0, 0, 0);

        // MULTIPLICATION TESTS
        $display("Testing multiplication...");

        check_result(1, 3, 4, 0, 0, 12, 0);
        check_result(1, 15, 15, 0, 0, 225, 0);
        check_result(1, 7, 8, 0, 0, 56, 0);
        check_result(1, 0, 15, 0, 0, 0, 0);

        // MAC TESTS
        $display("Testing MAC...");

        check_result(2, 3, 4, 0, 5, 17, 0);
        check_result(2, 15, 15, 0, 20, 245, 0);
        check_result(2, 7, 8, 0, 100, 156, 0);
        check_result(2, 0, 15, 0, 200, 200, 0);

        // INVALID OPERATION
        $display("Testing invalid operation...");

        check_result(3, 5, 5, 0, 0, 0, 0);

        // RESULTS
        $display("");
        $display("==============================");
        $display("A7.1 ARITHMETIC CORE RESULTS");
        $display("==============================");
        $display("Tests: %0d", tests);
        $display("Errors: %0d", errors);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED");

        $finish;

    end

endmodule
