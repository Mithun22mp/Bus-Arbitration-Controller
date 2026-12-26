`timescale 1ns/1ps

module fixed_priority_arbiter_tb;

    reg clk;
    reg rst;
    reg [3:0] req;

    wire [3:0] grant;
    wire busy;

    integer passed;
    integer mask;
    integer expected_device;
    reg [3:0] expected_grant;

    fixed_priority_arbiter uut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .grant(grant),
        .busy(busy)
    );

    always #5 clk = ~clk;

    task check;
        input [3:0] expected;
        input expected_busy;
        begin
            #1;
            if (grant !== expected || busy !== expected_busy) begin
                $display("FAIL: req=%b grant=%b busy=%b expected=%b expected_busy=%b",
                         req, grant, busy, expected, expected_busy);
                $fatal(1);
            end

            passed = passed + 1;
        end
    endtask

    initial begin
        $dumpfile("simulation/fixed_priority.vcd");
        $dumpvars(0, fixed_priority_arbiter_tb);

        clk = 0;
        rst = 1;
        req = 0;
        passed = 0;

        #12;
        rst = 0;

        // Test all 15 non-zero request combinations.
        for (mask = 1; mask < 16; mask = mask + 1) begin
            req = mask;
            @(negedge clk);

            expected_device = 0;
            while (!req[expected_device] && expected_device < 3)
                expected_device = expected_device + 1;

            expected_grant = 4'b0001 << expected_device;

            @(posedge clk);
            check(expected_grant, 1'b1);

            // Release current owner.
            req = 0;
            @(posedge clk);
            check(4'b0000, 1'b0);
        end

        // Test reset during an active grant.
        req = 4'b0010;
        @(posedge clk);
        check(4'b0010, 1'b1);

        #2;
        rst = 1;
        #1;
        check(4'b0000, 1'b0);

        rst = 0;
        req = 0;

        $display("--------------------------------");
        $display("ALL %0d TESTS PASSED", passed);
        $display("--------------------------------");

        $finish;
    end

endmodule
