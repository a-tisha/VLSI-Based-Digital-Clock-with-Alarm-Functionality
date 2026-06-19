// rtl/top.v
module top (
    input  wire       clk_50m,
    input  wire       rst_btn,
    input  wire       btn_mode,
    input  wire       btn_up,
    input  wire       btn_down,
    input  wire       btn_alarm,
    input  wire       btn_snooze,
    output wire [6:0] seg,
    output wire [3:0] an,
    output wire       colon,
    output wire       buzzer
);
    wire rst_n = ~rst_btn;
    wire tick_1k;

    clk_en #(.CLK_HZ(50_000_000), .TICK_HZ(1000)) U_TICK (.clk(clk_50m), .rst_n(rst_n), .tick(tick_1k));

    wire p_mode, p_up, p_down, p_alarm, p_snooze;
    debounce_sync U_DB0 (.clk(clk_50m), .rst_n(rst_n), .tick_1k(tick_1k), .async_in(btn_mode),   .pulse(p_mode),   .level());
    debounce_sync U_DB1 (.clk(clk_50m), .rst_n(rst_n), .tick_1k(tick_1k), .async_in(btn_up),     .pulse(p_up),     .level());
    debounce_sync U_DB2 (.clk(clk_50m), .rst_n(rst_n), .tick_1k(tick_1k), .async_in(btn_down),   .pulse(p_down),   .level());
    debounce_sync U_DB3 (.clk(clk_50m), .rst_n(rst_n), .tick_1k(tick_1k), .async_in(btn_alarm),  .pulse(p_alarm),  .level());
    debounce_sync U_DB4 (.clk(clk_50m), .rst_n(rst_n), .tick_1k(tick_1k), .async_in(btn_snooze), .pulse(p_snooze), .level());

    wire set_mode, edit_hr, edit_min, mode_12h, inc_hr, inc_min, alm_en, stop_ring, snooze_out;
    ui_fsm U_UI (
        .clk(clk_50m), .rst_n(rst_n), .mode_pulse(p_mode), .up_pulse(p_up), .down_pulse(p_down), .alarm_toggle(p_alarm), .snooze_pulse(p_snooze),
        .set_mode(set_mode), .edit_hr(edit_hr), .edit_min(edit_min), .mode_12h(mode_12h), .inc_hr(inc_hr), .inc_min(inc_min),
        .alm_en_latched(alm_en), .stop_ring(stop_ring), .snooze_out(snooze_out)
    );

    reg [4:0] alm_hr;
    reg [5:0] alm_min;
    wire      ui_inc_alm_hr  = (U_UI.state == 2'b10) && p_down;
    wire      ui_inc_alm_min = (U_UI.state == 2'b10) && p_up;

    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            alm_hr  <= 5'd7;
            alm_min <= 6'd0;
        end else begin
            if (ui_inc_alm_hr)  alm_hr  <= (alm_hr == 23)  ? 0 : alm_hr + 1'b1;
            if (ui_inc_alm_min) alm_min <= (alm_min == 59) ? 0 : alm_min + 1'b1;
        end
    end

    wire [5:0] sec, min; wire [4:0] hr; wire blink;
    wire core_inc_hr  = (U_UI.state == 2'b01) && inc_hr;
    wire core_inc_min = (U_UI.state == 2'b01) && inc_min;

    time_core U_TIME (
        .clk(clk_50m), .rst_n(rst_n), .tick_1k(tick_1k), .set_mode(set_mode), .inc_min(core_inc_min), .inc_hr(core_inc_hr),
        .sec(sec), .min(min), .hr(hr), .blink_1hz(blink)
    );

    wire ring_active;
    alarm_fsm U_ALM (
        .clk(clk_50m), .rst_n(rst_n), .tick_1k(tick_1k), .hr(hr), .min(min), .sec(sec), .alm_hr(alm_hr), .alm_min(alm_min),
        .en_level(alm_en), .snooze_pulse(snooze_out), .stop_pulse(stop_ring), .ring_active(ring_active)
    );

    buzzer U_BUZZ (.clk(clk_50m), .rst_n(rst_n), .tick_1k(tick_1k), .enable(ring_active), .buzz_out(buzzer));

    wire display_edit_hr  = (U_UI.state == 2'b01 || U_UI.state == 2'b10) && edit_hr;
    wire display_edit_min = (U_UI.state == 2'b01 || U_UI.state == 2'b10) && edit_min;

    seg_mux U_DISP (
        .clk(clk_50m), .rst_n(rst_n), .tick_1k(tick_1k), .hr(hr), .min(min), .edit_hr(display_edit_hr), .edit_min(display_edit_min),
        .blink(blink), .mode_12h(mode_12h), .seg(seg), .an(an), .colon(colon)
    );
endmodule