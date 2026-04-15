`timescale 1ns / 1ps

module debouncer #(
    parameter DEBOUNCE_LIMIT = 1_000_000  // ~10ms at 100MHz
)(
    input  wire clk,
    input  wire btn_in,
    output reg  pulse_out
);

    reg [19:0] counter    = 0;
    reg        btn_sync_0 = 0;
    reg        btn_sync_1 = 0;
    reg        btn_stable = 0;
    reg        btn_prev   = 0;

    // Double-flop synchronizer
    always @(posedge clk) begin
        btn_sync_0 <= btn_in;
        btn_sync_1 <= btn_sync_0;
    end

    // Debounce counter
    always @(posedge clk) begin
        if (btn_sync_1 != btn_stable) begin
            if (counter >= DEBOUNCE_LIMIT - 1) begin
                btn_stable <= btn_sync_1;
                counter    <= 0;
            end else begin
                counter <= counter + 1;
            end
        end else begin
            counter <= 0;
        end
    end

    // Rising edge detection -> single-cycle pulse
    always @(posedge clk) begin
        btn_prev  <= btn_stable;
        pulse_out <= btn_stable & ~btn_prev;
    end

endmodule
