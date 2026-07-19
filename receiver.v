`timescale 1ns / 1ps

`define idle  3'b000
`define start 3'b001
`define trans 3'b010
`define stop  3'b011

module uart_rx(clk, reset, rxd, rx_done, data_out, tick);
    input clk, reset, rxd;
    output reg rx_done;
    output wire [7:0] data_out;
    output wire tick; 

    reg [2:0] ps, ns;
    reg [7:0] sbuf_reg, sbuf_next;
    reg [2:0] count_next, count_reg;
    reg rx_done_next; // Added next-state for rx_done

    reg [12:0] q;
    wire [12:0] q_next;

    // Memory block of state machine
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            sbuf_reg <= 0;
            ps <= `idle;
            count_reg <= 0;
            rx_done <= 0;
            q <= 0;
        end else begin
            ps <= ns;
            count_reg <= count_next;
            sbuf_reg <= sbuf_next;
            rx_done <= rx_done_next; // Synchronous update
            q <= q_next;             // Synchronous update
        end
    end

    // Next state logic and output block
    always @(*) begin
        ns = ps;
        sbuf_next = sbuf_reg;
        count_next = count_reg;
        rx_done_next = 0; // Default to 0, acts as a 1-cycle pulse

        case (ps)
            `idle: begin
                if (rxd == 0) ns = `start; 
            end

            `start: begin
                if (tick) begin
                    if (rxd == 0) begin
                        ns = `trans;
                        count_next = 0;
                    end else begin
                        ns = `idle; // False start bit, go back to idle
                    end
                end
            end

            `trans: begin
                if (tick) begin
                    sbuf_next = {rxd, sbuf_reg[7:1]}; // Use sbuf_reg, not sbuf_next
                    if (count_reg == 7) ns = `stop;
                    else count_next = count_reg + 1;
                end
            end

            `stop: begin
                if (tick) begin
                    ns = `idle;
                    rx_done_next = 1; // Pulse high for 1 clock cycle
                end
            end

            default: ns = `idle;
        endcase
    end

    assign data_out = sbuf_reg;

    // Timer only runs when NOT in idle state
    assign q_next = (ps == `idle) ? 0 : (q == 2604) ? 0 : q + 1; 
    assign tick = (q == 1302); 

endmodule

