// rtl/alarm_fsm.v
module alarm_fsm (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick_1k,
    input  wire [4:0] hr,
    input  wire [5:0] min,
    input  wire [5:0] sec,
    input  wire [4:0] alm_hr,
    input  wire [5:0] alm_min,
    input  wire       en_level,               // High when alarm tracking switch is enabled
    input  wire       snooze_pulse,
    input  wire       stop_pulse,             // Stop ring session completely
    output reg        ring_active
);
    reg [4:0]  sh;
    reg [5:0]  sm;
    reg [15:0] ring_sec;
    reg        in_ring;
    reg        snoozed;

    reg [9:0] div;
    wire      tick_1hz = (tick_1k && (div == 999));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) div <= 0;
        else if (tick_1k) div <= (div == 999) ? 0 : div + 1'b1;
    end

    // Alarm Processing State Logic Block
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sh          <= 0;
            sm          <= 0;
            in_ring     <= 1'b0;
            ring_sec    <= 0;
            ring_active <= 1'b0;
            snoozed     <= 1'b0;
        end else begin
            // Track static baseline adjustments
            if (!snoozed) begin
                sh <= alm_hr;
                sm <= alm_min;
            end

            if (snooze_pulse && in_ring) begin
                if (sm >= 55) begin
                    sm <= sm + 5 - 60;
                    sh <= (sh == 23) ? 0 : sh + 1'b1;
                end else begin
                    sm <= sm + 5;
                end
                in_ring     <= 1'b0;
                ring_active <= 1'b0;
                ring_sec    <= 0;
                snoozed     <= 1'b1;
            end

            if (stop_pulse || !en_level) begin
                in_ring     <= 1'b0;
                ring_active <= 1'b0;
                ring_sec    <= 0;
                snoozed     <= 1'b0;
            end

            // Time comparator activation trigger
            if (en_level && !in_ring && (hr == sh) && (min == sm) && (sec == 0)) begin
                in_ring     <= 1'b1;
                ring_active <= 1'b1;
                ring_sec    <= 60;            // 60-second operational window
            end

            // Auto cutoff countdown tracking loop
            if (in_ring && tick_1hz) begin
                if (ring_sec == 0) begin
                    in_ring     <= 1'b0;
                    ring_active <= 1'b0;
                end else begin
                    ring_sec <= ring_sec - 1'b1;
                end
            end
        end
    end
endmodule