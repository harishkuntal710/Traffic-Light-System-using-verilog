`timescale 1ns/1ps

module tb_traffic_light_controller;

    reg clk;
    reg rst_n;
    reg enable;

    wire red;
    wire yellow;
    wire green;
    wire [3:0] state_out;

    // Short terminal counts keep simulation quick.
    localparam integer RED_TEST_TICKS    = 4;
    localparam integer YELLOW_TEST_TICKS = 2;
    localparam integer GREEN_TEST_TICKS  = 3;

    localparam [3:0] OFF    = 4'b0001;
    localparam [3:0] RED    = 4'b0010;
    localparam [3:0] YELLOW = 4'b0100;
    localparam [3:0] GREEN  = 4'b1000;

    traffic_light_controller #(
        .RED_TICKS(RED_TEST_TICKS),
        .YELLOW_TICKS(YELLOW_TEST_TICKS),
        .GREEN_TICKS(GREEN_TEST_TICKS)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .enable(enable),
        .red(red),
        .yellow(yellow),
        .green(green),
        .state_out(state_out)
    );

    // 10 ns clock period.
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task check_outputs;
        input expected_red;
        input expected_yellow;
        input expected_green;
        begin
            if ({red, yellow, green} !==
                {expected_red, expected_yellow, expected_green}) begin
                $display("FAIL: outputs RYG=%b%b%b at time %0t",
                         red, yellow, green, $time);
                $fatal(1);
            end
        end
    endtask

    initial begin
        $dumpfile("build/traffic_light.vcd");
        $dumpvars(0, tb_traffic_light_controller);

        rst_n  = 1'b0;
        enable = 1'b0;

        // Check asynchronous reset.
        #2;
        if (state_out !== OFF) $fatal(1, "Reset did not select OFF state");
        check_outputs(1'b0, 1'b0, 1'b0);

        // Release reset and enable the controller.
        @(negedge clk);
        rst_n  = 1'b1;
        enable = 1'b1;

        // OFF -> RED.
        @(posedge clk); #1;
        if (state_out !== RED) $fatal(1, "Expected RED after enabling");
        check_outputs(1'b1, 1'b0, 1'b0);

        // RED -> YELLOW.
        wait (state_out == YELLOW);
        #1;
        check_outputs(1'b0, 1'b1, 1'b0);

        // YELLOW -> GREEN.
        wait (state_out == GREEN);
        #1;
        check_outputs(1'b0, 1'b0, 1'b1);

        // GREEN -> RED.
        wait (state_out == RED);
        #1;
        check_outputs(1'b1, 1'b0, 1'b0);

        // Disable must force OFF and clear the timer.
        @(negedge clk);
        enable = 1'b0;
        @(posedge clk); #1;
        if (state_out !== OFF) $fatal(1, "Disable did not select OFF");
        check_outputs(1'b0, 1'b0, 1'b0);

        // Re-enable must restart at RED.
        @(negedge clk);
        enable = 1'b1;
        @(posedge clk); #1;
        if (state_out !== RED) $fatal(1, "Controller did not restart at RED");

        // Assert reset while running.
        @(negedge clk);
        rst_n = 1'b0;
        #1;
        if (state_out !== OFF) $fatal(1, "Asynchronous reset failed");
        check_outputs(1'b0, 1'b0, 1'b0);

        $display("PASS: all traffic-light controller checks completed.");
        $finish;
    end

    // Guard against a stalled testbench or unexpected FSM behavior.
    initial begin
        #2000;
        $fatal(1, "TIMEOUT: simulation did not complete");
    end

endmodule
