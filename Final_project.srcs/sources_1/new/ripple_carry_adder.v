`timescale 1ns / 1ps

// ============================================================
// Parameterized N-Bit Ripple Carry Adder
// ============================================================
// Built from a chain of 1-bit full_adder instances.
// Supports addition and subtraction (via 2's complement):
//   Addition:    sum = a + b       (cin = 0)
//   Subtraction: sum = a - b       (b_input = ~b, cin = 1)
//   Comparison:  a >= b  when cout = 1 after subtraction
// ============================================================

module ripple_carry_adder #(
    parameter N = 8
)(
    input  wire [N-1:0] a,
    input  wire [N-1:0] b,
    input  wire         cin,
    output wire [N-1:0] sum,
    output wire         cout
);

    wire [N:0] carry;
    assign carry[0] = cin;

    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : fa_chain
            full_adder fa (
                .a   (a[i]),
                .b   (b[i]),
                .cin (carry[i]),
                .sum (sum[i]),
                .cout(carry[i+1])
            );
        end
    endgenerate

    assign cout = carry[N];

endmodule
