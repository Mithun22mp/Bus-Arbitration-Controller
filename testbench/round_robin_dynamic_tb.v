`timescale 1ns/1ps

module round_robin_dynamic_tb;

    reg clk;
    reg rst;
    reg [3:0] req;

    wire [3:0] grant;
    wire busy;

    integer passed;

    round_robin_arbiter uut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .grant(grant),
        .busy(busy)
    );

    always #5 clk = ~clk;

    task check;
        input [3:0] expected_grant;
        input expected_busy;

        begin
            #1;

            if (grant !== expected_grant ||
                busy !== expected_busy) begin

                $display("FAIL: req=%b grant=%b expected=%b busy=%b expected_busy=%b",
                         req, grant, expected_grant, busy, expected_busy);

                $fatal(1, "Dynamic verification failed");
            end

            passed = passed + 1;

            $display("PASS %0d: req=%b grant=%b busy=%b",
                     passed, req, grant, busy);
        end
    endtask

    task clock_check;
        input [3:0] expected_grant;
        input expected_busy;

        begin
            @(posedge clk);
            check(expected_grant, expected_busy);
        end
    endtask

    initial begin

        $dumpfile("simulation/round_robin_dynamic.vcd");
        $dumpvars(0, round_robin_dynamic_tb);

        clk = 0;
        rst = 1;
        req = 0;
        passed = 0;

        // 1. Reset.
        #2;
        check(4'b0000, 1'b0);

        @(negedge clk);
        rst = 0;

        // 2. No requests.
        clock_check(4'b0000, 1'b0);

        // 3. Device 0 requests the bus.
        @(negedge clk);
        req = 4'b0001;
        clock_check(4'b0001, 1'b1);

        // 4. Other devices request while Device 0 owns the bus.
        @(negedge clk);
        req = 4'b1111;
        clock_check(4'b0001, 1'b1);

        // 5. Device 0 releases the bus.
        @(negedge clk);
        req = 4'b1110;
        clock_check(4'b0000, 1'b0);

        // 6. Device 1 receives the bus.
        clock_check(4'b0010, 1'b1);

        // 7. Device 1 releases while Devices 2 and 3 remain.
        @(negedge clk);
        req = 4'b1100;
        clock_check(4'b0000, 1'b0);

        // 8. Device 2 receives the bus.
        clock_check(4'b0100, 1'b1);

        // 9. Device 0 arrives while Device 2 owns the bus.
        @(negedge clk);
        req = 4'b1101;
        clock_check(4'b0100, 1'b1);

        // 10. Device 2 releases. Device 3 is next in priority.
        @(negedge clk);
        req = 4'b1001;
        clock_check(4'b0000, 1'b0);

        // 11. Device 3 receives the bus.
        clock_check(4'b1000, 1'b1);

        // 12. Device 3 releases.
        @(negedge clk);
        req = 4'b0001;
        clock_check(4'b0000, 1'b0);

        // 13. Device 0 receives the bus.
        clock_check(4'b0001, 1'b1);

        // 14. All requests disappear.
        @(negedge clk);
        req = 4'b0000;
        clock_check(4'b0000, 1'b0);

        // 15. Controller remains idle.
        clock_check(4'b0000, 1'b0);

        // 16. Start another grant.
        @(negedge clk);
        req = 4'b0001;
        clock_check(4'b0001, 1'b1);

        // 17. Asynchronous reset during active ownership.
        #2;
        rst = 1;
        #1;
        check(4'b0000, 1'b0);

        req = 0;

        @(negedge clk);
        rst = 0;

        clock_check(4'b0000, 1'b0);

        $display("--------------------------------");
        $display("ROUND-ROBIN DYNAMIC VERIFICATION");
        $display("ALL %0d CHECKS PASSED", passed);
        $display("--------------------------------");

        $finish;

    end

endmodule
