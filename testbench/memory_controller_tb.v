`timescale 1ns/1ps

module testbench;

    reg clk;
    reg reset;
    reg request;
    reg write_request;
    reg [3:0] address;
    reg [7:0] data_in;

    wire [7:0] data_out;
    wire busy;
    wire done;

    integer tests = 0;
    integer errors = 0;

    memory_controller dut (
        .clk(clk),
        .reset(reset),
        .request(request),
        .write_request(write_request),
        .address(address),
        .data_in(data_in),
        .data_out(data_out),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    task transact;
        input wr;
        input [3:0] addr;
        input [7:0] din;
        input check_read;
        input [7:0] expected;

        begin
            @(negedge clk);

            write_request = wr;
            address = addr;
            data_in = din;
            request = 1;

            @(negedge clk);
            request = 0;

            #1;

            tests = tests + 1;

            if (busy !== 1'b1) begin
                errors = errors + 1;
                $display("ERROR: Controller did not enter ACCESS");
            end

            wait(done === 1'b1);
            #1;

            if (check_read && data_out !== expected) begin
                errors = errors + 1;
                $display("ERROR: Address %0d expected %h, got %h",
                         addr, expected, data_out);
            end

            if (done !== 1'b1) begin
                errors = errors + 1;
                $display("ERROR: DONE signal missing");
            end

            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        request = 0;
        write_request = 0;
        address = 0;
        data_in = 0;

        @(posedge clk);
        #1;
        reset = 0;

        // Write and read
        transact(1, 3, 8'hA5, 0, 0);
        transact(0, 3, 0, 1, 8'hA5);

        // Overwrite and read again
        transact(1, 3, 8'h3C, 0, 0);
        transact(0, 3, 0, 1, 8'h3C);

        // Check another cleared address
        transact(0, 7, 0, 1, 8'h00);

        $display("==============================");
        $display("A6.3 READ/WRITE CONTROLLER");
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
