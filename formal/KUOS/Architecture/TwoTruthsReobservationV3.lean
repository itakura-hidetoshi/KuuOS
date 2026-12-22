import KUOS.Architecture.TwoTruthsReobservationV2

/-! Two truths v3. Subject comparison after validation, with a separate
two-endpoint re-entry test. Permission here only concerns substitution.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.TwoTruthsReobservationV3
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.TwoTruthsReobservationV2

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 12000000

structure Subject where
  subjectId : String
  basis : String
  carrier : String
  worldId : String
  worldState : String
  signature : String

inductive RelationCode where
  | held | obstructed | distinct | unresolved | differentWorlds | sameOperation

def permits : RelationCode → Bool
  | .sameOperation => true
  | _ => false

def meaning : RelationCode → Option Bool
  | .held | .obstructed => none
  | .distinct => some false
  | _ => some true

def stable := "paramartha_equivalence_available"
def obstruction := "paramartha_equivalence_obstructed"

variable (x y : Subject)

def classify : RelationCode :=
  if x.basis = stable ∧ y.basis = stable then
    if x.carrier = y.carrier then
      if x.worldState = "observed" ∧ y.worldState = "observed" then
        if x.signature = y.signature then .sameOperation else .differentWorlds
      else .unresolved
    else .distinct
  else if x.basis = obstruction ∨ y.basis = obstruction then .obstructed
  else .held

def Compatible : Prop :=
  (x.basis = stable ∧ y.basis = stable) ∧ x.carrier = y.carrier ∧
  (x.worldState = "observed" ∧ y.worldState = "observed") ∧ x.signature = y.signature

theorem permitIff : permits (classify x y) = true ↔ Compatible x y := by
  unfold classify Compatible
  split_ifs <;> simp_all [permits]

theorem forbidIff : permits (classify x y) = false ↔ ¬ Compatible x y := by
  rw [← permitIff]
  cases permits (classify x y) <;> decide

theorem meaningIff : meaning (classify x y) =
    if x.basis = stable ∧ y.basis = stable then some (decide (x.carrier = y.carrier))
    else none := by
  unfold classify
  split_ifs <;> simp_all [meaning]

theorem refutedIff : meaning (classify x y) = some false ↔
    (x.basis = stable ∧ y.basis = stable) ∧ x.carrier ≠ y.carrier := by
  rw [meaningIff]
  split <;> simp_all

theorem pendingReason (h : ¬ (x.basis = stable ∧ y.basis = stable)) :
    classify x y = (if x.basis = obstruction ∨ y.basis = obstruction then
      .obstructed else .held) ∧ meaning (classify x y) = none ∧
      permits (classify x y) = false := by
  rw [meaningIff, if_neg h, classify, if_neg h]
  split <;> exact ⟨rfl, rfl, rfl⟩

theorem worldVeto (h : x.basis = stable ∧ y.basis = stable)
    (e : x.carrier = y.carrier) (v : x.signature ≠ y.signature) :
    meaning (classify x y) = some true ∧ permits (classify x y) = false := by
  constructor
  · rw [meaningIff, if_pos h, e]
    simp
  · exact (forbidIff x y).mpr (fun k => v k.2.2.2)

noncomputable section
universe u v w a b

def subjectSystem (K : Type a) [Category.{b} K] :
    Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{max a b,max a b} where
  obj _ := Cat.of (Discrete (ULift.{max a b} Subject))
  map _ := 𝟙 _
  map₂ _ := 𝟙 _
  map₂_id _ := by apply repCellExt
  map₂_comp _ _ := by apply repCellExt
  mapId _ := Iso.refl _
  mapComp _ _ := by
    apply repCatIso
    intro i
    rfl
  map₂_whisker_left := by intros; apply repCellExt
  map₂_whisker_right _ _ := by apply repCellExt
  map₂_associator _ _ _ := by apply repCellExt
  map₂_left_unitor _ := by apply repCellExt
  map₂_right_unitor _ := by apply repCellExt

variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)

def subjectStack :
    DependentOriginationCompletion2.{u,v,w,max u v,max u v} (W := W) A :=
  ⟨subjectSystem (LocalizedContext W)ᵒᵖ,
    isStackOfGroupoid A hi hn (subjectSystem (LocalizedContext W)ᵒᵖ)⟩

abbrev SubjectArrow := ((eta W A hi hn).obj ⟨c⟩ ⟶ subjectStack W A hi hn)

def present (s : Subject) : SubjectArrow W A hi hn c :=
  (etaEvaluation W A hi hn c (subjectStack W A hi hn)).inverse.obj
    (Discrete.mk (ULift.up s))

def recover (s : SubjectArrow W A hi hn c) : Subject :=
  ((etaEvaluation W A hi hn c (subjectStack W A hi hn)).functor.obj s).as.down

theorem recoverPresent (s : Subject) :
    recover W A hi hn c (present W A hi hn c s) = s := by
  let e := etaEvaluation W A hi hn c (subjectStack W A hi hn)
  exact congrArg (fun y : ULift.{max u v} Subject => y.down)
    (Discrete.eq_of_hom (α := ULift.{max u v} Subject)
      (e.counitIso.app (Discrete.mk (ULift.up s))).hom)

theorem recoverCell {s t : SubjectArrow W A hi hn c} (k : s ⟶ t) :
    recover W A hi hn c s = recover W A hi hn c t :=
  congrArg (fun z : ULift.{max u v} Subject => z.down)
    (Discrete.eq_of_hom (α := ULift.{max u v} Subject)
      ((etaEvaluation W A hi hn c (subjectStack W A hi hn)).functor.map k))

def etaCompare (s t : SubjectArrow W A hi hn c) : RelationCode :=
  classify (recover W A hi hn c s) (recover W A hi hn c t)

theorem etaCompareCell {s s' t t' : SubjectArrow W A hi hn c}
    (k : s ⟶ s') (l : t ⟶ t') :
    etaCompare W A hi hn c s t = etaCompare W A hi hn c s' t' :=
  congrArg₂ classify (recoverCell W A hi hn c k) (recoverCell W A hi hn c l)

theorem etaClassify :
    etaCompare W A hi hn c (present W A hi hn c x) (present W A hi hn c y) =
      classify x y := by
  simp only [etaCompare, recoverPresent]

theorem etaDecision :
    let q := etaCompare W A hi hn c (present W A hi hn c x) (present W A hi hn c y)
    (permits q = true ↔ Compatible x y) ∧ (permits q = false ↔ ¬ Compatible x y) ∧
    (meaning q = some false ↔
      (x.basis = stable ∧ y.basis = stable) ∧ x.carrier ≠ y.carrier) := by
  rw [etaClassify]
  exact ⟨permitIff x y, forbidIff x y, refutedIff x y⟩

/-- The branch where both endpoints must pass reobservation. Each family
can have its own chart count and its own surjective reindexing. -/
theorem pairReentryIff {n m p q : Nat}
    (a b : Fin (n+2) → Row) (d e : Fin (m+2) → Row)
    (u₁ u₂ : String) (build : String → String)
    (r : Fin (p+2) → Fin (n+2)) (hr : Function.Surjective r)
    (s : Fin (q+2) → Fin (m+2)) (hs : Function.Surjective s) :
    (packetGate (transported W A hi hn c r a) (transported W A hi hn c r b)
        u₁ build x.carrier = true ∧
     packetGate (transported W A hi hn c s d) (transported W A hi hn c s e)
        u₂ build y.carrier = true ∧
     permits (etaCompare W A hi hn c (present W A hi hn c x) (present W A hi hn c y)) = true)
    ↔ (packetGate a b u₁ build x.carrier = true ∧ packetGate d e u₂ build y.carrier = true ∧
       Compatible x y) := by
  rw [packetEtaIff a b u₁ build x.carrier W A hi hn c r hr,
      packetEtaIff d e u₂ build y.carrier W A hi hn c s hs, etaClassify, permitIff]

end
#print axioms Subject
#print axioms RelationCode
#print axioms permits
#print axioms meaning
#print axioms stable
#print axioms obstruction
#print axioms classify
#print axioms Compatible
#print axioms permitIff
#print axioms forbidIff
#print axioms meaningIff
#print axioms refutedIff
#print axioms pendingReason
#print axioms worldVeto
#print axioms subjectSystem
#print axioms subjectStack
#print axioms SubjectArrow
#print axioms present
#print axioms recover
#print axioms recoverPresent
#print axioms recoverCell
#print axioms etaCompare
#print axioms etaCompareCell
#print axioms etaClassify
#print axioms etaDecision
#print axioms pairReentryIff
end KUOS.Architecture.TwoTruthsReobservationV3
