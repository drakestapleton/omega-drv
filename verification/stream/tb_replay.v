// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Test only. The Make target verifies the slab against the operator-supplied
// root first and passes a separate copy of that exact header to this bench.
`timescale 1ns/1ps
module tb_replay;
    reg clk=0, reset=1, valid=0, last=0, trusted=0;
    reg [7:0] data=0;
    wire ready, done, accepted;
    wire [7:0] result;
    om_pair dut(clk,reset,trusted,valid,data,last,ready,done,accepted,result);
    always #5 clk=!clk;
    reg [7:0] bytes [0:2097151];
    reg [7:0] limbs [0:47];
    integer n,fd,count;
    task automatic feed;
        input integer flip;
        input [7:0] expected;
        integer cycles,tx,inner,hashes,rounds,steps,ops,peak;
        begin
            @(negedge clk);
            valid=0; reset=1; last=0; trusted=0; data=0;
            repeat (3) @(posedge clk);
            @(negedge clk);
            if (done || accepted || ready) $fatal(1,"reset");
            reset=0; tx=0; cycles=0; inner=0; hashes=0;
            rounds=0; steps=0; ops=0; peak=0;
            while (!done && cycles<400000000) begin
                if (!valid && tx<n && (cycles&7)!=1) begin
                    valid=1; last=tx==n-1; trusted=tx<128;
                    data=bytes[tx] ^ (tx==flip ? 8'h01 : 8'h00);
                end
                @(posedge clk);
                if (accepted) $fatal(1,"early accept");
                if (dut.drive && dut.rdy) begin
                    if (inner<48 && limbs[inner]!==dut.byte_in)
                        $fatal(1,"statement mismatch");
                    if (inner>=48 && tx<n-191416) $fatal(1,"early proof read");
                    inner=inner+1;
                end
                if (dut.gl_ready) rounds=rounds+1;
                if (dut.core.state==5) begin
                    steps=steps+1;
                    if (dut.core.op==86) hashes=hashes+1;
                    if (dut.core.issue_gl) ops=ops+1;
                end
                if ({27'd0,dut.core.depth}>peak) peak={27'd0,dut.core.depth};
                if (valid && ready) begin
                    tx=tx+1;
                    @(negedge clk);
                    valid=0;
                end else @(negedge clk);
                cycles=cycles+1;
            end
            if (done!==1 || result!==expected || accepted!==(expected==0))
                $fatal(1,"expected %0d got %0d",expected,result);
            if (expected>=90 && inner!=0) $fatal(1,"unverified input");
            if (expected==0) begin
                if (inner!=191464 || tx!=n || rounds!=155 || hashes!=6652 || peak!=8)
                    $fatal(1,"incomplete replay");
                $display("MODEL %0d %0d %0d %0d %0d %0d",result,steps,inner,hashes,ops,peak);
            end
            $display("REPLAY rc=%0d cycles=%0d tx=%0d",result,cycles,tx);
            $fflush();
        end
    endtask
    initial begin
        fd=$fopen("replay.pair","rb");
        if (fd==0) $fatal(1,"pair");
        n=$fread(bytes,fd);
        if (n<=128+128+191416 || n>=128+128+1048420+191416 || $fgetc(fd)!=-1)
            $fatal(1,"pair length");
        $fclose(fd);
        fd=$fopen("statement","rb");
        if (fd==0) $fatal(1,"limbs");
        count=$fread(limbs,fd);
        if (count!=48 || $fgetc(fd)!=-1) $fatal(1,"statement length");
        $fclose(fd);
        feed(128+64,92);
        feed(256,93);
        feed(n-191416,60);
        feed(-1,0);
        $display("STREAM_REPLAY_PASS accepted=1 rejected=3");
        $finish;
    end
endmodule
