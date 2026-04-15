`timescale 1ns / 1ps

// ============================================================
// Display Converter — Structural Digit Extraction
// ============================================================
// Extracts 4 BCD digits from a decimal value for 7-seg display:
//   digit3 = tens of integer
//   digit2 = ones of integer
//   digit1 = tenths of fraction
//   digit0 = hundredths of fraction
//
// Uses restoring_divider instances for all /100 and /10
// operations — no behavioral /, % operators.
// ============================================================

module display_converter(
    input  wire [11:0] int_val,     // integer part (can be > 99)
    input  wire [6:0]  frac_val,    // fractional part (0-99 hundredths)
    output wire [3:0]  digit3,      // tens   of integer (leftmost)
    output wire [3:0]  digit2,      // ones   of integer
    output wire [3:0]  digit1,      // tenths of fraction
    output wire [3:0]  digit0       // hundredths of fraction (rightmost)
);

    // ---------- int_val % 100 (keep bottom 2 decimal digits) ----------
    wire [11:0] int_div100_quot;    // discarded (hundreds and above)
    wire [6:0]  int_mod100;         // 0-99

    restoring_divider #(.DIVIDEND_W(12), .DIVISOR_W(7)) div_int100 (
        .dividend (int_val),
        .divisor  (7'd100),
        .quotient (int_div100_quot),
        .remainder(int_mod100)
    );

    // ---------- int_mod100 / 10  and  int_mod100 % 10 ----------
    wire [6:0] int_tens_quot;       // tens digit (0-9)
    wire [3:0] int_tens_rem;        // ones digit (0-9)

    restoring_divider #(.DIVIDEND_W(7), .DIVISOR_W(4)) div_int10 (
        .dividend (int_mod100),
        .divisor  (4'd10),
        .quotient (int_tens_quot),
        .remainder(int_tens_rem)
    );

    assign digit3 = int_tens_quot[3:0];
    assign digit2 = int_tens_rem;

    // ---------- frac_val / 10  and  frac_val % 10 ----------
    wire [6:0] frac_tens_quot;      // tenths digit (0-9)
    wire [3:0] frac_tens_rem;       // hundredths digit (0-9)

    restoring_divider #(.DIVIDEND_W(7), .DIVISOR_W(4)) div_frac10 (
        .dividend (frac_val),
        .divisor  (4'd10),
        .quotient (frac_tens_quot),
        .remainder(frac_tens_rem)
    );

    assign digit1 = frac_tens_quot[3:0];
    assign digit0 = frac_tens_rem;

endmodule
