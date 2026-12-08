`timescale 1ns/1ps
module micore_top (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        imem_we,
  input  logic [5:0]  imem_addr,
  input  logic [31:0] imem_wdata,
  output logic        done_o,
  output logic        err_o,
  output logic [31:0] result_o
);
  logic [31:0] imem [0:63];
  logic [31:0] dmem [0:63];
  logic [31:0] gpr  [0:31];
  logic [5:0]  pc;

  always_ff @(posedge clk) begin
    if (imem_we) imem[imem_addr] <= imem_wdata;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      pc <= 6'd0; done_o <= 1'b0; err_o <= 1'b0; result_o <= 32'd0;
      for (int i = 0; i < 32; i++) gpr[i] <= 32'd0;
      for (int i = 0; i < 64; i++) dmem[i] <= 32'd0;
    end else if (!done_o) begin
      logic [31:0] ir;
      logic [5:0] op, funct;
      logic [4:0] rs, rt, rd;
      ir = imem[pc]; op = ir[31:26]; rs = ir[25:21]; rt = ir[20:16]; rd = ir[15:11]; funct = ir[5:0];
      gpr[0] <= 32'd0;
      if (op == 6'h09) begin
        // ADDIU rt, rs, imm16
        if (rt != 0) gpr[rt] <= gpr[rs] + {{16{ir[15]}}, ir[15:0]};
        pc <= pc + 6'd1;
      end else if (op == 6'h0F) begin
        // LUI rt, imm16
        if (rt != 0) gpr[rt] <= {ir[15:0], 16'b0};
        pc <= pc + 6'd1;
      end else if (op == 6'h00 && funct == 6'h21) begin
        // ADDU rd, rs, rt
        if (rd != 0) gpr[rd] <= gpr[rs] + gpr[rt];
        pc <= pc + 6'd1;
      end else if (op == 6'h2B) begin
        // SW rt, off(rs)
        logic [31:0] ea; ea = gpr[rs] + {{16{ir[15]}}, ir[15:0]};
        dmem[ea[7:2]] <= gpr[rt];
        pc <= pc + 6'd1;
      end else if (op == 6'h23) begin
        // LW rt, off(rs)
        logic [31:0] ea; ea = gpr[rs] + {{16{ir[15]}}, ir[15:0]};
        if (rt != 0) gpr[rt] <= dmem[ea[7:2]];
        result_o <= dmem[ea[7:2]];
        pc <= pc + 6'd1;
      end else if (op == 6'h00 && funct == 6'h0C) begin
        // SYSCALL
        done_o <= 1'b1;
      end else begin
        err_o <= 1'b1; done_o <= 1'b1;
      end
    end
  end
endmodule
