// Transaction: stimulus + expected result + observed results.
class spi_transaction;
    rand bit [7:0] tx_data;      // data the master must send
    bit [7:0]      exp_rx_data;  // data the master is expected to read back
    bit [7:0]      obs_tx_data;  // data observed on the bus (monitor)
    bit [7:0]      obs_rx_data;  // data received by the DUT (monitor)
    int            id;

    function new(int id = 0);
        this.id = id;
    endfunction

    function string convert2string();
        return $sformatf("tx=%02h exp=%02h obs_tx=%02h obs_rx=%02h",
                          tx_data, exp_rx_data, obs_tx_data, obs_rx_data);
    endfunction
endclass
