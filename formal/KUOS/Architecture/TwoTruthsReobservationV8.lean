import KUOS.Architecture.TwoTruthsReobservationV7

/-! Two truths v8. Synchronous finite batches. One shared read event,
per-action grants. Context validation and descent witnesses are inputs.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.TwoTruthsReobservationV8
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

structure Batch (m n : Nat) where
  before : Fin m → Subject
  afterRead : Fin m → Subject
  source : Fin n → Fin m
  target : Fin n → Fin m
  action : Fin n → Request
  initial : Fin n → Grant
  current : Fin n → Grant
  validated : Bool
  contextOK : Bool
  descent : Fin n → Bool

variable {m n : Nat} (b : Batch m n) (i : Fin n)

def inquiry : Inquiry :=
  ⟨b.before (b.source i), b.before (b.target i),
    b.afterRead (b.source i), b.afterRead (b.target i),
    b.action i, b.initial i, b.current i, b.validated, b.contextOK⟩

def demand : Bool := admitted (inquiry b i) && retry (inquiry b i)

def sharedRead : Bool := decide (∃ j : Fin n, demand b j = true)

def touched (u : Fin m) : Bool :=
  decide (∃ j : Fin n, demand b j = true ∧ (b.source j = u ∨ b.target j = u))

def snapshot (u : Fin m) : Subject :=
  if touched b u then b.afterRead u else b.before u

def scopeValid : Bool := b.contextOK &&
  decide (∀ u : Fin m, (snapshot b u).subjectId = (b.before u).subjectId)

def lane : Gates :=
  ⟨admitted (inquiry b i), b.validated, sharedRead b, scopeValid b, b.descent i,
   permits (classify (snapshot b (b.source i)) (snapshot b (b.target i))),
   executionEligible (snapshot b (b.target i)) (b.action i) (b.current i)⟩

def state (k : Nat) : Phase := run (lane b i) k .admission

theorem demandIff : demand b i = true ↔ admitted (inquiry b i) = true ∧ retry (inquiry b i) = true := by
  simp only [demand, Bool.and_eq_true]

theorem sharedReadIff :
    sharedRead b = true ↔ ∃ j : Fin n,
      run (gates (inquiry b j) (b.descent j)) 2 .admission = .refresh := by
  simp only [sharedRead, decide_eq_true_eq, demand, Bool.and_eq_true, refreshIff]

theorem demandValidated (h : demand b i = true) : b.validated = true := by
  have r := (demandIff b i).mp h
  exact ((retryIff (inquiry b i).left (inquiry b i).right b.validated false).mp r.2).1

theorem noReadPreserves (h : sharedRead b ≠ true) : snapshot b = b.before := by
  funext u
  have k : touched b u ≠ true := by
    intro t
    simp only [touched, decide_eq_true_eq] at t
    obtain ⟨j, hj, _⟩ := t
    apply h
    simp only [sharedRead, decide_eq_true_eq]
    exact ⟨j, hj⟩
  exact if_neg k

theorem requesterSnapshot (h : demand b i = true) :
    snapshot b (b.source i) = finalLeft (inquiry b i) ∧
    snapshot b (b.target i) = finalRight (inquiry b i) := by
  have l : touched b (b.source i) = true := by
    simp only [touched, decide_eq_true_eq]
    exact ⟨i, h, Or.inl rfl⟩
  have r : touched b (b.target i) = true := by
    simp only [touched, decide_eq_true_eq]
    exact ⟨i, h, Or.inr rfl⟩
  have k := (demandIff b i).mp h
  rw [snapshot, if_pos l, snapshot, if_pos r, finalLeft, finalRight, if_pos k.2, if_pos k.2]
  exact ⟨rfl, rfl⟩

theorem sharedEndpoint (j : Fin n) (h : b.target i = b.source j) :
    snapshot b (b.target i) = snapshot b (b.source j) :=
  congrArg (snapshot b) h

theorem localAgreement (h : demand b i = true) (k : scopeValid b = b.contextOK) :
    lane b i = gates (inquiry b i) (b.descent i) := by
  have y : sharedRead b = true := by
    simp only [sharedRead, decide_eq_true_eq]
    exact ⟨i, h⟩
  have q := (demandIff b i).mp h
  obtain ⟨l, r⟩ := requesterSnapshot b i h
  unfold lane gates
  rw [y, q.2, l, r, k]
  rfl

theorem readRound (k : Nat) (h : state b i k = .refresh) : k = 2 := by
  have e := fuelBound (lane b i) k .admission
  unfold state at h
  rw [h] at e
  simp only [remaining] at e
  match k with
  | 0 => cases h
  | 1 =>
    simp only [run, tick] at h
    split at h <;> cases h
  | _ + 2 => omega

theorem oneSharedRound (j : Fin n) (k l : Nat)
    (h : state b i k = .refresh) (g : state b j l = .refresh) : k = l :=
  (readRound b i k h).trans (readRound b j l g).symm

theorem readRealized :
    sharedRead b = true ↔ ∃ j : Fin n, state b j 2 = .refresh := by
  constructor
  · intro h
    obtain ⟨j, hj⟩ := (sharedReadIff b).mp h
    have a := (refreshIff _ _).mp hj
    have v := demandValidated b j ((demandIff b j).mpr a)
    exact ⟨j, by simp [state, run, tick, lane, a.1, v, h]⟩
  · rintro ⟨j, hj⟩
    by_contra bad
    simp only [state, run, lane, tick] at hj
    split_ifs at hj <;> cases hj

theorem batchTermination : ∀ j : Fin n, ∃ r, ∀ k : Nat, state b j (6+k) = .halt r := by
  intro j
  obtain ⟨r, h⟩ := terminates (lane b j) .admission
  refine ⟨r, fun k => ?_⟩
  rw [state, appendRun, h, absorbing]

theorem batchSafety (k : Nat) (h : state b i k = .halt .eligible) :
    authorized (b.before (b.target i)) (b.action i) (b.initial i) = true ∧
    authorized (snapshot b (b.target i)) (b.action i) (b.current i) = true ∧
    b.validated = true ∧ b.contextOK = true ∧
    (∀ u : Fin m, (snapshot b u).subjectId = (b.before u).subjectId) ∧
    b.descent i = true ∧ Compatible (snapshot b (b.source i)) (snapshot b (b.target i)) ∧
    (assessment (snapshot b (b.target i)) (b.action i) (b.current i)).2 = false := by
  have ok := (acceptedIff (lane b i)).mp (anyPrefixSafe _ _ h)
  simp only [lane, scopeValid, Bool.and_eq_true, decide_eq_true_eq,
    permitIff, executionIff] at ok
  obtain ⟨a, v, ⟨ctx, ids⟩, ⟨d, c⟩, _, _, ready⟩ := ok
  refine ⟨?_, ready.2.2.2.1, v, ctx, ids, d, c, assessmentNoEffect _ _ _⟩
  by_contra bad
  obtain ⟨hp, he⟩ := neitherWithoutAuthority _ _ _ bad
  simp [admitted, inquiry, hp, he] at a

theorem noGrantTransfer (k : Nat)
    (bad : authorized (b.before (b.target i)) (b.action i) (b.initial i) ≠ true ∨
      authorized (snapshot b (b.target i)) (b.action i) (b.current i) ≠ true) :
    state b i k ≠ .halt .eligible := by
  intro h
  have safe := batchSafety b i k h
  exact bad.elim (fun f => f safe.1) (fun f => f safe.2.1)

theorem revokedVeto (k : Nat) (h : (b.current i).state = "revoked") :
    state b i k ≠ .halt .eligible := by
  apply noGrantTransfer b i k
  right
  intro valid
  have eq := ((authorityIff _ _ _).mp valid).1
  rw [h] at eq
  exact (by decide : "revoked" ≠ "valid") eq

def mixed : Batch 2 3 :=
  ⟨fun u => if u.val = 0 then sample "left" "A"
    else {(sample "right" "A") with basis := heldBasis, worldState := "held"},
   fun u => if u.val = 0 then sample "left" "A" else sample "right" "A",
   fun _ => 0, fun _ => 1, fun _ => {request with target := "A"},
   fun j => {localGrant with probe := decide (j.val ≠ 2)},
   fun j => if j.val = 1 then {localGrant with state := "revoked"} else localGrant,
   true, true, fun _ => true⟩

theorem mixedWitness :
    sharedRead mixed = true ∧ state mixed 0 2 = .refresh ∧ state mixed 1 2 = .refresh ∧
    state mixed 0 6 = .halt .eligible ∧ state mixed 1 6 = .halt .noGrant ∧
    state mixed 2 6 = .halt .denied := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)

theorem sharedEtaIff :
    sharedRead b = true ↔ ∃ j : Fin n, admitted (inquiry b j) = true ∧
      retryPair (recover W A hi hn c (present W A hi hn c (b.before (b.source j))))
        (recover W A hi hn c (present W A hi hn c (b.before (b.target j))))
        b.validated false = true := by
  rw [sharedReadIff]
  apply exists_congr
  intro j
  exact etaRefreshIff (inquiry b j) (b.descent j) W A hi hn c

theorem batchEtaIff {s t p q : Nat}
    (l₀ l₁ : Fin (s+2) → Row) (r₀ r₁ : Fin (t+2) → Row)
    (u₁ u₂ : String) (build : String → String)
    (f : Fin (p+2) → Fin (s+2)) (hf : Function.Surjective f)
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
    run machine 6 .admission = .halt .eligible ↔
      admitted (inquiry b i) = true ∧ b.validated = true ∧ scopeValid b = true ∧
      ((packetGate l₀ l₁ u₁ build x.carrier = true ∧
        packetGate r₀ r₁ u₂ build y.carrier = true ∧ Compatible x y) ∧
        Ready y (b.action i) (b.current i)) ∧ (b.action i).direct = true := by
  dsimp only
  rw [acceptedIff]
  have h := reentryExecutionIff (snapshot b (b.source i)) (snapshot b (b.target i))
    (b.action i) (b.current i) W A hi hn c l₀ l₁ r₀ r₁ u₁ u₂ build f hf g hg
  rw [← h]
  simp only [lane, Bool.and_eq_true, and_assoc]

end

#print axioms Batch
#print axioms inquiry
#print axioms demand
#print axioms sharedRead
#print axioms touched
#print axioms snapshot
#print axioms scopeValid
#print axioms lane
#print axioms state
#print axioms demandIff
#print axioms sharedReadIff
#print axioms demandValidated
#print axioms noReadPreserves
#print axioms requesterSnapshot
#print axioms sharedEndpoint
#print axioms localAgreement
#print axioms readRound
#print axioms oneSharedRound
#print axioms readRealized
#print axioms batchTermination
#print axioms batchSafety
#print axioms noGrantTransfer
#print axioms revokedVeto
#print axioms mixed
#print axioms mixedWitness
#print axioms sharedEtaIff
#print axioms batchEtaIff
end KUOS.Architecture.TwoTruthsReobservationV8
