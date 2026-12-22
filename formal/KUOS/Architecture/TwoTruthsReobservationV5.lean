import KUOS.Architecture.TwoTruthsReobservationV4

/-! Two truths v5. One read-only refresh for a validated pair.
Probe and execution eligibility are proposed filters on v4 recommendations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.TwoTruthsReobservationV5
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.Architecture.TwoTruthsReobservationV2
open KUOS.Architecture.TwoTruthsReobservationV3

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 12000000
open KUOS.Architecture.TwoTruthsReobservationV4

variable (x y : Subject) (a : Request) (g : Grant)

def heldBasis := "paramartha_equivalence_held"

def unresolvedWorld : RelationCode → Bool
  | .unresolved => true
  | _ => false

def retryPair (validated spent : Bool) : Bool :=
  decide (validated = true ∧ spent = false ∧
    (x.basis = heldBasis ∨ y.basis = heldBasis ∨
      (unresolvedWorld (classify x y) = true ∧
       (x.worldState = "held" ∨ y.worldState = "held"))))

theorem retryIff (validated spent : Bool) :
    retryPair x y validated spent = true ↔
    validated = true ∧ spent = false ∧
    (x.basis = heldBasis ∨ y.basis = heldBasis ∨
      (unresolvedWorld (classify x y) = true ∧
       (x.worldState = "held" ∨ y.worldState = "held"))) := by
  simp only [retryPair, decide_eq_true_eq]

theorem retryOnce (validated : Bool) : retryPair x y validated true ≠ true :=
  fun h => Bool.noConfusion ((retryIff x y validated true).mp h).2.1

theorem refutationStopsRetry (validated spent : Bool)
    (h : meaning (classify x y) = some false) : retryPair x y validated spent ≠ true := by
  obtain ⟨⟨hx, hy⟩, ne⟩ := (refutedIff x y).mp h
  intro hr
  have t := ((retryIff x y validated spent).mp hr).2.2
  have diff : stable ≠ heldBasis := by decide
  rw [classify, if_pos ⟨hx, hy⟩, if_neg ne, hx, hy] at t
  exact t.elim diff (fun k => k.elim diff (fun u => Bool.noConfusion u.1))

def probeEligible : Bool :=
  decide (a.direct = true ∧ selectRoute x a g = .probe ∧
    authorized x a g = true ∧ g.probe = true ∧ a.probeFit = true)

theorem probeIff : probeEligible x a g = true ↔
    a.direct = true ∧ selectRoute x a g = .probe := by
  simp only [probeEligible, decide_eq_true_eq]
  exact ⟨fun h => ⟨h.1, h.2.1⟩, fun h => ⟨h.1, h.2, directProbeRequiresGrant x a g h.1 h.2⟩⟩

def executionEligible : Bool :=
  decide (x.basis = stable ∧ a.direct = true ∧ candidate (selectRoute x a g) = true)

theorem executionIff : executionEligible x a g = true ↔
    x.basis = stable ∧ a.direct = true ∧ Ready x a g := by
  simp only [executionEligible, decide_eq_true_eq, candidateIff]

theorem neitherWithoutAuthority (h : authorized x a g ≠ true) :
    probeEligible x a g ≠ true ∧ executionEligible x a g ≠ true := by
  constructor
  · intro hp
    obtain ⟨d, p⟩ := (probeIff x a g).mp hp
    exact h (directProbeRequiresGrant x a g d p).1
  · intro he
    exact h ((executionIff x a g).mp he).2.2.2.2.2.1

theorem exclusive (p : probeEligible x a g = true) : executionEligible x a g ≠ true := by
  intro e
  have t := (candidateIff x a g).mpr ((executionIff x a g).mp e).2.2
  rw [((probeIff x a g).mp p).2] at t
  cases t

theorem unstableNoExecution (h : x.basis ≠ stable) : executionEligible x a g ≠ true :=
  fun e => h ((executionIff x a g).mp e).1

theorem heldProbeWitness :
    let l := {(sample "left" "A") with basis := heldBasis}
    let r := {(sample "right" "B") with basis := obstruction}
    let b := {request with target := "B"}
    let k := {localGrant with worlds := ["B"], probe := true}
    classify l r = .obstructed ∧ retryPair l r true false = true ∧
    probeEligible l b k = true ∧ executionEligible l b k = false ∧
    permits (classify l r) = false := by
  refine ⟨rfl, ?_⟩
  decide

theorem heldCandidateBoundary :
    let l := {(sample "left" "A") with basis := heldBasis}
    candidate (selectRoute l request localGrant) = true ∧
    executionEligible l request localGrant ≠ true := by
  refine ⟨?_, unstableNoExecution _ _ _ (by decide)⟩
  exact (congrArg candidate unstableBasisBoundary.1).trans rfl

theorem advisoryBoundary :
    let b := {request with target := "B", direct := false}
    let k := {localGrant with state := "absent", fresh := false, authorization := "",
      lease := "", actions := [], worlds := [], probe := true}
    selectRoute (sample "left" "A") b k = .probe ∧
    probeEligible (sample "left" "A") b k = false :=
  ⟨advisoryProbeBoundary.1, by decide⟩

noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)

theorem etaRetry (validated spent : Bool) :
    retryPair (recover W A hi hn c (present W A hi hn c x))
      (recover W A hi hn c (present W A hi hn c y)) validated spent =
    retryPair x y validated spent := by
  rw [recoverPresent, recoverPresent]

theorem reentryExecutionIff {n m p q : Nat}
    (l₀ l₁ : Fin (n+2) → Row) (r₀ r₁ : Fin (m+2) → Row)
    (u₁ u₂ : String) (build : String → String)
    (i : Fin (p+2) → Fin (n+2)) (hi' : Function.Surjective i)
    (j : Fin (q+2) → Fin (m+2)) (hj : Function.Surjective j) :
    ((packetGate (transported W A hi hn c i l₀) (transported W A hi hn c i l₁)
        u₁ build x.carrier = true ∧
      packetGate (transported W A hi hn c j r₀) (transported W A hi hn c j r₁)
        u₂ build y.carrier = true ∧
      permits (etaCompare W A hi hn c (present W A hi hn c x) (present W A hi hn c y)) = true) ∧
      executionEligible (recover W A hi hn c (present W A hi hn c y)) a g = true)
    ↔ ((packetGate l₀ l₁ u₁ build x.carrier = true ∧
        packetGate r₀ r₁ u₂ build y.carrier = true ∧ Compatible x y) ∧ Ready y a g) ∧ a.direct = true := by
  have h := reentryActionIff x y a g W A hi hn c l₀ l₁ r₀ r₁ u₁ u₂ build i hi' j hj
  rw [recoverPresent] at h ⊢
  constructor
  · rintro ⟨pre, ex⟩
    obtain ⟨_, d, ready⟩ := (executionIff y a g).mp ex
    exact ⟨h.mp ⟨pre, (candidateIff y a g).mpr ready⟩, d⟩
  · rintro ⟨ok, d⟩
    exact ⟨(h.mpr ok).1, (executionIff y a g).mpr ⟨ok.1.2.2.1.2, d, ok.2⟩⟩

end

#print axioms heldBasis
#print axioms unresolvedWorld
#print axioms retryPair
#print axioms retryIff
#print axioms retryOnce
#print axioms refutationStopsRetry
#print axioms probeEligible
#print axioms probeIff
#print axioms executionEligible
#print axioms executionIff
#print axioms neitherWithoutAuthority
#print axioms exclusive
#print axioms unstableNoExecution
#print axioms heldProbeWitness
#print axioms heldCandidateBoundary
#print axioms advisoryBoundary
#print axioms etaRetry
#print axioms reentryExecutionIff
end KUOS.Architecture.TwoTruthsReobservationV5
