`timescale 1ns/1ps

// Loopback top-level: transmitter serial output is connected to receiver input.
// This is a verification wrapper; in a real SoC TX and RX pins are external.
module uart_top #(
    parameter integer CLKS_PER_BIT = 16
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tx_start,
    input  wire [7:0] tx_data,
    output wire       tx_serial,
    output wire       tx_busy,
    output wire       tx_done,
    output wire [7:0] rx_data,
    output wire       rx_valid,
    output wire       framing_error
);

    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_tx (
        .clk(clk), .rst_n(rst_n), .tx_start(tx_start),
        .tx_data(tx_data), .tx_serial(tx_serial),
        .tx_busy(tx_busy), .tx_done(tx_done)
    );

    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_rx (
        .clk(clk), .rst_n(rst_n), .rx_serial(tx_serial),
        .rx_data(rx_data), .rx_valid(rx_valid),
        .framing_error(framing_error)
    );
endmodule
