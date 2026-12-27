import KanshoK5
import Mathlib.Data.Fintype.Pigeonhole
open KanshoK5
namespace KanshoK6
set_option autoImplicit false
set_option maxHeartbeats 8000000
section Channels
variable {X Y Z I : Type} (base : X → Y) (target : X → Z) (test : I → X → Bool)
def proposed (i : I) := ∃ x y, base x = base y ∧ target x ≠ target y ∧ test i x ≠ test i y
abbrev Probe := Subtype (proposed base target test)
def reads (i : Probe base target test) := test i.val
def detects (mask : I → Prop) := ∀ x y, base x = base y → target x ≠ target y →
  ∃ i, mask i ∧ test i x ≠ test i y

theorem noExternal (i : Probe base target test) :
    ∃ x y, base x = base y ∧ target x ≠ target y ∧ reads base target test i x ≠ reads base target test i y :=
  i.property

theorem exactGeneration (fallback : Z) :
    (∃ d : Y × (Probe base target test → Bool) → Z,
      ∀ x, d (base x,fun i => reads base target test i x) = target x) ↔
    ∀ x y, base x = base y → target x ≠ target y → ∃ i, test i x ≠ test i y := by
  change (∃ d : Y × (Probe base target test → Bool) → Z,
    ∀ x, d (base x,R85CU.extra test (proposed base target test) x) = target x) ↔ _
  rw [R85CU.hitIff _ _ _ _ fallback]
  constructor
  · intro h x y e n
    obtain ⟨i,_,z⟩ := h x y e n
    exact ⟨i,z⟩
  · intro h x y e n
    obtain ⟨i,z⟩ := h x y e n
    exact ⟨i,⟨x,y,e,n,z⟩,z⟩

theorem gap (x y : X) (e : base x = base y) (n : target x ≠ target y)
    (blind : ∀ i, test i x = test i y) {W : Type} (post : Y × (I → Bool) → W) :
    ¬ ∃ d : W → Z, ∀ t, d (post (base t,fun i => test i t)) = target t :=
  R85CT.noGo (fun t => (base t,fun i => test i t)) target x y (Prod.ext e (funext blind)) n post
end Channels

section History
open KanshoK4
variable (s : KanshoK3.Env) (r : Kuu.F112.Physical.Polygon)
def trace (x : Paths s r) := x.val.map (fun a => s.tag a.1)
def prior (x : Paths s r) := mark s x.val
def prefixTest (i : Nat × List Bool) (x : Paths s r) : Bool :=
  decide ((trace s r x).take i.1 = i.2)
abbrev Born := Probe (prior s r) (trace s r) (prefixTest s r)

theorem reconstruct :
    ∃ d : KanshoK3.Reading × (Born s r → Bool) → List Bool,
      ∀ x, d (prior s r x,fun i => prefixTest s r i.val x) = trace s r x := by
  apply (exactGeneration (prior s r) (trace s r) (prefixTest s r) []).mpr
  intro x y _ ne
  let n := max (trace s r x).length (trace s r y).length
  have hx : (trace s r x).take n = trace s r x := List.take_of_length_le (le_max_left _ _)
  have hy : (trace s r y).take n = trace s r y := List.take_of_length_le (le_max_right _ _)
  refine ⟨(n,trace s r x),?_⟩
  simp [prefixTest,hx,hy,Ne.symm ne]

theorem vanishes (off : ¬ Nonempty (Paths s r)) : IsEmpty (Born s r) := by
  refine ⟨fun i => ?_⟩
  obtain ⟨x,_⟩ := i.property
  exact off ⟨x⟩
end History

section Dynamics
variable {O C : Type}
def mutualStep (reader : O → C → O) (review : O → C → C) (x : O × C) :=
  (reader x.1 x.2,review x.1 x.2)

variable {X Y : Type} (step : X → X) (x : X)
def rests := ∃ i, step (run step x i) = run step x i
def period (i p : Nat) := 0 < p ∧ ∀ k, run step x (i+p+k) = run step x (i+k)

theorem cycleFrom (i j : Nat) (lt : i < j) (eq : run step x i = run step x j) :
    period step x i (j-i) := by
  refine ⟨by omega,?_⟩
  intro k
  rw [show i+(j-i) = j by omega,after step x j k,after step x i k,eq]

theorem dichotomy [Finite X] :
    rests step x ∨ (¬ rests step x ∧ ∃ i p, 1 < p ∧ period step x i p) := by
  by_cases fixed : rests step x
  · exact Or.inl fixed
  refine Or.inr ⟨fixed,?_⟩
  obtain ⟨i,j,n,e⟩ := Finite.exists_ne_map_eq_of_infinite (run step x)
  have aux : ∀ a b, a < b → run step x a = run step x b →
      ∃ u p, 1 < p ∧ period step x u p := by
    intro a b lt h
    have nz : b ≠ a+1 := by
      rintro rfl
      exact fixed ⟨a,h.symm⟩
    exact ⟨a,b-a,by omega,cycleFrom step x a b lt h⟩
  rcases lt_or_gt_of_ne n with l|l
  · exact aux i j l e
  · exact aux j i l e.symm

theorem jointFixed (reader : O → C → O) (review : O → C → C) (p : O × C) :
    mutualStep reader review p = p ↔ reader p.1 p.2 = p.1 ∧ review p.1 p.2 = p.2 :=
  ⟨fun h => ⟨congrArg Prod.fst h,congrArg Prod.snd h⟩,fun h => Prod.ext h.1 h.2⟩

theorem branching (view : X → Y) (fallback : Y) :
    (∃ i j, view (run step x i) = view (run step x j) ∧
      view (run step x (i+1)) ≠ view (run step x (j+1))) ↔
    ¬ ∃ d : Y → Y, ∀ i, d (view (run step x i)) = view (run step x (i+1)) :=
  KanshoK4.splitIff (fun i => view (run step x i)) (fun i => view (run step x (i+1))) fallback

def swap := mutualStep (fun _ (c : Bool) => c) (fun (o : Bool) _ => o)
theorem twoCycle : period swap (true,false) 0 2 :=
  cycleFrom swap (true,false) 0 2 (by decide) rfl

def turn := mutualStep (fun _ (c : Bool) => c) (fun (o : Bool) _ => !o)
theorem fork : ¬ ∃ d : Bool → Bool, ∀ i,
    d (run turn (false,false) i).1 = (run turn (false,false) (i+1)).1 :=
  (branching turn (false,false) Prod.fst false).mp ⟨0,1,rfl,by decide⟩
end Dynamics

section Memory
variable {X Y Z I : Type}
variable (base : Nat → X → Y) (goal : Nat → X → Z) (test : Nat → I → X → Bool)
variable (initial : I → Prop) (fresh available : Nat → I → Prop)

-- Stage zero is the initial store, stage t+1 is the post-probe store.
def reach : Nat → I → Prop
  | 0 => initial
  | t+1 => fun i => available t i ∨ (fresh t i ∧ reach t i)

def permitted (store : Nat → I → Prop) :=
  (∀ i, store 0 i → initial i) ∧
  ∀ t i, store (t+1) i → available t i ∨ (fresh t i ∧ store t i)

def adequate (N : Nat) (store : Nat → I → Prop) :=
  ∀ t, t < N → detects (base t) (goal t) (test t) (store (t+1))

theorem dominates (store : Nat → I → Prop) (ok : permitted initial fresh available store)
    (t : Nat) (i : I) : store t i → reach initial fresh available t i := by
  induction t with
  | zero => exact ok.1 i
  | succ n ih =>
    intro h
    rcases ok.2 n i h with a|⟨v,w⟩
    · exact Or.inl a
    · exact Or.inr ⟨v,ih w⟩

theorem possible (N : Nat) :
    (∃ store, permitted initial fresh available store ∧ adequate base goal test N store) ↔
    adequate base goal test N (reach initial fresh available) := by
  constructor
  · rintro ⟨store,ok,cover⟩ t ht x y a b
    obtain ⟨i,h,d⟩ := cover t ht x y a b
    exact ⟨i,dominates initial fresh available store ok _ _ h,d⟩
  · intro h
    exact ⟨_,⟨fun _ x => x,fun _ _ x => x⟩,h⟩

theorem forced (N t : Nat) (ht : t < N) (store : Nat → I → Prop)
    (ok : permitted initial fresh available store) (good : adequate base goal test N store)
    (x y : X) (eq : base t x = base t y) (ne : goal t x ≠ goal t y)
    (lost : ∀ i, store t i → fresh t i → test t i x = test t i y) :
    ∃ i, available t i ∧ store (t+1) i ∧ test t i x ≠ test t i y := by
  obtain ⟨i,h,d⟩ := good t ht x y eq ne
  rcases ok.2 t i h with a|⟨v,k⟩
  · exact ⟨i,a,h,d⟩
  · exact False.elim (d (lost i k v))

noncomputable def bill (store : Nat → I → Prop) (t : Nat) (i : I) : Bool × Bool × Bool := by
  classical
  exact (decide (store t i ∧ ¬ store (t+1) i),
    decide (store t i ∧ fresh t i ∧ store (t+1) i),
    decide (store (t+1) i ∧ ¬ (store t i ∧ fresh t i)))

theorem optimalSchedule (N : Nat) (cost : (Nat → I → Prop) → Budget)
    (h : adequate base goal test N (reach initial fresh available)) :
    ∃ p, permitted initial fresh available p ∧ adequate base goal test N p ∧
      ∀ q, permitted initial fresh available q → adequate base goal test N q →
        (cost p).sum ≤ (cost q).sum ∧ ¬ (cost q).better (cost p) := by
  have seed := (possible base goal test initial fresh available N).mpr h
  obtain ⟨p,hp,k⟩ := R85CU.leastCost _ (fun p => (cost p).sum) seed
  refine ⟨p,hp.1,hp.2,?_⟩
  intro q a b
  have l : (cost p).sum ≤ (cost q).sum := k q ⟨a,b⟩
  refine ⟨l,?_⟩
  unfold Budget.sum at l
  unfold Budget.better
  omega

theorem recovery (fallback : Z) (N : Nat) (store : Nat → I → Prop) :
    adequate base goal test N store ↔
    ∀ t, t < N → ∃ d : Y × (Subtype (store (t+1)) → Bool) → Z,
      ∀ x, d (base t x,R85CU.extra (test t) (store (t+1)) x) = goal t x := by
  constructor
  · exact fun h t ht => (R85CU.hitIff _ _ _ _ fallback).mpr (h t ht)
  · exact fun h t ht => (R85CU.hitIff _ _ _ _ fallback).mp (h t ht)
end Memory

section Concrete
open KanshoK4
variable (s : KanshoK3.Env) (r : Kuu.F112.Physical.Polygon)
variable (x y : Paths s r)

theorem differentAt (h : trace s r x ≠ trace s r y) :
    ∃ n, (trace s r x).take n ≠ (trace s r y).take n := by
  refine ⟨max (trace s r x).length (trace s r y).length,?_⟩
  rw [List.take_of_length_le (le_max_left _ _),List.take_of_length_le (le_max_right _ _)]
  exact h

noncomputable def synthesize (same : prior s r x = prior s r y)
    (h : trace s r x ≠ trace s r y) : Born s r := by
  let n := Nat.find (differentAt s r x y h)
  have d : (trace s r x).take n ≠ (trace s r y).take n := Nat.find_spec (differentAt s r x y h)
  refine ⟨(n,(trace s r x).take n),x,y,same,h,?_⟩
  simp [prefixTest,Ne.symm d]

theorem firstSplit (same : prior s r x = prior s r y) (h : trace s r x ≠ trace s r y) :
    let i := (synthesize s r x y same h).val
    prefixTest s r i x ≠ prefixTest s r i y ∧
      ∀ j : Nat × List Bool, j.1 < i.1 → prefixTest s r j x = prefixTest s r j y := by
  let n := Nat.find (differentAt s r x y h)
  have d : (trace s r x).take n ≠ (trace s r y).take n := Nat.find_spec (differentAt s r x y h)
  constructor
  · change prefixTest s r (n,(trace s r x).take n) x ≠ prefixTest s r (n,(trace s r x).take n) y
    simp [prefixTest,Ne.symm d]
  · intro j lt
    have e := not_not.mp (Nat.find_min (differentAt s r x y h) (show j.1 < n from lt))
    simp only [prefixTest,e]

theorem unseparated (same : prior s r x = prior s r y) :
    (∀ i : Born s r, prefixTest s r i.val x = prefixTest s r i.val y) ↔
    trace s r x = trace s r y := by
  constructor
  · intro k
    by_contra h
    exact (firstSplit s r x y same h).1 (k (synthesize s r x y same h))
  · intro h i
    simp only [prefixTest,h]
end Concrete

section Periods
variable {X : Type} (step : X → X) (x : X)
theorem leastPeriod [Finite X] (h : ¬ rests step x) :
    ∃ p, 1 < p ∧ (∃ i, period step x i p) ∧ ∀ j q, period step x j q → p ≤ q := by
  classical
  obtain ⟨_,i,p,_,e⟩ := (dichotomy step x).resolve_left h
  have ex : ∃ q, ∃ j, period step x j q := ⟨p,i,e⟩
  obtain ⟨j,hj⟩ := Nat.find_spec ex
  refine ⟨Nat.find ex,?_,⟨j,hj⟩,fun a q k => Nat.find_min' ex ⟨a,k⟩⟩
  have pos := hj.1
  by_contra small
  have k := hj.2 0
  rw [show Nat.find ex = 1 by omega] at k
  exact h ⟨j,k⟩

theorem cycleNoRest (i p : Nat) (h : period step x i p)
    (move : step (run step x i) ≠ run step x i) : ¬ rests step x := by
  rintro ⟨j,f⟩
  have loop : ∀ n, run step x (i+p*n) = run step x i := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Nat.mul_succ,show i+(p*n+p) = i+p+p*n by omega,h.2,ih]
  have large : j ≤ i+p*j := by
    have m : 1*j ≤ p*j := Nat.mul_le_mul_right j h.1
    omega
  have e : run step x i = run step x j := by
    calc
      _ = run step x (i+p*j) := (loop j).symm
      _ = run step x (j+(i+p*j-j)) := congrArg (run step x) (Nat.add_sub_of_le large).symm
      _ = _ := (after step x j _).trans (settled step _ f _)
  apply move
  rw [e]
  exact f

theorem swappingNeverSettles : ¬ rests swap (true,false) :=
  cycleNoRest swap (true,false) 0 2 twoCycle (by decide)
end Periods

section Pricing
variable {P : Type} (ok : P → Prop) (other purchases : P → Nat)
def price (w : Nat) (p : P) := other p + w * purchases p
def best (w : Nat) (p : P) := ok p ∧ ∀ q, ok q → price other purchases w p ≤ price other purchases w q

theorem bestExists (w : Nat) (h : ∃ p, ok p) : ∃ p, best ok other purchases w p :=
  R85CU.leastCost ok (price other purchases w) h

theorem demandLaw (l u : Nat) (lt : l < u) (p q : P)
    (a : best ok other purchases l p) (b : best ok other purchases u q) :
    purchases q ≤ purchases p ∧ other p ≤ other q := by
  have x := a.2 q b.1
  have y := b.2 p a.1
  unfold price at x y
  have k : purchases q ≤ purchases p := by
    by_contra h
    have z := Nat.mul_lt_mul_of_pos_left (Nat.lt_of_not_ge h) (Nat.sub_pos_of_lt lt)
    rw [Nat.sub_mul,Nat.sub_mul] at z
    have w := Nat.mul_le_mul_right (purchases p) (Nat.le_of_lt lt)
    have v := Nat.mul_le_mul_right (purchases q) (Nat.le_of_lt lt)
    omega
  have r := Nat.mul_le_mul_left l k
  exact ⟨k,by omega⟩
end Pricing

section Horizon
variable {S : Type} (allowed : Nat → S → S → Prop) (charge : Nat → S → S → Nat)
def attainable : Nat → Nat → S → Nat → Prop
  | 0, _, _, c => c = 0
  | n+1, t, a, c => ∃ b d, allowed t a b ∧ attainable n (t+1) b d ∧ c = charge t a b + d

def minimal (n t : Nat) (a : S) (c : Nat) :=
  attainable allowed charge n t a c ∧ ∀ d, attainable allowed charge n t a d → c ≤ d

theorem optimum (n t : Nat) (a : S) (h : ∃ d, attainable allowed charge n t a d) :
    ∃ c, minimal allowed charge n t a c :=
  R85CU.leastCost _ id h

theorem bellman (n t : Nat) (a : S) (c : Nat) :
    minimal allowed charge (n+1) t a c ↔
    (∃ b d, allowed t a b ∧ minimal allowed charge n (t+1) b d ∧ c = charge t a b + d) ∧
    ∀ b d, allowed t a b → minimal allowed charge n (t+1) b d → c ≤ charge t a b + d := by
  constructor
  · rintro ⟨⟨b,d,h,k,e⟩,least⟩
    refine ⟨⟨b,d,h,⟨k,?_⟩,e⟩,?_⟩
    · intro d' g
      have z := least (charge t a b + d') ⟨b,d',h,g,rfl⟩
      omega
    · intro v w hv hw
      exact least _ ⟨v,w,hv,hw.1,rfl⟩
  · rintro ⟨⟨b,d,h,k,e⟩,lower⟩
    refine ⟨⟨b,d,h,k.1,e⟩,?_⟩
    rintro _ ⟨v,w,hv,hw,rfl⟩
    obtain ⟨z,hz⟩ := optimum allowed charge n (t+1) v ⟨w,hw⟩
    have u := lower v z hv hz
    have l := hz.2 w hw
    omega
end Horizon

section Induced
-- A channel is an observed coordinate on which aliased histories disagree.
-- Its answer type is local to that coordinate and reading, including the end marker.
variable {X Y A : Type} (base : X → Y) (word : X → List A)
def localClash (u : Y × Nat) :=
  ∃ x y, base x = u.1 ∧ base y = u.1 ∧ (word x)[u.2]? ≠ (word y)[u.2]?
abbrev Kind := Subtype (localClash base word)
abbrev Answer (i : Kind base word) :=
  {a : Option A // ∃ x, base x = i.val.1 ∧ (word x)[i.val.2]? = a}
def ask (i : Kind base word) (x : X) (h : base x = i.val.1) : Answer base word i :=
  ⟨(word x)[i.val.2]?,x,h,rfl⟩

theorem bornNonconstant (i : Kind base word) :
    ∃ x y, ∃ hx : base x = i.val.1, ∃ hy : base y = i.val.1,
      ask base word i x hx ≠ ask base word i y hy := by
  obtain ⟨x,y,h,k,d⟩ := i.property
  exact ⟨x,y,h,k,fun e => by have h0 := congrArg Subtype.val e; exact d h0⟩

theorem separated (x y : X) (e : base x = base y) :
    word x = word y ↔ ∀ (i : Kind base word) (hx : base x = i.val.1) (hy : base y = i.val.1),
      ask base word i x hx = ask base word i y hy := by
  constructor
  · intro h i hx hy
    apply Subtype.ext
    change (word x)[i.val.2]? = (word y)[i.val.2]?
    rw [h]
  · intro h
    apply List.ext_getElem?
    intro n
    by_contra d
    let i : Kind base word := ⟨(base x,n),x,y,rfl,e.symm,d⟩
    have k := congrArg Subtype.val (h i rfl e.symm)
    exact d k

theorem mandatory (x y : X) (e : base x = base y) (n : Nat)
    (diff : (word x)[n]? ≠ (word y)[n]?)
    (onlyHere : ∀ j, j ≠ n → (word x)[j]? = (word y)[j]?)
    (used : Nat → Prop) (works : ∀ a b, base a = base b →
      (∀ j, used j → (word a)[j]? = (word b)[j]?) → word a = word b) :
    used n := by
  by_contra miss
  have same := works x y e (fun j hj => onlyHere j (fun q => miss (q ▸ hj)))
  exact diff (congrArg (fun l : List A => l[n]?) same)
end Induced

section Actual
variable (s : KanshoK3.Env) (r : Kuu.F112.Physical.Polygon)
abbrev Sensor := Kind (prior s r) (trace s r)
theorem recoverTrace (x y : KanshoK4.Paths s r) (e : prior s r x = prior s r y) :
    trace s r x = trace s r y ↔
      ∀ (i : Sensor s r) (hx : prior s r x = i.val.1) (hy : prior s r y = i.val.1),
        ask (prior s r) (trace s r) i x hx = ask (prior s r) (trace s r) i y hy :=
  separated _ _ x y e
end Actual

section EchoFeedback
-- Level 0,1,2 inspect 1,3,9 tags. Review uses the current window,
-- the observer uses the previous review. Endpoints agree, full words differ.
def pulse (keep middle : Bool) := mutualStep
  (fun (l : Nat) (hit : Bool) => if hit then (if keep then l else l-1) else min 2 (l+1))
  (fun l _ => if l = 0 then false else if l = 1 then middle else true)

def start : Nat × Bool := (0,false)

theorem fivePeriod (m : Bool) : period (pulse false m) start 2 5 := by
  refine cycleFrom (pulse false m) start 2 7 (by decide) ?_
  cases m <;> rfl

theorem minFive (m : Bool) (i q : Nat) (h : period (pulse false m) start i q) : 5 ≤ q := by
  let f := run (pulse false m) start
  have rep : ∀ n k, f (2+5*n+k) = f (2+k) := by
    intro n k
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [show 2+5*(n+1)+k = 2+5+(5*n+k) by omega]
      exact ((fivePeriod m).2 (5*n+k)).trans (by change f (2+(5*n+k)) = _; rw [← Nat.add_assoc]; exact ih)
  have eq : f (2+q) = f 2 := by
    calc
      _ = f (2+5*i+q) := (rep i q).symm
      _ = f (i+q+(2+5*i-i)) := congrArg f (by omega)
      _ = f (i+(2+5*i-i)) := h.2 _
      _ = f (2+5*i+0) := congrArg f (by omega)
      _ = _ := rep i 0
  by_contra bad
  have pos := h.1
  obtain rfl|rfl|rfl|rfl : q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 := by omega
  all_goals
    unfold f at eq
    cases m <;> exact absurd eq (by decide)

theorem retained (m : Bool) (k : Nat) :
    run (pulse true m) start (3+k) = (2,true) := by
  rw [after]
  have e : run (pulse true m) start 3 = (2,true) := by cases m <;> rfl
  rw [e]
  exact settled _ _ rfl k

theorem delayedFork (keep m : Bool) :
    ¬ ∃ d : Bool → Bool, ∀ i, d (run (pulse keep m) start i).2 =
      (run (pulse keep m) start (i+1)).2 := by
  rintro ⟨d,h⟩
  have a : d false = false := h 0
  cases m with
  | false =>
    have b : d false = true := h 2
    exact Bool.false_ne_true (a.symm.trans b)
  | true =>
    have b : d false = true := h 1
    exact Bool.false_ne_true (a.symm.trans b)
end EchoFeedback

#print axioms noExternal
#print axioms exactGeneration
#print axioms gap
#print axioms reconstruct
#print axioms vanishes
#print axioms cycleFrom
#print axioms dichotomy
#print axioms jointFixed
#print axioms branching
#print axioms twoCycle
#print axioms fork
#print axioms dominates
#print axioms possible
#print axioms forced
#print axioms optimalSchedule
#print axioms recovery
#print axioms differentAt
#print axioms firstSplit
#print axioms unseparated
#print axioms leastPeriod
#print axioms cycleNoRest
#print axioms swappingNeverSettles
#print axioms bestExists
#print axioms demandLaw
#print axioms optimum
#print axioms bellman
#print axioms bornNonconstant
#print axioms separated
#print axioms mandatory
#print axioms recoverTrace
#print axioms fivePeriod
#print axioms minFive
#print axioms retained
#print axioms delayedFork
end KanshoK6
