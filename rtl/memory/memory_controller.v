`timescale 1ns/1ps

// 16 x 8-bit SRAM
module sram_16x8 (
    input clk,
    input reset,
    input write_enable,
    input [3:0] address,
    input [7:0] data_in,
    output [7:0] data_out
);

    reg [7:0] memory [0:15];
    integer i;

    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 16; i = i + 1)
                memory[i] <= 8'b0;
        end
        else if (write_enable) begin
            memory[address] <= data_in;
        end
    end

    assign data_out = memory[address];

endmodule


// Memory Read/Write Controller
module memory_controller (
    input clk,
    input reset,
    input request,
    input write_request,
    input [3:0] address,
    input [7:0] data_in,

    output reg [7:0] data_out,
    output busy,
    output done
);

    localparam IDLE     = 2'b00;
    localparam ACCESS   = 2'b01;
    localparam COMPLETE = 2'b10;

    reg [1:0] state;

    reg saved_write;
    reg [3:0] saved_address;
    reg [7:0] saved_data;

    wire [7:0] memory_data;
    wire memory_write_enable;

    assign memory_write_enable =
        (state == ACCESS) && saved_write;

    assign busy = (state == ACCESS);
    assign done = (state == COMPLETE);

    sram_16x8 memory_unit (
        .clk(clk),
        .reset(reset),
        .write_enable(memory_write_enable),
        .address(saved_address),
        .data_in(saved_data),
        .data_out(memory_data)
    );

    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            saved_write <= 0;
            saved_address <= 0;
            saved_data <= 0;
            data_out <= 0;
        end
        else begin
            case (state)

                IDLE: begin
                    if (request) begin
                        saved_write <= write_request;
                        saved_address <= address;
                        saved_data <= data_in;
                        state <= ACCESS;
                    end
                end

                ACCESS: begin
                    if (!saved_write)
                        data_out <= memory_data;

                    state <= COMPLETE;
                end

                COMPLETE: begin
                    state <= IDLE;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
