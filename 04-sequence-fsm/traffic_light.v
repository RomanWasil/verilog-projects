module traffic_light #(
    parameter G_TICKS = 4,
    parameter Y_TICKS = 2,
    parameter R_TICKS = 3
)(
    input  clk,
    input  rst,
    output green,
    output yellow,
    output red
);
    localparam GREEN = 2'd0, YELLOW = 2'd1, RED = 2'd2;
    reg [1:0] state, next_state;
    reg [7:0] count;
    reg [7:0] limit;

    always @(*) begin
        case (state)
            GREEN:   limit = G_TICKS;
            YELLOW:  limit = Y_TICKS;
            RED:     limit = R_TICKS;
            default: limit = G_TICKS;
        endcase
    end

    wire time_up = (count == limit - 1);

    always @(posedge clk) begin
        if (rst || time_up) count <= 0;
        else                count <= count + 1;
    end

    // Block 1: state register
    always @(posedge clk) begin
        if (rst) state <= GREEN;
        else     state <= next_state;
    end

    // Block 2: next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            GREEN:   if (time_up) next_state = YELLOW;
            YELLOW:  if (time_up) next_state = RED;
            RED:     if (time_up) next_state = GREEN;
            default: next_state = GREEN;
        endcase
    end

    // Block 3: output logic
    assign green  = (state == GREEN);
    assign yellow = (state == YELLOW);
    assign red    = (state == RED);
endmodule
