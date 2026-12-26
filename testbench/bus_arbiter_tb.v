`timescale 1ns/1ps

module bus_arbiter_tb;

    reg clk;
    reg rst;
    reg [3:0] req;

    wire [3:0] grant;
    wire busy;

    integer passed;

    bus_arbiter uut (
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

            if (grant !== expected_grant || busy !== expected_busy) begin
                $display("FAIL: req=%b grant=%b busy=%b expected=%b expected_busy=%b",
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

    task apply_request;
        input [3:0] request_value;
        input [3:0] expected_grant;
        input expected_busy;

        begin
            @(negedge clk);
            req = request_value;

            @(posedge clk);
            check(expected_grant, expected_busy);
        end
    endtask

    initial begin

        $dumpfile("simulation/bus_arbiter.vcd");
        $dumpvars(0, bus_arbiter_tb);

        clk = 0;
        rst = 1;
        req = 0;
        passed = 0;

        // Reset controller.
        #12;
        rst = 0;

        // Test 1: Device 0 gets initial priority.
        apply_request(4'b1111, 4'b0001, 1'b1);

        // Test 2: Current owner retains the bus.
        apply_request(4'b1111, 4'b0001, 1'b1);

        // Test 3: Device 0 releases the bus.
        apply_request(4'b1110, 4'b0000, 1'b0);

        // Test 4: Device 1 gets next priority.
        apply_request(4'b1110, 4'b0010, 1'b1);

        // Test 5: Device 1 releases the bus.
        apply_request(4'b1100, 4'b0000, 1'b0);

        // Test 6: Device 2 gets next priority.
        apply_request(4'b1100, 4'b0100, 1'b1);

        // Test 7: Device 2 releases the bus.
        apply_request(4'b1000, 4'b0000, 1'b0);

        // Test 8: Device 3 gets next priority.
        apply_request(4'b1000, 4'b1000, 1'b1);

        // Test 9: Device 3 releases the bus.
        apply_request(4'b0000, 4'b0000, 1'b0);

        // Test 10: Priority wraps around to Device 0.
        apply_request(4'b1111, 4'b0001, 1'b1);

        // Test 11: Asynchronous reset during active grant.
        @(negedge clk);
        rst = 1;
        #1;
        check(4'b0000, 1'b0);

        @(negedge clk);
        rst = 0;
        req = 0;

        $display("--------------------------------");
        $display("ALL %0d TESTS PASSED", passed);
        $display("--------------------------------");

        $finish;
    end

endmodule
