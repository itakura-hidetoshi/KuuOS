import KanshoK4
open Kuu.F112.Physical KanshoK4
open KanshoK3 (Env Step)
namespace KanshoK5
set_option autoImplicit false
set_option maxHeartbeats 6000000
variable (s : Env) (r : Polygon)

def region (o : Bool × Bool) (f : Polygon) (w : Paths s r) :=
  localTag s r w = o ∧ touches f w.val

theorem observerCover (w : Paths s r) :
    ∃ o, born s r o ∧ region s r o r w :=
  ⟨_,⟨w,rfl⟩,rfl,atRoot s r w⟩

theorem liveIff (f : Polygon) :
    active s r f ↔ ∃ o, born s r o ∧ ∃ w, region s r o f w := by
  constructor
  · rintro ⟨w,h⟩
    exact ⟨_,⟨w,rfl⟩,w,rfl,h⟩
  · rintro ⟨_,_,w,_,h⟩
    exact ⟨w,h⟩

-- An observer proposes probes only from witnessed ambiguities.
def propose (o : Bool × Bool) (i : Bool) :=
  ∃ x y : Paths s r, region s r o r x ∧ phase s r x = phase s r y ∧
    localTag s r x ≠ localTag s r y ∧ channel s r i x ≠ channel s r i y

def pool (i : Bool) := ∃ o, born s r o ∧ propose s r o i

theorem noPhantom (off : ¬ Nonempty (Paths s r)) (i : Bool) : ¬ pool s r i := by
  rintro ⟨_,⟨w,_⟩,_⟩
  exact off ⟨w⟩

theorem prune (B : Bool → Prop) :
    validRule s r (fun i => B i ∧ pool s r i) ↔ validRule s r B := by
  rw [deriveRule,deriveRule]
  constructor
  · intro k x y h n
    obtain ⟨i,b,d⟩ := k x y h n
    exact ⟨i,b.1,d⟩
  · intro k x y h n
    obtain ⟨i,b,d⟩ := k x y h n
    obtain ⟨o,ho,t⟩ := observerCover s r x
    exact ⟨i,⟨b,o,ho,x,y,t,h,n,d⟩,d⟩

theorem fullPool : validRule s r (pool s r) := by
  obtain ⟨B,h,_⟩ := optimal s r (fun _ => 0)
  have k := (deriveRule s r _).mp ((prune s r B).mpr h)
  apply (deriveRule s r _).mpr
  intro x y a b
  obtain ⟨i,h₁,h₂⟩ := k x y a b
  exact ⟨i,h₁.2,h₂⟩

theorem selfPlan (response : Paths s r → Bool → Bool) :
    (∃ p : Bool × Bool → Bool, ∀ x, response x (p (localTag s r x)) = p (localTag s r x)) ↔
      ∀ o, born s r o → ∃ b, ∀ x, localTag s r x = o → response x b = b :=
  R85CU.selfIff (localTag s r) response

section Dynamics
variable {X : Type} (step : X → X)
def run (x : X) : Nat → X
  | 0 => x
  | n+1 => step (run x n)

theorem settled (x : X) (fixed : step x = x) (n : Nat) :
    run step x n = x := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,ih,fixed]

theorem after (x : X) (n k : Nat) :
    run step x (n+k) = run step (run step x n) k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    change step (run step x (n+k)) = step (run step (run step x n) k)
    rw [ih]

theorem bounded (rank : X → Nat)
    (drop : ∀ x, step x ≠ x → rank (step x) < rank x) (x : X) (n : Nat)
    (h : rank x ≤ n) : step (run step x n) = run step x n := by
  induction n generalizing x with
  | zero =>
    change step x = x
    by_contra e
    have := drop x e
    omega
  | succ n ih =>
    by_cases e : step x = x
    · rw [settled step x e]
      exact e
    · have k := drop x e
      rw [Nat.add_comm n 1,after]
      exact ih (step x) (by omega)

theorem stableRead (rank : X → Nat)
    (drop : ∀ x, step x ≠ x → rank (step x) < rank x)
    (env : X → Env) (x : X) (o : Bool × Bool) (k n : Nat) :
    again (env (run step x (rank x + k))) r o n ↔
      agreed (env (run step x (rank x))) r o := by
  rw [after,settled step _ (bounded step rank drop x _ (Nat.le_refl _)),fixedSupport]

theorem changesIff (x : X) :
    (∃ n, ∀ k, run step x (n+k) = run step x n) ↔
      ∃ n, step (run step x n) = run step x n := by
  constructor
  · rintro ⟨n,h⟩
    exact ⟨n,h 1⟩
  · rintro ⟨n,h⟩
    exact ⟨n,fun k => (after step x n k).trans (settled step _ h k)⟩
end Dynamics

def query (batch : List (Step × List Step)) (tag : Edge → Bool)
    (w : Step × List Step) (hw : w ∈ batch) :=
  let read : Subtype (exposed batch) → Bool := fun e => tag e.val
  (read ⟨w.1.1,w,hw,Or.inl rfl⟩,read ⟨(lastOr w.1 w.2).1,w,hw,Or.inr rfl⟩)

theorem currentOnly (batch : List (Step × List Step)) (w : Step × List Step) (hw : w ∈ batch) :
    query batch s.tag w hw = (mark s (w.1::w.2)).2 := (endpointMark s w).symm

theorem noSkip (batch : List (Step × List Step)) (p : Edge → Prop)
    (miss : ∃ e, exposed batch e ∧ ¬ p e) : ¬ sufficient batch p := by
  obtain ⟨e,h,n⟩ := miss
  exact fun v => n ((physicalMinimum batch p).mp v e h)

structure Budget where
  reads : Nat
  memory : Nat
  messages : Nat
  actions : Nat
def Budget.sum (a : Budget) := a.reads + a.memory + a.messages + a.actions
def Budget.better (a b : Budget) :=
  a.reads ≤ b.reads ∧ a.memory ≤ b.memory ∧ a.messages ≤ b.messages ∧
  a.actions ≤ b.actions ∧ (a.reads < b.reads ∨ a.memory < b.memory ∨
    a.messages < b.messages ∨ a.actions < b.actions)

theorem joint {P : Type} (mask : P → Bool → Prop) (allowed : P → Prop)
    (cost : P → Budget) (good : ∃ p, allowed p ∧ validRule s r (mask p)) :
    ∃ p, allowed p ∧ validRule s r (fun i => mask p i ∧ pool s r i) ∧
      ∀ q, allowed q → validRule s r (mask q) →
        (cost p).sum ≤ (cost q).sum ∧ ¬ (cost q).better (cost p) := by
  obtain ⟨p,h,k⟩ := R85CU.leastCost _ (fun p => (cost p).sum) good
  refine ⟨p,h.1,(prune s r _).mpr h.2,?_⟩
  intro q a b
  have l : (cost p).sum ≤ (cost q).sum := k q ⟨a,b⟩
  refine ⟨l,?_⟩
  unfold Budget.sum at l
  unfold Budget.better
  omega

-- Revise only from witnessed current disagreements. A valid empty rule does
-- not assert that the observer has support.
noncomputable def revise (B : Bool → Prop) : Bool → Prop := by
  classical
  exact if validRule s r B then fun i => B i ∧ pool s r i else pool s r

theorem repair (B : Bool → Prop) :
    validRule s r (revise s r B) ∧ ∀ i, revise s r B i → pool s r i := by
  classical
  unfold revise
  split
  · rename_i h
    exact ⟨(prune s r B).mpr h,fun _ v => v.2⟩
  · exact ⟨fullPool s r,fun _ v => v⟩

theorem stableRule (B : Bool → Prop) :
    revise s r B = B ↔ validRule s r B ∧ ∀ i, B i → pool s r i := by
  constructor
  · intro e
    have h := repair s r B
    rw [e] at h
    exact h
  · rintro ⟨h,k⟩
    unfold revise
    rw [if_pos h]
    exact funext (fun i => propext ⟨And.left,fun b => ⟨b,k i b⟩⟩)

theorem reinspection (B : Bool → Prop) (n : Nat) :
    run (revise s r) B (n+1) = revise s r B := by
  rw [Nat.add_comm n 1,after]
  exact settled _ _ ((stableRule s r _).mpr (repair s r B)) n

theorem readBack (B : Bool → Prop) (n : Nat) (x y : Paths s r)
    (same : phase s r x = phase s r y)
    (seen : ∀ i, run (revise s r) B (n+1) i → channel s r i x = channel s r i y) :
    localTag s r x = localTag s r y := by
  rw [reinspection] at seen
  by_contra diff
  obtain ⟨i,h,k⟩ := (deriveRule s r _).mp (repair s r B).1 x y same diff
  exact k (seen i h)

-- Only a witnessed conflict permits early rejection.
theorem earlyConflict (x y : Paths s r) (ne : localTag s r x ≠ localTag s r y)
    (n : Nat) (o : Bool × Bool) : ¬ again s r o n := by
  rw [fixedSupport,agreed,KanshoK2.noPrivilegedReader]
  intro h
  exact ne ((h.2 x.val x.property).1.trans (h.2 y.val y.property).1.symm)

theorem phaseBlock (x : Paths s r) (ne : phase s r x ≠ 0)
    (n : Nat) (o : Bool × Bool) : ¬ again s r o n := by
  rw [fixedSupport,agreed,KanshoK2.noPrivilegedReader]
  exact fun h => ne (h.2 x.val x.property).2

section Action
variable {A : Type} (ok : Paths s r → A → Prop)
abbrev InputOf (B : Bool → Prop) := Nat × (Subtype B → Bool)
def signal (B : Bool → Prop) (t : Paths s r) : InputOf B :=
  (phase s r t,R85CU.extra (channel s r) B t)

theorem safeIff (fallback : A) (B : Bool → Prop) (v : validRule s r B) :
    (∃ d : InputOf B → A, ∀ t, ok t (d (signal s r B t))) ↔
    ∀ y, (∃ t : Paths s r, mark s t.val = y) →
      ∃ a, ∀ t : Paths s r, mark s t.val = y → ok t a := by
  refine Iff.trans ?_ (R85CT.Actions.feasible (fun t : Paths s r => mark s t.val) ok fallback)
  constructor
  · rintro ⟨d,h⟩
    refine ⟨fun y => d (y.1,fun i => if i.val then y.2.1 else y.2.2),?_⟩
    exact h
  · rintro ⟨d,h⟩
    obtain ⟨dec,k⟩ := v
    refine ⟨fun y => d (y.1,dec y),?_⟩
    intro t
    change ok t (d (phase s r t,dec (phase s r t,R85CU.extra (channel s r) B t)))
    rw [k]
    exact h t

abbrev Plan (A : Type) := Σ B : Bool → Prop, InputOf B → A

def admissible (p : Plan A) :=
  (∀ i, p.1 i → pool s r i) ∧ validRule s r p.1 ∧
    ∀ t, ok t (p.2 (signal s r p.1 t))

theorem fromLocal (fallback : A) (act : Bool × Bool → KanshoK3.Reading → A)
    (safe : ∀ o t, region s r o r t → ok t (act o (mark s t.val)))
    (cost : Plan A → Budget) :
    ∃ p, admissible s r ok p ∧ ∀ q, admissible s r ok q →
      (cost p).sum ≤ (cost q).sum ∧ ¬ (cost q).better (cost p) := by
  have cover : ∀ t, ∃ o, region s r o r t := by
    intro t
    obtain ⟨o,_,h⟩ := observerCover s r t
    exact ⟨o,h⟩
  have agree : ∀ i j x y, region s r i r x → region s r j r y →
      mark s x.val = mark s y.val → act i (mark s x.val) = act j (mark s y.val) := by
    intro i j x y hi hj eq
    have e : i = j := hi.1.symm.trans ((congrArg Prod.snd eq).trans hj.1)
    rw [e,eq]
  have h := R85CU.glue (fun i => region s r i r) cover
    (fun t => mark s t.val) ok act fallback safe agree
  have v := fullPool s r
  obtain ⟨d,k⟩ := (safeIff s r ok fallback _ v).mpr
    ((R85CT.Actions.feasible (fun t : Paths s r => mark s t.val) ok fallback).mp h)
  have seed : ∃ p : Plan A, admissible s r ok p :=
    ⟨⟨pool s r,d⟩,fun _ z => z,v,k⟩
  obtain ⟨p,hp,least⟩ := R85CU.leastCost _ (fun p => (cost p).sum) seed
  refine ⟨p,hp,?_⟩
  intro q hq
  have l : (cost p).sum ≤ (cost q).sum := least q hq
  refine ⟨l,?_⟩
  unfold Budget.sum at l
  unfold Budget.better
  omega

theorem incompatible (x y : Paths s r) (eq : mark s x.val = mark s y.val)
    (block : ∀ a, ok x a → ¬ ok y a) (fallback : A) :
    ¬ ∃ p, admissible s r ok p := by
  rintro ⟨p,_,v,h⟩
  obtain ⟨a,k⟩ := (safeIff s r ok fallback _ v).mp ⟨p.2,h⟩ _ ⟨y,rfl⟩
  exact block a (k x eq) (k y rfl)
end Action

#print axioms observerCover
#print axioms liveIff
#print axioms noPhantom
#print axioms prune
#print axioms fullPool
#print axioms selfPlan
#print axioms settled
#print axioms after
#print axioms bounded
#print axioms stableRead
#print axioms changesIff
#print axioms currentOnly
#print axioms noSkip
#print axioms joint
#print axioms repair
#print axioms stableRule
#print axioms reinspection
#print axioms readBack
#print axioms earlyConflict
#print axioms phaseBlock
#print axioms safeIff
#print axioms fromLocal
#print axioms incompatible
end KanshoK5
