// Environment: instantiates all verification components, connects them with
// mailboxes and starts them concurrently.
class spi_environment;
    spi_generator  generator;
    spi_driver     driver;
    spi_monitor    monitor;
    spi_scoreboard scoreboard;

    mailbox #(spi_transaction) gen2drv;
    mailbox #(spi_transaction) gen2scb;
    mailbox #(spi_transaction) mon2scb;

    int num_transactions;

    function new(virtual spi_if vif, int num_transactions = 8);
        this.num_transactions = num_transactions;
        gen2drv   = new();
        gen2scb   = new();
        mon2scb   = new();
        generator = new(gen2drv, gen2scb, num_transactions);
        driver    = new(vif, gen2drv);
        monitor   = new(vif, mon2scb);
        scoreboard = new(gen2scb, mon2scb);
    endfunction

    task run();
        fork
            generator.run();
            driver.run();
            monitor.run();
            scoreboard.run(num_transactions);
        join_none
        wait (scoreboard.finished);
    endtask
endclass
