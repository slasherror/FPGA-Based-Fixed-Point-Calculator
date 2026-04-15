`timescale 1ns / 1ps

module top_module #(
    parameter DEBOUNCE_LIMIT = 1_000_000   // 10 ms at 100 MHz
)(
    input  wire        clk,        // 100 MHz board clock
    input  wire [13:0] sw,         // sw[11:0]=data, sw[13:12]=operation
    input  wire        btnC,       // Confirm
    input  wire        btnR,       // Clear / Reset
    output wire [6:0]  seg,        // 7-segment cathodes (a-g, active low)
    output wire        dp,         // decimal point      (active low)
    output wire [3:0]  an,         // 7-segment anodes   (active low)
    output wire [3:0]  led         // state indicator LEDs
);

    // ---- Button debouncers ------------------------------------------------
    wire btn_confirm, btn_clear;

    debouncer #(.DEBOUNCE_LIMIT(DEBOUNCE_LIMIT)) db_confirm (
        .clk      (clk),
        .btn_in   (btnC),
        .pulse_out(btn_confirm)
    );

    debouncer #(.DEBOUNCE_LIMIT(DEBOUNCE_LIMIT)) db_clear (
        .clk      (clk),
        .btn_in   (btnR),
        .pulse_out(btn_clear)
    );

    // ---- FSM + ALU --------------------------------------------------------
    wire [11:0] display_int;
    wire [6:0]  display_frac;

    fsm_controller fsm (
        .clk         (clk),
        .btn_confirm (btn_confirm),
        .btn_clear   (btn_clear),
        .sw_data     (sw[11:0]),
        .sw_op       (sw[13:12]),
        .display_int (display_int),
        .display_frac(display_frac),
        .state_leds  (led)
    );

    // ---- Binary -> BCD conversion -----------------------------------------
    wire [3:0] digit3, digit2, digit1, digit0;

    display_converter conv (
        .int_val (display_int),
        .frac_val(display_frac),
        .digit3  (digit3),
        .digit2  (digit2),
        .digit1  (digit1),
        .digit0  (digit0)
    );

    // ---- 7-Segment display driver -----------------------------------------
    seven_seg_controller seg_ctrl (
        .clk   (clk),
        .digit3(digit3),
        .digit2(digit2),
        .digit1(digit1),
        .digit0(digit0),
        .seg   (seg),
        .dp    (dp),
        .an    (an)
    );

endmodule
