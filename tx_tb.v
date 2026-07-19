`timescale 1ns / 1ps
 
module uart_tx_tb();
    // Testbench Signals
    reg clk;
    reg reset;
    reg tx_start;
    reg [7:0] data_in;
    wire txd;
    wire tx_done;
 
    // Clock generation (50 MHz clock for UART timing)
    initial clk = 0;
    always #10 clk = ~clk;
 
    // DUT Instantiation
    uart_tx uut (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .data_in(data_in),
        .txd(txd),
        .tx_done(tx_done)
    );
 
    // Testbench Logic
    initial begin
        $monitor($time, " | tx_start=%b | data_in=%h | txd=%b | tx_done=%b", tx_start, data_in, txd, tx_done);
        $dumpfile("transmit.vcd"); 
        $dumpvars(2, uart_tx_tb);

        // Initialize Signals
        reset = 1;
        tx_start = 0;
        data_in = 8'b00000000;
        #40; 
 
        reset = 0;
        #100; // Wait a bit after reset
 
        // Test Case 1: Transmitting 0x55 (01010101)
        @(posedge clk);
        tx_start = 1;
        data_in = 8'h55;  
        @(posedge clk);
        tx_start = 0;    
 
        // Wait for transmission completion AND return to idle
        @(negedge tx_done);
        $display($time, " | Transmission complete for data: %h", data_in);
 
        #1000; // Simulated idle time between bytes
 
        // Test Case 2: Transmitting 0xAA (10101010)
        @(posedge clk);
        tx_start = 1;
        data_in = 8'hAA;  
        @(posedge clk);
        tx_start = 0;    
 
        // Wait for transmission completion AND return to idle
        @(negedge tx_done);
        $display($time, " | Transmission complete for data: %h", data_in);
 
        #1000; // Simulated idle time between bytes
 
        // Test Case 3: Transmitting 0xF0 (11110000)
        @(posedge clk);
        tx_start = 1;
        data_in = 8'hF0;  
        @(posedge clk);
        tx_start = 0;    
 
        // Wait for transmission completion AND return to idle
        @(negedge tx_done);
        $display($time, " | Transmission complete for data: %h", data_in);
 
        #1000;
        $finish;
    end
endmodule

