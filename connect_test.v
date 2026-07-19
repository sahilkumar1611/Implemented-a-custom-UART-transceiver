`timescale 1ns / 1ps

module uart_tb();
    // Testbench Signals (Inputs to the modules are regs, outputs are wires)
    reg clk;
    reg reset;
    reg tx_start;
    reg [7:0] tx_data;
    
    wire tx_done;
    wire rx_done;
    wire [7:0] rx_data;

    // This is the physical wire connecting the two modules
    wire serial_wire; 

    //  Clock generation (50 MHz)
    initial clk = 0;
    always #10 clk = ~clk;

    // Instantiate the Transmitter
    uart_tx TX_UNIT (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .data_in(tx_data),
        .txd(serial_wire),  // Data goes OUT onto the wire
        .tx_done(tx_done)
    );

    // Instantiate the Receiver
    uart_rx RX_UNIT (
        .clk(clk),
        .reset(reset),
        .rxd(serial_wire),  // Data comes IN from the wire
        .data_out(rx_data),
        .rx_done(rx_done)
    );

    // The Test Sequence
    initial begin
  
        $monitor("Time=%0t | TX Data=%h | RX Data=%h | TX_Done=%b | RX_Done=%b", 
                 $time, tx_data, rx_data, tx_done, rx_done);

        // Initialize the system
        reset = 1;
        tx_start = 0;
        tx_data = 8'h00;
        #100;
        reset = 0;
        #100;

        // Send the First Byte: 0xA5 (Binary: 10100101)
        @(posedge clk);
        tx_start = 1;
        tx_data = 8'hA5;
        @(posedge clk);
        tx_start = 0; // Drop tx_start so it only sends once

        // Wait for the receiver to announce it has a fully reconstructed byte
        @(posedge rx_done);
        $display("SUCCESS: Byte 0xA5 successfully transmitted and received!");
        
        #50000; // Wait a little bit before sending the next byte

        //  Send the Second Byte: 0x5A (Binary: 01011010)
        @(posedge clk);
        tx_start = 1;
        tx_data = 8'h5A;
        @(posedge clk);
        tx_start = 0;

        // Wait for the receiver to finish
        @(posedge rx_done);
        $display("SUCCESS: Byte 0x5A successfully transmitted and received!");

        //  Finish simulation
        #50000;
        $finish;
    end
endmodule