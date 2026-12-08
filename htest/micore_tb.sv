`timescale 1ns/1ps
module micore_tb;
  logic clk = 0, rst_n = 0, imem_we = 0, done_o, err_o;
  logic [5:0] imem_addr = 0;
  logic [31:0] imem_wdata = 0, result_o;
  always #5 clk <= ~clk;
  micore_top dut (.*);

  task automatic wr(input int a, input logic [31:0] d);
    @(negedge clk); imem_we = 1; imem_addr = a[5:0]; imem_wdata = d;
    @(posedge clk); #1; imem_we = 0;
  endtask

  initial begin
    wr(0, 32'h24040010); // ADDIU $4, $0, 16
    wr(1, 32'h24050011); // ADDIU $5, $0, 17
    wr(2, 32'h24060019); // ADDIU $6, $0, 25
    wr(3, 32'h00A63821); // ADDU  $7, $5, $6 -> 42
    wr(4, 32'hAC870000); // SW    $7, 0($4)
    wr(5, 32'h8C880000); // LW    $8, 0($4)
    wr(6, 32'h0000000C); // SYSCALL
    @(negedge clk); rst_n = 1;
    for (int i = 0; i < 40; i++) begin @(posedge clk); if (done_o) break; end
    if (!done_o || err_o || result_o !== 32'd42) $finish(1);
    $display("PASS micore: MIPS32 ADDIU/ADDU/SW/LW result=%0d verified", result_o);
    $finish(0);
  end
endmodule
