// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Icarus-only independent oracle. Replace the ROM and scratch cells of a
// simulation instance, never the images used to generate the dry bitstreams.
module tb_slots;
    reg clk=0, reset=1;
    wire ready,done,accepted;
    wire [7:0] result;
    om_stream dut(clk,reset,1'b0,8'b0,1'b0,ready,done,accepted,result);
    always #5 clk=!clk;
    integer cases=0;
    localparam [63:0] POISON = 64'hfacedead_fadebaad;
    localparam [63:0] P = 64'hffffffff_00000001;
    function automatic [47:0] inst(input [7:0] op,input [12:0] d,a,b);
        inst={1'b0,op,d,a,b};
    endfunction
    // Count positive edges from instruction issue to actual EXEC dispatch.
    // The following edge performs the class-dependent action.
    integer age;
    function automatic integer dispatch(input [7:0] op);
        case (op)
            60,62,64,88: dispatch=2;
            2,36,42: dispatch=4;
            43,63,74,77,78,86,87: dispatch=5;
            13,14,16,17,19,61,79,81,83,84,85: dispatch=6;
            default: dispatch=7;
        endcase
    endfunction
    always @(posedge clk) begin
        if (reset || dut.state==dut.ISSUE) age=0;
        else age=age+1;
        if (!reset && dut.state==dut.EXEC && age!=dispatch(dut.op))
            $fatal(1,"dispatch op %d age=%d",dut.op,age);
    end
    task automatic prime(input [63:0] a,b);
        integer i;
        begin
            @(negedge clk);
            reset=1;
            repeat (3) @(negedge clk);
            if (done || accepted || ready) $fatal(1,"reset");
            for (i=0;i<10;i=i+1) dut.code[i]=inst(255,0,0,0);
            dut.ram[100]=~a; dut.ram[101]=~b;
            dut.ram[102]=a;  dut.ram[103]=b;
            dut.ram[104]=45; dut.ram[105]=46;
            dut.ram[106]=POISON; dut.ram[107]=POISON;
            dut.ram[108]=POISON; dut.ram[109]=POISON;
            // Deliberately give every fast class stale operands and flags.
            dut.code[0]=inst(10,120,100,101);
            dut.code[2]=inst(63,0,104,0);
            dut.code[3]=inst(63,0,105,0);
            reset=0;
        end
    endtask
    task automatic finish_case(input [7:0] expected, input integer dest, input [63:0] value);
        integer n,writes;
        begin
            writes=0;n=0;
            while (done!==1'b1 && n<200) begin
                @(negedge clk);n=n+1;
                if (dut.wr===1'b1 && dut.waddr!==120) begin
                    writes=writes+1;
                    if (dut.waddr!==dest[12:0] || dut.wdata!==value)
                        $fatal(1,"case %0d incorrect commit %d,%h expected %d,%h",cases,dut.waddr,dut.wdata,dest,value);
                end
                if (accepted!==0 || ready!==0) $fatal(1,"handshake %d",cases);
            end
            if (done!==1 || result!==expected || writes!==(dest==0 ? 0 : 1))
                $fatal(1,"case %0d status %d expected %d writes=%d",cases,result,expected,writes);
            if (dest!=0 && dut.ram[dest]!==value) $fatal(1,"case %0d stale register",cases);
            if (dest==0 && dut.ram[106]!==POISON) $fatal(1,"case %0d side effect",cases);
            cases=cases+1;
        end
    endtask
    task automatic check(input [7:0] op,input [63:0] a,b,answer,input integer dest,input [7:0] rc);
        begin
            prime(a,b);
            dut.code[1]=inst(op,106,102,103);
            finish_case(rc,dest,answer);
        end
    endtask
    task automatic series(input [63:0] a,b);
        begin
            check(2,a,b,a,106,45);
            check(10,a,b,a+b,106,45);
            check(11,a,b,a-b,106,45);
            check(16,a,b,a&b,106,45);
            check(17,a,b,a|b,106,45);
            check(19,a,b,a==0,106,45);
            check(30,a,b,a==b,106,45);
            check(31,a,b,a!=b,106,45);
            check(32,a,b,a<b,106,45);
            check(33,a,b,a<=b,106,45);
            check(34,a,b,a>b,106,45);
            check(36,a,b,a[7:0],106,45);
            check(20,a,63,a<<63,106,45);
            check(21,a,9,a>>9,106,45);
            check(13,a,32,a/32,106,45);
            check(14,a,256,a%256,106,45);
        end
    endtask
    initial begin
        series(0,0);series(1,0);series(0,1);series(POISON,POISON);
        series(64'hffffffff,1);series(~64'd0,1);
        series(64'h11223344fedcba98,64'h1122334500000000);
        check(12,65535,65535,64'd65535*65535,106,45);
        check(12,65536,1,0,0,82);
        check(13,1,0,0,0,82);check(13,1,3,0,0,82);
        check(14,1,3,0,0,82);check(14,1,0,0,0,82);
        check(20,1,64,0,0,82);check(21,1,64,0,0,82);
        check(42,2,1,46,106,45);check(43,3,POISON+1,POISON+1,109,45);
        check(74,0,0,0,0,82);check(74,1,0,0,0,45);
        check(77,63,0,0,0,45);check(77,64,0,0,0,82);
        check(78,255,0,0,0,45);check(78,256,0,0,0,82);
        check(79,1,2,0,0,45);check(79,2,2,0,0,82);
        check(81,1,2,0,0,45);check(81,3,2,0,0,82);
        check(83,P-1,1,0,106,45);check(84,0,1,P-1,106,45);
        check(85,P-1,P-1,1,106,45);check(83,P,1,0,0,82);
        check(86,257,0,0,0,82);
        check(87,0,0,0,0,82);check(87,2849,0,0,0,82);
        check(88,0,0,0,0,71);check(255,0,0,0,0,82);
        prime(1,0);dut.code[1]=inst(60,3,0,0);finish_case(46,0,0);
        prime(0,1);dut.code[1]=inst(61,3,102,2);finish_case(45,0,0);
        prime(1,0);dut.code[1]=inst(61,3,102,2);finish_case(46,0,0);
        prime(1,0);dut.code[1]=inst(64,106,4,0);dut.code[4]=inst(63,0,105,0);
        finish_case(45,106,46);
        prime(1,0);dut.code[1]=inst(64,0,4,0);dut.code[4]=inst(62,0,0,0);
        finish_case(45,0,0);
        prime(1,0);dut.code[1]=inst(64,106,4,0);dut.code[4]=inst(62,0,0,0);
        finish_case(82,0,0);
        prime(1,0);dut.code[1]=inst(64,0,4,0);dut.code[4]=inst(63,0,105,0);
        finish_case(82,0,0);
        $display("SLOT_ORACLE_PASS cases=%0d",cases);
        $finish;
    end
endmodule
