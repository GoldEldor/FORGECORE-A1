module testbench;

    reg clk = 0;
    reg reset = 0;
    reg start = 0;

    reg [1:0] operation;
    reg [3:0] A0, A1, B0, B1;
    reg Cin;
    reg [7:0] Acc00, Acc01, Acc10, Acc11;

    wire busy, done;
    wire [7:0] result00, result01, result10, result11;
    wire carry00, carry01, carry10, carry11;

    integer tests = 0;
    integer errors = 0;

    forgecore_controlled_system dut (
        .clk(clk), .reset(reset), .start(start),
        .operation(operation),
        .A0(A0), .A1(A1), .B0(B0), .B1(B1),
        .Cin(Cin),
        .Acc00(Acc00), .Acc01(Acc01),
        .Acc10(Acc10), .Acc11(Acc11),
        .busy(busy), .done(done),
        .result00(result00), .result01(result01),
        .result10(result10), .result11(result11),
        .carry00(carry00), .carry01(carry01),
        .carry10(carry10), .carry11(carry11)
    );

    always #5 clk = ~clk;

    task check_result;
        input [7:0] actual;
        input [7:0] expected;
        begin
            tests = tests + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("ERROR: Expected %0d, got %0d", expected, actual);
            end
        end
    endtask

    task check_carry;
        input actual;
        input expected;
        begin
            tests = tests + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("ERROR: Carry expected %0d, got %0d", expected, actual);
            end
        end
    endtask

    task run_job;
        input [7:0] e00, e01, e10, e11;
        input c00, c01, c10, c11;
        begin
            @(negedge clk);
            start = 1;
            @(negedge clk);
            start = 0;
            wait(done == 1);
            #1;
            check_result(result00, e00);
            check_result(result01, e01);
            check_result(result10, e10);
            check_result(result11, e11);
            check_carry(carry00, c00);
            check_carry(carry01, c01);
            check_carry(carry10, c10);
            check_carry(carry11, c11);
            wait(busy == 0);
            @(negedge clk);
        end
    endtask

    initial begin
        operation = 0;
        A0 = 3; A1 = 9;
        B0 = 4; B1 = 8;
        Cin = 0;
        Acc00 = 1; Acc01 = 2;
        Acc10 = 3; Acc11 = 4;

        $display("Testing controller reset...");
        reset = 1;
        #1;

        tests = tests + 1;
        if (busy !== 0) begin
            errors = errors + 1;
            $display("ERROR: Controller busy during reset");
        end

        tests = tests + 1;
        if (done !== 0) begin
            errors = errors + 1;
            $display("ERROR: Done active during reset");
        end

        @(negedge clk);
        reset = 0;

        $display("Testing controlled multiplication...");
        operation = 2'b01;
        run_job(12, 24, 36, 72, 0, 0, 0, 0);

        $display("Testing controlled addition...");
        operation = 2'b00;
        run_job(7, 11, 13, 17, 0, 0, 0, 1);

        $display("Testing controlled MAC...");
        operation = 2'b10;
        run_job(13, 26, 39, 76, 0, 0, 0, 0);

        $display("Testing invalid operation...");
        operation = 2'b11;
        run_job(0, 0, 0, 0, 0, 0, 0, 0);

        $display("");
        $display("==============================");
        $display("A7.3 CONTROL INTEGRATION RESULTS");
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
