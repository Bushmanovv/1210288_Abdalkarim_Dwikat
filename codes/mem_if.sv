interface mem_if(input logic clk);

  logic        write;
  logic        read;
  logic [7:0]  data_in;
  logic [15:0] address;
  logic [8:0]  data_out;

  clocking cb @(posedge clk);
    output write, read, data_in, address;
    input  data_out;
  endclocking

  modport dut_mp (
    input  clk, write, read, data_in, address,
    output data_out
  );

  // Checker: prevent simultaneous read and write
  property not_read_and_write;
    @(posedge clk) not (write && read);
  endproperty

  assert property (not_read_and_write)
    else $error("CHECKER ERROR: read and write asserted simultaneously at time %0t", $time);

endinterface
