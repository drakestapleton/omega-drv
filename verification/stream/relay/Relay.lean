-- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-- Independent model of the named RAM layout and local scheduling facts.
-- No equivalence to arbitrary Verilog, devices or routers is assumed.
namespace Relay

def primary (i : Nat) : Nat :=
  if i < 10 then 11 * i else 11 * (i / 10) + 1 + i % 10

def ahead (i : Nat) : Nat :=
  ((List.range 32).filter fun j => decide (primary j > primary i)).length

-- The 32 decimal suffixes have no leading zeroes.
def dataLane (k : Nat) : Nat :=
  if k < 6 then 9 - k else if k < 8 then 37 - k else if k = 8 then 3
  else if k < 19 then 38 - k else if k = 19 then 2
  else if k < 30 then 39 - k else 31 - k

def bank (k : Nat) : Nat := if k < 32 then dataLane k else 32 + (54 - k)

theorem keys (i j : Nat) (hi : i < 32) (hj : j < 32)
    (same : primary i = primary j) : i = j := by
  unfold primary at same
  split at same <;> split at same <;> omega

set_option maxHeartbeats 700000 in
theorem dataRanks : ∀ k : Fin 32, ahead (dataLane k.val) = k.val := by decide

theorem dataRanksUnique : ∀ i : Fin 32, dataLane (ahead i.val) = i.val := by decide

theorem dataSmall : ∀ k : Fin 32, dataLane k.val < 32 := by decide

theorem everyBank (k : Nat) (hk : k < 55) :
    bank k < 55 ∧ (k < 32 ↔ bank k < 32) := by
  unfold bank
  by_cases h : k < 32
  · rw [ite_eq_left h]
    have b : dataLane k < 32 := dataSmall ⟨k, h⟩
    omega
  · rw [ite_eq_right h]
    omega

theorem distinctBanks (a b : Nat) (ha : a < 55) (hb : b < 55)
    (same : bank a = bank b) : a = b := by
  have group : a < 32 ↔ b < 32 := by
    rw [(everyBank a ha).2, (everyBank b hb).2, same]
  unfold bank at same
  by_cases m : a < 32
  · have n := group.mp m
    rw [ite_eq_left m, ite_eq_left n] at same
    have ar : ahead (dataLane a) = a := dataRanks ⟨a, m⟩
    have br : ahead (dataLane b) = b := dataRanks ⟨b, n⟩
    rw [same] at ar
    exact ar.symm.trans br
  · rw [ite_eq_right m, ite_eq_right (mt group.mpr m)] at same
    omega

theorem rom (k : Nat) (a : 32 ≤ k) (b : k < 55) :
    bank k - 32 = 54 - k ∧ 2 * (bank k - 32) + 1 < 46 := by
  unfold bank
  split <;> omega

theorem addresses (pc : Nat) (h : pc < 8192) :
    pc / 4 < 2048 ∧ pc % 4 < 4 ∧ 4 * (pc / 4) + pc % 4 = pc := by omega

def octet (a b c d : Nat) := a + 4 * b + 16 * c + 64 * d

theorem lanes (a b c d : Nat) (ha : a < 4) (hb : b < 4)
    (hc : c < 4) (hd : d < 4) :
    octet a b c d < 256 ∧ octet a b c d % 4 = a ∧
    (octet a b c d / 4) % 4 = b ∧ (octet a b c d / 16) % 4 = c ∧
    (octet a b c d / 64) % 4 = d := by
  unfold octet
  omega

-- Dispatch is one-hot. The simulation trace uses the binary index.
def active (chosen test : Nat) : Bool := decide (test = chosen)

theorem unique (q a b : Nat) (x : active q a = true) (y : active q b = true) :
    a = b := by
  simp [active] at x y
  exact x.trans y.symm

-- EXEC issues the request one cycle earlier for an indexed reading.
-- Holding the two-cycle result for one additional edge restores the slot.
theorem aligned (clk : Nat) : clk + 2 + 1 = (clk + 1) + 2 := by omega

-- The field opcodes are consecutive. On a one-edge delay the sample
-- agrees with a value held stable for both edges.
def validField (op : Nat) : Prop := 83 ≤ op ∧ op ≤ 85
theorem opcodes (op : Nat) : validField op ↔ op = 83 ∨ op = 84 ∨ op = 85 := by
  unfold validField
  omega

theorem sample {α : Type} (bus : Nat → α) (stage : Nat)
    (stable : bus stage = bus (stage + 1)) :
    (fun t => bus (t - 1)) (stage + 1) = bus (stage + 1) := by
  simpa using stable

-- Digest input and output are byte shifts. Each returned octet sees
-- the same prefix when the skipped shifts lie outside the read window.
theorem shiftOffset (i : Nat) (h : i < 32) :
    8 * i + 8 ≤ 256 ∧ 248 - 8 * i = 8 * (31 - i) := by omega

#print axioms keys
#print axioms dataRanks
#print axioms dataRanksUnique
#print axioms dataSmall
#print axioms distinctBanks
#print axioms everyBank
#print axioms rom
#print axioms addresses
#print axioms lanes
#print axioms unique
#print axioms aligned
#print axioms opcodes
#print axioms sample
#print axioms shiftOffset
-- A registered copy of READ predicts exactly the decoded next state
-- of either SHA input. MARK and ZERO cannot return to READ directly.
inductive State where
  | reading | mark | zero | go | waitBlock | fin | invalid
  deriving DecidableEq

open State

def afterByte (accept last edge : Bool) : State :=
  if accept then (if edge then go else if last then mark else reading) else reading

def nextState (s resume : State) (reset accept last edge at56 completed : Bool) : State :=
  if reset then reading else match s with
  | reading => afterByte accept last edge
  | mark => if edge then go else zero
  | zero => if at56 || edge then go else zero
  | go => waitBlock
  | waitBlock => if completed then resume else waitBlock
  | fin => fin
  | invalid => waitBlock

def pulse (s resume : State) (reset accept last edge completed : Bool) : Bool :=
  if reset then true
  else if s == reading then !accept || (!last && !edge)
  else s == waitBlock && completed && resume == reading

theorem readyCopy (s resume : State) (reset accept last edge at56 completed : Bool) :
    pulse s resume reset accept last edge completed = true ↔
    nextState s resume reset accept last edge at56 completed = reading := by
  cases reset
  · cases s
    · cases accept <;> cases last <;> cases edge <;> simp [nextState, pulse, afterByte]
    · cases edge <;> simp [nextState, pulse]
    · cases edge <;> cases at56 <;> simp [nextState, pulse]
    · simp [pulse, nextState]
    · cases completed <;> simp [nextState, pulse]
    · simp [pulse, nextState]
    · simp [pulse, nextState]
  · simp [pulse, nextState]

-- body_take needs a full queue and releases that one slot.
def dequeue (full grants : Bool) : Bool := full && grants
def filled (full grants valid : Bool) : Bool :=
  if (!full && valid) then true else if dequeue full grants then false else full

theorem bubble (full grants valid next : Bool)
    (takes : dequeue full grants = true) :
    dequeue (filled full grants valid) next = false := by
  simp [dequeue] at takes
  obtain ⟨rfl, rfl⟩ := takes
  rfl

-- At entry to BODY the delayed and reference counts agree. On each
-- reachable transfer the delayed count exceeds the reference by the
-- pending issue bit. Reset discards this invariant and SIZE3 restores it.
def minusOne (n : Nat) (take : Bool) := if take then n - 1 else n

theorem pending (early delayed : Nat) (issue take : Bool)
    (rel : delayed = early + issue.toNat)
    (gap : issue = true → take = false)
    (ok : take = true → 0 < early) :
    minusOne delayed issue = minusOne early take + take.toNat := by
  cases issue <;> cases take <;> simp [minusOne] at * <;> omega

theorem sameEnd (early delayed : Nat) (issue : Bool)
    (rel : delayed = early + issue.toNat) (free : issue = false) :
    (delayed = 1 ↔ early = 1) := by
  simp [free] at rel
  rw [rel]

#print axioms readyCopy
#print axioms bubble
#print axioms pending
#print axioms sameEnd
-- The last update of the digest occurs at the complete edge. On the
-- next edge WAIT_BLOCK observes completion. On the following edge CHECK
-- may enter COMPARE. Thus a two-register reduction is ready in COMPARE.
def hashLatch (h : Nat → Bool) (t : Nat) : Bool := h (t - 2)

theorem compareAt (h : Nat → Bool) (first use : Nat) (available : first + 2 ≤ use)
    (stable : ∀ t, first ≤ t → t ≤ use → h t = h first) :
    hashLatch h use = h use := by
  unfold hashLatch
  rw [stable (use-2) (by omega) (by omega), stable use (by omega) (by omega)]

-- Standard and wide hardware compare the full 40-bit size before
-- retaining its low 20 or 23 bits. The size is the payload length.
def admit (n cap : Nat) := n > 0 ∧ n + 128 + 28 < cap

theorem sameBounds (n : Nat) :
    (admit n 1048576 ↔ n / 1048576 = 0 ∧ n % 1048576 > 0 ∧ n % 1048576 < 1048420) ∧
    (admit n 8388608 ↔ n / 8388608 = 0 ∧ n % 8388608 > 0 ∧ n % 8388608 < 8388452) := by
  unfold admit
  omega

theorem narrowIncluded (n : Nat) (ok : admit n 1048576) :
    admit n 8388608 := by
  unfold admit at *
  omega

theorem counters (n : Nat) (ok : admit n 8388608) :
    n < 2^23 ∧ n + 128 + 28 < 2^24 ∧ (n + 128 + 28) * 8 < 2^27 ∧
    n + 128 + 128 + 191416 < 9437184 := by
  unfold admit at *
  omega

theorem alignBlob (b : Nat) (sm : b ≤ 4294967295) :
    b ≤ (b + 7) / 8 * 8 ∧ (b + 7) / 8 * 8 < b + 8 ∧
    (b + 7) / 8 * 8 ≤ 4294967296 := by omega

def total (n l t e b d i : Nat) :=
  n * 24 + l * 16 + t * 4 + e * 24 + (b + 7) / 8 * 8 + d * 96 + i * 32

theorem fullWidth (n l t e b d i : Nat) (hn : n < 2^32) (hl : l < 2^32)
    (ht : t < 2^32) (he : e < 2^32) (hb : b < 2^32)
    (hd : d < 2^32) (hi : i < 2^32) : total n l t e b d i < 2^40 := by
  unfold total
  omega

theorem certificate : admit 7380684 8388608 ∧ ¬ admit 7380684 1048576 ∧
    7380684 + 128 = 7380812 ∧ 7380812 + 191544 = 7572356 := by
  unfold admit
  omega

#print axioms compareAt
#print axioms sameBounds
#print axioms narrowIncluded
#print axioms counters
#print axioms alignBlob
#print axioms fullWidth
#print axioms certificate
-- During PREFIX, a transfer enters RX_CHECK in the core. If the
-- preceding transfer has not yet committed at this edge, the next byte
-- cannot be sampled at this edge. Model the delayed statement and count.
def skip {α : Type} (s : List α) (step : Bool) := if step then s.drop 1 else s

theorem prefixInv {α : Type} (delayed reference : List α) (i j : Nat)
    (advance take : Bool) (r : skip delayed advance = reference)
    (n : i + advance.toNat = j) :
    skip (skip delayed advance) take = skip reference take ∧
    (i + advance.toNat) + take.toNat = j + take.toNat := by
  rw [r, n]
  simp

theorem samplePrefix {α : Type} (delayed reference : List α) (i j : Nat)
    (advance : Bool) (r : skip delayed advance = reference)
    (n : i + advance.toNat = j) (free : advance = false) :
    delayed.head? = reference.head? ∧ i = j := by
  simp [free, skip] at r n
  rw [r, n]
  simp

theorem finalPrefix (i : Nat) :
    i = 47 ↔ i + 1 = 48 := by omega

#print axioms prefixInv
#print axioms samplePrefix
#print axioms finalPrefix
end Relay
