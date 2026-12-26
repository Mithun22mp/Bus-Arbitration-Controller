`timescale 1ns/1ps

module round_robin_fairness_tb;

    reg clk;
    reg rst;
    reg [3:0] req;

    wire [3:0] grant;
    wire busy;

    integer passed;
    integer owner;
    integer next_owner;
    integer cycle;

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

                $display("FAIL: req=%b grant=%b busy=%b expected=%b expected_busy=%b",
                         req, grant, busy,
                         expected_grant, expected_busy);

                $fatal(1, "Verification failed");
            end
            else begin
                passed = passed + 1;
                $display("PASS %0d: req=%b grant=%b busy=%b",
                         passed, req, grant, busy);
            end
        end
    endtask

    initial begin

        $dumpfile("simulation/round_robin_fairness.vcd");
        $dumpvars(0, round_robin_fairness_tb);

        clk = 0;
        rst = 1;
        req = 0;
        passed = 0;

        // Test 1: Reset state.
        #12;
        check(4'b0000, 1'b0);
        rst = 0;

        // Test 2: Initial priority goes to Device 0.
        @(negedge clk);
        req = 4'b1111;

        @(posedge clk);
        check(4'b0001, 1'b1);

        // Test 3: Current owner retains the bus.
        @(negedge clk);
        req = 4'b1111;

        @(posedge clk);
        check(4'b0001, 1'b1);

        // Tests 4-27: Twelve consecutive fair
        // arbitration transfers.
        owner = 0;

        for (cycle = 1; cycle <= 12; cycle = cycle + 1) begin

            next_owner = (owner + 1) % 4;

            // Release the current owner.
            @(negedge clk);
            req = ~(4'b0001 << owner);

            @(posedge clk);
            check(4'b0000, 1'b0);

            // The next eligible device gets the bus.
            @(posedge clk);
            check(4'b0001 << next_owner, 1'b1);

            $display("ROUND %0d: Device %0d received the bus",
                     cycle, next_owner);

            owner = next_owner;
        end

        // Test 28: Asynchronous reset during an active grant.
        #2;
        rst = 1;
        #1;
        check(4'b0000, 1'b0);

        req = 0;
        rst = 0;

        $display("--------------------------------");
        $display("ROUND-ROBIN FAIRNESS VERIFICATION");
        $display("ALL %0d TESTS PASSED", passed);
        $display("--------------------------------");

        $finish;
    end

endmodule
