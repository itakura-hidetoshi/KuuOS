import KUOS.Architecture.TwoTruthsReobservationV5

/-! Two truths v7. A read-only control model for one scoped substitution.
Read and context validation are external inputs. Eligibility dispatches no effect.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.TwoTruthsReobservationV7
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
open KUOS.Architecture.TwoTruthsReobservationV5

inductive ResultCode where
  | denied | invalid | failedDescent | incompatible | noGrant | eligible

inductive Phase where
  | admission | baseline | refresh | descent | comparison | recheck | halt (reason : ResultCode)

structure Gates where
  admitted : Bool
  validated : Bool
  retry : Bool
  contextOK : Bool
  descended : Bool
  compatible : Bool
  qualified : Bool

variable (b : Gates)

def tick : Phase → Phase
  | .admission => if b.admitted then .baseline else .halt .denied
  | .baseline => if b.validated then
      (if b.retry then .refresh else .descent) else .halt .invalid
  | .refresh => .descent
  | .descent => if b.contextOK then
      (if b.descended then .comparison else .halt .failedDescent) else .halt .invalid
  | .comparison => if b.compatible then .recheck else .halt .incompatible
  | .recheck => if b.qualified then .halt .eligible else .halt .noGrant
  | .halt r => .halt r

def remaining : Phase → Nat
  | .admission => 6
  | .baseline => 5
  | .refresh => 4
  | .descent => 3
  | .comparison => 2
  | .recheck => 1
  | .halt _ => 0

def run : Nat → Phase → Phase
  | 0, s => s
  | n+1, s => run n (tick b s)

theorem decreases (s : Phase) : remaining (tick b s) ≤ remaining s - 1 := by
  cases s <;> simp only [tick]
  all_goals first | decide | split_ifs <;> decide

theorem fuelBound (n : Nat) (s : Phase) :
    remaining (run b n s) ≤ remaining s - n := by
  induction n generalizing s with
  | zero => exact Nat.le_refl _
  | succ n ih =>
    rw [run]
    have h := ih (tick b s)
    have k := decreases b s
    omega

theorem terminates (s : Phase) : ∃ r, run b 6 s = .halt r := by
  have h := fuelBound b 6 s
  have k : remaining s ≤ 6 := by cases s <;> decide
  have z : remaining (run b 6 s) = 0 := by omega
  generalize run b 6 s = p at z ⊢
  cases p <;> first | exact ⟨_, rfl⟩ | cases z

theorem absorbing (n : Nat) (r : ResultCode) : run b n (.halt r) = .halt r := by
  induction n with
  | zero => rfl
  | succ n ih => exact ih

theorem refreshNeverReturns (n : Nat) : run b (n+1) .refresh ≠ .refresh := by
  intro h
  have k := fuelBound b (n+1) .refresh
  rw [h] at k
  simp only [remaining] at k
  omega

theorem appendRun (m n : Nat) (s : Phase) :
    run b (m+n) s = run b n (run b m s) := by
  induction m generalizing s with
  | zero => rw [Nat.zero_add, run]
  | succ m ih => rw [Nat.succ_add, run, run b (m+1), ih]

theorem atMostOneRefresh (i j : Nat)
    (hi : run b i .admission = .refresh) (hj : run b j .admission = .refresh)
    (lt : i < j) : False := by
  rw [show j = i + ((j-i-1)+1) by omega, appendRun, hi] at hj
  exact refreshNeverReturns b _ hj

theorem acceptedIff :
    run b 6 .admission = .halt .eligible ↔
    b.admitted = true ∧ b.validated = true ∧ b.contextOK = true ∧
    (b.descended = true ∧ b.compatible = true) ∧ b.qualified = true := by
  by_cases h : b.admitted = true
  · by_cases v : b.validated = true
    · by_cases k : b.contextOK = true
      · by_cases d : b.descended = true
        · by_cases c : b.compatible = true
          · cases r : b.retry <;> cases q : b.qualified <;> simp [run, tick, h, v, k, d, c, r, q]
          · cases r : b.retry <;> simp [run, tick, h, v, k, d, c, r]
        · cases r : b.retry <;> simp [run, tick, h, v, k, d, r]
      · cases r : b.retry <;> simp [run, tick, h, v, k, r]
    · simp [run, tick, h, v]
  · simp [run, tick, h]

theorem anyPrefixSafe (n : Nat) (h : run b n .admission = .halt .eligible) :
    run b 6 .admission = .halt .eligible := by
  obtain ⟨r, hr⟩ := terminates b .admission
  have e : run b (6+n) .admission = .halt .eligible := by
    rw [Nat.add_comm, appendRun, h, absorbing]
  rw [appendRun, hr, absorbing] at e
  exact hr.trans e

structure Inquiry where
  left : Subject
  right : Subject
  observedLeft : Subject
  observedRight : Subject
  requestData : Request
  initialGrant : Grant
  currentGrant : Grant
  validated : Bool
  contextOK : Bool

variable (t : Inquiry)

def retry : Bool := retryPair t.left t.right t.validated false
def finalLeft : Subject := if retry t then t.observedLeft else t.left
def finalRight : Subject := if retry t then t.observedRight else t.right

def admitted : Bool :=
  probeEligible t.right t.requestData t.initialGrant ||
  executionEligible t.right t.requestData t.initialGrant

def gates (descended : Bool) : Gates :=
  ⟨admitted t, t.validated, retry t, t.contextOK, descended,
    permits (classify (finalLeft t) (finalRight t)),
    executionEligible (finalRight t) t.requestData t.currentGrant⟩

variable (d : Bool)

theorem refreshIff :
    run (gates t d) 2 .admission = .refresh ↔
    admitted t = true ∧ retry t = true := by
  have hv : retry t = true → t.validated = true :=
    fun h => ((retryIff t.left t.right t.validated false).mp h).1
  cases a : admitted t
  · simp [run, tick, gates, a]
  · by_cases h : retry t = true
    · have k := hv h
      simp [run, tick, gates, a, k, h]
    · cases v : t.validated
      · simp [run, tick, gates, a, v]
      · simp [run, tick, gates, a, v, h]

theorem refutationNoRefresh (h : meaning (classify t.left t.right) = some false) :
    retry t ≠ true ∧ finalLeft t = t.left ∧ finalRight t = t.right := by
  have k : retry t ≠ true := refutationStopsRetry _ _ _ _ h
  exact ⟨k, if_neg k, if_neg k⟩

theorem eligibilityIff :
    run (gates t d) 6 .admission = .halt .eligible ↔
    admitted t = true ∧ t.validated = true ∧ t.contextOK = true ∧
    (d = true ∧ Compatible (finalLeft t) (finalRight t)) ∧
    ((finalRight t).basis = stable ∧ t.requestData.direct = true ∧
      Ready (finalRight t) t.requestData t.currentGrant) := by
  rw [acceptedIff]
  simp only [gates, permitIff, executionIff]

theorem safety (n : Nat) (h : run (gates t d) n .admission = .halt .eligible) :
    authorized t.right t.requestData t.initialGrant = true ∧
    authorized (finalRight t) t.requestData t.currentGrant = true ∧
    d = true ∧ Compatible (finalLeft t) (finalRight t) ∧
    (assessment (finalRight t) t.requestData t.currentGrant).2 = false := by
  obtain ⟨a, _, _, ⟨hd, hc⟩, _, _, ready⟩ :=
    (eligibilityIff t d).mp (anyPrefixSafe _ _ h)
  refine ⟨?_, ready.2.2.2.1, hd, hc, assessmentNoEffect _ _ _⟩
  by_contra bad
  obtain ⟨hp, he⟩ := neitherWithoutAuthority _ _ _ bad
  simp [admitted, hp, he] at a

theorem staleVeto (n : Nat) (h : t.currentGrant.fresh = false) :
    run (gates t d) n .admission ≠ .halt .eligible := by
  intro ok
  have fresh := ((authorityIff _ _ _).mp (safety t d n ok).2.1).2.1
  rw [h] at fresh
  cases fresh

theorem successfulRefresh :
    let s := {(sample "right" "A") with basis := heldBasis, worldState := "held"}
    let a := {request with target := "A"}
    let g := {localGrant with probe := true}
    let q : Inquiry := ⟨sample "left" "A", s, sample "left" "A", sample "right" "A",
      a, g, localGrant, true, true⟩
    run (gates q true) 2 .admission = .refresh ∧
    run (gates q true) 6 .admission = .halt .eligible ∧
    run (gates q false) 6 .admission = .halt .failedDescent ∧
    run (gates {q with currentGrant := {localGrant with fresh := false}} true)
      6 .admission = .halt .noGrant := by
  exact ⟨rfl, rfl, rfl, rfl⟩

noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)

theorem etaRefreshIff :
    run (gates t d) 2 .admission = .refresh ↔
    admitted t = true ∧ retryPair
      (recover W A hi hn c (present W A hi hn c t.left))
      (recover W A hi hn c (present W A hi hn c t.right)) t.validated false = true := by
  rw [etaRetry]
  exact refreshIff t d

theorem etaSafetyIff {n m p q : Nat}
    (l₀ l₁ : Fin (n+2) → Row) (r₀ r₁ : Fin (m+2) → Row)
    (u₁ u₂ : String) (build : String → String)
    (i : Fin (p+2) → Fin (n+2)) (hi' : Function.Surjective i)
    (j : Fin (q+2) → Fin (m+2)) (hj : Function.Surjective j) :
    let x := finalLeft t
    let y := finalRight t
    let leftGate := packetGate (transported W A hi hn c i l₀) (transported W A hi hn c i l₁)
      u₁ build x.carrier
    let rightGate := packetGate (transported W A hi hn c j r₀) (transported W A hi hn c j r₁)
      u₂ build y.carrier
    let machine := {gates t (leftGate && rightGate) with
      compatible := permits (etaCompare W A hi hn c (present W A hi hn c x) (present W A hi hn c y))
      qualified := executionEligible (recover W A hi hn c (present W A hi hn c y))
        t.requestData t.currentGrant}
    run machine 6 .admission = .halt .eligible ↔
      admitted t = true ∧ t.validated = true ∧ t.contextOK = true ∧
      ((packetGate l₀ l₁ u₁ build x.carrier = true ∧
        packetGate r₀ r₁ u₂ build y.carrier = true ∧ Compatible x y) ∧
        Ready y t.requestData t.currentGrant) ∧ t.requestData.direct = true := by
  dsimp only
  rw [acceptedIff]
  have h := reentryExecutionIff (finalLeft t) (finalRight t) t.requestData t.currentGrant
    W A hi hn c l₀ l₁ r₀ r₁ u₁ u₂ build i hi' j hj
  rw [← h]
  simp only [gates, Bool.and_eq_true, and_assoc]

end

#print axioms ResultCode
#print axioms Phase
#print axioms Gates
#print axioms tick
#print axioms remaining
#print axioms run
#print axioms decreases
#print axioms fuelBound
#print axioms terminates
#print axioms absorbing
#print axioms refreshNeverReturns
#print axioms appendRun
#print axioms atMostOneRefresh
#print axioms acceptedIff
#print axioms anyPrefixSafe
#print axioms Inquiry
#print axioms retry
#print axioms finalLeft
#print axioms finalRight
#print axioms admitted
#print axioms gates
#print axioms refreshIff
#print axioms refutationNoRefresh
#print axioms eligibilityIff
#print axioms safety
#print axioms staleVeto
#print axioms successfulRefresh
#print axioms etaRefreshIff
#print axioms etaSafetyIff
end KUOS.Architecture.TwoTruthsReobservationV7
