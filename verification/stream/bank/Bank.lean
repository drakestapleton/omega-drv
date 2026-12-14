import Std

namespace OmegaBank

-- A frame is projected onto handshake events. The ROM is immutable for
-- the entire trace. Clocks where valid && ready is false cannot add a byte.
def lengthAt : Nat → Nat
  | 0 => 96176
  | 1 => 78792
  | 2 => 143740
  | 3 => 155424
  | 4 => 238124
  | 5 => 352072
  | 6 => 204372
  | 7 => 204380
  | _ => 0

theorem fits : ∀ i : Fin 8, 128 ≤ lengthAt i.val ∧ lengthAt i.val < 2^19 := by decide
theorem total : ((List.range 8).map lengthAt).sum = 1473080 := by decide
theorem distinct : ∀ i j : Fin 8, lengthAt i.val = lengthAt j.val → i = j := by decide

def select (b : Nat) (last : Bool) : Option Nat :=
  if last || b > 7 then none else some b

theorem exactSlot (b i : Nat) (last : Bool) :
    select b last = some i ↔ last = false ∧ b = i ∧ i < 8 := by
  cases last <;> simp [select] <;> omega

-- At the last transfer of a phase, require its chosen end marker.
-- An early true or missing final true is an error on the proof path.
def consume : Nat → Bool → List Bool → Bool
  | 0, _, [] => true
  | n + 1, terminal, b :: rest =>
      (b == (if n == 0 then terminal else false)) && consume n terminal rest
  | _, _, _ => false

def pattern : Nat → Bool → List Bool
  | 0, _ => []
  | n + 1, terminal =>
      (if n = 0 then terminal else false) :: pattern n terminal

theorem markers (n : Nat) (last : Bool) (xs : List Bool) :
    consume n last xs = true ↔ xs = pattern n last := by
  induction n generalizing xs with
  | zero => cases xs <;> simp [consume, pattern]
  | succ n ih => cases xs <;> simp [consume, pattern, ih]

theorem count (n : Nat) (last : Bool) : (pattern n last).length = n := by
  induction n <;> simp_all [pattern]

theorem slabMarkers (n : Nat) : pattern n false = List.replicate n false := by
  induction n with
  | zero => rfl
  | succ n ih => simp [pattern, List.replicate_succ, ih]

theorem proofMarkers (n : Nat) :
    pattern (n+1) true = List.replicate n false ++ [true] := by
  induction n with
  | zero => rfl
  | succ n ih => rw [pattern, ih, List.replicate_succ]; simp

theorem widths (i : Fin 8) :
    28 + lengthAt i.val < 2^21 ∧ 191416 < 2^19 ∧
    48 < 2^6 ∧ 48 + 191416 = 191464 ∧
    1 + lengthAt i.val + 191416 < 2^20 := by
  have h := fits i
  omega

structure Event where
  reset : Bool
  valid : Bool
  ready : Bool
  data : Nat

def tick (rev : List Nat) (e : Event) : List Nat :=
  if e.reset then [] else if e.valid && e.ready then e.data :: rev else rev

theorem delayed (rev : List Nat) (e : Event)
    (r : e.reset = false) (s : e.valid = false ∨ e.ready = false) :
    tick rev e = rev := by
  rcases s with a|b <;> simp_all [tick]

theorem fresh (before after : List Event) (e : Event) (r : e.reset = true) :
    (before ++ e :: after).foldl tick [] = after.foldl tick [] := by
  rw [List.foldl_append, List.foldl_cons, show tick (before.foldl tick []) e = [] by simp [tick,r]]

-- A digest collision assumption is explicit and scoped to one pinned slot.
-- The inner verifier is a parameter. These lemmas do not prove its crypto.
abbrev Bytes := List UInt8
structure Entry where
  slab : Bytes
  words : Bytes

def verdict (done ok : Bool) (rc left : Nat) : Bool :=
  done && ok && rc == 0 && left == 0

theorem drained (done ok : Bool) (rc left : Nat) :
    verdict done ok rc left = true ↔ done = true ∧ ok = true ∧ rc = 0 ∧ left = 0 := by
  simp [verdict, and_assoc]

def accept (hash : Bytes → Nat) (verify : Bytes → Bool)
    (p : Entry) (raw proof : Bytes) (m t : List Bool) : Bool :=
  (raw.length == m.length) && (proof.length == t.length) &&
  consume p.slab.length false m && consume 191416 true t &&
  (hash raw == hash p.slab) && verify (p.words ++ proof)

theorem pinned (hash : Bytes → Nat) (verify : Bytes → Bool)
    (p : Entry) (raw proof : Bytes) (m t : List Bool)
    (bind : ∀ b : Bytes, b.length = p.slab.length → hash b = hash p.slab → b = p.slab)
    (h : accept hash verify p raw proof m t = true) :
    raw = p.slab ∧ proof.length = 191416 ∧ verify (p.words ++ proof) = true := by
  simp only [accept, Bool.and_eq_true, beq_iff_eq, markers] at h
  obtain ⟨⟨⟨⟨⟨a,b⟩,c⟩,d⟩,f⟩,v⟩ := h
  rw [c, count] at a
  rw [d, count] at b
  exact ⟨bind raw a f,b,v⟩

theorem swapped (verify : Bytes → Bool) (p : Entry) (proof : Bytes)
    (h : verify (p.words ++ proof) = false) (hash : Bytes → Nat)
    (raw : Bytes) (m t : List Bool) : accept hash verify p raw proof m t = false := by
  simp [accept, h]

#print axioms fits
#print axioms total
#print axioms distinct
#print axioms exactSlot
#print axioms markers
#print axioms count
#print axioms slabMarkers
#print axioms proofMarkers
#print axioms widths
#print axioms delayed
#print axioms fresh
#print axioms drained
#print axioms pinned
#print axioms swapped

end OmegaBank
