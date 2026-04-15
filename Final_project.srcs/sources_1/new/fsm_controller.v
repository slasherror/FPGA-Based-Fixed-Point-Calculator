`timescale 1ns / 1ps

// ============================================================
// FSM Controller — Structural Arithmetic
// ============================================================
// Converts raw switch input to hundredths using structural
// shift-and-add for *100 and ripple carry adders for addition.
//
// Multiply by 100 = multiply by (64 + 32 + 4):
//   x * 100 = (x << 6) + (x << 5) + (x << 2)
//   Shifts by constants are pure wire routing (no logic).
// ============================================================

module fsm_controller(
    input  wire        clk,
    input  wire        btn_confirm,   // single-cycle pulse
    input  wire        btn_clear,     // single-cycle pulse
    input  wire [11:0] sw_data,       // [11:6]=integer, [5:0]=fractional hundredths
    input  wire [1:0]  sw_op,         // 2-bit operation from switches
    output reg  [11:0] display_int,   // integer part for display
    output reg  [6:0]  display_frac,  // fraction part for display (0-99 hundredths)
    output reg  [3:0]  state_leds     // LED state indicators
);

    // ----- State encoding -----
    localparam S_INPUT_A = 3'd0;
    localparam S_INPUT_B = 3'd1;
    localparam S_SEL_OP  = 3'd2;
    localparam S_RESULT  = 3'd3;

    reg [2:0]  state     = S_INPUT_A;
    reg [11:0] operand_a = 12'd0;     // raw switch value [11:6]=int, [5:0]=frac
    reg [11:0] operand_b = 12'd0;
    reg [1:0]  op_code   = 2'd0;

    // ==========================================================
    //  Convert operand_a to hundredths (structural)
    //  a_hundredths = a_int * 100 + a_frac
    // ==========================================================
    wire [5:0] a_int  = operand_a[11:6];
    wire [5:0] a_frac = operand_a[5:0];

    // a_int * 100  =  (a_int << 6) + (a_int << 5) + (a_int << 2)
    wire [12:0] a_sh6 = {1'b0, a_int, 6'b000000};   // a_int * 64
    wire [12:0] a_sh5 = {2'b00, a_int, 5'b00000};    // a_int * 32
    wire [12:0] a_sh2 = {5'b00000, a_int, 2'b00};    // a_int * 4

    wire [12:0] a_sum1;
    wire        a_cout1;
    ripple_carry_adder #(.N(13)) a_rca1 (
        .a(a_sh6), .b(a_sh5), .cin(1'b0), .sum(a_sum1), .cout(a_cout1)
    );

    wire [12:0] a_mul100;
    wire        a_cout2;
    ripple_carry_adder #(.N(13)) a_rca2 (
        .a(a_sum1), .b(a_sh2), .cin(1'b0), .sum(a_mul100), .cout(a_cout2)
    );

    // a_hundredths = a_mul100 + a_frac
    wire [12:0] a_frac_ext = {7'b0000000, a_frac};
    wire [12:0] a_hundredths;
    wire        a_cout3;
    ripple_carry_adder #(.N(13)) a_rca3 (
        .a(a_mul100), .b(a_frac_ext), .cin(1'b0), .sum(a_hundredths), .cout(a_cout3)
    );

    // ==========================================================
    //  Convert operand_b to hundredths (structural)
    // ==========================================================
    wire [5:0] b_int  = operand_b[11:6];
    wire [5:0] b_frac = operand_b[5:0];

    wire [12:0] b_sh6 = {1'b0, b_int, 6'b000000};
    wire [12:0] b_sh5 = {2'b00, b_int, 5'b00000};
    wire [12:0] b_sh2 = {5'b00000, b_int, 2'b00};

    wire [12:0] b_sum1;
    wire        b_cout1;
    ripple_carry_adder #(.N(13)) b_rca1 (
        .a(b_sh6), .b(b_sh5), .cin(1'b0), .sum(b_sum1), .cout(b_cout1)
    );

    wire [12:0] b_mul100;
    wire        b_cout2;
    ripple_carry_adder #(.N(13)) b_rca2 (
        .a(b_sum1), .b(b_sh2), .cin(1'b0), .sum(b_mul100), .cout(b_cout2)
    );

    wire [12:0] b_frac_ext = {7'b0000000, b_frac};
    wire [12:0] b_hundredths;
    wire        b_cout3;
    ripple_carry_adder #(.N(13)) b_rca3 (
        .a(b_mul100), .b(b_frac_ext), .cin(1'b0), .sum(b_hundredths), .cout(b_cout3)
    );

    // ----- ALU instance (combinational) -----
    wire [11:0] alu_result_int;
    wire [6:0]  alu_result_frac;

    fixed_point_alu alu (
        .operand_a  (a_hundredths),
        .operand_b  (b_hundredths),
        .operation  (op_code),
        .result_int (alu_result_int),
        .result_frac(alu_result_frac)
    );

    // ----- State machine -----
    always @(posedge clk) begin
        if (btn_clear) begin
            state     <= S_INPUT_A;
            operand_a <= 12'd0;
            operand_b <= 12'd0;
            op_code   <= 2'd0;
        end else begin
            case (state)
                S_INPUT_A: begin
                    if (btn_confirm) begin
                        operand_a <= sw_data;
                        state     <= S_INPUT_B;
                    end
                end
                S_INPUT_B: begin
                    if (btn_confirm) begin
                        operand_b <= sw_data;
                        state     <= S_SEL_OP;
                    end
                end
                S_SEL_OP: begin
                    if (btn_confirm) begin
                        op_code <= sw_op;
                        state   <= S_RESULT;
                    end
                end
                S_RESULT: begin
                    // stay here until clear
                end
                default: state <= S_INPUT_A;
            endcase
        end
    end

    // ----- Display multiplexer -----
    always @(*) begin
        case (state)
            S_INPUT_A: begin
                display_int  = {6'b0, sw_data[11:6]};
                display_frac = {1'b0, sw_data[5:0]};
                state_leds   = 4'b0001;
            end
            S_INPUT_B: begin
                display_int  = {6'b0, sw_data[11:6]};
                display_frac = {1'b0, sw_data[5:0]};
                state_leds   = 4'b0010;
            end
            S_SEL_OP: begin
                display_int  = {6'b0, operand_b[11:6]};
                display_frac = {1'b0, operand_b[5:0]};
                state_leds   = 4'b0100;
            end
            S_RESULT: begin
                display_int  = alu_result_int;
                display_frac = alu_result_frac;
                state_leds   = 4'b1000;
            end
            default: begin
                display_int  = 12'd0;
                display_frac = 7'd0;
                state_leds   = 4'b0000;
            end
        endcase
    end

endmodule
