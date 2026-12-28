`timescale 1ns/1ps

module forgecore_systolic_pe #(
    parameter DATA_WIDTH = 4,
    parameter ACC_WIDTH  = 16
)(
    input wire clk,
    input wire rst,
    input wire clear,

    input wire [DATA_WIDTH-1:0] a_in,
    input wire a_valid_in,
    input wire a_last_in,

    input wire [DATA_WIDTH-1:0] b_in,
    input wire b_valid_in,
    input wire b_last_in,

    output reg [DATA_WIDTH-1:0] a_out,
    output reg a_valid_out,
    output reg a_last_out,

    output reg [DATA_WIDTH-1:0] b_out,
    output reg b_valid_out,
    output reg b_last_out,

    output reg [ACC_WIDTH-1:0] result,
    output reg result_valid
);

    reg [ACC_WIDTH-1:0] accumulator;
    wire [2*DATA_WIDTH-1:0] product;

    assign product = a_in * b_in;

    always @(posedge clk) begin
        if (rst || clear) begin
            a_out        <= 0;
            a_valid_out  <= 0;
            a_last_out   <= 0;

            b_out        <= 0;
            b_valid_out  <= 0;
            b_last_out   <= 0;

            accumulator <= 0;
            result       <= 0;
            result_valid <= 0;
        end
        else begin
            // Forward A horizontally.
            a_out       <= a_in;
            a_valid_out <= a_valid_in;
            a_last_out  <= a_last_in;

            // Forward B vertically.
            b_out       <= b_in;
            b_valid_out <= b_valid_in;
            b_last_out  <= b_last_in;

            result_valid <= 0;

            // Multiply and accumulate when both inputs are valid.
            if (a_valid_in && b_valid_in) begin
                if (a_last_in && b_last_in) begin
                    result       <= accumulator + product;
                    accumulator <= 0;
                    result_valid <= 1;
                end
                else begin
                    accumulator <= accumulator + product;
                end
            end
        end
    end

endmodule


module forgecore_systolic_array_2x2 #(
    parameter DATA_WIDTH = 4,
    parameter ACC_WIDTH  = 16
)(
    input wire clk,
    input wire rst,
    input wire clear,

    // Input row 0
    input wire [DATA_WIDTH-1:0] a_row0,
    input wire a_row0_valid,
    input wire a_row0_last,

    // Input row 1
    input wire [DATA_WIDTH-1:0] a_row1,
    input wire a_row1_valid,
    input wire a_row1_last,

    // Input column 0
    input wire [DATA_WIDTH-1:0] b_col0,
    input wire b_col0_valid,
    input wire b_col0_last,

    // Input column 1
    input wire [DATA_WIDTH-1:0] b_col1,
    input wire b_col1_valid,
    input wire b_col1_last,

    // Matrix result outputs
    output wire [ACC_WIDTH-1:0] c00,
    output wire [ACC_WIDTH-1:0] c01,
    output wire [ACC_WIDTH-1:0] c10,
    output wire [ACC_WIDTH-1:0] c11,

    output wire c00_valid,
    output wire c01_valid,
    output wire c10_valid,
    output wire c11_valid
);

    // PE00 forwarding signals
    wire [DATA_WIDTH-1:0] a00_to_a01;
    wire a00_valid_to_a01;
    wire a00_last_to_a01;

    wire [DATA_WIDTH-1:0] b00_to_b10;
    wire b00_valid_to_b10;
    wire b00_last_to_b10;

    // PE01 forwarding signals
    wire [DATA_WIDTH-1:0] b01_to_b11;
    wire b01_valid_to_b11;
    wire b01_last_to_b11;

    // PE10 forwarding signals
    wire [DATA_WIDTH-1:0] a10_to_a11;
    wire a10_valid_to_a11;
    wire a10_last_to_a11;

    // PE00: top-left
    forgecore_systolic_pe #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE00 (
        .clk(clk), .rst(rst), .clear(clear),

        .a_in(a_row0),
        .a_valid_in(a_row0_valid),
        .a_last_in(a_row0_last),

        .b_in(b_col0),
        .b_valid_in(b_col0_valid),
        .b_last_in(b_col0_last),

        .a_out(a00_to_a01),
        .a_valid_out(a00_valid_to_a01),
        .a_last_out(a00_last_to_a01),

        .b_out(b00_to_b10),
        .b_valid_out(b00_valid_to_b10),
        .b_last_out(b00_last_to_b10),

        .result(c00),
        .result_valid(c00_valid)
    );

    // PE01: top-right
    forgecore_systolic_pe #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE01 (
        .clk(clk), .rst(rst), .clear(clear),

        .a_in(a00_to_a01),
        .a_valid_in(a00_valid_to_a01),
        .a_last_in(a00_last_to_a01),

        .b_in(b_col1),
        .b_valid_in(b_col1_valid),
        .b_last_in(b_col1_last),

        .a_out(),
        .a_valid_out(),
        .a_last_out(),

        .b_out(b01_to_b11),
        .b_valid_out(b01_valid_to_b11),
        .b_last_out(b01_last_to_b11),

        .result(c01),
        .result_valid(c01_valid)
    );

    // PE10: bottom-left
    forgecore_systolic_pe #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE10 (
        .clk(clk), .rst(rst), .clear(clear),

        .a_in(a_row1),
        .a_valid_in(a_row1_valid),
        .a_last_in(a_row1_last),

        .b_in(b00_to_b10),
        .b_valid_in(b00_valid_to_b10),
        .b_last_in(b00_last_to_b10),

        .a_out(a10_to_a11),
        .a_valid_out(a10_valid_to_a11),
        .a_last_out(a10_last_to_a11),

        .b_out(),
        .b_valid_out(),
        .b_last_out(),

        .result(c10),
        .result_valid(c10_valid)
    );

    // PE11: bottom-right
    forgecore_systolic_pe #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) PE11 (
        .clk(clk), .rst(rst), .clear(clear),

        .a_in(a10_to_a11),
        .a_valid_in(a10_valid_to_a11),
        .a_last_in(a10_last_to_a11),

        .b_in(b01_to_b11),
        .b_valid_in(b01_valid_to_b11),
        .b_last_in(b01_last_to_b11),

        .a_out(),
        .a_valid_out(),
        .a_last_out(),

        .b_out(),
        .b_valid_out(),
        .b_last_out(),

        .result(c11),
        .result_valid(c11_valid)
    );

endmodule
