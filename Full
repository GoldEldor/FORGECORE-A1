`timescale 1ns/1ps

// =============================================================================
// FORGECORE-A1_FINAL_ACCEPTANCE_V3
// Single-root, plusarg-driven, cycle-accurate whitebox + blackbox harness.
//
// Modes:
//   +MODE=0           Clear recovery (28 -> clear -> 0 -> fresh matrix)
//   +MODE=1           Reset recovery (28 -> rst   -> 0 -> fresh matrix)
//   +MODE=2           Zero-bubble back-to-back streaming (2 deterministic tiles)
//   +MODE=3           Boundary sweep (all-0s -> all-15s chained, PE00..PE11 check)
//   +MODE=4           Asymmetric handshake torture (valid/last mismatch half-beats)
//   +MODE=5           Zero-bubble PRNG stress stream (+TILES=N, +SEED=S)
//
// Switches:
//   +FAULT_CLEAR=1    Withhold clear in MODE=0 to prove $fatal exit path
//   +WRONG_GOLDEN=1   Corrupt expected c11 by +1 to prove golden-mismatch exit
//   +FULL_WHITEBOX=1  Assert internal PE00..PE11 accumulators & forwarding regs
//   +VCD=1            Dump forgecore_acceptance_v3.vcd
//   +TILES=<int>      Number of back-to-back matrices in MODE=5 (default 16)
//   +SEED=<int>       Deterministic PRNG seed for MODE=5 (default 32'hF046E001)
// =============================================================================

module forgecore_final_acceptance_tb;

    // -------------------------------------------------------------------------
    // DUT I/O
    // -------------------------------------------------------------------------
    reg         clk, rst, clear;

    reg  [3:0]  a_row0, a_row1;
    reg         a_row0_valid, a_row0_last;
    reg         a_row1_valid, a_row1_last;

    reg  [3:0]  b_col0, b_col1;
    reg         b_col0_valid, b_col0_last;
    reg         b_col1_valid, b_col1_last;

    wire [15:0] c00, c01, c10, c11;
    wire        c00_valid, c01_valid, c10_valid, c11_valid;

    // -------------------------------------------------------------------------
    // Harness state & plusargs
    // -------------------------------------------------------------------------
    integer errors;
    integer checks;
    integer cycles;
    integer tiles_done;

    integer MODE;
    integer FAULT_CLEAR;
    integer WRONG_GOLDEN;
    integer FULL_WHITEBOX;
    integer VCD_ENABLE;
    integer NUM_TILES;
    integer SEED;
    integer ACTIVE_STREAM;
    integer MAX_CYCLES;

    // -------------------------------------------------------------------------
    // Clock generator (100 MHz, 10 ns period)
    // -------------------------------------------------------------------------
    always #5 clk = ~clk;

    // -------------------------------------------------------------------------
    // Watchdog timer (kills runaway sims cleanly)
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (cycles > MAX_CYCLES) begin
            $fatal(2, "WATCHDOG TIMEOUT after %0d cycles (MODE=%0d)", cycles, MODE);
        end
    end

    // -------------------------------------------------------------------------
    // DUT Instantiation
    // -------------------------------------------------------------------------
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

    // -------------------------------------------------------------------------
    // Low-level drivers & golden reference model
    // -------------------------------------------------------------------------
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

    // -------------------------------------------------------------------------
    // Output & whitebox assertion primitives
    // -------------------------------------------------------------------------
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
                    $display("ERROR [@%0t cyc=%0d]: %0s contains X/Z (0x%0h) while valid",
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
                $display("ERROR [@%0t cyc=%0d]: %0s failed to clear valids (got %b)",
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

    task check_pe_fwd_state;
        input [8*8-1:0] pe_name;
        input [3:0]     a_o, exp_a_o;
        input           av_o, exp_av_o;
        input           al_o, exp_al_o;
        input [3:0]     b_o, exp_b_o;
        input           bv_o, exp_bv_o;
        input           bl_o, exp_bl_o;
        begin
            checks = checks + 1;
            if (a_o  !== exp_a_o  || av_o !== exp_av_o || al_o !== exp_al_o ||
                b_o  !== exp_b_o  || bv_o !== exp_bv_o || bl_o !== exp_bl_o) begin
                $display("ERROR [@%0t cyc=%0d]: %0s fwd got a=%0d(v=%b,l=%b) b=%0d(v=%b,l=%b), exp a=%0d(v=%b,l=%b) b=%0d(v=%b,l=%b)",
                         $time, cycles, pe_name,
                         a_o, av_o, al_o, b_o, bv_o, bl_o,
                         exp_a_o, exp_av_o, exp_al_o, exp_b_o, exp_bv_o, exp_bl_o);
                errors = errors + 1;
            end
        end
    endtask

    task check_pe_acc;
        input [8*8-1:0] pe_name;
        input [15:0]    actual;
        input [15:0]    expected;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                $display("ERROR [@%0t cyc=%0d]: %0s.accumulator got %0d, expected %0d",
                         $time, cycles, pe_name, actual, expected);
                errors = errors + 1;
            end
        end
    endtask

    task check_pe_clean;
        begin
            check_pe_acc("PE00", DUT.PE00.accumulator, 16'd0);
            check_pe_acc("PE01", DUT.PE01.accumulator, 16'd0);
            check_pe_acc("PE10", DUT.PE10.accumulator, 16'd0);
            check_pe_acc("PE11", DUT.PE11.accumulator, 16'd0);

            check_pe_fwd_state("PE00",
                               DUT.PE00.a_out, 4'd0, DUT.PE00.a_valid_out, 1'b0, DUT.PE00.a_last_out, 1'b0,
                               DUT.PE00.b_out, 4'd0, DUT.PE00.b_valid_out, 1'b0, DUT.PE00.b_last_out, 1'b0);

            if (FULL_WHITEBOX) begin
                check_pe_fwd_state("PE01",
                                   DUT.PE01.a_out, 4'd0, DUT.PE01.a_valid_out, 1'b0, DUT.PE01.a_last_out, 1'b0,
                                   DUT.PE01.b_out, 4'd0, DUT.PE01.b_valid_out, 1'b0, DUT.PE01.b_last_out, 1'b0);
                check_pe_fwd_state("PE10",
                                   DUT.PE10.a_out, 4'd0, DUT.PE10.a_valid_out, 1'b0, DUT.PE10.a_last_out, 1'b0,
                                   DUT.PE10.b_out, 4'd0, DUT.PE10.b_valid_out, 1'b0, DUT.PE10.b_last_out, 1'b0);
                check_pe_fwd_state("PE11",
                                   DUT.PE11.a_out, 4'd0, DUT.PE11.a_valid_out, 1'b0, DUT.PE11.a_last_out, 1'b0,
                                   DUT.PE11.b_out, 4'd0, DUT.PE11.b_valid_out, 1'b0, DUT.PE11.b_last_out, 1'b0);
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // Wavefront drivers
    // -------------------------------------------------------------------------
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
            if (FULL_WHITEBOX)
                check_pe_acc("PE00", DUT.PE00.accumulator, {12'd0, a00} * {12'd0, b00});

            // Cycle 2
            @(negedge clk);
            drive_idle();
            a_row0 = a01; a_row0_valid = 1'b1; a_row0_last = 1'b1;
            b_col0 = b10; b_col0_valid = 1'b1; b_col0_last = 1'b1;
            a_row1 = a10; a_row1_valid = 1'b1; a_row1_last = 1'b0;
            b_col1 = b01; b_col1_valid = 1'b1; b_col1_last = 1'b0;
            check_step(4'b0001, e00, e01, e10, e11);
            if (FULL_WHITEBOX)
                check_pe_acc("PE00", DUT.PE00.accumulator, 16'd0);

            // Cycle 3
            @(negedge clk);
            drive_idle();
            a_row1 = a11; a_row1_valid = 1'b1; a_row1_last = 1'b1;
            b_col1 = b11; b_col1_valid = 1'b1; b_col1_last = 1'b1;
            check_step(4'b0110, e00, e01, e10, e11);
            if (FULL_WHITEBOX) begin
                check_pe_acc("PE01", DUT.PE01.accumulator, 16'd0);
                check_pe_acc("PE10", DUT.PE10.accumulator, 16'd0);
            end

            // Cycle 4 (optionally launches Cycle 1 of the next matrix)
            @(negedge clk);
            drive_idle();
            if (chain_next) begin
                a_row0 = n_a00; a_row0_valid = 1'b1; a_row0_last = 1'b0;
                b_col0 = n_b00; b_col0_valid = 1'b1; b_col0_last = 1'b0;
            end
            check_step(4'b1000, e00, e01, e10, e11);
            if (FULL_WHITEBOX)
                check_pe_acc("PE11", DUT.PE11.accumulator, 16'd0);

            tiles_done = tiles_done + 1;
        end
    endtask

    task finish_chained_matrix;
        input [3:0]  a00, a01, a10, a11;
        input [3:0]  b00, b01, b10, b11;
        input [15:0] e00, e01, e10, e11;
        input        chain_next;
        input [3:0]  n_a00, n_b00;
        begin
            // Cycle 2
            @(negedge clk);
            drive_idle();
            a_row0 = a01; a_row0_valid = 1'b1; a_row0_last = 1'b1;
            b_col0 = b10; b_col0_valid = 1'b1; b_col0_last = 1'b1;
            a_row1 = a10; a_row1_valid = 1'b1; a_row1_last = 1'b0;
            b_col1 = b01; b_col1_valid = 1'b1; b_col1_last = 1'b0;
            check_step(4'b0001, e00, e01, e10, e11);
            if (FULL_WHITEBOX)
                check_pe_acc("PE00", DUT.PE00.accumulator, 16'd0);

            // Cycle 3
            @(negedge clk);
            drive_idle();
            a_row1 = a11; a_row1_valid = 1'b1; a_row1_last = 1'b1;
            b_col1 = b11; b_col1_valid = 1'b1; b_col1_last = 1'b1;
            check_step(4'b0110, e00, e01, e10, e11);
            if (FULL_WHITEBOX) begin
                check_pe_acc("PE01", DUT.PE01.accumulator, 16'd0);
                check_pe_acc("PE10", DUT.PE10.accumulator, 16'd0);
            end

            // Cycle 4
            @(negedge clk);
            drive_idle();
            if (chain_next) begin
                a_row0 = n_a00; a_row0_valid = 1'b1; a_row0_last = 1'b0;
                b_col0 = n_b00; b_col0_valid = 1'b1; b_col0_last = 1'b0;
            end
            check_step(4'b1000, e00, e01, e10, e11);
            if (FULL_WHITEBOX)
                check_pe_acc("PE11", DUT.PE11.accumulator, 16'd0);

            tiles_done = tiles_done + 1;
        end
    endtask

    // -------------------------------------------------------------------------
    // Verification Modes
    // -------------------------------------------------------------------------
    task run_flush_recovery;
        input use_reset;
        reg [15:0] e00, e01, e10, e11;
        begin
            if (use_reset) $display("MODE 1: RESET RECOVERY");
            else           $display("MODE 0: CLEAR RECOVERY");

            // Dirty PE00: 4 * 7 = 28
            @(negedge clk);
            drive_idle();
            a_row0 = 4'd4; a_row0_valid = 1'b1; a_row0_last = 1'b0;
            b_col0 = 4'd7; b_col0_valid = 1'b1; b_col0_last = 1'b0;
            check_step(4'b0000, 16'd0, 16'd0, 16'd0, 16'd0);
            check_pe_acc("PE00", DUT.PE00.accumulator, 16'd28);

            // Flush or fault-inject
            @(negedge clk);
            drive_idle();
            if (use_reset) begin
                rst = 1'b1;
                check_all_outputs_zero("Reset");
                if (clear !== 1'b0) begin
                    $display("ERROR [@%0t cyc=%0d]: clear altered during reset", $time, cycles);
                    errors = errors + 1;
                end
            end else begin
                if (FAULT_CLEAR == 0) clear = 1'b1;
                check_all_outputs_zero("Clear");
                if (rst !== 1'b0) begin
                    $display("ERROR [@%0t cyc=%0d]: rst altered during clear", $time, cycles);
                    errors = errors + 1;
                end
            end

            check_pe_clean();

            @(negedge clk);
            if (use_reset)            rst   = 1'b0;
            else if (FAULT_CLEAR == 0) clear = 1'b0;

            golden_2x2(4'd1,4'd2,4'd3,4'd4, 4'd5,4'd6,4'd7,4'd8, e00,e01,e10,e11);
            if (WRONG_GOLDEN) e11 = e11 + 16'd1;

            drive_matrix_wavefront(4'd1,4'd2,4'd3,4'd4, 4'd5,4'd6,4'd7,4'd8,
                                   e00,e01,e10,e11, 1'b0, 4'd0,4'd0);
        end
    endtask

    task run_zero_bubble_streaming;
        reg [15:0] e1_00, e1_01, e1_10, e1_11;
        reg [15:0] e2_00, e2_01, e2_10, e2_11;
        begin
            $display("MODE 2: ZERO-BUBBLE BACK-TO-BACK STREAMING");

            golden_2x2(4'd1,4'd2,4'd3,4'd4, 4'd5,4'd6,4'd7,4'd8,
                       e1_00,e1_01,e1_10,e1_11);
            golden_2x2(4'd2,4'd9,4'd7,4'd3, 4'd4,4'd11,4'd6,4'd5,
                       e2_00,e2_01,e2_10,e2_11);
            if (WRONG_GOLDEN) e2_11 = e2_11 + 16'd1;

            ACTIVE_STREAM = 1;
            drive_matrix_wavefront(4'd1,4'd2,4'd3,4'd4, 4'd5,4'd6,4'd7,4'd8,
                                   e1_00,e1_01,e1_10,e1_11, 1'b1, 4'd2,4'd4);
            finish_chained_matrix(4'd2,4'd9,4'd7,4'd3, 4'd4,4'd11,4'd6,4'd5,
                                  e2_00,e2_01,e2_10,e2_11, 1'b0, 4'd0,4'd0);
            ACTIVE_STREAM = 0;

            if (FULL_WHITEBOX) begin
                check_pe_fwd_state("PE11",
                                   DUT.PE11.a_out, 4'd3, DUT.PE11.a_valid_out, 1'b1, DUT.PE11.a_last_out, 1'b1,
                                   DUT.PE11.b_out, 4'd5, DUT.PE11.b_valid_out, 1'b1, DUT.PE11.b_last_out, 1'b1);
            end
        end
    endtask

    task run_boundary_sweep;
        reg [15:0] ez_00, ez_01, ez_10, ez_11;
        reg [15:0] em_00, em_01, em_10, em_11;
        begin
            $display("MODE 3: BOUNDARY SWEEP (ZEROES -> MAX 4-BIT 15)");

            golden_2x2(4'd0,4'd0,4'd0,4'd0, 4'd0,4'd0,4'd0,4'd0,
                       ez_00,ez_01,ez_10,ez_11);
            golden_2x2(4'd15,4'd15,4'd15,4'd15, 4'd15,4'd15,4'd15,4'd15,
                       em_00,em_01,em_10,em_11);
            if (WRONG_GOLDEN) em_11 = em_11 + 16'd1;

            ACTIVE_STREAM = 1;
            drive_matrix_wavefront(4'd0,4'd0,4'd0,4'd0, 4'd0,4'd0,4'd0,4'd0,
                                   ez_00,ez_01,ez_10,ez_11, 1'b1, 4'd15,4'd15);
            finish_chained_matrix(4'd15,4'd15,4'd15,4'd15, 4'd15,4'd15,4'd15,4'd15,
                                  em_00,em_01,em_10,em_11, 1'b0, 4'd0,4'd0);
            ACTIVE_STREAM = 0;

            if (FULL_WHITEBOX) begin
                check_pe_fwd_state("PE00",
                                   DUT.PE00.a_out, 4'd0,  DUT.PE00.a_valid_out, 1'b0, DUT.PE00.a_last_out, 1'b0,
                                   DUT.PE00.b_out, 4'd0,  DUT.PE00.b_valid_out, 1'b0, DUT.PE00.b_last_out, 1'b0);
                check_pe_fwd_state("PE01",
                                   DUT.PE01.a_out, 4'd0,  DUT.PE01.a_valid_out, 1'b0, DUT.PE01.a_last_out, 1'b0,
                                   DUT.PE01.b_out, 4'd0,  DUT.PE01.b_valid_out, 1'b0, DUT.PE01.b_last_out, 1'b0);
                check_pe_fwd_state("PE10",
                                   DUT.PE10.a_out, 4'd0,  DUT.PE10.a_valid_out, 1'b0, DUT.PE10.a_last_out, 1'b0,
                                   DUT.PE10.b_out, 4'd0,  DUT.PE10.b_valid_out, 1'b0, DUT.PE10.b_last_out, 1'b0);
                check_pe_fwd_state("PE11",
                                   DUT.PE11.a_out, 4'd15, DUT.PE11.a_valid_out, 1'b1, DUT.PE11.a_last_out, 1'b1,
                                   DUT.PE11.b_out, 4'd15, DUT.PE11.b_valid_out, 1'b1, DUT.PE11.b_last_out, 1'b1);
            end
        end
    endtask

    task run_asymmetric_handshake_torture;
        reg [15:0] e00, e01, e10, e11;
        begin
            $display("MODE 4: ASYMMETRIC HANDSHAKE TORTURE (VALID/LAST MISMATCH)");

            // Half-valid: only a_row0_valid=1, b_col0_valid=0 -> must NOT accumulate
            @(negedge clk);
            drive_idle();
            a_row0 = 4'd9; a_row0_valid = 1'b1; a_row0_last = 1'b1;
            check_step(4'b0000, 16'd0, 16'd0, 16'd0, 16'd0);
            check_pe_acc("PE00", DUT.PE00.accumulator, 16'd0);

            // Half-valid: only b_col0_valid=1, a_row0_valid=0 -> must NOT accumulate
            @(negedge clk);
            drive_idle();
            b_col0 = 4'd6; b_col0_valid = 1'b1; b_col0_last = 1'b1;
            check_step(4'b0000, 16'd0, 16'd0, 16'd0, 16'd0);
            check_pe_acc("PE00", DUT.PE00.accumulator, 16'd0);

            // Drain cleanly and run one full matrix to confirm array integrity
            @(negedge clk);
            drive_idle();
            check_step(4'b0000, 16'd0, 16'd0, 16'd0, 16'd0);

            golden_2x2(4'd2,4'd3,4'd1,4'd4, 4'd5,4'd2,4'd6,4'd7, e00,e01,e10,e11);
            drive_matrix_wavefront(4'd2,4'd3,4'd1,4'd4, 4'd5,4'd2,4'd6,4'd7,
                                   e00,e01,e10,e11, 1'b0, 4'd0,4'd0);
        end
    endtask

    task run_prng_stress_stream;
        integer t;
        reg [3:0]  ca00, ca01, ca10, ca11, cb00, cb01, cb10, cb11;
        reg [3:0]  na00, na01, na10, na11, nb00, nb01, nb10, nb11;
        reg [15:0] e00, e01, e10, e11;
        reg        has_next;
        begin
            $display("MODE 5: PRNG ZERO-BUBBLE STRESS (TILES=%0d SEED=0x%08h)", NUM_TILES, SEED);

            ca00 = $random(SEED) & 4'hF; ca01 = $random(SEED) & 4'hF;
            ca10 = $random(SEED) & 4'hF; ca11 = $random(SEED) & 4'hF;
            cb00 = $random(SEED) & 4'hF; cb01 = $random(SEED) & 4'hF;
            cb10 = $random(SEED) & 4'hF; cb11 = $random(SEED) & 4'hF;

            ACTIVE_STREAM = 1;
            for (t = 0; t < NUM_TILES; t = t + 1) begin
                has_next = (t < (NUM_TILES - 1));
                if (has_next) begin
                    na00 = $random(SEED) & 4'hF; na01 = $random(SEED) & 4'hF;
                    na10 = $random(SEED) & 4'hF; na11 = $random(SEED) & 4'hF;
                    nb00 = $random(SEED) & 4'hF; nb01 = $random(SEED) & 4'hF;
                    nb10 = $random(SEED) & 4'hF; nb11 = $random(SEED) & 4'hF;
                end else begin
                    na00 = 4'd0; nb00 = 4'd0;
                end

                golden_2x2(ca00,ca01,ca10,ca11, cb00,cb01,cb10,cb11, e00,e01,e10,e11);
                if (WRONG_GOLDEN && !has_next) e11 = e11 + 16'd1;

                if (t == 0) begin
                    drive_matrix_wavefront(ca00,ca01,ca10,ca11, cb00,cb01,cb10,cb11,
                                           e00,e01,e10,e11, has_next, na00, nb00);
                end else begin
                    finish_chained_matrix(ca00,ca01,ca10,ca11, cb00,cb01,cb10,cb11,
                                          e00,e01,e10,e11, has_next, na00, nb00);
                end

                ca00 = na00; ca01 = na01; ca10 = na10; ca11 = na11;
                cb00 = nb00; cb01 = nb01; cb10 = nb10; cb11 = nb11;
            end
            ACTIVE_STREAM = 0;
        end
    endtask

    // -------------------------------------------------------------------------
    // Main entry point
    // -------------------------------------------------------------------------
    initial begin
        errors        = 0;
        checks        = 0;
        cycles        = 0;
        tiles_done    = 0;
        MODE          = 0;
        FAULT_CLEAR   = 0;
        WRONG_GOLDEN  = 0;
        FULL_WHITEBOX = 0;
        VCD_ENABLE    = 0;
        NUM_TILES     = 16;
        SEED          = 32'hF046E001;
        ACTIVE_STREAM = 0;

        if (!$value$plusargs("MODE=%d", MODE))                  MODE          = 0;
        if (!$value$plusargs("FAULT_CLEAR=%d", FAULT_CLEAR))    FAULT_CLEAR   = 0;
        if (!$value$plusargs("WRONG_GOLDEN=%d", WRONG_GOLDEN))  WRONG_GOLDEN  = 0;
        if (!$value$plusargs("FULL_WHITEBOX=%d", FULL_WHITEBOX)) FULL_WHITEBOX = 0;
        if (!$value$plusargs("VCD=%d", VCD_ENABLE))             VCD_ENABLE    = 0;
        if (!$value$plusargs("TILES=%d", NUM_TILES))            NUM_TILES     = 16;
        if (!$value$plusargs("SEED=%d", SEED))                  SEED          = 32'hF046E001;

        MAX_CYCLES = (NUM_TILES * 6) + 128;

        if (VCD_ENABLE) begin
            $dumpfile("forgecore_acceptance_v3.vcd");
            $dumpvars(0, forgecore_final_acceptance_tb);
        end

        clk   = 1'b0;
        rst   = 1'b1;
        clear = 1'b0;
        drive_idle();

        $display("FORGECORE-A1 FINAL ACCEPTANCE V3");
        $display("MODE=%0d FAULT_CLEAR=%0d WRONG_GOLDEN=%0d FULL_WHITEBOX=%0d VCD=%0d TILES=%0d",
                 MODE, FAULT_CLEAR, WRONG_GOLDEN, FULL_WHITEBOX, VCD_ENABLE, NUM_TILES);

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
            4: run_asymmetric_handshake_torture();
            5: run_prng_stress_stream();
            default: begin
                $display("ERROR [@%0t]: Unknown MODE=%0d", $time, MODE);
                errors = errors + 1;
            end
        endcase

        $display("");
        $display("========================================");
        $display("FORGECORE-A1 FINAL ACCEPTANCE V3 REPORT");
        $display("========================================");
        $display("Mode: %0d | Tiles: %0d | Cycles: %0d | Checks: %0d | Errors: %0d",
                 MODE, tiles_done, cycles, checks, errors);

        if (errors != 0)
            $fatal(1, "FORGECORE-A1 FINAL ACCEPTANCE V3 FAILED (%0d errors)", errors);

        $display("FORGECORE-A1 FINAL ACCEPTANCE V3 PASSED");
        $finish;
    end

endmodule
