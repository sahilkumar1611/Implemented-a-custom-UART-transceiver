`timescale 1ns / 1ps 

`define idle  3'b000
`define start 3'b001
`define trans 3'b010
`define stop  3'b011

module uart_tx(clk, reset, tx_start, data_in, txd, tx_done);
    input clk, reset, tx_start;
    input [7:0] data_in;
    output txd;
    output reg tx_done;

    // Baud rate generator signal declaration
    wire tick;
    reg [11:0] q;  
    wire [11:0] q_next;

    // Register Declarations
    reg [2:0] ps, ns; 
    reg [7:0] sbuf_reg, sbuf_next; 
    reg [3:0] count_reg, count_next; 
    reg tx_reg, tx_next; 

    // Memory block for FSM
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            ps <= `idle;
            sbuf_reg <= 0;
            count_reg <= 0; 
            tx_reg <= 1;    // Default high as TX line idle is HIGH
            tx_done <= 0;
            q <= 0;         // Reset timer
        end 
        else begin
            ps <= ns;
            sbuf_reg <= sbuf_next;
            count_reg <= count_next;
            tx_reg <= tx_next;
            q <= q_next;    // Synchronous timer update
            
            // Ensures tx_done is asserted only in the stop state
            if (ps == `stop) 
                tx_done <= 1; 
            else 
                tx_done <= 0;
        end
    end

    // Next state and output logic combined
    always @(*) begin
        ns = ps;
        sbuf_next = sbuf_reg;
        count_next = count_reg;
        tx_next = tx_reg;

        case (ps)
            `idle: begin
                tx_next = 1; // TX line idle state is HIGH
                if (tx_start) begin
                    ns = `start; 
                end
            end

            `start: begin
                tx_next = 0; // Start bit (LOW)
                if (tick) begin 
                    sbuf_next = data_in; // Load data into buffer
                    count_next = 0;      // Initialize bit counter
                    ns = `trans; 
                end
            end

            `trans: begin
                tx_next = sbuf_reg[0]; // Transmit LSB first
                if (tick) begin
                    sbuf_next = sbuf_reg >> 1; // Right shift buffer data
                    if (count_reg == 7) begin 
                        ns = `stop; 
                    end
                    else count_next = count_reg + 1; 
                end
            end

            `stop: begin
                tx_next = 1; // Stop bit (HIGH)
                if (tick) begin
                    ns = `idle; 
                end
            end

            default: begin
                ns = `idle; 
            end
        endcase
    end

    assign txd = tx_reg;

    // Timer only runs when NOT in idle state
    assign q_next = (ps == `idle) ? 0 : (q == 2604) ? 0 : q + 1;
    assign tick = (q == 2604) ? 1 : 0; 

endmodule
