import Std

namespace ReceiptProfile

def p : Nat := 0xffffffff00000001

-- A legal 64-bit wire value may have all high bits set only with zero low bits.
def legal (v : Nat) : Prop := v / 4294967296 ≠ 4294967295 ∨ v % 4294967296 = 0

theorem canonical (v : Nat) (h : v < 18446744073709551616) : legal v ↔ v < p := by
  unfold legal p
  omega

theorem subtraction : (3 + p - 10) % p = 0xfffffffefffffffa := by decide

structure Row where
  x : Nat
  y : Nat
  c : Nat
  deriving DecidableEq

-- Model the five successive retirements of the Goldilocks block.
def phases (s : Row) (d : Nat) : Row :=
  let square := s.y * s.y % p
  let cube := square * s.y % p
  let part := (cube + s.x) % p
  ⟨s.y, (part + s.c) % p, (s.c + d) % p⟩

def air (s : Row) (d : Nat) : Row :=
  ⟨s.y, (s.y * s.y * s.y + s.x + s.c) % p, (s.c + d) % p⟩

theorem one (s : Row) (d : Nat) : phases s d = air s d := by
  unfold phases air
  simp only [Nat.mod_mul_mod, Nat.mod_add_mod]

def trace (step : Row → Nat → Row) (d : Nat) : Nat → Row → Row
  | 0, s => s
  | n+1, s => trace step d n (step s d)

theorem rows (s : Row) (d n : Nat) : trace phases d n s = trace air d n s := by
  induction n generalizing s with
  | zero => rfl
  | succ n ih => simp only [trace, one, ih]

theorem last (s : Row) (d : Nat) : trace phases d 31 s = trace air d (32 - 1) s :=
  rows s d 31

set_option maxRecDepth 4096 in
theorem fixture :
    let z := trace phases 15039552585096009387 31
      ⟨13902959590840961979,4103812667498872928,15197408955117555113⟩
    z.x = 18362686236932847861 ∧ z.y = 10546870277671867258 := by decide

def finish (framed digest field : Bool) : Bool := framed && digest && field
theorem condition (f d r : Bool) : finish f d r = true ↔ f = true ∧ d = true ∧ r = true := by
  cases f <;> cases d <;> cases r <;> decide

theorem bounds :
    96176 + 191416 = 287592 ∧ 287592 < 2^19 ∧
    (287592 % 64) * 8 + 1 + (447 - (287592 % 64) * 8) + 64 = 512 ∧
    2 ≤ 287592 % 64 ∧ 287592 % 64 ≤ 55 ∧ 96176 + 88 + 6 * 8 ≤ 287592 := by decide

#print axioms canonical
#print axioms subtraction
#print axioms one
#print axioms rows
#print axioms last
#print axioms fixture
#print axioms condition
#print axioms bounds

end ReceiptProfile
