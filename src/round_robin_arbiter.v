`timescale 1ns/1ps

module round_robin_arbiter (
    input wire clk,
    input wire rst,
    input wire [3:0] req,
    output wire [3:0] grant,
    output wire busy
);

    parameter IDLE = 1'b0,
              BUSY = 1'b1;

    reg state;
    reg [3:0] grant_reg;

    // Indicates which device has the next priority.
    reg [1:0] next_priority;

    reg [3:0] priority_grant;

    // Round-robin priority encoder.
    always @(*) begin
        priority_grant = 4'b0000;

        case (next_priority)

            2'd0: begin
                if (req[0])
                    priority_grant = 4'b0001;
                else if (req[1])
                    priority_grant = 4'b0010;
                else if (req[2])
                    priority_grant = 4'b0100;
                else if (req[3])
                    priority_grant = 4'b1000;
            end

            2'd1: begin
                if (req[1])
                    priority_grant = 4'b0010;
                else if (req[2])
                    priority_grant = 4'b0100;
                else if (req[3])
                    priority_grant = 4'b1000;
                else if (req[0])
                    priority_grant = 4'b0001;
            end

            2'd2: begin
                if (req[2])
                    priority_grant = 4'b0100;
                else if (req[3])
                    priority_grant = 4'b1000;
                else if (req[0])
                    priority_grant = 4'b0001;
                else if (req[1])
                    priority_grant = 4'b0010;
            end

            2'd3: begin
                if (req[3])
                    priority_grant = 4'b1000;
                else if (req[0])
                    priority_grant = 4'b0001;
                else if (req[1])
                    priority_grant = 4'b0010;
                else if (req[2])
                    priority_grant = 4'b0100;
            end

            default:
                priority_grant = 4'b0000;

        endcase
    end

    // FSM and round-robin priority update.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            grant_reg <= 4'b0000;
            next_priority <= 2'd0;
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

                        // Give priority to the device after
                        // the previous bus owner.
                        case (grant_reg)
                            4'b0001: next_priority <= 2'd1;
                            4'b0010: next_priority <= 2'd2;
                            4'b0100: next_priority <= 2'd3;
                            4'b1000: next_priority <= 2'd0;
                            default: next_priority <= 2'd0;
                        endcase
                    end
                end

                default: begin
                    state <= IDLE;
                    grant_reg <= 4'b0000;
                    next_priority <= 2'd0;
                end

            endcase
        end
    end

    assign grant = grant_reg;
    assign busy = (state == BUSY);

endmodule
