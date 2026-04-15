`timescale 1ns / 1ps

// ============================================================
// 1-Bit Full Adder — Gate-Level Structural Implementation
// ============================================================
// sum  = a XOR b XOR cin
// cout = (a AND b) OR ((a XOR b) AND cin)
// ============================================================

module full_adder(
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);

    wire a_xor_b;

    assign a_xor_b = a ^ b;           // XOR gate
    assign sum     = a_xor_b ^ cin;   // XOR gate
    assign cout    = (a & b) | (a_xor_b & cin);  // AND + AND + OR

endmodule
