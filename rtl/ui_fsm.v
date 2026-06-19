// rtl/ui_fsm.v
module ui_fsm (
    input  wire clk,
    input  wire rst_n,
    input  wire mode_pulse,
    input  wire up_pulse,
    input  wire down_pulse,
    input  wire alarm_toggle,
    input  wire snooze_pulse,
    output reg  set_mode,
    output reg  edit_hr,
    output reg  edit_min,
    output reg  mode_12h,
    output reg  inc_hr,
    output reg  inc_min,
    output reg  alm_en_latched,
    output reg  stop_ring,
    output reg  snooze_out
);
    localparam S_VIEW      = 2'b00;
    localparam S_SET_TIME  = 2'b01;
    localparam S_SET_ALARM = 2'b10;
    localparam S_FMT       = 2'b11;

    reg [1:0] state, next_state;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state          <= S_VIEW;
            alm_en_latched <= 1'b0;
            mode_12h       <= 1'b0;
        end else begin
            state <= next_state;
            if (alarm_toggle) alm_en_latched <= ~alm_en_latched;
            if ((state == S_FMT) && (up_pulse || down_pulse)) mode_12h <= ~mode_12h;
        end
    end

    always @(*) begin
        next_state = state;
        case (state)
            S_VIEW:      if (mode_pulse) next_state = S_SET_TIME;
            S_SET_TIME:  if (mode_pulse) next_state = S_SET_ALARM;
            S_SET_ALARM: if (mode_pulse) next_state = S_FMT;
            S_FMT:       if (mode_pulse) next_state = S_VIEW;
        endcase
    end

    always @(*) begin
        set_mode   = (state != S_VIEW);
        edit_hr    = (state == S_SET_TIME) || (state == S_SET_ALARM);
        edit_min   = (state == S_SET_TIME) || (state == S_SET_ALARM);
        inc_hr     = (state == S_SET_TIME) && down_pulse;
        inc_min    = (state == S_SET_TIME) && up_pulse;
        stop_ring  = (state == S_VIEW) && down_pulse; 
        snooze_out = snooze_pulse;
    end
endmodule