`timescale 1ns/1ps

// =============================================================================
// FORGECORE-A1 — R5 EXHAUSTIVE HANDSHAKE VERIFICATION
// Top module: forgecore_pe_handshake_r5_tb
// Target DUT: forgecore_systolic_pe
//
// Protocol verified: Paired-valid/last handshake + cycle-by-cycle forwarding.
// =============================================================================

module forgecore_pe_handshake_r5_tb;

    // -------------------------------------------------------------------------
    // DUT signals
    // -------------------------------------------------------------------------
    reg         clk;
    reg         rst;
    reg         clear;

    reg  [3:0]  a_in;
    reg         a_valid_in;
    reg         a_last_in;

    reg  [3:0]  b_in;
    reg         b_valid_in;
    reg         b_last_in;

    wire [3:0]  a_out;
    wire        a_valid_out;
    wire        a_last_out;

    wire [3:0]  b_out;
    wire        b_valid_out;
    wire        b_last_out;

    wire [15:0] result;
    wire        result_valid;

    // -------------------------------------------------------------------------
    // Counters & reference model state
    // -------------------------------------------------------------------------
    integer     errors;
    integer     checks;
    integer     cycles;

    reg  [15:0] ref_acc;
    reg  [15:0] ref_result;
    reg         ref_result_valid;

    always #5 clk = ~clk;

    // -------------------------------------------------------------------------
    // PE Instantiation
    // -------------------------------------------------------------------------
    forgecore_systolic_pe DUT (
        .clk          (clk),
        .rst          (rst),
        .clear        (clear),
        .a_in         (a_in),
        .a_valid_in   (a_valid_in),
        .a_last_in    (a_last_in),
        .b_in         (b_in),
        .b_valid_in   (b_valid_in),
        .b_last_in    (b_last_in),
        .a_out        (a_out),
        .a_valid_out  (a_valid_out),
        .a_last_out   (a_last_out),
        .b_out        (b_out),
        .b_valid_out  (b_valid_out),
        .b_last_out   (b_last_out),
        .result       (result),
        .result_valid (result_valid)
    );

    // -------------------------------------------------------------------------
    // Reference step & checking helpers
    // -------------------------------------------------------------------------
    task drive_idle;
        begin
            a_in       = 4'd0;
            a_valid_in = 1'b0;
            a_last_in  = 1'b0;
            b_in       = 4'd0;
            b_valid_in = 1'b0;
            b_last_in  = 1'b0;
        end
    endtask

    task reset_ref_model;
        begin
            ref_acc          = 16'd0;
            ref_result       = 16'd0;
            ref_result_valid = 1'b0;
        end
    endtask

    task check_no_xz_1b;
        input [8*24-1:0] sig_name;
        input            val;
        begin
            checks = checks + 1;
            if (val === 1'bx || val === 1'bz) begin
                $display("ERROR [@%0t cyc=%0d]: %0s is X/Z (%b)", $time, cycles, sig_name, val);
                errors = errors + 1;
            end
        end
    endtask

    task check_no_xz_vec;
        input [8*24-1:0] sig_name;
        input [15:0]     val;
        begin
            checks = checks + 1;
            if (^val === 1'bx) begin
                $display("ERROR [@%0t cyc=%0d]: %0s contains X/Z (0x%0h)", $time, cycles, sig_name, val);
                errors = errors + 1;
            end
        end
    endtask

    task step_and_verify;
        input [8*40-1:0] tag;
        reg   [15:0]     prod;
        reg   [15:0]     sum_with_prod;
        begin
            prod          = {12'd0, a_in} * {12'd0, b_in};
            sum_with_prod = ref_acc + prod;

            @(posedge clk);
            cycles = cycles + 1;
            #1;

            check_no_xz_1b("result_valid", result_valid);
            check_no_xz_1b("a_valid_out",  a_valid_out);
            check_no_xz_1b("a_last_out",   a_last_out);
            check_no_xz_1b("b_valid_out",  b_valid_out);
            check_no_xz_1b("b_last_out",   b_last_out);
            check_no_xz_vec("result",          result);
            check_no_xz_vec("DUT.accumulator", DUT.accumulator);

            // Compute expected next state from RTL protocol
            if (rst || clear) begin
                ref_acc          = 16'd0;
                ref_result       = 16'd0;
                ref_result_valid = 1'b0;
            end else begin
                ref_result_valid = 1'b0;
                if (a_valid_in && b_valid_in) begin
                    if (a_last_in && b_last_in) begin
                        ref_result       = sum_with_prod;
                        ref_result_valid = 1'b1;
                        ref_acc          = 16'd0;
                    end else begin
                        ref_acc = sum_with_prod;
                    end
                end
            end

            // Check internal accumulator via whitebox path
            checks = checks + 1;
            if (DUT.accumulator !== ref_acc) begin
                $display("ERROR [@%0t cyc=%0d %0s]: acc got %0d, exp %0d",
                         $time, cycles, tag, DUT.accumulator, ref_acc);
                errors = errors + 1;
            end

            // Check result_valid
            checks = checks + 1;
            if (result_valid !== ref_result_valid) begin
                $display("ERROR [@%0t cyc=%0d %0s]: result_valid got %b, exp %b",
                         $time, cycles, tag, result_valid, ref_result_valid);
                errors = errors + 1;
            end

            // Check result
            checks = checks + 1;
            if (result !== ref_result) begin
                $display("ERROR [@%0t cyc=%0d %0s]: result got %0d, exp %0d",
                         $time, cycles, tag, result, ref_result);
                errors = errors + 1;
            end

            // Check A forwarding
            checks = checks + 1;
            if (a_out !== a_in || a_valid_out !== a_valid_in || a_last_out !== a_last_in) begin
                $display("ERROR [@%0t cyc=%0d %0s]: A fwd got (%0d,v=%b,l=%b), exp (%0d,v=%b,l=%b)",
                         $time, cycles, tag, a_out, a_valid_out, a_last_out,
                         a_in, a_valid_in, a_last_in);
                errors = errors + 1;
            end

            // Check B forwarding
            checks = checks + 1;
            if (b_out !== b_in || b_valid_out !== b_valid_in || b_last_out !== b_last_in) begin
                $display("ERROR [@%0t cyc=%0d %0s]: B fwd got (%0d,v=%b,l=%b), exp (%0d,v=%b,l=%b)",
                         $time, cycles, tag, b_out, b_valid_out, b_last_out,
                         b_in, b_valid_in, b_last_in);
                errors = errors + 1;
            end
        end
    endtask

    task apply_cycle;
        input [3:0]      va;
        input [3:0]      vb;
        input            av;
        input            bv;
        input            al;
        input            bl;
        input [8*40-1:0] tag;
        begin
            @(negedge clk);
            rst        = 1'b0;
            clear      = 1'b0;
            a_in       = va;
            b_in       = vb;
            a_valid_in = av;
            b_valid_in = bv;
            a_last_in  = al;
            b_last_in  = bl;
            step_and_verify(tag);
        end
    endtask

    task flush_pe;
        input            use_rst;
        input [8*40-1:0] tag;
        begin
            @(negedge clk);
            drive_idle();
            if (use_rst) begin
                rst   = 1'b1;
                clear = 1'b0;
            end else begin
                rst   = 1'b0;
                clear = 1'b1;
            end
            step_and_verify(tag);

            @(negedge clk);
            rst   = 1'b0;
            clear = 1'b0;
        end
    endtask

    // -------------------------------------------------------------------------
    // R5-A: 16 combinations x 4 operand pairs = 64 directed cases
    // -------------------------------------------------------------------------
    task run_r5a_exhaustive_combos;
        integer g, combo;
        reg [3:0] op_a [0:3];
        reg [3:0] op_b [0:3];
        begin
            $display("[R5-A] Running 16 handshake combos x 4 operand pairs (64 cases)...");
            op_a[0] = 4'd5;  op_b[0] = 4'd7;
            op_a[1] = 4'd15; op_b[1] = 4'd1;
            op_a[2] = 4'd0;  op_b[2] = 4'd15;
            op_a[3] = 4'd15; op_b[3] = 4'd15;

            for (g = 0; g < 4; g = g + 1) begin
                for (combo = 0; combo < 16; combo = combo + 1) begin
                    // combo[3:0] = {a_valid_in, b_valid_in, a_last_in, b_last_in}
                    apply_cycle(op_a[g], op_b[g],
                                combo[3], combo[2], combo[1], combo[0],
                                "R5A_COMBO");
                    flush_pe(1'b0, "R5A_CLEAR_BETWEEN");
                end
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // R5-B: Stateful accumulation sequences
    // -------------------------------------------------------------------------
    task run_r5b_accumulation_sequences;
        begin
            $display("[R5-B] Running stateful accumulation sequences...");

            // Seq 1: 4-step accumulation ending with both last=1 (2*3 + 4*5 + 6*7 + 8*2 = 84)
            apply_cycle(4'd2, 4'd3, 1'b1, 1'b1, 1'b0, 1'b0, "R5B_S1_C1");
            apply_cycle(4'd4, 4'd5, 1'b1, 1'b1, 1'b1, 1'b0, "R5B_S1_C2");
            apply_cycle(4'd6, 4'd7, 1'b1, 1'b1, 1'b0, 1'b1, "R5B_S1_C3");
            apply_cycle(4'd8, 4'd2, 1'b1, 1'b1, 1'b1, 1'b1, "R5B_S1_C4");

            // Seq 2: Accumulation interrupted by invalid and mismatched-last cycles
            apply_cycle(4'd3, 4'd4, 1'b1, 1'b1, 1'b0, 1'b0, "R5B_S2_C1");
            apply_cycle(4'd9, 4'd9, 1'b1, 1'b0, 1'b1, 1'b1, "R5B_S2_HALF_A");
            apply_cycle(4'd9, 4'd9, 1'b0, 1'b1, 1'b1, 1'b1, "R5B_S2_HALF_B");
            apply_cycle(4'd2, 4'd5, 1'b1, 1'b1, 1'b1, 1'b0, "R5B_S2_C2");
            apply_cycle(4'd1, 4'd6, 1'b1, 1'b1, 1'b1, 1'b1, "R5B_S2_C3_END");
        end
    endtask

    // -------------------------------------------------------------------------
    // R5-C: Result retention, forwarding & clear/reset isolation
    // -------------------------------------------------------------------------
    task run_r5c_retention_and_isolation;
        begin
            $display("[R5-C] Running result retention, forwarding & clear/reset checks...");

            // Produce a completed result (3 * 4 = 12)
            apply_cycle(4'd3, 4'd4, 1'b1, 1'b1, 1'b1, 1'b1, "R5C_COMP_12");

            // Next cycle: idle -> result_valid drops to 0, result retains 12
            apply_cycle(4'd0, 4'd0, 1'b0, 1'b0, 1'b0, 1'b0, "R5C_RETAIN_IDLE");

            // Forwarding independent of valid: valid=0, last=1, non-zero data
            apply_cycle(4'd11, 4'd13, 1'b0, 1'b0, 1'b1, 1'b1, "R5C_FWD_INV_LAST");

            // Clear isolation vs reset isolation after dirtying accumulator
            apply_cycle(4'd7, 4'd3, 1'b1, 1'b1, 1'b0, 1'b0, "R5C_DIRTY_21");
            flush_pe(1'b0, "R5C_CLEAR_FLUSH");

            apply_cycle(4'd6, 4'd5, 1'b1, 1'b1, 1'b0, 1'b0, "R5C_DIRTY_30");
            flush_pe(1'b1, "R5C_RST_FLUSH");
        end
    endtask

    // -------------------------------------------------------------------------
    // Main simulation sequence
    // -------------------------------------------------------------------------
    initial begin
        clk    = 1'b0;
        rst    = 1'b1;
        clear  = 1'b0;
        errors = 0;
        checks = 0;
        cycles = 0;
        reset_ref_model();
        drive_idle();

        repeat (2) @(posedge clk);
        cycles = cycles + 2;

        @(negedge clk);
        rst = 1'b0;

        run_r5a_exhaustive_combos();
        run_r5b_accumulation_sequences();
        run_r5c_retention_and_isolation();

        $display("");
        $display("=============================================");
        $display("FORGECORE-A1 R5 HANDSHAKE VERIFICATION REPORT");
        $display("=============================================");
        $display("Cycles: %0d | Checks: %0d | Errors: %0d", cycles, checks, errors);

        if (errors != 0)
            $fatal(1, "FORGECORE-A1 R5 FAILED with %0d errors", errors);

        $display("FORGECORE-A1 R5 PASSED");
        $finish;
    end

endmodule
