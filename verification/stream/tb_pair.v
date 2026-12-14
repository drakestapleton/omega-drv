// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Independent test only. Expected limbs come from the native frame utility.
// Check that no proof input is consumed until the exact header and payload match.
`timescale 1ns/1ps
module tb_pair;
    reg clk=0, reset=1, valid=0, last=0, trusted=0;
    reg [7:0] data=0;
    wire ready,done,accepted;
    wire [7:0] result;
    om_pair dut(clk,reset,trusted,valid,data,last,ready,done,accepted,result);
    always #5 clk=!clk;
    reg [7:0] stream [0:346967];
    reg [7:0] limbs [0:47];
    reg [7:0] other [0:191415];
    integer limit,begin_proof,passed=0,cases=0;
    task automatic load_pair;
        input [255:0] pair_name,statement_name;
        input integer total;
        integer fd,n;
        begin
            fd=$fopen(pair_name,"rb");
            if (fd==0) $fatal(1,"pair %s",pair_name);
            n=$fread(stream,fd);
            if (n!=total || $fgetc(fd)!=-1) $fatal(1,"pair length %d",n);
            $fclose(fd);
            fd=$fopen(statement_name,"rb");
            if (fd==0) $fatal(1,"statement %s",statement_name);
            n=$fread(limbs,fd);
            if (n!=48) $fatal(1,"short statement");
            $fclose(fd);
            limit=total; begin_proof=total-191416;
        end
    endtask
    task automatic run;
        input integer test_id,change,wrong_source,early;
        input [7:0] expected;
        input integer want_steps,want_ops;
        integer cycles,tx,inner,steps,ops,hashes,rounds,peak;
        begin
            @(negedge clk);
            valid=0; reset=1; last=0; trusted=0; data=0;
            repeat (3) @(posedge clk);
            @(negedge clk);
            if (done || accepted || ready) $fatal(1,"reset");
            reset=0;
            tx=0;cycles=0;inner=0;steps=0;ops=0;hashes=0;rounds=0;peak=0;
            while (!done && cycles<400000000) begin
                if (!valid && tx<limit && (cycles&7)!=1) begin
                    valid=1; last=(tx==limit-1 || tx==early);
                    trusted=(tx<128)^(tx==wrong_source);
                    data=stream[tx] ^ (tx==change ? 8'h01 : 8'd0);
                    if (change==-2 && tx>=begin_proof) data=other[tx-begin_proof];
                end
                @(posedge clk);
                if (dut.drive && dut.rdy) begin
                    if (inner<48 && dut.byte_in!==limbs[inner])
                        $fatal(1,"limb %0d got=%h expected=%h",inner,dut.byte_in,limbs[inner]);
                    if (inner>=48 && tx<begin_proof) $fatal(1,"premature proof read");
                    inner=inner+1;
                end
                if (dut.core.state==5) begin
                    steps=steps+1;
                    if (dut.core.op==86) hashes=hashes+1;
                    if (dut.core.issue_gl) ops=ops+1;
                end
                if (dut.gl_ready) rounds=rounds+1;
                if ({27'd0,dut.core.depth}>peak) peak={27'd0,dut.core.depth};
                if (accepted) $fatal(1,"early success");
                if (ready && valid) begin
                    tx=tx+1;
                    @(negedge clk);
                    valid=0;
                end else @(negedge clk);
                cycles=cycles+1;
            end
            $display("PAIR %0d rc=%0d cycles=%0d tx=%0d inner=%0d trace=%0d steps=%0d sha=%0d gl=%0d depth=%0d",test_id,result,cycles,tx,inner,rounds,steps,hashes,ops,peak);
            $fflush();
            if (done!==1 || result!==expected || accepted!==(expected==0))
                $fatal(1,"expected %0d state=%0d left=%0d",expected,dut.state,dut.bytes_left);
            if (expected>=90 && test_id!=13 && inner!=0) $fatal(1,"bad evidence submitted");
            if (test_id==13 && inner!=48) $fatal(1,"trusted proof byte");
            if (expected==0 || expected==60 || expected==62) begin
                if (inner<48 || rounds!=155) $fatal(1,"bad statement");
            end
            if (expected==0) begin
                if (tx!=limit || inner!=191464 || steps!=want_steps || hashes!=6652 ||
                    ops!=want_ops || peak!=8) $fatal(1,"ISA counters");
                passed=passed+1;
            end
            valid=1;last=1;data=255;trusted=1;
            repeat (4) begin
                @(negedge clk);
                if (!done || ready || result!==expected || accepted!==(expected==0)) $fatal(1,"terminal");
            end
            cases=cases+1;
        end
    endtask
    integer k;
    initial begin
        load_pair("profile.pair","profile.direct",270336);
        for(k=0;k<191416;k=k+1) other[k]=stream[begin_proof+k];
        run(1,-1,0,-1,90,0,0);
        run(2,-1,128,-1,90,0,0);
        run(3,0,-1,-1,91,0,0);
        run(4,24,-1,-1,91,0,0);
        run(5,60,-1,-1,91,0,0);
        run(6,128+64,-1,-1,92,0,0);
        if ($test$plusargs("short")) begin
            $display("PAIR_SHORT_PASS");
            $finish;
        end
        run(7,-1,-1,256,71,0,0);
        run(8,256,-1,-1,93,0,0);
        run(9,begin_proof-1,-1,-1,93,0,0);
        run(10,begin_proof,-1,-1,60,0,0);
        load_pair("budget.pair","budget.direct",287720);
        run(11,begin_proof,-1,-1,60,0,0);
        load_pair("rank.pair","rank.direct",335284);
        run(12,-2,-1,-1,62,0,0);
        run(13,-1,begin_proof,-1,90,0,0);
        if ($test$plusargs("early")) begin
            $display("PAIR_EARLY_PASS");
            $finish;
        end else begin
            load_pair("stream.pair","stream.direct",346968);
            run(14,-1,-1,-1,0,22757860,119133);
            load_pair("rank.pair","rank.direct",335284);
            run(15,-1,-1,-1,0,22760405,119177);
            load_pair("budget.pair","budget.direct",287720);
            run(16,-1,-1,-1,0,22755875,119039);
            load_pair("profile.pair","profile.direct",270336);
            run(17,-1,-1,-1,0,22761068,119291);
            if (cases!=17 || passed!=4) $fatal(1,"case count");
            $display("PAIR_SIM_PASS accepted=4 rejected=13");
            $finish;
        end
    end
endmodule
