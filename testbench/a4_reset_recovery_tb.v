`timescale 1ns/1ps

module systolic_array_2x2_tb;

    reg clk, rst, clear;

    reg [3:0] a_row0, a_row1;
    reg a_row0_valid, a_row0_last;
    reg a_row1_valid, a_row1_last;

    reg [3:0] b_col0, b_col1;
    reg b_col0_valid, b_col0_last;
    reg b_col1_valid, b_col1_last;

    wire [15:0] c00, c01, c10, c11;
    wire c00_valid, c01_valid, c10_valid, c11_valid;

    integer errors = 0;

    always #5 clk = ~clk;

    forgecore_systolic_array_2x2 DUT (
        .clk(clk), .rst(rst), .clear(clear),

        .a_row0(a_row0),
        .a_row0_valid(a_row0_valid),
        .a_row0_last(a_row0_last),

        .a_row1(a_row1),
        .a_row1_valid(a_row1_valid),
        .a_row1_last(a_row1_last),

        .b_col0(b_col0),
        .b_col0_valid(b_col0_valid),
        .b_col0_last(b_col0_last),

        .b_col1(b_col1),
        .b_col1_valid(b_col1_valid),
        .b_col1_last(b_col1_last),

        .c00(c00), .c01(c01),
        .c10(c10), .c11(c11),

        .c00_valid(c00_valid),
        .c01_valid(c01_valid),
        .c10_valid(c10_valid),
        .c11_valid(c11_valid)
    );

    task check_step;
        input [3:0] expected_mask;
        input [15:0] e00,e01,e10,e11;
        reg [3:0] actual_mask;

        begin
            @(posedge clk);
            #1;

            actual_mask = {
                c11_valid,c10_valid,c01_valid,c00_valid
            };

            if (actual_mask !== expected_mask) begin
                $display("ERROR: Expected mask %b, got %b",
                         expected_mask, actual_mask);
                errors = errors + 1;
            end

            if (c00_valid && c00 !== e00) errors = errors + 1;
            if (c01_valid && c01 !== e01) errors = errors + 1;
            if (c10_valid && c10 !== e10) errors = errors + 1;
            if (c11_valid && c11 !== e11) errors = errors + 1;
        end
    endtask

    task check_reset;
        begin
            @(posedge clk);
            #1;

            if ({c11_valid,c10_valid,c01_valid,c00_valid}
                !== 4'b0000) begin
                $display("ERROR: Reset did not clear valid signals");
                errors = errors + 1;
            end

            if (c00 !== 0 || c01 !== 0 ||
                c10 !== 0 || c11 !== 0) begin
                $display("ERROR: Reset did not clear results");
                errors = errors + 1;
            end
        end
    endtask

    task send_matrix;
        input [3:0] a00,a01,a10,a11;
        input [3:0] b00,b01,b10,b11;
        input [15:0] e00,e01,e10,e11;

        begin
            // CYCLE 1
            @(negedge clk);

            a_row0 = a00;
            a_row0_valid = 1;
            a_row0_last = 0;

            b_col0 = b00;
            b_col0_valid = 1;
            b_col0_last = 0;

            a_row1 = 0;
            a_row1_valid = 0;
            a_row1_last = 0;

            b_col1 = 0;
            b_col1_valid = 0;
            b_col1_last = 0;

            check_step(4'b0000,e00,e01,e10,e11);

            // CYCLE 2
            @(negedge clk);

            a_row0 = a01;
            a_row0_valid = 1;
            a_row0_last = 1;

            b_col0 = b10;
            b_col0_valid = 1;
            b_col0_last = 1;

            a_row1 = a10;
            a_row1_valid = 1;
            a_row1_last = 0;

            b_col1 = b01;
            b_col1_valid = 1;
            b_col1_last = 0;

            check_step(4'b0001,e00,e01,e10,e11);

            // CYCLE 3
            @(negedge clk);

            a_row0 = 0;
            a_row0_valid = 0;
            a_row0_last = 0;

            b_col0 = 0;
            b_col0_valid = 0;
            b_col0_last = 0;

            a_row1 = a11;
            a_row1_valid = 1;
            a_row1_last = 1;

            b_col1 = b11;
            b_col1_valid = 1;
            b_col1_last = 1;

            check_step(4'b0110,e00,e01,e10,e11);

            // CYCLE 4
            @(negedge clk);

            a_row1 = 0;
            a_row1_valid = 0;
            a_row1_last = 0;

            b_col1 = 0;
            b_col1_valid = 0;
            b_col1_last = 0;

            check_step(4'b1000,e00,e01,e10,e11);
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        clear = 0;

        a_row0 = 0;
        a_row1 = 0;
        b_col0 = 0;
        b_col1 = 0;

        a_row0_valid = 0;
        a_row0_last = 0;
        a_row1_valid = 0;
        a_row1_last = 0;

        b_col0_valid = 0;
        b_col0_last = 0;
        b_col1_valid = 0;
        b_col1_last = 0;

        // Initial reset
        repeat (2) @(posedge clk);
        #1 rst = 0;

        $display("INITIAL RESET TEST");
        check_reset();

        // First matrix
        $display("MATRIX 1 TEST");

        send_matrix(
            1,2,3,4,
            5,6,7,8,
            19,22,43,50
        );

        // Second reset
        $display("SECOND RESET TEST");

        @(negedge clk);
        rst = 1;

        check_reset();

        @(negedge clk);
        rst = 0;

        // Recovery matrix
        $display("MATRIX 2 AFTER RESET");

        send_matrix(
            2,9,7,3,
            4,11,6,5,
            62,67,46,92
        );

        $display("");
        $display("==============================");
        $display("RESET RECOVERY FINAL REPORT");
        $display("==============================");

        $display("Errors: %0d",errors);

        if (errors == 0)
            $display("RESET RECOVERY TEST PASSED");
        else
            $display("RESET RECOVERY TEST FAILED");

        $finish;
    end

endmodule
