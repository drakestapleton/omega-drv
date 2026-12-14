// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Independent HDL stimulus and assertions. No board interface.
`timescale 1ns/1ps
module tb_profile;
    localparam integer CERT = 96176;
    localparam integer SIZE = 287592;
    reg [7:0] data [0:SIZE-1];
    reg clk=0, reset=1, valid=0, last=0;
    reg [7:0] octet=0;
    wire ready,done,accepted,digest_ok,relation_ok;
    om_receipt dut(clk,reset,valid,octet,last,ready,done,accepted,digest_ok,relation_ok);
    always #5 clk = !clk;

    integer fd,n;
    task automatic prepare;
        begin
            @(negedge clk); reset=1; valid=0; last=0; octet=0;
            repeat(4) @(negedge clk);
            if (done !== 0 || accepted !== 0 || ready !== 0)
                $fatal(1,"unclean reset");
            reset=0;
        end
    endtask

    // A source may hold its next byte through backpressure.
    task automatic play(input integer which, input integer amount, input integer flip,
                        input bit omit_last, input [2:0] expected);
        integer pos,cycles;
        reg fire;
        begin
            prepare();
            pos=0; cycles=0;
            while (!done && cycles < 2000000) begin
                valid = (pos < amount) && (cycles % 47 != 1);
                last = !omit_last && (pos == amount-1);
                octet = pos < amount ? data[pos] ^ ((pos == flip) ? 8'h01 : 8'h00) : 8'h00;
                @(posedge clk);
                fire = ready && valid;
                @(negedge clk);
                if (fire) pos=pos+1;
                cycles=cycles+1;
            end
            if (!done || pos != amount || {accepted,digest_ok,relation_ok} !== expected) begin
                $display("case=%0d pos=%0d cycles=%0d state=%b expected=%b",which,pos,cycles,
                         {accepted,digest_ok,relation_ok},expected);
                $fatal(1,"verdict");
            end
            valid=1; last=1; octet=8'h55;
            repeat(3) @(negedge clk);
            if (ready !== 0 || done !== 1 || {accepted,digest_ok,relation_ok} !== expected)
                $fatal(1,"verdict changed without reset");
            $display("CASE %0d bytes=%0d cycles=%0d accept=%b sha=%b field=%b",which,pos,cycles,accepted,digest_ok,relation_ok);
        end
    endtask

    initial begin
        fd=$fopen("pair.bin","rb");
        if (fd == 0) $fatal(1,"missing profile");
        n=$fread(data,fd);
        if (n!=SIZE || $fgetc(fd)!=-1) $fatal(1,"bad size");
        $fclose(fd);
        prepare();
        // Reset with a partly full compression pipeline.
        valid=1; repeat(96) @(negedge clk);
        play(0, SIZE, -1, 0, 3'b111);
        play(1, 1, -1, 0, 3'b000);
        play(2, CERT, -1, 0, 3'b000);
        play(3, SIZE, 13, 0, 3'b001);
        play(4, SIZE, CERT+128, 0, 3'b000);
        play(5, SIZE, SIZE-1, 0, 3'b001);
        play(6, SIZE, -1, 1, 3'b000);
        play(7, SIZE, -1, 0, 3'b111);
        $display("PROFILE_SIM_PASS accepted=2 rejected=6");
        $finish;
    end
endmodule
