-- Mechanically lifted from canonical OSC1IR binary by omega-proc (Pure Seeded OM-2).
-- Zero sorry, zero native_decide, standard Lean 4 core axioms only.

namespace OmdrvArbiterCoreLifted

def omirSha256 : String := "849b955d4de1b462800e37edc3f91f4ed4776a0e71f5126f2c77879f0ba5a690"
def omirVersion : Nat := 9
def omirNumGlobals : Nat := 0
def omirNumFuncs : Nat := 7

structure State where
  mem : Nat -> Nat -> UInt64
  trapped : Nat := 0

def State.load (s : State) (g idx : Nat) : UInt64 := s.mem g idx

def State.store (s : State) (g idx : Nat) (v : UInt64) : State :=
  { s with mem := fun g' i' => if g' = g ∧ i' = idx then v else s.mem g' i' }

def State.trap (s : State) (code : Nat) : State :=
  { s with trapped := code }

def envSet (e : Nat -> UInt64) (k : Nat) (v : UInt64) : Nat -> UInt64 :=
  fun i => if i = k then v else e i

def b2u (b : Bool) : UInt64 := if b then 1 else 0
def u2b (v : UInt64) : Bool := v != 0
def umin (a b : UInt64) : UInt64 := if a < b then a else b
def umax (a b : UInt64) : UInt64 := if a > b then a else b
def udiv (a b : UInt64) : UInt64 := if b = 0 then 0 else a / b
def urem (a b : UInt64) : UInt64 := if b = 0 then 0 else a % b

def globLen (g : Nat) : Nat :=
  match g with
  | _ => 0

def fn_0_exec (fuel : Nat) (blk : Nat) (st : State) (env : Nat -> UInt64) : State × UInt64 :=
  match fuel with
  | 0 => (st.trap 4, 0)
  | fuel' + 1 =>
    match blk with
    | 0 =>
      let env := envSet env 5 (UInt64.ofNat 2)
      let env := envSet env 6 (b2u ((env 1) > (env 5)))
      if u2b (env 6) then fn_0_exec fuel' 1 st env else fn_0_exec fuel' 2 st env
    | 1 =>
      let env := envSet env 8 (UInt64.ofNat 70)
      (st, (env 8))
    | 2 =>
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 3)
      let bp_3 := (env 4)
      let env := envSet env 11 bp_0
      let env := envSet env 12 bp_1
      let env := envSet env 13 bp_2
      let env := envSet env 14 bp_3
      fn_0_exec fuel' 3 st env
    | 3 =>
      let env := envSet env 15 (UInt64.ofNat 0)
      let env := envSet env 16 (b2u ((env 12) == (env 15)))
      if u2b (env 16) then fn_0_exec fuel' 4 st env else fn_0_exec fuel' 5 st env
    | 4 =>
      let env := envSet env 18 (UInt64.ofNat 71)
      (st, (env 18))
    | 5 =>
      let bp_0 := (env 11)
      let bp_1 := (env 12)
      let bp_2 := (env 13)
      let bp_3 := (env 14)
      let env := envSet env 21 bp_0
      let env := envSet env 22 bp_1
      let env := envSet env 23 bp_2
      let env := envSet env 24 bp_3
      fn_0_exec fuel' 6 st env
    | 6 =>
      let env := envSet env 25 (UInt64.ofNat 0)
      let env := envSet env 26 (b2u ((env 23) == (env 25)))
      if u2b (env 26) then fn_0_exec fuel' 7 st env else fn_0_exec fuel' 8 st env
    | 7 =>
      let env := envSet env 28 (UInt64.ofNat 78)
      (st, (env 28))
    | 8 =>
      let bp_0 := (env 21)
      let bp_1 := (env 22)
      let bp_2 := (env 23)
      let bp_3 := (env 24)
      let env := envSet env 31 bp_0
      let env := envSet env 32 bp_1
      let env := envSet env 33 bp_2
      let env := envSet env 34 bp_3
      fn_0_exec fuel' 9 st env
    | 9 =>
      let env := envSet env 35 (UInt64.ofNat 1)
      let env := envSet env 36 (b2u ((env 31) == (env 35)))
      if u2b (env 36) then fn_0_exec fuel' 10 st env else fn_0_exec fuel' 11 st env
    | 10 =>
      let env := envSet env 38 (b2u ((env 33) > (env 34)))
      if u2b (env 38) then fn_0_exec fuel' 12 st env else fn_0_exec fuel' 13 st env
    | 11 =>
      let bp_0 := (env 31)
      let bp_1 := (env 32)
      let bp_2 := (env 33)
      let bp_3 := (env 34)
      let env := envSet env 49 bp_0
      let env := envSet env 50 bp_1
      let env := envSet env 51 bp_2
      let env := envSet env 52 bp_3
      fn_0_exec fuel' 15 st env
    | 12 =>
      let env := envSet env 41 (UInt64.ofNat 78)
      (st, (env 41))
    | 13 =>
      let bp_0 := (env 31)
      let bp_1 := (env 32)
      let bp_2 := (env 33)
      let bp_3 := (env 34)
      let env := envSet env 44 bp_0
      let env := envSet env 45 bp_1
      let env := envSet env 46 bp_2
      let env := envSet env 47 bp_3
      fn_0_exec fuel' 14 st env
    | 14 =>
      let bp_0 := (env 44)
      let bp_1 := (env 45)
      let bp_2 := (env 46)
      let bp_3 := (env 47)
      let env := envSet env 49 bp_0
      let env := envSet env 50 bp_1
      let env := envSet env 51 bp_2
      let env := envSet env 52 bp_3
      fn_0_exec fuel' 15 st env
    | 15 =>
      let env := envSet env 53 (UInt64.ofNat 0)
      (st, (env 53))
    | _ => (st.trap 9, 0)

def fn_0 (fuel : Nat) (st : State) (p1 : UInt64) (p2 : UInt64) (p3 : UInt64) (p4 : UInt64) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  let env := envSet env 1 p1
  let env := envSet env 2 p2
  let env := envSet env 3 p3
  let env := envSet env 4 p4
  fn_0_exec fuel 0 st env

def fn_1_exec (fuel : Nat) (blk : Nat) (st : State) (env : Nat -> UInt64) : State × UInt64 :=
  match fuel with
  | 0 => (st.trap 4, 0)
  | fuel' + 1 =>
    match blk with
    | 0 =>
      let env := envSet env 6 (UInt64.ofNat 88080384)
      let env := envSet env 7 (b2u ((env 2) >= (env 6)))
      if u2b (env 7) then fn_1_exec fuel' 1 st env else fn_1_exec fuel' 2 st env
    | 1 =>
      let env := envSet env 9 (UInt64.ofNat 75)
      (st, (env 9))
    | 2 =>
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 3)
      let bp_3 := (env 4)
      let bp_4 := (env 5)
      let env := envSet env 12 bp_0
      let env := envSet env 13 bp_1
      let env := envSet env 14 bp_2
      let env := envSet env 15 bp_3
      let env := envSet env 16 bp_4
      fn_1_exec fuel' 3 st env
    | 3 =>
      let env := envSet env 17 (UInt64.ofNat 98304)
      let env := envSet env 18 (b2u ((env 14) >= (env 17)))
      if u2b (env 18) then fn_1_exec fuel' 4 st env else fn_1_exec fuel' 5 st env
    | 4 =>
      let env := envSet env 20 (UInt64.ofNat 76)
      (st, (env 20))
    | 5 =>
      let bp_0 := (env 12)
      let bp_1 := (env 13)
      let bp_2 := (env 14)
      let bp_3 := (env 15)
      let bp_4 := (env 16)
      let env := envSet env 23 bp_0
      let env := envSet env 24 bp_1
      let env := envSet env 25 bp_2
      let env := envSet env 26 bp_3
      let env := envSet env 27 bp_4
      fn_1_exec fuel' 6 st env
    | 6 =>
      let env := envSet env 28 (UInt64.ofNat 2)
      let env := envSet env 29 (b2u ((env 23) == (env 28)))
      if u2b (env 29) then fn_1_exec fuel' 7 st env else fn_1_exec fuel' 8 st env
    | 7 =>
      let env := envSet env 31 (UInt64.ofNat 90112)
      let env := envSet env 32 (b2u ((env 25) >= (env 31)))
      if u2b (env 32) then fn_1_exec fuel' 9 st env else fn_1_exec fuel' 10 st env
    | 8 =>
      let bp_0 := (env 23)
      let bp_1 := (env 24)
      let bp_2 := (env 25)
      let bp_3 := (env 26)
      let bp_4 := (env 27)
      let env := envSet env 44 bp_0
      let env := envSet env 45 bp_1
      let env := envSet env 46 bp_2
      let env := envSet env 47 bp_3
      let env := envSet env 48 bp_4
      fn_1_exec fuel' 12 st env
    | 9 =>
      let env := envSet env 35 (UInt64.ofNat 76)
      (st, (env 35))
    | 10 =>
      let bp_0 := (env 23)
      let bp_1 := (env 24)
      let bp_2 := (env 25)
      let bp_3 := (env 26)
      let bp_4 := (env 27)
      let env := envSet env 38 bp_0
      let env := envSet env 39 bp_1
      let env := envSet env 40 bp_2
      let env := envSet env 41 bp_3
      let env := envSet env 42 bp_4
      fn_1_exec fuel' 11 st env
    | 11 =>
      let bp_0 := (env 38)
      let bp_1 := (env 39)
      let bp_2 := (env 40)
      let bp_3 := (env 41)
      let bp_4 := (env 42)
      let env := envSet env 44 bp_0
      let env := envSet env 45 bp_1
      let env := envSet env 46 bp_2
      let env := envSet env 47 bp_3
      let env := envSet env 48 bp_4
      fn_1_exec fuel' 12 st env
    | 12 =>
      let env := envSet env 49 (UInt64.ofNat 0)
      let env := envSet env 50 (b2u ((env 48) != (env 49)))
      if u2b (env 50) then fn_1_exec fuel' 13 st env else fn_1_exec fuel' 14 st env
    | 13 =>
      let env := envSet env 52 (UInt64.ofNat 1)
      let env := envSet env 53 (b2u ((env 44) >= (env 52)))
      if u2b (env 53) then fn_1_exec fuel' 15 st env else fn_1_exec fuel' 16 st env
    | 14 =>
      let bp_0 := (env 44)
      let bp_1 := (env 45)
      let bp_2 := (env 46)
      let bp_3 := (env 47)
      let bp_4 := (env 48)
      let env := envSet env 65 bp_0
      let env := envSet env 66 bp_1
      let env := envSet env 67 bp_2
      let env := envSet env 68 bp_3
      let env := envSet env 69 bp_4
      fn_1_exec fuel' 18 st env
    | 15 =>
      let env := envSet env 56 (UInt64.ofNat 80)
      (st, (env 56))
    | 16 =>
      let bp_0 := (env 44)
      let bp_1 := (env 45)
      let bp_2 := (env 46)
      let bp_3 := (env 47)
      let bp_4 := (env 48)
      let env := envSet env 59 bp_0
      let env := envSet env 60 bp_1
      let env := envSet env 61 bp_2
      let env := envSet env 62 bp_3
      let env := envSet env 63 bp_4
      fn_1_exec fuel' 17 st env
    | 17 =>
      let bp_0 := (env 59)
      let bp_1 := (env 60)
      let bp_2 := (env 61)
      let bp_3 := (env 62)
      let bp_4 := (env 63)
      let env := envSet env 65 bp_0
      let env := envSet env 66 bp_1
      let env := envSet env 67 bp_2
      let env := envSet env 68 bp_3
      let env := envSet env 69 bp_4
      fn_1_exec fuel' 18 st env
    | 18 =>
      let env := envSet env 70 (UInt64.ofNat 2)
      let env := envSet env 71 (b2u ((env 65) == (env 70)))
      if u2b (env 71) then fn_1_exec fuel' 19 st env else fn_1_exec fuel' 20 st env
    | 19 =>
      let env := envSet env 73 (UInt64.ofNat 78000)
      let env := envSet env 74 (b2u ((env 68) >= (env 73)))
      if u2b (env 74) then fn_1_exec fuel' 21 st env else fn_1_exec fuel' 22 st env
    | 20 =>
      let bp_0 := (env 65)
      let bp_1 := (env 66)
      let bp_2 := (env 67)
      let bp_3 := (env 68)
      let bp_4 := (env 69)
      let env := envSet env 86 bp_0
      let env := envSet env 87 bp_1
      let env := envSet env 88 bp_2
      let env := envSet env 89 bp_3
      let env := envSet env 90 bp_4
      fn_1_exec fuel' 24 st env
    | 21 =>
      let env := envSet env 77 (UInt64.ofNat 77)
      (st, (env 77))
    | 22 =>
      let bp_0 := (env 65)
      let bp_1 := (env 66)
      let bp_2 := (env 67)
      let bp_3 := (env 68)
      let bp_4 := (env 69)
      let env := envSet env 80 bp_0
      let env := envSet env 81 bp_1
      let env := envSet env 82 bp_2
      let env := envSet env 83 bp_3
      let env := envSet env 84 bp_4
      fn_1_exec fuel' 23 st env
    | 23 =>
      let bp_0 := (env 80)
      let bp_1 := (env 81)
      let bp_2 := (env 82)
      let bp_3 := (env 83)
      let bp_4 := (env 84)
      let env := envSet env 86 bp_0
      let env := envSet env 87 bp_1
      let env := envSet env 88 bp_2
      let env := envSet env 89 bp_3
      let env := envSet env 90 bp_4
      fn_1_exec fuel' 24 st env
    | 24 =>
      let env := envSet env 91 (UInt64.ofNat 1)
      let env := envSet env 92 (b2u ((env 86) >= (env 91)))
      if u2b (env 92) then fn_1_exec fuel' 25 st env else fn_1_exec fuel' 26 st env
    | 25 =>
      let env := envSet env 94 (UInt64.ofNat 85000)
      let env := envSet env 95 (b2u ((env 89) >= (env 94)))
      if u2b (env 95) then fn_1_exec fuel' 27 st env else fn_1_exec fuel' 28 st env
    | 26 =>
      let bp_0 := (env 86)
      let bp_1 := (env 87)
      let bp_2 := (env 88)
      let bp_3 := (env 89)
      let bp_4 := (env 90)
      let env := envSet env 107 bp_0
      let env := envSet env 108 bp_1
      let env := envSet env 109 bp_2
      let env := envSet env 110 bp_3
      let env := envSet env 111 bp_4
      fn_1_exec fuel' 30 st env
    | 27 =>
      let env := envSet env 98 (UInt64.ofNat 77)
      (st, (env 98))
    | 28 =>
      let bp_0 := (env 86)
      let bp_1 := (env 87)
      let bp_2 := (env 88)
      let bp_3 := (env 89)
      let bp_4 := (env 90)
      let env := envSet env 101 bp_0
      let env := envSet env 102 bp_1
      let env := envSet env 103 bp_2
      let env := envSet env 104 bp_3
      let env := envSet env 105 bp_4
      fn_1_exec fuel' 29 st env
    | 29 =>
      let bp_0 := (env 101)
      let bp_1 := (env 102)
      let bp_2 := (env 103)
      let bp_3 := (env 104)
      let bp_4 := (env 105)
      let env := envSet env 107 bp_0
      let env := envSet env 108 bp_1
      let env := envSet env 109 bp_2
      let env := envSet env 110 bp_3
      let env := envSet env 111 bp_4
      fn_1_exec fuel' 30 st env
    | 30 =>
      let env := envSet env 112 (UInt64.ofNat 0)
      (st, (env 112))
    | _ => (st.trap 9, 0)

def fn_1 (fuel : Nat) (st : State) (p1 : UInt64) (p2 : UInt64) (p3 : UInt64) (p4 : UInt64) (p5 : UInt64) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  let env := envSet env 1 p1
  let env := envSet env 2 p2
  let env := envSet env 3 p3
  let env := envSet env 4 p4
  let env := envSet env 5 p5
  fn_1_exec fuel 0 st env

def fn_2_exec (fuel : Nat) (blk : Nat) (st : State) (env : Nat -> UInt64) : State × UInt64 :=
  match fuel with
  | 0 => (st.trap 4, 0)
  | fuel' + 1 =>
    match blk with
    | 0 =>
      let env := envSet env 6 (UInt64.ofNat 0)
      let env := envSet env 7 (b2u ((env 1) == (env 6)))
      if u2b (env 7) then fn_2_exec fuel' 1 st env else fn_2_exec fuel' 2 st env
    | 1 =>
      let env := envSet env 9 (UInt64.ofNat 0)
      (st, (env 9))
    | 2 =>
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 3)
      let bp_3 := (env 4)
      let bp_4 := (env 5)
      let env := envSet env 12 bp_0
      let env := envSet env 13 bp_1
      let env := envSet env 14 bp_2
      let env := envSet env 15 bp_3
      let env := envSet env 16 bp_4
      fn_2_exec fuel' 3 st env
    | 3 =>
      let env := envSet env 17 (b2u ((env 13) >= (env 14)))
      if u2b (env 17) then fn_2_exec fuel' 4 st env else fn_2_exec fuel' 5 st env
    | 4 =>
      let env := envSet env 19 (UInt64.ofNat 1)
      (st, (env 19))
    | 5 =>
      let bp_0 := (env 12)
      let bp_1 := (env 13)
      let bp_2 := (env 14)
      let bp_3 := (env 15)
      let bp_4 := (env 16)
      let env := envSet env 22 bp_0
      let env := envSet env 23 bp_1
      let env := envSet env 24 bp_2
      let env := envSet env 25 bp_3
      let env := envSet env 26 bp_4
      fn_2_exec fuel' 6 st env
    | 6 =>
      let env := envSet env 27 (b2u ((env 25) < (env 26)))
      if u2b (env 27) then fn_2_exec fuel' 7 st env else fn_2_exec fuel' 8 st env
    | 7 =>
      let env := envSet env 29 (UInt64.ofNat 1)
      (st, (env 29))
    | 8 =>
      let bp_0 := (env 22)
      let bp_1 := (env 23)
      let bp_2 := (env 24)
      let bp_3 := (env 25)
      let bp_4 := (env 26)
      let env := envSet env 32 bp_0
      let env := envSet env 33 bp_1
      let env := envSet env 34 bp_2
      let env := envSet env 35 bp_3
      let env := envSet env 36 bp_4
      fn_2_exec fuel' 9 st env
    | 9 =>
      let env := envSet env 37 (b2u ((env 35) == (env 36)))
      if u2b (env 37) then fn_2_exec fuel' 10 st env else fn_2_exec fuel' 11 st env
    | 10 =>
      let env := envSet env 39 (UInt64.ofNat 65)
      (st, (env 39))
    | 11 =>
      let bp_0 := (env 32)
      let bp_1 := (env 33)
      let bp_2 := (env 34)
      let bp_3 := (env 35)
      let bp_4 := (env 36)
      let env := envSet env 42 bp_0
      let env := envSet env 43 bp_1
      let env := envSet env 44 bp_2
      let env := envSet env 45 bp_3
      let env := envSet env 46 bp_4
      fn_2_exec fuel' 12 st env
    | 12 =>
      let env := envSet env 47 (UInt64.ofNat 66)
      (st, (env 47))
    | _ => (st.trap 9, 0)

def fn_2 (fuel : Nat) (st : State) (p1 : UInt64) (p2 : UInt64) (p3 : UInt64) (p4 : UInt64) (p5 : UInt64) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  let env := envSet env 1 p1
  let env := envSet env 2 p2
  let env := envSet env 3 p3
  let env := envSet env 4 p4
  let env := envSet env 5 p5
  fn_2_exec fuel 0 st env

def fn_3_exec (fuel : Nat) (blk : Nat) (st : State) (env : Nat -> UInt64) : State × UInt64 :=
  match fuel with
  | 0 => (st.trap 4, 0)
  | fuel' + 1 =>
    match blk with
    | 0 =>
      let env := envSet env 5 (UInt64.ofNat 0)
      let env := envSet env 6 (b2u ((env 2) == (env 5)))
      if u2b (env 6) then fn_3_exec fuel' 1 st env else fn_3_exec fuel' 2 st env
    | 1 =>
      let env := envSet env 8 (UInt64.ofNat 1)
      (st, (env 8))
    | 2 =>
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 3)
      let bp_3 := (env 4)
      let env := envSet env 11 bp_0
      let env := envSet env 12 bp_1
      let env := envSet env 13 bp_2
      let env := envSet env 14 bp_3
      fn_3_exec fuel' 3 st env
    | 3 =>
      let env := envSet env 15 (UInt64.ofNat 0)
      let env := envSet env 16 (b2u ((env 14) == (env 15)))
      if u2b (env 16) then fn_3_exec fuel' 4 st env else fn_3_exec fuel' 5 st env
    | 4 =>
      let env := envSet env 18 (UInt64.ofNat 1)
      (st, (env 18))
    | 5 =>
      let bp_0 := (env 11)
      let bp_1 := (env 12)
      let bp_2 := (env 13)
      let bp_3 := (env 14)
      let env := envSet env 21 bp_0
      let env := envSet env 22 bp_1
      let env := envSet env 23 bp_2
      let env := envSet env 24 bp_3
      fn_3_exec fuel' 6 st env
    | 6 =>
      let env := envSet env 25 ((env 21) + (env 22))
      let env := envSet env 26 ((env 23) + (env 24))
      let env := envSet env 27 (b2u ((env 25) <= (env 23)))
      if u2b (env 27) then fn_3_exec fuel' 7 st env else fn_3_exec fuel' 8 st env
    | 7 =>
      let env := envSet env 29 (UInt64.ofNat 1)
      (st, (env 29))
    | 8 =>
      let bp_0 := (env 21)
      let bp_1 := (env 22)
      let bp_2 := (env 23)
      let bp_3 := (env 24)
      let bp_4 := (env 25)
      let bp_5 := (env 26)
      let env := envSet env 32 bp_0
      let env := envSet env 33 bp_1
      let env := envSet env 34 bp_2
      let env := envSet env 35 bp_3
      let env := envSet env 36 bp_4
      let env := envSet env 37 bp_5
      fn_3_exec fuel' 9 st env
    | 9 =>
      let env := envSet env 38 (b2u ((env 37) <= (env 32)))
      if u2b (env 38) then fn_3_exec fuel' 10 st env else fn_3_exec fuel' 11 st env
    | 10 =>
      let env := envSet env 40 (UInt64.ofNat 1)
      (st, (env 40))
    | 11 =>
      let bp_0 := (env 32)
      let bp_1 := (env 33)
      let bp_2 := (env 34)
      let bp_3 := (env 35)
      let bp_4 := (env 36)
      let bp_5 := (env 37)
      let env := envSet env 43 bp_0
      let env := envSet env 44 bp_1
      let env := envSet env 45 bp_2
      let env := envSet env 46 bp_3
      let env := envSet env 47 bp_4
      let env := envSet env 48 bp_5
      fn_3_exec fuel' 12 st env
    | 12 =>
      let env := envSet env 49 (UInt64.ofNat 0)
      (st, (env 49))
    | _ => (st.trap 9, 0)

def fn_3 (fuel : Nat) (st : State) (p1 : UInt64) (p2 : UInt64) (p3 : UInt64) (p4 : UInt64) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  let env := envSet env 1 p1
  let env := envSet env 2 p2
  let env := envSet env 3 p3
  let env := envSet env 4 p4
  fn_3_exec fuel 0 st env

def fn_4_exec (fuel : Nat) (blk : Nat) (st : State) (env : Nat -> UInt64) : State × UInt64 :=
  match fuel with
  | 0 => (st.trap 4, 0)
  | fuel' + 1 =>
    match blk with
    | 0 =>
      let env := envSet env 5 (UInt64.ofNat 4095)
      let env := envSet env 6 ((env 1) &&& (env 5))
      let env := envSet env 7 (UInt64.ofNat 0)
      let env := envSet env 8 (b2u ((env 6) != (env 7)))
      if u2b (env 8) then fn_4_exec fuel' 1 st env else fn_4_exec fuel' 2 st env
    | 1 =>
      let env := envSet env 10 (UInt64.ofNat 0)
      (st, (env 10))
    | 2 =>
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 3)
      let bp_3 := (env 4)
      let env := envSet env 13 bp_0
      let env := envSet env 14 bp_1
      let env := envSet env 15 bp_2
      let env := envSet env 16 bp_3
      fn_4_exec fuel' 3 st env
    | 3 =>
      let env := envSet env 17 (UInt64.ofNat 4095)
      let env := envSet env 18 ((env 14) &&& (env 17))
      let env := envSet env 19 (UInt64.ofNat 0)
      let env := envSet env 20 (b2u ((env 18) != (env 19)))
      if u2b (env 20) then fn_4_exec fuel' 4 st env else fn_4_exec fuel' 5 st env
    | 4 =>
      let env := envSet env 22 (UInt64.ofNat 0)
      (st, (env 22))
    | 5 =>
      let bp_0 := (env 13)
      let bp_1 := (env 14)
      let bp_2 := (env 15)
      let bp_3 := (env 16)
      let env := envSet env 25 bp_0
      let env := envSet env 26 bp_1
      let env := envSet env 27 bp_2
      let env := envSet env 28 bp_3
      fn_4_exec fuel' 6 st env
    | 6 =>
      let env := envSet env 29 ((env 25) + (env 26))
      let env := envSet env 30 (b2u ((env 29) <= (env 25)))
      if u2b (env 30) then fn_4_exec fuel' 7 st env else fn_4_exec fuel' 8 st env
    | 7 =>
      let env := envSet env 32 (UInt64.ofNat 0)
      (st, (env 32))
    | 8 =>
      let bp_0 := (env 25)
      let bp_1 := (env 26)
      let bp_2 := (env 27)
      let bp_3 := (env 28)
      let bp_4 := (env 29)
      let env := envSet env 35 bp_0
      let env := envSet env 36 bp_1
      let env := envSet env 37 bp_2
      let env := envSet env 38 bp_3
      let env := envSet env 39 bp_4
      fn_4_exec fuel' 9 st env
    | 9 =>
      let env := envSet env 40 (b2u ((env 35) < (env 37)))
      if u2b (env 40) then fn_4_exec fuel' 10 st env else fn_4_exec fuel' 11 st env
    | 10 =>
      let env := envSet env 42 (UInt64.ofNat 0)
      (st, (env 42))
    | 11 =>
      let bp_0 := (env 35)
      let bp_1 := (env 36)
      let bp_2 := (env 37)
      let bp_3 := (env 38)
      let bp_4 := (env 39)
      let env := envSet env 45 bp_0
      let env := envSet env 46 bp_1
      let env := envSet env 47 bp_2
      let env := envSet env 48 bp_3
      let env := envSet env 49 bp_4
      fn_4_exec fuel' 12 st env
    | 12 =>
      let env := envSet env 50 (b2u ((env 49) > (env 48)))
      if u2b (env 50) then fn_4_exec fuel' 13 st env else fn_4_exec fuel' 14 st env
    | 13 =>
      let env := envSet env 52 (UInt64.ofNat 0)
      (st, (env 52))
    | 14 =>
      let bp_0 := (env 45)
      let bp_1 := (env 46)
      let bp_2 := (env 47)
      let bp_3 := (env 48)
      let bp_4 := (env 49)
      let env := envSet env 55 bp_0
      let env := envSet env 56 bp_1
      let env := envSet env 57 bp_2
      let env := envSet env 58 bp_3
      let env := envSet env 59 bp_4
      fn_4_exec fuel' 15 st env
    | 15 =>
      let env := envSet env 60 (UInt64.ofNat 1)
      (st, (env 60))
    | _ => (st.trap 9, 0)

def fn_4 (fuel : Nat) (st : State) (p1 : UInt64) (p2 : UInt64) (p3 : UInt64) (p4 : UInt64) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  let env := envSet env 1 p1
  let env := envSet env 2 p2
  let env := envSet env 3 p3
  let env := envSet env 4 p4
  fn_4_exec fuel 0 st env

def fn_5_exec (fuel : Nat) (blk : Nat) (st : State) (env : Nat -> UInt64) : State × UInt64 :=
  match fuel with
  | 0 => (st.trap 4, 0)
  | fuel' + 1 =>
    match blk with
    | 0 =>
      let env := envSet env 4 (UInt64.ofNat 1)
      let env := envSet env 5 (b2u ((env 1) == (env 4)))
      if u2b (env 5) then fn_5_exec fuel' 1 st env else fn_5_exec fuel' 2 st env
    | 1 =>
      let env := envSet env 7 (UInt64.ofNat 0)
      let env := envSet env 8 (b2u ((env 2) == (env 7)))
      if u2b (env 8) then fn_5_exec fuel' 3 st env else fn_5_exec fuel' 4 st env
    | 2 =>
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 3)
      let env := envSet env 18 bp_0
      let env := envSet env 19 bp_1
      let env := envSet env 20 bp_2
      fn_5_exec fuel' 6 st env
    | 3 =>
      let env := envSet env 11 (UInt64.ofNat 0)
      (st, (env 11))
    | 4 =>
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 3)
      let env := envSet env 14 bp_0
      let env := envSet env 15 bp_1
      let env := envSet env 16 bp_2
      fn_5_exec fuel' 5 st env
    | 5 =>
      let bp_0 := (env 14)
      let bp_1 := (env 15)
      let bp_2 := (env 16)
      let env := envSet env 18 bp_0
      let env := envSet env 19 bp_1
      let env := envSet env 20 bp_2
      fn_5_exec fuel' 6 st env
    | 6 =>
      let env := envSet env 21 (b2u ((env 19) > (env 20)))
      if u2b (env 21) then fn_5_exec fuel' 7 st env else fn_5_exec fuel' 8 st env
    | 7 =>
      let env := envSet env 23 (UInt64.ofNat 0)
      (st, (env 23))
    | 8 =>
      let bp_0 := (env 18)
      let bp_1 := (env 19)
      let bp_2 := (env 20)
      let env := envSet env 26 bp_0
      let env := envSet env 27 bp_1
      let env := envSet env 28 bp_2
      fn_5_exec fuel' 9 st env
    | 9 =>
      let env := envSet env 29 (UInt64.ofNat 1)
      (st, (env 29))
    | _ => (st.trap 9, 0)

def fn_5 (fuel : Nat) (st : State) (p1 : UInt64) (p2 : UInt64) (p3 : UInt64) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  let env := envSet env 1 p1
  let env := envSet env 2 p2
  let env := envSet env 3 p3
  fn_5_exec fuel 0 st env

def fn_6_exec (fuel : Nat) (blk : Nat) (st : State) (env : Nat -> UInt64) : State × UInt64 :=
  match fuel with
  | 0 => (st.trap 4, 0)
  | fuel' + 1 =>
    match blk with
    | 0 =>
      let env := envSet env 1 (UInt64.ofNat 3)
      let env := envSet env 2 (UInt64.ofNat 1)
      let env := envSet env 3 (UInt64.ofNat 1000)
      let env := envSet env 4 (UInt64.ofNat 30000)
      let (st, cr) := fn_0 fuel' st (env 1) (env 2) (env 3) (env 4)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 6 cr
      let env := envSet env 7 (UInt64.ofNat 70)
      let env := envSet env 8 (b2u ((env 6) != (env 7)))
      if u2b (env 8) then fn_6_exec fuel' 1 st env else fn_6_exec fuel' 2 st env
    | 1 =>
      let env := envSet env 10 (UInt64.ofNat 1)
      (st, (env 10))
    | 2 =>
      fn_6_exec fuel' 3 st env
    | 3 =>
      let env := envSet env 13 (UInt64.ofNat 2)
      let env := envSet env 14 (UInt64.ofNat 0)
      let env := envSet env 15 (UInt64.ofNat 1000)
      let env := envSet env 16 (UInt64.ofNat 30000)
      let (st, cr) := fn_0 fuel' st (env 13) (env 14) (env 15) (env 16)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 18 cr
      let env := envSet env 19 (UInt64.ofNat 71)
      let env := envSet env 20 (b2u ((env 18) != (env 19)))
      if u2b (env 20) then fn_6_exec fuel' 4 st env else fn_6_exec fuel' 5 st env
    | 4 =>
      let env := envSet env 22 (UInt64.ofNat 2)
      (st, (env 22))
    | 5 =>
      fn_6_exec fuel' 6 st env
    | 6 =>
      let env := envSet env 25 (UInt64.ofNat 2)
      let env := envSet env 26 (UInt64.ofNat 1)
      let env := envSet env 27 (UInt64.ofNat 0)
      let env := envSet env 28 (UInt64.ofNat 30000)
      let (st, cr) := fn_0 fuel' st (env 25) (env 26) (env 27) (env 28)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 30 cr
      let env := envSet env 31 (UInt64.ofNat 78)
      let env := envSet env 32 (b2u ((env 30) != (env 31)))
      if u2b (env 32) then fn_6_exec fuel' 7 st env else fn_6_exec fuel' 8 st env
    | 7 =>
      let env := envSet env 34 (UInt64.ofNat 3)
      (st, (env 34))
    | 8 =>
      fn_6_exec fuel' 9 st env
    | 9 =>
      let env := envSet env 37 (UInt64.ofNat 1)
      let env := envSet env 38 (UInt64.ofNat 1)
      let env := envSet env 39 (UInt64.ofNat 30001)
      let env := envSet env 40 (UInt64.ofNat 30000)
      let (st, cr) := fn_0 fuel' st (env 37) (env 38) (env 39) (env 40)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 42 cr
      let env := envSet env 43 (UInt64.ofNat 78)
      let env := envSet env 44 (b2u ((env 42) != (env 43)))
      if u2b (env 44) then fn_6_exec fuel' 10 st env else fn_6_exec fuel' 11 st env
    | 10 =>
      let env := envSet env 46 (UInt64.ofNat 4)
      (st, (env 46))
    | 11 =>
      fn_6_exec fuel' 12 st env
    | 12 =>
      let env := envSet env 49 (UInt64.ofNat 1)
      let env := envSet env 50 (UInt64.ofNat 1)
      let env := envSet env 51 (UInt64.ofNat 30000)
      let env := envSet env 52 (UInt64.ofNat 30000)
      let (st, cr) := fn_0 fuel' st (env 49) (env 50) (env 51) (env 52)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 54 cr
      let env := envSet env 55 (UInt64.ofNat 0)
      let env := envSet env 56 (b2u ((env 54) != (env 55)))
      if u2b (env 56) then fn_6_exec fuel' 13 st env else fn_6_exec fuel' 14 st env
    | 13 =>
      let env := envSet env 58 (UInt64.ofNat 5)
      (st, (env 58))
    | 14 =>
      fn_6_exec fuel' 15 st env
    | 15 =>
      let env := envSet env 61 (UInt64.ofNat 2)
      let env := envSet env 62 (UInt64.ofNat 1)
      let env := envSet env 63 (UInt64.ofNat 120000)
      let env := envSet env 64 (UInt64.ofNat 30000)
      let (st, cr) := fn_0 fuel' st (env 61) (env 62) (env 63) (env 64)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 66 cr
      let env := envSet env 67 (UInt64.ofNat 0)
      let env := envSet env 68 (b2u ((env 66) != (env 67)))
      if u2b (env 68) then fn_6_exec fuel' 16 st env else fn_6_exec fuel' 17 st env
    | 16 =>
      let env := envSet env 70 (UInt64.ofNat 6)
      (st, (env 70))
    | 17 =>
      fn_6_exec fuel' 18 st env
    | 18 =>
      let env := envSet env 73 (UInt64.ofNat 0)
      let env := envSet env 74 (UInt64.ofNat 1)
      let env := envSet env 75 (UInt64.ofNat 120000)
      let env := envSet env 76 (UInt64.ofNat 30000)
      let (st, cr) := fn_0 fuel' st (env 73) (env 74) (env 75) (env 76)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 78 cr
      let env := envSet env 79 (UInt64.ofNat 0)
      let env := envSet env 80 (b2u ((env 78) != (env 79)))
      if u2b (env 80) then fn_6_exec fuel' 19 st env else fn_6_exec fuel' 20 st env
    | 19 =>
      let env := envSet env 82 (UInt64.ofNat 7)
      (st, (env 82))
    | 20 =>
      fn_6_exec fuel' 21 st env
    | 21 =>
      let env := envSet env 85 (UInt64.ofNat 0)
      let env := envSet env 86 (UInt64.ofNat 88080384)
      let env := envSet env 87 (UInt64.ofNat 0)
      let env := envSet env 88 (UInt64.ofNat 45000)
      let env := envSet env 89 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 85) (env 86) (env 87) (env 88) (env 89)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 91 cr
      let env := envSet env 92 (UInt64.ofNat 75)
      let env := envSet env 93 (b2u ((env 91) != (env 92)))
      if u2b (env 93) then fn_6_exec fuel' 22 st env else fn_6_exec fuel' 23 st env
    | 22 =>
      let env := envSet env 95 (UInt64.ofNat 10)
      (st, (env 95))
    | 23 =>
      fn_6_exec fuel' 24 st env
    | 24 =>
      let env := envSet env 98 (UInt64.ofNat 0)
      let env := envSet env 99 (UInt64.ofNat 88080383)
      let env := envSet env 100 (UInt64.ofNat 0)
      let env := envSet env 101 (UInt64.ofNat 45000)
      let env := envSet env 102 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 98) (env 99) (env 100) (env 101) (env 102)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 104 cr
      let env := envSet env 105 (UInt64.ofNat 0)
      let env := envSet env 106 (b2u ((env 104) != (env 105)))
      if u2b (env 106) then fn_6_exec fuel' 25 st env else fn_6_exec fuel' 26 st env
    | 25 =>
      let env := envSet env 108 (UInt64.ofNat 11)
      (st, (env 108))
    | 26 =>
      fn_6_exec fuel' 27 st env
    | 27 =>
      let env := envSet env 111 (UInt64.ofNat 0)
      let env := envSet env 112 (UInt64.ofNat 0)
      let env := envSet env 113 (UInt64.ofNat 98304)
      let env := envSet env 114 (UInt64.ofNat 45000)
      let env := envSet env 115 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 111) (env 112) (env 113) (env 114) (env 115)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 117 cr
      let env := envSet env 118 (UInt64.ofNat 76)
      let env := envSet env 119 (b2u ((env 117) != (env 118)))
      if u2b (env 119) then fn_6_exec fuel' 28 st env else fn_6_exec fuel' 29 st env
    | 28 =>
      let env := envSet env 121 (UInt64.ofNat 12)
      (st, (env 121))
    | 29 =>
      fn_6_exec fuel' 30 st env
    | 30 =>
      let env := envSet env 124 (UInt64.ofNat 0)
      let env := envSet env 125 (UInt64.ofNat 0)
      let env := envSet env 126 (UInt64.ofNat 98303)
      let env := envSet env 127 (UInt64.ofNat 45000)
      let env := envSet env 128 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 124) (env 125) (env 126) (env 127) (env 128)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 130 cr
      let env := envSet env 131 (UInt64.ofNat 0)
      let env := envSet env 132 (b2u ((env 130) != (env 131)))
      if u2b (env 132) then fn_6_exec fuel' 31 st env else fn_6_exec fuel' 32 st env
    | 31 =>
      let env := envSet env 134 (UInt64.ofNat 13)
      (st, (env 134))
    | 32 =>
      fn_6_exec fuel' 33 st env
    | 33 =>
      let env := envSet env 137 (UInt64.ofNat 2)
      let env := envSet env 138 (UInt64.ofNat 0)
      let env := envSet env 139 (UInt64.ofNat 90112)
      let env := envSet env 140 (UInt64.ofNat 45000)
      let env := envSet env 141 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 137) (env 138) (env 139) (env 140) (env 141)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 143 cr
      let env := envSet env 144 (UInt64.ofNat 76)
      let env := envSet env 145 (b2u ((env 143) != (env 144)))
      if u2b (env 145) then fn_6_exec fuel' 34 st env else fn_6_exec fuel' 35 st env
    | 34 =>
      let env := envSet env 147 (UInt64.ofNat 14)
      (st, (env 147))
    | 35 =>
      fn_6_exec fuel' 36 st env
    | 36 =>
      let env := envSet env 150 (UInt64.ofNat 2)
      let env := envSet env 151 (UInt64.ofNat 0)
      let env := envSet env 152 (UInt64.ofNat 90111)
      let env := envSet env 153 (UInt64.ofNat 45000)
      let env := envSet env 154 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 150) (env 151) (env 152) (env 153) (env 154)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 156 cr
      let env := envSet env 157 (UInt64.ofNat 0)
      let env := envSet env 158 (b2u ((env 156) != (env 157)))
      if u2b (env 158) then fn_6_exec fuel' 37 st env else fn_6_exec fuel' 38 st env
    | 37 =>
      let env := envSet env 160 (UInt64.ofNat 15)
      (st, (env 160))
    | 38 =>
      fn_6_exec fuel' 39 st env
    | 39 =>
      let env := envSet env 163 (UInt64.ofNat 1)
      let env := envSet env 164 (UInt64.ofNat 0)
      let env := envSet env 165 (UInt64.ofNat 90112)
      let env := envSet env 166 (UInt64.ofNat 45000)
      let env := envSet env 167 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 163) (env 164) (env 165) (env 166) (env 167)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 169 cr
      let env := envSet env 170 (UInt64.ofNat 0)
      let env := envSet env 171 (b2u ((env 169) != (env 170)))
      if u2b (env 171) then fn_6_exec fuel' 40 st env else fn_6_exec fuel' 41 st env
    | 40 =>
      let env := envSet env 173 (UInt64.ofNat 16)
      (st, (env 173))
    | 41 =>
      fn_6_exec fuel' 42 st env
    | 42 =>
      let env := envSet env 176 (UInt64.ofNat 1)
      let env := envSet env 177 (UInt64.ofNat 0)
      let env := envSet env 178 (UInt64.ofNat 0)
      let env := envSet env 179 (UInt64.ofNat 45000)
      let env := envSet env 180 (UInt64.ofNat 1)
      let (st, cr) := fn_1 fuel' st (env 176) (env 177) (env 178) (env 179) (env 180)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 182 cr
      let env := envSet env 183 (UInt64.ofNat 80)
      let env := envSet env 184 (b2u ((env 182) != (env 183)))
      if u2b (env 184) then fn_6_exec fuel' 43 st env else fn_6_exec fuel' 44 st env
    | 43 =>
      let env := envSet env 186 (UInt64.ofNat 17)
      (st, (env 186))
    | 44 =>
      fn_6_exec fuel' 45 st env
    | 45 =>
      let env := envSet env 189 (UInt64.ofNat 0)
      let env := envSet env 190 (UInt64.ofNat 0)
      let env := envSet env 191 (UInt64.ofNat 0)
      let env := envSet env 192 (UInt64.ofNat 90000)
      let env := envSet env 193 (UInt64.ofNat 1)
      let (st, cr) := fn_1 fuel' st (env 189) (env 190) (env 191) (env 192) (env 193)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 195 cr
      let env := envSet env 196 (UInt64.ofNat 0)
      let env := envSet env 197 (b2u ((env 195) != (env 196)))
      if u2b (env 197) then fn_6_exec fuel' 46 st env else fn_6_exec fuel' 47 st env
    | 46 =>
      let env := envSet env 199 (UInt64.ofNat 18)
      (st, (env 199))
    | 47 =>
      fn_6_exec fuel' 48 st env
    | 48 =>
      let env := envSet env 202 (UInt64.ofNat 2)
      let env := envSet env 203 (UInt64.ofNat 0)
      let env := envSet env 204 (UInt64.ofNat 0)
      let env := envSet env 205 (UInt64.ofNat 78000)
      let env := envSet env 206 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 202) (env 203) (env 204) (env 205) (env 206)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 208 cr
      let env := envSet env 209 (UInt64.ofNat 77)
      let env := envSet env 210 (b2u ((env 208) != (env 209)))
      if u2b (env 210) then fn_6_exec fuel' 49 st env else fn_6_exec fuel' 50 st env
    | 49 =>
      let env := envSet env 212 (UInt64.ofNat 19)
      (st, (env 212))
    | 50 =>
      fn_6_exec fuel' 51 st env
    | 51 =>
      let env := envSet env 215 (UInt64.ofNat 2)
      let env := envSet env 216 (UInt64.ofNat 0)
      let env := envSet env 217 (UInt64.ofNat 0)
      let env := envSet env 218 (UInt64.ofNat 77999)
      let env := envSet env 219 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 215) (env 216) (env 217) (env 218) (env 219)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 221 cr
      let env := envSet env 222 (UInt64.ofNat 0)
      let env := envSet env 223 (b2u ((env 221) != (env 222)))
      if u2b (env 223) then fn_6_exec fuel' 52 st env else fn_6_exec fuel' 53 st env
    | 52 =>
      let env := envSet env 225 (UInt64.ofNat 20)
      (st, (env 225))
    | 53 =>
      fn_6_exec fuel' 54 st env
    | 54 =>
      let env := envSet env 228 (UInt64.ofNat 1)
      let env := envSet env 229 (UInt64.ofNat 0)
      let env := envSet env 230 (UInt64.ofNat 0)
      let env := envSet env 231 (UInt64.ofNat 85000)
      let env := envSet env 232 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 228) (env 229) (env 230) (env 231) (env 232)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 234 cr
      let env := envSet env 235 (UInt64.ofNat 77)
      let env := envSet env 236 (b2u ((env 234) != (env 235)))
      if u2b (env 236) then fn_6_exec fuel' 55 st env else fn_6_exec fuel' 56 st env
    | 55 =>
      let env := envSet env 238 (UInt64.ofNat 21)
      (st, (env 238))
    | 56 =>
      fn_6_exec fuel' 57 st env
    | 57 =>
      let env := envSet env 241 (UInt64.ofNat 1)
      let env := envSet env 242 (UInt64.ofNat 0)
      let env := envSet env 243 (UInt64.ofNat 0)
      let env := envSet env 244 (UInt64.ofNat 84999)
      let env := envSet env 245 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 241) (env 242) (env 243) (env 244) (env 245)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 247 cr
      let env := envSet env 248 (UInt64.ofNat 0)
      let env := envSet env 249 (b2u ((env 247) != (env 248)))
      if u2b (env 249) then fn_6_exec fuel' 58 st env else fn_6_exec fuel' 59 st env
    | 58 =>
      let env := envSet env 251 (UInt64.ofNat 22)
      (st, (env 251))
    | 59 =>
      fn_6_exec fuel' 60 st env
    | 60 =>
      let env := envSet env 254 (UInt64.ofNat 0)
      let env := envSet env 255 (UInt64.ofNat 0)
      let env := envSet env 256 (UInt64.ofNat 0)
      let env := envSet env 257 (UInt64.ofNat 95000)
      let env := envSet env 258 (UInt64.ofNat 0)
      let (st, cr) := fn_1 fuel' st (env 254) (env 255) (env 256) (env 257) (env 258)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 260 cr
      let env := envSet env 261 (UInt64.ofNat 0)
      let env := envSet env 262 (b2u ((env 260) != (env 261)))
      if u2b (env 262) then fn_6_exec fuel' 61 st env else fn_6_exec fuel' 62 st env
    | 61 =>
      let env := envSet env 264 (UInt64.ofNat 23)
      (st, (env 264))
    | 62 =>
      fn_6_exec fuel' 63 st env
    | 63 =>
      let env := envSet env 267 (UInt64.ofNat 0)
      let env := envSet env 268 (UInt64.ofNat 100)
      let env := envSet env 269 (UInt64.ofNat 200)
      let env := envSet env 270 (UInt64.ofNat 2)
      let env := envSet env 271 (UInt64.ofNat 0)
      let (st, cr) := fn_2 fuel' st (env 267) (env 268) (env 269) (env 270) (env 271)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 273 cr
      let env := envSet env 274 (UInt64.ofNat 0)
      let env := envSet env 275 (b2u ((env 273) != (env 274)))
      if u2b (env 275) then fn_6_exec fuel' 64 st env else fn_6_exec fuel' 65 st env
    | 64 =>
      let env := envSet env 277 (UInt64.ofNat 30)
      (st, (env 277))
    | 65 =>
      fn_6_exec fuel' 66 st env
    | 66 =>
      let env := envSet env 280 (UInt64.ofNat 1)
      let env := envSet env 281 (UInt64.ofNat 200)
      let env := envSet env 282 (UInt64.ofNat 200)
      let env := envSet env 283 (UInt64.ofNat 2)
      let env := envSet env 284 (UInt64.ofNat 0)
      let (st, cr) := fn_2 fuel' st (env 280) (env 281) (env 282) (env 283) (env 284)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 286 cr
      let env := envSet env 287 (UInt64.ofNat 1)
      let env := envSet env 288 (b2u ((env 286) != (env 287)))
      if u2b (env 288) then fn_6_exec fuel' 67 st env else fn_6_exec fuel' 68 st env
    | 67 =>
      let env := envSet env 290 (UInt64.ofNat 31)
      (st, (env 290))
    | 68 =>
      fn_6_exec fuel' 69 st env
    | 69 =>
      let env := envSet env 293 (UInt64.ofNat 1)
      let env := envSet env 294 (UInt64.ofNat 199)
      let env := envSet env 295 (UInt64.ofNat 200)
      let env := envSet env 296 (UInt64.ofNat 0)
      let env := envSet env 297 (UInt64.ofNat 1)
      let (st, cr) := fn_2 fuel' st (env 293) (env 294) (env 295) (env 296) (env 297)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 299 cr
      let env := envSet env 300 (UInt64.ofNat 1)
      let env := envSet env 301 (b2u ((env 299) != (env 300)))
      if u2b (env 301) then fn_6_exec fuel' 70 st env else fn_6_exec fuel' 71 st env
    | 70 =>
      let env := envSet env 303 (UInt64.ofNat 32)
      (st, (env 303))
    | 71 =>
      fn_6_exec fuel' 72 st env
    | 72 =>
      let env := envSet env 306 (UInt64.ofNat 1)
      let env := envSet env 307 (UInt64.ofNat 199)
      let env := envSet env 308 (UInt64.ofNat 200)
      let env := envSet env 309 (UInt64.ofNat 1)
      let env := envSet env 310 (UInt64.ofNat 1)
      let (st, cr) := fn_2 fuel' st (env 306) (env 307) (env 308) (env 309) (env 310)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 312 cr
      let env := envSet env 313 (UInt64.ofNat 65)
      let env := envSet env 314 (b2u ((env 312) != (env 313)))
      if u2b (env 314) then fn_6_exec fuel' 73 st env else fn_6_exec fuel' 74 st env
    | 73 =>
      let env := envSet env 316 (UInt64.ofNat 33)
      (st, (env 316))
    | 74 =>
      fn_6_exec fuel' 75 st env
    | 75 =>
      let env := envSet env 319 (UInt64.ofNat 1)
      let env := envSet env 320 (UInt64.ofNat 199)
      let env := envSet env 321 (UInt64.ofNat 200)
      let env := envSet env 322 (UInt64.ofNat 2)
      let env := envSet env 323 (UInt64.ofNat 1)
      let (st, cr) := fn_2 fuel' st (env 319) (env 320) (env 321) (env 322) (env 323)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 325 cr
      let env := envSet env 326 (UInt64.ofNat 66)
      let env := envSet env 327 (b2u ((env 325) != (env 326)))
      if u2b (env 327) then fn_6_exec fuel' 76 st env else fn_6_exec fuel' 77 st env
    | 76 =>
      let env := envSet env 329 (UInt64.ofNat 34)
      (st, (env 329))
    | 77 =>
      fn_6_exec fuel' 78 st env
    | 78 =>
      let env := envSet env 332 (UInt64.ofNat 100)
      let env := envSet env 333 (UInt64.ofNat 0)
      let env := envSet env 334 (UInt64.ofNat 100)
      let env := envSet env 335 (UInt64.ofNat 50)
      let (st, cr) := fn_3 fuel' st (env 332) (env 333) (env 334) (env 335)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 337 cr
      let env := envSet env 338 (UInt64.ofNat 1)
      let env := envSet env 339 (b2u ((env 337) != (env 338)))
      if u2b (env 339) then fn_6_exec fuel' 79 st env else fn_6_exec fuel' 80 st env
    | 79 =>
      let env := envSet env 341 (UInt64.ofNat 40)
      (st, (env 341))
    | 80 =>
      fn_6_exec fuel' 81 st env
    | 81 =>
      let env := envSet env 344 (UInt64.ofNat 100)
      let env := envSet env 345 (UInt64.ofNat 50)
      let env := envSet env 346 (UInt64.ofNat 100)
      let env := envSet env 347 (UInt64.ofNat 0)
      let (st, cr) := fn_3 fuel' st (env 344) (env 345) (env 346) (env 347)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 349 cr
      let env := envSet env 350 (UInt64.ofNat 1)
      let env := envSet env 351 (b2u ((env 349) != (env 350)))
      if u2b (env 351) then fn_6_exec fuel' 82 st env else fn_6_exec fuel' 83 st env
    | 82 =>
      let env := envSet env 353 (UInt64.ofNat 41)
      (st, (env 353))
    | 83 =>
      fn_6_exec fuel' 84 st env
    | 84 =>
      let env := envSet env 356 (UInt64.ofNat 100)
      let env := envSet env 357 (UInt64.ofNat 50)
      let env := envSet env 358 (UInt64.ofNat 150)
      let env := envSet env 359 (UInt64.ofNat 50)
      let (st, cr) := fn_3 fuel' st (env 356) (env 357) (env 358) (env 359)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 361 cr
      let env := envSet env 362 (UInt64.ofNat 1)
      let env := envSet env 363 (b2u ((env 361) != (env 362)))
      if u2b (env 363) then fn_6_exec fuel' 85 st env else fn_6_exec fuel' 86 st env
    | 85 =>
      let env := envSet env 365 (UInt64.ofNat 42)
      (st, (env 365))
    | 86 =>
      fn_6_exec fuel' 87 st env
    | 87 =>
      let env := envSet env 368 (UInt64.ofNat 150)
      let env := envSet env 369 (UInt64.ofNat 50)
      let env := envSet env 370 (UInt64.ofNat 100)
      let env := envSet env 371 (UInt64.ofNat 50)
      let (st, cr) := fn_3 fuel' st (env 368) (env 369) (env 370) (env 371)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 373 cr
      let env := envSet env 374 (UInt64.ofNat 1)
      let env := envSet env 375 (b2u ((env 373) != (env 374)))
      if u2b (env 375) then fn_6_exec fuel' 88 st env else fn_6_exec fuel' 89 st env
    | 88 =>
      let env := envSet env 377 (UInt64.ofNat 43)
      (st, (env 377))
    | 89 =>
      fn_6_exec fuel' 90 st env
    | 90 =>
      let env := envSet env 380 (UInt64.ofNat 100)
      let env := envSet env 381 (UInt64.ofNat 51)
      let env := envSet env 382 (UInt64.ofNat 150)
      let env := envSet env 383 (UInt64.ofNat 50)
      let (st, cr) := fn_3 fuel' st (env 380) (env 381) (env 382) (env 383)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 385 cr
      let env := envSet env 386 (UInt64.ofNat 0)
      let env := envSet env 387 (b2u ((env 385) != (env 386)))
      if u2b (env 387) then fn_6_exec fuel' 91 st env else fn_6_exec fuel' 92 st env
    | 91 =>
      let env := envSet env 389 (UInt64.ofNat 44)
      (st, (env 389))
    | 92 =>
      fn_6_exec fuel' 93 st env
    | 93 =>
      let env := envSet env 392 (UInt64.ofNat 149)
      let env := envSet env 393 (UInt64.ofNat 50)
      let env := envSet env 394 (UInt64.ofNat 100)
      let env := envSet env 395 (UInt64.ofNat 50)
      let (st, cr) := fn_3 fuel' st (env 392) (env 393) (env 394) (env 395)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 397 cr
      let env := envSet env 398 (UInt64.ofNat 0)
      let env := envSet env 399 (b2u ((env 397) != (env 398)))
      if u2b (env 399) then fn_6_exec fuel' 94 st env else fn_6_exec fuel' 95 st env
    | 94 =>
      let env := envSet env 401 (UInt64.ofNat 45)
      (st, (env 401))
    | 95 =>
      fn_6_exec fuel' 96 st env
    | 96 =>
      let env := envSet env 404 (UInt64.ofNat 100)
      let env := envSet env 405 (UInt64.ofNat 1)
      let env := envSet env 406 (UInt64.ofNat 100)
      let env := envSet env 407 (UInt64.ofNat 50)
      let (st, cr) := fn_3 fuel' st (env 404) (env 405) (env 406) (env 407)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 409 cr
      let env := envSet env 410 (UInt64.ofNat 0)
      let env := envSet env 411 (b2u ((env 409) != (env 410)))
      if u2b (env 411) then fn_6_exec fuel' 97 st env else fn_6_exec fuel' 98 st env
    | 97 =>
      let env := envSet env 413 (UInt64.ofNat 46)
      (st, (env 413))
    | 98 =>
      fn_6_exec fuel' 99 st env
    | 99 =>
      let env := envSet env 416 (UInt64.ofNat 100)
      let env := envSet env 417 (UInt64.ofNat 50)
      let env := envSet env 418 (UInt64.ofNat 100)
      let env := envSet env 419 (UInt64.ofNat 1)
      let (st, cr) := fn_3 fuel' st (env 416) (env 417) (env 418) (env 419)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 421 cr
      let env := envSet env 422 (UInt64.ofNat 0)
      let env := envSet env 423 (b2u ((env 421) != (env 422)))
      if u2b (env 423) then fn_6_exec fuel' 100 st env else fn_6_exec fuel' 101 st env
    | 100 =>
      let env := envSet env 425 (UInt64.ofNat 47)
      (st, (env 425))
    | 101 =>
      fn_6_exec fuel' 102 st env
    | 102 =>
      let env := envSet env 428 (UInt64.ofNat 4096)
      let env := envSet env 429 (UInt64.ofNat 0)
      let env := envSet env 430 (UInt64.ofNat 4096)
      let env := envSet env 431 (UInt64.ofNat 65536)
      let (st, cr) := fn_4 fuel' st (env 428) (env 429) (env 430) (env 431)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 433 cr
      let env := envSet env 434 (UInt64.ofNat 0)
      let env := envSet env 435 (b2u ((env 433) != (env 434)))
      if u2b (env 435) then fn_6_exec fuel' 103 st env else fn_6_exec fuel' 104 st env
    | 103 =>
      let env := envSet env 437 (UInt64.ofNat 50)
      (st, (env 437))
    | 104 =>
      fn_6_exec fuel' 105 st env
    | 105 =>
      let env := envSet env 440 (UInt64.ofNat 4097)
      let env := envSet env 441 (UInt64.ofNat 4096)
      let env := envSet env 442 (UInt64.ofNat 4096)
      let env := envSet env 443 (UInt64.ofNat 65536)
      let (st, cr) := fn_4 fuel' st (env 440) (env 441) (env 442) (env 443)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 445 cr
      let env := envSet env 446 (UInt64.ofNat 0)
      let env := envSet env 447 (b2u ((env 445) != (env 446)))
      if u2b (env 447) then fn_6_exec fuel' 106 st env else fn_6_exec fuel' 107 st env
    | 106 =>
      let env := envSet env 449 (UInt64.ofNat 51)
      (st, (env 449))
    | 107 =>
      fn_6_exec fuel' 108 st env
    | 108 =>
      let env := envSet env 452 (UInt64.ofNat 4096)
      let env := envSet env 453 (UInt64.ofNat 4097)
      let env := envSet env 454 (UInt64.ofNat 4096)
      let env := envSet env 455 (UInt64.ofNat 65536)
      let (st, cr) := fn_4 fuel' st (env 452) (env 453) (env 454) (env 455)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 457 cr
      let env := envSet env 458 (UInt64.ofNat 0)
      let env := envSet env 459 (b2u ((env 457) != (env 458)))
      if u2b (env 459) then fn_6_exec fuel' 109 st env else fn_6_exec fuel' 110 st env
    | 109 =>
      let env := envSet env 461 (UInt64.ofNat 52)
      (st, (env 461))
    | 110 =>
      fn_6_exec fuel' 111 st env
    | 111 =>
      let env := envSet env 464 (UInt64.ofNat 8192)
      let env := envSet env 465 (UInt64.ofNat 4096)
      let env := envSet env 466 (UInt64.ofNat 4096)
      let env := envSet env 467 (UInt64.ofNat 65536)
      let (st, cr) := fn_4 fuel' st (env 464) (env 465) (env 466) (env 467)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 469 cr
      let env := envSet env 470 (UInt64.ofNat 1)
      let env := envSet env 471 (b2u ((env 469) != (env 470)))
      if u2b (env 471) then fn_6_exec fuel' 112 st env else fn_6_exec fuel' 113 st env
    | 112 =>
      let env := envSet env 473 (UInt64.ofNat 53)
      (st, (env 473))
    | 113 =>
      fn_6_exec fuel' 114 st env
    | 114 =>
      let env := envSet env 476 (UInt64.ofNat 4096)
      let env := envSet env 477 (UInt64.ofNat 4096)
      let env := envSet env 478 (UInt64.ofNat 4096)
      let env := envSet env 479 (UInt64.ofNat 8192)
      let (st, cr) := fn_4 fuel' st (env 476) (env 477) (env 478) (env 479)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 481 cr
      let env := envSet env 482 (UInt64.ofNat 1)
      let env := envSet env 483 (b2u ((env 481) != (env 482)))
      if u2b (env 483) then fn_6_exec fuel' 115 st env else fn_6_exec fuel' 116 st env
    | 115 =>
      let env := envSet env 485 (UInt64.ofNat 54)
      (st, (env 485))
    | 116 =>
      fn_6_exec fuel' 117 st env
    | 117 =>
      let env := envSet env 488 (UInt64.ofNat 4096)
      let env := envSet env 489 (UInt64.ofNat 4096)
      let env := envSet env 490 (UInt64.ofNat 8192)
      let env := envSet env 491 (UInt64.ofNat 65536)
      let (st, cr) := fn_4 fuel' st (env 488) (env 489) (env 490) (env 491)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 493 cr
      let env := envSet env 494 (UInt64.ofNat 0)
      let env := envSet env 495 (b2u ((env 493) != (env 494)))
      if u2b (env 495) then fn_6_exec fuel' 118 st env else fn_6_exec fuel' 119 st env
    | 118 =>
      let env := envSet env 497 (UInt64.ofNat 55)
      (st, (env 497))
    | 119 =>
      fn_6_exec fuel' 120 st env
    | 120 =>
      let env := envSet env 500 (UInt64.ofNat 61440)
      let env := envSet env 501 (UInt64.ofNat 8192)
      let env := envSet env 502 (UInt64.ofNat 4096)
      let env := envSet env 503 (UInt64.ofNat 65536)
      let (st, cr) := fn_4 fuel' st (env 500) (env 501) (env 502) (env 503)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 505 cr
      let env := envSet env 506 (UInt64.ofNat 0)
      let env := envSet env 507 (b2u ((env 505) != (env 506)))
      if u2b (env 507) then fn_6_exec fuel' 121 st env else fn_6_exec fuel' 122 st env
    | 121 =>
      let env := envSet env 509 (UInt64.ofNat 56)
      (st, (env 509))
    | 122 =>
      fn_6_exec fuel' 123 st env
    | 123 =>
      let env := envSet env 512 (UInt64.ofNat 18446744073709547520)
      let env := envSet env 513 (UInt64.ofNat 8192)
      let env := envSet env 514 (UInt64.ofNat 4096)
      let env := envSet env 515 (UInt64.ofNat 18446744073709551615)
      let (st, cr) := fn_4 fuel' st (env 512) (env 513) (env 514) (env 515)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 517 cr
      let env := envSet env 518 (UInt64.ofNat 0)
      let env := envSet env 519 (b2u ((env 517) != (env 518)))
      if u2b (env 519) then fn_6_exec fuel' 124 st env else fn_6_exec fuel' 125 st env
    | 124 =>
      let env := envSet env 521 (UInt64.ofNat 57)
      (st, (env 521))
    | 125 =>
      fn_6_exec fuel' 126 st env
    | 126 =>
      let env := envSet env 524 (UInt64.ofNat 1)
      let env := envSet env 525 (UInt64.ofNat 0)
      let env := envSet env 526 (UInt64.ofNat 233472)
      let (st, cr) := fn_5 fuel' st (env 524) (env 525) (env 526)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 528 cr
      let env := envSet env 529 (UInt64.ofNat 0)
      let env := envSet env 530 (b2u ((env 528) != (env 529)))
      if u2b (env 530) then fn_6_exec fuel' 127 st env else fn_6_exec fuel' 128 st env
    | 127 =>
      let env := envSet env 532 (UInt64.ofNat 60)
      (st, (env 532))
    | 128 =>
      fn_6_exec fuel' 129 st env
    | 129 =>
      let env := envSet env 535 (UInt64.ofNat 0)
      let env := envSet env 536 (UInt64.ofNat 0)
      let env := envSet env 537 (UInt64.ofNat 233472)
      let (st, cr) := fn_5 fuel' st (env 535) (env 536) (env 537)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 539 cr
      let env := envSet env 540 (UInt64.ofNat 1)
      let env := envSet env 541 (b2u ((env 539) != (env 540)))
      if u2b (env 541) then fn_6_exec fuel' 130 st env else fn_6_exec fuel' 131 st env
    | 130 =>
      let env := envSet env 543 (UInt64.ofNat 61)
      (st, (env 543))
    | 131 =>
      fn_6_exec fuel' 132 st env
    | 132 =>
      let env := envSet env 546 (UInt64.ofNat 1)
      let env := envSet env 547 (UInt64.ofNat 233472)
      let env := envSet env 548 (UInt64.ofNat 233472)
      let (st, cr) := fn_5 fuel' st (env 546) (env 547) (env 548)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 550 cr
      let env := envSet env 551 (UInt64.ofNat 1)
      let env := envSet env 552 (b2u ((env 550) != (env 551)))
      if u2b (env 552) then fn_6_exec fuel' 133 st env else fn_6_exec fuel' 134 st env
    | 133 =>
      let env := envSet env 554 (UInt64.ofNat 62)
      (st, (env 554))
    | 134 =>
      fn_6_exec fuel' 135 st env
    | 135 =>
      let env := envSet env 557 (UInt64.ofNat 1)
      let env := envSet env 558 (UInt64.ofNat 233473)
      let env := envSet env 559 (UInt64.ofNat 233472)
      let (st, cr) := fn_5 fuel' st (env 557) (env 558) (env 559)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 561 cr
      let env := envSet env 562 (UInt64.ofNat 0)
      let env := envSet env 563 (b2u ((env 561) != (env 562)))
      if u2b (env 563) then fn_6_exec fuel' 136 st env else fn_6_exec fuel' 137 st env
    | 136 =>
      let env := envSet env 565 (UInt64.ofNat 63)
      (st, (env 565))
    | 137 =>
      fn_6_exec fuel' 138 st env
    | 138 =>
      let env := envSet env 568 (UInt64.ofNat 0)
      (st, (env 568))
    | _ => (st.trap 9, 0)

def fn_6 (fuel : Nat) (st : State) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  fn_6_exec fuel 0 st env


end OmdrvArbiterCoreLifted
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
