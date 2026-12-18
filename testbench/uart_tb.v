`timescale 1ns/1ps

module uart_tb;
    localparam integer CLKS_PER_BIT = 16;
    localparam integer CLK_PERIOD_NS = 10;

    reg clk = 1'b0;
    reg rst_n = 1'b0;
    reg tx_start = 1'b0;
    reg [7:0] tx_data = 8'h00;

    wire tx_serial, tx_busy, tx_done;
    wire [7:0] rx_data;
    wire rx_valid, framing_error;

    integer received_count = 0;
    integer errors = 0;

    uart_top #(.CLKS_PER_BIT(CLKS_PER_BIT)) dut (
        .clk(clk), .rst_n(rst_n), .tx_start(tx_start),
        .tx_data(tx_data), .tx_serial(tx_serial),
        .tx_busy(tx_busy), .tx_done(tx_done),
        .rx_data(rx_data), .rx_valid(rx_valid),
        .framing_error(framing_error)
    );

    always #(CLK_PERIOD_NS/2) clk = ~clk;

    always @(posedge clk) begin
        if (rx_valid) begin
            received_count = received_count + 1;
            $display("[%0t] RX byte = 0x%02h", $time, rx_data);
            if (rx_data !== expected_byte) begin
                $display("ERROR: expected 0x%02h, got 0x%02h",
                         expected_byte, rx_data);
                errors = errors + 1;
            end
        end
        if (framing_error) begin
            $display("ERROR: framing error detected at %0t", $time);
            errors = errors + 1;
        end
    end

    reg [7:0] expected_byte;

    task send_byte;
        input [7:0] value;
        begin
            @(negedge clk);
            expected_byte = value;
            tx_data = value;
            tx_start = 1'b1;
            @(negedge clk);
            tx_start = 1'b0;
            wait(tx_done == 1'b1);
            @(negedge clk);
            // Leave at least one idle bit between frames.
            repeat(CLKS_PER_BIT) @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("results/uart_waveform.vcd");
        $dumpvars(0, uart_tb);

        repeat(5) @(negedge clk);
        rst_n = 1'b1;
        repeat(5) @(negedge clk);

        send_byte(8'h55);
        send_byte(8'hA3);
        send_byte(8'h00);
        send_byte(8'hFF);

        repeat(20) @(negedge clk);

        if (received_count != 4) begin
            $display("ERROR: expected 4 received bytes, got %0d", received_count);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("TEST PASSED: all UART loopback tests completed.");
        else
            $display("TEST FAILED: %0d error(s).", errors);

        $finish;
    end
endmodule
