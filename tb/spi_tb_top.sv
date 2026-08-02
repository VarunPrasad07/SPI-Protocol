`timescale 1ns/1ps

// Top-level testbench: instantiates the interface, DUT, slave response
// model and the class-based verification environment.
module spi_tb_top;
    localparam int CLK_PERIOD = 10;

    logic clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    logic rst_n;

    spi_if u_spi_if (.clk(clk), .rst_n(rst_n));

    // Design under test
    spi_master dut (
        .clk    (u_spi_if.clk),
        .rst_n  (u_spi_if.rst_n),
        .start  (u_spi_if.start),
        .tx_data(u_spi_if.tx_data),
        .rx_data(u_spi_if.rx_data),
        .done   (u_spi_if.done),
        .sclk   (u_spi_if.sclk),
        .mosi   (u_spi_if.mosi),
        .miso   (u_spi_if.miso),
        .cs_n   (u_spi_if.cs_n)
    );

    // SPI slave response model
    spi_slave slv (
        .clk  (u_spi_if.clk),
        .rst_n(u_spi_if.rst_n),
        .sclk (u_spi_if.sclk),
        .mosi (u_spi_if.mosi),
        .cs_n (u_spi_if.cs_n),
        .miso (u_spi_if.miso)
    );

    spi_environment env;

    // Reset + run
    initial begin
        rst_n = 0;
        u_spi_if.reset_signals();
        repeat (10) @(posedge clk);
        rst_n = 1;

        env = new(u_spi_if, 16);
        env.run();

        $display("TESTBENCH COMPLETED");
        $finish;
    end

    // Watchdog in case the scoreboard never finishes
    initial begin
        #50000;
        $display("TIMEOUT: testbench did not finish");
        $finish;
    end

    // VCD dump for waveform viewing
    initial begin
        $dumpfile("spi_tb.vcd");
        $dumpvars(0, spi_tb_top);
    end
endmodule
