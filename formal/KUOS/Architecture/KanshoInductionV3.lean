import KUOS.Architecture.KanshoDeadlineV2

/-! Empirical transitions, protective judgements and persistent observation languages.
A row records (next reading, continuation). Missing data are not negative facts
about the world. The scope of decoding is the observed incidence relation. -/
namespace KUOS.Architecture.KanshoInductionV3
open KUOS.Architecture.KanshoDeadlineV2
open KUOS.Architecture.MandalaInclusionV1
open KUOS.Architecture.QiC60SharedEdgeV7127
open Filter Topology Set
set_option autoImplicit false
set_option maxHeartbeats 3000000

variable {X N R I V Z : Type}

/-- A learned successor is supported by an actual trace. -/
theorem edgeWitness (log : X → Set (N × R)) (x : X) (n : N) :
    n ∈ Prod.fst '' log x ↔ ∃ r, (n,r) ∈ log x := by
  constructor
  · rintro ⟨⟨m,r⟩,h,e⟩
    change m = n at e
    subst m
    exact ⟨r,h⟩
  · rintro ⟨r,h⟩
    exact ⟨(n,r),h,rfl⟩

/-- Empirical membership questions generate precisely the distinctions that
any judgement retaining all observed responses must protect. -/
theorem generatedJudgement (log : X → Set (N × R)) (judge : X → Z) :
    (∀ x y, judge x = judge y → log x = log y) ↔
    (∀ q : N × R, ∀ x y, judge x = judge y → (q ∈ log x ↔ q ∈ log y)) := by
  constructor
  · intro h q x y e
    rw [h x y e]
  · intro h x y e
    exact Set.ext (fun q => h q x y e)

/-- Lift the previous deterministic result to all incidences. A shared
successor is needed, not equality of entire successor sets. -/
theorem overlapIff (log : X → Set (N × R)) (view : X → V)
    (read : I → X → Bool) (bank : Set I) :
    (∀ x y, view x = view y → (∃ n, n ∈ Prod.fst '' log x ∧ n ∈ Prod.fst '' log y) →
      log x ≠ log y → ∃ i ∈ bank, read i x ≠ read i y) ↔
    (∀ x y, view x = view y → (∃ n, n ∈ Prod.fst '' log x ∧ n ∈ Prod.fst '' log y) →
      (∀ i ∈ bank, read i x = read i y) → log x = log y) := by
  let D := {p : X × N // p.2 ∈ Prod.fst '' log p.1}
  have h := deadlineIff (fun p : D => view p.val.1) (fun p => p.val.2)
    (fun p => log p.val.1) (fun i p => read i p.val.1) bank
  constructor
  · rintro sep x y v ⟨n,hx,hy⟩ same
    refine h.mp ?_ ⟨(x,n),hx⟩ ⟨(y,n),hy⟩ v rfl same
    intro a b eq en ne
    exact sep _ _ eq ⟨_,a.property,(show a.val.2 ∈ Prod.fst '' log b.val.1 from by rw [en]; exact b.property)⟩ ne
  · rintro unique x y v ⟨n,hx,hy⟩ ne
    refine h.mpr ?_ ⟨(x,n),hx⟩ ⟨(y,n),hy⟩ v rfl ne
    intro a b eq en same
    exact unique _ _ eq ⟨_,a.property,(show a.val.2 ∈ Prod.fst '' log b.val.1 from by rw [en]; exact b.property)⟩ same

/-- If a pair shares a possible next reading and disagrees on a measured
counter, an extra threshold is available even outside the old dictionary. -/
theorem induceWitness (f : I → X → ℕ) (old : Set (I × ℕ)) (x y : X)
    (same : ∀ p ∈ old, decide (p.2 ≤ f p.1 x) = decide (p.2 ≤ f p.1 y))
    (diff : ∃ i, f i x ≠ f i y) :
    ∃ p : I × ℕ, p ∉ old ∧ decide (p.2 ≤ f p.1 x) ≠ decide (p.2 ≤ f p.1 y) := by
  obtain ⟨i,k,d⟩ := (cutComplete f x y).mp diff
  exact ⟨(i,k),fun h => d (same (i,k) h),d⟩

/-- A previous distinction survives arbitrary new inputs whenever the old
reading is still available. No training distribution occurs here. -/
theorem unseenRetention (read : I → X → Bool) (old : Set I) (fresh : I)
    (adapt : Z → X) (x y : Z)
    (hit : ∃ i ∈ old, read i (adapt x) ≠ read i (adapt y)) :
    ∃ i ∈ insert fresh old, read i (adapt x) ≠ read i (adapt y) :=
  conservativeUpdate read old fresh _ _ hit

/-- Even observations with different encodings transfer if old bits can be
recovered. Tests are evaluated on the new domain. -/
theorem transferGuard (old : X → V) (new : X → Z) (decode : Z → V)
    (law : ∀ x, decode (new x) = old x) (x y : X) (d : old x ≠ old y) :
    new x ≠ new y := by
  intro e
  exact d ((law x).symm.trans ((congrArg decode e).trans (law y)))

/-- The budgeted search always has the old code as a feasible fallback. -/
theorem incumbent (read : I → X → Bool) (old : Finset I) (bank : Finset I)
    (inc : old ⊆ bank) (budget : ℕ) (fits : old.card ≤ budget) :
    ∃ s : Finset I, s ⊆ bank ∧ s.card ≤ budget ∧
      ∀ x y, (∃ i ∈ old, read i x ≠ read i y) → ∃ i ∈ s, read i x ≠ read i y :=
  ⟨old,inc,fits,fun _ _ h => h⟩

/-- One further observation can erase the difference of unversioned sets. -/
theorem unionLoss (a : R) : (∅ : Set R) ≠ {a} ∧
    (∅ : Set R) ∪ {a} = ({a} : Set R) ∪ {a} := by
  constructor
  · intro h
    have m : a ∈ (∅ : Set R) := h.symm ▸ (show a ∈ ({a} : Set R) from rfl)
    exact m
  · simp

theorem versionGuard (past : X → V) (now : X → Z) (x y : X)
    (d : past x ≠ past y) : (past x,now x) ≠ (past y,now y) :=
  transferGuard past (fun t => (past t,now t)) Prod.fst (fun _ => rfl) x y d

/-- Identical training profiles cannot identify which unseen edge will occur. -/
theorem unknownEdgeNoGo (history : I → Bool) :
    ¬ ∃ d : (I → Bool) → Bool, ∀ b : Bool, d history = b := by
  exact (hiddenNoGo (fun i (_ : Bool) => history i) false true
    (fun _ => rfl) (by decide)).2

theorem finiteRepair {D : Type} (left right : D → X) (read : I → X → Bool)
    (pick : Finset D → I)
    (gain : ∀ s : Finset D, s ≠ ∅ →
      ∃ p ∈ s, read (pick s) (left p) ≠ read (pick s) (right p))
    (s : Finset D) :
    let drop := fun t : Finset D =>
      t.filter (fun p => read (pick t) (left p) = read (pick t) (right p))
    NoTrap drop {∅} ∧ ∃ k ≤ s.card, drop^[k] s = ∅ :=
  synthesisBound left right read pick gain s

theorem deferSample [Finite X] (read : X → ℝ → R) {T U : ℝ} (lt : T < U)
    (sep : ∀ i j, i ≠ j → ∀ t ∈ Ioo T U,
      ∀ᶠ s in 𝓝[≠] t, read i s ≠ read j s) :
    ∃ s ∈ Ioo T U, Function.Injective (fun i => read i s) :=
  (safeWindow read lt sep).2 T U le_rfl lt le_rfl

local notation "St" => Option (ZMod 5)
theorem physicalGain (i : Bool) (count : St → ℕ) (d : count none ≠ count (some 3)) :
    ∃ k : ℕ, ∃ x y : St, SelectedV7127Phase x = SelectedV7127Phase y ∧
      SelectedV7127Split x i = SelectedV7127Split y i ∧
      decide (k ≤ count x) ≠ decide (k ≤ count y) := by
  obtain ⟨k,inj⟩ := c60Synthesize count d
  obtain ⟨x,y,ne,eq,h⟩ := (c60Deadline i).1
  exact ⟨k,x,y,eq,h [],fun e => ne (inj (Prod.ext eq e))⟩

open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.Architecture.TwoTruthsReobservationV2
open KUOS.Architecture.TwoTruthsReobservationV3


open KUOS.Architecture.TwoTruthsReobservationV4
open KUOS.Architecture.TwoTruthsReobservationV5
noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)


theorem spentGuard (x y : Subject) (valid : Bool) :
    retryPair (recover W A hi hn c (present W A hi hn c x))
      (recover W A hi hn c (present W A hi hn c y)) valid true ≠ true :=
  (retryTransport W A hi hn c x y valid true).2
end

#print axioms edgeWitness
#print axioms generatedJudgement
#print axioms overlapIff
#print axioms induceWitness
#print axioms unseenRetention
#print axioms transferGuard
#print axioms incumbent
#print axioms unionLoss
#print axioms versionGuard
#print axioms unknownEdgeNoGo
#print axioms finiteRepair
#print axioms deferSample
#print axioms physicalGain
#print axioms spentGuard
end KUOS.Architecture.KanshoInductionV3
