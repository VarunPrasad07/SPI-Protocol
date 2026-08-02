// Monitor: passively watches the SPI bus, reconstructs the byte transmitted
// by the master (MSB first on sclk rising edges) and captures the byte the
// DUT reads back when 'done' pulses. Each observed frame is sent to the
// scoreboard.
class spi_monitor;
    virtual spi_if vif;
    mailbox #(spi_transaction) mon2scb;
    string name = "mon";

    function new(virtual spi_if vif,
                 mailbox #(spi_transaction) mon2scb);
        this.vif     = vif;
        this.mon2scb = mon2scb;
    endfunction

    task run();
        spi_transaction t;
        int id = 0;
        forever begin
            // Start of frame: CS goes low.
            @(negedge vif.cs_n);
            t = new(id++);

            // Sample MOSI after each sclk rising edge (8 bits, MSB first).
            for (int i = 0; i < 8; i++) begin
                @(posedge vif.sclk); #1;
                t.obs_tx_data = {t.obs_tx_data[6:0], vif.mosi};
            end

            // Transfer complete.
            @(posedge vif.done); #1;
            t.obs_rx_data = vif.rx_data;

            mon2scb.put(t);
            $display("[%s] observed t%0d tx=%02h rx=%02h",
                     name, id-1, t.obs_tx_data, t.obs_rx_data);
        end
    endtask
endclass
