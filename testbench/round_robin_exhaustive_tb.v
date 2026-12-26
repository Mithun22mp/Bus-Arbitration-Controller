`timescale 1ns/1ps

module round_robin_exhaustive_tb;

    reg clk, rst;
    reg [3:0] req;
    wire [3:0] grant;
    wire busy;

    integer passed;
    integer start_priority;
    integer mask;
    integer i;

    reg [3:0] expected;

    round_robin_arbiter uut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .grant(grant),
        .busy(busy)
    );

    always #5 clk = ~clk;

    function [3:0] choose_grant;
        input [3:0] requests;
        input integer priority_index;
        integer offset;
        integer candidate;
        begin
            choose_grant = 4'b0000;

            for (offset = 0; offset < 4; offset = offset + 1) begin
                candidate = (priority_index + offset) % 4;

                if (requests[candidate] && choose_grant == 4'b0000)
                    choose_grant = 4'b0001 << candidate;
            end
        end
    endfunction

    task check;
        input [3:0] expected_grant;
        input expected_busy;
        begin
            #1;

            if (grant !== expected_grant ||
                busy !== expected_busy) begin

                $display("FAIL: req=%b grant=%b expected=%b busy=%b expected_busy=%b",
                         req, grant, expected_grant, busy, expected_busy);

                $fatal(1, "Verification failed");
            end

            passed = passed + 1;
        end
    endtask

    task reset_dut;
        begin
            @(negedge clk);
            rst = 1;
            req = 0;

            #1;
            check(4'b0000, 1'b0);

            @(negedge clk);
            rst = 0;
        end
    endtask

    task transfer;
        input [3:0] requests;
        begin
            @(negedge clk);
            req = requests;

            expected = choose_grant(requests, i);

            @(posedge clk);
            check(expected, 1'b1);

            @(negedge clk);
            req = 0;

            @(posedge clk);
            check(4'b0000, 1'b0);
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        req = 0;
        passed = 0;
        i = 0;

        #12;
        check(4'b0000, 1'b0);
        rst = 0;

        for (start_priority = 0;
             start_priority < 4;
             start_priority = start_priority + 1) begin

            for (mask = 1; mask <= 15; mask = mask + 1) begin

                reset_dut;

                // Advance the priority pointer.
                i = 0;

                while (i < start_priority) begin
                    transfer(4'b0001 << i);
                    i = i + 1;
                end

                // Verify the current request combination.
                i = start_priority;
                transfer(mask[3:0]);

                $display("PASS: priority=%0d requests=%b",
                         start_priority, mask[3:0]);
            end
        end

        $display("--------------------------------");
        $display("ROUND-ROBIN EXHAUSTIVE VERIFICATION");
        $display("ALL 60 SCENARIOS PASSED");
        $display("TOTAL CHECKS PASSED: %0d", passed);
        $display("--------------------------------");

        $finish;
    end

endmodule
