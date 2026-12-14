// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Independent simulator harness. No buffers or interface logic in this file
// participate in synthesis. Keep data and last stable under backpressure.
module tb_stream;
    reg clk=0, reset=1, valid=0, last=0;
    reg [7:0] data=0;
    wire ready,done,accepted;
    wire [7:0] result;
    om_stream dut(clk,reset,valid,data,last,ready,done,accepted,result);
    always #5 clk=!clk;
    reg [7:0] mem [0:191463];
    integer cases=0, passed=0;
    task automatic load_frame;
        input [255:0] filename;
        integer fd,n;
        begin
            fd=$fopen(filename,"rb");
            if (fd==0) $fatal(1,"open %s",filename);
            n=$fread(mem,fd);
            if (n!=191464 || $fgetc(fd)!=-1) $fatal(1,"length %d",n);
            $fclose(fd);
        end
    endtask
    task automatic run;
        input integer which, nbytes, flip_index;
        input [7:0] mask, expected;
        input integer want_steps,want_field;
        integer cycles,tx,steps,hashes,ops,peak;
        begin
            @(negedge clk);
            valid=0; reset=1; last=0; data=0;
            repeat (3) @(posedge clk);
            @(negedge clk);
            if (done || accepted || ready) $fatal(1,"reset");
            reset=0;
            tx=0;cycles=0;steps=0;hashes=0;ops=0;peak=0;
            while (!done && cycles<400000000) begin
                if (!valid && tx<191464 && tx<nbytes && (cycles&7)!=1) begin
                    valid=1; last=(tx==nbytes-1);
                    data=mem[tx] ^ (tx==flip_index ? mask : 8'b0);
                    if (flip_index==-2 && tx>=136 && tx<144) data=255;
                end
                @(posedge clk);
                if (dut.state==5) begin
                    steps=steps+1;
                    if (dut.op==86) hashes=hashes+1;
                    if (dut.issue_gl) ops=ops+1;
                end
                if ({27'd0,dut.depth}>peak) peak={27'd0,dut.depth};
                if (ready && valid) tx=tx+1;
                else if (accepted) $fatal(1,"early success");
                if (ready && valid) begin
                    @(negedge clk);
                    valid=0;
                end else @(negedge clk);
                cycles=cycles+1;
            end
            $display("CASE %0d rc=%0d cycles=%0d tx=%0d steps=%0d sha=%0d gl=%0d depth=%0d",which,result,cycles,tx,steps,hashes,ops,peak);
            $fflush();
            if (done!==1 || result!==expected || accepted!==(expected==0))
                $fatal(1,"expected %0d pc=%0d op=%0d",expected,dut.pc,dut.op);
            if (expected==0) begin
                if (steps!=want_steps || tx!=191464 || hashes!=6652 || ops!=want_field || peak!=8)
                    $fatal(1,"ISA counter mismatch");
                passed=passed+1;
            end
            valid=1; last=1; data=255;
            repeat (4) begin
                @(negedge clk);
                if (!done || ready || result!==expected || accepted!==(expected==0)) $fatal(1,"terminal");
            end
            cases=cases+1;
        end
    endtask
    initial begin
        load_frame("gpu.frame");
        run(1,19,-1,0,71,0,0);
        run(2,191464,48,1,60,0,0);
        run(3,191464,0,1,62,0,0);
        if ($test$plusargs("quick")) begin
            $display("STREAM_SHORT_PASS");
            $finish;
        end else begin
            run(4,191464,68,1,76,0,0);
            run(5,191464,-2,0,61,0,0);
            run(6,191464,584,1,65,0,0);
            run(7,191464,408,1,63,0,0);
            run(8,191464,488,1,77,0,0);
            run(9,191464,128,1,77,0,0);
            run(10,191464,712,1,64,0,0);
            if ($test$plusargs("early")) $finish;
            run(11,191464,-1,0,0,22758673,119153);
            run(12,191464,191463,1,64,0,0);
            run(13,191465,-1,0,71,0,0);
            load_frame("m11.frame");
            run(14,191464,-1,0,0,22760287,119120);
            load_frame("rank.direct");
            run(15,191464,-1,0,0,22760405,119177);
            if (cases!=15 || passed!=3) $fatal(1,"count");
            $display("STREAM_SIM_PASS accepted=3 rejected=12");
            $finish;
        end
    end
endmodule
