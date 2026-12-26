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
end KanshoK6
