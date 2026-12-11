// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Emitted directly by Pure Seeded OM-2 src/osc1ir_to_rtl.om from verified OSC1IR binary
// ir_bytes=15490 ir_ver=9 ir_fnv64=0x642468ebff15d975
`timescale 1ns/1ps

module om_block_a_aegis #(
    parameter [63:0] EXPECTED_CAP = 64'h4f4d415030314341,
    parameter [31:0] BAR0_SZ      = 32'd16777216,
    parameter [63:0] DMA_MIN      = 64'h0000000010000000,
    parameter [63:0] DMA_MAX      = 64'h0000000090000000,
    parameter [63:0] RMR_LO       = 64'h0000000050000000,
    parameter [63:0] RMR_HI       = 64'h0000000051000000,
    parameter [31:0] MAX_REGS     = 32'd64,
    parameter [31:0] MAX_SMEM     = 32'd233472,
    parameter [31:0] MIN_SMEM     = 32'd1024
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        valid_in,
    input  wire [63:0] cap_token_i,
    input  wire [31:0] mmio_off_i,
    input  wire [63:0] dma_iova_i,
    input  wire [31:0] dma_len_i,
    input  wire [31:0] nregs_i,
    input  wire [31:0] smem_bytes_i,
    input  wire        uses_smem_i,
    input  wire [7:0]  cmd_i,
    output reg         valid_out,
    output reg         mmio_grant_o,
    output reg  [7:0]  safe_cmd_o,
    output reg  [7:0]  fault_code_o
);
    // Stage 1: boundary-isolated checks + low-32b dma_end (max 1 32b op/stage)
    reg        s1_v, s1_cap_lo, s1_cap_hi, s1_mmio, s1_ceil, s1_smem0, s1_len_ok;
    reg [31:0] s1_dma_lo, s1_dma_hi, s1_end_lo;
    reg        s1_end_c;
    reg [7:0]  s1_cmd;
    wire [32:0] end_lo_sum = {1'b0, dma_iova_i[31:0]} + {1'b0, dma_len_i};
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s1_v<=0; s1_cap_lo<=0; s1_cap_hi<=0; s1_mmio<=0; s1_ceil<=0; s1_smem0<=0; s1_len_ok<=0;
            s1_dma_lo<=0; s1_dma_hi<=0; s1_end_lo<=0; s1_end_c<=0; s1_cmd<=0;
        end else begin
            s1_v      <= valid_in;
            s1_cap_lo <= (cap_token_i[31:0]  == EXPECTED_CAP[31:0]);
            s1_cap_hi <= (cap_token_i[63:32] == EXPECTED_CAP[63:32]);
            s1_mmio   <= (mmio_off_i < BAR0_SZ) && (mmio_off_i[1:0] == 2'b00);
            s1_ceil   <= (nregs_i <= MAX_REGS) && (smem_bytes_i <= MAX_SMEM);
            s1_smem0  <= (!uses_smem_i) || (smem_bytes_i >= MIN_SMEM);
            s1_len_ok <= (dma_len_i > 32'd0) && (dma_len_i <= 32'd16777216);
            s1_dma_lo <= dma_iova_i[31:0];
            s1_dma_hi <= dma_iova_i[63:32];
            s1_end_lo <= end_lo_sum[31:0];
            s1_end_c  <= end_lo_sum[32];
            s1_cmd    <= cmd_i;
        end
    end
    // Stage 2: independent 32b hi-word add & independent 32b lo-word range compares (ZERO chained carry)
    reg        s2_v, s2_inv1, s2_inv2, s2_inv8, s2_inv9, s2_len_ok, s2_dma_lo_ok, s2_rmr_lo_ovlp, s2_dma_hi_z;
    reg [32:0] s2_end_hi;
    reg [7:0]  s2_cmd;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s2_v<=0; s2_inv1<=0; s2_inv2<=0; s2_inv8<=0; s2_inv9<=0; s2_len_ok<=0;
            s2_dma_lo_ok<=0; s2_rmr_lo_ovlp<=0; s2_dma_hi_z<=0; s2_end_hi<=0; s2_cmd<=0;
        end else begin
            s2_v           <= s1_v;
            s2_inv1        <= s1_cap_lo && s1_cap_hi;
            s2_inv2        <= s1_mmio;
            s2_inv8        <= s1_ceil;
            s2_inv9        <= s1_smem0;
            s2_len_ok      <= s1_len_ok;
            s2_dma_hi_z    <= (s1_dma_hi == 32'd0);
            s2_end_hi      <= {1'b0, s1_dma_hi} + {32'd0, s1_end_c};
            s2_dma_lo_ok   <= (s1_dma_lo >= DMA_MIN[31:0]) && (s1_dma_lo < DMA_MAX[31:0]) && (s1_end_lo <= DMA_MAX[31:0]);
            s2_rmr_lo_ovlp <= (s1_dma_lo < RMR_HI[31:0]) && (s1_end_lo > RMR_LO[31:0]);
            s2_cmd         <= s1_cmd;
        end
    end
    // Stage 3: combine high-zero + wrap check (pure LUT4, ZERO carry chain)
    reg        s3_v, s3_inv1, s3_inv2, s3_inv3, s3_inv4, s3_inv8, s3_inv9;
    reg [7:0]  s3_cmd;
    wire       hi_z = s2_dma_hi_z && (s2_end_hi == 33'd0);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s3_v<=0; s3_inv1<=0; s3_inv2<=0; s3_inv3<=0; s3_inv4<=0; s3_inv8<=0; s3_inv9<=0; s3_cmd<=0;
        end else begin
            s3_v    <= s2_v;
            s3_inv1 <= s2_inv1;
            s3_inv2 <= s2_inv2;
            s3_inv3 <= s2_len_ok && hi_z && s2_dma_lo_ok;
            s3_inv4 <= !(hi_z && s2_rmr_lo_ovlp);
            s3_inv8 <= s2_inv8;
            s3_inv9 <= s2_inv9;
            s3_cmd  <= s2_cmd;
        end
    end
    // Stage 4: fail-closed grant & priority fault encoder
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_out<=0; mmio_grant_o<=0; safe_cmd_o<=0; fault_code_o<=0;
        end else begin
            valid_out <= s3_v;
            if (s3_v && s3_inv1 && s3_inv2 && s3_inv3 && s3_inv4 && s3_inv8 && s3_inv9) begin
                mmio_grant_o <= 1'b1; safe_cmd_o <= s3_cmd; fault_code_o <= 8'd0;
            end else begin
                mmio_grant_o <= 1'b0; safe_cmd_o <= 8'd0;
                if (!s3_v)         fault_code_o <= 8'd0;
                else if (!s3_inv1) fault_code_o <= 8'd21;
                else if (!s3_inv2) fault_code_o <= 8'd22;
                else if (!s3_inv3) fault_code_o <= 8'd23;
                else if (!s3_inv4) fault_code_o <= 8'd24;
                else if (!s3_inv8) fault_code_o <= 8'd28;
                else               fault_code_o <= 8'd29;
            end
        end
    end
endmodule
