`timescale 1ns / 1ps

module tb_top_module;

    // ---- DUT signals -------------------------------------------------------
    reg         clk  = 0;
    reg  [13:0] sw   = 0;
    reg         btnC = 0;
    reg         btnR = 0;

    wire [6:0]  seg;
    wire        dp;
    wire [3:0]  an;
    wire [3:0]  led;

    // Instantiate with tiny debounce limit for fast simulation
    top_module #(.DEBOUNCE_LIMIT(5)) uut (
        .clk (clk),
        .sw  (sw),
        .btnC(btnC),
        .btnR(btnR),
        .seg (seg),
        .dp  (dp),
        .an  (an),
        .led (led)
    );

    // ---- 100 MHz clock (10 ns period) --------------------------------------
    always #5 clk = ~clk;

    // ---- Helper task: press a button for enough cycles ---------------------
    task press_confirm;
    begin
        btnC = 1;  #200;
        btnC = 0;  #200;
    end
    endtask

    task press_clear;
    begin
        btnR = 1;  #200;
        btnR = 0;  #200;
    end
    endtask

    // ---- Stimulus ----------------------------------------------------------
    initial begin
        $display("=== Structural Fixed-Point Calculator Testbench ===");
        $display("Arithmetic: full_adder -> ripple_carry_adder");
        $display("            array_multiplier, restoring_divider");
        $display("No behavioral +, -, *, /, %% operators used.");
        $display("Input format: sw[11:6]=integer, sw[5:0]=hundredths");
        $display("Internal: value = integer * 100 + hundredths\n");
        #100;

        // ================================================================
        //  TEST 1 :  Addition   23.50 + 10.25  =  33.75
        // ================================================================
        $display("--- TEST 1: 23.50 + 10.25 (expect 33.75) ---");

        // Operand A = 23.50 -> int=23, frac=50
        sw[11:6] = 6'd23;
        sw[5:0]  = 6'd50;
        #100;
        press_confirm;

        // Operand B = 10.25 -> int=10, frac=25
        sw[11:6] = 6'd10;
        sw[5:0]  = 6'd25;
        #100;
        press_confirm;

        // Operation = Add (00)
        sw[13:12] = 2'b00;
        #100;
        press_confirm;

        // A=2350, B=1025, sum=3375 -> int=33, frac=75
        #500;
        $display("T1 result: int=%0d  frac=%0d  (expect 33, 75)",
                 uut.fsm.display_int, uut.fsm.display_frac);
        $display("T1 digits: %0d%0d.%0d%0d  (expect 33.75)",
                 uut.conv.digit3, uut.conv.digit2,
                 uut.conv.digit1, uut.conv.digit0);

        press_clear;

        // ================================================================
        //  TEST 2 :  Subtraction  30.75 - 15.50  =  15.25
        // ================================================================
        $display("\n--- TEST 2: 30.75 - 15.50 (expect 15.25) ---");

        sw[11:6] = 6'd30;  sw[5:0] = 6'd75 & 6'h3F;
        // NOTE: 75 needs 7 bits (1001011), but sw[5:0] is only 6 bits (max 63)
        // So we can only enter frac up to 63. Use 30.63 instead for this test.
        // Let's use a representable example: 30.50 - 15.25 = 15.25
        sw[11:6] = 6'd30;  sw[5:0] = 6'd50;
        #100;  press_confirm;

        sw[11:6] = 6'd15;  sw[5:0] = 6'd25;
        #100;  press_confirm;

        sw[13:12] = 2'b01;   // Sub
        #100;  press_confirm;

        // A=3050, B=1525, diff=1525 -> int=15, frac=25
        #500;
        $display("T2 result: int=%0d  frac=%0d  (expect 15, 25)",
                 uut.fsm.display_int, uut.fsm.display_frac);
        $display("T2 digits: %0d%0d.%0d%0d  (expect 15.25)",
                 uut.conv.digit3, uut.conv.digit2,
                 uut.conv.digit1, uut.conv.digit0);

        press_clear;

        // ================================================================
        //  TEST 3 :  Multiplication  11.04 x 3.10  =  34.22
        // ================================================================
        $display("\n--- TEST 3: 11.04 x 3.10 (expect 34.22) ---");

        sw[11:6] = 6'd11;  sw[5:0] = 6'd4;    // 11.04
        #100;  press_confirm;

        sw[11:6] = 6'd3;   sw[5:0] = 6'd10;   // 3.10
        #100;  press_confirm;

        sw[13:12] = 2'b10;   // Mul
        #100;  press_confirm;

        // A=1104, B=310, product=342240, /100=3422 -> int=34, frac=22
        #500;
        $display("T3 result: int=%0d  frac=%0d  (expect 34, 22)",
                 uut.fsm.display_int, uut.fsm.display_frac);
        $display("T3 digits: %0d%0d.%0d%0d  (expect 34.22)",
                 uut.conv.digit3, uut.conv.digit2,
                 uut.conv.digit1, uut.conv.digit0);

        press_clear;

        // ================================================================
        //  TEST 4 :  Multiplication  5.50 x 3.25  =  17.87
        // ================================================================
        $display("\n--- TEST 4: 5.50 x 3.25 (expect 17.87) ---");

        sw[11:6] = 6'd5;   sw[5:0] = 6'd50;   // 5.50
        #100;  press_confirm;

        sw[11:6] = 6'd3;   sw[5:0] = 6'd25;   // 3.25
        #100;  press_confirm;

        sw[13:12] = 2'b10;   // Mul
        #100;  press_confirm;

        // A=550, B=325, product=178750, /100=1787 -> int=17, frac=87
        #500;
        $display("T4 result: int=%0d  frac=%0d  (expect 17, 87)",
                 uut.fsm.display_int, uut.fsm.display_frac);
        $display("T4 digits: %0d%0d.%0d%0d  (expect 17.87)",
                 uut.conv.digit3, uut.conv.digit2,
                 uut.conv.digit1, uut.conv.digit0);

        press_clear;

        // ================================================================
        //  TEST 5 :  Subtraction underflow  5.10 - 10.20  =  0.00
        // ================================================================
        $display("\n--- TEST 5: 5.10 - 10.20 underflow (expect 00.00) ---");

        sw[11:6] = 6'd5;   sw[5:0] = 6'd10;   // 5.10
        #100;  press_confirm;

        sw[11:6] = 6'd10;  sw[5:0] = 6'd20;   // 10.20
        #100;  press_confirm;

        sw[13:12] = 2'b01;   // Sub
        #100;  press_confirm;

        #500;
        $display("T5 result: int=%0d  frac=%0d  (expect 0, 0)",
                 uut.fsm.display_int, uut.fsm.display_frac);
        $display("T5 digits: %0d%0d.%0d%0d  (expect 00.00)",
                 uut.conv.digit3, uut.conv.digit2,
                 uut.conv.digit1, uut.conv.digit0);

        press_clear;

        // ================================================================
        //  TEST 6 :  Addition  63.63 + 63.63  =  127.26 -> display 27.26
        // ================================================================
        $display("\n--- TEST 6: 63.63 + 63.63 overflow (expect 27.26 on display) ---");

        sw[11:6] = 6'd63;  sw[5:0] = 6'd63;   // 63.63 (max input)
        #100;  press_confirm;

        sw[11:6] = 6'd63;  sw[5:0] = 6'd63;   // 63.63
        #100;  press_confirm;

        sw[13:12] = 2'b00;   // Add
        #100;  press_confirm;

        // A=6363, B=6363, sum=12726 -> int=127, frac=26
        // display: 127%100=27, so 27.26
        #500;
        $display("T6 result: int=%0d  frac=%0d  (expect 127, 26)",
                 uut.fsm.display_int, uut.fsm.display_frac);
        $display("T6 digits: %0d%0d.%0d%0d  (expect 27.26 after mod 100)",
                 uut.conv.digit3, uut.conv.digit2,
                 uut.conv.digit1, uut.conv.digit0);

        press_clear;

        #500;
        $display("\n=== ALL TESTS COMPLETE ===");
        $finish;
    end

    // ---- Optional: VCD dump for waveform -----------------------------------
    initial begin
        $dumpfile("tb_top_module.vcd");
        $dumpvars(0, tb_top_module);
    end

endmodule
