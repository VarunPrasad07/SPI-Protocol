// Scoreboard: compares the expected transactions from the generator with the
// observed transactions from the monitor, and prints a summary.
class spi_scoreboard;
    mailbox #(spi_transaction) gen2scb;
    mailbox #(spi_transaction) mon2scb;
    string name = "scb";
    int   pass_cnt;
    int   fail_cnt;
    bit   finished = 0;

    function new(mailbox #(spi_transaction) gen2scb,
                 mailbox #(spi_transaction) mon2scb);
        this.gen2scb = gen2scb;
        this.mon2scb = mon2scb;
    endfunction

    task run(int num_transactions);
        spi_transaction exp, act;
        repeat (num_transactions) begin
            gen2scb.get(exp);
            mon2scb.get(act);
            if (act.obs_tx_data !== exp.tx_data) begin
                fail_cnt++;
                $display("[%s] MISMATCH tx  t%0d expected tx=%02h got %02h",
                         name, exp.id, exp.tx_data, act.obs_tx_data);
            end else if (act.obs_rx_data !== exp.exp_rx_data) begin
                fail_cnt++;
                $display("[%s] MISMATCH rx  t%0d expected rx=%02h got %02h",
                         name, exp.id, exp.exp_rx_data, act.obs_rx_data);
            end else begin
                pass_cnt++;
                $display("[%s] MATCH       t%0d tx=%02h rx=%02h",
                         name, exp.id, act.obs_tx_data, act.obs_rx_data);
            end
        end
        finished = 1;
        report();
    endtask

    function automatic void report();
        $display("==================================================");
        $display("[%s] PASS=%0d  FAIL=%0d  TOTAL=%0d",
                 name, pass_cnt, fail_cnt, pass_cnt + fail_cnt);
        $display("==================================================");
    endfunction
endclass
