// rtl/time_core.v
module time_core (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick_1k,
    input  wire       set_mode,               // Freeze normal clock stepping during configuration
    input  wire       inc_min,                // Increment pulses driven by UI configuration FSM
    input  wire       inc_hr,
    output reg  [5:0] sec,
    output reg  [5:0] min,
    output reg  [4:0] hr,                     // Internal 24-hour register (0-23)
    output reg        blink_1hz
);
    reg [9:0] div;
    reg       tick_1hz;

    // Generate 1 Hz timebase enable from 1 kHz tick
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            div      <= 0;
            tick_1hz <= 1'b0;
        end else if (tick_1k) begin
            tick_1hz <= (div == 999);
            div      <= (div == 999) ? 0 : div + 1'b1;
        end
    end

    // Standard 1 Hz blink reference toggle
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            blink_1hz <= 1'b0;
        else if (tick_1hz)
            blink_1hz <= ~blink_1hz;
    end

    wire adv_sec = tick_1hz & ~set_mode;

    // Time Tracking Carry Counters Block
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sec <= 0;
            min <= 0;
            hr  <= 0;
        end else begin
            if (inc_min) min <= (min == 59) ? 0 : min + 1'b1;
            if (inc_hr)  hr  <= (hr == 23)  ? 0 : hr + 1'b1;

            if (adv_sec) begin
                if (sec == 59) begin
                    sec <= 0;
                    if (min == 59) begin
                        min <= 0;
                        hr  <= (hr == 23) ? 0 : hr + 1'b1;
                    end else begin
                        min <= min + 1'b1;
                    end
                end else begin
                    sec <= sec + 1'b1;
                end
            end
        end
    end
endmodule