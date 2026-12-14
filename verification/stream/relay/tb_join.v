// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Differential oracle for a delayed byte count and two hash schedulers.
// The parent uses its original counter and combinational ready signals.
// Exercise full blocks, a short fabricated slab with an invalid payload,
// reset in flight, stalled ingress, early last and untrusted source changes.
`timescale 1ns/1ps
module tb_join;
    reg clk=0, reset=1, trusted=0, valid=0, last=0;
    reg [7:0] data=0;
    wire ready,done,accepted,r0,d0,a0;
    wire [7:0] result,y0;
    om_pair trial(clk,reset,trusted,valid,data,last,ready,done,accepted,result);
    base_pair base(clk,reset,trusted,valid,data,last,r0,d0,a0,y0);
    always #5 clk=!clk;

    reg [7:0] slab [0:1023];
    integer fd,n,i,k,tx,age,runs=0,cycles=0,issues=0,prefixes=0,ends=0,blocks=0;
    reg pending;
    reg [255:0] captured;
    task automatic check_cycle;
        begin
            cycles=cycles+1;
            if ({ready,done,accepted,result}!=={r0,d0,a0,y0} ||
                {trial.state,trial.full,trial.tag_issue,trial.pay_issue} !==
                {base.state,base.full,base.tag_issue,base.pay_issue})
                $fatal(1,"wire mismatch run=%d tx=%d",runs,tx);
            if ({trial.tag_go,trial.pay_go,trial.tag_done,trial.pay_done} !==
                {base.tag_go,base.pay_go,base.tag_done,base.pay_done} ||
                trial.pay.reading!==(base.pay.state==0) ||
                trial.tagged_file.reading!==(base.tagged_file.state==0))
                $fatal(1,"ready mismatch run=%d tx=%d",runs,tx);
            if ({trial.pay.count,trial.pay.pos,trial.pay.buf512,
                 trial.tagged_file.count,trial.tagged_file.pos,trial.tagged_file.buf512} !==
                {base.pay.count,base.pay.pos,base.pay.buf512,
                 base.tagged_file.count,base.tagged_file.pos,base.tagged_file.buf512})
                $fatal(1,"buffer mismatch");
            if (trial.tag_digest!==base.tag_digest || trial.pay_digest!==base.pay_digest)
                $fatal(1,"hash mismatch");
            if ({trial.rdy,trial.drive,trial.halt}!=={base.rdy,base.drive,base.halt})
                $fatal(1,"inner mismatch");
            if (trial.state==14 && trial.rdy) begin
                if (trial.advance || trial.idx!==base.idx || trial.byte_in!==base.byte_in)
                    $fatal(1,"prefix mismatch");
                prefixes=prefixes+1;
            end
            if (trial.state==8 && trial.hash_equal!==(&base.match_hash))
                $fatal(1,"reduction mismatch");
            if (trial.tag_issue && {trial.hash_data,trial.good_end} !==
                {base.hash_data,base.good_end}) $fatal(1,"octet mismatch");
            if (trial.pay_issue!==pending || (trial.body_take && trial.pay_issue))
                $fatal(1,"missing bubble");
            pending=trial.body_take;
            if (trial.state==5 || trial.state==6 || trial.state==7 || trial.pay_issue) begin
                if (trial.bytes_left!==base.bytes_left+{19'b0,trial.pay_issue})
                    $fatal(1,"count mismatch run=%d tx=%d",runs,tx);
            end
            if (trial.pay_issue) begin
                issues=issues+1;
                if (trial.good_end) ends=ends+1;
            end
            if (trial.pay.state==3 || trial.tagged_file.state==3) blocks=blocks+1;
        end
    endtask
    task automatic check_input;
        input integer limit,early,swap,expected;
        begin
            @(negedge clk);
            reset=1; valid=0; trusted=0; last=0; data=0; pending=0;
            repeat(3) @(posedge clk);
            @(negedge clk);
            if (ready || done || accepted) $fatal(1,"reset");
            reset=0; age=0; tx=0;
            while (!done && age<limit && !(expected==-1 && trial.state==15)) begin
                if (!valid && tx<1024 && (age%11)!=4 && (age%13)!=0) begin
                    valid=1; data=slab[tx]; trusted=(tx<128)^(tx==swap); last=(tx==early);
                end
                @(posedge clk);
                check_cycle();
                if (valid && ready) begin
                    tx=tx+1;
                    @(negedge clk);
                    valid=0;
                end else @(negedge clk);
                age=age+1;
            end
            if (expected==-1) begin
                if (done || trial.state!=15 || base.state!=15 || tx!=448 || prefixes!=48)
                    $fatal(1,"missing hash acceptance");
            end else if (expected==0) begin
                if (done || tx<=256 || trial.state!=6) $fatal(1,"no active body at reset");
            end else begin
                if (!done || accepted || result!==expected[7:0]) $fatal(1,"result %h",result);
                repeat(4) begin @(posedge clk); check_cycle(); end
            end
            runs=runs+1;
        end
    endtask

    initial begin
        fd=$fopen("profile.pair","rb");
        if (!fd) $fatal(1,"missing input");
        n=$fread(slab,fd);
        $fclose(fd);
        if (n!=1024) $fatal(1,"short input");
        check_input(2600,-1,-1,0);
        check_input(5200,337,-1,71);
        check_input(5200,-1,388,90);
        // Minimum nonempty name, level, expression and declaration sections.
        // Preserve the magic, replace the counts in both copies of the header.
        // Vary the aligned blob so hashing ends at several padding boundaries.
        for (k=0;k<5;k=k+1) begin
            for (i=32;i<60;i=i+1) slab[i]=0;
            slab[32]=1; slab[36]=1; slab[44]=1; slab[52]=1;
            slab[48]=k*8;
            for (i=0;i<128;i=i+1) slab[i+128]=slab[i];
            check_input(12000,-1,-1,93);
        end
        // Capture only the reference payload digest. That hash excludes
        // both headers. Re-submit the identical payload with the correct
        // digest in both copies. Compare all 48 prefix bytes and stop before proof input.
        @(negedge clk);
        captured=base.pay_digest;
        for (i=0;i<32;i=i+1) begin
            slab[96+i]=captured[255-8*i -: 8];
            slab[224+i]=slab[96+i];
        end
        check_input(60000,-1,-1,-1);
        if (issues<992 || blocks<40 || ends!=6) $fatal(1,"coverage");
        $display("JOIN_PASS runs=%0d cycles=%0d issues=%0d ends=%0d blocks=%0d prefix=%0d",
            runs,cycles,issues,ends,blocks,prefixes);
        $finish;
    end
endmodule
