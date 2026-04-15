`timescale 1ns / 1ps

module seven_seg_controller(
    input  wire       clk,
    input  wire [3:0] digit3,   // leftmost  – tens of integer
    input  wire [3:0] digit2,   // ones of integer (decimal point here)
    input  wire [3:0] digit1,   // tenths
    input  wire [3:0] digit0,   // rightmost – hundredths
    output reg  [6:0] seg,      // cathodes a-g (active low)
    output reg        dp,       // decimal point   (active low)
    output reg  [3:0] an        // anodes          (active low)
);

    // ---- Refresh counter --------------------------------------------------
    // 100 MHz / 2^17 ≈ 763 Hz per digit  →  ~190 Hz per full sweep (flicker-free)
    reg [16:0] refresh_cnt = 0;
    always @(posedge clk)
        refresh_cnt <= refresh_cnt + 1;

    wire [1:0] sel = refresh_cnt[16:15];

    // ---- Digit / anode / DP selector --------------------------------------
    reg [3:0] cur_digit;

    always @(*) begin
        case (sel)
            2'b00: begin  an = 4'b1110; cur_digit = digit0; dp = 1'b1; end  // rightmost
            2'b01: begin  an = 4'b1101; cur_digit = digit1; dp = 1'b1; end
            2'b10: begin  an = 4'b1011; cur_digit = digit2; dp = 1'b0; end  // DP ON
            2'b11: begin  an = 4'b0111; cur_digit = digit3; dp = 1'b1; end  // leftmost
            default: begin an = 4'b1111; cur_digit = 4'd0;  dp = 1'b1; end
        endcase
    end

    // ---- BCD → 7-segment decoder (active low) -----------------------------
    //  seg[6:0] = { a, b, c, d, e, f, g }
    always @(*) begin
        case (cur_digit)
            4'd0: seg = 7'b000_0001;
            4'd1: seg = 7'b100_1111;
            4'd2: seg = 7'b001_0010;
            4'd3: seg = 7'b000_0110;
            4'd4: seg = 7'b100_1100;
            4'd5: seg = 7'b010_0100;
            4'd6: seg = 7'b010_0000;
            4'd7: seg = 7'b000_1111;
            4'd8: seg = 7'b000_0000;
            4'd9: seg = 7'b000_0100;
            default: seg = 7'b111_1111;   // blank
        endcase
    end

endmodule
