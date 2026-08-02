// Generator: creates random transactions and predicts the expected
// response using a reference model that mirrors the slave behaviour.
//
// The slave answers frame k with (byte received in frame k-1) + 1, so the
// expected read-back for frame k is tx(k-1) + 1; after reset the slave's
// receive register is 0, so the first frame is expected to return 0x01.
class spi_generator;
    int num_transactions = 8;
    mailbox #(spi_transaction) gen2drv;
    mailbox #(spi_transaction) gen2scb;
    string name = "gen";

    function new(mailbox #(spi_transaction) gen2drv,
                 mailbox #(spi_transaction) gen2scb,
                 int num_transactions = 8);
        this.gen2drv          = gen2drv;
        this.gen2scb          = gen2scb;
        this.num_transactions = num_transactions;
    endfunction

    // Reference model: expected read-back for the frame that carries 'tx'.
    function automatic bit [7:0] spi_predict(bit [7:0] prev_rx);
        return prev_rx + 8'h01;
    endfunction

    task run();
        bit [7:0] prev_rx = 8'h00; // slave receive reg after reset
        for (int i = 0; i < num_transactions; i++) begin
            spi_transaction t = new(i);
            if (!t.randomize())
                $fatal(1, "[%s] randomization failed", name);
            t.exp_rx_data = spi_predict(prev_rx);
            prev_rx       = t.tx_data;
            gen2drv.put(t);
            gen2scb.put(t);
            $display("[%s] generated t%0d %s", name, i, t.convert2string());
        end
    endtask
endclass
