// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Emitted directly by Pure Seeded OM-2 src/osc1ir_to_rtl.om from verified OSC1IR binary
// ir_bytes=18864 ir_ver=9 ir_fnv64=0x8c06cd120278cf41
`timescale 1ns/1ps

module om_block_b_exit_pool (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        valid_in,
    input  wire [31:0] rtt_us_i,
    input  wire [31:0] util_bps_i,
    input  wire [31:0] loss_bps_i,
    input  wire [1:0]  cap_tier_i,
    input  wire [31:0] max_cost_i,
    input  wire [31:0] max_loss_i,
    output reg         valid_out,
    output reg  [31:0] cost_o,
    output reg         admit_o
);
    // Stage 1: shift-only scaling + tier penalty + loss compare
    reg        s1_v, s1_loss_ok;
    reg [31:0] s1_rtt, s1_util4, s1_loss16, s1_pen, s1_max_cost;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s1_v<=0; s1_loss_ok<=0; s1_rtt<=0; s1_util4<=0; s1_loss16<=0; s1_pen<=0; s1_max_cost<=0;
        end else begin
            s1_v        <= valid_in;
            s1_rtt      <= rtt_us_i;
            s1_util4    <= {util_bps_i[29:0], 2'b00};
            s1_loss16   <= {loss_bps_i[27:0], 4'b0000};
            s1_pen      <= (cap_tier_i == 2'd0) ? 32'd10000 : ((cap_tier_i == 2'd1) ? 32'd500 : 32'd0);
            s1_max_cost <= max_cost_i;
            s1_loss_ok  <= (loss_bps_i <= max_loss_i);
        end
    end
    // Stage 2: balanced 2-way 32-bit add
    reg        s2_v, s2_loss_ok;
    reg [31:0] s2_sum_a, s2_sum_b, s2_max_cost;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s2_v<=0; s2_loss_ok<=0; s2_sum_a<=0; s2_sum_b<=0; s2_max_cost<=0;
        end else begin
            s2_v        <= s1_v;
            s2_loss_ok  <= s1_loss_ok;
            s2_sum_a    <= s1_rtt + s1_util4;
            s2_sum_b    <= s1_loss16 + s1_pen;
            s2_max_cost <= s1_max_cost;
        end
    end
    // Stage 3: final 32-bit cost sum (separated from Stage 4 compare!)
    reg        s3_v, s3_loss_ok;
    reg [31:0] s3_cost, s3_max_cost;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s3_v<=0; s3_loss_ok<=0; s3_cost<=0; s3_max_cost<=0;
        end else begin
            s3_v        <= s2_v;
            s3_loss_ok  <= s2_loss_ok;
            s3_cost     <= s2_sum_a + s2_sum_b;
            s3_max_cost <= s2_max_cost;
        end
    end
    // Stage 4: pc_admit compare & output
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_out<=0; cost_o<=0; admit_o<=0;
        end else begin
            valid_out <= s3_v;
            cost_o    <= s3_cost;
            admit_o   <= s3_v && s3_loss_ok && (s3_cost <= s3_max_cost);
        end
    end
endmodule
