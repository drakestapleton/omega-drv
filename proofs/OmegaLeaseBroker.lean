-- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-- OmegaLeaseBroker.lean -- Formal Lean 4.36.0 Proof for Rung 5 WS1 (OMLB01) & WS4 (OMSM01/OMTM01)
-- Models the 3-tier VFIO lease broker (P0/P1/P2), exact omega-helix vfalloc_ex arena watermarks
-- (84 MiB = 88,080,384 B uncached ceiling, 90,112 MiB soft / 98,304 MiB hard cached HWM),
-- thermal step-down (78 C warn / 85 C crit), Safe-Mode Freeze (5 hard tripwires), and token auth.
-- Zero sorry, zero native_decide, zero custom axioms, -DwarningAsError=true clean.

namespace OmegaDrv.Rung5

def UNCACHED_LIMIT_B : Nat := 88080384
def CACHED_SOFT_MIB  : Nat := 90112
def CACHED_HWM_MIB   : Nat := 98304
def TEMP_WARN_MC     : Nat := 78000
def TEMP_CRIT_MC     : Nat := 85000
def P1_MAX_TTL_MS    : Nat := 30000
def QUORUM_MIN_REG   : Nat := 3
def QUORUM_MAX_SEC   : Nat := 120

def RC_OK           : Nat := 0
def RC_FORGED_TOKEN : Nat := 61
def RC_EXPIRED      : Nat := 64
def RC_SAME_TIER    : Nat := 65
def RC_HIGHER_TIER  : Nat := 66
def RC_BAD_HOLDER   : Nat := 71
def RC_UNCACHED_LIM : Nat := 75
def RC_CACHED_LIM   : Nat := 76
def RC_THERMAL_LIM  : Nat := 77
def RC_BAD_TTL      : Nat := 78
def RC_SAFEMODE     : Nat := 80

/-- Strict 3-tier VFIO priority hierarchy: P0 (reflex) > P1 (proof burst) > P2 (RSI training). -/
inductive Tier where
  | P0
  | P1
  | P2
deriving DecidableEq, Repr

def tierRank : Tier → Nat
  | .P0 => 0
  | .P1 => 1
  | .P2 => 2

/-- Single active VFIO lease slot occupying the GB10 hardware ring. -/
structure LeaseSlot where
  tier          : Tier
  holderId      : Nat
  token         : Nat
  startMs       : Nat
  expiryMs      : Nat
  uncachedBytes : Nat
  cachedMib     : Nat
  tempMc        : Nat
deriving DecidableEq, Repr

/-- Complete deterministic broker state matching the 256-byte OMLB01 binary format. -/
structure BrokerState where
  lease           : Option LeaseSlot
  safemodeMask    : Nat
  preemptionCount : Nat
  seqNo           : Nat
  unsafeDoorbells : Nat
deriving DecidableEq, Repr

def initState : BrokerState :=
  { lease := none
    safemodeMask := 0
    preemptionCount := 0
    seqNo := 1
    unsafeDoorbells := 0 }

/-- Number of active holders currently owning the GB10 VFIO ring. -/
def activeHolderCount (s : BrokerState) : Nat :=
  match s.lease with
  | none   => 0
  | some _ => 1

/-- Request to acquire the VFIO lease. -/
structure AcquireReq where
  tier          : Tier
  holderId      : Nat
  nowMs         : Nat
  ttlMs         : Nat
  uncachedBytes : Nat
  cachedMib     : Nat
  tempMc        : Nat
deriving DecidableEq, Repr

/-- Deterministic non-zero token derivation keyed by sequence number, tier, holder, and window. -/
def deriveToken (seq : Nat) (t : Tier) (holder startMs expMs : Nat) : Nat :=
  ((seq * 1099511628211 + (tierRank t + 1) * 1315423911 + holder * 2654435761 +
    startMs * 40503 + expMs * 12289) % 18446744073709551615) + 1

/-- Broker step outcome: granted (with new state, token, preempted flag) or denied (with rc). -/
inductive StepOutcome where
  | granted (next : BrokerState) (token : Nat) (preempted : Bool)
  | denied  (rc : Nat) (next : BrokerState)
deriving DecidableEq, Repr

def outcomeState : StepOutcome → BrokerState
  | .granted ns _ _ => ns
  | .denied  _ ns   => ns

def outcomeGranted : StepOutcome → Bool
  | .granted _ _ _ => true
  | .denied  _ _   => false

def outcomeRc : StepOutcome → Nat
  | .granted _ _ _ => RC_OK
  | .denied rc _   => rc

/-- Watermark, TTL, thermal, and Safe-Mode admission gate matching `check_acquire_limits` in OMLB01. -/
def checkLimits (s : BrokerState) (r : AcquireReq) : Nat :=
  if r.holderId == 0 then RC_BAD_HOLDER
  else if r.ttlMs == 0 then RC_BAD_TTL
  else if r.tier == .P1 && r.ttlMs > P1_MAX_TTL_MS then RC_BAD_TTL
  else if r.uncachedBytes ≥ UNCACHED_LIMIT_B then RC_UNCACHED_LIM
  else if r.cachedMib ≥ CACHED_HWM_MIB then RC_CACHED_LIM
  else if r.tier == .P2 && r.cachedMib ≥ CACHED_SOFT_MIB then RC_CACHED_LIM
  else if s.safemodeMask != 0 && (r.tier == .P2 || r.tier == .P1) then RC_SAFEMODE
  else if r.tier == .P2 && r.tempMc ≥ TEMP_WARN_MC then RC_THERMAL_LIM
  else if r.tier == .P1 && r.tempMc ≥ TEMP_CRIT_MC then RC_THERMAL_LIM
  else RC_OK

/-- Single-step deterministic VFIO lease acquisition matching `core_acquire` in OMLB01. -/
def acquireStep (s : BrokerState) (r : AcquireReq) : StepOutcome :=
  let chk := checkLimits s r
  if chk != RC_OK then
    .denied chk s
  else
    let canGrant : Option Bool :=
      match s.lease with
      | none => some false
      | some cur =>
        if r.nowMs ≥ cur.expiryMs then
          some true
        else if tierRank r.tier < tierRank cur.tier then
          some true
        else
          none
    match canGrant with
    | some preempted =>
      let nseq := s.seqNo + 1
      let exp := r.nowMs + r.ttlMs
      let tok := deriveToken nseq r.tier r.holderId r.nowMs exp
      let slot : LeaseSlot :=
        { tier := r.tier
          holderId := r.holderId
          token := tok
          startMs := r.nowMs
          expiryMs := exp
          uncachedBytes := r.uncachedBytes
          cachedMib := r.cachedMib
          tempMc := r.tempMc }
      let ns : BrokerState :=
        { lease := some slot
          safemodeMask := s.safemodeMask
          preemptionCount := s.preemptionCount + (if preempted then 1 else 0)
          seqNo := nseq
          unsafeDoorbells := 0 }
      .granted ns tok preempted
    | none =>
      match s.lease with
      | some cur =>
        if tierRank r.tier == tierRank cur.tier then
          .denied RC_SAME_TIER s
        else
          .denied RC_HIGHER_TIER s
      | none => .denied RC_SAME_TIER s

/-- Lease renewal matching `core_renew`: verifies active holder, token, non-expiry, TTL, Safe-Mode. -/
def renewStep (s : BrokerState) (holderId tok nowMs ttlMs : Nat) : StepOutcome :=
  match s.lease with
  | none => .denied RC_FORGED_TOKEN s
  | some cur =>
    if cur.holderId != holderId || cur.token != tok then
      .denied RC_FORGED_TOKEN s
    else if nowMs ≥ cur.expiryMs then
      .denied RC_EXPIRED s
    else if ttlMs == 0 || (cur.tier == .P1 && ttlMs > P1_MAX_TTL_MS) then
      .denied RC_BAD_TTL s
    else if s.safemodeMask != 0 && (cur.tier == .P2 || cur.tier == .P1) then
      .denied RC_SAFEMODE s
    else
      let ns : BrokerState :=
        { s with
          lease := some { cur with expiryMs := nowMs + ttlMs }
          seqNo := s.seqNo + 1
          unsafeDoorbells := 0 }
      .granted ns cur.token false

/-- Lease release matching `core_release`: verifies active holder and cryptographic token. -/
def releaseStep (s : BrokerState) (holderId tok : Nat) : StepOutcome :=
  match s.lease with
  | none => .denied RC_FORGED_TOKEN s
  | some cur =>
    if cur.holderId != holderId || cur.token != tok then
      .denied RC_FORGED_TOKEN s
    else
      let ns : BrokerState :=
        { s with
          lease := none
          seqNo := s.seqNo + 1
          unsafeDoorbells := 0 }
      .granted ns 0 false

/-- Telemetry snapshot for WS4 exception-only governance (`OMSM01`). -/
structure Telemetry where
  tsMs            : Nat
  xidDelta        : Nat
  nvidiaMods      : Nat
  unsafeDoorbells : Nat
  mapsRwx         : Nat
  forgedCredit    : Nat
  spineDrift      : Nat
  regionsDown     : Nat
  regionsDownSec  : Nat
  tempMc          : Nat
  uncachedBytes   : Nat
  cachedMib       : Nat
  p2Yielded       : Nat
deriving DecidableEq, Repr

/-- Exact 5-tripwire bitmask matching `eval_trip_mask` in `om_safemode_governor.om`. -/
def tripMask (t : Telemetry) : Nat :=
  (if t.xidDelta > 0 || t.nvidiaMods != 0 then 1 else 0) +
  (if t.unsafeDoorbells > 0 || t.mapsRwx > 0 then 2 else 0) +
  (if t.forgedCredit > 0 || t.spineDrift > 0 then 4 else 0) +
  (if t.regionsDown ≥ QUORUM_MIN_REG && t.regionsDownSec > QUORUM_MAX_SEC then 8 else 0) +
  (if t.p2Yielded == 1 &&
      (t.tempMc ≥ TEMP_CRIT_MC || t.uncachedBytes ≥ UNCACHED_LIMIT_B || t.cachedMib ≥ CACHED_HWM_MIB)
   then 16 else 0)

/-- Governance tick outcome. -/
structure GovOutcome where
  nextState     : BrokerState
  mask          : Nat
  alertsEmitted : Nat
  rc            : Nat
deriving DecidableEq, Repr

/-- Exception-only governor step: 0 alerts when nominal, exactly 1 alert + Safe-Mode latch (rc=80) when tripped. -/
def governorStep (s : BrokerState) (t : Telemetry) : GovOutcome :=
  let m := tripMask t
  if m == 0 then
    { nextState := s, mask := 0, alertsEmitted := 0, rc := RC_OK }
  else
    let ns : BrokerState :=
      { s with
        safemodeMask := s.safemodeMask + m
        seqNo := s.seqNo + 1
        unsafeDoorbells := 0 }
    { nextState := ns, mask := m, alertsEmitted := 1, rc := RC_SAFEMODE }

/-- Unified broker + governor operation alphabet for trace-inductive safety proofs. -/
inductive BrokerOp where
  | acquire (r : AcquireReq)
  | renew   (holderId tok nowMs ttlMs : Nat)
  | release (holderId tok : Nat)
  | govTick (t : Telemetry)
deriving DecidableEq, Repr

def applyOp (s : BrokerState) : BrokerOp → BrokerState
  | .acquire r         => outcomeState (acquireStep s r)
  | .renew h tok nw tl => outcomeState (renewStep s h tok nw tl)
  | .release h tok     => outcomeState (releaseStep s h tok)
  | .govTick t         => (governorStep s t).nextState

def runTrace (s : BrokerState) : List BrokerOp → BrokerState
  | []        => s
  | op :: ops => runTrace (applyOp s op) ops

/-! ### General Safety & Liveness Theorems -/

/-- Watermark invariant: every active lease has uncachedBytes < 88,080,384 (84 MiB) and 0 unsafe doorbells. -/
def stateValid (s : BrokerState) : Prop :=
  s.unsafeDoorbells = 0 ∧
  ∀ slot, s.lease = some slot → slot.uncachedBytes < UNCACHED_LIMIT_B

theorem initState_valid : stateValid initState := by
  refine ⟨rfl, ?_⟩
  intro slot h
  cases h

theorem activeHolderCount_le_one (s : BrokerState) : activeHolderCount s ≤ 1 := by
  unfold activeHolderCount
  cases s.lease with
  | none => simp
  | some _ => simp

theorem applyOp_preserves_valid (s : BrokerState) (op : BrokerOp) (hv : stateValid s) :
    stateValid (applyOp s op) := by
  rcases hv with ⟨hdb, hunc⟩
  cases op with
  | acquire r =>
    unfold applyOp acquireStep outcomeState
    by_cases hchk : (checkLimits s r != RC_OK) = true
    · simp only [hchk, ↓reduceIte]
      exact ⟨hdb, hunc⟩
    · simp only [hchk, Bool.false_eq_true, ↓reduceIte]
      have hchk0 : checkLimits s r = RC_OK := by
        cases h : (checkLimits s r == RC_OK)
        · exfalso
          apply hchk
          simp [bne, h]
        · exact eq_of_beq h
      have hlt : r.uncachedBytes < UNCACHED_LIMIT_B := by
        unfold checkLimits at hchk0
        by_cases h1 : (r.holderId == 0) = true
        · simp [h1, RC_BAD_HOLDER, RC_OK] at hchk0
        · by_cases h2 : (r.ttlMs == 0) = true
          · simp [h1, h2, RC_BAD_TTL, RC_OK] at hchk0
          · by_cases h3 : (r.tier == Tier.P1 && decide (r.ttlMs > P1_MAX_TTL_MS)) = true
            · simp [h1, h2, h3, RC_BAD_TTL, RC_OK] at hchk0
            · by_cases h4 : r.uncachedBytes ≥ UNCACHED_LIMIT_B
              · simp [h1, h2, h3, h4, RC_UNCACHED_LIM, RC_OK] at hchk0
              · omega
      cases hs : s.lease with
      | none =>
        simp [stateValid]
        exact hlt
      | some cur =>
        by_cases hexp : r.nowMs ≥ cur.expiryMs
        · simp [hexp, stateValid]
          exact hlt
        · by_cases hpri : tierRank r.tier < tierRank cur.tier
          · simp [hexp, hpri, stateValid]
            exact hlt
          · by_cases heq : (tierRank r.tier == tierRank cur.tier) = true
            · simp only [hexp, hpri, heq, ↓reduceIte]
              exact ⟨hdb, hunc⟩
            · simp only [hexp, hpri, heq, Bool.false_eq_true, ↓reduceIte]
              exact ⟨hdb, hunc⟩
  | renew h tok nw tl =>
    unfold applyOp renewStep
    cases hs : s.lease with
    | none =>
      exact ⟨hdb, hunc⟩
    | some cur =>
      simp only
      by_cases h1 : (cur.holderId != h || cur.token != tok) = true
      · simp only [h1, ↓reduceIte, outcomeState]
        exact ⟨hdb, hunc⟩
      · simp only [h1, Bool.false_eq_true, ↓reduceIte]
        by_cases h2 : nw ≥ cur.expiryMs
        · simp only [h2, ↓reduceIte, outcomeState]
          exact ⟨hdb, hunc⟩
        · simp only [h2, ↓reduceIte]
          by_cases h3 : (tl == 0 || cur.tier == Tier.P1 && decide (tl > P1_MAX_TTL_MS)) = true
          · simp only [h3, ↓reduceIte, outcomeState]
            exact ⟨hdb, hunc⟩
          · simp only [h3, Bool.false_eq_true, ↓reduceIte]
            by_cases h4 : (s.safemodeMask != 0 && (cur.tier == Tier.P2 || cur.tier == Tier.P1)) = true
            · simp only [h4, ↓reduceIte, outcomeState]
              exact ⟨hdb, hunc⟩
            · simp only [h4, Bool.false_eq_true, ↓reduceIte, outcomeState]
              refine ⟨rfl, ?_⟩
              intro slot hsl
              cases hsl
              exact hunc cur hs
  | release h tok =>
    unfold applyOp releaseStep
    cases hs : s.lease with
    | none =>
      exact ⟨hdb, hunc⟩
    | some cur =>
      simp only
      by_cases h1 : (cur.holderId != h || cur.token != tok) = true
      · simp only [h1, ↓reduceIte, outcomeState]
        exact ⟨hdb, hunc⟩
      · simp only [h1, Bool.false_eq_true, ↓reduceIte, outcomeState]
        refine ⟨rfl, ?_⟩
        intro slot hsl
        cases hsl
  | govTick t =>
    unfold applyOp governorStep
    simp only
    by_cases hm : (tripMask t == 0) = true
    · simp only [hm, ↓reduceIte]
      exact ⟨hdb, hunc⟩
    · simp only [hm, Bool.false_eq_true, ↓reduceIte]
      exact ⟨rfl, hunc⟩

theorem runTrace_preserves_valid (s : BrokerState) (ops : List BrokerOp) (hv : stateValid s) :
    stateValid (runTrace s ops) := by
  induction ops generalizing s with
  | nil => exact hv
  | cons op rest ih =>
    exact ih (applyOp s op) (applyOp_preserves_valid s op hv)

/-- Theorem 1 (Mutual Exclusion + Zero Unsafe Doorbells): Across ANY arbitrary sequence of
    broker and governor operations from initState, at most one active lease holder occupies the
    GB10 VFIO ring and unsafeDoorbells is identically 0. -/
theorem mutual_exclusion (ops : List BrokerOp) :
    activeHolderCount (runTrace initState ops) ≤ 1 ∧
    (runTrace initState ops).unsafeDoorbells = 0 := by
  have hv := runTrace_preserves_valid initState ops initState_valid
  exact ⟨activeHolderCount_le_one (runTrace initState ops), hv.1⟩

/-- Helper: a valid P0 request passes checkLimits unconditionally regardless of Safe-Mode or thermal state. -/
theorem checkLimits_p0_ok (s : BrokerState) (r : AcquireReq)
    (ht : r.tier = .P0)
    (hh : r.holderId > 0)
    (httl : r.ttlMs > 0)
    (hunc : r.uncachedBytes < UNCACHED_LIMIT_B)
    (hcac : r.cachedMib < CACHED_HWM_MIB) :
    checkLimits s r = RC_OK := by
  unfold checkLimits
  have h1 : (r.holderId == 0) = false := beq_false_of_ne (by omega)
  have h2 : (r.ttlMs == 0) = false := beq_false_of_ne (by omega)
  have h3 : ¬ (r.uncachedBytes ≥ UNCACHED_LIMIT_B) := by omega
  have h4 : ¬ (r.cachedMib ≥ CACHED_HWM_MIB) := by omega
  simp [ht, h1, h2, h3, h4]

/-- Theorem 2 (P0 Non-Starvation): A valid P0 reflex request within uncached/cached watermarks
    ALWAYS succeeds in 1 step regardless of active P1/P2 holder, Safe-Mode Freeze, or temperature. -/
theorem p0_non_starvation (s : BrokerState) (r : AcquireReq)
    (ht : r.tier = .P0)
    (hh : r.holderId > 0)
    (httl : r.ttlMs > 0)
    (hunc : r.uncachedBytes < UNCACHED_LIMIT_B)
    (hcac : r.cachedMib < CACHED_HWM_MIB)
    (hno_live_p0 : ∀ cur, s.lease = some cur → cur.tier = .P0 → r.nowMs ≥ cur.expiryMs) :
    outcomeGranted (acquireStep s r) = true ∧
    (∃ slot, (outcomeState (acquireStep s r)).lease = some slot ∧ slot.tier = .P0 ∧ slot.holderId = r.holderId) := by
  have hchk := checkLimits_p0_ok s r ht hh httl hunc hcac
  unfold acquireStep
  rw [hchk]
  simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
  cases hs : s.lease with
  | none =>
    simp [outcomeGranted, outcomeState, ht]
  | some cur =>
    cases hct : cur.tier with
    | P0 =>
      have hexp : r.nowMs ≥ cur.expiryMs := hno_live_p0 cur hs hct
      simp [hexp, outcomeGranted, outcomeState, ht]
    | P1 =>
      by_cases hexp : r.nowMs ≥ cur.expiryMs
      · simp [hexp, outcomeGranted, outcomeState, ht]
      · simp [hexp, outcomeGranted, outcomeState, ht, hct, tierRank]
    | P2 =>
      by_cases hexp : r.nowMs ≥ cur.expiryMs
      · simp [hexp, outcomeGranted, outcomeState, ht]
      · simp [hexp, outcomeGranted, outcomeState, ht, hct, tierRank]

/-- Theorem 3 (Bounded Preemption on Expiry): Any expired P1 or P2 lease is preempted in exactly
    1 step by any admission-valid request, incrementing preemptionCount by 1. -/
theorem bounded_preemption_expired (s : BrokerState) (cur : LeaseSlot) (r : AcquireReq)
    (hlease : s.lease = some cur)
    (htier : cur.tier = .P1 ∨ cur.tier = .P2)
    (hexp : r.nowMs ≥ cur.expiryMs)
    (hchk : checkLimits s r = RC_OK) :
    outcomeGranted (acquireStep s r) = true ∧
    (outcomeState (acquireStep s r)).preemptionCount = s.preemptionCount + 1 := by
  have _ := htier
  unfold acquireStep
  rw [hchk, hlease]
  simp [hexp, outcomeGranted, outcomeState]

/-- Theorem 4a (Hard Uncached Watermark Admission Gate): Any request with uncachedBytes ≥ 88,080,384
    (84 MiB, matching omega-helix vfalloc_ex) is rejected with RC_UNCACHED_LIM = 75 when holder/TTL valid. -/
theorem uncached_watermark_rejected (s : BrokerState) (r : AcquireReq)
    (hh : r.holderId > 0)
    (httl : r.ttlMs > 0)
    (hp1 : r.tier = .P1 → r.ttlMs ≤ P1_MAX_TTL_MS)
    (hge : r.uncachedBytes ≥ UNCACHED_LIMIT_B) :
    outcomeGranted (acquireStep s r) = false ∧ outcomeRc (acquireStep s r) = RC_UNCACHED_LIM := by
  have hchk : checkLimits s r = RC_UNCACHED_LIM := by
    unfold checkLimits
    have h1 : (r.holderId == 0) = false := beq_false_of_ne (by omega)
    have h2 : (r.ttlMs == 0) = false := beq_false_of_ne (by omega)
    have h3 : (r.tier == Tier.P1 && decide (r.ttlMs > P1_MAX_TTL_MS)) = false := by
      cases ht : r.tier
      · rfl
      · have hle := hp1 ht
        have hgt : decide (r.ttlMs > P1_MAX_TTL_MS) = false := by
          simp only [decide_eq_false_iff_not]
          omega
        simp [hgt]
      · rfl
    simp [h1, h2, h3, hge]
  unfold acquireStep
  rw [hchk]
  simp [RC_UNCACHED_LIM, RC_OK, outcomeGranted, outcomeRc]

/-- Theorem 4b (Uncached Watermark Trace Invariant): Across ANY arbitrary sequence of operations
    from initState, no active granted lease ever has uncachedBytes ≥ 88,080,384. -/
theorem uncached_watermark_invariant (ops : List BrokerOp) (slot : LeaseSlot)
    (h : (runTrace initState ops).lease = some slot) :
    slot.uncachedBytes < UNCACHED_LIMIT_B := by
  have hv := runTrace_preserves_valid initState ops initState_valid
  exact hv.2 slot h

/-- Theorem 5a (Safe-Mode Freezes P2 & Preserves P0): Whenever any of the 5 hard tripwires fires
    (tripMask t ≠ 0), governorStep emits exactly 1 alert (rc=80), latches Safe-Mode, denies any
    watermark-valid P2 request (rc=80), and still grants any valid P0 reflex request in 1 step. -/
theorem safemode_freezes_p2_preserves_p0 (s : BrokerState) (t : Telemetry)
    (htrip : tripMask t ≠ 0) :
    let g := governorStep s t
    g.alertsEmitted = 1 ∧
    g.rc = RC_SAFEMODE ∧
    g.nextState.safemodeMask ≠ 0 ∧
    (∀ r2 : AcquireReq,
      r2.tier = .P2 → r2.holderId > 0 → r2.ttlMs > 0 →
      r2.uncachedBytes < UNCACHED_LIMIT_B → r2.cachedMib < CACHED_SOFT_MIB →
      outcomeGranted (acquireStep g.nextState r2) = false ∧
      outcomeRc (acquireStep g.nextState r2) = RC_SAFEMODE) ∧
    (∀ r0 : AcquireReq,
      r0.tier = .P0 → r0.holderId > 0 → r0.ttlMs > 0 →
      r0.uncachedBytes < UNCACHED_LIMIT_B → r0.cachedMib < CACHED_HWM_MIB →
      (∀ cur, s.lease = some cur → cur.tier = .P0 → r0.nowMs ≥ cur.expiryMs) →
      outcomeGranted (acquireStep g.nextState r0) = true) := by
  have hne : (tripMask t == 0) = false := beq_false_of_ne htrip
  dsimp only [governorStep]
  rw [hne]
  simp only [Bool.false_eq_true, ↓reduceIte]
  refine ⟨trivial, trivial, by omega, ?_, ?_⟩
  · intro r2 ht2 hh2 httl2 hunc2 hcac2
    have hchk2 : checkLimits
        { lease := s.lease, safemodeMask := s.safemodeMask + tripMask t,
          preemptionCount := s.preemptionCount, seqNo := s.seqNo + 1, unsafeDoorbells := 0 } r2 =
        RC_SAFEMODE := by
      unfold checkLimits
      have h1 : (r2.holderId == 0) = false := beq_false_of_ne (by omega)
      have h2 : (r2.ttlMs == 0) = false := beq_false_of_ne (by omega)
      have h3 : ¬ (r2.uncachedBytes ≥ UNCACHED_LIMIT_B) := by omega
      have h4 : ¬ (r2.cachedMib ≥ CACHED_HWM_MIB) := by
        unfold CACHED_SOFT_MIB at hcac2
        unfold CACHED_HWM_MIB
        omega
      have h5 : ¬ (r2.cachedMib ≥ CACHED_SOFT_MIB) := by omega
      have hsm : (s.safemodeMask + tripMask t != 0) = true := by
        have hpos : s.safemodeMask + tripMask t ≠ 0 := by omega
        simp [bne, beq_false_of_ne hpos]
      simp [ht2, h1, h2, h3, h4, h5, hsm]
    unfold acquireStep
    rw [hchk2]
    simp [RC_SAFEMODE, RC_OK, outcomeGranted, outcomeRc]
  · intro r0 ht0 hh0 httl0 hunc0 hcac0 hno_p0
    exact (p0_non_starvation
      { lease := s.lease, safemodeMask := s.safemodeMask + tripMask t,
        preemptionCount := s.preemptionCount, seqNo := s.seqNo + 1, unsafeDoorbells := 0 }
      r0 ht0 hh0 httl0 hunc0 hcac0 hno_p0).1

/-- Theorem 5b (Nominal Zero-Alert Governance): Whenever all 5 tripwires are clean (tripMask t = 0),
    governorStep emits 0 alerts, returns RC_OK, and leaves BrokerState unmodified. -/
theorem nominal_zero_alerts (s : BrokerState) (t : Telemetry) (hclean : tripMask t = 0) :
    (governorStep s t).alertsEmitted = 0 ∧
    (governorStep s t).rc = RC_OK ∧
    (governorStep s t).nextState = s := by
  unfold governorStep
  rw [hclean]
  simp

/-! ### Mandatory Broken-Model Negative Controls -/

def nominalTel : Telemetry :=
  { tsMs := 1000, xidDelta := 0, nvidiaMods := 0, unsafeDoorbells := 0, mapsRwx := 0,
    forgedCredit := 0, spineDrift := 0, regionsDown := 0, regionsDownSec := 0,
    tempMc := 60000, uncachedBytes := 16777216, cachedMib := 32768, p2Yielded := 0 }

def liveP1Req : AcquireReq :=
  { tier := .P1, holderId := 100, nowMs := 1000, ttlMs := 5000,
    uncachedBytes := 4096, cachedMib := 32768, tempMc := 60000 }

def liveP1State : BrokerState := outcomeState (acquireStep initState liveP1Req)
def liveP1Token : Nat :=
  match liveP1State.lease with
  | some l => l.token
  | none   => 0

def liveP2Req : AcquireReq :=
  { tier := .P2, holderId := 200, nowMs := 1000, ttlMs := 5000,
    uncachedBytes := 4096, cachedMib := 32768, tempMc := 60000 }

def liveP2State : BrokerState := outcomeState (acquireStep initState liveP2Req)

/-- Neg Ctrl 1: Forged token on renew -> denied with rc=61. -/
theorem neg_ctrl_forged_token_renew :
    outcomeGranted (renewStep liveP1State 100 (liveP1Token + 1) 2000 5000) = false ∧
    outcomeRc (renewStep liveP1State 100 (liveP1Token + 1) 2000 5000) = RC_FORGED_TOKEN := by
  exact ⟨rfl, rfl⟩

/-- Neg Ctrl 2: Forged token on release -> denied with rc=61. -/
theorem neg_ctrl_forged_token_release :
    outcomeGranted (releaseStep liveP1State 100 (liveP1Token + 1)) = false ∧
    outcomeRc (releaseStep liveP1State 100 (liveP1Token + 1)) = RC_FORGED_TOKEN := by
  exact ⟨rfl, rfl⟩

/-- Neg Ctrl 3: Expired lease renewal (nowMs = 6000 ≥ expiryMs = 6000) -> denied with rc=64. -/
theorem neg_ctrl_expired_lease_renew :
    outcomeGranted (renewStep liveP1State 100 liveP1Token 6000 5000) = false ∧
    outcomeRc (renewStep liveP1State 100 liveP1Token 6000 5000) = RC_EXPIRED := by
  exact ⟨rfl, rfl⟩

/-- Neg Ctrl 4: Overlapping same-tier leases (P1 over live P1, P2 over live P2) -> denied with rc=65. -/
theorem neg_ctrl_same_tier_overlap :
    outcomeRc (acquireStep liveP1State { liveP1Req with holderId := 101, nowMs := 2000 }) = RC_SAME_TIER ∧
    outcomeRc (acquireStep liveP2State { liveP2Req with holderId := 201, nowMs := 2000 }) = RC_SAME_TIER := by
  exact ⟨rfl, rfl⟩

/-- Neg Ctrl 5: Uncached VRAM at exact 84 MiB boundary (88,080,384 B) -> denied with rc=75. -/
theorem neg_ctrl_uncached_watermark :
    outcomeGranted (acquireStep initState { liveP1Req with uncachedBytes := UNCACHED_LIMIT_B }) = false ∧
    outcomeRc (acquireStep initState { liveP1Req with uncachedBytes := UNCACHED_LIMIT_B }) = RC_UNCACHED_LIM := by
  exact ⟨rfl, rfl⟩

/-- Neg Ctrl 6: Cached VRAM HWM (98,304 MiB) & P2 soft watermark (90,112 MiB) -> denied with rc=76. -/
theorem neg_ctrl_cached_watermarks :
    outcomeRc (acquireStep initState { liveP1Req with cachedMib := CACHED_HWM_MIB }) = RC_CACHED_LIM ∧
    outcomeRc (acquireStep initState { liveP2Req with cachedMib := CACHED_SOFT_MIB }) = RC_CACHED_LIM := by
  exact ⟨rfl, rfl⟩

/-- Neg Ctrl 7: Thermal redline (85,000 mC) denies P1 and P2 (rc=77) while preserving P0. -/
theorem neg_ctrl_thermal_redline :
    outcomeRc (acquireStep initState { liveP1Req with tempMc := TEMP_CRIT_MC }) = RC_THERMAL_LIM ∧
    outcomeRc (acquireStep initState { liveP2Req with tempMc := TEMP_CRIT_MC }) = RC_THERMAL_LIM ∧
    outcomeGranted (acquireStep initState { liveP1Req with tier := .P0, tempMc := TEMP_CRIT_MC }) = true := by
  exact ⟨rfl, rfl, rfl⟩

/-- Neg Ctrl 8: Tripwire 1 (xid_delta > 0 or nvidia_mods != 0) latches Safe-Mode (mask=1, alerts=1, rc=80). -/
theorem neg_ctrl_trip1_hw_xid_nvmod :
    (governorStep initState { nominalTel with xidDelta := 1 }).mask = 1 ∧
    (governorStep initState { nominalTel with xidDelta := 1 }).alertsEmitted = 1 ∧
    (governorStep initState { nominalTel with nvidiaMods := 1 }).mask = 1 ∧
    (governorStep initState { nominalTel with nvidiaMods := 1 }).rc = RC_SAFEMODE := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- Neg Ctrl 9: Tripwire 2 (unsafe_doorbells > 0 or maps_rwx > 0) latches Safe-Mode (mask=2, alerts=1, rc=80). -/
theorem neg_ctrl_trip2_doorbell_rwx :
    (governorStep initState { nominalTel with unsafeDoorbells := 1 }).mask = 2 ∧
    (governorStep initState { nominalTel with unsafeDoorbells := 1 }).alertsEmitted = 1 ∧
    (governorStep initState { nominalTel with mapsRwx := 1 }).mask = 2 ∧
    (governorStep initState { nominalTel with mapsRwx := 1 }).rc = RC_SAFEMODE := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- Neg Ctrl 10: Tripwire 3 (forged_credit > 0 or spine_drift > 0) latches Safe-Mode (mask=4, alerts=1, rc=80). -/
theorem neg_ctrl_trip3_forged_drift :
    (governorStep initState { nominalTel with forgedCredit := 1 }).mask = 4 ∧
    (governorStep initState { nominalTel with forgedCredit := 1 }).alertsEmitted = 1 ∧
    (governorStep initState { nominalTel with spineDrift := 1 }).mask = 4 ∧
    (governorStep initState { nominalTel with spineDrift := 1 }).rc = RC_SAFEMODE := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- Neg Ctrl 11: Tripwire 4 (regions_down >= 3 && regions_down_sec > 120) trips (mask=8, rc=80);
    sub-threshold (2, 999) and (3, 120) emit 0 alerts. -/
theorem neg_ctrl_trip4_quorum_loss :
    (governorStep initState { nominalTel with regionsDown := 3, regionsDownSec := 121 }).mask = 8 ∧
    (governorStep initState { nominalTel with regionsDown := 3, regionsDownSec := 121 }).rc = RC_SAFEMODE ∧
    (governorStep initState { nominalTel with regionsDown := 2, regionsDownSec := 999 }).alertsEmitted = 0 ∧
    (governorStep initState { nominalTel with regionsDown := 3, regionsDownSec := 120 }).alertsEmitted = 0 := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- Neg Ctrl 12: Tripwire 5 (p2_yielded=1 with thermal/uncached/cached redline) trips (mask=16, rc=80);
    p2_yielded=0 emits 0 alerts. -/
theorem neg_ctrl_trip5_thermal_vram_redline :
    (governorStep initState { nominalTel with p2Yielded := 1, tempMc := TEMP_CRIT_MC }).mask = 16 ∧
    (governorStep initState { nominalTel with p2Yielded := 1, uncachedBytes := UNCACHED_LIMIT_B }).mask = 16 ∧
    (governorStep initState { nominalTel with p2Yielded := 1, cachedMib := CACHED_HWM_MIB }).mask = 16 ∧
    (governorStep initState { nominalTel with p2Yielded := 0, tempMc := TEMP_CRIT_MC }).alertsEmitted = 0 := by
  exact ⟨rfl, rfl, rfl, rfl⟩

end OmegaDrv.Rung5

/-! ### Mandatory Axiom Audit on Every Theorem -/
#print axioms OmegaDrv.Rung5.initState_valid
#print axioms OmegaDrv.Rung5.activeHolderCount_le_one
#print axioms OmegaDrv.Rung5.applyOp_preserves_valid
#print axioms OmegaDrv.Rung5.runTrace_preserves_valid
#print axioms OmegaDrv.Rung5.checkLimits_p0_ok
#print axioms OmegaDrv.Rung5.mutual_exclusion
#print axioms OmegaDrv.Rung5.p0_non_starvation
#print axioms OmegaDrv.Rung5.bounded_preemption_expired
#print axioms OmegaDrv.Rung5.uncached_watermark_rejected
#print axioms OmegaDrv.Rung5.uncached_watermark_invariant
#print axioms OmegaDrv.Rung5.safemode_freezes_p2_preserves_p0
#print axioms OmegaDrv.Rung5.nominal_zero_alerts
#print axioms OmegaDrv.Rung5.neg_ctrl_forged_token_renew
#print axioms OmegaDrv.Rung5.neg_ctrl_forged_token_release
#print axioms OmegaDrv.Rung5.neg_ctrl_expired_lease_renew
#print axioms OmegaDrv.Rung5.neg_ctrl_same_tier_overlap
#print axioms OmegaDrv.Rung5.neg_ctrl_uncached_watermark
#print axioms OmegaDrv.Rung5.neg_ctrl_cached_watermarks
#print axioms OmegaDrv.Rung5.neg_ctrl_thermal_redline
#print axioms OmegaDrv.Rung5.neg_ctrl_trip1_hw_xid_nvmod
#print axioms OmegaDrv.Rung5.neg_ctrl_trip2_doorbell_rwx
#print axioms OmegaDrv.Rung5.neg_ctrl_trip3_forged_drift
#print axioms OmegaDrv.Rung5.neg_ctrl_trip4_quorum_loss
#print axioms OmegaDrv.Rung5.neg_ctrl_trip5_thermal_vram_redline
