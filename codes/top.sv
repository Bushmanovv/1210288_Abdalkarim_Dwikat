import mem_pkg::*;

program test (mem_if mif);
  import mem_pkg::*;

  Transaction gen_q[$];
  Transaction mon_q[$];

  task generator(int num_transactions);
    int i;
    Transaction t;
    for (i = 0; i < num_transactions; i++) begin
      t = new();
      void'(t.randomize());
      gen_q.push_back(t);
      $display("[%0t] GEN[%0d]: addr=%0h data_in=%0h",
               $time, i, t.address, t.data_in);
    end
  endtask

  task driver();
    Transaction t;
    int i;
    for (i = 0; i < gen_q.size(); i++) begin
      t = gen_q[i];
      t.expected_data = {^t.data_in, t.data_in};

      // WRITE
      @(mif.cb);
      mif.cb.write   <= 1;
      mif.cb.read    <= 0;
      mif.cb.address <= t.address;
      mif.cb.data_in <= t.data_in;

      @(mif.cb);
      mif.cb.write   <= 0;
      mif.cb.read    <= 0;

      // idle
      @(mif.cb);

      // READ
      mif.cb.read    <= 1;
      mif.cb.write   <= 0;
      mif.cb.address <= t.address;

      @(mif.cb);
      mif.cb.read    <= 0;

      // sample data_out
      @(mif.cb);
      t.data_out = mif.cb.data_out;

      $display("[%0t] DRV[%0d]: addr=%0h expected=%0h got=%0h",
               $time, i, t.address, t.expected_data, t.data_out);

      mon_q.push_back(t);
    end
  endtask

  task monitor();
    Transaction t;
    while (mon_q.size() > 0) begin
      t = mon_q.pop_front();
      t.print_data_out();
      t.check_data();
    end
  endtask

  initial begin
    mif.cb.write   <= 0;
    mif.cb.read    <= 0;
    mif.cb.address <= 0;
    mif.cb.data_in <= 0;

    repeat(3) @(mif.cb);

    generator(10);
    driver();
    monitor();

    Transaction::print_errors();
    $finish;
  end

endprogram

module top;

  logic clk;
  initial clk = 0;
  always #50 clk = ~clk;

  mem_if mif(.clk(clk));
  my_mem dut(.mif(mif));
  test   tb(.mif(mif));

endmodule
