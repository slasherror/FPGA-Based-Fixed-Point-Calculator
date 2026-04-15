`timescale 1ns / 1ps

// ============================================================
// Fixed-Point ALU — Fully Structural Implementation
// ============================================================
// Operations: 00 = Add, 01 = Subtract, 10 = Multiply
//
// Inputs are 13-bit values in hundredths (integer*100 + frac).
// All arithmetic uses structural modules:
//   - ripple_carry_adder  for addition / subtraction
//   - array_multiplier    for multiplication
//   - restoring_divider   for /100 and %100 conversions
// No behavioral +, -, *, /, % operators are used.
// ============================================================

module fixed_point_alu(
    input  wire [12:0] operand_a,    // value in hundredths
    input  wire [12:0] operand_b,    // value in hundredths
    input  wire [1:0]  operation,    // 00=Add, 01=Sub, 10=Mul
    output reg  [11:0] result_int,   // integer part of result
    output reg  [6:0]  result_frac   // fractional part (0-99 hundredths)
);

    // ==========================================================
    //  ADDITION  (14-bit ripple carry adder)
    // ==========================================================
    wire [13:0] add_a, add_b, sum;
    wire        sum_cout;

    assign add_a = {1'b0, operand_a};
    assign add_b = {1'b0, operand_b};

    ripple_carry_adder #(.N(14)) add_rca (
        .a   (add_a),
        .b   (add_b),
        .cin (1'b0),
        .sum (sum),
        .cout(sum_cout)
    );

    // sum / 100  ->  sum_quot (integer in hundredths-of-hundreds)
    // sum % 100  ->  sum_rem  (fractional hundredths)
    wire [13:0] sum_quot;
    wire [6:0]  sum_rem;

    restoring_divider #(.DIVIDEND_W(14), .DIVISOR_W(7)) sum_div100 (
        .dividend (sum),
        .divisor  (7'd100),
        .quotient (sum_quot),
        .remainder(sum_rem)
    );

    // ==========================================================
    //  SUBTRACTION  (13-bit ripple carry adder, 2's complement)
    // ==========================================================
    wire [12:0] b_inv;
    wire [12:0] diff;
    wire        diff_cout;     // 1 = a >= b (no borrow)

    assign b_inv = ~operand_b;

    ripple_carry_adder #(.N(13)) sub_rca (
        .a   (operand_a),
        .b   (b_inv),
        .cin (1'b1),           // +1 for 2's complement
        .sum (diff),
        .cout(diff_cout)
    );

    wire a_ge_b = diff_cout;

    // diff / 100  and  diff % 100
    wire [12:0] diff_quot;
    wire [6:0]  diff_rem;

    restoring_divider #(.DIVIDEND_W(13), .DIVISOR_W(7)) diff_div100 (
        .dividend (diff),
        .divisor  (7'd100),
        .quotient (diff_quot),
        .remainder(diff_rem)
    );

    // ==========================================================
    //  MULTIPLICATION  (13x13 array multiplier)
    // ==========================================================
    wire [25:0] product;

    array_multiplier #(.M(13), .N(13)) mul (
        .a      (operand_a),
        .b      (operand_b),
        .product(product)
    );

    // First division: product / 100  ->  result in hundredths
    wire [25:0] mul_quot1;
    wire [6:0]  mul_rem1;

    restoring_divider #(.DIVIDEND_W(26), .DIVISOR_W(7)) mul_div100_1 (
        .dividend (product),
        .divisor  (7'd100),
        .quotient (mul_quot1),
        .remainder(mul_rem1)
    );

    // Second division: mul_quot1 / 100  ->  integer and fraction
    // Max mul_quot1 = 404877 (fits in 19 bits)
    wire [18:0] mul_result;
    assign mul_result = mul_quot1[18:0];

    wire [18:0] mul_quot2;
    wire [6:0]  mul_rem2;

    restoring_divider #(.DIVIDEND_W(19), .DIVISOR_W(7)) mul_div100_2 (
        .dividend (mul_result),
        .divisor  (7'd100),
        .quotient (mul_quot2),
        .remainder(mul_rem2)
    );

    // ==========================================================
    //  OUTPUT MUX  (select result based on operation)
    // ==========================================================
    always @(*) begin
        case (operation)
            2'b00: begin   // Addition
                result_int  = sum_quot[11:0];
                result_frac = sum_rem;
            end
            2'b01: begin   // Subtraction
                if (a_ge_b) begin
                    result_int  = diff_quot[11:0];
                    result_frac = diff_rem;
                end else begin
                    result_int  = 12'd0;
                    result_frac = 7'd0;
                end
            end
            2'b10: begin   // Multiplication
                result_int  = mul_quot2[11:0];
                result_frac = mul_rem2;
            end
            default: begin
                result_int  = 12'd0;
                result_frac = 7'd0;
            end
        endcase
    end

endmodule
