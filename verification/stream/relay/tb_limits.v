// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Independent input-port test. Compare the standard and enlarged profiles
// before either one can consume a byte beyond the 128-byte trusted header.
`timescale 1ns/1ps
module tb_limits;
    reg clk=0, reset=1, valid=0;
    reg [7:0] data=0;
    wire wr,wd,wa,nr,nd,na;
    wire [7:0] wy,ny;
    om_pair wide(clk,reset,1'b1,valid,data,1'b0,wr,wd,wa,wy);
    narrow_pair regular(clk,reset,1'b1,valid,data,1'b0,nr,nd,na,ny);
    always #5 clk=!clk;
    reg [7:0] header [0:127];
    reg [31:0] lists,blob;
    reg [39:0] wanted;
    integer ref_n,ref_w,src,n,tx,k,i,age,runs=0,narrow_hits=0,wide_hits=0;

    task automatic run;
        begin
            @(negedge clk); reset=1; valid=0; data=0;
            for (i=0;i<4;i=i+1) begin
                header[40+i]=lists[8*i+:8];
                header[48+i]=blob[8*i+:8];
            end
            repeat(3) @(posedge clk);
            @(negedge clk);
            if (wr || wd || wa || nr || nd || na) $fatal(1,"bad reset");
            reset=0; tx=0; age=0;
            while (tx<128 && age<600) begin
                valid=1;
                data=header[tx];
                @(posedge clk);
                if (wr!==nr || wd || nd) $fatal(1,"divergence in EXPECT");
                if (wr) tx=tx+1;
                @(negedge clk);
                age=age+1;
            end
            valid=0;
            repeat(16) @(posedge clk);
            @(negedge clk);
            if (tx!=128 || wa || na || regular.size!==wanted || wide.size!==wanted)
                $fatal(1,"size at case %d",runs);
            if (ref_n==1) begin
                if (nd || !nr || regular.state!=5 || {20'd0,regular.bytes_left}!==wanted)
                    $fatal(1,"standard admission case %d",runs);
                narrow_hits=narrow_hits+1;
            end else if (!nd || nr || ny!==91) $fatal(1,"standard rejection case %d",runs);
            if (ref_w==1) begin
                if (wd || !wr || wide.state!=5 || {17'd0,wide.bytes_left}!==wanted)
                    $fatal(1,"wide admission case %d",runs);
                wide_hits=wide_hits+1;
            end else if (!wd || wr || wy!==91) $fatal(1,"wide rejection case %d",runs);
            runs=runs+1;
        end
    endtask
    initial begin
        src=$fopen("profile.pair","rb");
        if (!src) $fatal(1,"missing header");
        n=$fread(header,src);
        $fclose(src);
        if (n!=128) $fatal(1,"incomplete header");
        for (k=32;k<60;k=k+1) header[k]=0;
        header[32]=1; header[36]=1; header[44]=1; header[52]=1;
        src=$fopen("cap.D","r");
        if (!src) $fatal(1,"missing vectors");
        for (k=0;k<20;k=k+1) begin
            n=$fscanf(src,"%d %d %d %d %d\n",lists,blob,wanted,ref_n,ref_w);
            if (n!=5) $fatal(1,"bad vector");
            run();
        end
        if ($fgetc(src)!=-1) $fatal(1,"extra vectors");
        $fclose(src);
        $display("LIMITS_PASS inputs=%0d standard=%0d wide=%0d",runs,narrow_hits,wide_hits);
        $finish;
    end
endmodule
