package mem_pkg;

  class Transaction;

    rand logic [15:0] address;
    rand logic [7:0]  data_in;
    logic [8:0]       data_out;
    logic [8:0]       expected_data;

    static int error = 0;

    function new();
      address = 0;
      data_in = 0;
    endfunction

    function void print_data_out();
      $display("[%0t] data_out = %0h", $time, data_out);
    endfunction

    static function void print_errors();
      $display("[%0t] Total errors = %0d", $time, error);
    endfunction

    function void check_data();
      if (data_out !== expected_data) begin
        $error("[%0t] MISMATCH: expected %0h, got %0h", $time, expected_data, data_out);
        error++;
      end else begin
        $display("[%0t] MATCH: data_out = %0h", $time, data_out);
      end
    endfunction

    function Transaction deep_copy();
      Transaction t = new();
      t.address       = this.address;
      t.data_in       = this.data_in;
      t.data_out      = this.data_out;
      t.expected_data = this.expected_data;
      return t;
    endfunction

  endclass

endpackage
