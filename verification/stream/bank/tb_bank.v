// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Independent transport oracle. Headers are never driven into the design.
// Compare its own first 48 inner transfers against a separate native run.
`timescale 1ns/1ps
module tb_bank;
    reg clk=0, reset=1, valid=0, last=0;
    reg [7:0] data=0;
    wire ready,done,accepted;
    wire [7:0] result;
    wire [2:0] slot;
    om_bank dut(clk,reset,valid,data,last,ready,done,accepted,result,slot);
    always #5 clk=!clk;
    reg [7:0] raw [0:786431];
    reg [7:0] limbs [0:47];
    integer n,fd,sz,count,which,sel;
    task automatic load_record;
        input [8*64-1:0] path;
        input [8*64-1:0] header;
        begin
            fd=$fopen(path,"rb");
            if (fd==0) $fatal(1,"open record");
            n=$fread(raw,fd);
            if (n<=128+191416 || n>=524288+191416 || $fgetc(fd)!=-1)
                $fatal(1,"record length");
            $fclose(fd);
            sz=n-191416;
            fd=$fopen(header,"rb");
            if (fd==0) $fatal(1,"open words");
            count=$fread(limbs,fd);
            if (count!=48 || $fgetc(fd)!=-1) $fatal(1,"statement length");
            $fclose(fd);
        end
    endtask
    task automatic clear;
        begin
            valid=0; reset=1; last=0; data=0;
            repeat (3) @(posedge clk);
            @(negedge clk);
            if (done!==0 || accepted!==0 || ready!==0 || result!==255)
                $fatal(1,"reset");
            reset=0;
        end
    endtask
    task automatic invalid;
        input [7:0] id;
        input marker;
        begin
            clear();
            valid=1; data=id; last=marker;
            @(posedge clk);
            if (ready!==1) $fatal(1,"selector stalled");
            @(negedge clk);
            if (done!==1 || accepted!==0 || result!==94 || ready!==0)
                $fatal(1,"selector %0d last %0d",id,marker);
        end
    endtask
    task automatic feed;
        input [2:0] id;
        input integer flip,ending,abort_at;
        input [7:0] expected;
        integer cycles,tx,inner,hashes,steps,ops,peak;
        begin
            clear();
            cycles=0; tx=0; inner=0; hashes=0; steps=0; ops=0; peak=0;
            while (!done && cycles<240000000 && tx!=abort_at) begin
                if (!valid && tx<=n && (cycles&7)!=1) begin
                    valid=1; last=tx==ending;
                    if (tx==0) data={5'd0,id};
                    else data=raw[tx-1] ^ (tx==flip ? 8'h01 : 8'h00);
                end
                @(posedge clk);
                if (accepted || (tx>0 && slot!==id)) $fatal(1,"early accept or wrong slot");
                if (dut.drive && dut.core_ready) begin
                    if (inner<48 && limbs[inner]!==dut.byte_in)
                        $fatal(1,"statement mismatch at %0d",inner);
                    if (inner<48 && tx!=sz+1) $fatal(1,"early or late prefix");
                    if (inner>=48 && (tx!=sz+1+inner-48 || !valid || !ready ||
                        dut.byte_in!==data)) $fatal(1,"input skew");
                    inner=inner+1;
                end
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
            if (abort_at>=0) begin
                if (tx!=abort_at || done || accepted) $fatal(1,"premature end");
                clear();
                $display("RESET tx=%0d inner=%0d",tx,inner);
            end else begin
                $display("BANK %0d slot=%0d rc=%0d cycles=%0d tx=%0d inner=%0d steps=%0d sha=%0d gl=%0d depth=%0d",which,slot,result,cycles,tx,inner,steps,hashes,ops,peak);
                $fflush();
                if (done!==1 || result!==expected || accepted!==(expected==0) || slot!==id)
                    $fatal(1,"expected %0d got %0d",expected,result);
                if ((expected==93 || ending<=sz) && inner!=0) $fatal(1,"unverified input");
                if (expected==0 && (inner!=191464 || tx!=n+1 || hashes!=6652 ||
                    peak!=8 || !dut.core.sealed || !dut.core.complete))
                    $fatal(1,"incomplete replay");
                valid=1; last=1; data=255;
                repeat (4) begin
                    @(negedge clk);
                    if (!done || ready || result!==expected || accepted!==(expected==0) || slot!==id)
                        $fatal(1,"terminal");
                end
            end
        end
    endtask
    initial begin
        @(negedge clk);
        if ($test$plusargs("short")) begin
            for (sel=0;sel<256;sel=sel+1) begin
                if (sel>=8) invalid(sel[7:0],0);
                invalid(sel[7:0],1);
            end
            load_record("budget.record","budget.header");
            which=20; feed(0,-1,2,-1,71);
            which=21; feed(0,-1,n,1025,0);
            which=22; feed(0,-1,254,-1,71);
            $display("BANK_SHORT_PASS invalid_selectors=504 malformed_slabs=2 resets=1");
        end else begin
            if (!$value$plusargs("test=%d",which)) $fatal(1,"test number");
            case (which)
                0: load_record("budget.record","budget.header");
                1: load_record("profile.record","profile.header");
                2: load_record("rank.record","rank.header");
                3: load_record("stream.record","stream.header");
                4: load_record("timing.record","timing.header");
                5: load_record("cover.record","cover.header");
                6: load_record("a.record","a.header");
                7: load_record("b.record","b.header");
                12: load_record("swap.record","a.header");
                default: load_record("b.record","b.header");
            endcase
            case (which)
                0,1,2,3,4,5,6,7: begin
                    if (which==7) feed(7,-1,n,sz+1050,0);
                    feed(which[2:0],-1,n,-1,0);
                end
                8:  feed(7,1,n,-1,93);
                9:  feed(7,sz,n,-1,93);
                10: feed(7,129,n,-1,93);
                11: feed(7,sz+1,n,-1,60);
                12: feed(6,-1,n,-1,62);
                13: feed(7,-1,sz+17,-1,71);
                14: feed(7,n,n,-1,64);
                15: feed(7,-1,n+1,-1,71);
                16: feed(7,-1,sz,-1,71);
                17: feed(6,-1,n,-1,93);
                default: $fatal(1,"unknown case");
            endcase
            $display("BANK_CASE_PASS %0d",which);
        end
        $finish;
    end
endmodule
