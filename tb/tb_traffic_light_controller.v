
`timescale 1ns/1ps

module tb_traffic_light_controller;

    reg clk;
    reg rst_n;
    reg enable;

    wire red;
    wire yellow;
    wire green;
    wire [3:0] state_out;

    localparam [3:0] OFF    = 4'b0001;
    localparam [3:0] RED    = 4'b0010;
    localparam [3:0] YELLOW = 4'b0100;
    localparam [3:0] GREEN  = 4'b1000;

    // Short timer values for faster simulation
    traffic_light_controller #(
        .RED_TICKS(2),
        .YELLOW_TICKS(1),
        .GREEN_TICKS(3)
    ) DUT (
        .clk(clk),
        .rst_n(rst_n),
        .enable(enable),
        .red(red),
        .yellow(yellow),
        .green(green),
        .state_out(state_out)
    );

    // 10 ns clock period
    initial clk = 0;
    always #5 clk = ~clk;

    // Check state and output signals
    task check_state;
        input [3:0] expected_state;
        input expected_red;
        input expected_yellow;
        input expected_green;

        begin
            if (state_out !== expected_state ||
                red !== expected_red ||
                yellow !== expected_yellow ||
                green !== expected_green) begin

                $display("FAIL: State=%b R=%b Y=%b G=%b",
                         state_out, red, yellow, green);
                $fatal(1, "Test failed");
            end
        end
    endtask

    initial begin
        $dumpfile("build/traffic_light.vcd");
        $dumpvars(0, tb_traffic_light_controller);

        // Initial reset
        rst_n = 0;
        enable = 0;
        #2;

        check_state(OFF, 0, 0, 0);

        // Release reset and enable controller
        rst_n = 1;
        enable = 1;

        // OFF -> RED
        @(posedge clk);
        #1;
        check_state(RED, 1, 0, 0);
        $display("PASS: OFF -> RED");

        // RED -> YELLOW
        wait (state_out == YELLOW);
        #1;
        check_state(YELLOW, 0, 1, 0);
        $display("PASS: RED -> YELLOW");

        // YELLOW -> GREEN
        wait (state_out == GREEN);
        #1;
        check_state(GREEN, 0, 0, 1);
        $display("PASS: YELLOW -> GREEN");

        // GREEN -> RED
        wait (state_out == RED);
        #1;
        check_state(RED, 1, 0, 0);
        $display("PASS: GREEN -> RED");

        // Disable controller
        @(negedge clk);
        enable = 0;

        @(posedge clk);
        #1;
        check_state(OFF, 0, 0, 0);
        $display("PASS: Disable -> OFF");

        // Restart controller
        @(negedge clk);
        enable = 1;

        @(posedge clk);
        #1;
        check_state(RED, 1, 0, 0);
        $display("PASS: Restart -> RED");

        // Asynchronous reset while running
        @(negedge clk);
        rst_n = 0;
        #1;
        check_state(OFF, 0, 0, 0);
        $display("PASS: Asynchronous reset -> OFF");

        $display("--------------------------------");
        $display("PASS: All testbench checks passed.");
        $display("--------------------------------");

        $finish;
    end

    // Prevent an infinite simulation
    initial begin
        #2000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
