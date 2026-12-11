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


-- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-- Machine-checked Lean 4 proofs (verified on Lean 4.32.2 and Lean 4.36.0) over mechanically
-- lifted OSC1IR bytecode of omega-drv/src/goldilocks_alu_core.om (Block C Goldilocks F_p ALU)
-- plus fixed-latency cycle-exact 4-stage RTL pipeline equivalence for Block A (6-invariant
-- INV-1,2,3,4,8,9 < 4 GiB Aegis check template) and Block B (exit_pool_core pc_cost + pc_admit)
-- and 21-cycle stream equivalence for Block C.
-- Zero unproved placeholders, zero compiler-trusted evaluation, standard Lean 4 core axioms only.

def GLK_P : Nat := 18446744069414584321
def GLK_EPS : Nat := 4294967295
def TWO32 : Nat := 4294967296
def TWO64 : Nat := 18446744073709551616
def TWO16 : Nat := 65536

-- Theorem 1: Cryptographic SHA-256 identity lock to canonical OSC1IR binary.
theorem omir_identity_bound :
    omirSha256 = "a4bfaebaeb3259bb04dde9dcb994fbd6570a1fe20c56e67e019985d67e7190e2" := rfl

-- Theorem 2: Goldilocks prime Solinas reduction identities (2^64 ≡ 2^32 - 1, 2^96 ≡ -1 mod p).
theorem goldilocks_solinas_identities :
    TWO64 = GLK_P + GLK_EPS ∧
    TWO64 % GLK_P = GLK_EPS ∧
    (TWO64 * TWO32 + 1) % GLK_P = 0 ∧
    ∀ lo hlo hhi : Nat,
      (lo + TWO64 * (hlo + TWO32 * hhi) + hhi) % GLK_P = (lo + hlo * GLK_EPS) % GLK_P := by
  refine ⟨by decide, by decide, by decide, ?_⟩
  intro lo hlo hhi
  have hmul : TWO64 * (hlo + TWO32 * hhi) = TWO64 * hlo + (TWO64 * TWO32) * hhi := by
    rw [Nat.mul_add, Nat.mul_assoc]
  have h1 : TWO64 * hlo = hlo * GLK_EPS + hlo * GLK_P := by
    have hEq : TWO64 = GLK_EPS + GLK_P := by decide
    rw [hEq, Nat.add_mul, Nat.mul_comm GLK_EPS hlo, Nat.mul_comm GLK_P hlo]
  have h2 : (TWO64 * TWO32) * hhi + hhi = ((TWO32 + 1) * hhi) * GLK_P := by
    have hEq : TWO64 * TWO32 + 1 = (TWO32 + 1) * GLK_P := by decide
    calc (TWO64 * TWO32) * hhi + hhi
      _ = (TWO64 * TWO32) * hhi + 1 * hhi := by rw [Nat.one_mul]
      _ = (TWO64 * TWO32 + 1) * hhi := (Nat.add_mul _ _ _).symm
      _ = ((TWO32 + 1) * GLK_P) * hhi := by rw [hEq]
      _ = ((TWO32 + 1) * hhi) * GLK_P := by rw [Nat.mul_right_comm]
  have h3 : TWO64 * (hlo + TWO32 * hhi) + hhi =
            hlo * GLK_EPS + (hlo + (TWO32 + 1) * hhi) * GLK_P := by
    rw [hmul, Nat.add_assoc, h2, h1, Nat.add_assoc, ← Nat.add_mul]
  rw [Nat.add_assoc lo, h3, ← Nat.add_assoc, Nat.add_mul_mod_self_right]

private theorem u2b_b2u (b : Bool) : u2b (b2u b) = b := by
  cases b <;> decide

private theorem envSet_eq (e : Nat → UInt64) (k : Nat) (v : UInt64) : envSet e k v k = v := by
  simp [envSet]

private theorem envSet_ne (e : Nat → UInt64) (k j : Nat) (v : UInt64) (h : j ≠ k) :
    envSet e k v j = e j := by
  simp [envSet, h]

private theorem u64_ofNat_toNat (n : Nat) : (UInt64.ofNat n).toNat = n % TWO64 := by
  change (BitVec.ofNat 64 n).toNat = n % TWO64
  rw [BitVec.toNat_ofNat]
  rfl

private theorem u64_eps_toNat : (UInt64.ofNat 4294967295).toNat = GLK_EPS := by decide
private theorem u64_p_toNat : (UInt64.ofNat 18446744069414584321).toNat = GLK_P := by decide
private theorem u64_32_toNat : (UInt64.ofNat 32).toNat = 32 := by decide
private theorem two64_eq_pow : TWO64 = 2 ^ 64 := by decide
private theorem two32_sq_eq_pow64 : TWO32 * TWO32 = 2 ^ 64 := by decide
private theorem two32_sq_eq_two64 : TWO32 * TWO32 = TWO64 := by decide
private theorem u64_toNat_lt (x : UInt64) : x.toNat < TWO64 := x.toBitVec.isLt

private theorem u64_and_mask32 (x : UInt64) :
    (x &&& UInt64.ofNat 4294967295).toNat = x.toNat % TWO32 := by
  rw [UInt64.toNat_and, u64_eps_toNat]
  have h : GLK_EPS = 2 ^ 32 - 1 := by decide
  rw [h, Nat.and_two_pow_sub_one_eq_mod]
  rfl

private theorem u64_shr32 (x : UInt64) :
    (x >>> UInt64.ofNat 32).toNat = x.toNat / TWO32 := by
  rw [UInt64.toNat_shiftRight, u64_32_toNat]
  have hmod : 32 % 64 = 32 := by decide
  rw [hmod, Nat.shiftRight_eq_div_pow]
  rfl

private theorem u64_shl32 (x : UInt64) :
    (x <<< UInt64.ofNat 32).toNat = (x.toNat * TWO32) % TWO64 := by
  rw [UInt64.toNat_shiftLeft, u64_32_toNat]
  have hmod : 32 % 64 = 32 := by decide
  rw [hmod, Nat.shiftLeft_eq]
  rfl

private theorem nat_or_disjoint32 (lo32 hi32 : Nat) (hlo : lo32 < TWO32) :
    lo32 ||| (hi32 * TWO32) = lo32 + hi32 * TWO32 := by
  apply Nat.eq_of_testBit_eq
  intro i
  rw [Nat.testBit_or]
  have hTWO32 : TWO32 = 2 ^ 32 := by decide
  by_cases hi : i < 32
  · have hpow : TWO32 = 2 ^ i * 2 ^ (32 - i) := by
      rw [hTWO32, ← Nat.pow_add]; congr 1; omega
    have heven : 2 ∣ 2 ^ (32 - i) := by
      have : 2 ^ (32 - i) = 2 * 2 ^ (32 - i - 1) := by
        rw [← Nat.pow_succ']; congr 1; omega
      exact ⟨2 ^ (32 - i - 1), this⟩
    rcases heven with ⟨k, hk⟩
    have hmul : hi32 * TWO32 = 2 ^ i * (2 * (hi32 * k)) := by
      rw [hpow, hk]
      calc hi32 * (2 ^ i * (2 * k))
        _ = 2 ^ i * (hi32 * (2 * k)) := by rw [Nat.mul_left_comm]
        _ = 2 ^ i * (2 * (hi32 * k)) := by rw [Nat.mul_left_comm hi32 2 k]
    have hhi0 : (hi32 * TWO32).testBit i = false := by
      rw [Nat.testBit_eq_decide_div_mod_eq, hmul,
          Nat.mul_div_cancel_left _ (Nat.two_pow_pos i), Nat.mul_mod_right]
      decide
    have hsum : (lo32 + hi32 * TWO32).testBit i = lo32.testBit i := by
      rw [Nat.testBit_eq_decide_div_mod_eq, Nat.testBit_eq_decide_div_mod_eq, hmul,
          Nat.add_mul_div_left _ _ (Nat.two_pow_pos i),
          Nat.add_mul_mod_self_left]
    rw [hhi0, Bool.or_false, hsum]
  · have hge : 32 ≤ i := by omega
    have hlo0 : lo32.testBit i = false := by
      rw [Nat.testBit_eq_decide_div_mod_eq]
      have hpow : TWO32 ≤ 2 ^ i := by
        rw [hTWO32]; exact Nat.pow_le_pow_right (by omega) hge
      rw [Nat.div_eq_of_lt (by omega)]
      decide
    have hpow : 2 ^ i = TWO32 * 2 ^ (i - 32) := by
      rw [hTWO32, ← Nat.pow_add]; congr 1; omega
    have hsum : (lo32 + hi32 * TWO32).testBit i = (hi32 * TWO32).testBit i := by
      rw [Nat.testBit_eq_decide_div_mod_eq, Nat.testBit_eq_decide_div_mod_eq, hpow,
          ← Nat.div_div_eq_div_mul, ← Nat.div_div_eq_div_mul]
      have h1 : (lo32 + hi32 * TWO32) / TWO32 = hi32 := by
        rw [Nat.mul_comm hi32 TWO32, Nat.add_mul_div_left _ _ (by decide),
            Nat.div_eq_of_lt hlo, Nat.zero_add]
      have h2 : (hi32 * TWO32) / TWO32 = hi32 :=
        Nat.mul_div_cancel _ (by decide)
      rw [h1, h2]
    rw [hlo0, Bool.false_or, hsum]

private theorem u64_or_disjoint32 (lo32 hi32 : Nat) (hlo : lo32 < TWO32) (hhi : hi32 < TWO32) :
    (UInt64.ofNat lo32 ||| UInt64.ofNat (hi32 * TWO32)).toNat = lo32 + hi32 * TWO32 := by
  have h1 : (UInt64.ofNat lo32).toNat = lo32 := by
    rw [u64_ofNat_toNat]; exact Nat.mod_eq_of_lt (by dsimp [TWO32, TWO64] at hlo ⊢; omega)
  have h2 : (UInt64.ofNat (hi32 * TWO32)).toNat = hi32 * TWO32 := by
    rw [u64_ofNat_toNat]; exact Nat.mod_eq_of_lt (by dsimp [TWO32, TWO64] at hhi ⊢; omega)
  rw [UInt64.toNat_or, h1, h2]
  exact nat_or_disjoint32 lo32 hi32 hlo

-- Helper: Goldilocks canonical add/sub/mul stage models matching om_block_c_goldilocks_alu.v exactly.
def rtlReduceCanon (s : Nat) : Nat :=
  if GLK_P ≤ s then s - GLK_P else s

def rtlBlockCAdd (a b : UInt64) : Nat :=
  let sum65 := a.toNat + b.toNat
  let folded := if TWO64 ≤ sum65 then (sum65 - TWO64) + GLK_EPS else sum65
  rtlReduceCanon folded

def rtlBlockCSub (a b : UInt64) : Nat :=
  if b.toNat ≤ a.toNat then a.toNat - b.toNat
  else
    let d := TWO64 + a.toNat - b.toNat
    rtlReduceCanon (d - GLK_EPS)

-- Exact 16-limb radix-16 hardware product decomposition (S1..S11 of om_block_c_goldilocks_alu.v).
def rtlBlockCProd128 (a b : UInt64) : Nat :=
  let a0 := a.toNat % TWO16
  let a1 := (a.toNat / TWO16) % TWO16
  let a2 := (a.toNat / (TWO16 * TWO16)) % TWO16
  let a3 := a.toNat / (TWO16 * TWO16 * TWO16)
  let b0 := b.toNat % TWO16
  let b1 := (b.toNat / TWO16) % TWO16
  let b2 := (b.toNat / (TWO16 * TWO16)) % TWO16
  let b3 := b.toNat / (TWO16 * TWO16 * TWO16)
  let d0 := a0 * b0
  let d1 := a0 * b1 + a1 * b0
  let d2 := a0 * b2 + a1 * b1 + a2 * b0
  let d3 := a0 * b3 + a1 * b2 + a2 * b1 + a3 * b0
  let d4 := a1 * b3 + a2 * b2 + a3 * b1
  let d5 := a2 * b3 + a3 * b2
  let d6 := a3 * b3
  d0 + d1 * TWO16 + d2 * TWO32 + d3 * (TWO32 * TWO16) +
  d4 * TWO64 + d5 * (TWO64 * TWO16) + d6 * (TWO64 * TWO32)

-- Exact Solinas reduction stages S12..S20 of om_block_c_goldilocks_alu.v.
def rtlBlockCMul (a b : UInt64) : Nat :=
  let prod := rtlBlockCProd128 a b
  let lo := prod % TWO64
  let hi := prod / TWO64
  let hlo := hi % TWO32
  let hhi := hi / TWO32
  let t0 := if hhi ≤ lo then lo - hhi else (TWO64 + lo - hhi) - GLK_EPS
  let t1 := hlo * GLK_EPS
  let s65 := t0 + t1
  let folded := if TWO64 ≤ s65 then (s65 - TWO64) + GLK_EPS else s65
  rtlReduceCanon folded

def rtlBlockCStage21 (op a b : UInt64) : Nat :=
  if op = 0 then rtlBlockCAdd a b
  else if op = 1 then rtlBlockCSub a b
  else rtlBlockCMul a b

private theorem fn0_b6 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_0_exec (f + 1) 6 st env = (st, (env 22)) := rfl

private theorem fn0_b4 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_0_exec (f + 1) 4 st env =
      let env := envSet env 16 (UInt64.ofNat 18446744069414584321)
      let env := envSet env 17 ((env 12) - (env 16))
      let bp_0 := (env 10)
      let bp_1 := (env 11)
      let bp_2 := (env 17)
      let env := envSet env 20 bp_0
      let env := envSet env 21 bp_1
      let env := envSet env 22 bp_2
      fn_0_exec f 6 st env := rfl

private theorem fn0_b5 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_0_exec (f + 1) 5 st env =
      let bp_0 := (env 10)
      let bp_1 := (env 11)
      let bp_2 := (env 12)
      let env := envSet env 20 bp_0
      let env := envSet env 21 bp_1
      let env := envSet env 22 bp_2
      fn_0_exec f 6 st env := rfl

private theorem fn0_b3 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_0_exec (f + 1) 3 st env =
      let env := envSet env 13 (UInt64.ofNat 18446744069414584321)
      let env := envSet env 14 (b2u ((env 12) >= (env 13)))
      if u2b (env 14) then fn_0_exec f 4 st env else fn_0_exec f 5 st env := rfl

private theorem fn0_b1 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_0_exec (f + 1) 1 st env =
      let env := envSet env 6 (UInt64.ofNat 4294967295)
      let env := envSet env 7 ((env 3) + (env 6))
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 7)
      let env := envSet env 10 bp_0
      let env := envSet env 11 bp_1
      let env := envSet env 12 bp_2
      fn_0_exec f 3 st env := rfl

private theorem fn0_b2 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_0_exec (f + 1) 2 st env =
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 3)
      let env := envSet env 10 bp_0
      let env := envSet env 11 bp_1
      let env := envSet env 12 bp_2
      fn_0_exec f 3 st env := rfl

private theorem fn0_b0 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_0_exec (f + 1) 0 st env =
      let env := envSet env 3 ((env 1) + (env 2))
      let env := envSet env 4 (b2u ((env 3) < (env 1)))
      if u2b (env 4) then fn_0_exec f 1 st env else fn_0_exec f 2 st env := rfl

private theorem fn0_blk3 (k : Nat) (st : State) (env : Nat → UInt64) :
    fn_0_exec (k + 3) 3 st env =
      let f := env 12
      (st, if UInt64.ofNat 18446744069414584321 ≤ f then f - UInt64.ofNat 18446744069414584321 else f) := by
  have hb4 : ∀ env0 : Nat → UInt64,
      fn_0_exec (k + 2) 4 st env0 = (st, env0 12 - UInt64.ofNat 18446744069414584321) := by
    intro env0; rw [fn0_b4]; dsimp only; rw [fn0_b6]; simp [envSet]
  have hb5 : ∀ env0 : Nat → UInt64,
      fn_0_exec (k + 2) 5 st env0 = (st, env0 12) := by
    intro env0; rw [fn0_b5]; dsimp only; rw [fn0_b6]; simp [envSet]
  rw [fn0_b3]; dsimp only
  rw [hb4, hb5]
  simp only [envSet, u2b_b2u, Nat.reduceEqDiff, ↓reduceIte]
  by_cases h : UInt64.ofNat 18446744069414584321 ≤ env 12
  · simp only [ge_iff_le, h, decide_true, ↓reduceIte]
  · simp only [ge_iff_le, h, decide_false, Bool.false_eq_true, ↓reduceIte]

private theorem fn0_eval_eq (fuel : Nat) (hf : 6 ≤ fuel) (st : State) (a b : UInt64) :
    fn_0 fuel st a b =
      let s := a + b
      let f := if s < a then s + UInt64.ofNat 4294967295 else s
      let r := if UInt64.ofNat 18446744069414584321 ≤ f then f - UInt64.ofNat 18446744069414584321 else f
      (st, r) := by
  obtain ⟨k, rfl⟩ : ∃ k, fuel = k + 6 := ⟨fuel - 6, by omega⟩
  have hb1 : ∀ env0 : Nat → UInt64,
      fn_0_exec (k + 5) 1 st env0 =
        let f := env0 3 + UInt64.ofNat 4294967295
        (st, if UInt64.ofNat 18446744069414584321 ≤ f then f - UInt64.ofNat 18446744069414584321 else f) := by
    intro env0; rw [fn0_b1]; dsimp only; rw [fn0_blk3 (k + 1)]; simp [envSet]
  have hb2 : ∀ env0 : Nat → UInt64,
      fn_0_exec (k + 5) 2 st env0 =
        let f := env0 3
        (st, if UInt64.ofNat 18446744069414584321 ≤ f then f - UInt64.ofNat 18446744069414584321 else f) := by
    intro env0; rw [fn0_b2]; dsimp only; rw [fn0_blk3 (k + 1)]; simp [envSet]
  unfold fn_0; dsimp only
  rw [fn0_b0]; dsimp only
  rw [hb1, hb2]
  simp only [envSet, u2b_b2u, Nat.reduceEqDiff, ↓reduceIte]
  by_cases h : a + b < a
  · simp only [h, decide_true, ↓reduceIte]
  · simp only [h, decide_false, Bool.false_eq_true, ↓reduceIte]

private theorem fn1_b6 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_1_exec (f + 1) 6 st env = (st, (env 23)) := rfl

private theorem fn1_b4 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_1_exec (f + 1) 4 st env =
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
      fn_1_exec f 6 st env := rfl

private theorem fn1_b5 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_1_exec (f + 1) 5 st env =
      let bp_0 := (env 8)
      let bp_1 := (env 9)
      let bp_2 := (env 10)
      let bp_3 := (env 12)
      let env := envSet env 20 bp_0
      let env := envSet env 21 bp_1
      let env := envSet env 22 bp_2
      let env := envSet env 23 bp_3
      fn_1_exec f 6 st env := rfl

private theorem fn1_b3 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_1_exec (f + 1) 3 st env =
      let env := envSet env 10 ((env 8) - (env 9))
      let env := envSet env 11 (UInt64.ofNat 4294967295)
      let env := envSet env 12 ((env 10) - (env 11))
      let env := envSet env 13 (UInt64.ofNat 18446744069414584321)
      let env := envSet env 14 (b2u ((env 12) >= (env 13)))
      if u2b (env 14) then fn_1_exec f 4 st env else fn_1_exec f 5 st env := rfl

private theorem fn1_b1 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_1_exec (f + 1) 1 st env =
      let env := envSet env 5 ((env 1) - (env 2))
      (st, (env 5)) := rfl

private theorem fn1_b2 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_1_exec (f + 1) 2 st env =
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let env := envSet env 8 bp_0
      let env := envSet env 9 bp_1
      fn_1_exec f 3 st env := rfl

private theorem fn1_b0 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_1_exec (f + 1) 0 st env =
      let env := envSet env 3 (b2u ((env 1) >= (env 2)))
      if u2b (env 3) then fn_1_exec f 1 st env else fn_1_exec f 2 st env := rfl

private theorem fn1_blk3 (k : Nat) (st : State) (env : Nat → UInt64) :
    fn_1_exec (k + 3) 3 st env =
      let r0 := env 8 - env 9 - UInt64.ofNat 4294967295
      (st, if UInt64.ofNat 18446744069414584321 ≤ r0 then r0 - UInt64.ofNat 18446744069414584321 else r0) := by
  have hb4 : ∀ env0 : Nat → UInt64,
      fn_1_exec (k + 2) 4 st env0 = (st, env0 12 - UInt64.ofNat 18446744069414584321) := by
    intro env0; rw [fn1_b4]; dsimp only; rw [fn1_b6]; simp [envSet]
  have hb5 : ∀ env0 : Nat → UInt64,
      fn_1_exec (k + 2) 5 st env0 = (st, env0 12) := by
    intro env0; rw [fn1_b5]; dsimp only; rw [fn1_b6]; simp [envSet]
  rw [fn1_b3]; dsimp only
  rw [hb4, hb5]
  simp only [envSet, u2b_b2u, Nat.reduceEqDiff, ↓reduceIte]
  by_cases h : UInt64.ofNat 18446744069414584321 ≤ env 8 - env 9 - UInt64.ofNat 4294967295
  · simp only [ge_iff_le, h, decide_true, ↓reduceIte]
  · simp only [ge_iff_le, h, decide_false, Bool.false_eq_true, ↓reduceIte]

private theorem fn1_eval_eq (fuel : Nat) (hf : 6 ≤ fuel) (st : State) (a b : UInt64) :
    fn_1 fuel st a b =
      if b ≤ a then (st, a - b)
      else
        let r0 := a - b - UInt64.ofNat 4294967295
        let r := if UInt64.ofNat 18446744069414584321 ≤ r0 then r0 - UInt64.ofNat 18446744069414584321 else r0
        (st, r) := by
  obtain ⟨k, rfl⟩ : ∃ k, fuel = k + 6 := ⟨fuel - 6, by omega⟩
  have hb1 : ∀ env0 : Nat → UInt64, fn_1_exec (k + 5) 1 st env0 = (st, env0 1 - env0 2) := by
    intro env0; rw [fn1_b1]; simp [envSet]
  have hb2 : ∀ env0 : Nat → UInt64,
      fn_1_exec (k + 5) 2 st env0 =
        let r0 := env0 1 - env0 2 - UInt64.ofNat 4294967295
        (st, if UInt64.ofNat 18446744069414584321 ≤ r0 then r0 - UInt64.ofNat 18446744069414584321 else r0) := by
    intro env0; rw [fn1_b2]; dsimp only; rw [fn1_blk3 (k + 1)]; simp [envSet]
  unfold fn_1; dsimp only
  rw [fn1_b0]; dsimp only
  rw [hb1, hb2]
  simp only [envSet, u2b_b2u, Nat.reduceEqDiff, ↓reduceIte]
  by_cases h : b ≤ a
  · simp only [ge_iff_le, h, decide_true, ↓reduceIte]
  · simp only [ge_iff_le, h, decide_false, Bool.false_eq_true, ↓reduceIte]

-- Theorem 3: Lifted OSC1IR fn_0 (glk_add) matches exact Goldilocks (a + b) mod p AND Block C RTL add.
theorem osc1ir_glk_add_exact (st : State) (a b : UInt64)
    (ha : a.toNat < GLK_P) (hb : b.toNat < GLK_P) :
    (fn_0 16 st a b).1 = st ∧
    (fn_0 16 st a b).2.toNat = (a.toNat + b.toNat) % GLK_P ∧
    (fn_0 16 st a b).2.toNat = rtlBlockCAdd a b := by
  rw [fn0_eval_eq 16 (by omega) st a b]
  dsimp only [rtlBlockCAdd, rtlReduceCanon]
  have hadd : (a + b).toNat = (a.toNat + b.toNat) % TWO64 := UInt64.toNat_add a b
  have hlt_iff : ((a + b) < a) ↔ TWO64 ≤ a.toNat + b.toNat := by
    change (a + b).toNat < a.toNat ↔ _
    rw [hadd]
    dsimp [GLK_P, TWO64] at ha hb ⊢
    omega
  refine ⟨rfl, ?_⟩
  by_cases hov : (a + b) < a
  · have hge : TWO64 ≤ a.toNat + b.toNat := hlt_iff.mp hov
    have hsum1 : (a + b).toNat = a.toNat + b.toNat - TWO64 := by
      rw [hadd]; dsimp [GLK_P, TWO64] at ha hb hge ⊢; omega
    have hf : (a + b + UInt64.ofNat 4294967295).toNat = a.toNat + b.toNat - TWO64 + GLK_EPS := by
      rw [UInt64.toNat_add, hsum1, u64_eps_toNat, ← two64_eq_pow]
      dsimp [GLK_P, GLK_EPS, TWO64] at ha hb hge ⊢; omega
    simp only [hov, ↓reduceIte, hge]
    by_cases hgep : UInt64.ofNat 18446744069414584321 ≤ (a + b + UInt64.ofNat 4294967295)
    · have hgep_nat : GLK_P ≤ a.toNat + b.toNat - TWO64 + GLK_EPS := by
        have h1 : (UInt64.ofNat 18446744069414584321).toNat ≤ (a + b + UInt64.ofNat 4294967295).toNat := hgep
        rw [hf, u64_p_toNat] at h1; exact h1
      have hsub : (a + b + UInt64.ofNat 4294967295 - UInt64.ofNat 18446744069414584321).toNat =
                  (a.toNat + b.toNat - TWO64 + GLK_EPS) - GLK_P := by
        rw [UInt64.toNat_sub_of_le _ _ hgep, hf, u64_p_toNat]
      simp only [hgep, ↓reduceIte, hgep_nat, hsub]
      refine ⟨?_, trivial⟩
      dsimp [GLK_P, GLK_EPS, TWO64] at ha hb hge hgep_nat ⊢; omega
    · have hltp_nat : ¬(GLK_P ≤ a.toNat + b.toNat - TWO64 + GLK_EPS) := by
        intro hle; apply hgep
        change (UInt64.ofNat 18446744069414584321).toNat ≤ (a + b + UInt64.ofNat 4294967295).toNat
        rw [hf, u64_p_toNat]; exact hle
      simp only [hgep, ↓reduceIte, hltp_nat, hf]
      refine ⟨?_, trivial⟩
      dsimp [GLK_P, GLK_EPS, TWO64] at ha hb hge hltp_nat ⊢; omega
  · have hno : ¬(TWO64 ≤ a.toNat + b.toNat) := fun h => hov (hlt_iff.mpr h)
    have hsum1 : (a + b).toNat = a.toNat + b.toNat := by
      rw [hadd]; dsimp [GLK_P, TWO64] at ha hb hno ⊢; omega
    simp only [hov, ↓reduceIte, hno]
    by_cases hgep : UInt64.ofNat 18446744069414584321 ≤ (a + b)
    · have hgep_nat : GLK_P ≤ a.toNat + b.toNat := by
        have h1 : (UInt64.ofNat 18446744069414584321).toNat ≤ (a + b).toNat := hgep
        rw [hsum1, u64_p_toNat] at h1; exact h1
      have hsub : (a + b - UInt64.ofNat 18446744069414584321).toNat = (a.toNat + b.toNat) - GLK_P := by
        rw [UInt64.toNat_sub_of_le _ _ hgep, hsum1, u64_p_toNat]
      simp only [hgep, ↓reduceIte, hgep_nat, hsub]
      refine ⟨?_, trivial⟩
      dsimp [GLK_P, TWO64] at ha hb hno hgep_nat ⊢; omega
    · have hltp_nat : ¬(GLK_P ≤ a.toNat + b.toNat) := by
        intro hle; apply hgep
        change (UInt64.ofNat 18446744069414584321).toNat ≤ (a + b).toNat
        rw [hsum1, u64_p_toNat]; exact hle
      simp only [hgep, ↓reduceIte, hltp_nat, hsum1]
      refine ⟨?_, trivial⟩
      dsimp [GLK_P, TWO64] at ha hb hno hltp_nat ⊢; omega

-- Theorem 4: Lifted OSC1IR fn_1 (glk_sub) matches exact Goldilocks (a - b) mod p AND Block C RTL sub.
theorem osc1ir_glk_sub_exact (st : State) (a b : UInt64)
    (ha : a.toNat < GLK_P) (hb : b.toNat < GLK_P) :
    (fn_1 16 st a b).1 = st ∧
    (fn_1 16 st a b).2.toNat = (a.toNat + GLK_P - b.toNat) % GLK_P ∧
    (fn_1 16 st a b).2.toNat = rtlBlockCSub a b := by
  rw [fn1_eval_eq 16 (by omega) st a b]
  dsimp only [rtlBlockCSub, rtlReduceCanon]
  by_cases hge : b ≤ a
  · have hge_nat : b.toNat ≤ a.toNat := hge
    have hsub : (a - b).toNat = a.toNat - b.toNat := UInt64.toNat_sub_of_le a b hge
    simp only [hge, ↓reduceIte, hge_nat, hsub]
    refine ⟨trivial, ?_, trivial⟩
    dsimp [GLK_P] at ha hb hge_nat ⊢; omega
  · have hlt_nat : ¬(b.toNat ≤ a.toNat) := hge
    have hd : (a - b).toNat = TWO64 + a.toNat - b.toNat := by
      rw [UInt64.toNat_sub, ← two64_eq_pow]
      dsimp [GLK_P, TWO64] at ha hb hlt_nat ⊢; omega
    have hge_eps : UInt64.ofNat 4294967295 ≤ (a - b) := by
      change (UInt64.ofNat 4294967295).toNat ≤ (a - b).toNat
      rw [hd, u64_eps_toNat]
      dsimp [GLK_P, GLK_EPS, TWO64] at ha hb hlt_nat ⊢; omega
    have hr : (a - b - UInt64.ofNat 4294967295).toNat = (TWO64 + a.toNat - b.toNat) - GLK_EPS := by
      rw [UInt64.toNat_sub_of_le _ _ hge_eps, hd, u64_eps_toNat]
    have hltp : ¬(UInt64.ofNat 18446744069414584321 ≤ (a - b - UInt64.ofNat 4294967295)) := by
      intro hle
      have h1 : (UInt64.ofNat 18446744069414584321).toNat ≤ (a - b - UInt64.ofNat 4294967295).toNat := hle
      rw [hr, u64_p_toNat] at h1
      dsimp [GLK_P, GLK_EPS, TWO64] at ha hb hlt_nat h1; omega
    have hltp_nat : ¬(GLK_P ≤ (TWO64 + a.toNat - b.toNat) - GLK_EPS) := by
      dsimp [GLK_P, GLK_EPS, TWO64] at ha hb hlt_nat ⊢; omega
    simp only [hge, ↓reduceIte, hlt_nat, hltp, hltp_nat, hr]
    refine ⟨trivial, ?_, trivial⟩
    dsimp [GLK_P, GLK_EPS, TWO64] at ha hb hlt_nat ⊢; omega

-- Theorem 5: Block C 16 parallel 16x16->32 radix-16 multipliers + diagonal tree equals exact a * b.
theorem rtl_mul16x16_exact_decomp (a b : UInt64) :
    rtlBlockCProd128 a b = a.toNat * b.toNat := by
  have ha_lt : a.toNat < TWO64 := u64_toNat_lt a
  have hb_lt : b.toNat < TWO64 := u64_toNat_lt b
  dsimp only [rtlBlockCProd128]
  let a0 := a.toNat % TWO16
  let a1 := (a.toNat / TWO16) % TWO16
  let a2 := (a.toNat / (TWO16 * TWO16)) % TWO16
  let a3 := a.toNat / (TWO16 * TWO16 * TWO16)
  let b0 := b.toNat % TWO16
  let b1 := (b.toNat / TWO16) % TWO16
  let b2 := (b.toNat / (TWO16 * TWO16)) % TWO16
  let b3 := b.toNat / (TWO16 * TWO16 * TWO16)
  have ha_eq : a.toNat = a0 + a1 * TWO16 + a2 * TWO32 + a3 * (TWO32 * TWO16) := by
    dsimp only [a0, a1, a2, a3, TWO16, TWO32, TWO64] at ha_lt ⊢; omega
  have hb_eq : b.toNat = b0 + b1 * TWO16 + b2 * TWO32 + b3 * (TWO32 * TWO16) := by
    dsimp only [b0, b1, b2, b3, TWO16, TWO32, TWO64] at hb_lt ⊢; omega
  have hpow1 : TWO16 * TWO16 = TWO32 := by decide
  have hpow2 : TWO32 * TWO32 = TWO64 := by decide
  have hpow3 : TWO16 * TWO32 = TWO32 * TWO16 := Nat.mul_comm _ _
  have hpow4 : TWO16 * (TWO32 * TWO16) = TWO64 := by decide
  have hpow5 : TWO32 * (TWO32 * TWO16) = TWO64 * TWO16 := by decide
  have hpow6 : (TWO32 * TWO16) * (TWO32 * TWO16) = TWO64 * TWO32 := by decide
  have hprod_expand :
      a.toNat * b.toNat =
        (a0 + a1 * TWO16 + a2 * TWO32 + a3 * (TWO32 * TWO16)) *
        (b0 + b1 * TWO16 + b2 * TWO32 + b3 * (TWO32 * TWO16)) := by
    rw [← ha_eq, ← hb_eq]
  change (a0 * b0) + (a0 * b1 + a1 * b0) * TWO16 + (a0 * b2 + a1 * b1 + a2 * b0) * TWO32 +
    (a0 * b3 + a1 * b2 + a2 * b1 + a3 * b0) * (TWO32 * TWO16) +
    (a1 * b3 + a2 * b2 + a3 * b1) * TWO64 +
    (a2 * b3 + a3 * b2) * (TWO64 * TWO16) +
    (a3 * b3) * (TWO64 * TWO32) = a.toNat * b.toNat
  rw [hprod_expand]
  simp only [Nat.mul_add, Nat.add_mul, Nat.mul_assoc]
  rw [show TWO16 * b0 = b0 * TWO16 from Nat.mul_comm _ _,
      show TWO32 * b0 = b0 * TWO32 from Nat.mul_comm _ _,
      show TWO32 * (b0 * TWO16) = b0 * (TWO32 * TWO16) by rw [Nat.mul_left_comm, Nat.mul_comm TWO32 TWO16],
      show TWO16 * (b1 * TWO16) = b1 * TWO32 by rw [Nat.mul_left_comm, hpow1],
      show TWO16 * (b2 * TWO32) = b2 * (TWO32 * TWO16) by rw [Nat.mul_left_comm, hpow3],
      show TWO16 * (b3 * (TWO32 * TWO16)) = b3 * TWO64 by rw [Nat.mul_left_comm, hpow4],
      show TWO32 * (b1 * TWO16) = b1 * (TWO32 * TWO16) by rw [Nat.mul_left_comm],
      show TWO32 * (b2 * TWO32) = b2 * TWO64 by rw [Nat.mul_left_comm, hpow2],
      show TWO32 * (b3 * (TWO32 * TWO16)) = b3 * (TWO64 * TWO16) by rw [Nat.mul_left_comm, hpow5],
      show TWO32 * (b1 * TWO32) = b1 * TWO64 by rw [Nat.mul_left_comm, hpow2],
      show TWO32 * (b2 * (TWO32 * TWO16)) = b2 * (TWO64 * TWO16) by rw [Nat.mul_left_comm, hpow5],
      show TWO32 * (b3 * TWO64) = b3 * (TWO64 * TWO32) by rw [Nat.mul_left_comm, Nat.mul_comm TWO32 TWO64]]
  omega

-- Helper lemma: Goldilocks 128-bit Solinas reduction formula is exact mod GLK_P for any prod < TWO64 * TWO64.
private theorem solinas_reduce_exact (prod : Nat) (hprod : prod < TWO64 * TWO64) :
    let lo := prod % TWO64
    let hi := prod / TWO64
    let hlo := hi % TWO32
    let hhi := hi / TWO32
    let t0 := if hhi ≤ lo then lo - hhi else (TWO64 + lo - hhi) - GLK_EPS
    let t1 := hlo * GLK_EPS
    let s65 := t0 + t1
    let folded := if TWO64 ≤ s65 then (s65 - TWO64) + GLK_EPS else s65
    rtlReduceCanon folded = prod % GLK_P := by
  intro lo hi hlo hhi t0 t1 s65 folded
  have hlo_lt : lo < TWO64 := Nat.mod_lt prod (by decide)
  have hhi_lt : hi < TWO64 := (Nat.div_lt_iff_lt_mul (by decide)).mpr hprod
  have hhlo_lt : hlo < TWO32 := Nat.mod_lt hi (by decide)
  have hhhi_lt : hhi < TWO32 := by
    have h1 : hi < TWO32 * TWO32 := by rw [two32_sq_eq_two64]; exact hhi_lt
    exact (Nat.div_lt_iff_lt_mul (by decide)).mpr h1
  have hprod_eq : prod = lo + TWO64 * (hlo + TWO32 * hhi) := by
    have h1 : prod = TWO64 * hi + lo := (Nat.div_add_mod prod TWO64).symm
    have h2 : hi = TWO32 * hhi + hlo := (Nat.div_add_mod hi TWO32).symm
    rw [h1, h2, Nat.add_comm (TWO32 * hhi) hlo, Nat.add_comm _ lo]
  have hsol : (prod + hhi) % GLK_P = (lo + t1) % GLK_P := by
    rw [hprod_eq]
    exact (goldilocks_solinas_identities.2.2.2 lo hlo hhi)
  have ht0_lt : t0 < TWO64 := by
    dsimp only [t0]
    by_cases hle : hhi ≤ lo
    · simp only [hle, ↓reduceIte]
      exact Nat.lt_of_le_of_lt (Nat.sub_le lo hhi) hlo_lt
    · simp only [hle, ↓reduceIte]
      dsimp only [GLK_EPS, TWO32, TWO64] at hlo_lt hhhi_lt hle ⊢; omega
  have ht1_le : t1 ≤ GLK_EPS * GLK_EPS := by
    dsimp only [t1]
    exact Nat.mul_le_mul_right GLK_EPS (by dsimp only [GLK_EPS, TWO32] at hhlo_lt ⊢; omega)
  have ht0_mod : (t0 + hhi) % GLK_P = lo % GLK_P := by
    dsimp only [t0]
    by_cases hle : hhi ≤ lo
    · simp only [hle, ↓reduceIte]
      rw [Nat.sub_add_cancel hle]
    · simp only [hle, ↓reduceIte]
      have hrewrite : (TWO64 + lo - hhi) - GLK_EPS + hhi = lo + GLK_P := by
        dsimp only [GLK_P, GLK_EPS, TWO32, TWO64] at hlo_lt hhhi_lt hle ⊢; omega
      rw [hrewrite, Nat.add_mod_right]
  have hs65_mod : s65 % GLK_P = prod % GLK_P := by
    have h1 : (s65 + hhi) % GLK_P = (lo + t1) % GLK_P := by
      have : s65 + hhi = (t0 + hhi) + t1 := by dsimp only [s65]; omega
      rw [this, Nat.add_mod, ht0_mod, ← Nat.add_mod]
    have h2 : (s65 + hhi) % GLK_P = (prod + hhi) % GLK_P := by rw [h1, ← hsol]
    have hcancel : ∀ x y k m : Nat, m > 0 → (x + k) % m = (y + k) % m → x % m = y % m := by
      intro x y k m hm heq
      have hx : (x % m + k % m) % m = (y % m + k % m) % m := by
        rw [← Nat.add_mod, ← Nat.add_mod]; exact heq
      have hxm : x % m < m := Nat.mod_lt x hm
      have hym : y % m < m := Nat.mod_lt y hm
      have hkm : k % m < m := Nat.mod_lt k hm
      have hmod_step : ∀ u v : Nat, u < m → v < m → (u + v) % m = if u + v < m then u + v else u + v - m := by
        intro u v hu hv
        by_cases hlt : u + v < m
        · simp only [hlt, ↓reduceIte]; exact Nat.mod_eq_of_lt hlt
        · simp only [hlt, ↓reduceIte]
          rw [Nat.mod_eq_sub_mod (by omega)]
          exact Nat.mod_eq_of_lt (by omega)
      rw [hmod_step (x % m) (k % m) hxm hkm, hmod_step (y % m) (k % m) hym hkm] at hx
      split at hx <;> split at hx <;> omega
    exact hcancel s65 prod hhi GLK_P (by decide) h2
  have hs65_lt : s65 < TWO64 + GLK_P := by
    have ht1_lt : t1 < GLK_P := Nat.lt_of_le_of_lt ht1_le (by decide)
    exact Nat.add_lt_add ht0_lt ht1_lt
  have hfold_lt : folded < 2 * GLK_P := by
    dsimp only [folded]
    by_cases hge : TWO64 ≤ s65
    · simp only [hge, ↓reduceIte]
      dsimp only [GLK_P, GLK_EPS, TWO64] at hs65_lt hge ⊢; omega
    · simp only [hge, ↓reduceIte]
      dsimp only [GLK_P, TWO64] at hge ⊢; omega
  have hfold_mod : folded % GLK_P = s65 % GLK_P := by
    dsimp only [folded]
    by_cases hge : TWO64 ≤ s65
    · simp only [hge, ↓reduceIte]
      have hrew : s65 = (s65 - TWO64 + GLK_EPS) + GLK_P := by
        dsimp only [GLK_P, GLK_EPS, TWO64] at hge ⊢; omega
      calc (s65 - TWO64 + GLK_EPS) % GLK_P
        _ = ((s65 - TWO64 + GLK_EPS) + GLK_P) % GLK_P := (Nat.add_mod_right _ _).symm
        _ = s65 % GLK_P := by rw [← hrew]
    · simp only [hge, ↓reduceIte]
  dsimp only [rtlReduceCanon]
  by_cases hgep : GLK_P ≤ folded
  · simp only [hgep, ↓reduceIte]
    have hltp : folded - GLK_P < GLK_P := by omega
    have hmod : folded % GLK_P = folded - GLK_P := by
      have hrew : folded = (folded - GLK_P) + GLK_P := by omega
      calc folded % GLK_P
        _ = ((folded - GLK_P) + GLK_P) % GLK_P := by rw [← hrew]
        _ = (folded - GLK_P) % GLK_P := Nat.add_mod_right _ _
        _ = folded - GLK_P := Nat.mod_eq_of_lt hltp
    rw [← hs65_mod, ← hfold_mod, hmod]
  · simp only [hgep, ↓reduceIte]
    rw [← hs65_mod, ← hfold_mod, Nat.mod_eq_of_lt (Nat.lt_of_not_le hgep)]

-- Theorem 6: Block C RTL add/sub/mul pipeline stages are exact mod GLK_P for all canonical inputs.
theorem rtl_block_c_solinas_exact (a b : UInt64)
    (ha : a.toNat < GLK_P) (hb : b.toNat < GLK_P) :
    rtlBlockCAdd a b = (a.toNat + b.toNat) % GLK_P ∧
    rtlBlockCSub a b = (a.toNat + GLK_P - b.toNat) % GLK_P ∧
    rtlBlockCMul a b = (a.toNat * b.toNat) % GLK_P := by
  refine ⟨?_, ?_, ?_⟩
  · have h := osc1ir_glk_add_exact { mem := fun _ _ => 0 } a b ha hb
    rw [← h.2.2, h.2.1]
  · have h := osc1ir_glk_sub_exact { mem := fun _ _ => 0 } a b ha hb
    rw [← h.2.2, h.2.1]
  · dsimp only [rtlBlockCMul]
    rw [rtl_mul16x16_exact_decomp a b]
    have hlt : a.toNat * b.toNat < TWO64 * TWO64 :=
      Nat.mul_lt_mul_of_lt_of_lt (by dsimp [GLK_P, TWO64] at ha ⊢; omega) (by dsimp [GLK_P, TWO64] at hb ⊢; omega)
    exact solinas_reduce_exact (a.toNat * b.toNat) hlt

-- Fast sub-second symbolic evaluation of lifted OSC1IR fn_2 (glk_mul) blocks 0..9.
private theorem fn2_b9 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (f + 1) 9 st env = (st, env 116) := rfl

private theorem fn2_b7 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (f + 1) 7 st env =
      let env := envSet env 99 (UInt64.ofNat 18446744069414584321)
      let env := envSet env 100 ((env 95) - (env 99))
      let bp_0 := (env 82); let bp_1 := (env 83); let bp_2 := (env 84); let bp_3 := (env 85)
      let bp_4 := (env 86); let bp_5 := (env 87); let bp_6 := (env 88); let bp_7 := (env 89)
      let bp_8 := (env 90); let bp_9 := (env 91); let bp_10 := (env 92); let bp_11 := (env 93)
      let bp_12 := (env 94); let bp_13 := (env 100)
      let env := envSet env 103 bp_0; let env := envSet env 104 bp_1; let env := envSet env 105 bp_2
      let env := envSet env 106 bp_3; let env := envSet env 107 bp_4; let env := envSet env 108 bp_5
      let env := envSet env 109 bp_6; let env := envSet env 110 bp_7; let env := envSet env 111 bp_8
      let env := envSet env 112 bp_9; let env := envSet env 113 bp_10; let env := envSet env 114 bp_11
      let env := envSet env 115 bp_12; let env := envSet env 116 bp_13
      fn_2_exec f 9 st env := rfl

private theorem fn2_b8 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (f + 1) 8 st env =
      let bp_0 := (env 82); let bp_1 := (env 83); let bp_2 := (env 84); let bp_3 := (env 85)
      let bp_4 := (env 86); let bp_5 := (env 87); let bp_6 := (env 88); let bp_7 := (env 89)
      let bp_8 := (env 90); let bp_9 := (env 91); let bp_10 := (env 92); let bp_11 := (env 93)
      let bp_12 := (env 94); let bp_13 := (env 95)
      let env := envSet env 103 bp_0; let env := envSet env 104 bp_1; let env := envSet env 105 bp_2
      let env := envSet env 106 bp_3; let env := envSet env 107 bp_4; let env := envSet env 108 bp_5
      let env := envSet env 109 bp_6; let env := envSet env 110 bp_7; let env := envSet env 111 bp_8
      let env := envSet env 112 bp_9; let env := envSet env 113 bp_10; let env := envSet env 114 bp_11
      let env := envSet env 115 bp_12; let env := envSet env 116 bp_13
      fn_2_exec f 9 st env := rfl

private theorem fn2_b6 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (f + 1) 6 st env =
      let env := envSet env 96 (UInt64.ofNat 18446744069414584321)
      let env := envSet env 97 (b2u ((env 95) >= (env 96)))
      if u2b (env 97) then fn_2_exec f 7 st env else fn_2_exec f 8 st env := rfl

private theorem fn2_b4 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (f + 1) 4 st env =
      let env := envSet env 78 (UInt64.ofNat 4294967295)
      let env := envSet env 79 ((env 75) + (env 78))
      let bp_0 := (env 60); let bp_1 := (env 61); let bp_2 := (env 62); let bp_3 := (env 63)
      let bp_4 := (env 64); let bp_5 := (env 65); let bp_6 := (env 66); let bp_7 := (env 67)
      let bp_8 := (env 68); let bp_9 := (env 69); let bp_10 := (env 70); let bp_11 := (env 71)
      let bp_12 := (env 74); let bp_13 := (env 79)
      let env := envSet env 82 bp_0; let env := envSet env 83 bp_1; let env := envSet env 84 bp_2
      let env := envSet env 85 bp_3; let env := envSet env 86 bp_4; let env := envSet env 87 bp_5
      let env := envSet env 88 bp_6; let env := envSet env 89 bp_7; let env := envSet env 90 bp_8
      let env := envSet env 91 bp_9; let env := envSet env 92 bp_10; let env := envSet env 93 bp_11
      let env := envSet env 94 bp_12; let env := envSet env 95 bp_13
      fn_2_exec f 6 st env := rfl

private theorem fn2_b5 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (f + 1) 5 st env =
      let bp_0 := (env 60); let bp_1 := (env 61); let bp_2 := (env 62); let bp_3 := (env 63)
      let bp_4 := (env 64); let bp_5 := (env 65); let bp_6 := (env 66); let bp_7 := (env 67)
      let bp_8 := (env 68); let bp_9 := (env 69); let bp_10 := (env 70); let bp_11 := (env 71)
      let bp_12 := (env 74); let bp_13 := (env 75)
      let env := envSet env 82 bp_0; let env := envSet env 83 bp_1; let env := envSet env 84 bp_2
      let env := envSet env 85 bp_3; let env := envSet env 86 bp_4; let env := envSet env 87 bp_5
      let env := envSet env 88 bp_6; let env := envSet env 89 bp_7; let env := envSet env 90 bp_8
      let env := envSet env 91 bp_9; let env := envSet env 92 bp_10; let env := envSet env 93 bp_11
      let env := envSet env 94 bp_12; let env := envSet env 95 bp_13
      fn_2_exec f 6 st env := rfl

private theorem fn2_b3 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (f + 1) 3 st env =
      let env := envSet env 72 (UInt64.ofNat 32)
      let env := envSet env 73 ((env 69) <<< (env 72))
      let env := envSet env 74 ((env 73) - (env 69))
      let env := envSet env 75 ((env 71) + (env 74))
      let env := envSet env 76 (b2u ((env 75) < (env 71)))
      if u2b (env 76) then fn_2_exec f 4 st env else fn_2_exec f 5 st env := rfl

private theorem fn2_b1 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (f + 1) 1 st env =
      let env := envSet env 54 ((env 37) - (env 50))
      let bp_0 := (env 1); let bp_1 := (env 2); let bp_2 := (env 7); let bp_3 := (env 12)
      let bp_4 := (env 17); let bp_5 := (env 22); let bp_6 := (env 30); let bp_7 := (env 37)
      let bp_8 := (env 46); let bp_9 := (env 48); let bp_10 := (env 50); let bp_11 := (env 54)
      let env := envSet env 60 bp_0; let env := envSet env 61 bp_1; let env := envSet env 62 bp_2
      let env := envSet env 63 bp_3; let env := envSet env 64 bp_4; let env := envSet env 65 bp_5
      let env := envSet env 66 bp_6; let env := envSet env 67 bp_7; let env := envSet env 68 bp_8
      let env := envSet env 69 bp_9; let env := envSet env 70 bp_10; let env := envSet env 71 bp_11
      fn_2_exec f 3 st env := rfl

private theorem fn2_b2 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (f + 1) 2 st env =
      let env := envSet env 56 ((env 37) - (env 50))
      let env := envSet env 57 (UInt64.ofNat 4294967295)
      let env := envSet env 58 ((env 56) - (env 57))
      let bp_0 := (env 1); let bp_1 := (env 2); let bp_2 := (env 7); let bp_3 := (env 12)
      let bp_4 := (env 17); let bp_5 := (env 22); let bp_6 := (env 30); let bp_7 := (env 37)
      let bp_8 := (env 46); let bp_9 := (env 48); let bp_10 := (env 50); let bp_11 := (env 58)
      let env := envSet env 60 bp_0; let env := envSet env 61 bp_1; let env := envSet env 62 bp_2
      let env := envSet env 63 bp_3; let env := envSet env 64 bp_4; let env := envSet env 65 bp_5
      let env := envSet env 66 bp_6; let env := envSet env 67 bp_7; let env := envSet env 68 bp_8
      let env := envSet env 69 bp_9; let env := envSet env 70 bp_10; let env := envSet env 71 bp_11
      fn_2_exec f 3 st env := rfl

private def fn2_p0 (a b : UInt64) : UInt64 := (a &&& UInt64.ofNat 4294967295) * (b &&& UInt64.ofNat 4294967295)
private def fn2_p1 (a b : UInt64) : UInt64 := (a &&& UInt64.ofNat 4294967295) * (b >>> UInt64.ofNat 32)
private def fn2_p2 (a b : UInt64) : UInt64 := (a >>> UInt64.ofNat 32) * (b &&& UInt64.ofNat 4294967295)
private def fn2_p3 (a b : UInt64) : UInt64 := (a >>> UInt64.ofNat 32) * (b >>> UInt64.ofNat 32)
private def fn2_mid (a b : UInt64) : UInt64 :=
  (fn2_p0 a b >>> UInt64.ofNat 32) + (fn2_p1 a b &&& UInt64.ofNat 4294967295) + (fn2_p2 a b &&& UInt64.ofNat 4294967295)
private def fn2_lo (a b : UInt64) : UInt64 :=
  (fn2_p0 a b &&& UInt64.ofNat 4294967295) ||| ((fn2_mid a b &&& UInt64.ofNat 4294967295) <<< UInt64.ofNat 32)
private def fn2_hi (a b : UInt64) : UInt64 :=
  fn2_p3 a b + (fn2_p1 a b >>> UInt64.ofNat 32) + (fn2_p2 a b >>> UInt64.ofNat 32) + (fn2_mid a b >>> UInt64.ofNat 32)
private def fn2_hlo (a b : UInt64) : UInt64 := fn2_hi a b &&& UInt64.ofNat 4294967295
private def fn2_hhi (a b : UInt64) : UInt64 := fn2_hi a b >>> UInt64.ofNat 32

private def fn2Canon (v : UInt64) : UInt64 :=
  if UInt64.ofNat 18446744069414584321 ≤ v then v - UInt64.ofNat 18446744069414584321 else v

private def fn2Fold (t0 hlo : UInt64) : UInt64 :=
  let t1 := (hlo <<< UInt64.ofNat 32) - hlo
  let s := t0 + t1
  let f := if s < t0 then s + UInt64.ofNat 4294967295 else s
  fn2Canon f

private def fn2Spec (a b : UInt64) : UInt64 :=
  fn2Fold (if fn2_hhi a b ≤ fn2_lo a b then fn2_lo a b - fn2_hhi a b else fn2_lo a b - fn2_hhi a b - UInt64.ofNat 4294967295) (fn2_hlo a b)

private theorem fn2_blk7_val (k : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (k + 2) 7 st env = (st, env 95 - UInt64.ofNat 18446744069414584321) := by
  rw [fn2_b7]
  extract_lets e99 e100 bp0 bp1 bp2 bp3 bp4 bp5 bp6 bp7 bp8 bp9 bp10 bp11 bp12 bp13 e103 e104 e105 e106 e107 e108 e109 e110 e111 e112 e113 e114 e115 e116
  rw [fn2_b9]
  have h1 : e116 116 = bp13 := by dsimp only [e116]; exact envSet_eq _ _ _
  have h2 : e99 95 = env 95 := by dsimp only [e99]; exact envSet_ne _ _ _ _ (by decide)
  have h3 : e99 99 = UInt64.ofNat 18446744069414584321 := by dsimp only [e99]; exact envSet_eq _ _ _
  have h4 : bp13 = env 95 - UInt64.ofNat 18446744069414584321 := by dsimp only [bp13, e100]; rw [envSet_eq, h2, h3]
  rw [h1, h4]

private theorem fn2_blk8_val (k : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (k + 2) 8 st env = (st, env 95) := by
  rw [fn2_b8]
  extract_lets bp0 bp1 bp2 bp3 bp4 bp5 bp6 bp7 bp8 bp9 bp10 bp11 bp12 bp13 e103 e104 e105 e106 e107 e108 e109 e110 e111 e112 e113 e114 e115 e116
  rw [fn2_b9]
  have h1 : e116 116 = env 95 := by dsimp only [e116, bp13]; exact envSet_eq _ _ _
  rw [h1]

private theorem fn2_blk6_val (k : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (k + 3) 6 st env = (st, fn2Canon (env 95)) := by
  rw [fn2_b6]; extract_lets e96 e97
  have h96_95 : e96 95 = env 95 := by dsimp only [e96]; exact envSet_ne _ _ _ _ (by decide)
  have h96_96 : e96 96 = UInt64.ofNat 18446744069414584321 := by dsimp only [e96]; exact envSet_eq _ _ _
  have h97_95 : e97 95 = env 95 := by dsimp only [e97]; rw [envSet_ne _ _ _ _ (by decide), h96_95]
  have h97_97 : e97 97 = b2u (decide (env 95 ≥ UInt64.ofNat 18446744069414584321)) := by
    dsimp only [e97]; rw [envSet_eq, h96_95, h96_96]
  rw [h97_97, u2b_b2u, fn2_blk7_val, fn2_blk8_val, h97_95]
  unfold fn2Canon
  by_cases h : UInt64.ofNat 18446744069414584321 ≤ env 95
  · simp only [ge_iff_le, h, decide_true, ↓reduceIte]
  · simp only [ge_iff_le, h, decide_false, Bool.false_eq_true, ↓reduceIte]

private theorem fn2_blk4_val (k : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (k + 4) 4 st env = (st, fn2Canon (env 75 + UInt64.ofNat 4294967295)) := by
  rw [fn2_b4]
  extract_lets e78 e79 bp0 bp1 bp2 bp3 bp4 bp5 bp6 bp7 bp8 bp9 bp10 bp11 bp12 bp13 e82 e83 e84 e85 e86 e87 e88 e89 e90 e91 e92 e93 e94 e95
  rw [fn2_blk6_val]
  have h78_75 : e78 75 = env 75 := by dsimp only [e78]; exact envSet_ne _ _ _ _ (by decide)
  have h78_78 : e78 78 = UInt64.ofNat 4294967295 := by dsimp only [e78]; exact envSet_eq _ _ _
  have h79_79 : e79 79 = env 75 + UInt64.ofNat 4294967295 := by dsimp only [e79]; rw [envSet_eq, h78_75, h78_78]
  have h95 : e95 95 = env 75 + UInt64.ofNat 4294967295 := by dsimp only [e95, bp13]; rw [envSet_eq, h79_79]
  rw [h95]

private theorem fn2_blk5_val (k : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (k + 4) 5 st env = (st, fn2Canon (env 75)) := by
  rw [fn2_b5]
  extract_lets bp0 bp1 bp2 bp3 bp4 bp5 bp6 bp7 bp8 bp9 bp10 bp11 bp12 bp13 e82 e83 e84 e85 e86 e87 e88 e89 e90 e91 e92 e93 e94 e95
  rw [fn2_blk6_val]
  have h95 : e95 95 = env 75 := by dsimp only [e95, bp13]; exact envSet_eq _ _ _
  rw [h95]

private theorem fn2_blk3_val (k : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (k + 5) 3 st env = (st, fn2Fold (env 71) (env 69)) := by
  rw [fn2_b3]; extract_lets e72 e73 e74 e75 e76
  have h72_69 : e72 69 = env 69 := by dsimp only [e72]; exact envSet_ne _ _ _ _ (by decide)
  have h72_71 : e72 71 = env 71 := by dsimp only [e72]; exact envSet_ne _ _ _ _ (by decide)
  have h72_72 : e72 72 = UInt64.ofNat 32 := by dsimp only [e72]; exact envSet_eq _ _ _
  have h73_69 : e73 69 = env 69 := by dsimp only [e73]; rw [envSet_ne _ _ _ _ (by decide), h72_69]
  have h73_71 : e73 71 = env 71 := by dsimp only [e73]; rw [envSet_ne _ _ _ _ (by decide), h72_71]
  have h73_73 : e73 73 = env 69 <<< UInt64.ofNat 32 := by dsimp only [e73]; rw [envSet_eq, h72_69, h72_72]
  have h74_71 : e74 71 = env 71 := by dsimp only [e74]; rw [envSet_ne _ _ _ _ (by decide), h73_71]
  have h74_74 : e74 74 = (env 69 <<< UInt64.ofNat 32) - env 69 := by dsimp only [e74]; rw [envSet_eq, h73_73, h73_69]
  have h75_71 : e75 71 = env 71 := by dsimp only [e75]; rw [envSet_ne _ _ _ _ (by decide), h74_71]
  have h75_75 : e75 75 = env 71 + ((env 69 <<< UInt64.ofNat 32) - env 69) := by dsimp only [e75]; rw [envSet_eq, h74_71, h74_74]
  have h76_75 : e76 75 = env 71 + ((env 69 <<< UInt64.ofNat 32) - env 69) := by dsimp only [e76]; rw [envSet_ne _ _ _ _ (by decide), h75_75]
  have h76_76 : e76 76 = b2u (decide (env 71 + ((env 69 <<< UInt64.ofNat 32) - env 69) < env 71)) := by
    dsimp only [e76]; rw [envSet_eq, h75_75, h75_71]
  rw [h76_76, u2b_b2u, fn2_blk4_val, fn2_blk5_val, h76_75]
  unfold fn2Fold
  dsimp only
  by_cases h : env 71 + ((env 69 <<< UInt64.ofNat 32) - env 69) < env 71
  · simp only [h, decide_true, ↓reduceIte]
  · simp only [h, decide_false, Bool.false_eq_true, ↓reduceIte]

private theorem fn2_blk1_val (k : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (k + 6) 1 st env = (st, fn2Fold (env 37 - env 50) (env 48)) := by
  rw [fn2_b1]
  extract_lets e54 bp0 bp1 bp2 bp3 bp4 bp5 bp6 bp7 bp8 bp9 bp10 bp11 e60 e61 e62 e63 e64 e65 e66 e67 e68 e69 e70 e71
  rw [fn2_blk3_val]
  have h54_48 : e54 48 = env 48 := by dsimp only [e54]; exact envSet_ne _ _ _ _ (by decide)
  have h54_54 : e54 54 = env 37 - env 50 := by dsimp only [e54]; exact envSet_eq _ _ _
  have h69 : e71 69 = env 48 := by
    dsimp only [e71]; rw [envSet_ne _ _ _ _ (by decide)]
    dsimp only [e70]; rw [envSet_ne _ _ _ _ (by decide)]
    dsimp only [e69, bp9]; rw [envSet_eq, h54_48]
  have h71 : e71 71 = env 37 - env 50 := by dsimp only [e71, bp11]; rw [envSet_eq, h54_54]
  rw [h69, h71]

private theorem fn2_blk2_val (k : Nat) (st : State) (env : Nat → UInt64) :
    fn_2_exec (k + 6) 2 st env = (st, fn2Fold (env 37 - env 50 - UInt64.ofNat 4294967295) (env 48)) := by
  rw [fn2_b2]
  extract_lets e56 e57 e58 bp0 bp1 bp2 bp3 bp4 bp5 bp6 bp7 bp8 bp9 bp10 bp11 e60 e61 e62 e63 e64 e65 e66 e67 e68 e69 e70 e71
  rw [fn2_blk3_val]
  have h56_48 : e56 48 = env 48 := by dsimp only [e56]; exact envSet_ne _ _ _ _ (by decide)
  have h56_56 : e56 56 = env 37 - env 50 := by dsimp only [e56]; exact envSet_eq _ _ _
  have h57_48 : e57 48 = env 48 := by dsimp only [e57]; rw [envSet_ne _ _ _ _ (by decide), h56_48]
  have h57_56 : e57 56 = env 37 - env 50 := by dsimp only [e57]; rw [envSet_ne _ _ _ _ (by decide), h56_56]
  have h57_57 : e57 57 = UInt64.ofNat 4294967295 := by dsimp only [e57]; exact envSet_eq _ _ _
  have h58_48 : e58 48 = env 48 := by dsimp only [e58]; rw [envSet_ne _ _ _ _ (by decide), h57_48]
  have h58_58 : e58 58 = env 37 - env 50 - UInt64.ofNat 4294967295 := by dsimp only [e58]; rw [envSet_eq, h57_56, h57_57]
  have h69 : e71 69 = env 48 := by
    dsimp only [e71]; rw [envSet_ne _ _ _ _ (by decide)]
    dsimp only [e70]; rw [envSet_ne _ _ _ _ (by decide)]
    dsimp only [e69, bp9]; rw [envSet_eq, h58_48]
  have h71 : e71 71 = env 37 - env 50 - UInt64.ofNat 4294967295 := by dsimp only [e71, bp11]; rw [envSet_eq, h58_58]
  rw [h69, h71]

section FastFn2B0
attribute [local irreducible] u2b b2u

private theorem fn2_b0_project
    (f : Nat)
    (rest : Nat.below (motive := fun _ => Nat → (Nat → UInt64) → State × UInt64) f)
    (F1 F2 : UInt64 → UInt64 → UInt64 → State × UInt64)
    (Fother : Nat → (Nat → UInt64) → State × UInt64)
    (st : State) (a b : UInt64) :
    fn_2_exec._f st (f + 1)
      ⟨fun blk e => if blk = 1 then F1 (e 37) (e 48) (e 50)
                    else if blk = 2 then F2 (e 37) (e 48) (e 50)
                    else Fother blk e, rest⟩
      0 (envSet (envSet (fun _ => 0) 1 a) 2 b) =
      if u2b (b2u (fn2_lo a b >= fn2_hhi a b))
      then F1 (fn2_lo a b) (fn2_hlo a b) (fn2_hhi a b)
      else F2 (fn2_lo a b) (fn2_hlo a b) (fn2_hhi a b) := rfl

end FastFn2B0

private theorem nat_brecOn_succ_app {α β γ : Type}
    (F : (n : Nat) → Nat.below (motive := fun _ => α → β → γ) n → α → β → γ)
    (n : Nat) (x : α) (y : β) :
    Nat.brecOn (motive := fun _ => α → β → γ) (n + 1) F x y =
      F (n + 1) ⟨Nat.brecOn (motive := fun _ => α → β → γ) n F,
                 (Nat.brecOn.go (motive := fun _ => α → β → γ) n F).2⟩ x y := rfl

private theorem brecOn_step_replace {α β γ : Type}
    (F : (n : Nat) → Nat.below (motive := fun _ => α → β → γ) n → α → β → γ)
    (n : Nat) (x : α) (y : β)
    (g : α → β → γ)
    (hg : Nat.brecOn (motive := fun _ => α → β → γ) n F = g) :
    Nat.brecOn (motive := fun _ => α → β → γ) (n + 1) F x y =
      F (n + 1) ⟨g, (Nat.brecOn.go (motive := fun _ => α → β → γ) n F).2⟩ x y := by
  rw [nat_brecOn_succ_app, hg]

private theorem fn2_exec_as_brecOn (f : Nat) (st : State) (blk : Nat) (env : Nat → UInt64) :
    Nat.brecOn (motive := fun _ => Nat → (Nat → UInt64) → State × UInt64) f (fn_2_exec._f st) blk env =
      fn_2_exec f blk st env := by delta fn_2_exec; rfl

private theorem fn2_as_brecOn (f : Nat) (st : State) (a b : UInt64) :
    fn_2 f st a b =
      Nat.brecOn (motive := fun _ => Nat → (Nat → UInt64) → State × UInt64) f (fn_2_exec._f st)
        0 (envSet (envSet (fun _ => 0) 1 a) 2 b) := by
  delta fn_2 fn_2_exec; rfl

private theorem fn2_if_fold (st : State) (lou hlou hhiu : UInt64) :
    (if u2b (b2u (lou >= hhiu)) then (st, fn2Fold (lou - hhiu) hlou)
     else (st, fn2Fold (lou - hhiu - UInt64.ofNat 4294967295) hlou)) =
    (st, fn2Fold (if hhiu ≤ lou then lou - hhiu else lou - hhiu - UInt64.ofNat 4294967295) hlou) := by
  rw [u2b_b2u]
  by_cases h : hhiu ≤ lou
  · simp only [ge_iff_le, h, decide_true, ↓reduceIte]
  · simp only [ge_iff_le, h, decide_false, Bool.false_eq_true, ↓reduceIte]

private def fn2F1 (st : State) (lou hlou hhiu : UInt64) : State × UInt64 := (st, fn2Fold (lou - hhiu) hlou)
private def fn2F2 (st : State) (lou hlou hhiu : UInt64) : State × UInt64 := (st, fn2Fold (lou - hhiu - UInt64.ofNat 4294967295) hlou)
private def fn2Fo (m : Nat) (st : State) (blk : Nat) (e : Nat → UInt64) : State × UInt64 := fn_2_exec m blk st e

private theorem fn2_eval_succ (m : Nat) (hm : 6 ≤ m) (st : State) (a b : UInt64) :
    fn_2 (m + 1) st a b = (st, fn2Spec a b) := by
  have hg :
      Nat.brecOn (motive := fun _ => Nat → (Nat → UInt64) → State × UInt64) m (fn_2_exec._f st) =
      (fun blk e =>
        if blk = 1 then fn2F1 st (e 37) (e 48) (e 50)
        else if blk = 2 then fn2F2 st (e 37) (e 48) (e 50)
        else fn2Fo m st blk e) := by
    obtain ⟨k, rfl⟩ : ∃ k, m = k + 6 := ⟨m - 6, by omega⟩
    funext blk e
    rw [fn2_exec_as_brecOn (k + 6) st blk e]
    dsimp only [fn2F1, fn2F2, fn2Fo]
    by_cases hb1 : blk = 1
    · subst hb1; simp only [↓reduceIte]; exact fn2_blk1_val k st e
    · by_cases hb2 : blk = 2
      · subst hb2; simp only [hb1, ↓reduceIte]; exact fn2_blk2_val k st e
      · simp only [hb1, hb2, ↓reduceIte]
  have h1 := fn2_as_brecOn (m + 1) st a b
  have h2 := brecOn_step_replace (fn_2_exec._f st) m 0 (envSet (envSet (fun _ => 0) 1 a) 2 b) _ hg
  have h3 := fn2_b0_project m
    (Nat.brecOn.go (motive := fun _ => Nat → (Nat → UInt64) → State × UInt64) m (fn_2_exec._f st)).2
    (fn2F1 st) (fn2F2 st) (fn2Fo m st) st a b
  have h4 := fn2_if_fold st (fn2_lo a b) (fn2_hlo a b) (fn2_hhi a b)
  exact Eq.trans h1 (Eq.trans h2 (Eq.trans h3 h4))

private theorem fn2_eval_eq (fuel : Nat) (hf : 7 ≤ fuel) (st : State) (a b : UInt64) :
    fn_2 fuel st a b = (st, fn2Spec a b) := by
  obtain ⟨m, rfl⟩ : ∃ m, fuel = m + 1 := ⟨fuel - 1, by omega⟩
  exact fn2_eval_succ m (by omega) st a b

-- Theorem 7: Lifted OSC1IR fn_2 (glk_mul) matches exact (a * b) mod p AND Block C RTL mul for ALL a, b < GLK_P.
theorem osc1ir_glk_mul_exact (st : State) (a b : UInt64)
    (ha : a.toNat < GLK_P) (hb : b.toNat < GLK_P) :
    (fn_2 32 st a b).1 = st ∧
    (fn_2 32 st a b).2.toNat = (a.toNat * b.toNat) % GLK_P ∧
    (fn_2 32 st a b).2.toNat = rtlBlockCMul a b := by
  let al := a.toNat % TWO32
  let ah := a.toNat / TWO32
  let bl := b.toNat % TWO32
  let bh := b.toNat / TWO32
  have hal : al < TWO32 := Nat.mod_lt _ (by decide)
  have hbl : bl < TWO32 := Nat.mod_lt _ (by decide)
  have hah : ah < TWO32 := by
    have ha64 : a.toNat < TWO64 := u64_toNat_lt a
    dsimp only [ah, TWO32, TWO64] at ha64 ⊢; omega
  have hbh : bh < TWO32 := by
    have hb64 : b.toNat < TWO64 := u64_toNat_lt b
    dsimp only [bh, TWO32, TWO64] at hb64 ⊢; omega
  have hp0_val : (fn2_p0 a b).toNat = al * bl := by
    dsimp only [fn2_p0]
    rw [UInt64.toNat_mul, u64_and_mask32, u64_and_mask32, ← two32_sq_eq_pow64]
    exact Nat.mod_eq_of_lt (Nat.mul_lt_mul_of_lt_of_lt hal hbl)
  have hp1_val : (fn2_p1 a b).toNat = al * bh := by
    dsimp only [fn2_p1]
    rw [UInt64.toNat_mul, u64_and_mask32, u64_shr32, ← two32_sq_eq_pow64]
    exact Nat.mod_eq_of_lt (Nat.mul_lt_mul_of_lt_of_lt hal hbh)
  have hp2_val : (fn2_p2 a b).toNat = ah * bl := by
    dsimp only [fn2_p2]
    rw [UInt64.toNat_mul, u64_shr32, u64_and_mask32, ← two32_sq_eq_pow64]
    exact Nat.mod_eq_of_lt (Nat.mul_lt_mul_of_lt_of_lt hah hbl)
  have hp3_val : (fn2_p3 a b).toNat = ah * bh := by
    dsimp only [fn2_p3]
    rw [UInt64.toNat_mul, u64_shr32, u64_shr32, ← two32_sq_eq_pow64]
    exact Nat.mod_eq_of_lt (Nat.mul_lt_mul_of_lt_of_lt hah hbh)
  let p0u := fn2_p0 a b
  let p1u := fn2_p1 a b
  let p2u := fn2_p2 a b
  let p3u := fn2_p3 a b
  let midu := fn2_mid a b
  let lou := fn2_lo a b
  let hiu := fn2_hi a b
  let hlou := fn2_hlo a b
  let hhiu := fn2_hhi a b
  have hmid_nat : midu.toNat = (al * bl) / TWO32 + (al * bh) % TWO32 + (ah * bl) % TWO32 := by
    have h1 : (p0u >>> UInt64.ofNat 32).toNat = (al * bl) / TWO32 := by rw [u64_shr32, hp0_val]
    have h2 : (p1u &&& UInt64.ofNat 4294967295).toNat = (al * bh) % TWO32 := by rw [u64_and_mask32, hp1_val]
    have h3 : (p2u &&& UInt64.ofNat 4294967295).toNat = (ah * bl) % TWO32 := by rw [u64_and_mask32, hp2_val]
    have hb1 : (al * bl) / TWO32 < TWO32 :=
      (Nat.div_lt_iff_lt_mul (by decide)).mpr (Nat.mul_lt_mul_of_lt_of_lt hal hbl)
    have hb2 : (al * bh) % TWO32 < TWO32 := Nat.mod_lt _ (by decide)
    have hb3 : (ah * bl) % TWO32 < TWO32 := Nat.mod_lt _ (by decide)
    dsimp only [midu, fn2_mid]
    rw [UInt64.toNat_add, UInt64.toNat_add, h1, h2, h3, ← two64_eq_pow]
    rw [Nat.mod_eq_of_lt (by dsimp only [TWO32, TWO64] at hb1 hb2 ⊢; omega)]
    rw [Nat.mod_eq_of_lt (by dsimp only [TWO32, TWO64] at hb1 hb2 hb3 ⊢; omega)]
  have hlo_nat : lou.toNat = (al * bl) % TWO32 + (midu.toNat % TWO32) * TWO32 := by
    have h1 : (p0u &&& UInt64.ofNat 4294967295) = UInt64.ofNat ((al * bl) % TWO32) := by
      apply UInt64.toBitVec_inj.mp; apply BitVec.eq_of_toNat_eq
      change (p0u &&& UInt64.ofNat 4294967295).toNat = (UInt64.ofNat ((al * bl) % TWO32)).toNat
      rw [u64_and_mask32, hp0_val, u64_ofNat_toNat]
      have hm : (al * bl) % TWO32 < TWO32 := Nat.mod_lt _ (by decide)
      exact (Nat.mod_eq_of_lt (by dsimp only [TWO32, TWO64] at hm ⊢; omega)).symm
    have h2 : ((midu &&& UInt64.ofNat 4294967295) <<< UInt64.ofNat 32) =
              UInt64.ofNat ((midu.toNat % TWO32) * TWO32) := by
      apply UInt64.toBitVec_inj.mp; apply BitVec.eq_of_toNat_eq
      change ((midu &&& UInt64.ofNat 4294967295) <<< UInt64.ofNat 32).toNat =
             (UInt64.ofNat ((midu.toNat % TWO32) * TWO32)).toNat
      rw [u64_shl32, u64_and_mask32, u64_ofNat_toNat]
    dsimp only [lou, fn2_lo]; rw [h1, h2]
    exact u64_or_disjoint32 _ _ (Nat.mod_lt _ (by decide)) (Nat.mod_lt _ (by decide))
  have hprod_raw : a.toNat * b.toNat =
      lou.toNat + TWO64 * (ah * bh + (al * bh) / TWO32 + (ah * bl) / TWO32 + midu.toNat / TWO32) := by
    have ha_s : a.toNat = al + ah * TWO32 := by dsimp only [al, ah, TWO32]; omega
    have hb_s : b.toNat = bl + bh * TWO32 := by dsimp only [bl, bh, TWO32]; omega
    have hm1 : midu.toNat = TWO32 * (midu.toNat / TWO32) + midu.toNat % TWO32 := (Nat.div_add_mod _ _).symm
    have hp0s : al * bl = TWO32 * ((al * bl) / TWO32) + (al * bl) % TWO32 := (Nat.div_add_mod _ _).symm
    have hp1s : al * bh = TWO32 * ((al * bh) / TWO32) + (al * bh) % TWO32 := (Nat.div_add_mod _ _).symm
    have hp2s : ah * bl = TWO32 * ((ah * bl) / TWO32) + (ah * bl) % TWO32 := (Nat.div_add_mod _ _).symm
    have hpow : TWO32 * TWO32 = TWO64 := two32_sq_eq_two64
    have hLHS : a.toNat * b.toNat = al * bl + (al * bh + ah * bl) * TWO32 + (ah * bh) * TWO64 := by
      rw [ha_s, hb_s]
      simp only [Nat.mul_add, Nat.add_mul, Nat.mul_assoc]
      rw [show TWO32 * bl = bl * TWO32 from Nat.mul_comm _ _,
          show TWO32 * (bh * TWO32) = bh * TWO64 by rw [Nat.mul_left_comm, hpow]]
      omega
    have hmid_mul : (midu.toNat % TWO32) * TWO32 + TWO64 * (midu.toNat / TWO32) =
                    ((al * bl) / TWO32 + (al * bh) % TWO32 + (ah * bl) % TWO32) * TWO32 := by
      calc (midu.toNat % TWO32) * TWO32 + TWO64 * (midu.toNat / TWO32)
        _ = (midu.toNat % TWO32) * TWO32 + (TWO32 * (midu.toNat / TWO32)) * TWO32 := by
            rw [Nat.mul_right_comm, hpow]
        _ = (midu.toNat % TWO32 + TWO32 * (midu.toNat / TWO32)) * TWO32 := (Nat.add_mul _ _ _).symm
        _ = midu.toNat * TWO32 := by rw [Nat.add_comm, ← hm1]
        _ = ((al * bl) / TWO32 + (al * bh) % TWO32 + (ah * bl) % TWO32) * TWO32 := by rw [hmid_nat]
    have h2 : TWO32 * ((al * bh) / TWO32) * TWO32 = TWO64 * ((al * bh) / TWO32) := by
      rw [Nat.mul_right_comm, hpow]
    have h3 : TWO32 * ((ah * bl) / TWO32) * TWO32 = TWO64 * ((ah * bl) / TWO32) := by
      rw [Nat.mul_right_comm, hpow]
    have h1' : TWO32 * ((al * bl) / TWO32) = ((al * bl) / TWO32) * TWO32 := Nat.mul_comm _ _
    have h4 : TWO64 * (ah * bh) = (ah * bh) * TWO64 := Nat.mul_comm _ _
    calc a.toNat * b.toNat
      _ = al * bl + (al * bh + ah * bl) * TWO32 + (ah * bh) * TWO64 := hLHS
      _ = (TWO32 * ((al * bl) / TWO32) + (al * bl) % TWO32) +
          ((TWO32 * ((al * bh) / TWO32) + (al * bh) % TWO32) +
           (TWO32 * ((ah * bl) / TWO32) + (ah * bl) % TWO32)) * TWO32 + (ah * bh) * TWO64 := by
          conv => lhs; rw [hp0s, hp1s, hp2s]
      _ = (al * bl) % TWO32 + ((al * bl) / TWO32 + (al * bh) % TWO32 + (ah * bl) % TWO32) * TWO32 +
          TWO64 * (ah * bh + (al * bh) / TWO32 + (ah * bl) / TWO32) := by
          simp only [Nat.mul_add, Nat.add_mul]
          rw [h1', h2, h3, h4]
          omega
      _ = (al * bl) % TWO32 + ((midu.toNat % TWO32) * TWO32 + TWO64 * (midu.toNat / TWO32)) +
          TWO64 * (ah * bh + (al * bh) / TWO32 + (ah * bl) / TWO32) := by
          rw [← hmid_mul]
      _ = ((al * bl) % TWO32 + (midu.toNat % TWO32) * TWO32) +
          TWO64 * (ah * bh + (al * bh) / TWO32 + (ah * bl) / TWO32 + midu.toNat / TWO32) := by
          simp only [Nat.mul_add]
          omega
      _ = lou.toNat + TWO64 * (ah * bh + (al * bh) / TWO32 + (ah * bl) / TWO32 + midu.toNat / TWO32) := by
          rw [← hlo_nat]
  have hhi_sum_lt : ah * bh + (al * bh) / TWO32 + (ah * bl) / TWO32 + midu.toNat / TWO32 < TWO64 := by
    have hprod_lt : a.toNat * b.toNat < TWO64 * TWO64 :=
      Nat.mul_lt_mul_of_lt_of_lt (u64_toNat_lt a) (u64_toNat_lt b)
    have hmul_lt : TWO64 * (ah * bh + (al * bh) / TWO32 + (ah * bl) / TWO32 + midu.toNat / TWO32) < TWO64 * TWO64 := by
      omega
    exact Nat.lt_of_mul_lt_mul_left hmul_lt
  have hhi_nat : hiu.toNat = ah * bh + (al * bh) / TWO32 + (ah * bl) / TWO32 + midu.toNat / TWO32 := by
    have h1 : (p1u >>> UInt64.ofNat 32).toNat = (al * bh) / TWO32 := by rw [u64_shr32, hp1_val]
    have h2 : (p2u >>> UInt64.ofNat 32).toNat = (ah * bl) / TWO32 := by rw [u64_shr32, hp2_val]
    have h3 : (midu >>> UInt64.ofNat 32).toNat = midu.toNat / TWO32 := u64_shr32 midu
    dsimp only [hiu, fn2_hi]
    rw [UInt64.toNat_add, UInt64.toNat_add, UInt64.toNat_add, hp3_val, h1, h2, h3, ← two64_eq_pow]
    rw [Nat.mod_eq_of_lt (by omega : ah * bh + (al * bh) / TWO32 < TWO64)]
    rw [Nat.mod_eq_of_lt (by omega : ah * bh + (al * bh) / TWO32 + (ah * bl) / TWO32 < TWO64)]
    rw [Nat.mod_eq_of_lt hhi_sum_lt]
  have hprod_split : a.toNat * b.toNat = lou.toNat + TWO64 * hiu.toNat := by
    rw [hhi_nat]; exact hprod_raw
  have hlo_eq_mod : lou.toNat = (a.toNat * b.toNat) % TWO64 := by
    rw [hprod_split, Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt (u64_toNat_lt lou)]
  have hhi_eq_div : hiu.toNat = (a.toNat * b.toNat) / TWO64 := by
    rw [hprod_split, Nat.add_mul_div_left _ _ (by decide), Nat.div_eq_of_lt (u64_toNat_lt lou), Nat.zero_add]
  have hhlo_eq : hlou.toNat = ((a.toNat * b.toNat) / TWO64) % TWO32 := by
    dsimp only [hlou, fn2_hlo]; rw [u64_and_mask32, hhi_eq_div]
  have hhhi_eq : hhiu.toNat = ((a.toNat * b.toNat) / TWO64) / TWO32 := by
    dsimp only [hhiu, fn2_hhi]; rw [u64_shr32, hhi_eq_div]
  have ht1_eq : ((hlou <<< UInt64.ofNat 32) - hlou).toNat = hlou.toNat * GLK_EPS := by
    have hlt32 : hlou.toNat < TWO32 := by rw [hhlo_eq]; exact Nat.mod_lt _ (by decide)
    have hshl : (hlou <<< UInt64.ofNat 32).toNat = hlou.toNat * TWO32 := by
      rw [u64_shl32]; exact Nat.mod_eq_of_lt (by dsimp only [TWO32, TWO64] at hlt32 ⊢; omega)
    have hle : hlou ≤ (hlou <<< UInt64.ofNat 32) := by
      change hlou.toNat ≤ (hlou <<< UInt64.ofNat 32).toNat
      rw [hshl]; dsimp only [TWO32] at hlt32 ⊢; omega
    rw [UInt64.toNat_sub_of_le _ _ hle, hshl]
    dsimp only [GLK_EPS, TWO32]; omega
  let t0u := if hhiu ≤ lou then lou - hhiu else lou - hhiu - UInt64.ofNat 4294967295
  have ht0_eq : t0u.toNat = if ((a.toNat * b.toNat) / TWO64) / TWO32 ≤ (a.toNat * b.toNat) % TWO64
                            then (a.toNat * b.toNat) % TWO64 - ((a.toNat * b.toNat) / TWO64) / TWO32
                            else (TWO64 + (a.toNat * b.toNat) % TWO64 - ((a.toNat * b.toNat) / TWO64) / TWO32) - GLK_EPS := by
    dsimp only [t0u]
    by_cases hle : hhiu ≤ lou
    · have hle_nat : ((a.toNat * b.toNat) / TWO64) / TWO32 ≤ (a.toNat * b.toNat) % TWO64 := by
        rw [← hhhi_eq, ← hlo_eq_mod]; exact hle
      simp only [hle, ↓reduceIte, hle_nat]
      rw [UInt64.toNat_sub_of_le _ _ hle, hlo_eq_mod, hhhi_eq]
    · have hlt_nat : ¬(((a.toNat * b.toNat) / TWO64) / TWO32 ≤ (a.toNat * b.toNat) % TWO64) := by
        rw [← hhhi_eq, ← hlo_eq_mod]; exact hle
      simp only [hle, ↓reduceIte, hlt_nat]
      have hlt_u : lou.toNat < hhiu.toNat := Nat.lt_of_not_le hle
      have hhi_lt32 : hhiu.toNat < TWO32 := by
        rw [hhhi_eq]
        have hlt2 : a.toNat * b.toNat < TWO64 * TWO64 :=
          Nat.mul_lt_mul_of_lt_of_lt (by dsimp [GLK_P, TWO64] at ha ⊢; omega) (by dsimp [GLK_P, TWO64] at hb ⊢; omega)
        have hdiv64 : (a.toNat * b.toNat) / TWO64 < TWO64 := (Nat.div_lt_iff_lt_mul (by decide)).mpr hlt2
        dsimp only [TWO32, TWO64] at hdiv64 ⊢; omega
      have hd : (lou - hhiu).toNat = TWO64 + lou.toNat - hhiu.toNat := by
        rw [UInt64.toNat_sub, ← two64_eq_pow]; dsimp only [TWO32, TWO64] at hlt_u hhi_lt32 ⊢; omega
      have hge_eps : UInt64.ofNat 4294967295 ≤ (lou - hhiu) := by
        change (UInt64.ofNat 4294967295).toNat ≤ (lou - hhiu).toNat
        rw [hd, u64_eps_toNat]; dsimp only [GLK_EPS, TWO32, TWO64] at hlt_u hhi_lt32 ⊢; omega
      rw [UInt64.toNat_sub_of_le _ _ hge_eps, hd, u64_eps_toNat, hlo_eq_mod, hhhi_eq]
  let t1u := (hlou <<< UInt64.ofNat 32) - hlou
  let su := t0u + t1u
  let fu := if su < t0u then su + UInt64.ofNat 4294967295 else su
  let ru := fn2Canon fu
  have hfn2_eq : fn_2 32 st a b = (st, ru) := fn2_eval_eq 32 (by omega) st a b
  have hru_rtl : ru.toNat = rtlBlockCMul a b := by
    dsimp only [rtlBlockCMul]
    rw [rtl_mul16x16_exact_decomp a b]
    have ht1_nat : t1u.toNat = ((a.toNat * b.toNat) / TWO64) % TWO32 * GLK_EPS := by
      rw [ht1_eq, hhlo_eq]
    have ht0_lt : t0u.toNat < TWO64 := u64_toNat_lt t0u
    have ht1_lt : t1u.toNat < GLK_P := by
      rw [ht1_nat]
      have h1 : ((a.toNat * b.toNat) / TWO64) % TWO32 < TWO32 := Nat.mod_lt _ (by decide)
      have h2 : (TWO32 - 1) * GLK_EPS < GLK_P := by decide
      have h3 : ((a.toNat * b.toNat) / TWO64) % TWO32 * GLK_EPS ≤ (TWO32 - 1) * GLK_EPS :=
        Nat.mul_le_mul_right GLK_EPS (by omega)
      omega
    have hsu_nat : su.toNat = (t0u.toNat + t1u.toNat) % TWO64 := UInt64.toNat_add t0u t1u
    have hlt_iff : (su < t0u) ↔ TWO64 ≤ t0u.toNat + t1u.toNat := by
      change su.toNat < t0u.toNat ↔ _
      rw [hsu_nat]; dsimp only [GLK_P, TWO64] at ht0_lt ht1_lt ⊢; omega
    have hfu_nat : fu.toNat = if TWO64 ≤ t0u.toNat + t1u.toNat then (t0u.toNat + t1u.toNat - TWO64) + GLK_EPS else t0u.toNat + t1u.toNat := by
      dsimp only [fu]
      by_cases hov : su < t0u
      · have hge := hlt_iff.mp hov
        have hs1 : su.toNat = t0u.toNat + t1u.toNat - TWO64 := by
          rw [hsu_nat]; dsimp only [GLK_P, TWO64] at ht0_lt ht1_lt hge ⊢; omega
        simp only [hov, ↓reduceIte, hge]
        rw [UInt64.toNat_add, hs1, u64_eps_toNat, ← two64_eq_pow]
        dsimp only [GLK_P, GLK_EPS, TWO64] at ht0_lt ht1_lt hge ⊢; omega
      · have hno : ¬(TWO64 ≤ t0u.toNat + t1u.toNat) := fun h => hov (hlt_iff.mpr h)
        simp only [hov, ↓reduceIte, hno]
        rw [hsu_nat]; exact Nat.mod_eq_of_lt (Nat.lt_of_not_le hno)
    have hru_nat : ru.toNat = rtlReduceCanon fu.toNat := by
      dsimp only [ru, fn2Canon, rtlReduceCanon]
      by_cases hgep : UInt64.ofNat 18446744069414584321 ≤ fu
      · have hgep_nat : GLK_P ≤ fu.toNat := by
          have h1 : (UInt64.ofNat 18446744069414584321).toNat ≤ fu.toNat := hgep
          rw [u64_p_toNat] at h1; exact h1
        simp only [hgep, ↓reduceIte, hgep_nat]
        rw [UInt64.toNat_sub_of_le _ _ hgep, u64_p_toNat]
      · have hltp_nat : ¬(GLK_P ≤ fu.toNat) := by
          intro hle; apply hgep
          change (UInt64.ofNat 18446744069414584321).toNat ≤ fu.toNat
          rw [u64_p_toNat]; exact hle
        simp only [hgep, ↓reduceIte, hltp_nat]
    rw [hru_nat, hfu_nat, ht0_eq, ht1_nat]
  rw [hfn2_eq]
  refine ⟨rfl, ?_, hru_rtl⟩
  rw [hru_rtl, (rtl_block_c_solinas_exact a b ha hb).2.2]

private theorem fn3_b1 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_3_exec (f + 1) 1 st env =
      let (st, cr) := fn_0 f st (env 2) (env 3)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 9 cr
      (st, env 9) := rfl

private theorem fn3_b4 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_3_exec (f + 1) 4 st env =
      let (st, cr) := fn_1 f st (env 13) (env 14)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 20 cr
      (st, env 20) := rfl

private theorem fn3_b6 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_3_exec (f + 1) 6 st env =
      let (st, cr) := fn_2 f st (env 24) (env 25)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 28 cr
      (st, env 28) := rfl

private theorem fn3_b5 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_3_exec (f + 1) 5 st env =
      let bp_0 := (env 12)
      let bp_1 := (env 13)
      let bp_2 := (env 14)
      let bp_3 := (env 15)
      let env := envSet env 23 bp_0
      let env := envSet env 24 bp_1
      let env := envSet env 25 bp_2
      let env := envSet env 26 bp_3
      fn_3_exec f 6 st env := rfl

private theorem fn3_b3 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_3_exec (f + 1) 3 st env =
      let env := envSet env 16 (UInt64.ofNat 1)
      let env := envSet env 17 (b2u ((env 12) == (env 16)))
      if u2b (env 17) then fn_3_exec f 4 st env else fn_3_exec f 5 st env := rfl

private theorem fn3_b2 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_3_exec (f + 1) 2 st env =
      let bp_0 := (env 1)
      let bp_1 := (env 2)
      let bp_2 := (env 3)
      let bp_3 := (env 4)
      let env := envSet env 12 bp_0
      let env := envSet env 13 bp_1
      let env := envSet env 14 bp_2
      let env := envSet env 15 bp_3
      fn_3_exec f 3 st env := rfl

private theorem fn3_b0 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_3_exec (f + 1) 0 st env =
      let env := envSet env 4 (UInt64.ofNat 0)
      let env := envSet env 5 (UInt64.ofNat 0)
      let env := envSet env 6 (b2u ((env 1) == (env 5)))
      if u2b (env 6) then fn_3_exec f 1 st env else fn_3_exec f 2 st env := rfl

private theorem fn3_eval_eq (fuel : Nat) (hf : 20 ≤ fuel) (st : State) (hst : st.trapped = 0)
    (op a b : UInt64) :
    fn_3 fuel st op a b =
      if op = 0 then fn_0 16 st a b
      else if op = 1 then fn_1 16 st a b
      else fn_2 32 st a b := by
  obtain ⟨k, rfl⟩ : ∃ k, fuel = k + 20 := ⟨fuel - 20, by omega⟩
  have htrap : (st.trapped != 0) = false := by simp [hst]
  have hb1 : ∀ env0 : Nat → UInt64,
      fn_3_exec (k + 19) 1 st env0 = fn_0 16 st (env0 2) (env0 3) := by
    intro env0
    rw [fn3_b1]; dsimp only
    rw [fn0_eval_eq (k + 18) (by omega), fn0_eval_eq 16 (by omega)]
    dsimp only; rw [htrap]; simp [envSet]
  have hb4 : ∀ env0 : Nat → UInt64,
      fn_3_exec (k + 17) 4 st env0 = fn_1 16 st (env0 13) (env0 14) := by
    intro env0
    rw [fn3_b4]; dsimp only
    rw [fn1_eval_eq (k + 16) (by omega), fn1_eval_eq 16 (by omega)]
    by_cases hle : env0 14 ≤ env0 13
    · simp only [hle, ↓reduceIte, htrap, Bool.false_eq_true, envSet]
    · simp only [hle, ↓reduceIte, htrap, Bool.false_eq_true, envSet]
  have hb6 : ∀ env0 : Nat → UInt64,
      fn_3_exec (k + 16) 6 st env0 = fn_2 32 st (env0 24) (env0 25) := by
    intro env0
    rw [fn3_b6]; dsimp only
    rw [fn2_eval_eq (k + 15) (by omega), fn2_eval_eq 32 (by omega)]
    dsimp only; rw [htrap]; simp [envSet]
  have hb5 : ∀ env0 : Nat → UInt64,
      fn_3_exec (k + 17) 5 st env0 = fn_2 32 st (env0 13) (env0 14) := by
    intro env0
    rw [fn3_b5]; dsimp only; rw [hb6]; simp [envSet]
  have hb3 : ∀ env0 : Nat → UInt64,
      fn_3_exec (k + 18) 3 st env0 =
        if env0 12 = 1 then fn_1 16 st (env0 13) (env0 14)
        else fn_2 32 st (env0 13) (env0 14) := by
    intro env0
    rw [fn3_b3]; dsimp only
    rw [hb4, hb5]
    simp only [envSet, u2b_b2u, Nat.reduceEqDiff, ↓reduceIte]
    by_cases h1 : env0 12 = 1
    · have h1eq : (env0 12 == UInt64.ofNat 1) = true := by rw [h1]; decide
      rw [h1eq]; simp only [h1, ↓reduceIte]
    · have h1ne : (env0 12 == UInt64.ofNat 1) = false := by
        cases hc : (env0 12 == UInt64.ofNat 1)
        · rfl
        · exfalso; exact h1 (beq_iff_eq.mp hc)
      simp only [h1, h1ne, Bool.false_eq_true, ↓reduceIte]
  have hb2 : ∀ env0 : Nat → UInt64,
      fn_3_exec (k + 19) 2 st env0 =
        if env0 1 = 1 then fn_1 16 st (env0 2) (env0 3)
        else fn_2 32 st (env0 2) (env0 3) := by
    intro env0
    rw [fn3_b2]; dsimp only; rw [hb3]; simp [envSet]
  unfold fn_3; dsimp only
  rw [fn3_b0]; dsimp only
  rw [hb1, hb2]
  simp only [envSet, u2b_b2u, Nat.reduceEqDiff, ↓reduceIte]
  by_cases h0 : op = 0
  · have h0eq : (op == UInt64.ofNat 0) = true := by rw [h0]; decide
    rw [h0eq]; simp only [h0, ↓reduceIte]
  · have h0ne : (op == UInt64.ofNat 0) = false := by
      cases hc : (op == UInt64.ofNat 0)
      · rfl
      · exfalso; exact h0 (beq_iff_eq.mp hc)
    simp only [h0, h0ne, Bool.false_eq_true, ↓reduceIte]

-- Theorem 8: Lifted OSC1IR fn_3 (glk_alu) matches Block C RTL stage 21 bit-for-bit across all ops (add, sub, mul).
theorem osc1ir_glk_alu_matches_rtl_exact (st : State) (hst : st.trapped = 0) (op a b : UInt64)
    (ha : a.toNat < GLK_P) (hb : b.toNat < GLK_P) :
    (fn_3 40 st op a b).1 = st ∧
    (fn_3 40 st op a b).2.toNat = rtlBlockCStage21 op a b := by
  rw [fn3_eval_eq 40 (by omega) st hst op a b]
  dsimp only [rtlBlockCStage21]
  by_cases h0 : op = 0
  · simp only [h0, ↓reduceIte]
    have h := osc1ir_glk_add_exact st a b ha hb
    exact ⟨h.1, h.2.2⟩
  · simp only [h0, ↓reduceIte]
    by_cases h1 : op = 1
    · simp only [h1, ↓reduceIte]
      have h := osc1ir_glk_sub_exact st a b ha hb
      exact ⟨h.1, h.2.2⟩
    · simp only [h1, ↓reduceIte]
      have h := osc1ir_glk_mul_exact st a b ha hb
      exact ⟨h.1, h.2.2⟩

-- Theorem 9: Fixed-latency 21-cycle stream equivalence for Block C (throughput 1 op/cycle).
structure BlockCInput where
  valid : Bool
  op    : UInt64
  a     : UInt64
  b     : UInt64

def BLOCK_C_LATENCY : Nat := 21

def evalBlockCStream (inp : Nat -> BlockCInput) (cycle : Nat) : Bool × Nat :=
  if cycle < BLOCK_C_LATENCY then (false, 0)
  else
    let x := inp (cycle - BLOCK_C_LATENCY)
    (x.valid, rtlBlockCStage21 x.op x.a x.b)

theorem block_c_fixed_latency_21_stream_equiv (st : State) (hst : st.trapped = 0)
    (inp : Nat -> BlockCInput)
    (hcanon : ∀ t, (inp t).a.toNat < GLK_P ∧ (inp t).b.toNat < GLK_P) (t : Nat) :
    (evalBlockCStream inp (t + BLOCK_C_LATENCY)).1 = (inp t).valid ∧
    (evalBlockCStream inp (t + BLOCK_C_LATENCY)).2 =
      (fn_3 40 st (inp t).op (inp t).a (inp t).b).2.toNat := by
  have hge : ¬(t + BLOCK_C_LATENCY < BLOCK_C_LATENCY) := by dsimp [BLOCK_C_LATENCY]; omega
  have hsub : t + BLOCK_C_LATENCY - BLOCK_C_LATENCY = t := Nat.add_sub_cancel t BLOCK_C_LATENCY
  unfold evalBlockCStream
  simp only [hge, ↓reduceIte, hsub]
  refine ⟨trivial, ?_⟩
  exact ((osc1ir_glk_alu_matches_rtl_exact st hst (inp t).op (inp t).a (inp t).b (hcanon t).1 (hcanon t).2).2).symm

-- Theorem 10a: Concrete 4-stage clocked RTL pipeline equivalence for Block A (rtl/om_block_a_aegis.v).
-- Models the exact 4 registered stages (S1..S4) of the 6-invariant (INV-1,2,3,4,8,9) < 4 GiB Aegis template
-- and proves cycle-exact equivalence at t + 4 against the flat 64-bit specification.
def BA_EXPECTED_CAP : Nat := 0x4f4d415030314341
def BA_BAR0_SZ      : Nat := 16777216
def BA_DMA_MIN      : Nat := 0x10000000
def BA_DMA_MAX      : Nat := 0x90000000
def BA_RMR_LO       : Nat := 0x50000000
def BA_RMR_HI       : Nat := 0x51000000
def BA_MAX_REGS     : Nat := 64
def BA_MAX_SMEM     : Nat := 233472
def BA_MIN_SMEM     : Nat := 1024

structure BlockAInput where
  valid     : Bool
  capToken  : UInt64
  mmioOff   : UInt32
  dmaIova   : UInt64
  dmaLen    : UInt32
  nRegs     : UInt32
  smemBytes : UInt32
  usesSmem  : Bool
  cmd       : UInt8

structure BlockAS1 where
  v      : Bool := false
  capLo  : Bool := false
  capHi  : Bool := false
  mmio   : Bool := false
  ceil   : Bool := false
  smem0  : Bool := false
  lenOk  : Bool := false
  dmaLo  : Nat := 0
  dmaHi  : Nat := 0
  endLo  : Nat := 0
  endC   : Nat := 0
  cmd    : UInt8 := 0

structure BlockAS2 where
  v         : Bool := false
  inv1      : Bool := false
  inv2      : Bool := false
  inv8      : Bool := false
  inv9      : Bool := false
  lenOk     : Bool := false
  dmaLoOk   : Bool := false
  rmrLoOvlp : Bool := false
  dmaHiZ    : Bool := false
  endHi     : Nat := 0
  cmd       : UInt8 := 0

structure BlockAS3 where
  v    : Bool := false
  inv1 : Bool := false
  inv2 : Bool := false
  inv3 : Bool := false
  inv4 : Bool := false
  inv8 : Bool := false
  inv9 : Bool := false
  cmd  : UInt8 := 0

structure BlockAOut where
  validOut  : Bool := false
  mmioGrant : Bool := false
  safeCmd   : UInt8 := 0
  faultCode : Nat := 0
deriving DecidableEq

structure BlockAPipeState where
  s1  : BlockAS1 := {}
  s2  : BlockAS2 := {}
  s3  : BlockAS3 := {}
  out : BlockAOut := {}

def blockAS1Eval (x : BlockAInput) : BlockAS1 :=
  let dmaLo := x.dmaIova.toNat % TWO32
  let dmaHi := x.dmaIova.toNat / TWO32
  let endLoSum := dmaLo + x.dmaLen.toNat
  { v := x.valid
    capLo := (x.capToken.toNat % TWO32 == BA_EXPECTED_CAP % TWO32)
    capHi := (x.capToken.toNat / TWO32 == BA_EXPECTED_CAP / TWO32)
    mmio := (x.mmioOff.toNat < BA_BAR0_SZ) && (x.mmioOff.toNat % 4 == 0)
    ceil := (x.nRegs.toNat ≤ BA_MAX_REGS) && (x.smemBytes.toNat ≤ BA_MAX_SMEM)
    smem0 := (!x.usesSmem) || (BA_MIN_SMEM ≤ x.smemBytes.toNat)
    lenOk := (0 < x.dmaLen.toNat) && (x.dmaLen.toNat ≤ 16777216)
    dmaLo := dmaLo
    dmaHi := dmaHi
    endLo := endLoSum % TWO32
    endC := endLoSum / TWO32
    cmd := x.cmd }

def blockAS2Eval (s1 : BlockAS1) : BlockAS2 :=
  { v := s1.v
    inv1 := s1.capLo && s1.capHi
    inv2 := s1.mmio
    inv8 := s1.ceil
    inv9 := s1.smem0
    lenOk := s1.lenOk
    dmaHiZ := (s1.dmaHi == 0)
    endHi := s1.dmaHi + s1.endC
    dmaLoOk := (BA_DMA_MIN ≤ s1.dmaLo) && (s1.dmaLo < BA_DMA_MAX) && (s1.endLo ≤ BA_DMA_MAX)
    rmrLoOvlp := (s1.dmaLo < BA_RMR_HI) && (BA_RMR_LO < s1.endLo)
    cmd := s1.cmd }

def blockAS3Eval (s2 : BlockAS2) : BlockAS3 :=
  let hiZ := s2.dmaHiZ && (s2.endHi == 0)
  { v := s2.v
    inv1 := s2.inv1
    inv2 := s2.inv2
    inv3 := s2.lenOk && hiZ && s2.dmaLoOk
    inv4 := !(hiZ && s2.rmrLoOvlp)
    inv8 := s2.inv8
    inv9 := s2.inv9
    cmd := s2.cmd }

def blockAS4Eval (s3 : BlockAS3) : BlockAOut :=
  if s3.v && s3.inv1 && s3.inv2 && s3.inv3 && s3.inv4 && s3.inv8 && s3.inv9 then
    { validOut := true, mmioGrant := true, safeCmd := s3.cmd, faultCode := 0 }
  else
    let fc :=
      if !s3.v then 0
      else if !s3.inv1 then 21
      else if !s3.inv2 then 22
      else if !s3.inv3 then 23
      else if !s3.inv4 then 24
      else if !s3.inv8 then 28
      else 29
    { validOut := s3.v, mmioGrant := false, safeCmd := 0, faultCode := fc }

def blockAPipeStep (ps : BlockAPipeState) (x : BlockAInput) : BlockAPipeState :=
  { s1 := blockAS1Eval x
    s2 := blockAS2Eval ps.s1
    s3 := blockAS3Eval ps.s2
    out := blockAS4Eval ps.s3 }

def runBlockAPipe (inp : Nat → BlockAInput) : Nat → BlockAPipeState
  | 0 => {}
  | n + 1 => blockAPipeStep (runBlockAPipe inp n) (inp n)

-- Flat 64-bit behavioral specification of Block A (6-invariant < 4 GiB Aegis check template).
def blockASpec (x : BlockAInput) : BlockAOut :=
  let inv1 := (x.capToken.toNat == BA_EXPECTED_CAP)
  let inv2 := (x.mmioOff.toNat < BA_BAR0_SZ) && (x.mmioOff.toNat % 4 == 0)
  let hiZ := (x.dmaIova.toNat < TWO32) && (x.dmaIova.toNat + x.dmaLen.toNat < TWO32)
  let inv3 := (0 < x.dmaLen.toNat) && (x.dmaLen.toNat ≤ 16777216) && hiZ &&
              (BA_DMA_MIN ≤ x.dmaIova.toNat) && (x.dmaIova.toNat < BA_DMA_MAX) &&
              (x.dmaIova.toNat + x.dmaLen.toNat ≤ BA_DMA_MAX)
  let inv4 := !(hiZ && (x.dmaIova.toNat < BA_RMR_HI) && (BA_RMR_LO < x.dmaIova.toNat + x.dmaLen.toNat))
  let inv8 := (x.nRegs.toNat ≤ BA_MAX_REGS) && (x.smemBytes.toNat ≤ BA_MAX_SMEM)
  let inv9 := (!x.usesSmem) || (BA_MIN_SMEM ≤ x.smemBytes.toNat)
  if x.valid && inv1 && inv2 && inv3 && inv4 && inv8 && inv9 then
    { validOut := true, mmioGrant := true, safeCmd := x.cmd, faultCode := 0 }
  else
    let fc :=
      if !x.valid then 0
      else if !inv1 then 21
      else if !inv2 then 22
      else if !inv3 then 23
      else if !inv4 then 24
      else if !inv8 then 28
      else 29
    { validOut := x.valid, mmioGrant := false, safeCmd := 0, faultCode := fc }

private theorem cap_split32_eq (c : UInt64) :
    ((c.toNat % TWO32 == BA_EXPECTED_CAP % TWO32) &&
     (c.toNat / TWO32 == BA_EXPECTED_CAP / TWO32)) =
    (c.toNat == BA_EXPECTED_CAP) := by
  have hdiv : c.toNat = TWO32 * (c.toNat / TWO32) + c.toNat % TWO32 := (Nat.div_add_mod _ _).symm
  have hdivE : BA_EXPECTED_CAP = TWO32 * (BA_EXPECTED_CAP / TWO32) + BA_EXPECTED_CAP % TWO32 := (Nat.div_add_mod _ _).symm
  by_cases h : c.toNat = BA_EXPECTED_CAP
  · rw [h]; simp
  · have hne : (c.toNat == BA_EXPECTED_CAP) = false := beq_false_of_ne h
    rw [hne]
    by_cases h1 : c.toNat % TWO32 = BA_EXPECTED_CAP % TWO32
    · by_cases h2 : c.toNat / TWO32 = BA_EXPECTED_CAP / TWO32
      · exfalso; apply h; rw [hdiv, hdivE, h1, h2]
      · simp [beq_false_of_ne h2]
    · simp [beq_false_of_ne h1]

private theorem hiZ_split32_eq (iova : UInt64) (dlen : UInt32) :
    (((iova.toNat / TWO32 == 0) && ((iova.toNat / TWO32 + (iova.toNat % TWO32 + dlen.toNat) / TWO32) == 0))) =
    ((decide (iova.toNat < TWO32)) && (decide (iova.toNat + dlen.toNat < TWO32))) := by
  have h1 : (iova.toNat / TWO32 == 0) = decide (iova.toNat < TWO32) := by
    by_cases hlt : iova.toNat < TWO32
    · have h0 : iova.toNat / TWO32 = 0 := Nat.div_eq_of_lt hlt
      simp [hlt, h0]
    · have hne : iova.toNat / TWO32 ≠ 0 := by
        dsimp [TWO32] at hlt ⊢; omega
      simp [hlt, beq_false_of_ne hne]
  rw [h1]
  by_cases hlt : iova.toNat < TWO32
  · have h0 : iova.toNat / TWO32 = 0 := Nat.div_eq_of_lt hlt
    have hmod : iova.toNat % TWO32 = iova.toNat := Nat.mod_eq_of_lt hlt
    rw [h0, hmod, Nat.zero_add]
    simp only [hlt, decide_true, Bool.true_and]
    by_cases hsum : iova.toNat + dlen.toNat < TWO32
    · have hs0 : (iova.toNat + dlen.toNat) / TWO32 = 0 := Nat.div_eq_of_lt hsum
      simp [hsum, hs0]
    · have hsne : (iova.toNat + dlen.toNat) / TWO32 ≠ 0 := by
        dsimp [TWO32] at hsum ⊢; omega
      simp [hsum, beq_false_of_ne hsne]
  · simp [hlt]

theorem block_a_fixed_latency_4_equiv (inp : Nat → BlockAInput) (t : Nat) :
    (runBlockAPipe inp (t + 4)).out = blockASpec (inp t) := by
  simp only [runBlockAPipe, blockAPipeStep, blockAS4Eval, blockAS3Eval, blockAS2Eval, blockAS1Eval, blockASpec]
  have hcap := cap_split32_eq (inp t).capToken
  have hhiZ := hiZ_split32_eq (inp t).dmaIova (inp t).dmaLen
  rw [hcap, hhiZ]
  by_cases hlt : (inp t).dmaIova.toNat < TWO32
  · by_cases hsum : (inp t).dmaIova.toNat + (inp t).dmaLen.toNat < TWO32
    · have hmod1 : (inp t).dmaIova.toNat % TWO32 = (inp t).dmaIova.toNat := Nat.mod_eq_of_lt hlt
      have hmod2 : ((inp t).dmaIova.toNat + (inp t).dmaLen.toNat) % TWO32 =
                   (inp t).dmaIova.toNat + (inp t).dmaLen.toNat := Nat.mod_eq_of_lt hsum
      simp only [hlt, hsum, decide_true, Bool.true_and, Bool.and_true, Bool.and_assoc, hmod1, hmod2]
    · simp only [hlt, hsum, decide_true, decide_false, Bool.and_false, Bool.false_and]
  · simp only [hlt, decide_false, Bool.and_false, Bool.false_and]

-- Theorem 10b: Concrete 4-stage clocked RTL pipeline equivalence for Block B (rtl/om_block_b_exit_pool.v).
structure BlockBInput where
  valid   : Bool
  rttUs   : UInt32
  utilBps : UInt32
  lossBps : UInt32
  capTier : Nat
  maxCost : UInt32
  maxLoss : UInt32

structure BlockBS1 where
  v       : Bool := false
  lossOk  : Bool := false
  rtt     : UInt32 := 0
  util4   : UInt32 := 0
  loss16  : UInt32 := 0
  pen     : UInt32 := 0
  maxCost : UInt32 := 0

structure BlockBS2 where
  v       : Bool := false
  lossOk  : Bool := false
  sumA    : UInt32 := 0
  sumB    : UInt32 := 0
  maxCost : UInt32 := 0

structure BlockBS3 where
  v       : Bool := false
  lossOk  : Bool := false
  cost    : UInt32 := 0
  maxCost : UInt32 := 0

structure BlockBOut where
  validOut : Bool := false
  cost     : UInt32 := 0
  admit    : Bool := false
deriving DecidableEq

structure BlockBPipeState where
  s1  : BlockBS1 := {}
  s2  : BlockBS2 := {}
  s3  : BlockBS3 := {}
  out : BlockBOut := {}

def blockBTierPen (tier : Nat) : UInt32 :=
  if tier % 4 == 0 then 10000 else if tier % 4 == 1 then 500 else 0

def blockBS1Eval (x : BlockBInput) : BlockBS1 :=
  { v := x.valid
    lossOk := decide (x.lossBps ≤ x.maxLoss)
    rtt := x.rttUs
    util4 := x.utilBps <<< 2
    loss16 := x.lossBps <<< 4
    pen := blockBTierPen x.capTier
    maxCost := x.maxCost }

def blockBS2Eval (s1 : BlockBS1) : BlockBS2 :=
  { v := s1.v
    lossOk := s1.lossOk
    sumA := s1.rtt + s1.util4
    sumB := s1.loss16 + s1.pen
    maxCost := s1.maxCost }

def blockBS3Eval (s2 : BlockBS2) : BlockBS3 :=
  { v := s2.v
    lossOk := s2.lossOk
    cost := s2.sumA + s2.sumB
    maxCost := s2.maxCost }

def blockBS4Eval (s3 : BlockBS3) : BlockBOut :=
  { validOut := s3.v
    cost := s3.cost
    admit := s3.v && s3.lossOk && decide (s3.cost ≤ s3.maxCost) }

def blockBPipeStep (ps : BlockBPipeState) (x : BlockBInput) : BlockBPipeState :=
  { s1 := blockBS1Eval x
    s2 := blockBS2Eval ps.s1
    s3 := blockBS3Eval ps.s2
    out := blockBS4Eval ps.s3 }

def runBlockBPipe (inp : Nat → BlockBInput) : Nat → BlockBPipeState
  | 0 => {}
  | n + 1 => blockBPipeStep (runBlockBPipe inp n) (inp n)

def blockBSpec (x : BlockBInput) : BlockBOut :=
  let cost := x.rttUs + (x.utilBps <<< 2) + (x.lossBps <<< 4) + blockBTierPen x.capTier
  { validOut := x.valid
    cost := cost
    admit := x.valid && decide (x.lossBps ≤ x.maxLoss) && decide (cost ≤ x.maxCost) }

private theorem u32_add_assoc (a b c : UInt32) : (a + b) + c = a + (b + c) := by
  apply UInt32.toBitVec_inj.mp; apply BitVec.eq_of_toNat_eq
  change ((a + b) + c).toNat = (a + (b + c)).toNat
  simp only [UInt32.toNat_add, Nat.add_mod_mod, Nat.mod_add_mod, Nat.add_assoc]

theorem block_b_fixed_latency_4_equiv (inp : Nat → BlockBInput) (t : Nat) :
    (runBlockBPipe inp (t + 4)).out = blockBSpec (inp t) := by
  have hassoc :
      ((inp t).rttUs + ((inp t).utilBps <<< 2)) + (((inp t).lossBps <<< 4) + blockBTierPen (inp t).capTier) =
      (((inp t).rttUs + ((inp t).utilBps <<< 2)) + ((inp t).lossBps <<< 4)) + blockBTierPen (inp t).capTier :=
    (u32_add_assoc _ _ _).symm
  simp only [runBlockBPipe, blockBPipeStep, blockBS4Eval, blockBS3Eval, blockBS2Eval, blockBS1Eval, blockBSpec, hassoc]

-- Theorem 11: All three Goldilocks ALU self-test vectors in main evaluate to exact F_p results.
theorem osc1ir_main_vectors_exact (st : State) (hst : st.trapped = 0) :
    fn_3 63 st (UInt64.ofNat 0) (UInt64.ofNat 18446744069414584320) (UInt64.ofNat 5) = (st, UInt64.ofNat 4) ∧
    fn_3 61 st (UInt64.ofNat 1) (UInt64.ofNat 3) (UInt64.ofNat 10) = (st, UInt64.ofNat 18446744069414584314) ∧
    fn_3 58 st (UInt64.ofNat 2) (UInt64.ofNat 18446744069414584320) (UInt64.ofNat 18446744069414584320) = (st, UInt64.ofNat 1) := by
  refine ⟨?_, ?_, ?_⟩
  · rw [fn3_eval_eq 63 (by omega) st hst]
    have h0 : UInt64.ofNat 0 = 0 := rfl
    simp only [h0, ↓reduceIte]
    have ha : (UInt64.ofNat 18446744069414584320).toNat < GLK_P := by decide
    have hb : (UInt64.ofNat 5).toNat < GLK_P := by decide
    have hadd := osc1ir_glk_add_exact st (UInt64.ofNat 18446744069414584320) (UInt64.ofNat 5) ha hb
    apply Prod.ext hadd.1
    apply UInt64.toBitVec_inj.mp; apply BitVec.eq_of_toNat_eq
    change (fn_0 16 st (UInt64.ofNat 18446744069414584320) (UInt64.ofNat 5)).2.toNat = (UInt64.ofNat 4).toNat
    rw [hadd.2.1]; decide
  · rw [fn3_eval_eq 61 (by omega) st hst]
    have h1 : UInt64.ofNat 1 = 1 := rfl
    simp only [h1, show (1 : UInt64) ≠ 0 by decide, ↓reduceIte]
    have ha : (UInt64.ofNat 3).toNat < GLK_P := by decide
    have hb : (UInt64.ofNat 10).toNat < GLK_P := by decide
    have hsub := osc1ir_glk_sub_exact st (UInt64.ofNat 3) (UInt64.ofNat 10) ha hb
    apply Prod.ext hsub.1
    apply UInt64.toBitVec_inj.mp; apply BitVec.eq_of_toNat_eq
    change (fn_1 16 st (UInt64.ofNat 3) (UInt64.ofNat 10)).2.toNat = (UInt64.ofNat 18446744069414584314).toNat
    rw [hsub.2.1]; decide
  · rw [fn3_eval_eq 58 (by omega) st hst]
    have h0 : UInt64.ofNat 2 ≠ 0 := by decide
    have h1 : UInt64.ofNat 2 ≠ 1 := by decide
    simp only [h0, h1, ↓reduceIte]
    have ha : (UInt64.ofNat 18446744069414584320).toNat < GLK_P := by decide
    have hmul := osc1ir_glk_mul_exact st (UInt64.ofNat 18446744069414584320) (UInt64.ofNat 18446744069414584320) ha ha
    apply Prod.ext hmul.1
    apply UInt64.toBitVec_inj.mp; apply BitVec.eq_of_toNat_eq
    change (fn_2 32 st (UInt64.ofNat 18446744069414584320) (UInt64.ofNat 18446744069414584320)).2.toNat = (UInt64.ofNat 1).toNat
    rw [hmul.2.1]; decide

private theorem fn4_b4 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_4_exec (f + 1) 4 st env =
      let env := envSet env 21 (UInt64.ofNat 2)
      (st, (env 21)) := rfl

private theorem fn4_b3 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_4_exec (f + 1) 3 st env =
      let env := envSet env 13 (UInt64.ofNat 1)
      let env := envSet env 14 (UInt64.ofNat 3)
      let env := envSet env 15 (UInt64.ofNat 10)
      let (st, cr) := fn_3 f st (env 13) (env 14) (env 15)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 17 cr
      let env := envSet env 18 (UInt64.ofNat 18446744069414584315)
      let env := envSet env 19 (b2u ((env 17) != (env 18)))
      if u2b (env 19) then fn_4_exec f 4 st env else fn_4_exec f 5 st env := rfl

private theorem fn4_b2 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_4_exec (f + 1) 2 st env =
      let bp_0 := (env 5)
      let env := envSet env 12 bp_0
      fn_4_exec f 3 st env := rfl

private theorem fn4_b0 (f : Nat) (st : State) (env : Nat → UInt64) :
    fn_4_exec (f + 1) 0 st env =
      let env := envSet env 1 (UInt64.ofNat 0)
      let env := envSet env 2 (UInt64.ofNat 18446744069414584320)
      let env := envSet env 3 (UInt64.ofNat 5)
      let (st, cr) := fn_3 f st (env 1) (env 2) (env 3)
      if st.trapped != 0 then (st, 0) else
      let env := envSet env 5 cr
      let env := envSet env 6 (UInt64.ofNat 4)
      let env := envSet env 7 (b2u ((env 5) != (env 6)))
      if u2b (env 7) then fn_4_exec f 1 st env else fn_4_exec f 2 st env := rfl

-- Theorem 12: Exact symbolic execution of lifted fn_4 (main) on canonical OSC1IR a4bfaeba...
-- Proves fn_4 returns (st, 2) because src/goldilocks_alu_core.om:84 compares the true subtraction
-- result (3 - 10) mod p = p - 7 = 0xfffffffefffffffa (18446744069414584314) against the
-- off-by-one literal 0xfffffffefffffffb (18446744069414584315 = p - 6), triggering block 4 (ret 2).
theorem osc1ir_main_catches_sub_const_off_by_one (st : State) (hst : st.trapped = 0) :
    (fn_4 64 st).1 = st ∧ (fn_4 64 st).2 = 2 := by
  have htrap : (st.trapped != 0) = false := by simp [hst]
  have hvecs := osc1ir_main_vectors_exact st hst
  have hc1 := hvecs.1
  have hc2 := hvecs.2.1
  have hb4 : ∀ env0 : Nat → UInt64, fn_4_exec 61 4 st env0 = (st, UInt64.ofNat 2) := by
    intro env0; rw [fn4_b4]; simp [envSet]
  have hb3 : ∀ env0 : Nat → UInt64, fn_4_exec 62 3 st env0 = (st, UInt64.ofNat 2) := by
    intro env0
    rw [fn4_b3]; dsimp only
    simp only [envSet, Nat.reduceEqDiff, ↓reduceIte]
    rw [hc2]; dsimp only; rw [htrap]; simp only [Bool.false_eq_true, ↓reduceIte, u2b_b2u]
    have hn2 : (UInt64.ofNat 18446744069414584314 != UInt64.ofNat 18446744069414584315) = true := by decide
    rw [hn2]; simp only [↓reduceIte]
    exact hb4 _
  have hb2 : ∀ env0 : Nat → UInt64, fn_4_exec 63 2 st env0 = (st, UInt64.ofNat 2) := by
    intro env0; rw [fn4_b2]; dsimp only; exact hb3 _
  unfold fn_4; dsimp only
  rw [fn4_b0]; dsimp only
  simp only [envSet, Nat.reduceEqDiff, ↓reduceIte]
  rw [hc1]; dsimp only; rw [htrap]; simp only [Bool.false_eq_true, ↓reduceIte, u2b_b2u]
  have hn1 : (UInt64.ofNat 4 != UInt64.ofNat 4) = false := by decide
  rw [hn1]; simp only [Bool.false_eq_true, ↓reduceIte]
  rw [hb2]; exact ⟨rfl, rfl⟩

-- Broken-model negative control 1: Wrong Solinas reduction constant (2^32 instead of 2^32 - 1) fails on 65-bit overflow (p - 1) + (p - 1).
def brokenAddWrongEps (a b : UInt64) : Nat :=
  let sum65 := a.toNat + b.toNat
  let folded := if TWO64 ≤ sum65 then (sum65 - TWO64) + TWO32 else sum65
  rtlReduceCanon folded

theorem neg_ctrl_wrong_solinas_eps :
    brokenAddWrongEps (UInt64.ofNat (GLK_P - 1)) (UInt64.ofNat (GLK_P - 1)) ≠
      ((GLK_P - 1) + (GLK_P - 1)) % GLK_P := by
  decide

-- Broken-model negative control 2: Skipping final ge_p canonicalization emits GLK_P instead of 0.
def brokenAddSkipCanon (a b : UInt64) : Nat :=
  let sum65 := a.toNat + b.toNat
  if TWO64 ≤ sum65 then (sum65 - TWO64) + GLK_EPS else sum65

theorem neg_ctrl_missing_canon_ge_p :
    brokenAddSkipCanon (UInt64.ofNat (GLK_P - 1)) (UInt64.ofNat 1) ≠ 0 := by
  decide

-- Broken-model negative control 3: Sampling Block C at cycle 20 (off-by-one latency) violates stream equivalence.
theorem neg_ctrl_wrong_pipeline_latency_20 :
    ∃ (inp : Nat -> BlockCInput),
      (evalBlockCStream inp (0 + 20)).1 ≠ (inp 0).valid := by
  refine ⟨fun _ => { valid := true, op := 0, a := 0, b := 0 }, ?_⟩
  decide

-- Broken-model negative control 4: Confirms src/goldilocks_alu_core.om:84 literal 0xfffffffefffffffb (p - 6) != (3 - 10) mod p.
theorem neg_ctrl_sub_expected_const_off_by_one :
    (3 + GLK_P - 10) % GLK_P ≠ 18446744069414584315 := by
  decide

-- Broken-model negative control 5: Sampling 4-stage Block A at cycle 3 (off-by-one latency) has validOut = false.
def validBlockAInp : BlockAInput :=
  { valid := true, capToken := UInt64.ofNat BA_EXPECTED_CAP, mmioOff := 64,
    dmaIova := UInt64.ofNat 0x10004000, dmaLen := 4096, nRegs := 64,
    smemBytes := 4096, usesSmem := true, cmd := 7 }

theorem neg_ctrl_block_a_latency_3_not_ready :
    (runBlockAPipe (fun _ => validBlockAInp) 3).out.validOut = false := by
  decide

-- Broken-model negative control 6: Block A 4-stage pipeline rejects INV-9 (usesSmem=true, smemBytes=0) with fault 29 at cycle 4.
theorem neg_ctrl_block_a_inv9_smem0_fault29 :
    let bad := { validBlockAInp with smemBytes := 0, usesSmem := true }
    (runBlockAPipe (fun _ => bad) 4).out.mmioGrant = false ∧
    (runBlockAPipe (fun _ => bad) 4).out.faultCode = 29 := by
  decide

-- Broken-model negative control 7: Block B 4-stage pipeline rejects lossBps > maxLoss at cycle 4.
theorem neg_ctrl_block_b_loss_exceeds_max :
    let bad : BlockBInput :=
      { valid := true, rttUs := 100, utilBps := 50, lossBps := 200, capTier := 2, maxCost := 50000, maxLoss := 100 }
    (runBlockBPipe (fun _ => bad) 4).out.validOut = true ∧
    (runBlockBPipe (fun _ => bad) 4).out.admit = false := by
  decide

#print axioms omir_identity_bound
#print axioms goldilocks_solinas_identities
#print axioms osc1ir_glk_add_exact
#print axioms osc1ir_glk_sub_exact
#print axioms rtl_mul16x16_exact_decomp
#print axioms rtl_block_c_solinas_exact
#print axioms osc1ir_glk_mul_exact
#print axioms osc1ir_glk_alu_matches_rtl_exact
#print axioms block_c_fixed_latency_21_stream_equiv
#print axioms block_a_fixed_latency_4_equiv
#print axioms block_b_fixed_latency_4_equiv
#print axioms osc1ir_main_vectors_exact
#print axioms osc1ir_main_catches_sub_const_off_by_one
#print axioms neg_ctrl_wrong_solinas_eps
#print axioms neg_ctrl_missing_canon_ge_p
#print axioms neg_ctrl_wrong_pipeline_latency_20
#print axioms neg_ctrl_sub_expected_const_off_by_one
#print axioms neg_ctrl_block_a_latency_3_not_ready
#print axioms neg_ctrl_block_a_inv9_smem0_fault29
#print axioms neg_ctrl_block_b_loss_exceeds_max

end OmirLifted
