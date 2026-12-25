`timescale 1ns/1ps

module testbench;

    reg clk;
    reg reset;
    reg write_enable;
    reg [3:0] address;
    reg [7:0] data_in;

    wire [7:0] data_out;

    integer tests = 0;
    integer errors = 0;
    integer i;

    sram_16x8 dut (
        .clk(clk),
        .reset(reset),
        .write_enable(write_enable),
        .address(address),
        .data_in(data_in),
        .data_out(data_out)
    );

    always #5 clk = ~clk;

    task check;
        input [7:0] expected;
        begin
            #1;
            tests = tests + 1;

            if (data_out !== expected) begin
                errors = errors + 1;
                $display("ERROR: Expected %h, got %h",
                         expected, data_out);
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        write_enable = 0;
        address = 0;
        data_in = 0;

        // Reset memory
        @(posedge clk);
        #1;
        reset = 0;

        // Check all 16 locations are cleared
        for (i = 0; i < 16; i = i + 1) begin
            address = i;
            check(8'h00);
        end

        // Write different values into all locations
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge clk);
            address = i;
            data_in = i * 8 + 3;
            write_enable = 1;

            @(posedge clk);
            #1;
        end

        write_enable = 0;

        // Read and verify all locations
        for (i = 0; i < 16; i = i + 1) begin
            address = i;
            check(i * 8 + 3);
        end

        // Check that writing can be disabled
        @(negedge clk);
        address = 3;
        data_in = 8'hFF;
        write_enable = 0;

        check(8'h1B);

        $display("==============================");
        $display("A6.2 SRAM MEMORY RESULTS");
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
