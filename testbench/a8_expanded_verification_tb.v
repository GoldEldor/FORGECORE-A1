`timescale 1ns/1ps

module testbench;

    reg clk = 0;
    reg reset = 0;

    reg start = 0;
    reg [1:0] operation = 0;
    reg [3:0] A0 = 0, A1 = 0, B0 = 0, B1 = 0;
    reg Cin = 0;
    reg [7:0] Acc00 = 0, Acc01 = 0;
    reg [7:0] Acc10 = 0, Acc11 = 0;

    wire [7:0] result00, result01, result10, result11;
    wire carry00, carry01, carry10, carry11;
    wire compute_busy, compute_done;

    reg memory_request = 0;
    reg memory_write = 0;
    reg [3:0] memory_address = 0;
    reg [7:0] memory_data_in = 0;

    wire [7:0] memory_data_out;
    wire memory_busy, memory_done;

    integer tests = 0;
    integer errors = 0;
    integer a, b, i;
    reg [7:0] expected;

    forgecore_full_system DUT (
        .clk(clk),
        .reset(reset),

        .start(start),
        .operation(operation),

        .A0(A0), .A1(A1),
        .B0(B0), .B1(B1),
        .Cin(Cin),

        .Acc00(Acc00), .Acc01(Acc01),
        .Acc10(Acc10), .Acc11(Acc11),

        .result00(result00),
        .result01(result01),
        .result10(result10),
        .result11(result11),

        .carry00(carry00),
        .carry01(carry01),
        .carry10(carry10),
        .carry11(carry11),

        .compute_busy(compute_busy),
        .compute_done(compute_done),

        .memory_request(memory_request),
        .memory_write(memory_write),
        .memory_address(memory_address),
        .memory_data_in(memory_data_in),
        .memory_data_out(memory_data_out),
        .memory_busy(memory_busy),
        .memory_done(memory_done)
    );

    always #5 clk = ~clk;

    task check8;
        input [7:0] actual;
        input [7:0] wanted;
        begin
            tests = tests + 1;
            if (actual !== wanted) begin
                errors = errors + 1;
                $display("ERROR: Expected %0d, got %0d",
                         wanted, actual);
            end
        end
    endtask

    task check1;
        input actual;
        input wanted;
        begin
            tests = tests + 1;
            if (actual !== wanted) begin
                errors = errors + 1;
                $display("ERROR: Expected bit %b, got %b",
                         wanted, actual);
            end
        end
    endtask

    task launch_compute;
        input [1:0] op;
        input [3:0] x;
        input [3:0] y;
        input [7:0] ac0;
        input [7:0] ac1;
        input [7:0] ac2;
        input [7:0] ac3;

        begin
            @(negedge clk);

            operation = op;

            A0 = x;
            A1 = x;
            B0 = y;
            B1 = y;

            Cin = 0;

            Acc00 = ac0;
            Acc01 = ac1;
            Acc10 = ac2;
            Acc11 = ac3;

            start = 1;

            @(negedge clk);
            start = 0;

            wait(compute_done === 1'b1);

            @(negedge clk);

            wait(compute_busy === 1'b0);
        end
    endtask

    task memory_transaction;
        input write_mode;
        input [3:0] address_value;
        input [7:0] data_value;

        begin
            @(negedge clk);

            memory_write = write_mode;
            memory_address = address_value;
            memory_data_in = data_value;
            memory_request = 1;

            @(negedge clk);
            memory_request = 0;

            wait(memory_done === 1'b1);

            @(negedge clk);

            if (!write_mode)
                check8(memory_data_out, data_value);

            wait(memory_done === 1'b0);
        end
    endtask

    initial begin

        $display("");
        $display("A8.1: EXPANDED FORGECORE VERIFICATION");
        $display("------------------------------------");

        // INITIAL RESET

        reset = 1;

        repeat (2) @(negedge clk);

        reset = 0;

        $display("Testing exhaustive addition...");

        // ADDITION: ALL 256 A/B PAIRS

        for (a = 0; a < 16; a = a + 1) begin
            for (b = 0; b < 16; b = b + 1) begin

                launch_compute(
                    2'b00, a[3:0], b[3:0],
                    0, 0, 0, 0
                );

                expected = a + b;

                check8(result00, expected);
                check8(result01, expected);
                check8(result10, expected);
                check8(result11, expected);

                check1(carry00, (a+b) > 15);
                check1(carry01, (a+b) > 15);
                check1(carry10, (a+b) > 15);
                check1(carry11, (a+b) > 15);

            end
        end

        $display("Addition checks completed.");

        // MULTIPLICATION: ALL 256 A/B PAIRS

        $display("Testing exhaustive multiplication...");

        for (a = 0; a < 16; a = a + 1) begin
            for (b = 0; b < 16; b = b + 1) begin

                launch_compute(
                    2'b01, a[3:0], b[3:0],
                    0, 0, 0, 0
                );

                expected = a * b;

                check8(result00, expected);
                check8(result01, expected);
                check8(result10, expected);
                check8(result11, expected);

            end
        end

        $display("Multiplication checks completed.");

        // MAC: ALL 256 A/B PAIRS
        // Four different accumulators.

        $display("Testing exhaustive MAC...");

        for (a = 0; a < 16; a = a + 1) begin
            for (b = 0; b < 16; b = b + 1) begin

                launch_compute(
                    2'b10, a[3:0], b[3:0],
                    8'h11, 8'h22, 8'h33, 8'h44
                );

                check8(result00, (a*b + 8'h11));
                check8(result01, (a*b + 8'h22));
                check8(result10, (a*b + 8'h33));
                check8(result11, (a*b + 8'h44));

            end
        end

        $display("MAC checks completed.");

        // SRAM: WRITE ALL 16 ADDRESSES

        $display("Testing all SRAM addresses...");

        for (i = 0; i < 16; i = i + 1) begin

            expected = (i * 13) ^ 8'hA5;

            memory_transaction(
                1'b1,
                i[3:0],
                expected
            );

        end

        // SRAM: READ ALL 16 ADDRESSES

        $display("Reading all SRAM addresses...");

        for (i = 0; i < 16; i = i + 1) begin

            expected = (i * 13) ^ 8'hA5;

            memory_transaction(
                1'b0,
                i[3:0],
                expected
            );

        end

        // RESET MEMORY

        $display("Testing memory reset...");

        @(negedge clk);
        reset = 1;

        @(negedge clk);
        reset = 0;

        // VERIFY ALL 16 LOCATIONS CLEARED

        for (i = 0; i < 16; i = i + 1) begin

            memory_transaction(
                1'b0,
                i[3:0],
                8'h00
            );

        end

        // FINAL RESULTS

        $display("");
        $display("==================================");
        $display("A8.1 EXPANDED VERIFICATION RESULTS");
        $display("==================================");
        $display("Tests: %0d", tests);
        $display("Errors: %0d", errors);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("VERIFICATION FAILED");

        $display("==================================");

        $finish;

    end

endmodule
