import Std

namespace OmegaSlots

-- Positive edges from ISSUE. The hardware dispatches in EXEC and uses the
-- source in the following state. The ROM was already latched on edge 0.
def dispatch : Nat → Nat
  | 60 | 62 | 64 | 88 => 2
  | 2 | 36 | 42 => 4
  | 43 | 63 | 74 | 77 | 78 | 86 | 87 => 5
  | 13 | 14 | 16 | 17 | 19 | 61 | 79 | 81 | 83 | 84 | 85 => 6
  | _ => 7

-- Arrival times for the first action edge, independent of the selector.
-- The first operand is stable at edge 4 and the second at edge 5.
-- Two stages of arithmetic and a registered source can require edge 8.
def available : Nat → Nat
  | 2 | 36 | 42 => 4 + 1
  | 10 | 11 | 20 | 21 | 30 | 31 | 32 | 33 | 34 => 5 + 3
  | 12 | 13 | 14 | 16 | 17 | 79 | 81 | 83 | 84 | 85 => 5 + 2
  | 19 | 61 => 4 + 3
  | 43 => 5 + 1
  | 63 | 74 | 77 | 78 | 86 | 87 => 4 + 2
  | _ => 3

set_option maxRecDepth 4096 in
set_option maxHeartbeats 2000000 in
theorem ready : ∀ op : Fin 256, available op.val ≤ dispatch op.val + 1 := by decide
theorem stale : dispatch 2 + 1 < available 10 := by decide
theorem directJump : dispatch 60 + 1 = 3 := by decide
theorem readAddress : dispatch 42 + 1 = 5 := by decide
theorem retValue : dispatch 63 + 1 = 6 := by decide
theorem branch : dispatch 61 + 1 = 7 := by decide
theorem carry : dispatch 10 + 1 = 8 := by decide

def grouped (n l s e b d i : Nat) : Nat :=
  (((n*16+n*8)+l*16) + ((e*16+e*8)+s*4)) +
  ((d*64+d*32) + (i*32+(b+7)/8*8))

theorem length (n l s e b d i : Nat) :
    grouped n l s e b d i = 24*n + 16*l + 4*s + 24*e + (b+7)/8*8 + 96*d + 32*i := by
  unfold grouped
  omega

theorem width (n l s e b d i : Nat) (hn : n < 2^32) (hl : l < 2^32)
    (hs : s < 2^32) (he : e < 2^32) (hb : b < 2^32) (hd : d < 2^32) (hi : i < 2^32) :
    grouped n l s e b d i < 2^40 := by
  unfold grouped
  omega

theorem guard (s : Nat) :
    (s / 1048576 = 0 ∧ s % 1048576 ≠ 0 ∧ s % 1048576 < 1048420) ↔
    0 < s ∧ s < 1048420 := by omega

theorem highBit : 1048577 % 1048576 < 1048420 ∧ ¬ (1048577 / 1048576 = 0) := by decide
theorem boundary : 1048419 + 156 < 2^20 ∧ 1048420 + 156 = 2^20 := by decide

-- One decimal place, with p the previous low digit of the multiplicand.
theorem place (carry extra d p lo hi answer out : Nat)
    (h : carry + (extra + (d*lo + p*hi)) = answer + 10*out) :
    carry + extra + d*lo + p*hi = answer + out*10 := by omega
theorem margin (oldCycles newCycles slack : Nat)
    (h : newCycles * 50 + slack = oldCycles * 41) :
    newCycles * 100 + oldCycles * 18 ≤ oldCycles * 100 := by omega
theorem earlier (oldCycles newCycles oldHz newHz : Nat)
    (hp : 0 < newCycles * oldHz)
    (h : newCycles * oldHz * 101 ≤ oldCycles * newHz * 100) :
    newCycles * oldHz < oldCycles * newHz := by omega
theorem scale : 999999999 * 100000 * 10000 < 2^64 := by decide

#print axioms ready
#print axioms stale
#print axioms directJump
#print axioms readAddress
#print axioms retValue
#print axioms branch
#print axioms carry
#print axioms length
#print axioms width
#print axioms guard
#print axioms highBit
#print axioms boundary
#print axioms place
#print axioms margin
#print axioms earlier
#print axioms scale

end OmegaSlots
