`timescale 1ns/1ps

// FORGECORE-A1_FINAL_ACCEPTANCE_V1
// Single-root, plusarg-driven self-checking acceptance TB.
// Modes:
//   +MODE=0  clear recovery
//   +MODE=1  reset recovery
//   +MODE=2  zero-bubble back-to-back streaming
// Fault switches:
//   +FAULT_CLEAR=1    withhold clear during clear-recovery mode
//   +WRONG_GOLDEN=1   corrupt final expected c11 by +1
//   +FULL_WHITEBOX=1  check all PE forwarding regs, not just PE00

module forgecore_final_acceptance_tb;

    reg clk, rst, clear;

    reg [3:0] a_row0, a_row1;
    reg a_row0_valid, a_row0_last;
    reg a_row1_valid, a_row1_last;

    reg [3:0] b_col0, b_col1;
    reg b_col0_valid, b_col0_last;
    reg b_col1_valid, b_col1_last;

    wire [15:0] c00, c01, c10, c11;
    wire c00_valid, c01_valid, c10_valid, c11_valid;

    integer errors;
    integer MODE;
    integer FAULT_CLEAR;
    integer WRONG_GOLDEN;
    integer FULL_WHITEBOX;
    integer ACTIVE_STREAM;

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

    task drive_idle;
        begin
            a_row0 = 0; a_row0_valid = 0; a_row0_last = 0;
            a_row1 = 0; a_row1_valid = 0; a_row1_last = 0;
            b_col0 = 0; b_col0_valid = 0; b_col0_last = 0;
            b_col1 = 0; b_col1_valid = 0; b_col1_last = 0;
        end
    endtask

    // Derive goldens from matrix inputs.
    task golden_2x2;
        input [3:0] a00, a01, a10, a11;
        input [3:0] b00, b01, b10, b11;
        output reg [15:0] e00, e01, e10, e11;

        begin
            e00 = ({12'd0,a00} * {12'd0,b00}) + ({12'd0,a01} * {12'd0,b10});
            e01 = ({12'd0,a00} * {12'd0,b01}) + ({12'd0,a01} * {12'd0,b11});
            e10 = ({12'd0,a10} * {12'd0,b00}) + ({12'd0,a11} * {12'd0,b10});
            e11 = ({12'd0,a10} * {12'd0,b01}) + ({12'd0,a11} * {12'd0,b11});
        end
    endtask

    task check_step;
        input [3:0] expected_mask;
        input [15:0] e00, e01, e10, e11;
        reg [3:0] actual_mask;

        begin
            @(posedge clk);
            #1;

            if (ACTIVE_STREAM && (rst !== 0 || clear !== 0)) begin
                $display("ERROR [@%0t]: Streaming control changed: rst=%b clear=%b",
                         $time, rst, clear);
                errors = errors + 1;
            end

            actual_mask = {c11_valid, c10_valid, c01_valid, c00_valid};

            if (actual_mask !== expected_mask) begin
                $display("ERROR [@%0t]: Expected mask %b, got %b",
                         $time, expected_mask, actual_mask);
                errors = errors + 1;
            end

            if (c00_valid && c00 !== e00) begin
                $display("ERROR [@%0t]: c00 got %0d, expected %0d",
                         $time, c00, e00);
                errors = errors + 1;
            end

            if (c01_valid && c01 !== e01) begin
                $display("ERROR [@%0t]: c01 got %0d, expected %0d",
                         $time, c01, e01);
                errors = errors + 1;
            end

            if (c10_valid && c10 !== e10) begin
                $display("ERROR [@%0t]: c10 got %0d, expected %0d",
                         $time, c10, e10);
                errors = errors + 1;
            end

            if (c11_valid && c11 !== e11) begin
                $display("ERROR [@%0t]: c11 got %0d, expected %0d",
                         $time, c11, e11);
                errors = errors + 1;
            end
        end
    endtask

    task check_reset;
        begin
            @(posedge clk);
            #1;

            if (rst !== 1'b1) begin
                $display("ERROR [@%0t]: check_reset called with rst=%b", $time, rst);
                errors = errors + 1;
            end

            if ({c11_valid,c10_valid,c01_valid,c00_valid} !== 4'b0000) begin
                $display("ERROR [@%0t]: Reset did not clear valid signals", $time);
                errors = errors + 1;
            end

            if (c00 !== 0 || c01 !== 0 || c10 !== 0 || c11 !== 0) begin
                $display("ERROR [@%0t]: Reset did not clear results", $time);
                errors = errors + 1;
            end
        end
    endtask

    task check_clear_outputs;
        begin
            @(posedge clk);
            #1;

            if (rst !== 1'b0) begin
                $display("ERROR [@%0t]: Clear window altered rst: rst=%b", $time, rst);
                errors = errors + 1;
            end

            if ({c11_valid,c10_valid,c01_valid,c00_valid} !== 4'b0000) begin
                $display("ERROR [@%0t]: Clear did not clear valid signals", $time);
                errors = errors + 1;
            end

            if (c00 !== 0 || c01 !== 0 || c10 !== 0 || c11 !== 0) begin
                $display("ERROR [@%0t]: Clear did not clear results", $time);
                errors = errors + 1;
            end
        end
    endtask

    task check_pe_clean;
        begin
            if (DUT.PE00.accumulator !== 16'd0 ||
                DUT.PE01.accumulator !== 16'd0 ||
                DUT.PE10.accumulator !== 16'd0 ||
                DUT.PE11.accumulator !== 16'd0 ||
                DUT.PE00.a_out !== 0 ||
                DUT.PE00.a_valid_out !== 0 ||
                DUT.PE00.a_last_out !== 0 ||
                DUT.PE00.b_out !== 0 ||
                DUT.PE00.b_valid_out !== 0 ||
                DUT.PE00.b_last_out !== 0) begin

                $display("ERROR [@%0t]: Dirty PE state remains (PE00.acc=%0d)",
                         $time, DUT.PE00.accumulator);
                errors = errors + 1;
            end else begin
                $display("PASS [@%0t]: All accumulators and PE00 forwarding clean",
                         $time);
            end

            if (FULL_WHITEBOX) begin
                if (DUT.PE01.a_out !== 0 ||
                    DUT.PE01.a_valid_out !== 0 ||
                    DUT.PE01.a_last_out !== 0 ||
                    DUT.PE01.b_out !== 0 ||
                    DUT.PE01.b_valid_out !== 0 ||
                    DUT.PE01.b_last_out !== 0 ||
                    DUT.PE10.a_out !== 0 ||
                    DUT.PE10.a_valid_out !== 0 ||
                    DUT.PE10.a_last_out !== 0 ||
                    DUT.PE10.b_out !== 0 ||
                    DUT.PE10.b_valid_out !== 0 ||
                    DUT.PE10.b_last_out !== 0 ||
                    DUT.PE11.a_out !== 0 ||
                    DUT.PE11.a_valid_out !== 0 ||
                    DUT.PE11.a_last_out !== 0 ||
                    DUT.PE11.b_out !== 0 ||
                    DUT.PE11.b_valid_out !== 0 ||
                    DUT.PE11.b_last_out !== 0) begin

                    $display("ERROR [@%0t]: FULL_WHITEBOX forwarding state dirty", $time);
                    errors = errors + 1;
                end else begin
                    $display("PASS [@%0t]: FULL_WHITEBOX forwarding clean", $time);
                end
            end
        end
    endtask

    task send_fresh_matrix;
        input [3:0] a00, a01, a10, a11;
        input [3:0] b00, b01, b10, b11;
        reg [15:0] e00, e01, e10, e11;

        begin
            golden_2x2(a00,a01,a10,a11,b00,b01,b10,b11,e00,e01,e10,e11);

            if (WRONG_GOLDEN)
                e11 = e11 + 16'd1;

            // CYCLE 1
            @(negedge clk);
            drive_idle();
            a_row0 = a00; a_row0_valid = 1; a_row0_last = 0;
            b_col0 = b00; b_col0_valid = 1; b_col0_last = 0;
            check_step(4'b0000, e00, e01, e10, e11);

            // CYCLE 2
            @(negedge clk);
            drive_idle();
            a_row0 = a01; a_row0_valid = 1; a_row0_last = 1;
            b_col0 = b10; b_col0_valid = 1; b_col0_last = 1;
            a_row1 = a10; a_row1_valid = 1; a_row1_last = 0;
            b_col1 = b01; b_col1_valid = 1; b_col1_last = 0;
            check_step(4'b0001, e00, e01, e10, e11);

            // CYCLE 3
            @(negedge clk);
            drive_idle();
            a_row1 = a11; a_row1_valid = 1; a_row1_last = 1;
            b_col1 = b11; b_col1_valid = 1; b_col1_last = 1;
            check_step(4'b0110, e00, e01, e10, e11);

            // CYCLE 4
            @(negedge clk);
            drive_idle();
            check_step(4'b1000, e00, e01, e10, e11);
        end
    endtask

    task run_clear_recovery;
        begin
            $display("MODE 0: CLEAR RECOVERY");

            // Dirty PE00: 4 * 7 = 28, last=0
            $display("STEP 2: PARTIAL ACCUMULATION (4 x 7 = 28)");
            @(negedge clk);
            drive_idle();
            a_row0 = 4'd4; a_row0_valid = 1; a_row0_last = 0;
            b_col0 = 4'd7; b_col0_valid = 1; b_col0_last = 0;
            check_step(4'b0000, 16'd0, 16'd0, 16'd0, 16'd0);

            if (DUT.PE00.accumulator !== 16'd28) begin
                $display("ERROR [@%0t]: Expected accumulator 28, got %0d",
                         $time, DUT.PE00.accumulator);
                errors = errors + 1;
            end else begin
                $display("PASS [@%0t]: Accumulator reached 28 before clear", $time);
            end

            // Assert clear or inject clear failure.
            @(negedge clk);
            drive_idle();

            if (FAULT_CLEAR == 0) begin
                $display("STEP 3: ASSERT CLEAR (RST LOW)");
                clear = 1'b1;
            end else begin
                $display("STEP 3: FAULT INJECTION - CLEAR HELD LOW (RST LOW)");
            end

            check_clear_outputs();
            check_pe_clean();

            @(negedge clk);
            clear = 1'b0;

            $display("STEP 5: FRESH MATRIX AFTER CLEAR");
            send_fresh_matrix(
                4'd1, 4'd2, 4'd3, 4'd4,
                4'd5, 4'd6, 4'd7, 4'd8
            );
        end
    endtask

    task run_reset_recovery;
        begin
            $display("MODE 1: RESET RECOVERY");

            // Dirty PE00: 4 * 7 = 28, last=0
            $display("STEP 2: PARTIAL ACCUMULATION (4 x 7 = 28)");
            @(negedge clk);
            drive_idle();
            a_row0 = 4'd4; a_row0_valid = 1; a_row0_last = 0;
            b_col0 = 4'd7; b_col0_valid = 1; b_col0_last = 0;
            check_step(4'b0000, 16'd0, 16'd0, 16'd0, 16'd0);

            if (DUT.PE00.accumulator !== 16'd28) begin
                $display("ERROR [@%0t]: Expected accumulator 28, got %0d",
                         $time, DUT.PE00.accumulator);
                errors = errors + 1;
            end else begin
                $display("PASS [@%0t]: Accumulator reached 28 before reset", $time);
            end

            @(negedge clk);
            drive_idle();
            rst = 1'b1;

            $display("STEP 3: ASSERT RESET");
            check_reset();

            if (clear !== 1'b0) begin
                $display("ERROR [@%0t]: clear changed during reset recovery", $time);
                errors = errors + 1;
            end

            check_pe_clean();

            @(negedge clk);
            rst = 1'b0;

            $display("STEP 5: FRESH MATRIX AFTER RESET");
            send_fresh_matrix(
                4'd1, 4'd2, 4'd3, 4'd4,
                4'd5, 4'd6, 4'd7, 4'd8
            );
        end
    endtask

    task run_zero_bubble_streaming;
        reg [15:0] e1_00, e1_01, e1_10, e1_11;
        reg [15:0] e2_00, e2_01, e2_10, e2_11;

        begin
            $display("MODE 2: ZERO-BUBBLE BACK-TO-BACK STREAMING");

            golden_2x2(4'd1,4'd2,4'd3,4'd4,4'd5,4'd6,4'd7,4'd8,
                       e1_00,e1_01,e1_10,e1_11);

            golden_2x2(4'd2,4'd9,4'd7,4'd3,4'd4,4'd11,4'd6,4'd5,
                       e2_00,e2_01,e2_10,e2_11);

            if (WRONG_GOLDEN)
                e2_11 = e2_11 + 16'd1;

            ACTIVE_STREAM = 1;

            // M1 CYCLE 1
            @(negedge clk);
            drive_idle();
            a_row0 = 4'd1; a_row0_valid = 1; a_row0_last = 0;
            b_col0 = 4'd5; b_col0_valid = 1; b_col0_last = 0;
            check_step(4'b0000, e1_00, e1_01, e1_10, e1_11);

            // M1 CYCLE 2
            @(negedge clk);
            drive_idle();
            a_row0 = 4'd2; a_row0_valid = 1; a_row0_last = 1;
            b_col0 = 4'd7; b_col0_valid = 1; b_col0_last = 1;
            a_row1 = 4'd3; a_row1_valid = 1; a_row1_last = 0;
            b_col1 = 4'd6; b_col1_valid = 1; b_col1_last = 0;
            check_step(4'b0001, e1_00, e1_01, e1_10, e1_11);

            // M1 CYCLE 3
            @(negedge clk);
            drive_idle();
            a_row1 = 4'd4; a_row1_valid = 1; a_row1_last = 1;
            b_col1 = 4'd8; b_col1_valid = 1; b_col1_last = 1;
            check_step(4'b0110, e1_00, e1_01, e1_10, e1_11);

            // M1 CYCLE 4 == M2 CYCLE 1, ZERO BUBBLE
            @(negedge clk);
            drive_idle();
            a_row0 = 4'd2; a_row0_valid = 1; a_row0_last = 0;
            b_col0 = 4'd4; b_col0_valid = 1; b_col0_last = 0;
            check_step(4'b1000, e1_00, e1_01, e1_10, e1_11);

            // M2 CYCLE 2
            @(negedge clk);
            drive_idle();
            a_row0 = 4'd9; a_row0_valid = 1; a_row0_last = 1;
            b_col0 = 4'd6; b_col0_valid = 1; b_col0_last = 1;
            a_row1 = 4'd7; a_row1_valid = 1; a_row1_last = 0;
            b_col1 = 4'd11; b_col1_valid = 1; b_col1_last = 0;
            check_step(4'b0001, e2_00, e2_01, e2_10, e2_11);

            // M2 CYCLE 3
            @(negedge clk);
            drive_idle();
            a_row1 = 4'd3; a_row1_valid = 1; a_row1_last = 1;
            b_col1 = 4'd5; b_col1_valid = 1; b_col1_last = 1;
            check_step(4'b0110, e2_00, e2_01, e2_10, e2_11);

            // M2 CYCLE 4
            @(negedge clk);
            drive_idle();
            check_step(4'b1000, e2_00, e2_01, e2_10, e2_11);

            ACTIVE_STREAM = 0;
        end
    endtask

    initial begin
        errors = 0;
        MODE = 0;
        FAULT_CLEAR = 0;
        WRONG_GOLDEN = 0;
        FULL_WHITEBOX = 0;
        ACTIVE_STREAM = 0;

        if (!$value$plusargs("MODE=%d", MODE)) MODE = 0;
        if (!$value$plusargs("FAULT_CLEAR=%d", FAULT_CLEAR)) FAULT_CLEAR = 0;
        if (!$value$plusargs("WRONG_GOLDEN=%d", WRONG_GOLDEN)) WRONG_GOLDEN = 0;
        if (!$value$plusargs("FULL_WHITEBOX=%d", FULL_WHITEBOX)) FULL_WHITEBOX = 0;

        clk = 0;
        rst = 1;
        clear = 0;
        drive_idle();

        $display("FORGECORE-A1 FINAL ACCEPTANCE");
        $display("MODE=%0d FAULT_CLEAR=%0d WRONG_GOLDEN=%0d FULL_WHITEBOX=%0d",
                 MODE, FAULT_CLEAR, WRONG_GOLDEN, FULL_WHITEBOX);
        $display("");

        $display("STEP 1: INITIAL RESET (CLEAN-STATE SANITY CHECK)");
        repeat (2) @(posedge clk);
        check_reset();

        @(negedge clk);
        rst = 0;

        case (MODE)
            0: run_clear_recovery();
            1: run_reset_recovery();
            2: run_zero_bubble_streaming();
            default: begin
                $display("ERROR: Unknown MODE=%0d", MODE);
                errors = errors + 1;
            end
        endcase

        $display("");
        $display("=====================================");
        $display("FORGECORE-A1 FINAL ACCEPTANCE REPORT");
        $display("=====================================");
        $display("Errors: %0d", errors);

        if (errors != 0)
            $fatal(1, "FORGECORE-A1 FINAL ACCEPTANCE FAILED: %0d errors", errors);

        $display("FORGECORE-A1 FINAL ACCEPTANCE PASSED");
        $finish;
    end

endmodule
