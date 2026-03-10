module traffic_light_controller (
    input  logic clk,
    input  logic reset,
    input  logic TAORB,
    output logic [1:0] LA,
    output logic [1:0] LB
);

    localparam RED    = 2'b00;
    localparam YELLOW = 2'b01;
    localparam GREEN  = 2'b10;

    typedef enum logic [1:0] {S0, S1, S2, S3} state_t;
    state_t current_state, next_state;
    logic [2:0] timer, next_timer;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            current_state <= S0;
            timer         <= 3'b000;
        end else begin
            current_state <= next_state;
            timer         <= next_timer;
        end
    end

    always_comb begin
        next_state = current_state;
        next_timer = timer;

        case (current_state)
            S0: begin
                if (!TAORB) begin
                    next_state = S1;
                    next_timer = 3'b000;
                end
            end
            S1: begin
                if (timer < 3'd5) begin
                    next_timer = timer + 1'b1;
                end else begin
                    next_state = S2;
                    next_timer = 3'b000;
                end
            end
            S2: begin
                if (TAORB) begin
                    next_state = S3;
                    next_timer = 3'b000;
                end
            end
            S3: begin
                if (timer < 3'd5) begin
                    next_timer = timer + 1'b1;
                end else begin
                    next_state = S0;
                    next_timer = 3'b000;
                end
            end
            default: next_state = S0;
        endcase
    end

    always_comb begin
        LA = RED;
        LB = RED;
        case (current_state)
            S0: begin LA = GREEN;  LB = RED;   end
            S1: begin LA = YELLOW; LB = RED;   end
            S2: begin LA = RED;    LB = GREEN; end
            S3: begin LA = RED;    LB = YELLOW;end
        endcase
    end
endmodule