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

    // Check expected grant and busy status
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

        @(posedge clk);
        check(4'b0000, 1'b0);

        // Device 1 and Device 3 request together
        req = 4'b1010;
        @(posedge clk);
        check(4'b0010, 1'b1);

        // Device 1 releases the bus; Device 3 is waiting
        req = 4'b1000;
        @(posedge clk);
        check(4'b0000, 1'b0);

        // Device 3 gets the bus
        @(posedge clk);
        check(4'b1000, 1'b1);

        // Device 0 requests while Device 3 owns the bus
        req = 4'b1001;
        @(posedge clk);
        check(4'b1000, 1'b1);

        // Device 3 releases the bus
        req = 4'b0001;
        @(posedge clk);
        check(4'b0000, 1'b0);

        // Device 0 gets the bus
        @(posedge clk);
        check(4'b0001, 1'b1);

        // Device 0 releases the bus
        req = 4'b0000;
        @(posedge clk);
        check(4'b0000, 1'b0);

        // Test asynchronous reset
        req = 4'b1111;
        @(posedge clk);
        #1;
        rst = 1;
        #1;
        check(4'b0000, 1'b0);

        rst = 0;

        $display("--------------------------------");
        $display("ALL %0d TESTS PASSED", passed);
        $display("--------------------------------");

        $finish;
    end

endmodule
