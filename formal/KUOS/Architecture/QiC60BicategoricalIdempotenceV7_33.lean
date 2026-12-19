import KUOS.Architecture.QiC60DirectionalReflectionV7_32
import Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo
import Mathlib.CategoryTheory.Bicategory.Adjunction.Basic

/-! Idempotence in the bicategory of pseudofunctors and strong transformations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV733
open KUOS.Architecture.QiC60SharedEdgeV732
open KUOS.Architecture.QiC60SharedEdgeV731
open KUOS.Architecture.QiC60SharedEdgeV730
open KUOS.Architecture.QiC60SharedEdgeV729
open KUOS.Architecture.QiC60SharedEdgeV728
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV726
open KUOS.Architecture.QiC60SharedEdgeV725
open KUOS.Architecture.QiC60SharedEdgeV717
open KUOS.Architecture.QiC60SharedEdgeV724
open KUOS.Architecture.QiC60SharedEdgeV716
open KUOS.Architecture.QiC60SharedEdgeV715
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV667
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV719
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV718
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section


open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
variable {a b : Fin 9}

section
variable {D C : Type} [Bicategory.{0,0} D] [Bicategory.{0,0} C]

/-- Rigidity is required only of invertible 2-cells. -/
def selectedV733Rigid (C : Type) [Bicategory.{0,0} C] : Prop :=
  ∀ {P Q : C} {X Y : P ⟶ Q} (i j : X ≅ Y), i = j

theorem selectedV733Compare (h : selectedV733Rigid C) {P Q : C}
    {X Y : P ⟶ Q} (u v : X ⟶ Y) [IsIso u] [IsIso v] : u = v :=
  congrArg CategoryTheory.Iso.hom (h (asIso u) (asIso v))

def selectedV733Lift (h : selectedV733Rigid C) (F G : Pseudofunctor D C)
    (c : ∀ P, F.obj P ⟶ G.obj P)
    (e : ∀ P Q, F.mapFunctor P Q ⋙ Bicategory.postcomp (F.obj P) (c Q) ≅
      G.mapFunctor P Q ⋙ Bicategory.precomp (G.obj Q) (c P)) : F ⟶ G where
  app := c
  naturality := fun {P Q} X => (e P Q).app X
  naturality_naturality := fun {P Q} {_ _} f => (e P Q).hom.naturality f
  naturality_id := by
    intro P
    apply selectedV733Compare h <;> infer_instance
  naturality_comp := by
    intro P Q R X Y
    apply selectedV733Compare h <;> infer_instance

def selectedV733Modify (h : selectedV733Rigid C) {F G : Pseudofunctor D C}
    (u v : F ⟶ G) (e : ∀ P, u.app P ≅ v.app P) : u ≅ v :=
  Pseudofunctor.StrongTrans.isoMk e (by
    intro P Q X
    apply selectedV733Compare h <;> infer_instance)

/-- Parallel invertible modifications coincide by componentwise rigidity. -/
theorem selectedV733Coherence (h : selectedV733Rigid C) {F G : Pseudofunctor D C}
    {u v : F ⟶ G} (i j : u ≅ v) : i = j := by
  apply CategoryTheory.Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro P
  let eval (k : u ≅ v) : u.app P ≅ v.app P :=
    { hom := k.hom.as.app P
      inv := k.inv.as.app P
      hom_inv_id := congrArg (fun m : u ⟶ u => m.as.app P) k.hom_inv_id
      inv_hom_id := congrArg (fun m : v ⟶ v => m.as.app P) k.inv_hom_id }
  exact congrArg CategoryTheory.Iso.hom (h (eval i) (eval j))

end

theorem selectedV733Directed (a b : Fin 9) : selectedV733Rigid (SelectedV725Vertex a b) :=
  fun {P Q} {_ _} i j => selectedV725Thin P.val Q.val i j

theorem selectedV733Path (a b : Fin 9) : selectedV733Rigid (SelectedV717Vertex a b) :=
  fun {P Q} {_ _} i j => selectedV717Thin P.val Q.val i j

variable (A B : SelectedV688Vertex a b)

def selectedV733WrapDirected {E : Type} [Category.{0} E] {H K : E ⥤ SelectedV721Object A B}
    (e : H ≅ K) : H ⋙ selectedV725Post A B B (selectedV725Unit B) ≅
      K ⋙ selectedV725Pre A A B (selectedV725Unit A) :=
  CategoryTheory.Functor.isoWhiskerLeft H (selectedV725Right A B) ≪≫
    CategoryTheory.Functor.rightUnitor H ≪≫ e ≪≫
    (CategoryTheory.Functor.rightUnitor K).symm ≪≫
    CategoryTheory.Functor.isoWhiskerLeft K (selectedV725Left A B).symm

def selectedV733WrapPath {E : Type} [Category.{0} E] {H K : E ⥤ SelectedV717Hom A B}
    (e : H ≅ K) : H ⋙ selectedV717Post A B B (selectedV717Unit B) ≅
      K ⋙ selectedV717Pre A A B (selectedV717Unit A) :=
  CategoryTheory.Functor.isoWhiskerLeft H (selectedV717Right A B) ≪≫
    CategoryTheory.Functor.rightUnitor H ≪≫ e ≪≫
    (CategoryTheory.Functor.rightUnitor K).symm ≪≫
    CategoryTheory.Functor.isoWhiskerLeft K (selectedV717Left A B).symm

theorem selectedV733Units (X : SelectedV721Object A B) :
    ((selectedV729Idempotent A B).app X).inv = (selectedV729Monad A B).η.app
      ((selectedV729Monad A B).obj X) ∧
    ((selectedV729Idempotent A B).app X).inv = (selectedV729Monad A B).map
      ((selectedV729Monad A B).η.app X) := by
  have h := selectedV732Exit A B ((selectedV729Monad A B).obj X)
    ((selectedV729Idempotent A B).app X).inv
    ((selectedV729Monad A B).η.app ((selectedV729Monad A B).obj X))
  exact ⟨h, h.trans (selectedV729Coincide A B X).symm⟩

theorem selectedV733Restricted (P Q : SelectedV725Vertex a b)
    (X : SelectedV726Zero P.val Q.val) :
    IsIso ((selectedV732Unit a b).naturality (a := P) (b := Q) X.val) :=
  (selectedV732Criterion P Q X.val).mpr X.property

variable (a b)

def selectedV733Double := (selectedV732T a b).comp (selectedV732T a b)

def selectedV733Triple := (selectedV733Double a b).comp (selectedV732T a b)

def selectedV733Multiply : (selectedV733Double a b) ⟶ (selectedV732T a b) :=
  selectedV733Lift (selectedV733Directed a b) (selectedV733Double a b) (selectedV732T a b)
    (fun P => selectedV725Unit P.val)
    (fun P Q => selectedV733WrapDirected P.val Q.val
      (selectedV729Idempotent P.val Q.val))

def selectedV733Split : (selectedV732T a b) ⟶ (selectedV733Double a b) :=
  selectedV733Lift (selectedV733Directed a b) (selectedV732T a b) (selectedV733Double a b)
    (fun P => selectedV725Unit P.val)
    (fun P Q => selectedV733WrapDirected P.val Q.val
      (selectedV729Idempotent P.val Q.val).symm)

def selectedV733Inner : (selectedV733Triple a b) ⟶ (selectedV733Double a b) :=
  selectedV733Lift (selectedV733Directed a b) (selectedV733Triple a b) (selectedV733Double a b)
    (fun P => selectedV725Unit P.val)
    (fun P Q => selectedV733WrapDirected P.val Q.val
      (CategoryTheory.Functor.isoWhiskerRight (selectedV729Idempotent P.val Q.val) (selectedV729Monad P.val Q.val).toFunctor))

def selectedV733Outer : (selectedV733Triple a b) ⟶ (selectedV733Double a b) :=
  selectedV733Lift (selectedV733Directed a b) (selectedV733Triple a b) (selectedV733Double a b)
    (fun P => selectedV725Unit P.val)
    (fun P Q => selectedV733WrapDirected P.val Q.val
      (CategoryTheory.Functor.isoWhiskerLeft (selectedV729Monad P.val Q.val).toFunctor (selectedV729Idempotent P.val Q.val)))

def selectedV733CounitL : ((selectedV732T a b).comp (selectedV731Reflection a b)) ⟶ (selectedV731Reflection a b) :=
  selectedV733Lift (selectedV733Path a b) ((selectedV732T a b).comp (selectedV731Reflection a b)) (selectedV731Reflection a b)
    (fun P => selectedV717Unit P.val)
    (fun P Q => selectedV733WrapPath P.val Q.val
      (CategoryTheory.Functor.isoWhiskerLeft (selectedV728Reflection P.val Q.val) (selectedV728Retract P.val Q.val)))

def selectedV733UnitL : (selectedV731Reflection a b) ⟶ ((selectedV732T a b).comp (selectedV731Reflection a b)) :=
  selectedV733Lift (selectedV733Path a b) (selectedV731Reflection a b) ((selectedV732T a b).comp (selectedV731Reflection a b))
    (fun P => selectedV717Unit P.val)
    (fun P Q => selectedV733WrapPath P.val Q.val
      (CategoryTheory.Functor.isoWhiskerLeft (selectedV728Reflection P.val Q.val) (selectedV728Retract P.val Q.val)).symm)

def selectedV733CounitR : ((selectedV726Global a b).comp (selectedV732T a b)) ⟶ (selectedV726Global a b) :=
  selectedV733Lift (selectedV733Directed a b) ((selectedV726Global a b).comp (selectedV732T a b)) (selectedV726Global a b)
    (fun P => selectedV725Unit P.val)
    (fun P Q => selectedV733WrapDirected P.val Q.val
      (CategoryTheory.Functor.isoWhiskerRight (selectedV728Retract P.val Q.val) (selectedV722Comparison P.val Q.val)))

def selectedV733UnitR : (selectedV726Global a b) ⟶ ((selectedV726Global a b).comp (selectedV732T a b)) :=
  selectedV733Lift (selectedV733Directed a b) (selectedV726Global a b) ((selectedV726Global a b).comp (selectedV732T a b))
    (fun P => selectedV725Unit P.val)
    (fun P Q => selectedV733WrapDirected P.val Q.val
      (CategoryTheory.Functor.isoWhiskerRight (selectedV728Retract P.val Q.val) (selectedV722Comparison P.val Q.val)).symm)

def selectedV733Idempotent :
    Bicategory.Equivalence (selectedV733Double a b) (selectedV732T a b) where
  hom := selectedV733Multiply a b
  inv := selectedV733Split a b
  unit := selectedV733Modify (selectedV733Directed a b) (𝟙 (selectedV733Double a b))
    (selectedV733Multiply a b ≫ selectedV733Split a b)
    (fun P => ((selectedV725Left P.val P.val).app (selectedV725Unit P.val)).symm)
  counit := selectedV733Modify (selectedV733Directed a b)
    (selectedV733Split a b ≫ selectedV733Multiply a b) (𝟙 (selectedV732T a b))
    (fun P => (selectedV725Left P.val P.val).app (selectedV725Unit P.val))
  left_triangle := selectedV733Coherence (selectedV733Directed a b) _ _

def selectedV733Associativity :
    selectedV733Inner a b ≫ selectedV733Multiply a b ≅
      selectedV733Outer a b ≫ selectedV733Multiply a b :=
  selectedV733Modify (selectedV733Directed a b) _ _ (fun _ => Iso.refl _)

def selectedV733TriangleL :
    selectedV733UnitL a b ≫ selectedV733CounitL a b ≅ 𝟙 (selectedV731Reflection a b) :=
  selectedV733Modify (selectedV733Path a b) _ _
    (fun P => (selectedV717Left P.val P.val).app (selectedV717Unit P.val))

def selectedV733TriangleR :
    selectedV733UnitR a b ≫ selectedV733CounitR a b ≅ 𝟙 (selectedV726Global a b) :=
  selectedV733Modify (selectedV733Directed a b) _ _
    (fun P => (selectedV725Left P.val P.val).app (selectedV725Unit P.val))

section
variable {i j : Fin 9} (P Q : SelectedV688Vertex i j)

/-- Identify the strong inverse cells with the two images of the original local unit. -/
theorem selectedV733IdentifyL (X : SelectedV721Object P Q) :
    ((selectedV728Retract P Q).app ((selectedV728Reflection P Q).obj X)).inv =
      (selectedV728Reflection P Q).map ((selectedV728Adjunction P Q).unit.app X) :=
  selectedV732Global P Q ((selectedV728Retract P Q).app
    ((selectedV728Reflection P Q).obj X)).symm _ _

theorem selectedV733IdentifyR (X : SelectedV717Hom P Q) :
    (selectedV722Comparison P Q).map ((selectedV728Retract P Q).app X).inv =
      (selectedV728Adjunction P Q).unit.app ((selectedV722Comparison P Q).obj X) :=
  selectedV732Exit P Q ((selectedV722Comparison P Q).obj X) _ _

end

#print axioms selectedV733Rigid
#print axioms selectedV733Compare
#print axioms selectedV733Lift
#print axioms selectedV733Modify
#print axioms selectedV733Coherence
#print axioms selectedV733Directed
#print axioms selectedV733Path
#print axioms selectedV733WrapDirected
#print axioms selectedV733WrapPath
#print axioms selectedV733Units
#print axioms selectedV733Restricted
#print axioms selectedV733Double
#print axioms selectedV733Triple
#print axioms selectedV733Multiply
#print axioms selectedV733Split
#print axioms selectedV733Inner
#print axioms selectedV733Outer
#print axioms selectedV733CounitL
#print axioms selectedV733UnitL
#print axioms selectedV733CounitR
#print axioms selectedV733UnitR
#print axioms selectedV733Idempotent
#print axioms selectedV733Associativity
#print axioms selectedV733TriangleL
#print axioms selectedV733TriangleR
#print axioms selectedV733IdentifyL
#print axioms selectedV733IdentifyR
end
end KUOS.Architecture.QiC60SharedEdgeV733
