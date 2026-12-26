`timescale 1ns/1ps
module fixed_priority_arbiter (
    input wire clk,
    input wire rst,
    input wire [3:0] req,
    output wire [3:0] grant,
    output wire busy
);

    // FSM states
    parameter IDLE = 1'b0,
              BUSY = 1'b1;

    reg state;
    reg [3:0] grant_reg;
    reg [3:0] priority_grant;

    // Priority encoder: Device 0 has highest priority
    always @(*) begin
        priority_grant = 4'b0000;

        if (req[0])
            priority_grant = 4'b0001;
        else if (req[1])
            priority_grant = 4'b0010;
        else if (req[2])
            priority_grant = 4'b0100;
        else if (req[3])
            priority_grant = 4'b1000;
    end

    // FSM and grant register
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            grant_reg <= 4'b0000;
        end
        else begin
            case (state)

                IDLE: begin
                    if (|req) begin
                        grant_reg <= priority_grant;
                        state <= BUSY;
                    end
                end

                BUSY: begin
                    if (!(|(req & grant_reg))) begin
                        grant_reg <= 4'b0000;
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                    grant_reg <= 4'b0000;
                end

            endcase
        end
    end

    assign grant = grant_reg;
    assign busy = (state == BUSY);

endmodule
