import KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV15

/-! Global universality of arbitrary small weighted tensors.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV17
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV13
open KUOS.Architecture.DependentOriginationEtaV12
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV10
open KUOS.DependentOriginationPointwiseInverseNaturalityV4_81
open KUOS.DependentOriginationPointwiseInverseCoherenceV4_82
open KUOS.Architecture.DependentOriginationEtaV9
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV5

open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV7
open KUOS.Architecture.DependentOriginationEtaV8
open KUOS.DependentOriginationPointwiseEquivalenceTransportV2_17
open KUOS.DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 6000000
noncomputable section

universe u w
variable {I L : Type u} [Category.{u} I] [Category.{u} L]
  (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (Pseudofunctor (LocallyDiscrete L) Cat.{u,u}))
  (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u})
  {l m n : LocallyDiscrete L}
  (Y : Pseudofunctor (LocallyDiscrete L) Cat.{u,u})
  (c : P ⟶ legs F Y)

def ray (a : LocallyDiscrete I) (x : P.obj a) : F.obj ⟨op a.as⟩ ⟶ Y :=
  (c.app a).toFunctor.obj x

theorem evalCross (l : LocallyDiscrete L) {a b : LocallyDiscrete I} (u : a ⟶ b)
    (x : P.obj a) (y : (fibre F l).obj ⟨op b.as⟩) :
    (pointComparison F Y c l).map (crossLeg P (fibre F l) u x y) =
      (((c.naturality u).hom.toNatTrans.app x).as.app l).toNatTrans.app y := by
  let t := (((c.naturality u).hom.toNatTrans.app x).as.app l).toNatTrans.app y
  let z := ((F.map (homOp u)).app l).toFunctor.obj y
  let R := ((ray F P Y c a x).app l).toFunctor
  change 𝟙 _ ≫ t ≫ 𝟙 _ ≫ (𝟙 _ ≫ R.map (𝟙 z ≫ 𝟙 _)) ≫ 𝟙 _ = t
  simp only [Category.id_comp, Category.comp_id]
  exact (congrArg (fun v => t ≫ v) (R.map_id z)).trans (Category.comp_id t)

def rayIso (f : l ⟶ m) :
    baseMap F P f ⋙ pointComparison F Y c m ≅ pointComparison F Y c l ⋙ (Y.map f).toFunctor := by
  let d := fun (a : LocallyDiscrete I) (x : P.obj a) (y : (fibre F l).obj ⟨op a.as⟩) =>
    (Cat.Hom.toNatIso ((ray F P Y c a x).naturality f)).app y
  let R := pointComparison F Y c m
  let S := pointComparison F Y c l
  refine NatIso.ofComponents (fun s =>
    let p : Point P (fibre F l) := s
    d p.a p.x p.y) ?_
  suffices t : ∃ e : baseMap F P f ⋙ R ⟶ S ⋙ (Y.map f).toFunctor, ∀ s,
      let p : Point P (fibre F l) := s
      e.app s = (d p.a p.x p.y).hom by
    obtain ⟨e, he⟩ := t
    intro s t k
    exact (congrArg (fun z => (baseMap F P f ⋙ R).map k ≫ z) (he t).symm).trans
      ((e.naturality k).trans (congrArg (fun z => z ≫ (S ⋙ (Y.map f).toFunctor).map k) (he s)))
  
  refine ⟨tensorNatural P (fibre F l) (T := Y.obj m) _ _ (fun a x y => (d a x y).hom) ?_ ?_ ?_, fun _ => rfl⟩
  · intro a x z k y
    exact congrArg (fun e => e.toNatTrans.app y) (((c.app a).toFunctor.map k).as.naturality f)
  · intro a x y z k
    exact ((ray F P Y c a x).naturality f).hom.toNatTrans.naturality k
  · intro a b u x y
    let v := ((F.map (homOp u)).naturality f).hom.toNatTrans.app y
    let z := ((F.obj ⟨op b.as⟩).map f).toFunctor.obj y
    let w := ((F.map (homOp u)).app l).toFunctor.obj y
    let p := (P.map u).toFunctor.obj x
    let e := (c.naturality u).hom.toNatTrans.app x
    have h := congrArg (fun r => r.toNatTrans.app y) (e.as.naturality f)
    change (e.as.app m).toNatTrans.app z ≫
        (𝟙 _ ≫ ((ray F P Y c a x).app m).toFunctor.map v ≫ 𝟙 _ ≫ (d a x w).hom ≫ 𝟙 _) =
      (d b p y).hom ≫ (Y.map f).toFunctor.map ((e.as.app l).toNatTrans.app y) at h
    simp only [Category.id_comp, Category.comp_id] at h
    change (pointComparison F Y c m).map ((baseMap F P f).map (crossLeg P (fibre F l) u x y)) ≫
      (d a x w).hom = (d b p y).hom ≫ (Y.map f).toFunctor.map
        ((pointComparison F Y c l).map (crossLeg P (fibre F l) u x y))
    rw [baseCross, CategoryTheory.Functor.map_comp, evalCross, evalCross, Category.assoc]
    exact h

def reconstruct : vertex F P ⟶ Y where
  app i := (pointComparison F Y c i).toCatHom
  naturality f := Cat.Hom.isoMk (rayIso F P Y c f)
  naturality_naturality {i j f g} e := by
    obtain rfl := LocallyDiscrete.eq_of_hom e
    rw [show e = 𝟙 f from Subsingleton.elim _ _, (vertex F P).map₂_id, Y.map₂_id]
    simp
  naturality_id i := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let p : Point P (fibre F i) := s
    exact congrArg (fun r => r.toNatTrans.app p.y) ((ray F P Y c p.a p.x).naturality_id i)
  naturality_comp {i j k} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let p : Point P (fibre F i) := s
    exact congrArg (fun r => r.toNatTrans.app p.y) ((ray F P Y c p.a p.x).naturality_comp f g)

def compareCone := internalComparison F (vertex F P) (assembledCone F P) Y

theorem compCross (T : vertex F P ⟶ Y) (i : LocallyDiscrete L)
    {a b : LocallyDiscrete I} (u : a ⟶ b) (x : P.obj a) (y : (fibre F i).obj ⟨op b.as⟩) :
    (((((compareCone F P Y).obj T).naturality u).hom.toNatTrans.app x).as.app i).toNatTrans.app y =
      (T.app i).toFunctor.map (crossLeg P (fibre F i) u x y) := by
  let t := (T.app i).toFunctor.map (crossLeg P (fibre F i) u x y)
  change 𝟙 _ ≫ t ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ = t
  simp only [Category.id_comp, Category.comp_id]

theorem compBase (T : vertex F P ⟶ Y) (a : LocallyDiscrete I) (x : P.obj a)
    (f : l ⟶ m) (y : (fibre F l).obj ⟨op a.as⟩) :
    ((injection F P a x ≫ T).naturality f).hom.toNatTrans.app y =
      (T.naturality f).hom.toNatTrans.app (pt P (fibre F l) a x y) := by
  let t := (T.naturality f).hom.toNatTrans.app (pt P (fibre F l) a x y)
  let z := pt P (fibre F m) a x (((F.obj ⟨op a.as⟩).map f).toFunctor.obj y)
  change 𝟙 _ ≫ (T.app m).toFunctor.map (𝟙 z) ≫ 𝟙 _ ≫ t ≫ 𝟙 _ = t
  simp only [Category.id_comp, Category.comp_id, CategoryTheory.Functor.map_id]

def rayRecovery (a : LocallyDiscrete I) (x : P.obj a) :
    injection F P a x ≫ reconstruct F P Y c ≅ ray F P Y c a x := by
  refine Pseudofunctor.StrongTrans.isoMk (fun i => Iso.refl ((ray F P Y c a x).app i)) ?_
  intro i j f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  change 𝟙 _ ≫ ((ray F P Y c a x).naturality f).hom.toNatTrans.app y =
    ((injection F P a x ≫ reconstruct F P Y c).naturality f).hom.toNatTrans.app y ≫
      (Y.map f).toFunctor.map (𝟙 (((ray F P Y c a x).app i).toFunctor.obj y))
  rw [Category.id_comp]
  let t := ((injection F P a x ≫ reconstruct F P Y c).naturality f).hom.toNatTrans.app y
  let z := ((ray F P Y c a x).app i).toFunctor.obj y
  exact (compBase F P Y (reconstruct F P Y c) a x f y).symm.trans
    ((Category.comp_id t).symm.trans (congrArg (fun v => t ≫ v) ((Y.map f).toFunctor.map_id z).symm))

def recoverCone : (compareCone F P Y).obj (reconstruct F P Y c) ≅ c := by
  refine Pseudofunctor.StrongTrans.isoMk (fun a => Cat.Hom.isoMk
    (NatIso.ofComponents (rayRecovery F P Y c a) ?_)) ?_
  · rename_i a
    intro x z k
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let t := (((c.app a).toFunctor.map k).as.app i).toNatTrans.app y
    change t ≫ 𝟙 _ = 𝟙 _ ≫ t
    rw [Category.id_comp, Category.comp_id]
  · intro a b u
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let T := reconstruct F P Y c
    change 𝟙 _ ≫ (((c.naturality u).hom.toNatTrans.app x).as.app i).toNatTrans.app y =
      (((((compareCone F P Y).obj T).naturality u).hom.toNatTrans.app x).as.app i).toNatTrans.app y ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id, compCross]
    exact (evalCross F P Y c i u x y).symm

variable {T U : vertex F P ⟶ Y}
  (e : (compareCone F P Y).obj T ⟶ (compareCone F P Y).obj U)

def rebuildCell (i : LocallyDiscrete L) : (T.app i).toFunctor ⟶ (U.app i).toFunctor := by
  refine tensorNatural P (fibre F i) (T := Y.obj i) _ _
    (fun a x y => (((e.as.app a).toNatTrans.app x).as.app i).toNatTrans.app y) ?_ ?_ ?_
  · intro a x z k y
    exact congrArg (fun r => (r.as.app i).toNatTrans.app y) ((e.as.app a).toNatTrans.naturality k)
  · intro a x y z k
    exact (((e.as.app a).toNatTrans.app x).as.app i).toNatTrans.naturality k
  · intro a b u x y
    have h := congrArg (fun r => ((r.toNatTrans.app x).as.app i).toNatTrans.app y) (e.as.naturality u)
    let d := fun (j : LocallyDiscrete I) (p : P.obj j) => ((e.as.app j).toNatTrans.app p).as.app i
    let w := ((F.map (homOp u)).app i).toFunctor.obj y
    change (d b ((P.map u).toFunctor.obj x)).toNatTrans.app y ≫
        (((((compareCone F P Y).obj U).naturality u).hom.toNatTrans.app x).as.app i).toNatTrans.app y =
      (((((compareCone F P Y).obj T).naturality u).hom.toNatTrans.app x).as.app i).toNatTrans.app y ≫
        (d a x).toNatTrans.app w at h
    rw [compCross, compCross] at h
    exact h.symm

def rebuild (T U : vertex F P ⟶ Y)
    (q : (compareCone F P Y).obj T ⟶ (compareCone F P Y).obj U) : T ⟶ U where
  as := {
    app i := (rebuildCell F P Y (T := T) (U := U) q i).toCatHom₂
    naturality {i j} f := by
      apply Cat.Hom₂.ext
      apply NatTrans.ext
      funext s
      let p : Point P (fibre F i) := s
      let t : injection F P p.a p.x ≫ T ⟶ injection F P p.a p.x ≫ U :=
        (q.as.app p.a).toNatTrans.app p.x
      have h := congrArg (fun r => r.toNatTrans.app p.y) (t.as.naturality f)
      change (t.as.app j).toNatTrans.app (((F.obj ⟨op p.a.as⟩).map f).toFunctor.obj p.y) ≫
          ((injection F P p.a p.x ≫ U).naturality f).hom.toNatTrans.app p.y =
        ((injection F P p.a p.x ≫ T).naturality f).hom.toNatTrans.app p.y ≫
          (Y.map f).toFunctor.map ((t.as.app i).toNatTrans.app p.y) at h
      rw [compBase, compBase] at h
      exact h }

theorem assembledFull : (compareCone F P Y).Full where
  map_surjective {T U} q := by
    refine ⟨rebuild F P Y T U q, ?_⟩
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    rfl

theorem assembledFaithful : (compareCone F P Y).Faithful where
  map_injective {T U} {q r} h := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let p : Point P (fibre F i) := s
    exact congrArg (fun t : (compareCone F P Y).obj T ⟶ (compareCone F P Y).obj U =>
      (((t.as.app p.a).toNatTrans.app p.x).as.app i).toNatTrans.app p.y) h

theorem assembledUniversal :
    (internalComparison F (vertex F P) (assembledCone F P) Y).IsEquivalence where
  faithful := assembledFaithful F P Y
  full := assembledFull F P Y
  essSurj := { mem_essImage := fun a => ⟨reconstruct F P Y a, ⟨recoverCone F P Y a⟩⟩ }

section Descent
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (J : Pseudofunctor (LocallyDiscrete Iᵒᵖ)
    (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))

theorem assembledStack :
    InternalUniversal W A J (stackVertex P W A J hi hn)
      (assembledCone (J.comp (completion2Forget (W := W) A).toPseudofunctor) P) :=
  fun Z _ => assembledUniversal _ P Z

include hi hn in
theorem assembledPreserved
    (H : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{u,u}) :
    let K := J.comp (completion2Forget (W := W) A).toPseudofunctor
    (realize (assembledCone K P ≫ imageLegs K H (vertex K P))).IsEquivalence :=
  preservesGroupoid (P := P) W A J H (stackVertex P W A J hi hn)
    (assembledCone (J.comp (completion2Forget (W := W) A).toPseudofunctor) P) (assembledStack P W A J hi hn) hi hn

open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
theorem physicalUniversal {M : Type} [Category.{0} M]
    (Q : Pseudofunctor (LocallyDiscrete M) Cat.{0,0})
    (D : Pseudofunctor (LocallyDiscrete Mᵒᵖ)
      (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)) :
    let K := D.comp (completion2Forget (W := physicalMarks) localizedFaceAtlas).toPseudofunctor
    ∃ (B : DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)
      (a : Q ⟶ legs K (higherStackObjectVal (W := physicalMarks) localizedFaceAtlas B)),
      InternalUniversal physicalMarks localizedFaceAtlas D B a ∧
      ∀ (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
        (E : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S E),
        let H := (undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
          (physicalLift S E k).lift
        (realize (a ≫ imageLegs K H (higherStackObjectVal (W := physicalMarks) localizedFaceAtlas B))).IsEquivalence := by
  intro K
  have h := assembledStack Q physicalMarks localizedFaceAtlas D physicalIso physicalNonempty
  exact ⟨stackVertex Q physicalMarks localizedFaceAtlas D physicalIso physicalNonempty,
    assembledCone K Q, h, fun S E k => physicalDiagram (Q := Q) S E k D
      (stackVertex Q physicalMarks localizedFaceAtlas D physicalIso physicalNonempty) (assembledCone K Q) h⟩
end Descent
end
#print axioms ray
#print axioms evalCross
#print axioms rayIso
#print axioms reconstruct
#print axioms compareCone
#print axioms compCross
#print axioms compBase
#print axioms rayRecovery
#print axioms recoverCone
#print axioms rebuildCell
#print axioms rebuild
#print axioms assembledFull
#print axioms assembledFaithful
#print axioms assembledUniversal
#print axioms assembledStack
#print axioms assembledPreserved
#print axioms physicalUniversal
end KUOS.Architecture.DependentOriginationEtaV17
