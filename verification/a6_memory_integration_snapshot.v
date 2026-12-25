`timescale 1ns/1ps

// Standalone A6.4/A6.5 simulation snapshot.
// Includes the exact module set used for the integrated EDA Playground run.

module sram_16x8 (
    input clk, input reset, input write_enable,
    input [3:0] address, input [7:0] data_in,
    output [7:0] data_out
);
    reg [7:0] memory [0:15];
    integer i;
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 16; i = i + 1)
                memory[i] <= 8'b0;
        end else if (write_enable) begin
            memory[address] <= data_in;
        end
    end
    assign data_out = memory[address];
endmodule

module register_bank_4x8 (
    input clk, input reset, input write_enable,
    input [1:0] write_address, input [7:0] data_in,
    input [1:0] read_address, output [7:0] data_out
);
    reg [7:0] registers [0:3];
    integer i;
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 4; i = i + 1)
                registers[i] <= 8'b0;
        end else if (write_enable) begin
            registers[write_address] <= data_in;
        end
    end
    assign data_out = registers[read_address];
endmodule

module memory_controller (
    input clk, input reset, input request, input write_request,
    input [3:0] address, input [7:0] data_in,
    output reg [7:0] data_out, output reg busy, output reg done
);
    localparam IDLE = 2'b00;
    localparam ACCESS = 2'b01;
    localparam COMPLETE = 2'b10;
    reg [1:0] state;
    reg stored_write;
    reg [3:0] stored_address;
    reg [7:0] stored_data;
    wire [7:0] memory_data;
    wire memory_write_enable;

    assign memory_write_enable = (state == ACCESS) && stored_write;

    sram_16x8 memory (
        .clk(clk), .reset(reset), .write_enable(memory_write_enable),
        .address(stored_address), .data_in(stored_data), .data_out(memory_data)
    );

    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            stored_write <= 0;
            stored_address <= 0;
            stored_data <= 0;
            data_out <= 0;
            busy <= 0;
            done <= 0;
        end else begin
            case (state)
                IDLE: begin
                    busy <= 0;
                    done <= 0;
                    if (request) begin
                        stored_write <= write_request;
                        stored_address <= address;
                        stored_data <= data_in;
                        state <= ACCESS;
                        busy <= 1;
                    end
                end
                ACCESS: begin
                    if (!stored_write)
                        data_out <= memory_data;
                    state <= COMPLETE;
                    busy <= 0;
                    done <= 1;
                end
                COMPLETE: begin
                    state <= IDLE;
                    done <= 0;
                end
                default: begin
                    state <= IDLE;
                    busy <= 0;
                    done <= 0;
                end
            endcase
        end
    end
endmodule

module forgecore_memory_system (
    input clk, input reset,
    input memory_request, input memory_write,
    input [3:0] memory_address, input [7:0] memory_data_in,
    output [7:0] memory_data_out, output memory_busy, output memory_done,
    input register_write, input [1:0] register_write_address,
    input [7:0] register_data_in, input [1:0] register_read_address,
    output [7:0] register_data_out
);
    memory_controller controller (
        .clk(clk), .reset(reset), .request(memory_request),
        .write_request(memory_write), .address(memory_address),
        .data_in(memory_data_in), .data_out(memory_data_out),
        .busy(memory_busy), .done(memory_done)
    );
    register_bank_4x8 registers (
        .clk(clk), .reset(reset), .write_enable(register_write),
        .write_address(register_write_address), .data_in(register_data_in),
        .read_address(register_read_address), .data_out(register_data_out)
    );
endmodule
