// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Independent Icarus oracle. Compare against the frozen parent's stream
// controller on every cycle, including the committed value and address.
// ROM and scratch overrides are confined to these two simulator instances.
`timescale 1ns/1ps
module tb_relay;
    reg clk=0,reset=1;
    wire ready,done,accepted,pr,pd,pa;
    wire [7:0] result,presult;
    om_stream trial(clk,reset,1'b0,8'b0,1'b0,ready,done,accepted,result);
    original refdut(clk,reset,1'b0,8'b0,1'b0,pr,pd,pa,presult);
    always #5 clk=!clk;
    integer issues=0,runs=0,addresses=0,absorbed=0,returned=0;
    integer writes,hashes;
    function automatic [47:0] inst(input [7:0] op,input [12:0] d,a,b);
        inst={1'b0,op,d,a,b};
    endfunction
    task automatic put_ins(input integer pos,input [47:0] word);
        begin trial.code[pos]=word; refdut.code[pos]=word; end
    endtask
    task automatic put_word(input [12:0] addr,input [63:0] word);
        begin trial.ram[addr]=word; refdut.ram[addr]=word; end
    endtask
    task automatic initialize;
        integer i;
        begin
            @(negedge clk);reset=1;repeat(3) @(negedge clk);
            for(i=0;i<16;i=i+1) put_ins(i,inst(255,0,0,0));
            for(i=0;i<256;i=i+1) put_word(48+i,{56'h1257ff587a151e,i[7:0]});
            for(i=0;i<32;i=i+1) put_word(16+i,64'hda7a);
            put_word(400,45);
            writes=0;hashes=0;
        end
    endtask
    task automatic tick;
        begin
            @(negedge clk);
            if ({trial.pc,trial.state,ready,done,accepted,result,trial.wr} !==
                {refdut.pc,refdut.state,pr,pd,pa,presult,refdut.wr})
                $fatal(1,"control mismatch at run %d",runs);
            if (trial.phase!==(47'd1 << refdut.state))
                $fatal(1,"phase mismatch at run %d",runs);
            if (trial.issue_gl!==refdut.issue_gl) $fatal(1,"field issue at run %d",runs);
            if (trial.issue_gl) begin
                issues=issues+1;
                if ({trial.gl_op,trial.a,trial.b}!=={refdut.gl_op,refdut.a,refdut.b})
                    $fatal(1,"field operands at run %d",runs);
            end
            if (trial.wr) begin
                writes=writes+1;
                if ((^trial.wdata)===1'bx || (^trial.waddr)===1'bx ||
                    {trial.waddr,trial.wdata}!=={refdut.waddr,refdut.wdata})
                    $fatal(1,"commit mismatch at run %d address %d",runs,trial.waddr);
            end
            if (trial.state==trial.LD2) begin
                if (trial.loaded!==refdut.rdata || (^trial.loaded)===1'bx)
                    $fatal(1,"indexed read mismatch at run %d",runs);
                addresses=addresses+1;
            end
            if (trial.state==trial.H_START) begin
                if (trial.hbuffer!==refdut.hbuffer || (^trial.hbuffer)===1'bx)
                    $fatal(1,"block mismatch at run %d",runs);
                absorbed=absorbed+1;
            end
            if (trial.state==trial.H_PUT) begin
                if (trial.hvalue!==refdut.hvalue || (^trial.hvalue)===1'bx)
                    $fatal(1,"digest mismatch at run %d",runs);
                hashes=hashes+1;
                returned=returned+1;
            end
        end
    endtask
    task automatic finish(input [7:0] rc,input integer num,octets);
        integer n;
        begin
            reset=0;n=0;
            while(done!==1'b1 && n<9000) begin tick();n=n+1;end
            if (done!==1'b1 || result!==rc || accepted!==0 || writes!=num || hashes!=octets)
                $fatal(1,"state mismatch rc=%d writes=%d octets=%d",result,writes,hashes);
            runs=runs+1;
        end
    endtask
    // First write the subscript at runtime. Read back the loaded value
    // immediately. This includes wrapping and an aliased destination.
    task automatic load_case(input [12:0] base,subscript,addr,dest);
        begin
            initialize();
            put_word(401,{51'h12345,subscript});
            put_word(402,64'hfeed_face_77aa_5555);
            put_word(403,64'hfeed_face_77aa_4444);
            put_word(addr,64'hfd42_9ea4_0102_0304);
            put_ins(0,inst(2,402,401,0));
            put_ins(1,inst(42,dest,402,base));
            put_ins(2,inst(2,403,dest,0));
            put_ins(3,inst(63,0,400,0));
            finish(45,3,0);
            if (trial.ram[403]!==64'hfd42_9ea4_0102_0304) $fatal(1,"read after load");
        end
    endtask
    task automatic hash_case(input integer bytes);
        begin
            initialize();put_word(401,bytes);put_word(402,3);
            put_ins(0,inst(86,0,401,0));put_ins(1,inst(86,0,402,0));
            put_ins(2,inst(63,0,400,0));
            if (bytes>256) finish(82,0,0);
            else finish(45,64,64);
        end
    endtask
    // A partial block or digest left in the unreset datapath must never
    // affect the next complete operation after a synchronous reset.
    task automatic cut_case(input [5:0] phase);
        integer n;
        begin
            initialize();put_word(401,55);put_ins(0,inst(86,0,401,0));
            reset=0;n=0;
            while(trial.state!==phase && n<2500) begin tick();n=n+1;end
            if (trial.state!==phase) $fatal(1,"phase not reached");
            reset=1;hash_case(56);
        end
    endtask
    // Compare the issue edge and every operand against the frozen core.
    // Each result feeds the next operation. Reject noncanonical inputs.
    localparam [63:0] MODULUS = 64'hffff_ffff_0000_0001;
    task automatic chain(input [63:0] x,y, input [7:0] status);
        begin
            initialize();
            put_word(401,x); put_word(402,y);
            put_ins(0,inst(83,403,401,402));
            put_ins(1,inst(84,404,403,402));
            put_ins(2,inst(85,405,404,401));
            put_ins(3,inst(63,0,400,0));
            finish(status,status==45 ? 3 : 0,0);
            if (status==45 && trial.ram[404]!==x) $fatal(1,"add and subtract did not restore");
        end
    endtask
    // Just one reset edge, including when the SHA or field engine is live.
    task automatic break_op(input [5:0] pos);
        integer n;
        begin
            initialize(); put_word(401,55); put_word(402,3);
            put_ins(0,inst(pos==trial.WAIT_GL ? 85 : 86,405,401,402));
            reset=0; n=0;
            while(trial.state!==pos && n<3000) begin tick();n=n+1;end
            if (trial.state!==pos) $fatal(1,"reset phase not reached");
            reset=1; @(negedge clk);
            writes=0; hashes=0;
            put_ins(0,inst(86,0,402,0)); put_ins(1,inst(85,405,401,402));
            put_ins(2,inst(63,0,400,0));
            finish(45,33,32);
        end
    endtask
    initial begin
        chain(0,0,45);chain(1,1,45);
        chain(MODULUS-1,1,45);chain(MODULUS-1,MODULUS-1,45);
        chain(64'h0123_4567_89ab_cdef,64'h8299_ac06_9bcb_265e,45);
        chain(MODULUS,3,82);chain(3,MODULUS,82);
        break_op(trial.WAIT_GL); break_op(trial.H_BYTE);
        break_op(trial.H_START); break_op(trial.H_WAIT);
        break_op(trial.H_LOAD); break_op(trial.H_PUT);
        load_case(700,0,700,404);
        load_case(8191,1,0,404);
        load_case(0,8191,8191,8191);
        load_case(8191,8191,8190,402);
        load_case(3000,507,3507,3507);
        hash_case(0);hash_case(1);hash_case(3);
        hash_case(55);hash_case(56);hash_case(63);hash_case(64);
        hash_case(119);hash_case(120);hash_case(127);hash_case(128);
        hash_case(183);hash_case(184);hash_case(191);hash_case(192);
        hash_case(247);hash_case(248);hash_case(255);hash_case(256);hash_case(257);
        cut_case(trial.H_GAP);cut_case(trial.H_BYTE);cut_case(trial.H_TAKE);
        cut_case(trial.H_LOAD);cut_case(trial.H_PUT);
        $display("RELAY_PASS runs=%0d reads=%0d blocks=%0d digest_bytes=%0d field_issues=%0d",runs,addresses,absorbed,returned,issues);
        $finish;
    end
endmodule
