`timescale 1ns / 1ps

// ============================================================
// Parameterized Combinational Restoring Divider
// ============================================================
// Computes:  quotient  = dividend / divisor
//            remainder = dividend % divisor
//
// Uses the restoring division algorithm implemented as a
// cascade of DIVIDEND_W stages. Each stage:
//   1. Shifts the partial remainder left, brings in next
//      dividend bit (MSB first)
//   2. Trial-subtracts the divisor using a ripple carry adder
//      (2's complement: pr_shifted + ~divisor + 1)
//   3. If carry_out = 1 (no borrow): pr >= divisor
//        -> quotient bit = 1, keep subtraction result
//   4. If carry_out = 0 (borrow): pr < divisor
//        -> quotient bit = 0, restore original (MUX)
//
// All arithmetic is structural (ripple carry adders).
// ============================================================

module restoring_divider #(
    parameter DIVIDEND_W = 14,
    parameter DIVISOR_W  = 7
)(
    input  wire [DIVIDEND_W-1:0] dividend,
    input  wire [DIVISOR_W-1:0]  divisor,
    output wire [DIVIDEND_W-1:0] quotient,
    output wire [DIVISOR_W-1:0]  remainder
);

    // Partial remainder after each stage (DIVISOR_W+1 bits)
    // pr[0] = 0 (initial), pr[DIVIDEND_W] = final remainder
    wire [DIVISOR_W:0] pr [0:DIVIDEND_W];
    assign pr[0] = {(DIVISOR_W+1){1'b0}};

    genvar k;
    generate
        for (k = 0; k < DIVIDEND_W; k = k + 1) begin : stage
            // --- Shift left and bring in next dividend bit (MSB first) ---
            wire [DIVISOR_W:0] pr_shifted;
            assign pr_shifted = {pr[k][DIVISOR_W-1:0], dividend[DIVIDEND_W-1-k]};

            // --- Trial subtraction using 2's complement ---
            // pr_shifted - divisor  =  pr_shifted + (~divisor_ext) + 1
            wire [DIVISOR_W:0] div_inv;
            assign div_inv = ~{1'b0, divisor};

            wire [DIVISOR_W:0] sub_result;
            wire               sub_cout;

            ripple_carry_adder #(.N(DIVISOR_W+1)) trial_sub (
                .a   (pr_shifted),
                .b   (div_inv),
                .cin (1'b1),          // +1 completes 2's complement
                .sum (sub_result),
                .cout(sub_cout)
            );

            // --- Quotient bit: 1 if no borrow (sub_cout = 1) ---
            assign quotient[DIVIDEND_W-1-k] = sub_cout;

            // --- MUX: keep result or restore original ---
            assign pr[k+1] = sub_cout ? sub_result : pr_shifted;
        end
    endgenerate

    assign remainder = pr[DIVIDEND_W][DIVISOR_W-1:0];

endmodule
