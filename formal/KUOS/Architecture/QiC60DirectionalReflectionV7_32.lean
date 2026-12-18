import KUOS.Architecture.QiC60ReflectionPseudofunctorV7_31
import Mathlib.CategoryTheory.Bicategory.NaturalTransformation.Pseudo

/-! Directional unit and strong counit for bicategorical reflection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV732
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

variable {a b : Fin 9}
variable (A B : SelectedV688Vertex a b)

/-- Only this particular Hom is asserted to be thin. -/
theorem selectedV732Exit (D : SelectedV721Object A B)
    (f g : D ⟶ (selectedV729Monad A B).obj D) : f = g := by
  apply selectedV727Ext A B (selectedV729Reflected A B D) f g
  intro P
  let u := ((selectedV728Adjunction A B).unit.app D).val (Site.face P)
  letI : IsIso u := selectedV728Face A B D P
  exact (selectedV720Rigid A B (Site.face P) (f.val (Site.face P)) (asIso u)).trans
    (selectedV720Rigid A B (Site.face P) (g.val (Site.face P)) (asIso u)).symm

theorem selectedV732Transport (D : SelectedV721Object A B)
    {X Y : SelectedV721Object A B}
    (i : X ≅ D) (j : Y ≅ (selectedV729Monad A B).obj D) (f g : X ⟶ Y) : f = g := by
  apply (cancel_epi i.inv).mp
  apply (cancel_mono j.hom).mp
  exact selectedV732Exit A B D _ _

theorem selectedV732Global {X Y : SelectedV717Hom A B}
    (i : X ≅ Y) (f g : X ⟶ Y) : f = g := by
  let R := selectedV722Comparison A B
  letI : R.Faithful := (selectedV723Full A B).faithful
  apply (cancel_mono i.inv).mp
  apply R.map_injective
  exact (selectedV723End A B _).trans (selectedV723End A B _).symm

/-- Compose three naturality squares without cancelling a noninvertible cell. -/
theorem selectedV732Square {C : Type} [Category.{0} C]
    {U V W Z U' V' W' Z' : C}
    {p : U ⟶ V} {q : V ⟶ W} {r : W ⟶ Z}
    {p' : U' ⟶ V'} {q' : V' ⟶ W'} {r' : W' ⟶ Z'}
    {u : U ⟶ U'} {v : V ⟶ V'} {w : W ⟶ W'} {z : Z ⟶ Z'}
    (h : u ≫ p' = p ≫ v) (k : v ≫ q' = q ≫ w) (l : w ≫ r' = r ≫ z) :
    u ≫ p' ≫ q' ≫ r' = (p ≫ q ≫ r) ≫ z := by
  rw [← Category.assoc, h, Category.assoc, ← Category.assoc v, k,
    Category.assoc q, l, Category.assoc, Category.assoc]

def selectedV732T (a b : Fin 9) :=
  (selectedV731Reflection a b).comp (selectedV726Global a b)

def selectedV732S (a b : Fin 9) :=
  (selectedV726Global a b).comp (selectedV731Reflection a b)

def selectedV732Cell (D : SelectedV721Object A B) :
    (selectedV724Compose A B B).obj (D,selectedV725Unit B) ⟶
      (selectedV724Compose A A B).obj (selectedV725Unit A,(selectedV729Monad A B).obj D) :=
  ((selectedV725Right A B).app D).hom ≫ (selectedV728Adjunction A B).unit.app D ≫
    ((selectedV725Left A B).app ((selectedV729Monad A B).obj D)).inv

def selectedV732Unit (a b : Fin 9) :
    CategoryTheory.Oplax.OplaxTrans
      (Pseudofunctor.id (SelectedV725Vertex a b)).toOplax
      (selectedV732T a b).toOplax where
  app P := selectedV725Unit P.val
  naturality := fun {P Q} X => selectedV732Cell P.val Q.val X
  naturality_naturality := fun {P Q} {_ _} f => selectedV732Square
    ((selectedV725Right P.val Q.val).hom.naturality f)
    (selectedV728Factor P.val Q.val f).symm
    ((selectedV725Left P.val Q.val).inv.naturality ((selectedV729Monad P.val Q.val).map f))
  naturality_id := fun P =>
    selectedV732Transport P.val P.val (selectedV725Unit P.val)
      ((selectedV725Right P.val P.val).app (selectedV725Unit P.val))
      (((selectedV725Left P.val P.val).app (selectedV725Unit P.val)) ≪≫
        ((selectedV732T a b).mapId P).symm) _ _
  naturality_comp := fun {P Q R} X Y =>
    selectedV732Transport P.val R.val ((selectedV724Compose P.val Q.val R.val).obj (X,Y))
      ((selectedV725Right P.val R.val).app ((selectedV724Compose P.val Q.val R.val).obj (X,Y)))
      (((selectedV725Left P.val R.val).app ((selectedV724Compose P.val Q.val R.val).obj
        ((selectedV732T a b).map X,(selectedV732T a b).map Y))) ≪≫
          ((selectedV732T a b).mapComp X Y).symm) _ _

def selectedV732Counit (a b : Fin 9) :
    Pseudofunctor.StrongTrans (selectedV732S a b)
      (Pseudofunctor.id (SelectedV717Vertex a b)) where
  app P := selectedV717Unit P.val
  naturality := fun {P Q} X =>
    (selectedV717Right P.val Q.val).app ((selectedV732S a b).map X) ≪≫
    (selectedV728Retract P.val Q.val).app X ≪≫
    ((selectedV717Left P.val Q.val).app X).symm
  naturality_naturality := fun {P Q} {_ _} f => selectedV732Square
    ((selectedV717Right P.val Q.val).hom.naturality ((selectedV732S a b).map₂ f))
    ((selectedV728Retract P.val Q.val).hom.naturality f)
    ((selectedV717Left P.val Q.val).inv.naturality f)
  naturality_id := fun P => selectedV732Global P.val P.val
    ((selectedV717Right P.val P.val).app ((selectedV732S a b).map (𝟙 P)) ≪≫
      (selectedV732S a b).mapId P ≪≫
      ((selectedV717Left P.val P.val).app (selectedV717Unit P.val)).symm) _ _
  naturality_comp := fun {P Q R} X Y => selectedV732Global P.val R.val
    ((selectedV717Right P.val R.val).app ((selectedV732S a b).map (X ≫ Y)) ≪≫
      (selectedV728Retract P.val R.val).app (X ≫ Y) ≪≫
      ((selectedV717Left P.val R.val).app (X ≫ Y)).symm) _ _

theorem selectedV732Criterion (P Q : SelectedV725Vertex a b)
    (X : SelectedV721Object P.val Q.val) :
    IsIso ((selectedV732Unit a b).naturality (a := P) (b := Q) X) ↔
      selectedV720Zero P.val Q.val X.family X.glue := by
  let i := (selectedV725Right P.val Q.val).app X
  let j := (selectedV725Left P.val Q.val).app ((selectedV729Monad P.val Q.val).obj X)
  constructor
  · intro h
    letI := h
    exact (selectedV729Return P.val Q.val X).mp
      ⟨j.inv ≫ inv ((selectedV732Unit a b).naturality (a := P) (b := Q) X) ≫ i.hom⟩
  · intro h
    letI := (selectedV728Zero P.val Q.val X).mpr h
    change IsIso (i.hom ≫ (selectedV728Adjunction P.val Q.val).unit.app X ≫ j.inv)
    infer_instance

theorem selectedV732NoUpgrade :
    ¬ (∀ (P Q : SelectedV725Vertex 0 0) (X : P ⟶ Q),
      IsIso ((selectedV732Unit 0 0).naturality X)) := by
  intro h
  obtain ⟨P,X,_,z⟩ := selectedV731Obstruction
  let U : SelectedV725Vertex 0 0 := ⟨P⟩
  letI := h U U X
  exact z.false (inv ((selectedV732Unit 0 0).naturality (a := U) (b := U) X))

#print axioms selectedV732Exit
#print axioms selectedV732Transport
#print axioms selectedV732Global
#print axioms selectedV732Square
#print axioms selectedV732T
#print axioms selectedV732S
#print axioms selectedV732Cell
#print axioms selectedV732Unit
#print axioms selectedV732Counit
#print axioms selectedV732Criterion
#print axioms selectedV732NoUpgrade
end
end KUOS.Architecture.QiC60SharedEdgeV732
