import KUOS.Architecture.TwoTruthsReobservationV8

/-! Two truths v9. Asynchronous service within one versioned batch.
An update invalidates the epoch. An observed cancellation cannot be undone in it.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.TwoTruthsReobservationV9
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
open KUOS.Architecture.TwoTruthsReobservationV7
open KUOS.Architecture.TwoTruthsReobservationV8

/-- Each slot may contain service, response, update and cancellation together.
A response must already be authenticated for this batch. -/
structure Schedule (n : Nat) where
  service : Fin n → Nat → Bool
  response : Nat → Bool
  changed : Nat → Bool
  revoked : Fin n → Nat → Bool

def seen (f : Nat → Bool) : Nat → Bool
  | 0 => false
  | t+1 => seen f t || f t

theorem seenIff (f : Nat → Bool) (t : Nat) :
    seen f t = true ↔ ∃ u < t, f u = true := by
  induction t with
  | zero => simp [seen]
  | succ t ih =>
    rw [seen, Bool.or_eq_true, ih]
    constructor
    · rintro (⟨u, hu, h⟩ | h)
      · exact ⟨u, by omega, h⟩
      · exact ⟨t, by omega, h⟩
    · rintro ⟨u, hu, h⟩
      by_cases e : u = t
      · exact Or.inr (e ▸ h)
      · exact Or.inl ⟨u, by omega, h⟩

variable {m n : Nat} (b : Batch m n) (s : Schedule n) (i : Fin n)

/-- A worker cannot leave the refresh phase before the shared response.
The barrier is conservative even for a worker already denied admission. -/
def clock : Nat → Nat
  | 0 => 0
  | t+1 =>
    let k := clock t
    if s.service i t = true ∧ (k ≠ 2 ∨ sharedRead b = false ∨ seen s.response (t+1) = true)
    then k+1 else k

def clean (t : Nat) : Bool :=
  !(seen s.changed t || seen (s.revoked i) t)

/-- At the cut after t slots, invalidation takes precedence over eligibility. -/
def phaseAt (t : Nat) : Phase :=
  if clean s i t then state b i (clock b s i t) else .halt .invalid

theorem clockMono : Monotone (clock b s i) := by
  apply monotone_nat_of_le_succ
  intro t
  simp only [clock]
  split <;> omega

theorem noResponseBound (t : Nat) (h : sharedRead b = true)
    (missing : seen s.response t = false) : clock b s i t ≤ 2 := by
  induction t with
  | zero => exact Nat.zero_le _
  | succ t ih =>
    have prev : seen s.response t = false := by
      rw [seen] at missing
      cases e : seen s.response t
      · rfl
      · rw [e] at missing
        cases missing
    have k := ih prev
    simp only [clock]
    split
    · next ok =>
        have ne : clock b s i t ≠ 2 := by
          rcases ok.2 with u | u | u
          · exact u
          · rw [h] at u
            cases u
          · rw [missing] at u
            cases u
        omega
    · exact k

theorem noEarlyEligibility (k : Nat) (h : k ≤ 2) :
    state b i k ≠ .halt .eligible := by
  have cut : k = 0 ∨ k = 1 ∨ k = 2 := by omega
  rcases cut with rfl | rfl | rfl
  · intro e
    cases e
  · cases a : (lane b i).admitted <;> simp [state, run, tick, a]
  · cases a : (lane b i).admitted
    · simp [state, run, tick, a]
    · cases v : (lane b i).validated
      · simp [state, run, tick, a, v]
      · cases r : (lane b i).retry <;> simp [state, run, tick, a, v, r]

theorem cleanIff (t : Nat) :
    clean s i t = true ↔ ∀ u < t, s.changed u ≠ true ∧ s.revoked i u ≠ true := by
  have seenFalse (f : Nat → Bool) : seen f t = false ↔ ¬ ∃ u < t, f u = true := by
    rw [← seenIff]
    cases seen f t <;> decide
  have aux (x y : Bool) : (!(x || y)) = true ↔ x = false ∧ y = false := by
    cases x <;> cases y <;> decide
  rw [clean, aux, seenFalse, seenFalse]
  constructor
  · exact fun h u hu => ⟨fun e => h.1 ⟨u, hu, e⟩, fun e => h.2 ⟨u, hu, e⟩⟩
  · intro h
    exact ⟨fun ⟨u, hu, e⟩ => (h u hu).1 e, fun ⟨u, hu, e⟩ => (h u hu).2 e⟩

theorem invalidationWins (u t : Nat) (lt : u < t)
    (event : s.changed u = true ∨ s.revoked i u = true) :
    phaseAt b s i t = .halt .invalid := by
  have bad : clean s i t ≠ true := by
    intro h
    have x := (cleanIff s i t).mp h u lt
    exact event.elim x.1 x.2
  exact if_neg bad

theorem asyncSafety (t : Nat) (ok : phaseAt b s i t = .halt .eligible) :
    (∀ u < t, s.changed u ≠ true ∧ s.revoked i u ≠ true) ∧
    (sharedRead b = true → ∃ u < t, s.response u = true) ∧
    authorized (b.before (b.target i)) (b.action i) (b.initial i) = true ∧
    authorized (snapshot b (b.target i)) (b.action i) (b.current i) = true ∧
    b.validated = true ∧ b.contextOK = true ∧
    (∀ u : Fin m, (snapshot b u).subjectId = (b.before u).subjectId) ∧
    b.descent i = true ∧ Compatible (snapshot b (b.source i)) (snapshot b (b.target i)) ∧
    (assessment (snapshot b (b.target i)) (b.action i) (b.current i)).2 = false := by
  unfold phaseAt at ok
  split at ok
  · next h =>
      refine ⟨(cleanIff s i t).mp h, ?_, batchSafety b i _ ok⟩
      intro r
      rw [← seenIff]
      cases e : seen s.response t
      · exact False.elim (noEarlyEligibility b i _ (noResponseBound b s i t r e) ok)
      · rfl
  · cases ok

def Fair : Prop := ∀ t : Nat, ∃ u ≥ t, s.service i u = true

def Responsive : Prop := sharedRead b = true → ∃ u, s.response u = true

theorem reaches (fair : Fair s i) (reply : Responsive b s) (k : Nat) :
    ∃ t, k ≤ clock b s i t := by
  have ready : ∃ a : Nat, ∀ u ≥ a, sharedRead b = false ∨ seen s.response (u+1) = true := by
    cases h : sharedRead b
    · exact ⟨0, fun _ _ => Or.inl rfl⟩
    · obtain ⟨a, ha⟩ := reply h
      exact ⟨a, fun u hu => Or.inr ((seenIff _ _).mpr ⟨a, by omega, ha⟩)⟩
  obtain ⟨a, ha⟩ := ready
  induction k with
  | zero => exact ⟨0, Nat.zero_le _⟩
  | succ k ih =>
    obtain ⟨t, ht⟩ := ih
    obtain ⟨u, hu, step⟩ := fair (max a t)
    have le := ht.trans (clockMono b s i (show t ≤ u by omega))
    refine ⟨u+1, ?_⟩
    simp only [clock]
    rw [if_pos ⟨step, Or.inr (ha u (by omega))⟩]
    omega

theorem terminalAfterSix (t : Nat) (h : 6 ≤ clock b s i t) :
    ∃ r, phaseAt b s i t = .halt r := by
  obtain ⟨r, hr⟩ := batchTermination b i
  unfold phaseAt
  split
  · exact ⟨r, by rw [show clock b s i t = 6 + (clock b s i t - 6) by omega, hr]⟩
  · exact ⟨.invalid, rfl⟩

theorem eventualDecision (fair : Fair s i) (reply : Responsive b s) :
    ∃ t, ∀ u ≥ t, ∃ r, phaseAt b s i u = .halt r := by
  obtain ⟨t, ht⟩ := reaches b s i fair reply 6
  exact ⟨t, fun u hu => terminalAfterSix b s i u (ht.trans (clockMono b s i hu))⟩

theorem stableOutcome (fair : Fair s i) (reply : Responsive b s) :
    ∃ t r, ∀ u ≥ t, phaseAt b s i u = .halt r := by
  by_cases bad : ∃ v, s.changed v = true ∨ s.revoked i v = true
  · obtain ⟨v, hv⟩ := bad
    exact ⟨v+1, .invalid, fun u hu => invalidationWins b s i v u hu hv⟩
  · obtain ⟨t, ht⟩ := reaches b s i fair reply 6
    obtain ⟨r, hr⟩ := batchTermination b i
    refine ⟨t, r, ?_⟩
    intro u hu
    have h := ht.trans (clockMono b s i hu)
    have clear : clean s i u = true := (cleanIff s i u).mpr
      (fun v _ => ⟨fun e => bad ⟨v, Or.inl e⟩, fun e => bad ⟨v, Or.inr e⟩⟩)
    rw [phaseAt, if_pos clear, show clock b s i u = 6 + (clock b s i u - 6) by omega, hr]

theorem batchStabilizes (fair : ∀ j, Fair s j) (reply : Responsive b s) :
    ∃ t, ∀ j : Fin n, ∃ r, ∀ u ≥ t, phaseAt b s j u = .halt r := by
  classical
  choose times results h using fun j => stableOutcome b s j (fair j) reply
  refine ⟨Finset.univ.sup times, fun j => ⟨results j, fun u hu => h j u ?_⟩⟩
  exact (Finset.le_sup (f := times) (Finset.mem_univ j)).trans hu

def frozen : Schedule 3 :=
  ⟨fun _ _ => true, fun _ => false, fun _ => false, fun _ _ => false⟩

theorem missingReplyStalls (t : Nat) : phaseAt mixed frozen 0 (2+t) = .refresh := by
  have absent (u : Nat) : seen frozen.response u = false := by
    induction u with
    | zero => rfl
    | succ u ih => rw [seen, ih]; rfl
  have upper := noResponseBound mixed frozen 0 (2+t) mixedWitness.1 (absent _)
  have lower := clockMono mixed frozen 0 (show 2 ≤ 2+t by omega)
  have e : clock mixed frozen 0 2 = 2 := rfl
  have clear : clean frozen 0 (2+t) = true :=
    (cleanIff _ _ _).mpr (fun _ _ => ⟨fun h => Bool.noConfusion h, fun h => Bool.noConfusion h⟩)
  rw [phaseAt, if_pos clear, show clock mixed frozen 0 (2+t) = 2 by omega]
  exact mixedWitness.2.1

def starved : Schedule 3 :=
  {frozen with service := fun _ _ => false, response := fun _ => true}

theorem starvationStalls (t : Nat) : phaseAt mixed starved 0 t = .admission := by
  have e : clock mixed starved 0 t = 0 := by
    induction t with
    | zero => rfl
    | succ t ih => exact ih
  have clear : clean starved 0 t = true :=
    (cleanIff _ _ _).mpr (fun _ _ => ⟨fun h => Bool.noConfusion h, fun h => Bool.noConfusion h⟩)
  rw [phaseAt, if_pos clear, e]
  rfl

def race (cancel write : Bool) : Schedule 3 :=
  ⟨fun _ _ => true, fun t => decide (t = 2), fun t => write && decide (t = 5),
   fun j t => cancel && decide (j.val = 0 ∧ t = 5)⟩

theorem simultaneousWitness :
    phaseAt mixed (race false false) 0 6 = .halt .eligible ∧
    phaseAt mixed (race true false) 0 6 = .halt .invalid ∧
    phaseAt mixed (race false true) 0 6 = .halt .invalid ∧
    phaseAt mixed (race true false) 1 6 = .halt .noGrant := by
  exact ⟨rfl, rfl, rfl, rfl⟩

theorem saturated (a : Gates) (k : Nat) (h : 6 ≤ k) :
    run a k .admission = run a 6 .admission := by
  obtain ⟨r, hr⟩ := terminates a .admission
  rw [show k = 6 + (k-6) by omega, appendRun, hr, absorbing]

noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)

theorem etaResponseRequired (t : Nat) (ok : phaseAt b s i t = .halt .eligible)
    (need : ∃ j : Fin n, admitted (inquiry b j) = true ∧
      retryPair (recover W A hi hn c (present W A hi hn c (b.before (b.source j))))
        (recover W A hi hn c (present W A hi hn c (b.before (b.target j))))
        b.validated false = true) :
    ∃ u < t, s.response u = true :=
  (asyncSafety b s i t ok).2.1 ((sharedEtaIff b W A hi hn c).mpr need)

theorem asyncEtaIff (cut : Nat) (done : 6 ≤ clock b s i cut) {l t p q : Nat}
    (l₀ l₁ : Fin (l+2) → Row) (r₀ r₁ : Fin (t+2) → Row)
    (u₁ u₂ : String) (build : String → String)
    (f : Fin (p+2) → Fin (l+2)) (hf : Function.Surjective f)
    (g : Fin (q+2) → Fin (t+2)) (hg : Function.Surjective g) :
    let x := snapshot b (b.source i)
    let y := snapshot b (b.target i)
    let leftGate := packetGate (transported W A hi hn c f l₀) (transported W A hi hn c f l₁)
      u₁ build x.carrier
    let rightGate := packetGate (transported W A hi hn c g r₀) (transported W A hi hn c g r₁)
      u₂ build y.carrier
    let machine := {lane b i with
      descended := leftGate && rightGate
      compatible := permits (etaCompare W A hi hn c (present W A hi hn c x) (present W A hi hn c y))
      qualified := executionEligible (recover W A hi hn c (present W A hi hn c y))
        (b.action i) (b.current i)}
    (clean s i cut = true ∧ run machine (clock b s i cut) .admission = .halt .eligible) ↔
      (∀ u < cut, s.changed u ≠ true ∧ s.revoked i u ≠ true) ∧
      admitted (inquiry b i) = true ∧ b.validated = true ∧ scopeValid b = true ∧
      ((packetGate l₀ l₁ u₁ build x.carrier = true ∧
        packetGate r₀ r₁ u₂ build y.carrier = true ∧ Compatible x y) ∧
        Ready y (b.action i) (b.current i)) ∧ (b.action i).direct = true := by
  dsimp only
  rw [cleanIff, saturated _ _ done]
  exact and_congr Iff.rfl (batchEtaIff b i W A hi hn c l₀ l₁ r₀ r₁ u₁ u₂ build f hf g hg)

end

#print axioms Schedule
#print axioms seen
#print axioms seenIff
#print axioms clock
#print axioms clean
#print axioms phaseAt
#print axioms clockMono
#print axioms noResponseBound
#print axioms noEarlyEligibility
#print axioms cleanIff
#print axioms invalidationWins
#print axioms asyncSafety
#print axioms Fair
#print axioms Responsive
#print axioms reaches
#print axioms terminalAfterSix
#print axioms eventualDecision
#print axioms stableOutcome
#print axioms batchStabilizes
#print axioms frozen
#print axioms missingReplyStalls
#print axioms starved
#print axioms starvationStalls
#print axioms race
#print axioms simultaneousWitness
#print axioms saturated
#print axioms etaResponseRequired
#print axioms asyncEtaIff
end KUOS.Architecture.TwoTruthsReobservationV9
