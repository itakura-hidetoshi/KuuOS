import KUOS.Architecture.C60PhaseObservationV7
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: powers and arity-correct operations on generalized elements.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV8
open CategoryTheory CategoryTheory.Bicategory Opposite TopologicalSpace TopologicalSpace.Opens
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.DependentOriginationEtaV3 KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.C60PhaseObservationV1 KUOS.Architecture.C60PhaseObservationV2
open KUOS.DependentOriginationHigherStackCarrierV2_9

open KUOS.Architecture.C60PhaseObservationV5
open KUOS.Architecture.DependentOriginationEtaV11

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 128000000
set_option maxRecDepth 32768
noncomputable section

open KUOS.Architecture.C60PhaseObservationV4 KUOS.Architecture.C60PhaseObservationV6
open KUOS.Architecture.DependentOriginationEtaV6

variable {ι : Type} (U : ι → Opens base60) (V : Opens base60)
  (j : ∀ i, U i ⟶ V) (h : V ≤ iSup U)
  {X Y : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)}
  {P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}}

open KUOS.Architecture.C60PhaseObservationV7
variable {A I : Type}

def tuple (a : I → (X ⟶ carrier A)) : X ⟶ carrier (I → A) :=
  completion2MkHom (W := physicalMarks) localizedFaceAtlas (X := X) (Y := carrier (I → A))
    (liftData (X := X) (fun t x i => value (a i) t x)
      (fun t {_ _} m => funext fun i => Discrete.eq_of_hom (((a i).hom.app t).toFunctor.map m))
      (fun k x => funext fun i =>
        Discrete.eq_of_hom (((a i).hom.naturality k).hom.toNatTrans.app x)))

theorem fromCell {a b : X ⟶ carrier A} (m : a ⟶ b) :
    ∀ t x, value a t x = value b t x :=
  fun t x => Discrete.eq_of_hom ((m.hom.as.app t).toNatTrans.app x)

theorem discExt {C : Cat.{0,0}} {F G : C ⟶ Cat.of (X ⟶ carrier A)}
    (m n : F ⟶ G) : m = n := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply thin

def assembleApp (a : I → (P ⟶ Bicategory.yoneda₀ (carrier A))) (Z : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ) :
    P.obj Z ⥤ (Z.unop ⟶ carrier (I → A)) where
  obj x := tuple (fun i => ((a i).app Z).toFunctor.obj x)
  map {u v} m := (Classical.choice ((criterion
    (tuple (fun i => ((a i).app Z).toFunctor.obj u))
    (tuple (fun i => ((a i).app Z).toFunctor.obj v))).mpr (fun t x => funext fun i =>
      fromCell (((a i).app Z).toFunctor.map m) t x))).hom
  map_id _ := by apply thin
  map_comp _ _ := by apply thin

def assemble (a : I → (P ⟶ Bicategory.yoneda₀ (carrier A))) :
    P ⟶ Bicategory.yoneda₀ (carrier (I → A)) where
  app Z := (assembleApp a Z).toCatHom
  naturality f := by
    apply Cat.Hom.isoMk
    refine NatIso.ofComponents (fun x => ?_) (by intros; apply thin)
    exact Classical.choice ((criterion _ _).mpr (fun t y => funext fun i =>
      fromCell (((a i).naturality f).hom.toNatTrans.app x) t y))
  naturality_naturality _ := by apply discExt
  naturality_id _ := by apply discExt
  naturality_comp _ _ := by apply discExt

def projection (A : Type) (i : I) :
    Bicategory.yoneda₀ (carrier (I → A)) ⟶ Bicategory.yoneda₀ (carrier A) :=
  Bicategory.yoneda.map (action (fun v : I → A => v i))

def projectAll (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (I A : Type) :
    (P ⟶ Bicategory.yoneda₀ (carrier (I → A))) ⥤ (I → (P ⟶ Bicategory.yoneda₀ (carrier A))) :=
  CategoryTheory.Functor.pi' (C := fun _ : I => P ⟶ Bicategory.yoneda₀ (carrier A))
    (fun i => Bicategory.postcomp P (projection A i))

theorem parallel {a b : P ⟶ Bicategory.yoneda₀ (carrier A)} (m n : a ⟶ b) : m = n := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro Z
  apply discExt

theorem powers (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (I A : Type) :
    (projectAll P I A).IsEquivalence := by
  let F := projectAll P I A
  letI : F.Faithful := ⟨fun {_ _} {m n} _ => parallel m n⟩
  letI : F.Full := by
    constructor
    intro a b m
    have e : a ≅ b := by
      refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply discExt)
      apply Cat.Hom.isoMk
      refine NatIso.ofComponents (fun x => ?_) (by intros; apply thin)
      exact Classical.choice ((criterion _ _).mpr (fun t y => funext fun i =>
        fromCell (((m i).as.app Z).toNatTrans.app x) t y))
    refine ⟨e.hom, ?_⟩
    funext i
    apply parallel
  letI : F.EssSurj := by
    constructor
    intro a
    refine ⟨assemble a, ⟨?_⟩⟩
    apply CategoryTheory.Pi.isoMk
    intro i
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply discExt)
    apply Cat.Hom.isoMk
    refine NatIso.ofComponents (fun x => ?_) (by intros; apply thin)
    exact Classical.choice ((criterion _ _).mpr (fun _ _ => rfl))
  change F.IsEquivalence
  exact ⟨inferInstance, inferInstance, inferInstance⟩

def constant (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (r : A) :
    P ⟶ Bicategory.yoneda₀ (carrier A) where
  app Z := ((CategoryTheory.Functor.const (P.obj Z)).obj (point Z.unop r)).toCatHom
  naturality f := by
    apply Cat.Hom.isoMk
    refine NatIso.ofComponents (fun x => ?_) (by intros; apply thin)
    exact Classical.choice ((criterion _ _).mpr (fun _ _ => rfl))
  naturality_naturality _ := by apply discExt
  naturality_id _ := by apply discExt
  naturality_comp _ _ := by apply discExt

theorem terminalSource (a : P ⟶ Bicategory.yoneda₀ (carrier Unit)) :
    Nonempty (a ≅ constant P ()) := by
  constructor
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply discExt)
  apply Cat.Hom.isoMk
  refine NatIso.ofComponents (fun x => ?_) (by intros; apply thin)
  exact Classical.choice (terminal ((a.app Z).toFunctor.obj x))

def scalar (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0})
    (r : ↥(ringSheaf.obj.obj (op V))) : P ⟶ Bicategory.yoneda₀ (sectionStack V) :=
  constant P () ≫ Bicategory.yoneda.map (numeral V r)

def scalarFamily (h : V ≤ iSup U) (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0})
    (r : ↥(ringSheaf.obj.obj (op V))) : P ⟶ families U :=
  scalar V P r ≫ (represented U V j h).hom

def scalarReturn (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0})
    (r : ↥(ringSheaf.obj.obj (op V))) :
    (scalarFamily U V j h P r ≫ (represented U V j h).inv) ≅ scalar V P r :=
  (α_ (scalar V P r) (represented U V j h).hom (represented U V j h).inv) ≪≫
    (Bicategory.precomp (Bicategory.yoneda₀ (sectionStack V)) (scalar V P r)).mapIso (represented U V j h).unit.symm ≪≫
    (ρ_ (scalar V P r))

def obsAdd (a b : P ⟶ Bicategory.yoneda₀ (sectionStack V)) : P ⟶ Bicategory.yoneda₀ (sectionStack V) :=
  globalOp V 0 a b

def obsMul (a b : P ⟶ Bicategory.yoneda₀ (sectionStack V)) : P ⟶ Bicategory.yoneda₀ (sectionStack V) :=
  globalOp V 1 a b

def obsNeg (a : P ⟶ Bicategory.yoneda₀ (sectionStack V)) : P ⟶ Bicategory.yoneda₀ (sectionStack V) :=
  globalOp V 2 a a

theorem obsRing (a b c : P ⟶ Bicategory.yoneda₀ (sectionStack V)) :
    Nonempty (obsAdd V (obsAdd V a b) c ≅ obsAdd V a (obsAdd V b c)) ∧
    Nonempty (obsAdd V a b ≅ obsAdd V b a) ∧
    Nonempty (obsAdd V (scalar V P 0) a ≅ a) ∧
    Nonempty (obsAdd V (obsNeg V a) a ≅ scalar V P 0) ∧
    Nonempty (obsMul V (obsMul V a b) c ≅ obsMul V a (obsMul V b c)) ∧
    Nonempty (obsMul V a b ≅ obsMul V b a) ∧
    Nonempty (obsMul V (scalar V P 1) a ≅ a) ∧
    Nonempty (obsMul V a (obsAdd V b c) ≅ obsAdd V (obsMul V a b) (obsMul V a c)) := by
  obtain ⟨p,q,_,_,s,t,_,w⟩ := globalLaws V a b c
  refine ⟨p,q,?_,?_,s,t,?_,w⟩
  all_goals
    constructor
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
    apply Cat.Hom.isoMk
    refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
    let y := (a.app Z).toFunctor.obj x
  · exact Classical.choice (ringLaws y y y).2.2.1
  · exact Classical.choice (ringLaws y y y).2.2.2.1
  · exact Classical.choice (ringLaws y y y).2.2.2.2.2.2.1

def descAdd (a b : P ⟶ families U) : P ⟶ families U :=
  localOp U 0 a b

def descMul (a b : P ⟶ families U) : P ⟶ families U :=
  localOp U 1 a b

def descNeg (a : P ⟶ families U) : P ⟶ families U :=
  localOp U 2 a a

include h in
theorem descRing (a b c : P ⟶ families U) :
    Nonempty (descAdd U (descAdd U a b) c ≅ descAdd U a (descAdd U b c)) ∧
    Nonempty (descAdd U a b ≅ descAdd U b a) ∧
    Nonempty (descAdd U (scalarFamily U V j h P 0) a ≅ a) ∧
    Nonempty (descAdd U (descNeg U a) a ≅ scalarFamily U V j h P 0) ∧
    Nonempty (descMul U (descMul U a b) c ≅ descMul U a (descMul U b c)) ∧
    Nonempty (descMul U a b ≅ descMul U b a) ∧
    Nonempty (descMul U (scalarFamily U V j h P 1) a ≅ a) ∧
    Nonempty (descMul U a (descAdd U b c) ≅ descAdd U (descMul U a b) (descMul U a c)) := by
  obtain ⟨p,q,_,_,s,t,_,w⟩ := localLaws U a b c
  refine ⟨p,q,?_,?_,s,t,?_,w⟩
  all_goals
    constructor
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
    apply componentIso
    intro x i
    let y := (((a.app Z).toFunctor.obj x).obj i)
  · exact Classical.choice (ringLaws y y y).2.2.1
  · exact Classical.choice (ringLaws y y y).2.2.2.1
  · exact Classical.choice (ringLaws y y y).2.2.2.2.2.2.1

include h in
theorem negBoth (a : P ⟶ Bicategory.yoneda₀ (sectionStack V)) (b : P ⟶ families U) :
    Nonempty ((obsNeg V a ≫ (represented U V j h).hom) ≅ descNeg U (a ≫ (represented U V j h).hom)) ∧
    Nonempty ((descNeg U b ≫ (represented U V j h).inv) ≅ obsNeg V (b ≫ (represented U V j h).inv)) :=
  ⟨⟨forward U V j h 2 a a⟩, ⟨backwardOp U V j h 2 b b⟩⟩

end
#print axioms tuple
#print axioms fromCell
#print axioms discExt
#print axioms assembleApp
#print axioms assemble
#print axioms projection
#print axioms projectAll
#print axioms parallel
#print axioms powers
#print axioms constant
#print axioms terminalSource
#print axioms scalar
#print axioms scalarFamily
#print axioms scalarReturn
#print axioms obsAdd
#print axioms obsMul
#print axioms obsNeg
#print axioms obsRing
#print axioms descAdd
#print axioms descMul
#print axioms descNeg
#print axioms descRing
#print axioms negBoth
end KUOS.Architecture.C60PhaseObservationV8
