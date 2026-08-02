// SPI interface: bundles all signals between the DUT, the driver,
// the monitor and the slave response model.
interface spi_if #(parameter DATA_WIDTH = 8) (input logic clk,
                                              input logic rst_n);

    // Master-facing control signals
    logic                start;
    logic [DATA_WIDTH-1:0] tx_data;
    logic [DATA_WIDTH-1:0] rx_data;
    logic                done;

    // SPI wire signals
    logic                sclk;
    logic                mosi;
    logic                miso;
    logic                cs_n;

    // DUT: what the spi_master drives and samples
    modport dut (input  clk, rst_n, start, tx_data, miso,
                 output sclk, mosi, cs_n, rx_data, done);

    // Slave response model
    modport slv (input  clk, rst_n, sclk, mosi, cs_n,
                 output miso);

    // Driver: drives stimulus
    modport drv (output start, tx_data,
                 input  rx_data, done);

    // Monitor: passively samples the bus
    modport mon (input sclk, mosi, miso, cs_n, rx_data, done,
                 input start, tx_data);

    task automatic reset_signals();
        start   = 0;
        tx_data = 0;
    endtask

endinterface
