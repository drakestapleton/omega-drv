// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Emitted directly by Pure Seeded OM-2 src/osc1ir_to_rtl.om from verified OSC1IR binary
// ir_bytes=3583 ir_ver=9 ir_fnv64=0xad1769202b000c54
`timescale 1ns/1ps

module om_mul16x16_pipe (
    input  wire        clk,
    input  wire [15:0] x,
    input  wire [15:0] y,
    output reg  [31:0] p
);
    // 5-stage pure-portable radix-16 pipelined 16x16->32 multiplier with local input regs (zero high fanout -> >220 MHz)
    (* keep = "true" *) reg [15:0] xr, yr;
    reg [19:0] q0, q1, q2, q3;
    reg [23:0] s_lo, s_hi;
    wire [19:0] p0a = yr[0] ? {4'd0, xr} : 20'd0;
    wire [19:0] p0b = yr[1] ? {3'd0, xr, 1'b0} : 20'd0;
    wire [19:0] p0c = yr[2] ? {2'd0, xr, 2'b0} : 20'd0;
    wire [19:0] p0d = yr[3] ? {1'd0, xr, 3'b0} : 20'd0;
    wire [19:0] p1a = yr[4] ? {4'd0, xr} : 20'd0;
    wire [19:0] p1b = yr[5] ? {3'd0, xr, 1'b0} : 20'd0;
    wire [19:0] p1c = yr[6] ? {2'd0, xr, 2'b0} : 20'd0;
    wire [19:0] p1d = yr[7] ? {1'd0, xr, 3'b0} : 20'd0;
    wire [19:0] p2a = yr[8] ? {4'd0, xr} : 20'd0;
    wire [19:0] p2b = yr[9] ? {3'd0, xr, 1'b0} : 20'd0;
    wire [19:0] p2c = yr[10] ? {2'd0, xr, 2'b0} : 20'd0;
    wire [19:0] p2d = yr[11] ? {1'd0, xr, 3'b0} : 20'd0;
    wire [19:0] p3a = yr[12] ? {4'd0, xr} : 20'd0;
    wire [19:0] p3b = yr[13] ? {3'd0, xr, 1'b0} : 20'd0;
    wire [19:0] p3c = yr[14] ? {2'd0, xr, 2'b0} : 20'd0;
    wire [19:0] p3d = yr[15] ? {1'd0, xr, 3'b0} : 20'd0;
    reg [19:0] r0a, r0b, r1a, r1b, r2a, r2b, r3a, r3b;
    always @(posedge clk) begin
        xr <= x; yr <= y;
        r0a <= p0a + p0b; r0b <= p0c + p0d;
        r1a <= p1a + p1b; r1b <= p1c + p1d;
        r2a <= p2a + p2b; r2b <= p2c + p2d;
        r3a <= p3a + p3b; r3b <= p3c + p3d;
        q0  <= r0a + r0b; q1  <= r1a + r1b;
        q2  <= r2a + r2b; q3  <= r3a + r3b;
        s_lo <= {4'd0, q0} + {q1, 4'd0};
        s_hi <= {4'd0, q2} + {q3, 4'd0};
        p    <= {8'd0, s_lo} + {s_hi, 8'd0};
    end
endmodule

module om_block_c_goldilocks_alu (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        valid_in,
    input  wire [1:0]  op_i,
    input  wire [63:0] a_i,
    input  wire [63:0] b_i,
    output reg         valid_out,
    output reg  [63:0] res_o
);
    // Fixed-latency 21-cycle throughput-1/clock Goldilocks F_p (p=2^64-2^32+1) ALU.
    // S0 registers inputs; S1..S5 run 16 parallel 5-stage local-reg 16x16->32 multipliers -> >=200 MHz ECP5-85F.
    reg [20:0] v_pipe;
    reg [1:0]  op_p [0:18];
    integer k;
    reg [63:0] a0, b0;
    (* keep = "true" *) reg [63:0] as_a0, as_b0;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            v_pipe <= 21'd0; a0 <= 64'd0; b0 <= 64'd0; as_a0 <= 64'd0; as_b0 <= 64'd0;
            for (k = 0; k < 19; k = k + 1) op_p[k] <= 2'd0;
        end else begin
            v_pipe  <= {v_pipe[19:0], valid_in};
            op_p[0] <= op_i;
            for (k = 1; k < 19; k = k + 1) op_p[k] <= op_p[k-1];
            a0 <= a_i; b0 <= b_i; as_a0 <= a_i; as_b0 <= b_i;
        end
    end
    // Stages 1..5 (5 cycles): 16 parallel 5-stage pipelined 16x16->32 multipliers -> n00..n33
    wire [31:0] n00,n01,n02,n03,n10,n11,n12,n13,n20,n21,n22,n23,n30,n31,n32,n33;
    om_mul16x16_pipe u00(clk,a0[15:0], b0[15:0], n00); om_mul16x16_pipe u01(clk,a0[15:0], b0[31:16],n01);
    om_mul16x16_pipe u02(clk,a0[15:0], b0[47:32],n02); om_mul16x16_pipe u03(clk,a0[15:0], b0[63:48],n03);
    om_mul16x16_pipe u10(clk,a0[31:16],b0[15:0], n10); om_mul16x16_pipe u11(clk,a0[31:16],b0[31:16],n11);
    om_mul16x16_pipe u12(clk,a0[31:16],b0[47:32],n12); om_mul16x16_pipe u13(clk,a0[31:16],b0[63:48],n13);
    om_mul16x16_pipe u20(clk,a0[47:32],b0[15:0], n20); om_mul16x16_pipe u21(clk,a0[47:32],b0[31:16],n21);
    om_mul16x16_pipe u22(clk,a0[47:32],b0[47:32],n22); om_mul16x16_pipe u23(clk,a0[47:32],b0[63:48],n23);
    om_mul16x16_pipe u30(clk,a0[63:48],b0[15:0], n30); om_mul16x16_pipe u31(clk,a0[63:48],b0[31:16],n31);
    om_mul16x16_pipe u32(clk,a0[63:48],b0[47:32],n32); om_mul16x16_pipe u33(clk,a0[63:48],b0[63:48],n33);
    // Parallel add/sub path (S1..S5 16-bit split high-half + 13-stage shift align, ZERO 32b mux-carry!)
    reg [32:0] add1_lo, sub1_lo;
    reg [31:0] a1_hi, b1_hi, add2_lo, sub2_lo, as3_hi, as4_lo;
    reg [32:0] add2_hi, sub2_hi, as3_lo;
    reg [16:0] as4_hl_p1, as4_hl_m1;
    reg [15:0] as4_hl_eq, as4_hh;
    reg        as3_is_sub, as4_do_inc, as4_do_dec;
    reg [63:0] as_pipe [0:12];
    always @(posedge clk) begin
        add1_lo <= {1'b0, as_a0[31:0]} + {1'b0, as_b0[31:0]};
        sub1_lo <= {1'b1, as_a0[31:0]} - {1'b0, as_b0[31:0]};
        a1_hi   <= as_a0[63:32]; b1_hi <= as_b0[63:32];
        add2_lo <= add1_lo[31:0];
        add2_hi <= {1'b0, a1_hi} + {1'b0, b1_hi} + {32'd0, add1_lo[32]};
        sub2_lo <= sub1_lo[31:0];
        sub2_hi <= {1'b0, a1_hi} + {1'b0, ~b1_hi} + {32'd0, sub1_lo[32]};
        if (op_p[2] == 2'd0) begin
            as3_is_sub <= 1'b0; as3_hi <= add2_hi[31:0];
            as3_lo <= add2_hi[32] ? ({1'b0, add2_lo} + 33'h0ffffffff) : {1'b0, add2_lo};
        end else begin
            as3_is_sub <= 1'b1; as3_hi <= sub2_hi[31:0];
            as3_lo <= (~sub2_hi[32]) ? ({1'b1, sub2_lo} - 33'h0ffffffff) : {1'b1, sub2_lo};
        end
        as4_lo     <= as3_lo[31:0];
        as4_hh     <= as3_hi[31:16];
        as4_hl_eq  <= as3_hi[15:0];
        as4_hl_p1  <= {1'b0, as3_hi[15:0]} + 17'd1;
        as4_hl_m1  <= {1'b1, as3_hi[15:0]} - 17'd1;
        as4_do_inc <= (!as3_is_sub) && as3_lo[32];
        as4_do_dec <= as3_is_sub && (!as3_lo[32]);
        as_pipe[0][31:0]  <= as4_lo;
        as_pipe[0][47:32] <= as4_do_inc ? as4_hl_p1[15:0] : (as4_do_dec ? as4_hl_m1[15:0] : as4_hl_eq);
        as_pipe[0][63:48] <= as4_do_inc ? (as4_hh + {15'd0, as4_hl_p1[16]}) : (as4_do_dec ? (as4_hh - {15'd0, ~as4_hl_m1[16]}) : as4_hh);
        for (k = 1; k < 13; k = k + 1) as_pipe[k] <= as_pipe[k-1];
    end
    // Stage 5: pair-wise diagonal partial sums (1 33-bit add/reg)
    reg [32:0] p0, p1, p2a, p2b, p3a, p3b, p4a, p4b, p5, p6;
    always @(posedge clk) begin
        p0  <= {1'b0, n00};
        p1  <= {1'b0, n01} + {1'b0, n10};
        p2a <= {1'b0, n02} + {1'b0, n11}; p2b <= {1'b0, n20};
        p3a <= {1'b0, n03} + {1'b0, n12}; p3b <= {1'b0, n21} + {1'b0, n30};
        p4a <= {1'b0, n13} + {1'b0, n22}; p4b <= {1'b0, n31};
        p5  <= {1'b0, n23} + {1'b0, n32};
        p6  <= {1'b0, n33};
    end
    // Stage 6: diagonal sums d0..d6
    reg [33:0] d0, d1, d2, d3, d4, d5, d6;
    always @(posedge clk) begin
        d0 <= {1'b0, p0}; d1 <= {1'b0, p1};
        d2 <= {1'b0, p2a} + {1'b0, p2b};
        d3 <= {1'b0, p3a} + {1'b0, p3b};
        d4 <= {1'b0, p4a} + {1'b0, p4b};
        d5 <= {1'b0, p5}; d6 <= {1'b0, p6};
    end
    // Stage 7..8: partial words A & B
    reg [35:0] w0_5, w1a_5, w2a_5, w3_5;
    reg [33:0] w1b_5, w2b_5;
    reg [35:0] w0_6, w1_6, w2_6, w3_6;
    always @(posedge clk) begin
        w0_5  <= {2'd0, d0} + {4'd0, d1[15:0], 16'd0};
        w1a_5 <= {18'd0, d1[33:16]} + {2'd0, d2};
        w1b_5 <= {2'd0, d3[15:0], 16'd0};
        w2a_5 <= {18'd0, d3[33:16]} + {2'd0, d4};
        w2b_5 <= {2'd0, d5[15:0], 16'd0};
        w3_5  <= {18'd0, d5[33:16]} + {2'd0, d6};
        w0_6 <= w0_5; w1_6 <= w1a_5 + {2'd0, w1b_5};
        w2_6 <= w2a_5 + {2'd0, w2b_5}; w3_6 <= w3_5;
    end
    // Stage 9..11: single-32b-adder-per-stage carry propagation -> (lo0, lo1, hi0, hi1)
    reg [31:0] lo0_7;
    reg [35:0] u1_7, w2_7, w3_7;
    reg [31:0] lo0_8, lo1_8;
    reg [35:0] u2_8, w3_8;
    reg [31:0] lo0_9, lo1_9, hi0_9, hi1_9;
    always @(posedge clk) begin
        lo0_7 <= w0_6[31:0]; u1_7 <= w1_6 + {32'd0, w0_6[35:32]}; w2_7 <= w2_6; w3_7 <= w3_6;
        lo0_8 <= lo0_7; lo1_8 <= u1_7[31:0]; u2_8 <= w2_7 + {32'd0, u1_7[35:32]}; w3_8 <= w3_7;
        lo0_9 <= lo0_8; lo1_9 <= lo1_8; hi0_9 <= u2_8[31:0]; hi1_9 <= w3_8[31:0] + {28'd0, u2_8[35:32]};
    end
    // Stage 12: Solinas sub lo + t1 from hi0 (1 32b sub)
    reg [32:0] x0_10;
    reg [31:0] lo1_10, t1l_10, t1h_10;
    always @(posedge clk) begin
        x0_10  <= {1'b1, lo0_9} - {1'b0, hi1_9};
        lo1_10 <= lo1_9;
        t1l_10 <= (hi0_9 != 32'd0) ? (32'd0 - hi0_9) : 32'd0;
        t1h_10 <= (hi0_9 != 32'd0) ? (hi0_9 - 32'd1) : 32'd0;
    end
    // Stage 13..14: Solinas sub hi + borrow fold commit (1 32b sub/stage)
    reg [32:0] x1_11, x0e_11;
    reg [31:0] x0_11, t1l_11, t1h_11;
    reg [31:0] t0l_12, t0h_12, t1l_12, t1h_12;
    always @(posedge clk) begin
        x1_11  <= {1'b1, lo1_10} - {32'd0, ~x0_10[32]};
        x0e_11 <= {1'b1, x0_10[31:0]} - 33'h0ffffffff;
        x0_11  <= x0_10[31:0]; t1l_11 <= t1l_10; t1h_11 <= t1h_10;
        t0l_12 <= (~x1_11[32]) ? x0e_11[31:0] : x0_11;
        t0h_12 <= (~x1_11[32]) ? (x1_11[31:0] - {31'd0, ~x0e_11[32]}) : x1_11[31:0];
        t1l_12 <= t1l_11; t1h_12 <= t1h_11;
    end
    // Stage 15..16: s_lo and s_hi + speculative s0 + EPS (1 32b add/stage)
    reg [32:0] s0_13, s1_14, s0e_14;
    reg [31:0] t0h_13, t1h_13, s0_14;
    always @(posedge clk) begin
        s0_13  <= {1'b0, t0l_12} + {1'b0, t1l_12};
        t0h_13 <= t0h_12; t1h_13 <= t1h_12;
        s1_14  <= {1'b0, t0h_13} + {1'b0, t1h_13} + {32'd0, s0_13[32]};
        s0e_14 <= {1'b0, s0_13[31:0]} + 33'h0ffffffff;
        s0_14  <= s0_13[31:0];
    end
    // Stage 18..20: carry-fold commit + op mux + registered fanout-replicated ge_p canonicalize
    reg [31:0] r0_15, r1_15, r0_16, r1_16, r0m1_16;
    (* keep = "true" *) reg ge_p_0, ge_p_1, ge_p_2, ge_p_3;
    wire ge_p_w = (&r1_15) && (|r0_15);
    always @(posedge clk) begin
        if (op_p[17] == 2'd2) begin
            r0_15 <= s1_14[32] ? s0e_14[31:0] : s0_14;
            r1_15 <= s1_14[32] ? (s1_14[31:0] + {31'd0, s0e_14[32]}) : s1_14[31:0];
        end else begin
            r0_15 <= as_pipe[12][31:0];
            r1_15 <= as_pipe[12][63:32];
        end
        r0_16   <= r0_15;
        r1_16   <= r1_15;
        r0m1_16 <= r0_15 - 32'd1;
        ge_p_0  <= ge_p_w; ge_p_1 <= ge_p_w; ge_p_2 <= ge_p_w; ge_p_3 <= ge_p_w;
    end
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_out <= 1'b0; res_o <= 64'd0;
        end else begin
            valid_out      <= v_pipe[19];
            res_o[15:0]    <= ge_p_0 ? r0m1_16[15:0]  : r0_16[15:0];
            res_o[31:16]   <= ge_p_1 ? r0m1_16[31:16] : r0_16[31:16];
            res_o[47:32]   <= ge_p_2 ? 16'd0          : r1_16[15:0];
            res_o[63:48]   <= ge_p_3 ? 16'd0          : r1_16[31:16];
        end
    end
endmodule
