import Std

namespace OmegaStream

-- Integer shape of the native v2 kernel's calc_expected_len minus the fixed header.
def payload (names levels lists exprs blobs decls imports : Nat) : Nat :=
  24*names + 16*levels + 4*lists + 24*exprs + (blobs+7)/8*8 + 96*decls + 32*imports

def stages (n l s e b d i : Nat) : Nat :=
  (n*16+n*8+l*16) + (e*16+e*8+s*4) +
  (d*64+d*32) + (i*32+(b+7)/8*8)

theorem layout (n l s e b d i : Nat) : stages n l s e b d i = payload n l s e b d i := by
  unfold stages payload
  omega

theorem noWrap (n l s e b d i : Nat)
    (h : n < 2^32 ∧ l < 2^32 ∧ s < 2^32 ∧ e < 2^32 ∧ b < 2^32 ∧ d < 2^32 ∧ i < 2^32) :
    stages n l s e b d i < 2^40 := by
  unfold stages
  omega

theorem exactLength (n : Nat) : n < 1048420 ↔ 28 + 128 + n < 1048576 := by omega
theorem tagBits (n : Nat) (h : n < 1048420) : (28 + 128 + n)*8 < 2^24 := by omega
theorem rankLength : 128 + payload 147 146 175 5227 1129 109 0 = 143740 := by decide
theorem budgetLength : 128 + payload 91 90 108 3595 522 54 0 = 96176 := by decide
theorem pairs :
    128 + 143740 + 191416 = 335284 ∧
    128 + 96176 + 191416 = 287720 ∧
    128 + 78792 + 191416 = 270336 := by decide

-- A 64-byte block, one marker byte, then a big-endian 8-byte bit length.
def padded (n : Nat) : Nat := ((n+72)/64)*64
theorem padding (n : Nat) : padded n % 64 = 0 ∧ n+9 ≤ padded n ∧ padded n < n+73 := by
  unfold padded
  omega
theorem paddingSmall (n : Nat) (h : n ≤ 256) : padded n ≤ 320 ∧ n+72 < 2^9 := by
  unfold padded
  omega

def cursor (q : Nat) := 48 + 600 + q * 2848

theorem wire : 600 + 67*2848 = 191416 ∧ cursor 67 = 191464 ∧ cursor 67 < 2^18 := by decide
theorem window (q i : Nat) (hq : q < 67) (hi : i < 2848) :
    cursor q + i < cursor 67 ∧ 304 + i < 3152 ∧ 3152 ≤ 6169 ∧ 6169 < 2^13 := by
  unfold cursor
  omega
theorem unique (q i r j : Nat) (hi : i < 2848) (hj : j < 2848)
    (he : cursor q + i = cursor r + j) : q = r ∧ i = j := by
  unfold cursor at he
  omega
theorem lastByte (q i : Nat) (hi : i < 2848) :
    cursor q + i = 191463 ↔ q = 66 ∧ i = 2847 := by
  unfold cursor
  omega
theorem lastFlag (prior : Nat) : prior = 191462 ↔ prior + 1 = 191463 := by omega

-- The unsigned relation used by the two half-word subtractors.
theorem compare (ah al bh bl : Nat) (a : al < 2^32) (b : bl < 2^32) :
    ah*2^32+al < bh*2^32+bl ↔ ah < bh ∨ ah = bh ∧ al < bl := by omega
theorem canon (hi lo : Nat) (h : hi < 2^32) (l : lo < 2^32) :
    hi*2^32+lo < 0xffffffff00000001 ↔ ¬(hi=4294967295 ∧ lo≠0) := by omega
theorem romLimit : 4534 < 2^13 ∧ 8 < 16 ∧ 16 + 32 + 256 = 304 := by decide

def pass (root payloadOK traceOK proofOK lastOK : Bool) : Bool :=
  root && payloadOK && traceOK && proofOK && lastOK
theorem allChecks (r h t p f : Bool) :
    pass r h t p f = true ↔ r = true ∧ h = true ∧ t = true ∧ p = true ∧ f = true := by
  simp [pass, and_assoc]

#print axioms layout
#print axioms noWrap
#print axioms exactLength
#print axioms tagBits
#print axioms rankLength
#print axioms budgetLength
#print axioms pairs
#print axioms padding
#print axioms paddingSmall
#print axioms wire
#print axioms window
#print axioms unique
#print axioms lastByte
#print axioms lastFlag
#print axioms compare
#print axioms canon
#print axioms romLimit
#print axioms allChecks

end OmegaStream
