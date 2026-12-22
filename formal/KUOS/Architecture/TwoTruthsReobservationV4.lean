import KUOS.Architecture.TwoTruthsReobservationV3

/-! Two truths v4. Route selection after upstream validation. The v7.12
assessment returns a recommendation and does not invoke an effect.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.TwoTruthsReobservationV4
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.Architecture.TwoTruthsReobservationV2
open KUOS.Architecture.TwoTruthsReobservationV3

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 12000000

structure Grant where
  state : String
  fresh : Bool
  authorization : String
  lease : String
  actions : List String
  worlds : List String
  probe : Bool

structure Request where
  action : String
  target : String
  dependence : String
  mode : String
  witness : String
  invariant : Bool
  direct : Bool
  prohibited : Bool
  review : Bool
  evidence : Bool
  fit : Bool
  probeFit : Bool

inductive Binding where
  | exactWorld | transferred | independent | supported | mismatch | unresolved

inductive Route where
  | exactWorld | transferred | independent | eligible | probe | advisory
  | prohibit | review | evidence | renew | fresh | reconcile | replan
  deriving DecidableEq

variable (x y : Subject) (a : Request) (g : Grant)

def effectiveWorld : String :=
  if a.dependence = "none" then "WORLD_INDEPENDENT"
  else if a.target ≠ "" then a.target
  else if x.worldState = "observed" then x.worldId else "UNRESOLVED_WORLD"

def binding : Binding :=
  if a.dependence = "none" then .independent
  else if x.worldState = "observed" then
    if effectiveWorld x a = x.worldId then .exactWorld
    else if (a.mode = "certified" ∧ a.witness ≠ "") ∨
        (a.mode = "action_invariant" ∧ a.invariant = true) then .transferred
    else .mismatch
  else if a.invariant = true ∧ a.dependence ≠ "strong" then .supported
  else .unresolved

def usable : Binding → Bool
  | .mismatch | .unresolved => false
  | _ => true

def authorized : Bool :=
  decide (g.state = "valid" ∧ g.fresh = true ∧ g.authorization ≠ "" ∧ g.lease ≠ "" ∧
    ("*" ∈ g.actions ∨ a.action ∈ g.actions) ∧
    ("*" ∈ g.worlds ∨ effectiveWorld x a ∈ g.worlds))

theorem authorityIff : authorized x a g = true ↔
    g.state = "valid" ∧ g.fresh = true ∧ g.authorization ≠ "" ∧ g.lease ≠ "" ∧
    ("*" ∈ g.actions ∨ a.action ∈ g.actions) ∧
    ("*" ∈ g.worlds ∨ effectiveWorld x a ∈ g.worlds) := by
  simp only [authorized, decide_eq_true_eq]

def executionRoute (direct : Bool) (b : Binding) : Route :=
  if direct then match b with
    | .exactWorld => .exactWorld
    | .transferred | .supported => .transferred
    | _ => .independent
  else .eligible

def fallback : Route :=
  if a.direct then
    if authorized x a g then
      if usable (binding x a) then .replan
      else if g.probe && a.probeFit then .probe else .reconcile
    else .fresh
  else if g.probe && a.probeFit && !(usable (binding x a)) then .probe
  else .advisory

def selectRoute : Route :=
  if a.prohibited then .prohibit
  else if a.review then .review
  else if !a.evidence then .evidence
  else if g.state = "expired" ∨ g.state = "revoked" then .renew
  else if authorized x a g && usable (binding x a) && a.fit then
    executionRoute a.direct (binding x a)
  else fallback x a g

def candidate : Route → Bool
  | .exactWorld | .transferred | .independent | .eligible => true
  | _ => false

def assessment : Route × Bool := (selectRoute x a g, false)

theorem assessmentNoEffect : (assessment x a g).2 = false := rfl

theorem executionRouteCandidate (direct : Bool) (b : Binding) :
    candidate (executionRoute direct b) = true := by
  cases direct <;> cases b <;> rfl

theorem fallbackNoCandidate : candidate (fallback x a g) = false := by
  unfold fallback
  split_ifs <;> rfl

def Ready : Prop :=
  a.prohibited = false ∧ a.review = false ∧ a.evidence = true ∧
  authorized x a g = true ∧ usable (binding x a) = true ∧ a.fit = true

theorem candidateIff : candidate (selectRoute x a g) = true ↔ Ready x a g := by
  have valid := (authorityIff x a g).mp
  unfold selectRoute Ready
  by_cases h : g.state = "expired" ∨ g.state = "revoked"
  · have bad : authorized x a g ≠ true := by
      intro t
      have eq := (valid t).1
      rw [eq] at h
      exact (by decide : ¬ ("valid" = "expired" ∨ "valid" = "revoked")) h
    rw [if_pos h]
    split_ifs <;> simp [candidate, bad]
  · rw [if_neg h]
    simp only [apply_ite candidate, executionRouteCandidate, fallbackNoCandidate]
    cases a.prohibited <;> cases a.review <;> cases a.evidence <;>
      simp [candidate]

theorem noAutomaticAuthority (h : authorized x a g ≠ true) :
    candidate (selectRoute x a g) ≠ true :=
  fun t => h ((candidateIff x a g).mp t).2.2.2.1

theorem uncoveredWorld (h : "*" ∉ g.worlds) (k : effectiveWorld x a ∉ g.worlds) :
    candidate (selectRoute x a g) ≠ true :=
  noAutomaticAuthority x a g (fun ok =>
    ((authorityIff x a g).mp ok).2.2.2.2.2.elim h k)

theorem directProbeRequiresGrant (d : a.direct = true) (p : selectRoute x a g = .probe) :
    authorized x a g = true ∧ g.probe = true ∧ a.probeFit = true := by
  unfold selectRoute at p
  split_ifs at p
  all_goals try contradiction
  all_goals
    first
    | have h := executionRouteCandidate a.direct (binding x a)
      rw [p] at h
      cases h
    | unfold fallback at p
      rw [if_pos d] at p
      split_ifs at p <;> simp_all

noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)

/-- A proposed substitution from x to y must check y's actual world. -/
theorem etaSubstitutionIff :
    (permits (etaCompare W A hi hn c (present W A hi hn c x) (present W A hi hn c y)) = true ∧
      candidate (selectRoute (recover W A hi hn c (present W A hi hn c y)) a g) = true) ↔
    Compatible x y ∧ Ready y a g := by
  rw [recoverPresent, etaClassify, permitIff, candidateIff]

theorem reentryActionIff {n m p q : Nat}
    (l₀ l₁ : Fin (n+2) → Row) (r₀ r₁ : Fin (m+2) → Row)
    (u₁ u₂ : String) (build : String → String)
    (i : Fin (p+2) → Fin (n+2)) (hi' : Function.Surjective i)
    (j : Fin (q+2) → Fin (m+2)) (hj : Function.Surjective j) :
    ((packetGate (transported W A hi hn c i l₀) (transported W A hi hn c i l₁)
        u₁ build x.carrier = true ∧
      packetGate (transported W A hi hn c j r₀) (transported W A hi hn c j r₁)
        u₂ build y.carrier = true ∧
      permits (etaCompare W A hi hn c (present W A hi hn c x) (present W A hi hn c y)) = true) ∧
      candidate (selectRoute (recover W A hi hn c (present W A hi hn c y)) a g) = true)
    ↔ ((packetGate l₀ l₁ u₁ build x.carrier = true ∧
        packetGate r₀ r₁ u₂ build y.carrier = true ∧ Compatible x y) ∧ Ready y a g) := by
  rw [pairReentryIff x y W A hi hn c l₀ l₁ r₀ r₁ u₁ u₂ build i hi' j hj,
      recoverPresent, candidateIff]

end

def sample (id world : String) : Subject := ⟨id, stable, "K", world, "observed", "sig"⟩
def request : Request :=
  ⟨"inspect", "", "contextual", "none", "", false, true, false, false, true, true, true⟩
def localGrant : Grant := ⟨"valid", true, "auth", "lease", ["inspect"], ["A"], false⟩
def rows (i : Fin 2) : Row := ⟨(if i.val = 0 then "north" else "south"), "schema", "cert", "observed", "local", "v"⟩

theorem descentWithoutTransfer :
    packetGate rows rows "v" (fun _ => "K") "K" = true ∧
    permits (classify (sample "left" "A") (sample "right" "B")) = true ∧
    candidate (selectRoute (sample "left" "A") request localGrant) = true ∧
    authorized (sample "right" "B") request localGrant = false ∧
    selectRoute (sample "right" "B") request localGrant = .fresh := by decide

theorem advisoryProbeBoundary :
    selectRoute (sample "left" "A") {request with target := "B", direct := false}
      {localGrant with state := "absent", fresh := false, authorization := "", lease := "",
        actions := [], worlds := [], probe := true} = .probe ∧
    candidate Route.probe = false := by decide

theorem unstableBasisBoundary :
    selectRoute {(sample "left" "A") with basis := "paramartha_equivalence_held"}
      request localGrant = .exactWorld ∧
    permits (classify {(sample "left" "A") with basis := "paramartha_equivalence_held"}
      (sample "right" "A")) = false := by decide

section Witness
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)

theorem etaNoTransfer :
    let l := sample "left" "A"
    let r := sample "right" "B"
    let observed := transported W A hi hn c id rows
    (packetGate observed observed "v" (fun _ => "K") l.carrier = true ∧
     packetGate observed observed "v" (fun _ => "K") r.carrier = true ∧
     permits (etaCompare W A hi hn c (present W A hi hn c l) (present W A hi hn c r)) = true) ∧
    candidate (selectRoute l request localGrant) = true ∧
    authorized r request localGrant = false ∧ selectRoute r request localGrant = .fresh := by
  have h := descentWithoutTransfer
  refine ⟨?_, h.2.2⟩
  exact (pairReentryIff (sample "left" "A") (sample "right" "B") W A hi hn c
    rows rows rows rows "v" "v" (fun _ => "K") id Function.surjective_id
    id Function.surjective_id).mpr ⟨h.1, h.1, (permitIff _ _).mp h.2.1⟩

end Witness

#print axioms Grant
#print axioms Request
#print axioms Binding
#print axioms Route
#print axioms effectiveWorld
#print axioms binding
#print axioms usable
#print axioms authorized
#print axioms authorityIff
#print axioms executionRoute
#print axioms fallback
#print axioms selectRoute
#print axioms candidate
#print axioms assessment
#print axioms assessmentNoEffect
#print axioms executionRouteCandidate
#print axioms fallbackNoCandidate
#print axioms Ready
#print axioms candidateIff
#print axioms noAutomaticAuthority
#print axioms uncoveredWorld
#print axioms directProbeRequiresGrant
#print axioms etaSubstitutionIff
#print axioms reentryActionIff
#print axioms sample
#print axioms request
#print axioms localGrant
#print axioms rows
#print axioms descentWithoutTransfer
#print axioms advisoryProbeBoundary
#print axioms unstableBasisBoundary
#print axioms etaNoTransfer
end KUOS.Architecture.TwoTruthsReobservationV4
