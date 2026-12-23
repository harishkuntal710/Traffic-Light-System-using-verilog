
`timescale 1ns/1ps

module traffic_light_controller #(
    parameter integer RED_TICKS    = 50,
    parameter integer YELLOW_TICKS = 10,
    parameter integer GREEN_TICKS  = 30
)(
    input  wire clk,
    input  wire rst_n,
    input  wire enable,

    output reg red,
    output reg yellow,
    output reg green,
    output reg [3:0] state_out
);

    localparam [3:0] OFF    = 4'b0001;
    localparam [3:0] RED    = 4'b0010;
    localparam [3:0] YELLOW = 4'b0100;
    localparam [3:0] GREEN  = 4'b1000;

    reg [3:0] state;
    reg [31:0] timer_count;

    // State and timer registers
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= OFF;
            timer_count <= 0;
        end
        else if (!enable) begin
            state       <= OFF;
            timer_count <= 0;
        end
        else begin
            case (state)
                OFF: begin
                    state       <= RED;
                    timer_count <= 0;
                end

                RED: begin
                    if (timer_count >= RED_TICKS) begin
                        state       <= YELLOW;
                        timer_count <= 0;
                    end
                    else
                        timer_count <= timer_count + 1;
                end

                YELLOW: begin
                    if (timer_count >= YELLOW_TICKS) begin
                        state       <= GREEN;
                        timer_count <= 0;
                    end
                    else
                        timer_count <= timer_count + 1;
                end

                GREEN: begin
                    if (timer_count >= GREEN_TICKS) begin
                        state       <= RED;
                        timer_count <= 0;
                    end
                    else
                        timer_count <= timer_count + 1;
                end

                default: begin
                    state       <= OFF;
                    timer_count <= 0;
                end
            endcase
        end
    end

    // Moore output logic
    always @(*) begin
        red       = 1'b0;
        yellow    = 1'b0;
        green     = 1'b0;
        state_out = state;

        case (state)
            RED:    red    = 1'b1;
            YELLOW: yellow = 1'b1;
            GREEN:  green  = 1'b1;
            default: begin
                red    = 1'b0;
                yellow = 1'b0;
                green  = 1'b0;
            end
        endcase
    end

endmodule
