
`timescale 1ns/1ps

module bus_arbiter_tb;

    reg clk;
    reg rst;
    reg [3:0] req;

    wire [3:0] grant;
    wire busy;

    integer passed = 0;

    bus_arbiter uut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .grant(grant),
        .busy(busy)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Check expected outputs
    task check;
        input [3:0] expected_grant;
        input expected_busy;

        begin
            #1;

            if (grant !== expected_grant || busy !== expected_busy) begin
                $display("FAIL: req=%b grant=%b busy=%b expected_grant=%b expected_busy=%b",
                         req, grant, busy, expected_grant, expected_busy);
                $fatal(1);
            end
            else begin
                passed = passed + 1;
                $display("PASS %0d: req=%b grant=%b busy=%b",
                         passed, req, grant, busy);
            end
        end
    endtask

    initial begin

        $dumpfile("simulation/bus_arbiter.vcd");
        $dumpvars(0, bus_arbiter_tb);

        clk = 0;
        rst = 1;
        req = 4'b0000;

        // Reset
        #12;
        rst = 0;

        // Test 1: No requests
        @(posedge clk);
        check(4'b0000, 1'b0);

        // Test 2: Device 1 has priority over Device 3
        req = 4'b1010;
        @(posedge clk);
        check(4'b0010, 1'b1);

        // Test 3: Device 1 releases bus
        req = 4'b1000;
        @(posedge clk);
        check(4'b0000, 1'b0);

        // Test 4: Device 3 gets bus
        @(posedge clk);
        check(4'b1000, 1'b1);

        // Test 5: Device 0 cannot interrupt Device 3
        req = 4'b1001;
        @(posedge clk);
        check(4'b1000, 1'b1);

        // Test 6: Device 3 releases bus
        req = 4'b0001;
        @(posedge clk);
        check(4'b0000, 1'b0);

        // Test 7: Device 0 gets bus
        @(posedge clk);
        check(4'b0001, 1'b1);

        // Test 8: Device 0 releases bus
        req = 4'b0000;
        @(posedge clk);
        check(4'b0000, 1'b0);

        // Test 9: Device 2 gets bus
        req = 4'b0100;
        @(posedge clk);
        check(4'b0100, 1'b1);

        // Test 10: Device 2 releases bus
        req = 4'b0000;
        @(posedge clk);
        check(4'b0000, 1'b0);

        // Test 11: Device 2 has priority over Device 3
        req = 4'b1100;
        @(posedge clk);
        check(4'b0100, 1'b1);

        // Test 12: Device 2 releases bus
        req = 4'b0000;
        @(posedge clk);
        check(4'b0000, 1'b0);

        // Test 13: All devices request simultaneously
        req = 4'b1111;
        @(posedge clk);
        check(4'b0001, 1'b1);

        // Test 14: Asynchronous reset
        #2;
        rst = 1;
        #1;
        check(4'b0000, 1'b0);

        rst = 0;
        req = 4'b0000;

        $display("--------------------------------");
        $display("ALL %0d TESTS PASSED", passed);
        $display("--------------------------------");

        $finish;
    end

endmodule
