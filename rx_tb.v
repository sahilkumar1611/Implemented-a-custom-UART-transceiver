
`timescale 1ns / 1ps
 
module test_rx();
    reg clk, reset, rxd;
    wire rx_done;
    wire [7:0] data_out;
    wire tick; 
 
    uart_rx UUT(clk, reset, rxd, rx_done, data_out, tick); // Instantiation
 
    // 50 MHz clock (10ns high, 10ns low = 20ns period)
    always #10 clk = ~clk;
 
    initial begin
        clk = 0;
        rxd = 1; // UART idle state
        reset = 1; 
        #20 reset = 0; // Release reset
 
        #100; // Wait a moment before starting transmission
 
        // Send data directly using the task
        send_byte(8'hA5); 
        
        #104160; // Wait 2 bit periods before sending next byte to simulate idle time
        
        send_byte(8'h5A); 
 
        #100000; // Wait for the final byte to fully process
        $finish;
    end
 
    // Data Task: Acts like a real transmitter
    task send_byte(input [7:0] data);
    integer i;
    begin
        // 1. Send Start Bit
        rxd = 0;
        #52080; // Wait exactly one bit period (2604 clocks * 20ns)
        
        // 2. Send Data Bits (LSB first)
        for (i = 0; i < 8; i = i + 1) begin
            rxd = data[i];
            #52080; 
        end
        
        // 3. Send Stop Bit
        rxd = 1; 
        #52080; 
    end
    endtask
 
    initial begin
        $monitor("Time = %0t | RX_Done = %b | Data Out = %h", $time, rx_done, data_out);
        $dumpfile("receiver.vcd"); 
        $dumpvars(2, test_rx);
    end
endmodule
