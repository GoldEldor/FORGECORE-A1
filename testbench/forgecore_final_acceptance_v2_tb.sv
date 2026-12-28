`timescale 1ns/1ps

// FORGECORE-A1_FINAL_ACCEPTANCE_V2
// Hardened single-root, plusarg-driven self-checking acceptance harness.
// Modes:
//   +MODE=0           clear recovery (28 -> clear -> 0 -> fresh matrix)
//   +MODE=1           reset recovery (28 -> rst   -> 0 -> fresh matrix)
//   +MODE=2           zero-bubble back-to-back streaming (2 matrices)
//   +MODE=3           edge/boundary sweep (zeros, max 4'd15, back-to-back chain)
// Plusargs:
//   +FAULT_CLEAR=1    withhold clear in MODE=0 to verify failure exit path
//   +WRONG_GOLDEN=1   corrupt expected c11 by +1 to verify golden mismatch exit path
//   +FULL_WHITEBOX=1  recovery-state checks; MODE=2 checks PE11 terminal forwarding latch
//   +VCD=1           dump forgecore_acceptance.vcd for waveform inspection

module forgecore_final_acceptance_tb;

    reg clk, rst, clear;

    reg [3:0]  a_row0, a_row1;
    reg        a_row0_valid, a_row0_last;
    reg        a_row1_valid, a_row1_last;

    reg [3:0]  b_col0, b_col1;
    reg        b_col0_valid, b_col0_last;
    reg        b_col1_valid, b_col1_last;

    wire [15:0] c00, c01, c10, c11;
    wire        c00_valid, c01_valid, c10_valid, c11_valid;

    integer errors;
    integer checks;
    integer cycles;

    integer MODE;
    integer FAULT_CLEAR;
    integer WRONG_GOLDEN;
    integer FULL_WHITEBOX;
    integer VCD_ENABLE;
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
            a_row0 = 4'd0; a_row0_valid = 1'b0; a_row0_last = 1'b0;
            a_row1 = 4'd0; a_row1_valid = 1'b0; a_row1_last = 1'b0;
            b_col0 = 4'd0; b_col0_valid = 1'b0; b_col0_last = 1'b0;
            b_col1 = 4'd0; b_col1_valid = 1'b0; b_col1_last = 1'b0;
        end
    endtask

    task golden_2x2;
        input  [3:0]  a00, a01, a10, a11;
        input  [3:0]  b00, b01, b10, b11;
        output [15:0] e00, e01, e10, e11;
        begin
            e00 = ({12'd0, a00} * {12'd0, b00}) + ({12'd0, a01} * {12'd0, b10});
            e01 = ({12'd0, a00} * {12'd0, b01}) + ({12'd0, a01} * {12'd0, b11});
            e10 = ({12'd0, a10} * {12'd0, b00}) + ({12'd0, a11} * {12'd0, b10});
            e11 = ({12'd0, a10} * {12'd0, b01}) + ({12'd0, a11} * {12'd0, b11});
        end
    endtask

    task check_single_output;
        input [8*8-1:0] name;
        input           vld;
        input [15:0]    actual;
        input [15:0]    expected;
        begin
            if (vld === 1'bx || vld === 1'bz) begin
                $display("ERROR [@%0t cyc=%0d]: %0s_valid is unknown (%b)",
                         $time, cycles, name, vld);
                errors = errors + 1;
            end else if (vld) begin
                if (^actual === 1'bx) begin
                    $display("ERROR [@%0t cyc=%0d]: %0s has X/Z bits (%h) while valid",
                             $time, cycles, name, actual);
                    errors = errors + 1;
                end else if (actual !== expected) begin
                    $display("ERROR [@%0t cyc=%0d]: %0s got %0d (0x%0h), expected %0d (0x%0h)",
                             $time, cycles, name, actual, actual, expected, expected);
                    errors = errors + 1;
                end
            end
        end
    endtask

    task check_step;
        input [3:0]  expected_mask;
        input [15:0] e00, e01, e10, e11;
        reg   [3:0]  actual_mask;
        begin
            @(posedge clk);
            cycles = cycles + 1;
            checks = checks + 1;
            #1;

            if (ACTIVE_STREAM && (rst !== 1'b0 || clear !== 1'b0)) begin
                $display("ERROR [@%0t cyc=%0d]: Control toggled during stream (rst=%b clear=%b)",
                         $time, cycles, rst, clear);
                errors = errors + 1;
            end

            actual_mask = {c11_valid, c10_valid, c01_valid, c00_valid};

            if (actual_mask !== expected_mask) begin
                $display("ERROR [@%0t cyc=%0d]: Valid mask got %b, expected %b",
                         $time, cycles, actual_mask, expected_mask);
                errors = errors + 1;
            end

            check_single_output("c00", c00_valid, c00, e00);
            check_single_output("c01", c01_valid, c01, e01);
            check_single_output("c10", c10_valid, c10, e10);
            check_single_output("c11", c11_valid, c11, e11);
        end
    endtask

    task check_all_outputs_zero;
        input [8*32-1:0] reason;
        begin
            @(posedge clk);
            cycles = cycles + 1;
            checks = checks + 1;
            #1;

            if ({c11_valid, c10_valid, c01_valid, c00_valid} !== 4'b0000) begin
                $display("ERROR [@%0t cyc=%0d]: %0s did not clear valids (got %b)",
                         $time, cycles, reason, {c11_valid, c10_valid, c01_valid, c00_valid});
                errors = errors + 1;
            end

            if (c00 !== 16'd0 || c01 !== 16'd0 || c10 !== 16'd0 || c11 !== 16'd0) begin
                $display("ERROR [@%0t cyc=%0d]: %0s left non-zero outputs (%0d,%0d,%0d,%0d)",
                         $time, cycles, reason, c00, c01, c10, c11);
                errors = errors + 1;
            end
        end
    endtask

    task check_pe_fwd_zero;
        input [8*8-1:0] pe_name;
        input [3:0]     a_o;
        input           av_o, al_o;
        input [3:0]     b_o;
        input           bv_o, bl_o;
        begin
            if (a_o !== 4'd0 || av_o !== 1'b0 || al_o !== 1'b0 ||
                b_o !== 4'd0 || bv_o !== 1'b0 || bl_o !== 1'b0) begin
                $display("ERROR [@%0t cyc=%0d]: %0s forwarding dirty (a=%0d av=%b al=%b b=%0d bv=%b bl=%b)",
                         $time, cycles, pe_name, a_o, av_o, al_o, b_o, bv_o, bl_o);
                errors = errors + 1;
            end
        end
    endtask

    task check_pe_clean;
        begin
            if (DUT.PE00.accumulator !== 16'd0 ||
                DUT.PE01.accumulator !== 16'd0 ||
                DUT.PE10.accumulator !== 16'd0 ||
                DUT.PE11.accumulator !== 16'd0) begin
                $display("ERROR [@%0t cyc=%0d]: Dirty accumulator(s) PE00=%0d PE01=%0d PE10=%0d PE11=%0d",
                         $time, cycles,
                         DUT.PE00.accumulator, DUT.PE01.accumulator,
                         DUT.PE10.accumulator, DUT.PE11.accumulator);
                errors = errors + 1;
            end

            check_pe_fwd_zero("PE00",
                              DUT.PE00.a_out, DUT.PE00.a_valid_out, DUT.PE00.a_last_out,
                              DUT.PE00.b_out, DUT.PE00.b_valid_out, DUT.PE00.b_last_out);

            if (FULL_WHITEBOX) begin
                check_pe_fwd_zero("PE01",
                                  DUT.PE01.a_out, DUT.PE01.a_valid_out, DUT.PE01.a_last_out,
                                  DUT.PE01.b_out, DUT.PE01.b_valid_out, DUT.PE01.b_last_out);
                check_pe_fwd_zero("PE10",
                                  DUT.PE10.a_out, DUT.PE10.a_valid_out, DUT.PE10.a_last_out,
                                  DUT.PE10.b_out, DUT.PE10.b_valid_out, DUT.PE10.b_last_out);
                check_pe_fwd_zero("PE11",
                                  DUT.PE11.a_out, DUT.PE11.a_valid_out, DUT.PE11.a_last_out,
                                  DUT.PE11.b_out, DUT.PE11.b_valid_out, DUT.PE11.b_last_out);
            end
        end
    endtask

    // Drives a single 2x2 matrix wavefront; if `chain_next` is 1, cycle 4 immediately
    // launches cycle 1 of (`n_a00`, `n_b00`) with zero bubble.
    task drive_matrix_wavefront;
        input [3:0]  a00, a01, a10, a11;
        input [3:0]  b00, b01, b10, b11;
        input [15:0] e00, e01, e10, e11;
        input        chain_next;
        input [3:0]  n_a00, n_b00;
        begin
            // Cycle 1
            @(negedge clk);
            drive_idle();
            a_row0 = a00; a_row0_valid = 1'b1; a_row0_last = 1'b0;
            b_col0 = b00; b_col0_valid = 1'b1; b_col0_last = 1'b0;
            check_step(4'b0000, e00, e01, e10, e11);

            // Cycle 2
            @(negedge clk);
            drive_idle();
            a_row0 = a01; a_row0_valid = 1'b1; a_row0_last = 1'b1;
            b_col0 = b10; b_col0_valid = 1'b1; b_col0_last = 1'b1;
            a_row1 = a10; a_row1_valid = 1'b1; a_row1_last = 1'b0;
            b_col1 = b01; b_col1_valid = 1'b1; b_col1_last = 1'b0;
            check_step(4'b0001, e00, e01, e10, e11);

            // Cycle 3
            @(negedge clk);
            drive_idle();
            a_row1 = a11; a_row1_valid = 1'b1; a_row1_last = 1'b1;
            b_col1 = b11; b_col1_valid = 1'b1; b_col1_last = 1'b1;
            check_step(4'b0110, e00, e01, e10, e11);

            // Cycle 4 (optionally fused with next matrix cycle 1)
            @(negedge clk);
            drive_idle();
            if (chain_next) begin
                a_row0 = n_a00; a_row0_valid = 1'b1; a_row0_last = 1'b0;
                b_col0 = n_b00; b_col0_valid = 1'b1; b_col0_last = 1'b0;
            end
            check_step(4'b1000, e00, e01, e10, e11);
        end
    endtask

    task finish_chained_second_matrix;
        input [3:0]  a00, a01, a10, a11;
        input [3:0]  b00, b01, b10, b11;
        input [15:0] e00, e01, e10, e11;
        begin
            // Cycle 2 of chained matrix
            @(negedge clk);
            drive_idle();
            a_row0 = a01; a_row0_valid = 1'b1; a_row0_last = 1'b1;
            b_col0 = b10; b_col0_valid = 1'b1; b_col0_last = 1'b1;
            a_row1 = a10; a_row1_valid = 1'b1; a_row1_last = 1'b0;
            b_col1 = b01; b_col1_valid = 1'b1; b_col1_last = 1'b0;
            check_step(4'b0001, e00, e01, e10, e11);

            // Cycle 3
            @(negedge clk);
            drive_idle();
            a_row1 = a11; a_row1_valid = 1'b1; a_row1_last = 1'b1;
            b_col1 = b11; b_col1_valid = 1'b1; b_col1_last = 1'b1;
            check_step(4'b0110, e00, e01, e10, e11);

            // Cycle 4
            @(negedge clk);
            drive_idle();
            check_step(4'b1000, e00, e01, e10, e11);
        end
    endtask

    task run_fresh_matrix;
        input [3:0] a00, a01, a10, a11;
        input [3:0] b00, b01, b10, b11;
        input       corrupt_c11;
        reg [15:0]  e00, e01, e10, e11;
        begin
            golden_2x2(a00, a01, a10, a11, b00, b01, b10, b11, e00, e01, e10, e11);
            if (corrupt_c11)
                e11 = e11 + 16'd1;

            drive_matrix_wavefront(a00, a01, a10, a11,
                                   b00, b01, b10, b11,
                                   e00, e01, e10, e11,
                                   1'b0, 4'd0, 4'd0);
        end
    endtask

    // Shared dirty-state setup + flush check for MODE=0 (clear) and MODE=1 (rst).
    task run_flush_recovery;
        input use_reset; // 0 => clear recovery, 1 => reset recovery
        begin
            if (use_reset)
                $display("MODE 1: RESET RECOVERY");
            else
                $display("MODE 0: CLEAR RECOVERY");

            // Step 2: partial accumulation 4 * 7 = 28 in PE00
            @(negedge clk);
            drive_idle();
            a_row0 = 4'd4; a_row0_valid = 1'b1; a_row0_last = 1'b0;
            b_col0 = 4'd7; b_col0_valid = 1'b1; b_col0_last = 1'b0;
            check_step(4'b0000, 16'd0, 16'd0, 16'd0, 16'd0);

            if (DUT.PE00.accumulator !== 16'd28) begin
                $display("ERROR [@%0t cyc=%0d]: PE00 accumulator got %0d, expected 28",
                         $time, cycles, DUT.PE00.accumulator);
                errors = errors + 1;
            end

            // Step 3: assert control or inject fault
            @(negedge clk);
            drive_idle();
            if (use_reset) begin
                rst = 1'b1;
                check_all_outputs_zero("Reset");
                if (clear !== 1'b0) begin
                    $display("ERROR [@%0t cyc=%0d]: clear changed during reset (clear=%b)",
                             $time, cycles, clear);
                    errors = errors + 1;
                end
            end else begin
                if (FAULT_CLEAR == 0)
                    clear = 1'b1;
                check_all_outputs_zero(FAULT_CLEAR ? "Clear fault window" : "Clear");
                if (rst !== 1'b0) begin
                    $display("ERROR [@%0t cyc=%0d]: rst changed during clear (rst=%b)",
                             $time, cycles, rst);
                    errors = errors + 1;
                end
            end

            check_pe_clean();

            // Step 4: deassert control
            @(negedge clk);
            if (use_reset)
                rst = 1'b0;
            else if (FAULT_CLEAR == 0)
                clear = 1'b0;

            // Step 5: fresh matrix
            run_fresh_matrix(4'd1, 4'd2, 4'd3, 4'd4,
                             4'd5, 4'd6, 4'd7, 4'd8,
                             WRONG_GOLDEN);
        end
    endtask

    task run_zero_bubble_streaming;
        reg [15:0] e1_00, e1_01, e1_10, e1_11;
        reg [15:0] e2_00, e2_01, e2_10, e2_11;
        begin
            $display("MODE 2: ZERO-BUBBLE BACK-TO-BACK STREAMING");

            golden_2x2(4'd1, 4'd2, 4'd3, 4'd4, 4'd5, 4'd6, 4'd7, 4'd8,
                       e1_00, e1_01, e1_10, e1_11);
            golden_2x2(4'd2, 4'd9, 4'd7, 4'd3, 4'd4, 4'd11, 4'd6, 4'd5,
                       e2_00, e2_01, e2_10, e2_11);

            if (WRONG_GOLDEN)
                e2_11 = e2_11 + 16'd1;

            ACTIVE_STREAM = 1;
            drive_matrix_wavefront(4'd1, 4'd2, 4'd3, 4'd4,
                                   4'd5, 4'd6, 4'd7, 4'd8,
                                   e1_00, e1_01, e1_10, e1_11,
                                   1'b1, 4'd2, 4'd4);
            finish_chained_second_matrix(4'd2, 4'd9, 4'd7, 4'd3,
                                         4'd4, 4'd11, 4'd6, 4'd5,
                                         e2_00, e2_01, e2_10, e2_11);

            // The final PE11 forwarding latch legitimately holds the last
            // second-matrix operands after beat 7; do not require a drained zero.
            if (FULL_WHITEBOX) begin
                checks = checks + 1;
                if (DUT.PE11.a_out !== 4'd3 ||
                    DUT.PE11.a_valid_out !== 1'b1 ||
                    DUT.PE11.a_last_out  !== 1'b1 ||
                    DUT.PE11.b_out !== 4'd5 ||
                    DUT.PE11.b_valid_out !== 1'b1 ||
                    DUT.PE11.b_last_out  !== 1'b1) begin
                    $display("ERROR [@%0t]: PE11 final fwd got a=%0d av=%b al=%b b=%0d bv=%b bl=%b",
                             $time, DUT.PE11.a_out, DUT.PE11.a_valid_out,
                             DUT.PE11.a_last_out, DUT.PE11.b_out,
                             DUT.PE11.b_valid_out, DUT.PE11.b_last_out);
                    errors = errors + 1;
                end
            end
            ACTIVE_STREAM = 0;
        end
    endtask

    task run_boundary_sweep;
        reg [15:0] ez_00, ez_01, ez_10, ez_11;
        reg [15:0] em_00, em_01, em_10, em_11;
        begin
            $display("MODE 3: BOUNDARY SWEEP (ZEROES & MAX 4-BIT 15)");

            // Zero matrix -> 0s
            golden_2x2(4'd0, 4'd0, 4'd0, 4'd0, 4'd0, 4'd0, 4'd0, 4'd0,
                       ez_00, ez_01, ez_10, ez_11);
            // Max unsigned 4-bit inputs (15*15 + 15*15 = 450)
            golden_2x2(4'd15, 4'd15, 4'd15, 4'd15, 4'd15, 4'd15, 4'd15, 4'd15,
                       em_00, em_01, em_10, em_11);

            if (WRONG_GOLDEN)
                em_11 = em_11 + 16'd1;

            ACTIVE_STREAM = 1;
            drive_matrix_wavefront(4'd0, 4'd0, 4'd0, 4'd0,
                                   4'd0, 4'd0, 4'd0, 4'd0,
                                   ez_00, ez_01, ez_10, ez_11,
                                   1'b1, 4'd15, 4'd15);
            finish_chained_second_matrix(4'd15, 4'd15, 4'd15, 4'd15,
                                         4'd15, 4'd15, 4'd15, 4'd15,
                                         em_00, em_01, em_10, em_11);
            ACTIVE_STREAM = 0;
        end
    endtask

    initial begin
        errors        = 0;
        checks        = 0;
        cycles        = 0;
        MODE          = 0;
        FAULT_CLEAR   = 0;
        WRONG_GOLDEN  = 0;
        FULL_WHITEBOX = 0;
        VCD_ENABLE    = 0;
        ACTIVE_STREAM = 0;

        if (!$value$plusargs("MODE=%d", MODE))                 MODE          = 0;
        if (!$value$plusargs("FAULT_CLEAR=%d", FAULT_CLEAR))   FAULT_CLEAR   = 0;
        if (!$value$plusargs("WRONG_GOLDEN=%d", WRONG_GOLDEN)) WRONG_GOLDEN  = 0;
        if (!$value$plusargs("FULL_WHITEBOX=%d", FULL_WHITEBOX)) FULL_WHITEBOX = 0;
        if (!$value$plusargs("VCD=%d", VCD_ENABLE))            VCD_ENABLE    = 0;

        if (VCD_ENABLE) begin
            $dumpfile("forgecore_acceptance.vcd");
            $dumpvars(0, forgecore_final_acceptance_tb);
        end

        clk   = 1'b0;
        rst   = 1'b1;
        clear = 1'b0;
        drive_idle();

        $display("FORGECORE-A1 FINAL ACCEPTANCE V2");
        $display("MODE=%0d FAULT_CLEAR=%0d WRONG_GOLDEN=%0d FULL_WHITEBOX=%0d VCD=%0d",
                 MODE, FAULT_CLEAR, WRONG_GOLDEN, FULL_WHITEBOX, VCD_ENABLE);

        repeat (2) @(posedge clk);
        cycles = cycles + 2;
        check_all_outputs_zero("Initial reset");

        @(negedge clk);
        rst = 1'b0;

        case (MODE)
            0: run_flush_recovery(1'b0);
            1: run_flush_recovery(1'b1);
            2: run_zero_bubble_streaming();
            3: run_boundary_sweep();
            default: begin
                $display("ERROR [@%0t]: Unknown MODE=%0d", $time, MODE);
                errors = errors + 1;
            end
        endcase

        $display("");
        $display("========================================");
        $display("FORGECORE-A1 FINAL ACCEPTANCE V2 REPORT");
        $display("========================================");
        $display("Cycles: %0d | Checks: %0d | Errors: %0d", cycles, checks, errors);

        if (errors != 0)
            $fatal(1, "FORGECORE-A1 FINAL ACCEPTANCE V2 FAILED (%0d errors)", errors);

        $display("FORGECORE-A1 FINAL ACCEPTANCE V2 PASSED");
        $finish;
    end

endmodule
