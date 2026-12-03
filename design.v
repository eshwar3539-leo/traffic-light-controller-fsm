
module traffic_light_controller (
    input clk,
    input rst,
    output reg [2:0] state,
    output reg [3:0] lights
);

    localparam NS_GREEN  = 3'b000,
               NS_YELLOW = 3'b001,
               EW_GREEN  = 3'b010,
               EW_YELLOW = 3'b011;

    reg [2:0] next_state;

    // Next-state logic
    always @(*) begin
        case (state)
            NS_GREEN:  next_state = NS_YELLOW;
            NS_YELLOW: next_state = EW_GREEN;
            EW_GREEN:  next_state = EW_YELLOW;
            EW_YELLOW: next_state = NS_GREEN;
            default:   next_state = NS_GREEN;
        endcase
    end

    // State register with asynchronous active-high reset
    always @(posedge clk or posedge rst) begin
        if (rst)
            state <= NS_GREEN;
        else
            state <= next_state;
    end

    // Output logic
    always @(*) begin
        case (state)
            NS_GREEN:  lights = 4'b1000;
            NS_YELLOW: lights = 4'b0100;
            EW_GREEN:  lights = 4'b0010;
            EW_YELLOW: lights = 4'b0001;
            default:   lights = 4'b0000;
        endcase
    end

endmodule
