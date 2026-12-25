`timescale 1ns/1ps

module testbench;
    reg clk, reset;
    reg memory_request, memory_write;
    reg [3:0] memory_address;
    reg [7:0] memory_data_in;
    wire [7:0] memory_data_out;
    wire memory_busy, memory_done;
    reg register_write;
    reg [1:0] register_write_address;
    reg [7:0] register_data_in;
    reg [1:0] register_read_address;
    wire [7:0] register_data_out;
    integer tests = 0, errors = 0, i;
    reg [7:0] expected_value;

    forgecore_memory_system dut (
        .clk(clk), .reset(reset),
        .memory_request(memory_request), .memory_write(memory_write),
        .memory_address(memory_address), .memory_data_in(memory_data_in),
        .memory_data_out(memory_data_out), .memory_busy(memory_busy),
        .memory_done(memory_done), .register_write(register_write),
        .register_write_address(register_write_address),
        .register_data_in(register_data_in),
        .register_read_address(register_read_address),
        .register_data_out(register_data_out)
    );

    always #5 clk = ~clk;

    task memory_transaction;
        input wr;
        input [3:0] addr;
        input [7:0] din;
        input check_read;
        input [7:0] expected;
        begin
            @(negedge clk);
            memory_write = wr;
            memory_address = addr;
            memory_data_in = din;
            memory_request = 1;
            @(negedge clk);
            memory_request = 0;
            #1;
            tests = tests + 1;
            if (memory_busy !== 1'b1) begin
                errors = errors + 1;
                $display("ERROR: BUSY not asserted");
            end
            wait(memory_done === 1'b1);
            #1;
            if (check_read && memory_data_out !== expected) begin
                errors = errors + 1;
                $display("ERROR: Memory address %0d expected %h, got %h", addr, expected, memory_data_out);
            end
            if (memory_done !== 1'b1) begin
                errors = errors + 1;
                $display("ERROR: DONE not asserted");
            end
            @(posedge clk);
            #1;
        end
    endtask

    task register_transaction;
        input [1:0] addr;
        input [7:0] din;
        begin
            @(negedge clk);
            register_write = 1;
            register_write_address = addr;
            register_data_in = din;
            @(posedge clk);
            #1;
            register_write = 0;
            register_read_address = addr;
            #1;
            tests = tests + 1;
            if (register_data_out !== din) begin
                errors = errors + 1;
                $display("ERROR: Register %0d expected %h, got %h", addr, din, register_data_out);
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        memory_request = 0;
        memory_write = 0;
        memory_address = 0;
        memory_data_in = 0;
        register_write = 0;
        register_write_address = 0;
        register_data_in = 0;
        register_read_address = 0;
        repeat (2) @(posedge clk);
        #1;
        reset = 0;

        $display("Testing all SRAM addresses...");
        for (i = 0; i < 16; i = i + 1) begin
            expected_value = (i * 13) + 7;
            memory_transaction(1, i, expected_value, 0, 0);
        end

        $display("Reading all SRAM addresses...");
        for (i = 0; i < 16; i = i + 1) begin
            expected_value = (i * 13) + 7;
            memory_transaction(0, i, 0, 1, expected_value);
        end

        $display("Testing memory overwrite...");
        memory_transaction(1, 5, 8'hAA, 0, 0);
        memory_transaction(0, 5, 0, 1, 8'hAA);

        $display("Testing all registers...");
        register_transaction(0, 8'h12);
        register_transaction(1, 8'h34);
        register_transaction(2, 8'h56);
        register_transaction(3, 8'h78);

        $display("Testing register retention...");
        for (i = 0; i < 4; i = i + 1) begin
            register_read_address = i;
            #1;
            tests = tests + 1;
            case (i)
                0: expected_value = 8'h12;
                1: expected_value = 8'h34;
                2: expected_value = 8'h56;
                3: expected_value = 8'h78;
            endcase
            if (register_data_out !== expected_value) begin
                errors = errors + 1;
                $display("ERROR: Register %0d retention failure", i);
            end
        end

        $display("Testing reset...");
        @(negedge clk);
        reset = 1;
        repeat (2) @(posedge clk);
        #1;
        reset = 0;

        for (i = 0; i < 16; i = i + 1)
            memory_transaction(0, i, 0, 1, 8'h00);

        for (i = 0; i < 4; i = i + 1) begin
            register_read_address = i;
            #1;
            tests = tests + 1;
            if (register_data_out !== 8'h00) begin
                errors = errors + 1;
                $display("ERROR: Register %0d reset failure", i);
            end
        end

        $display("");
        $display("==============================");
        $display("A6.5 FINAL MEMORY VERIFICATION");
        $display("==============================");
        $display("Tests: %0d", tests);
        $display("Errors: %0d", errors);
        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("TESTS FAILED");
        $finish;
    end
endmodule
