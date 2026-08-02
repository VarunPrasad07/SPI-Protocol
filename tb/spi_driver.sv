// Driver: applies each transaction to the SPI master through the interface
// and waits for the transfer to complete (done pulse).
class spi_driver;
    virtual spi_if vif;
    mailbox #(spi_transaction) gen2drv;
    string name = "drv";

    function new(virtual spi_if vif,
                 mailbox #(spi_transaction) gen2drv);
        this.vif     = vif;
        this.gen2drv = gen2drv;
    endfunction

    task run();
        spi_transaction t;
        forever begin
            gen2drv.get(t);

            // Assert start for one clock cycle (right after a clock edge so
            // the DUT samples it cleanly on the following edge).
            @(posedge vif.clk); #1;
            vif.start   <= 1;
            vif.tx_data <= t.tx_data;
            @(posedge vif.clk); #1;
            vif.start   <= 0;

            // Wait for the transfer to complete.
            @(posedge vif.done);
            $display("[%s] drove t%0d tx=%02h", name, t.id, t.tx_data);
        end
    endtask
endclass
