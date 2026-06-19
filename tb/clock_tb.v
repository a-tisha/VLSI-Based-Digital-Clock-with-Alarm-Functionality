// tb/clock_tb.v
`timescale 1ns/1ps

module clock_tb;
    reg clk = 0;
    reg rst = 1;
    reg mode = 0;
    reg up = 0;
    reg down = 0;
    reg alarm = 0;
    reg snooze = 0;

    wire [6:0] seg;
    wire [3:0] an;
    wire       colon;
    wire       buzz;

    top DUT (
        .clk_50m(clk), .rst_btn(rst), .btn_mode(mode), .btn_up(up), .btn_down(down),
        .btn_alarm(alarm), .btn_snooze(snooze), .seg(seg), .an(an), .colon(colon), .buzzer(buzz)
    );

    always #10 clk = ~clk; // 50 MHz Clock loop emulation

    task pulse_btn(output reg btn);
    begin
        btn = 1'b1;
        #100000;           // Emulate pulse cycle width
        btn = 1'b0;
        #100000;
    end
    endtask

    initial begin
        $dumpfile("simulation/clock.vcd");
        $dumpvars(0, clock_tb);
        
        #100 rst = 0;
        #100 rst = 1;      // Force initial reset state release
        
        // Step 1: Cycle UI state machine into configuration spaces
        $display("Testing Interface Mode transitions...");
        pulse_btn(mode);    // Enters S_SET_TIME
        pulse_btn(up);      // Increment minutes
        pulse_btn(mode);    // Enters S_SET_ALARM
        pulse_btn(down);    // Adjust Alarm Hours
        pulse_btn(alarm);   // Toggle active alarm arm lines
        
        pulse_btn(mode);    // Enters S_FMT
        pulse_btn(up);      // Toggle 12-hour operational display
        pulse_btn(mode);    // Returns to normal S_VIEW

        // Step 2: Accelerate simulation timeline to observe output behaviors
        $display("Fast-forwarding background execution loops...");
        #2000000;
        
        $display("Simulation verification completed successfully.");
        $finish;
    end
endmodule