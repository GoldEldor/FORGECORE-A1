module testbench;
    reg clk = 0;
    reg reset = 0;
    reg start = 0;
    reg [1:0] operation = 0;
    reg [3:0] A0 = 0, A1 = 0, B0 = 0, B1 = 0;
    reg Cin = 0;
    reg [7:0] Acc00 = 0, Acc01 = 0;
    reg [7:0] Acc10 = 0, Acc11 = 0;
    reg memory_request = 0;
    reg memory_write = 0;
    reg [3:0] memory_address = 0;
    reg [7:0] memory_data_in = 0;

    wire [7:0] result00, result01, result10, result11;
    wire carry00, carry01, carry10, carry11;
    wire compute_busy, compute_done;
    wire [7:0] memory_data_out;
    wire memory_busy, memory_done;

    integer tests = 0;
    integer errors = 0;

    forgecore_full_system dut(
        .clk(clk), .reset(reset),
        .start(start), .operation(operation),
        .A0(A0), .A1(A1), .B0(B0), .B1(B1), .Cin(Cin),
        .Acc00(Acc00), .Acc01(Acc01), .Acc10(Acc10), .Acc11(Acc11),
        .result00(result00), .result01(result01),
        .result10(result10), .result11(result11),
        .carry00(carry00), .carry01(carry01),
        .carry10(carry10), .carry11(carry11),
        .compute_busy(compute_busy), .compute_done(compute_done),
        .memory_request(memory_request), .memory_write(memory_write),
        .memory_address(memory_address), .memory_data_in(memory_data_in),
        .memory_data_out(memory_data_out),
        .memory_busy(memory_busy), .memory_done(memory_done)
    );

    always #5 clk = ~clk;

    task check_value;
        input [7:0] actual, expected;
        input [8*40-1:0] label_text;
        begin
            tests = tests + 1;
            if(actual !== expected) begin
                errors = errors + 1;
                $display("ERROR %0s: expected %0d, got %0d",
                         label_text, expected, actual);
            end
        end
    endtask

    task check_carry;
        input actual, expected;
        input [8*40-1:0] label_text;
        begin
            tests = tests + 1;
            if(actual !== expected) begin
                errors = errors + 1;
                $display("ERROR %0s: expected %b, got %b",
                         label_text, expected, actual);
            end
        end
    endtask

    task run_compute;
        begin
            @(negedge clk);
            start = 1;
            @(negedge clk);
            start = 0;
            wait(compute_done == 1);
            #1;
        end
    endtask

    task wait_compute_idle;
        begin
            wait(compute_busy == 0);
            @(negedge clk);
        end
    endtask

    task memory_write_job;
        input [3:0] address_value;
        input [7:0] data_value;
        begin
            @(negedge clk);
            memory_address = address_value;
            memory_data_in = data_value;
            memory_write = 1;
            memory_request = 1;
            @(negedge clk);
            memory_request = 0;
            wait(memory_done == 1);
            @(negedge clk);
            memory_write = 0;
        end
    endtask

    task memory_read_check;
        input [3:0] address_value;
        input [7:0] expected_value;
        begin
            @(negedge clk);
            memory_address = address_value;
            memory_write = 0;
            memory_request = 1;
            @(negedge clk);
            memory_request = 0;
            wait(memory_done == 1);
            #1;
            check_value(memory_data_out, expected_value,
                        "Final memory readback");
            @(negedge clk);
        end
    endtask

    initial begin
        $display("A7.5: FINAL FORGECORE VERIFICATION");
        $display("----------------------------------");

        $display("Checking initial reset...");
        reset = 1;
        #2;
        tests = tests + 1;
        if(compute_busy !== 0 || compute_done !== 0) begin
            errors = errors + 1;
            $display("ERROR: Compute reset state");
        end
        @(negedge clk);
        reset = 0;

        $display("Testing final addition...");
        operation = 2'b00;
        A0 = 15; A1 = 7;
        B0 = 1; B1 = 8;
        Cin = 0;
        run_compute();
        check_value(result00,16,"Addition PE00");
        check_value(result01,23,"Addition PE01");
        check_value(result10,8,"Addition PE10");
        check_value(result11,15,"Addition PE11");
        check_carry(carry00,1,"Addition carry PE00");
        check_carry(carry01,1,"Addition carry PE01");
        wait_compute_idle();

        $display("Testing final multiplication...");
        operation = 2'b01;
        A0 = 2; A1 = 4;
        B0 = 3; B1 = 5;
        run_compute();
        check_value(result00,6,"Multiply PE00");
        check_value(result01,10,"Multiply PE01");
        check_value(result10,12,"Multiply PE10");
        check_value(result11,20,"Multiply PE11");
        wait_compute_idle();

        $display("Testing final MAC...");
        operation = 2'b10;
        A0 = 3; A1 = 4;
        B0 = 5; B1 = 6;
        Acc00 = 10; Acc01 = 20;
        Acc10 = 30; Acc11 = 40;
        run_compute();
        check_value(result00,25,"MAC PE00");
        check_value(result01,38,"MAC PE01");
        check_value(result10,50,"MAC PE10");
        check_value(result11,64,"MAC PE11");
        wait_compute_idle();

        $display("Testing invalid operation...");
        operation = 2'b11;
        run_compute();
        check_value(result00,0,"Invalid PE00");
        check_value(result01,0,"Invalid PE01");
        check_value(result10,0,"Invalid PE10");
        check_value(result11,0,"Invalid PE11");
        wait_compute_idle();

        $display("Testing input capture and busy-start...");
        operation = 2'b01;
        A0 = 2; A1 = 3;
        B0 = 4; B1 = 5;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        A0 = 15; A1 = 15;
        B0 = 15; B1 = 15;
        start = 1;
        @(negedge clk);
        start = 0;
        wait(compute_done == 1);
        #1;
        check_value(result00,8,"Captured input PE00");
        check_value(result01,10,"Captured input PE01");
        check_value(result10,12,"Captured input PE10");
        check_value(result11,15,"Captured input PE11");
        wait_compute_idle();

        $display("Testing output stability...");
        check_value(result00,8,"Stable output PE00");
        check_value(result01,10,"Stable output PE01");
        check_value(result10,12,"Stable output PE10");
        check_value(result11,15,"Stable output PE11");

        $display("Testing final memory interaction...");
        memory_write_job(5,result00);
        memory_read_check(5,8);
        memory_write_job(6,result11);
        memory_read_check(6,15);

        $display("Testing final system reset...");
        @(negedge clk);
        reset = 1;
        #1;
        check_value(result00,0,"Reset result00");
        check_value(result01,0,"Reset result01");
        check_value(result10,0,"Reset result10");
        check_value(result11,0,"Reset result11");
        tests = tests + 1;
        if(compute_busy !== 0 || compute_done !== 0) begin
            errors = errors + 1;
            $display("ERROR: Final controller reset");
        end
        @(negedge clk);
        reset = 0;
        memory_read_check(5,0);

        $display("");
        $display("================================");
        $display("A7.5 FINAL VERIFICATION RESULTS");
        $display("================================");
        $display("Tests: %0d",tests);
        $display("Errors: %0d",errors);
        if(errors == 0) $display("ALL TESTS PASSED");
        else $display("TESTS FAILED");
        $finish;
    end
endmodule
