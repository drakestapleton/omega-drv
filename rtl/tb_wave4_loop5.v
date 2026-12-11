// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Dual-Simulator (Icarus Verilog + Verilator) Self-Checking Testbench for Wave 4 Loop 5
// Verifies Block A (INV-1..9 Aegis, 4-cycle), Block B (exit_pool_core, 4-cycle),
// and Block C (Pipelined Goldilocks F_p add/sub/mul ALU, 21-cycle fixed latency, throughput 1/clk).
`timescale 1ns/1ps

module tb_wave4_loop5;
    localparam [63:0] P   = 64'hffffffff00000001;
    localparam [63:0] CAP = 64'h4f4d415030314341;

    reg clk = 0;
    always #2.5 clk = ~clk; // 200 MHz clock!
    reg rst_n = 0;

    // --- Block A signals ---
    reg         a_vin = 0, a_us = 0;
    reg  [63:0] a_cap = 0, a_dma = 0;
    reg  [31:0] a_mmio = 0, a_dlen = 0, a_nr = 0, a_sm = 0;
    reg  [7:0]  a_cmd = 0;
    wire        a_vout, a_grant;
    wire [7:0]  a_scmd, a_fault;
    om_block_a_aegis dut_a (
        .clk(clk), .rst_n(rst_n), .valid_in(a_vin),
        .cap_token_i(a_cap), .mmio_off_i(a_mmio), .dma_iova_i(a_dma), .dma_len_i(a_dlen),
        .nregs_i(a_nr), .smem_bytes_i(a_sm), .uses_smem_i(a_us), .cmd_i(a_cmd),
        .valid_out(a_vout), .mmio_grant_o(a_grant), .safe_cmd_o(a_scmd), .fault_code_o(a_fault)
    );

    // --- Block B signals ---
    reg         b_vin = 0;
    reg  [31:0] b_rtt = 0, b_util = 0, b_loss = 0, b_mcost = 0, b_mloss = 0;
    reg  [1:0]  b_tier = 0;
    wire        b_vout, b_admit;
    wire [31:0] b_cost;
    om_block_b_exit_pool dut_b (
        .clk(clk), .rst_n(rst_n), .valid_in(b_vin),
        .rtt_us_i(b_rtt), .util_bps_i(b_util), .loss_bps_i(b_loss), .cap_tier_i(b_tier),
        .max_cost_i(b_mcost), .max_loss_i(b_mloss),
        .valid_out(b_vout), .cost_o(b_cost), .admit_o(b_admit)
    );

    // --- Block C signals ---
    reg         c_vin = 0;
    reg  [1:0]  c_op = 0;
    reg  [63:0] c_a = 0, c_b = 0;
    wire        c_vout;
    wire [63:0] c_res;
    om_block_c_goldilocks_alu dut_c (
        .clk(clk), .rst_n(rst_n), .valid_in(c_vin),
        .op_i(c_op), .a_i(c_a), .b_i(c_b),
        .valid_out(c_vout), .res_o(c_res)
    );

    // Exact 128-bit Goldilocks golden reference model
    function [63:0] ref_goldilocks(input [1:0] op, input [63:0] x, input [63:0] y);
        reg [127:0] prod, rem128;
        reg [64:0]  sum65;
        begin
            if (op == 2'd0) begin
                sum65 = {1'b0, x} + {1'b0, y};
                if (sum65 >= {1'b0, P}) sum65 = sum65 - {1'b0, P};
                ref_goldilocks = sum65[63:0];
            end else if (op == 2'd1) begin
                if (x >= y) ref_goldilocks = x - y;
                else ref_goldilocks = ({1'b0, x} + {1'b0, P} - {1'b0, y});
            end else begin
                prod = ({64'd0, x} * {64'd0, y});
                rem128 = prod % {64'd0, P};
                ref_goldilocks = rem128[63:0];
            end
        end
    endfunction

    integer fails = 0;
    integer checks_a = 0, checks_b = 0, checks_c = 0;

    task check_a(
        input [63:0] cap, input [31:0] mmio, input [63:0] dma, input [31:0] dlen,
        input [31:0] nr, input [31:0] sm, input us, input [7:0] cmd,
        input exp_g, input [7:0] exp_f
    );
        begin
            @(negedge clk);
            a_vin = 1; a_cap = cap; a_mmio = mmio; a_dma = dma; a_dlen = dlen;
            a_nr = nr; a_sm = sm; a_us = us; a_cmd = cmd;
            @(posedge clk);
            @(negedge clk); a_vin = 0;
            repeat (3) @(posedge clk);
            #1;
            checks_a = checks_a + 1;
            if (!a_vout || a_grant !== exp_g || a_fault !== exp_f || (!exp_g && a_scmd !== 8'd0)) begin
                $display("FAIL_A v=%b g=%b(exp %b) f=%0d(exp %0d) scmd=%0d", a_vout, a_grant, exp_g, a_fault, exp_f, a_scmd);
                fails = fails + 1;
            end
        end
    endtask

    task check_b(
        input [31:0] rtt, input [31:0] util, input [31:0] loss, input [1:0] tier,
        input [31:0] mcost, input [31:0] mloss, input [31:0] exp_cost, input exp_adm
    );
        begin
            @(negedge clk);
            b_vin = 1; b_rtt = rtt; b_util = util; b_loss = loss; b_tier = tier;
            b_mcost = mcost; b_mloss = mloss;
            @(posedge clk);
            @(negedge clk); b_vin = 0;
            repeat (3) @(posedge clk);
            #1;
            checks_b = checks_b + 1;
            if (!b_vout || b_cost !== exp_cost || b_admit !== exp_adm) begin
                $display("FAIL_B v=%b cost=%0d(exp %0d) adm=%b(exp %b)", b_vout, b_cost, exp_cost, b_admit, exp_adm);
                fails = fails + 1;
            end
        end
    endtask

    // Streamed pipeline verifier for Block C (exact 21-cycle fixed latency, throughput 1/clk!)
    reg [63:0] exp_q [0:511];
    reg [1:0]  op_q  [0:511];
    reg [63:0] a_q   [0:511];
    reg [63:0] b_q   [0:511];
    integer i, j, idx_out;
    reg [63:0] rng = 64'h123456789abcdef1;
    reg [63:0] ea [0:7];

    initial begin
        ea[0] = 64'd0;
        ea[1] = 64'd1;
        ea[2] = 64'd2;
        ea[3] = 64'h00000000ffffffff;
        ea[4] = 64'h0000000100000000;
        ea[5] = 64'h8000000000000000;
        ea[6] = P - 64'd2;
        ea[7] = P - 64'd1;

        rst_n = 0;
        repeat (4) @(posedge clk);
        rst_n = 1;
        @(posedge clk);

        // === BLOCK A: Valid grant + all 6 fault classes (21, 22, 23, 24, 28, 29) ===
        check_a(CAP,           32'd64,       64'h20000000, 32'd4096, 32'd48, 32'd4096, 1'b1, 8'd9, 1'b1, 8'd0);
        check_a(64'hdeadbeef,  32'd64,       64'h20000000, 32'd4096, 32'd48, 32'd4096, 1'b1, 8'd9, 1'b0, 8'd21);
        check_a(CAP,           32'd66,       64'h20000000, 32'd4096, 32'd48, 32'd4096, 1'b1, 8'd9, 1'b0, 8'd22);
        check_a(CAP,           32'd64,       64'h95000000, 32'd4096, 32'd48, 32'd4096, 1'b1, 8'd9, 1'b0, 8'd23);
        check_a(CAP,           32'd64,       64'h50001000, 32'd4096, 32'd48, 32'd4096, 1'b1, 8'd9, 1'b0, 8'd24);
        check_a(CAP,           32'd64,       64'h20000000, 32'd4096, 32'd99, 32'd4096, 1'b1, 8'd9, 1'b0, 8'd28);
        check_a(CAP,           32'd64,       64'h20000000, 32'd4096, 32'd48, 32'd0,    1'b1, 8'd9, 1'b0, 8'd29);

        // === BLOCK B: exit_pool_core pc_cost + pc_admit across all tiers ===
        check_b(32'd120, 32'd50, 32'd10, 2'd2, 32'd1000, 32'd50, 32'd480,   1'b1);
        check_b(32'd120, 32'd50, 32'd10, 2'd1, 32'd1000, 32'd50, 32'd980,   1'b1);
        check_b(32'd120, 32'd50, 32'd10, 2'd0, 32'd5000, 32'd50, 32'd10480, 1'b0);
        check_b(32'd100, 32'd10, 32'd60, 2'd2, 32'd5000, 32'd50, 32'd1100,  1'b0);

        // === BLOCK C: Back-to-back 1-op/clk streaming of 384 vectors (edge + PRNG across add/sub/mul) ===
        for (i = 0; i < 192; i = i + 1) begin
            op_q[i] = i % 3;
            a_q[i]  = ea[(i / 3) % 8];
            b_q[i]  = ea[(i / 24) % 8];
            exp_q[i] = ref_goldilocks(op_q[i], a_q[i], b_q[i]);
        end
        for (i = 192; i < 384; i = i + 1) begin
            op_q[i] = i % 3;
            rng = rng * 64'd6364136223846793005 + 64'd1442695040888963407;
            a_q[i] = rng % P;
            rng = rng * 64'd6364136223846793005 + 64'd1442695040888963407;
            b_q[i] = rng % P;
            exp_q[i] = ref_goldilocks(op_q[i], a_q[i], b_q[i]);
        end

        idx_out = 0;
        for (i = 0; i < 420; i = i + 1) begin
            @(negedge clk);
            if (i < 384) begin
                c_vin = 1; c_op = op_q[i]; c_a = a_q[i]; c_b = b_q[i];
            end else begin
                c_vin = 0; c_op = 0; c_a = 0; c_b = 0;
            end
            @(posedge clk);
            #1;
            if (i >= 20 && i < 20 + 384) begin
                idx_out = i - 20;
                checks_c = checks_c + 1;
                if (!c_vout || c_res !== exp_q[idx_out]) begin
                    $display("FAIL_C idx=%0d op=%0d a=%h b=%h got=%h exp=%h v=%b",
                             idx_out, op_q[idx_out], a_q[idx_out], b_q[idx_out], c_res, exp_q[idx_out], c_vout);
                    fails = fails + 1;
                end
            end else if (c_vout !== 1'b0) begin
                $display("FAIL_C unexpected valid_out=1 at cycle %0d", i);
                fails = fails + 1;
            end
        end

        if (fails == 0 && checks_a == 7 && checks_b == 4 && checks_c == 384) begin
            $display("WAVE4_LOOP5_SIM_PASS block_a=%0d block_b=%0d block_c=%0d total=%0d fails=0",
                     checks_a, checks_b, checks_c, checks_a + checks_b + checks_c);
            $finish;
        end else begin
            $display("WAVE4_LOOP5_SIM_FAIL fails=%0d a=%0d b=%0d c=%0d", fails, checks_a, checks_b, checks_c);
            $fatal(1);
        end
    end
endmodule
