-- Mechanically lifted from canonical OSC1IR binary by omega-proc (Pure Seeded OM-2).
-- Zero sorry, zero native_decide, standard Lean 4 core axioms only.

namespace OmirLifted

def omirSha256 : String := "a4bfaebaeb3259bb04dde9dcb994fbd6570a1fe20c56e67e019985d67e7190e2"
def omirVersion : Nat := 9
def omirNumGlobals : Nat := 0
def omirNumFuncs : Nat := 5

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
      let env := envSet env 3 ((env 1) + (env 2))
      let env := envSet env 4 (b2u ((env 3) < (env 1)))
      if u2b (env 4) then fn_0_exec fuel' 1 st env else fn_0_exec fuel' 2 st env
    | 1 =>
      let env := envSet env 6 (UInt64.ofNat 4294967295)
      let env := envSet env 7 ((env 3) + (env 6))
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 7)
      let env := envSet env 10 bp_0
      let env := envSet env 11 bp_1
      let env := envSet env 12 bp_2
      fn_0_exec fuel' 3 st env
    | 2 =>
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 3)
      let env := envSet env 10 bp_0
      let env := envSet env 11 bp_1
      let env := envSet env 12 bp_2
      fn_0_exec fuel' 3 st env
    | 3 =>
      let env := envSet env 13 (UInt64.ofNat 18446744069414584321)
      let env := envSet env 14 (b2u ((env 12) >= (env 13)))
      if u2b (env 14) then fn_0_exec fuel' 4 st env else fn_0_exec fuel' 5 st env
    | 4 =>
      let env := envSet env 16 (UInt64.ofNat 18446744069414584321)
      let env := envSet env 17 ((env 12) - (env 16))
      let bp_0 := (env 10)
      let bp_1 := (env 11)
      let bp_2 := (env 17)
      let env := envSet env 20 bp_0
      let env := envSet env 21 bp_1
      let env := envSet env 22 bp_2
      fn_0_exec fuel' 6 st env
    | 5 =>
      let bp_0 := (env 10)
      let bp_1 := (env 11)
      let bp_2 := (env 12)
      let env := envSet env 20 bp_0
      let env := envSet env 21 bp_1
      let env := envSet env 22 bp_2
      fn_0_exec fuel' 6 st env
    | 6 =>
      (st, (env 22))
    | _ => (st.trap 9, 0)

def fn_0 (fuel : Nat) (st : State) (p1 : UInt64) (p2 : UInt64) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  let env := envSet env 1 p1
  let env := envSet env 2 p2
  fn_0_exec fuel 0 st env

def fn_1_exec (fuel : Nat) (blk : Nat) (st : State) (env : Nat -> UInt64) : State × UInt64 :=
  match fuel with
  | 0 => (st.trap 4, 0)
  | fuel' + 1 =>
    match blk with
    | 0 =>
      let env := envSet env 3 (b2u ((env 1) >= (env 2)))
      if u2b (env 3) then fn_1_exec fuel' 1 st env else fn_1_exec fuel' 2 st env
    | 1 =>
      let env := envSet env 5 ((env 1) - (env 2))
      (st, (env 5))
    | 2 =>
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let env := envSet env 8 bp_0
      let env := envSet env 9 bp_1
      fn_1_exec fuel' 3 st env
    | 3 =>
      let env := envSet env 10 ((env 8) - (env 9))
      let env := envSet env 11 (UInt64.ofNat 4294967295)
      let env := envSet env 12 ((env 10) - (env 11))
      let env := envSet env 13 (UInt64.ofNat 18446744069414584321)
      let env := envSet env 14 (b2u ((env 12) >= (env 13)))
      if u2b (env 14) then fn_1_exec fuel' 4 st env else fn_1_exec fuel' 5 st env
    | 4 =>
      let env := envSet env 16 (UInt64.ofNat 18446744069414584321)
      let env := envSet env 17 ((env 12) - (env 16))
      let bp_0 := (env 8)
      let bp_1 := (env 9)
      let bp_2 := (env 10)
      let bp_3 := (env 17)
      let env := envSet env 20 bp_0
      let env := envSet env 21 bp_1
      let env := envSet env 22 bp_2
      let env := envSet env 23 bp_3
      fn_1_exec fuel' 6 st env
    | 5 =>
      let bp_0 := (env 8)
      let bp_1 := (env 9)
      let bp_2 := (env 10)
      let bp_3 := (env 12)
      let env := envSet env 20 bp_0
      let env := envSet env 21 bp_1
      let env := envSet env 22 bp_2
      let env := envSet env 23 bp_3
      fn_1_exec fuel' 6 st env
    | 6 =>
      (st, (env 23))
    | _ => (st.trap 9, 0)

def fn_1 (fuel : Nat) (st : State) (p1 : UInt64) (p2 : UInt64) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  let env := envSet env 1 p1
  let env := envSet env 2 p2
  fn_1_exec fuel 0 st env

def fn_2_exec (fuel : Nat) (blk : Nat) (st : State) (env : Nat -> UInt64) : State × UInt64 :=
  match fuel with
  | 0 => (st.trap 4, 0)
  | fuel' + 1 =>
    match blk with
    | 0 =>
      let env := envSet env 3 (UInt64.ofNat 4294967295)
      let env := envSet env 4 ((env 1) &&& (env 3))
      let env := envSet env 5 (UInt64.ofNat 4294967295)
      let env := envSet env 6 ((env 2) &&& (env 5))
      let env := envSet env 7 ((env 4) * (env 6))
      let env := envSet env 8 (UInt64.ofNat 4294967295)
      let env := envSet env 9 ((env 1) &&& (env 8))
      let env := envSet env 10 (UInt64.ofNat 32)
      let env := envSet env 11 ((env 2) >>> (env 10))
      let env := envSet env 12 ((env 9) * (env 11))
      let env := envSet env 13 (UInt64.ofNat 32)
      let env := envSet env 14 ((env 1) >>> (env 13))
      let env := envSet env 15 (UInt64.ofNat 4294967295)
      let env := envSet env 16 ((env 2) &&& (env 15))
      let env := envSet env 17 ((env 14) * (env 16))
      let env := envSet env 18 (UInt64.ofNat 32)
      let env := envSet env 19 ((env 1) >>> (env 18))
      let env := envSet env 20 (UInt64.ofNat 32)
      let env := envSet env 21 ((env 2) >>> (env 20))
      let env := envSet env 22 ((env 19) * (env 21))
      let env := envSet env 23 (UInt64.ofNat 32)
      let env := envSet env 24 ((env 7) >>> (env 23))
      let env := envSet env 25 (UInt64.ofNat 4294967295)
      let env := envSet env 26 ((env 12) &&& (env 25))
      let env := envSet env 27 ((env 24) + (env 26))
      let env := envSet env 28 (UInt64.ofNat 4294967295)
      let env := envSet env 29 ((env 17) &&& (env 28))
      let env := envSet env 30 ((env 27) + (env 29))
      let env := envSet env 31 (UInt64.ofNat 4294967295)
      let env := envSet env 32 ((env 7) &&& (env 31))
      let env := envSet env 33 (UInt64.ofNat 4294967295)
      let env := envSet env 34 ((env 30) &&& (env 33))
      let env := envSet env 35 (UInt64.ofNat 32)
      let env := envSet env 36 ((env 34) <<< (env 35))
      let env := envSet env 37 ((env 32) ||| (env 36))
      let env := envSet env 38 (UInt64.ofNat 32)
      let env := envSet env 39 ((env 12) >>> (env 38))
      let env := envSet env 40 ((env 22) + (env 39))
      let env := envSet env 41 (UInt64.ofNat 32)
      let env := envSet env 42 ((env 17) >>> (env 41))
      let env := envSet env 43 ((env 40) + (env 42))
      let env := envSet env 44 (UInt64.ofNat 32)
      let env := envSet env 45 ((env 30) >>> (env 44))
      let env := envSet env 46 ((env 43) + (env 45))
      let env := envSet env 47 (UInt64.ofNat 4294967295)
      let env := envSet env 48 ((env 46) &&& (env 47))
      let env := envSet env 49 (UInt64.ofNat 32)
      let env := envSet env 50 ((env 46) >>> (env 49))
      let env := envSet env 51 (UInt64.ofNat 0)
      let env := envSet env 52 (b2u ((env 37) >= (env 50)))
      if u2b (env 52) then fn_2_exec fuel' 1 st env else fn_2_exec fuel' 2 st env
    | 1 =>
      let env := envSet env 54 ((env 37) - (env 50))
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 7)
      let bp_3 := (env 12)
      let bp_4 := (env 17)
      let bp_5 := (env 22)
      let bp_6 := (env 30)
      let bp_7 := (env 37)
      let bp_8 := (env 46)
      let bp_9 := (env 48)
      let bp_10 := (env 50)
      let bp_11 := (env 54)
      let env := envSet env 60 bp_0
      let env := envSet env 61 bp_1
      let env := envSet env 62 bp_2
      let env := envSet env 63 bp_3
      let env := envSet env 64 bp_4
      let env := envSet env 65 bp_5
      let env := envSet env 66 bp_6
      let env := envSet env 67 bp_7
      let env := envSet env 68 bp_8
      let env := envSet env 69 bp_9
      let env := envSet env 70 bp_10
      let env := envSet env 71 bp_11
      fn_2_exec fuel' 3 st env
    | 2 =>
      let env := envSet env 56 ((env 37) - (env 50))
      let env := envSet env 57 (UInt64.ofNat 4294967295)
      let env := envSet env 58 ((env 56) - (env 57))
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 7)
      let bp_3 := (env 12)
      let bp_4 := (env 17)
      let bp_5 := (env 22)
      let bp_6 := (env 30)
      let bp_7 := (env 37)
      let bp_8 := (env 46)
      let bp_9 := (env 48)
      let bp_10 := (env 50)
      let bp_11 := (env 58)
      let env := envSet env 60 bp_0
      let env := envSet env 61 bp_1
      let env := envSet env 62 bp_2
      let env := envSet env 63 bp_3
      let env := envSet env 64 bp_4
      let env := envSet env 65 bp_5
      let env := envSet env 66 bp_6
      let env := envSet env 67 bp_7
      let env := envSet env 68 bp_8
      let env := envSet env 69 bp_9
      let env := envSet env 70 bp_10
      let env := envSet env 71 bp_11
      fn_2_exec fuel' 3 st env
    | 3 =>
      let env := envSet env 72 (UInt64.ofNat 32)
      let env := envSet env 73 ((env 69) <<< (env 72))
      let env := envSet env 74 ((env 73) - (env 69))
      let env := envSet env 75 ((env 71) + (env 74))
      let env := envSet env 76 (b2u ((env 75) < (env 71)))
      if u2b (env 76) then fn_2_exec fuel' 4 st env else fn_2_exec fuel' 5 st env
    | 4 =>
      let env := envSet env 78 (UInt64.ofNat 4294967295)
      let env := envSet env 79 ((env 75) + (env 78))
      let bp_0 := (env 60)
      let bp_1 := (env 61)
      let bp_2 := (env 62)
      let bp_3 := (env 63)
      let bp_4 := (env 64)
      let bp_5 := (env 65)
      let bp_6 := (env 66)
      let bp_7 := (env 67)
      let bp_8 := (env 68)
      let bp_9 := (env 69)
      let bp_10 := (env 70)
      let bp_11 := (env 71)
      let bp_12 := (env 74)
      let bp_13 := (env 79)
      let env := envSet env 82 bp_0
      let env := envSet env 83 bp_1
      let env := envSet env 84 bp_2
      let env := envSet env 85 bp_3
      let env := envSet env 86 bp_4
      let env := envSet env 87 bp_5
      let env := envSet env 88 bp_6
      let env := envSet env 89 bp_7
      let env := envSet env 90 bp_8
      let env := envSet env 91 bp_9
      let env := envSet env 92 bp_10
      let env := envSet env 93 bp_11
      let env := envSet env 94 bp_12
      let env := envSet env 95 bp_13
      fn_2_exec fuel' 6 st env
    | 5 =>
      let bp_0 := (env 60)
      let bp_1 := (env 61)
      let bp_2 := (env 62)
      let bp_3 := (env 63)
      let bp_4 := (env 64)
      let bp_5 := (env 65)
      let bp_6 := (env 66)
      let bp_7 := (env 67)
      let bp_8 := (env 68)
      let bp_9 := (env 69)
      let bp_10 := (env 70)
      let bp_11 := (env 71)
      let bp_12 := (env 74)
      let bp_13 := (env 75)
      let env := envSet env 82 bp_0
      let env := envSet env 83 bp_1
      let env := envSet env 84 bp_2
      let env := envSet env 85 bp_3
      let env := envSet env 86 bp_4
      let env := envSet env 87 bp_5
      let env := envSet env 88 bp_6
      let env := envSet env 89 bp_7
      let env := envSet env 90 bp_8
      let env := envSet env 91 bp_9
      let env := envSet env 92 bp_10
      let env := envSet env 93 bp_11
      let env := envSet env 94 bp_12
      let env := envSet env 95 bp_13
      fn_2_exec fuel' 6 st env
    | 6 =>
      let env := envSet env 96 (UInt64.ofNat 18446744069414584321)
      let env := envSet env 97 (b2u ((env 95) >= (env 96)))
      if u2b (env 97) then fn_2_exec fuel' 7 st env else fn_2_exec fuel' 8 st env
    | 7 =>
      let env := envSet env 99 (UInt64.ofNat 18446744069414584321)
      let env := envSet env 100 ((env 95) - (env 99))
      let bp_0 := (env 82)
      let bp_1 := (env 83)
      let bp_2 := (env 84)
      let bp_3 := (env 85)
      let bp_4 := (env 86)
      let bp_5 := (env 87)
      let bp_6 := (env 88)
      let bp_7 := (env 89)
      let bp_8 := (env 90)
      let bp_9 := (env 91)
      let bp_10 := (env 92)
      let bp_11 := (env 93)
      let bp_12 := (env 94)
      let bp_13 := (env 100)
      let env := envSet env 103 bp_0
      let env := envSet env 104 bp_1
      let env := envSet env 105 bp_2
      let env := envSet env 106 bp_3
      let env := envSet env 107 bp_4
      let env := envSet env 108 bp_5
      let env := envSet env 109 bp_6
      let env := envSet env 110 bp_7
      let env := envSet env 111 bp_8
      let env := envSet env 112 bp_9
      let env := envSet env 113 bp_10
      let env := envSet env 114 bp_11
      let env := envSet env 115 bp_12
      let env := envSet env 116 bp_13
      fn_2_exec fuel' 9 st env
    | 8 =>
      let bp_0 := (env 82)
      let bp_1 := (env 83)
      let bp_2 := (env 84)
      let bp_3 := (env 85)
      let bp_4 := (env 86)
      let bp_5 := (env 87)
      let bp_6 := (env 88)
      let bp_7 := (env 89)
      let bp_8 := (env 90)
      let bp_9 := (env 91)
      let bp_10 := (env 92)
      let bp_11 := (env 93)
      let bp_12 := (env 94)
      let bp_13 := (env 95)
      let env := envSet env 103 bp_0
      let env := envSet env 104 bp_1
      let env := envSet env 105 bp_2
      let env := envSet env 106 bp_3
      let env := envSet env 107 bp_4
      let env := envSet env 108 bp_5
      let env := envSet env 109 bp_6
      let env := envSet env 110 bp_7
      let env := envSet env 111 bp_8
      let env := envSet env 112 bp_9
      let env := envSet env 113 bp_10
      let env := envSet env 114 bp_11
      let env := envSet env 115 bp_12
      let env := envSet env 116 bp_13
      fn_2_exec fuel' 9 st env
    | 9 =>
      (st, (env 116))
    | _ => (st.trap 9, 0)

def fn_2 (fuel : Nat) (st : State) (p1 : UInt64) (p2 : UInt64) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  let env := envSet env 1 p1
  let env := envSet env 2 p2
  fn_2_exec fuel 0 st env

def fn_3_exec (fuel : Nat) (blk : Nat) (st : State) (env : Nat -> UInt64) : State × UInt64 :=
  match fuel with
  | 0 => (st.trap 4, 0)
  | fuel' + 1 =>
    match blk with
    | 0 =>
      let env := envSet env 4 (UInt64.ofNat 0)
      let env := envSet env 5 (UInt64.ofNat 0)
      let env := envSet env 6 (b2u ((env 1) == (env 5)))
      if u2b (env 6) then fn_3_exec fuel' 1 st env else fn_3_exec fuel' 2 st env
    | 1 =>
      let (st, cr) := fn_0 fuel' st (env 2) (env 3)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 9 cr
      (st, (env 9))
    | 2 =>
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 3)
      let bp_3 := (env 4)
      let env := envSet env 12 bp_0
      let env := envSet env 13 bp_1
      let env := envSet env 14 bp_2
      let env := envSet env 15 bp_3
      fn_3_exec fuel' 3 st env
    | 3 =>
      let env := envSet env 16 (UInt64.ofNat 1)
      let env := envSet env 17 (b2u ((env 12) == (env 16)))
      if u2b (env 17) then fn_3_exec fuel' 4 st env else fn_3_exec fuel' 5 st env
    | 4 =>
      let (st, cr) := fn_1 fuel' st (env 13) (env 14)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 20 cr
      (st, (env 20))
    | 5 =>
      let bp_0 := (env 12)
      let bp_1 := (env 13)
      let bp_2 := (env 14)
      let bp_3 := (env 15)
      let env := envSet env 23 bp_0
      let env := envSet env 24 bp_1
      let env := envSet env 25 bp_2
      let env := envSet env 26 bp_3
      fn_3_exec fuel' 6 st env
    | 6 =>
      let (st, cr) := fn_2 fuel' st (env 24) (env 25)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 28 cr
      (st, (env 28))
    | _ => (st.trap 9, 0)

def fn_3 (fuel : Nat) (st : State) (p1 : UInt64) (p2 : UInt64) (p3 : UInt64) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  let env := envSet env 1 p1
  let env := envSet env 2 p2
  let env := envSet env 3 p3
  fn_3_exec fuel 0 st env

def fn_4_exec (fuel : Nat) (blk : Nat) (st : State) (env : Nat -> UInt64) : State × UInt64 :=
  match fuel with
  | 0 => (st.trap 4, 0)
  | fuel' + 1 =>
    match blk with
    | 0 =>
      let env := envSet env 1 (UInt64.ofNat 0)
      let env := envSet env 2 (UInt64.ofNat 18446744069414584320)
      let env := envSet env 3 (UInt64.ofNat 5)
      let (st, cr) := fn_3 fuel' st (env 1) (env 2) (env 3)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 5 cr
      let env := envSet env 6 (UInt64.ofNat 4)
      let env := envSet env 7 (b2u ((env 5) != (env 6)))
      if u2b (env 7) then fn_4_exec fuel' 1 st env else fn_4_exec fuel' 2 st env
    | 1 =>
      let env := envSet env 9 (UInt64.ofNat 1)
      (st, (env 9))
    | 2 =>
      let bp_0 := (env 5)
      let env := envSet env 12 bp_0
      fn_4_exec fuel' 3 st env
    | 3 =>
      let env := envSet env 13 (UInt64.ofNat 1)
      let env := envSet env 14 (UInt64.ofNat 3)
      let env := envSet env 15 (UInt64.ofNat 10)
      let (st, cr) := fn_3 fuel' st (env 13) (env 14) (env 15)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 17 cr
      let env := envSet env 18 (UInt64.ofNat 18446744069414584315)
      let env := envSet env 19 (b2u ((env 17) != (env 18)))
      if u2b (env 19) then fn_4_exec fuel' 4 st env else fn_4_exec fuel' 5 st env
    | 4 =>
      let env := envSet env 21 (UInt64.ofNat 2)
      (st, (env 21))
    | 5 =>
      let bp_0 := (env 12)
      let bp_1 := (env 17)
      let env := envSet env 24 bp_0
      let env := envSet env 25 bp_1
      fn_4_exec fuel' 6 st env
    | 6 =>
      let env := envSet env 26 (UInt64.ofNat 2)
      let env := envSet env 27 (UInt64.ofNat 18446744069414584320)
      let env := envSet env 28 (UInt64.ofNat 18446744069414584320)
      let (st, cr) := fn_3 fuel' st (env 26) (env 27) (env 28)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 30 cr
      let env := envSet env 31 (UInt64.ofNat 1)
      let env := envSet env 32 (b2u ((env 30) != (env 31)))
      if u2b (env 32) then fn_4_exec fuel' 7 st env else fn_4_exec fuel' 8 st env
    | 7 =>
      let env := envSet env 34 (UInt64.ofNat 3)
      (st, (env 34))
    | 8 =>
      let bp_0 := (env 24)
      let bp_1 := (env 25)
      let bp_2 := (env 30)
      let env := envSet env 37 bp_0
      let env := envSet env 38 bp_1
      let env := envSet env 39 bp_2
      fn_4_exec fuel' 9 st env
    | 9 =>
      let env := envSet env 40 (UInt64.ofNat 0)
      (st, (env 40))
    | _ => (st.trap 9, 0)

def fn_4 (fuel : Nat) (st : State) : State × UInt64 :=
  let env : Nat -> UInt64 := fun _ => 0
  fn_4_exec fuel 0 st env


end OmirLifted
