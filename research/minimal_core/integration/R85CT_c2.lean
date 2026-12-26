import Std
namespace R85CT.Cover
set_option maxHeartbeats 0
set_option maxRecDepth 100000
def table : Nat := 63120115619559150598786972093534048232804534092066559183835877236944470249104906299370439927900098020859496437289934544924771464891966738156461655582031376695225366048782228293470992719539960863881439179757838951711395277912003980708044243021357560198027169802218163508703970528834622189228480769547520996739320478729470467812657223065429880726862815939563830371385839618645358051528700368053277495918303917463884664139590951396185527585353520307191258880983396098917533260271893571577063142490052774978302284021498474438831148484075353419595369551799835742983633734842413959223565327962656722829202590682251788416
def lo (i : Nat) := (table >>> (16*i)) % 256
def hi (i : Nat) := (table >>> (16*i+8)) % 256
def width (i : Nat) := hi i + 1 - lo i
def spanRows (a b : Nat) := (List.range (b+1-a)).map (fun k => a+k)
def rows := List.range 128
def cols (i : Nat) := spanRows (lo i) (hi i)
def inside (i j : Nat) := i ∈ rows ∧ j ∈ cols i
-- Likelihood on first coordinate t=1,2,3, opposite likelihood 4-t.
def edge (a c t : Nat) (upper : Bool) : Nat :=
  let d := 256 + t*a + (4-t)*c - 2*a - 2*c
  let n := (21*t*a+d)*128*256
  (if upper then n+24*d else n-24*d)/(24*d*256)
def low (a c t : Nat) := edge a (if t == 1 then c+1 else c) t false
def high (a c t : Nat) := edge (a+1) (if t == 3 then c+1 else c) t true
def inputs := [1,2,3]
def covers (i j t : Nat) : Bool :=
  (spanRows (low i j t) (high i j t)).all fun x =>
    decide (x < 128 ∧ lo x ≤ low j i (4-t) ∧ high j i (4-t) ≤ hi x)
def checkRow (i : Nat) := (cols i).all fun j =>
  decide (i+j+2 ≤ 128) && inputs.all (covers i j)

theorem count : (rows.map width).sum = 3168 := by decide +kernel
theorem start : inside 42 42 := by
  unfold inside
  decide +kernel
theorem certificate : rows.all checkRow = true := by decide +kernel

theorem closed (i j t x y : Nat) (s : inside i j) (a : t ∈ inputs)
    (hx : x ∈ spanRows (low i j t) (high i j t))
    (hy : y ∈ spanRows (low j i (4-t)) (high j i (4-t))) : inside x y := by
  have h := List.all_eq_true.mp certificate i s.1
  unfold checkRow at h
  have k := List.all_eq_true.mp h j s.2
  change (decide (i+j+2 ≤ 128) && inputs.all (covers i j)) = true at k
  simp only [Bool.and_eq_true] at k
  have d := List.all_eq_true.mp k.2 t a
  unfold covers at d
  have e : x < 128 ∧ lo x ≤ low j i (4-t) ∧ high j i (4-t) ≤ hi x := of_decide_eq_true (List.all_eq_true.mp d x hx)
  obtain ⟨u,v,w⟩ := e
  refine ⟨List.mem_range.mpr u,?_⟩
  unfold cols
  unfold spanRows
  unfold spanRows at hy
  obtain ⟨b,hb,eq⟩ := List.mem_map.mp hy
  have l := List.mem_range.mp hb
  refine List.mem_map.mpr ⟨y-lo x,List.mem_range.mpr ?_,?_⟩ <;> omega

inductive Reach : Nat → Nat → Prop where
  | init : Reach 42 42
  | step {i j t x y} (prev : Reach i j) (a : t ∈ inputs)
      (b : x ∈ spanRows (low i j t) (high i j t))
      (c : y ∈ spanRows (low j i (4-t)) (high j i (4-t))) : Reach x y

theorem invariant {i j : Nat} (h : Reach i j) : inside i j := by
  induction h with
  | init => exact start
  | step _ a b c ih => exact closed _ _ _ _ _ ih a b c

#print axioms count
#print axioms start
#print axioms certificate
#print axioms closed
#print axioms invariant
end R85CT.Cover
