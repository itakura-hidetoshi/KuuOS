import KUOS.Architecture.KanshoInductionV3

/-! Finite observation horizons, conservative recoding and local calibration.
The reference horizon is explicit. No conclusion about unobserved levels. -/
namespace KUOS.Architecture.KanshoAdaptV4
open KUOS.Architecture.KanshoInductionV3
open KUOS.Architecture.MandalaInclusionV1
open KUOS.Architecture.QiC60SharedEdgeV7127
open Set
set_option autoImplicit false
set_option maxHeartbeats 4000000

variable {X Y Z I N R : Type}

/-- First depth preserving every distinction at the measured horizon. -/
theorem leastHorizon (read : ℕ → X → Y) (risk : X → X → Prop) (cap : ℕ) :
    let good := fun d => ∀ x y, risk x y → read cap x ≠ read cap y → read d x ≠ read d y
    ∃ d ≤ cap, good d ∧ ∀ k < d, ∃ x y, risk x y ∧
      read cap x ≠ read cap y ∧ read k x = read k y := by
  classical
  intro good
  have hc : good cap := fun _ _ _ h => h
  have ex : ∃ d, good d := ⟨cap,hc⟩
  refine ⟨Nat.find ex,Nat.find_min' ex hc,Nat.find_spec ex,?_⟩
  intro k hk
  have bad : ¬ good k := Nat.find_min ex hk
  by_contra no
  apply bad
  exact fun x y r d e => no ⟨x,y,r,d,e⟩

/-- A flat prefix, however long, cannot certify future equality. -/
theorem lateSplit (d : ℕ) :
    ∃ f g : ℕ → ℕ, (∀ k ≤ d, f k = g k) ∧ f (d+1) ≠ g (d+1) := by
  refine ⟨fun _ => 0,fun k => k-d,?_,?_⟩
  · intro k h
    exact (Nat.sub_eq_zero_of_le h).symm
  · simp

/-- All previously separated pairs survive exactly when the old readout
factors through the new one on the supported domain. -/
theorem recodeIff [Nonempty Y] (old : X → Y) (new : X → Z) :
    (∀ x y, old x ≠ old y → new x ≠ new y) ↔
      ∃ decode : Z → Y, ∀ x, decode (new x) = old x := by
  classical
  constructor
  · intro h
    let decode := fun z => if hz : ∃ x, new x = z then old (Classical.choose hz)
      else Classical.choice (inferInstance : Nonempty Y)
    refine ⟨decode,fun x => ?_⟩
    have e : ∃ t, new t = new x := ⟨x,rfl⟩
    dsimp only [decode]
    rw [dif_pos e]
    by_contra d
    exact h _ _ d (Classical.choose_spec e)
  · rintro ⟨decode,law⟩
    exact transferGuard old new decode law

theorem chainGuard (a : X → Y) (b : X → Z) (c : X → I)
    (ab : ∀ x y, a x ≠ a y → b x ≠ b y)
    (bc : ∀ x y, b x ≠ b y → c x ≠ c y) :
    ∀ x y, a x ≠ a y → c x ≠ c y :=
  fun x y h => bc x y (ab x y h)

/-- No finite reorganisation can retain more classes than its code space. -/
theorem capacityNoGo [Fintype X] [Fintype Z] (old : X → Y)
    (separate : Function.Injective old) (small : Fintype.card Z < Fintype.card X) :
    ¬ ∃ new : X → Z, ∀ x y, old x ≠ old y → new x ≠ new y := by
  rintro ⟨new,h⟩
  have inj : Function.Injective new := by
    intro x y e
    by_contra d
    exact h x y (fun q => d (separate q)) e
  exact (Nat.not_le_of_lt small) (Fintype.card_le_of_injective new inj)

/-- A fast subset can be changed without deleting the retained dictionary. -/
theorem twoTier (read : I → X → Bool) (bank fast : Set I) (x y : X) :
    (∃ i ∈ bank, read i x ≠ read i y) ↔
    (∃ i ∈ bank ∩ fast, read i x ≠ read i y) ∨
    (∃ i ∈ bank \ fast, read i x ≠ read i y) := by
  constructor
  · rintro ⟨i,hi,d⟩
    by_cases h : i ∈ fast
    · exact Or.inl ⟨i,⟨hi,h⟩,d⟩
    · exact Or.inr ⟨i,⟨hi,h⟩,d⟩
  · rintro (⟨i,hi,d⟩ | ⟨i,hi,d⟩) <;> exact ⟨i,hi.1,d⟩

theorem relearn (read : I → X → Bool) (bank : Set I) (q : I)
    (localize : Z → X) (x y : Z)
    (h : ∃ i ∈ bank, read i (localize x) ≠ read i (localize y)) :
    ∃ i ∈ insert q bank, read i (localize x) ≠ read i (localize y) :=
  unseenRetention read bank q localize x y h

/-- A calibration relation can be multivalued when all meanings agree on
the protected judgement. -/
theorem calibrationIff [Nonempty Z] (rel : Y → X → Prop) (goal : X → Z) :
    (∀ y x x', rel y x → rel y x' → goal x = goal x') ↔
    ∃ d : Y → Z, ∀ y x, rel y x → d y = goal x := by
  classical
  constructor
  · intro h
    let d := fun y => if e : ∃ x, rel y x then goal (Classical.choose e)
      else Classical.choice (inferInstance : Nonempty Z)
    refine ⟨d,?_⟩
    intro y x hx
    have ex : ∃ t, rel y t := ⟨x,hx⟩
    dsimp only [d]
    rw [dif_pos ex]
    exact h y _ _ (Classical.choose_spec ex) hx
  · rintro ⟨d,h⟩ y x x' hx hx'
    exact (h y x hx).symm.trans (h y x' hx')

theorem semanticCollision (rel : Y → X → Prop) (goal : X → Z)
    (y : Y) (a b : X) (ha : rel y a) (hb : rel y b) (d : goal a ≠ goal b) :
    ¬ ∃ f : Y → Z, ∀ y x, rel y x → f y = goal x := by
  rintro ⟨f,h⟩
  exact d ((h y a ha).symm.trans (h y b hb))

/-- Candidates composed through a shared intermediate reading have witnesses
for each leg. They need not have occurred as a single trajectory. -/
theorem propose (log : X → Set (X × R)) (a b c : X)
    (p : b ∈ Prod.fst '' log a) (q : c ∈ Prod.fst '' log b) :
    ∃ r s, (b,r) ∈ log a ∧ (c,s) ∈ log b := by
  obtain ⟨r,h⟩ := (edgeWitness log a b).mp p
  obtain ⟨s,k⟩ := (edgeWitness log b c).mp q
  exact ⟨r,s,h,k⟩

theorem noCompletion (past : I → Bool) :
    ¬ ∃ predict : (I → Bool) → Bool, ∀ b : Bool, predict past = b :=
  unknownEdgeNoGo past

theorem refuteSound (truth guess rejected : Set X) (sound : Disjoint truth rejected) :
    truth ∩ (guess \ rejected) = truth ∩ guess := by
  ext x
  exact ⟨fun h => ⟨h.1,h.2.1⟩,fun h => ⟨h.1,h.2,Set.disjoint_left.mp sound h.1⟩⟩

theorem preserveVersion (prior : X → Y) (updated : X → Z) (x y : X)
    (d : prior x ≠ prior y) : (prior x,updated x) ≠ (prior y,updated y) :=
  versionGuard prior updated x y d

theorem depthDecoder (log : X → Set (N × R)) (view : X → Y)
    (read : ℕ → I → X → Bool) (cap : ℕ)
    (sep : ∀ x y, view x = view y →
      (∃ n, n ∈ Prod.fst '' log x ∧ n ∈ Prod.fst '' log y) →
      log x ≠ log y → ∃ i, read cap i x ≠ read cap i y) :
    ∃ d ≤ cap, ∀ x y, view x = view y →
      (∃ n, n ∈ Prod.fst '' log x ∧ n ∈ Prod.fst '' log y) →
      (∀ i, read d i x = read d i y) → log x = log y := by
  obtain ⟨d,le,h,_⟩ := leastHorizon (fun k x i => read k i x)
    (fun x y => view x = view y ∧
      ∃ n, n ∈ Prod.fst '' log x ∧ n ∈ Prod.fst '' log y) cap
  refine ⟨d,le,?_⟩
  intro x y v n same
  by_contra ne
  obtain ⟨i,e⟩ := sep x y v n ne
  exact h x y ⟨v,n⟩ (fun eq => e (congrFun eq i)) (funext same)

theorem budgetedRepair {D : Type} (left right : D → X) (read : I → X → Bool)
    (pick : Finset D → I)
    (gain : ∀ s : Finset D, s ≠ ∅ →
      ∃ p ∈ s, read (pick s) (left p) ≠ read (pick s) (right p))
    (s : Finset D) (budget : ℕ) (fits : s.card ≤ budget) :
    let drop := fun t : Finset D =>
      t.filter (fun p => read (pick t) (left p) = read (pick t) (right p))
    ∃ k ≤ budget, drop^[k] s = ∅ := by
  obtain ⟨k,h,e⟩ := (finiteRepair left right read pick gain s).2
  exact ⟨k,h.trans fits,e⟩

local notation "St" => Option (ZMod 5)
theorem recodedPhysical (i : Bool) (count : St → ℕ) (d : count none ≠ count (some 3))
    (code : St → Y) (decode : Y → ℕ) (law : ∀ x, decode (code x) = count x) :
    ∃ x y : St, SelectedV7127Phase x = SelectedV7127Phase y ∧
      SelectedV7127Split x i = SelectedV7127Split y i ∧ code x ≠ code y := by
  obtain ⟨k,x,y,v,n,e⟩ := physicalGain i count d
  exact ⟨x,y,v,n,transferGuard count code decode law x y (fun eq => e (by rw [eq]))⟩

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


theorem noRepeatedCalibration (x y : Subject) (valid : Bool) :
    retryPair (recover W A hi hn c (present W A hi hn c x))
      (recover W A hi hn c (present W A hi hn c y)) valid true ≠ true :=
  spentGuard W A hi hn c x y valid
end

#print axioms leastHorizon
#print axioms lateSplit
#print axioms recodeIff
#print axioms chainGuard
#print axioms capacityNoGo
#print axioms twoTier
#print axioms relearn
#print axioms calibrationIff
#print axioms semanticCollision
#print axioms propose
#print axioms noCompletion
#print axioms refuteSound
#print axioms preserveVersion
#print axioms depthDecoder
#print axioms budgetedRepair
#print axioms recodedPhysical
#print axioms noRepeatedCalibration
end KUOS.Architecture.KanshoAdaptV4
