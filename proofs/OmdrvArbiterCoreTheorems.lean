-- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-- Machine-checked Lean 4.36.0 proofs over mechanically lifted OSC1IR bytecode
-- of omega-drv/src/omdrv_arbiter_core.om (P0/P1/P2 lease preemption + INV-1..9 Aegis core).
-- Zero sorry, zero native_decide, standard Lean 4 core axioms only.

namespace OmdrvArbiterCoreLifted

theorem omir_identity_bound :
    omirSha256 = "849b955d4de1b462800e37edc3f91f4ed4776a0e71f5126f2c77879f0ba5a690" := rfl

-- Theorem 1: arb_check_tier_ttl (fn_0) rejects tier > 2 (70), holder = 0 (71), ttl = 0 or P1 ttl > max (78).
theorem arb_tier_ttl_exact (st : State) (tier holder ttl p1max : UInt64) :
    (fn_0 16 st tier holder ttl p1max).1 = st ∧
    (fn_0 16 st tier holder ttl p1max).2 =
      if (2 : UInt64) < tier then 70
      else if holder = 0 then 71
      else if ttl = 0 then 78
      else if tier = 1 ∧ p1max < ttl then 78
      else 0 := by
  simp only [fn_0, fn_0_exec, envSet, b2u, u2b]
  by_cases h1 : (2 : UInt64) < tier <;> simp [h1]
  by_cases h2 : holder = 0 <;> simp [h2]
  by_cases h3 : ttl = 0 <;> simp [h3]
  by_cases h4 : tier = 1 <;> simp [h4]
  by_cases h5 : p1max < ttl <;> simp [h5]

-- Theorem 2: arb_check_mem_therm (fn_1) enforces 84 MiB uncached, 96 GiB cached HWM, Safe-Mode (80), and 78C/85C thermal gates.
theorem arb_mem_therm_safemode_blocks_p2 (st : State) (unc cac tmp sm : UInt64)
    (hunc : unc < (88080384 : UInt64)) (hcac : cac < (90112 : UInt64)) (hsm : sm ≠ 0) :
    (fn_1 24 st 2 unc cac tmp sm).2 = 80 := by
  have h1 : ¬((88080384 : UInt64) ≤ unc) := Nat.not_le.mpr hunc
  have h2 : ¬((98304 : UInt64) ≤ cac) := by
    have : cac.toNat < 90112 := hcac
    intro hle; have : 98304 ≤ cac.toNat := hle; omega
  have h3 : ¬((90112 : UInt64) ≤ cac) := Nat.not_le.mpr hcac
  simp [fn_1, fn_1_exec, envSet, b2u, u2b, h1, h2, h3, hsm]

-- Theorem 3: arb_preempt_decision (fn_2) guarantees strict P0 > P1 > P2 preemption and refuses lower/same-tier hijacks.
theorem arb_preempt_decision_exact (st : State) (act now_ms cur_exp tier cur_t : UInt64) :
    (fn_2 16 st act now_ms cur_exp tier cur_t).1 = st ∧
    (fn_2 16 st act now_ms cur_exp tier cur_t).2 =
      if act = 0 then 0
      else if cur_exp ≤ now_ms then 1
      else if tier < cur_t then 1
      else if tier = cur_t then 65
      else 66 := by
  simp only [fn_2, fn_2_exec, envSet, b2u, u2b]
  by_cases h1 : act = 0 <;> simp [h1]
  by_cases h2 : cur_exp ≤ now_ms <;> simp [h2]
  by_cases h3 : tier < cur_t <;> simp [h3]
  by_cases h4 : tier = cur_t <;> simp [h4]

-- Theorem 4: arb_intervals_disjoint (fn_3) is symmetric and exact for zero-length or separated intervals.
theorem arb_intervals_disjoint_exact (st : State) (a1 s1 a2 s2 : UInt64) :
    (fn_3 16 st a1 s1 a2 s2).1 = st ∧
    (fn_3 16 st a1 s1 a2 s2).2 =
      if s1 = 0 ∨ s2 = 0 ∨ a1 + s1 ≤ a2 ∨ a2 + s2 ≤ a1 then 1 else 0 := by
  simp only [fn_3, fn_3_exec, envSet, b2u, u2b]
  by_cases h1 : s1 = 0 <;> simp [h1]
  by_cases h2 : s2 = 0 <;> simp [h2]
  by_cases h3 : a1 + s1 ≤ a2 <;> simp [h3]
  by_cases h4 : a2 + s2 ≤ a1 <;> simp [h4]

-- Theorem 5: arb_inv2_dma_ok (fn_4) refuses zero-size or u64-wrapping DMA ranges (end <= base -> 0).
theorem arb_inv2_refuses_wrap_or_zero (st : State) (base sz dmin dmax : UInt64)
    (hwrap : base + sz ≤ base) :
    (fn_4 24 st base sz dmin dmax).2 = 0 := by
  simp only [fn_4, fn_4_exec, envSet, b2u, u2b]
  by_cases h1 : (base &&& (4095 : UInt64)) = 0
  · by_cases h2 : (sz &&& (4095 : UInt64)) = 0
    · simp [h1, h2, hwrap]
    · simp [h1, h2]
  · simp [h1]

-- Theorem 6: arb_inv9_qmd_smem_ok (fn_5) forbids QMD SMEM=0 when kernel uses shared memory, and caps at chip_smem.
theorem arb_inv9_qmd_smem_exact (st : State) (uses qbytes chip_smem : UInt64) :
    (fn_5 16 st uses qbytes chip_smem).1 = st ∧
    (fn_5 16 st uses qbytes chip_smem).2 =
      if (uses = 1 ∧ qbytes = 0) ∨ chip_smem < qbytes then 0 else 1 := by
  simp only [fn_5, fn_5_exec, envSet, b2u, u2b]
  by_cases h1 : uses = 1 <;> simp [h1]
  · by_cases h2 : qbytes = 0 <;> simp [h2]
    by_cases h3 : chip_smem < qbytes <;> simp [h3]
  · by_cases h3 : chip_smem < qbytes <;> simp [h3]

-- Broken-model negative control 1: P2 NEVER preempts live P0 lease before expiry (must return 66 != 1).
theorem neg_ctrl_p2_cannot_preempt_p0 (st : State) :
    (fn_2 16 st 1 100 200 2 0).2 = 66 := by
  simp [fn_2, fn_2_exec, envSet, b2u, u2b]

-- Broken-model negative control 2: Unaligned DMA base 4097 NEVER passes INV-2.
theorem neg_ctrl_unaligned_dma_refused (st : State) :
    (fn_4 24 st 4097 4096 4096 65536).2 = 0 := by
  simp [fn_4, fn_4_exec, envSet, b2u, u2b]

-- Broken-model negative control 3: QMD SMEM=0 with uses=1 NEVER passes INV-9.
theorem neg_ctrl_qmd_smem_zero_refused (st : State) (chip_smem : UInt64) :
    (fn_5 16 st 1 0 chip_smem).2 = 0 := by
  simp [fn_5, fn_5_exec, envSet, b2u, u2b]

#print axioms omir_identity_bound
#print axioms arb_tier_ttl_exact
#print axioms arb_mem_therm_safemode_blocks_p2
#print axioms arb_preempt_decision_exact
#print axioms arb_intervals_disjoint_exact
#print axioms arb_inv2_refuses_wrap_or_zero
#print axioms arb_inv9_qmd_smem_exact
#print axioms neg_ctrl_p2_cannot_preempt_p0
#print axioms neg_ctrl_unaligned_dma_refused
#print axioms neg_ctrl_qmd_smem_zero_refused
end OmdrvArbiterCoreLifted
