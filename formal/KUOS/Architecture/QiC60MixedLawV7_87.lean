import KUOS.Architecture.QiC60OrderAbsorptionV7_86

/-! A unique mixed distributive law with potentially irreversible components.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV787
open KUOS.Architecture.QiC60SharedEdgeV786
open KUOS.Architecture.QiC60SharedEdgeV785
open KUOS.Architecture.QiC60SharedEdgeV729
open KUOS.Architecture.QiC60SharedEdgeV784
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

section Mixed
variable {E : Type} [Category.{0} E] (T : CategoryTheory.Monad E) (C : CategoryTheory.Comonad E)
variable (d : C.toFunctor ⋙ T.toFunctor ⟶ T.toFunctor ⋙ C.toFunctor)

/-- The four component equations for a monad over a comonad. -/
def selectedV787Law : Prop :=
  (∀ X, T.η.app (C.obj X) ≫ d.app X = C.map (T.η.app X)) ∧
  (∀ X, d.app X ≫ C.ε.app (T.obj X) = T.map (C.ε.app X)) ∧
  (∀ X, T.μ.app (C.obj X) ≫ d.app X =
    T.map (d.app X) ≫ d.app (T.obj X) ≫ C.map (T.μ.app X)) ∧
  ∀ X, d.app X ≫ C.δ.app (T.obj X) =
    T.map (C.δ.app X) ≫ d.app (C.obj X) ≫ C.map (d.app X)

def selectedV787Square : Prop :=
  ∀ X, T.η.app (C.obj X) ≫ d.app X ≫ C.ε.app (T.obj X) = C.ε.app X ≫ T.η.app X

theorem selectedV787FromUnit
    (h : ∀ X, T.η.app (C.obj X) ≫ d.app X = C.map (T.η.app X)) :
    selectedV787Square T C d := by
  intro X
  rw [← Category.assoc,h,C.counit_naturality]
  rfl

theorem selectedV787FromCounit
    (h : ∀ X, d.app X ≫ C.ε.app (T.obj X) = T.map (C.ε.app X)) :
    selectedV787Square T C d := by
  intro X
  rw [h,← T.unit_naturality]
  rfl

theorem selectedV787Unit (h : selectedV787Square T C d)
    (k : ∀ X, Mono (C.ε.app (T.obj X))) (X : E) :
    T.η.app (C.obj X) ≫ d.app X = C.map (T.η.app X) := by
  letI := k X
  apply (cancel_mono (C.ε.app (T.obj X))).mp
  rw [Category.assoc,h X,C.counit_naturality]
  rfl

theorem selectedV787Counit (h : selectedV787Square T C d)
    (k : ∀ X, Epi (T.η.app (C.obj X))) (X : E) :
    d.app X ≫ C.ε.app (T.obj X) = T.map (C.ε.app X) := by
  letI := k X
  apply (cancel_epi (T.η.app (C.obj X))).mp
  rw [h X,← T.unit_naturality]
  rfl

theorem selectedV787Mul (k : ∀ X, Epi (T.η.app (T.obj X)))
    (h : ∀ X, T.η.app (C.obj X) ≫ d.app X = C.map (T.η.app X)) (X : E) :
    T.μ.app (C.obj X) ≫ d.app X =
      T.map (d.app X) ≫ d.app (T.obj X) ≫ C.map (T.μ.app X) := by
  letI := k (C.obj X)
  apply (cancel_epi (T.η.app (T.obj (C.obj X)))).mp
  erw [← Category.assoc,T.left_unit,Category.id_comp,← Category.assoc,
    ← T.unit_naturality,Category.assoc,← Category.assoc (T.η.app (C.obj (T.obj X))),
    h (T.obj X),← C.map_comp,T.left_unit,C.map_id,Category.comp_id]

theorem selectedV787Comul (k : ∀ X, Mono (C.ε.app (C.obj X)))
    (h : ∀ X, d.app X ≫ C.ε.app (T.obj X) = T.map (C.ε.app X)) (X : E) :
    d.app X ≫ C.δ.app (T.obj X) =
      T.map (C.δ.app X) ≫ d.app (C.obj X) ≫ C.map (d.app X) := by
  letI := k (T.obj X)
  apply (cancel_mono (C.ε.app (C.obj (T.obj X)))).mp
  erw [Category.assoc,C.left_counit,Category.comp_id,Category.assoc,Category.assoc,
    C.counit_naturality,← Category.assoc (d.app (C.obj X)),h (C.obj X),
    ← Category.assoc,← T.map_comp,C.left_counit,T.map_id,Category.id_comp]

theorem selectedV787Criterion
    (u : ∀ X, Epi (T.η.app (C.obj X))) (v : ∀ X, Mono (C.ε.app (T.obj X)))
    (m : ∀ X, Epi (T.η.app (T.obj X))) (n : ∀ X, Mono (C.ε.app (C.obj X))) :
    selectedV787Law T C d ↔ selectedV787Square T C d := by
  refine ⟨fun l => selectedV787FromUnit T C d l.1,fun h => ?_⟩
  have a := selectedV787Unit T C d h v
  have b := selectedV787Counit T C d h u
  exact ⟨a,b,selectedV787Mul T C d m a,selectedV787Comul T C d n b⟩

theorem selectedV787Only (u : ∀ X, Epi (T.η.app (C.obj X)))
    (f : C.toFunctor ⋙ T.toFunctor ⟶ T.toFunctor ⋙ C.toFunctor)
    (hd : selectedV787Law T C d) (hf : selectedV787Law T C f) : d = f := by
  apply NatTrans.ext
  funext X
  letI := u X
  exact (cancel_epi (T.η.app (C.obj X))).mp ((hd.1 X).trans (hf.1 X).symm)
end Mixed

variable {a b : Fin 9}
variable (A B : SelectedV688Vertex a b)

theorem selectedV787Rigid {X Y : SelectedV721Object A B} (i : X ≅ Y) (f : X ⟶ Y) :
    f = i.hom := by
  calc
    f = (f ≫ i.inv) ≫ i.hom := by rw [Category.assoc,i.inv_hom_id,Category.comp_id]
    _ = i.hom := by rw [selectedV723End A B (f ≫ i.inv),Category.id_comp]

theorem selectedV787Eta (D : SelectedV721Object A B) :
    (selectedV729Monad A B).η.app ((selectedV786Comonad A B).obj D) = (selectedV786TC A B).inv.app D :=
  selectedV787Rigid A B ((selectedV786TC A B).app D).symm _

theorem selectedV787Eps (D : SelectedV721Object A B) :
    (selectedV786Comonad A B).ε.app ((selectedV729Monad A B).obj D) = (selectedV786CT A B).hom.app D :=
  selectedV787Rigid A B ((selectedV786CT A B).app D) _

theorem selectedV787Recover : selectedV787Square (selectedV729Monad A B) (selectedV786Comonad A B) (selectedV786Order A B) := by
  intro X
  rw [selectedV787Eta,selectedV787Eps]
  exact (selectedV786Recover A B X).trans (selectedV786Image A B X)

theorem selectedV787Epi (D : SelectedV721Object A B) : Epi ((selectedV729Monad A B).η.app ((selectedV786Comonad A B).obj D)) := by
  rw [selectedV787Eta]
  infer_instance

theorem selectedV787Mono (D : SelectedV721Object A B) : Mono ((selectedV786Comonad A B).ε.app ((selectedV729Monad A B).obj D)) := by
  rw [selectedV787Eps]
  infer_instance

theorem selectedV787Mixed : selectedV787Law (selectedV729Monad A B) (selectedV786Comonad A B) (selectedV786Order A B) := by
  have m (X : SelectedV721Object A B) : Epi ((selectedV729Monad A B).η.app ((selectedV729Monad A B).obj X)) := by
    letI : IsIso ((selectedV729Monad A B).η.app ((selectedV729Monad A B).obj X)) :=
      (selectedV728Zero A B _).mpr (selectedV729Reflected A B X)
    infer_instance
  have n (X : SelectedV721Object A B) : Mono ((selectedV786Comonad A B).ε.app ((selectedV786Comonad A B).obj X)) := by
    letI : IsIso ((selectedV786Comonad A B).ε.app ((selectedV786Comonad A B).obj X)) :=
      (selectedV785Zero A B _).mpr (selectedV727Zero A B ((selectedV784Right A B).obj X))
    infer_instance
  exact (selectedV787Criterion (selectedV729Monad A B) (selectedV786Comonad A B) (selectedV786Order A B) (selectedV787Epi A B) (selectedV787Mono A B)
    m n).mpr (selectedV787Recover A B)

theorem selectedV787Unique :
    ∃! d : (selectedV786Comonad A B).toFunctor ⋙ (selectedV729Monad A B).toFunctor ⟶ (selectedV729Monad A B).toFunctor ⋙ (selectedV786Comonad A B).toFunctor,
      selectedV787Law (selectedV729Monad A B) (selectedV786Comonad A B) d :=
  ⟨(selectedV786Order A B),selectedV787Mixed A B,fun d hd =>
    selectedV787Only (selectedV729Monad A B) (selectedV786Comonad A B) d (selectedV787Epi A B) (selectedV786Order A B) hd (selectedV787Mixed A B)⟩

theorem selectedV787Classify
    (d : (selectedV786Comonad A B).toFunctor ⋙ (selectedV729Monad A B).toFunctor ⟶ (selectedV729Monad A B).toFunctor ⋙ (selectedV786Comonad A B).toFunctor) :
    selectedV787Law (selectedV729Monad A B) (selectedV786Comonad A B) d ↔ d = (selectedV786Order A B) := by
  constructor
  · exact fun hd => selectedV787Only (selectedV729Monad A B) (selectedV786Comonad A B) d (selectedV787Epi A B)
      (selectedV786Order A B) hd (selectedV787Mixed A B)
  · rintro rfl
    exact selectedV787Mixed A B

theorem selectedV787Invertible
    (d : (selectedV786Comonad A B).toFunctor ⋙ (selectedV729Monad A B).toFunctor ⟶ (selectedV729Monad A B).toFunctor ⋙ (selectedV786Comonad A B).toFunctor)
    (hd : selectedV787Law (selectedV729Monad A B) (selectedV786Comonad A B) d) (D : SelectedV721Object A B) :
    IsIso (d.app D) ↔ selectedV720Zero A B D.family D.glue := by
  rw [(selectedV787Classify A B d).mp hd]
  exact selectedV786Iso A B D

theorem selectedV787Weight
    (d : (selectedV786Comonad A B).toFunctor ⋙ (selectedV729Monad A B).toFunctor ⟶ (selectedV729Monad A B).toFunctor ⋙ (selectedV786Comonad A B).toFunctor)
    (hd : selectedV787Law (selectedV729Monad A B) (selectedV786Comonad A B) d) (D : SelectedV721Object A B)
    (s : Site) (q : SelectedV623Over s) (e : Edge) :
    selectedV718Weight A B s ((d.app D).val s) q e =
      selectedV709Weight A B ((selectedV785Compare A B).app D) q.val e := by
  rw [(selectedV787Classify A B d).mp hd]
  exact selectedV786Weight A B D s q e

theorem selectedV787Closed :
    ∃ U : SelectedV688Vertex 0 0,
      selectedV787Law (selectedV729Monad U U) (selectedV786Comonad U U) (selectedV786Order U U) ∧
      ∃ (Y : SelectedV721Object U U) (p : SelectedV623Flag),
        (∀ e : Edge, selectedV718Weight U U (Site.face (selectedV623Face p))
          (((selectedV786Order U U).app Y).val (Site.face (selectedV623Face p))) ⟨p,le_rfl⟩ e = 1) ∧
        IsEmpty (((selectedV729Monad U U).toFunctor ⋙ (selectedV786Comonad U U).toFunctor).obj Y ⟶
          ((selectedV786Comonad U U).toFunctor ⋙ (selectedV729Monad U U).toFunctor).obj Y) := by
  obtain ⟨U,Y,p,h,bad⟩ := selectedV786Closed
  exact ⟨U,selectedV787Mixed U U,Y,p,h,bad⟩

#print axioms selectedV787Law
#print axioms selectedV787Square
#print axioms selectedV787FromUnit
#print axioms selectedV787FromCounit
#print axioms selectedV787Unit
#print axioms selectedV787Counit
#print axioms selectedV787Mul
#print axioms selectedV787Comul
#print axioms selectedV787Criterion
#print axioms selectedV787Only
#print axioms selectedV787Rigid
#print axioms selectedV787Eta
#print axioms selectedV787Eps
#print axioms selectedV787Recover
#print axioms selectedV787Epi
#print axioms selectedV787Mono
#print axioms selectedV787Mixed
#print axioms selectedV787Unique
#print axioms selectedV787Classify
#print axioms selectedV787Invertible
#print axioms selectedV787Weight
#print axioms selectedV787Closed
end
end KUOS.Architecture.QiC60SharedEdgeV787
