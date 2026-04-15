`timescale 1ns / 1ps

// ============================================================
// Parameterized M x N Array Multiplier
// ============================================================
// Structural implementation using:
//   - AND gates for partial product generation
//   - Ripple Carry Adders for partial product accumulation
//
// product = a[M-1:0] * b[N-1:0]   (result is M+N bits)
//
// Architecture:
//   Row i: partial_product[i] = (a & b[i]) shifted left by i
//   Each row's shifted partial product is added to a running
//   accumulator using an (M+N)-bit ripple carry adder.
// ============================================================

module array_multiplier #(
    parameter M = 13,    // width of operand a
    parameter N = 13     // width of operand b
)(
    input  wire [M-1:0]     a,
    input  wire [N-1:0]     b,
    output wire [M+N-1:0]   product
);

    // Accumulator: running sum after adding each row's partial product
    // acc[0] = 0, acc[N] = final product
    wire [M+N-1:0] acc [0:N];
    assign acc[0] = {(M+N){1'b0}};

    genvar i, j;
    generate
        for (i = 0; i < N; i = i + 1) begin : row
            // --- AND gate array: partial product for row i ---
            wire [M-1:0] pp;
            for (j = 0; j < M; j = j + 1) begin : pg
                assign pp[j] = a[j] & b[i];
            end

            // --- Shift partial product left by i positions ---
            // (Constant shift = pure wire routing, no logic used)
            wire [M+N-1:0] pp_shifted;
            assign pp_shifted = {{N{1'b0}}, pp} << i;

            // --- Add to running accumulator ---
            wire rca_cout;
            ripple_carry_adder #(.N(M+N)) rca (
                .a   (acc[i]),
                .b   (pp_shifted),
                .cin (1'b0),
                .sum (acc[i+1]),
                .cout(rca_cout)
            );
        end
    endgenerate

    assign product = acc[N];

endmodule
