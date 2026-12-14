// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Compare back-to-back reads of all addresses against the original instruction ROM.
// Both buses advance every clock, including across every bank boundary.
`timescale 1ns/1ps
module tb_columns;
    reg clk=0;
    wire ready,done,accepted;
    wire [7:0] result;
    reg [47:0] reference [0:8191];
    om_stream dut(clk,1'b1,1'b0,8'b0,1'b0,ready,done,accepted,result);
    integer i;
    reg [12:0] addr,prev;
    always #5 clk=!clk;
    initial begin
        $readmemh("C.mem",reference);
        force dut.pc=addr;
        for (i=0;i<=8192;i=i+1) begin
            addr={i[0],i[2],i[4],i[6],i[8],i[10],i[12],i[1],i[3],i[5],i[7],i[9],i[11]};
            @(negedge clk);
            if (i>0 && ((^dut.ins)===1'bx || dut.ins!==reference[prev]))
                $fatal(1,"column mismatch at %d expected=%h got=%h",prev,reference[prev],dut.ins);
            prev=addr;
        end
        release dut.pc;
        $display("COLUMN_PASS reads=8192");
        $finish;
    end
endmodule
