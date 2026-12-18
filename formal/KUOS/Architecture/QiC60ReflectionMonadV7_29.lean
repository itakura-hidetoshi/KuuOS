import KUOS.Architecture.QiC60ReflectionV7_28
import Mathlib.CategoryTheory.Monad.Adjunction

/-! Idempotent reflection, return arrows and algebra structures.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV729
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

def selectedV729Monad : CategoryTheory.Monad (SelectedV721Object A B) :=
  (selectedV728Adjunction A B).toMonad

theorem selectedV729Mu : IsIso (selectedV729Monad A B).μ := by
  letI := selectedV728Counit A B
  change IsIso (CategoryTheory.Functor.whiskerRight (CategoryTheory.Functor.whiskerLeft (selectedV728Reflection A B)
    (selectedV728Adjunction A B).counit) (selectedV722Comparison A B))
  infer_instance

def selectedV729Idempotent :
    (selectedV729Monad A B).toFunctor ⋙ (selectedV729Monad A B).toFunctor ≅
      (selectedV729Monad A B).toFunctor := by
  letI := selectedV729Mu A B
  exact asIso (selectedV729Monad A B).μ

variable (D : SelectedV721Object A B)

theorem selectedV729Coincide :
    (selectedV729Monad A B).map ((selectedV729Monad A B).η.app D) =
      (selectedV729Monad A B).η.app ((selectedV729Monad A B).obj D) := by
  letI := selectedV729Mu A B
  exact (selectedV729Monad A B).map_unit_app D

theorem selectedV729Reflected :
    selectedV720Zero A B ((selectedV729Monad A B).obj D).family
      ((selectedV729Monad A B).obj D).glue :=
  selectedV727Zero A B ((selectedV728Reflection A B).obj D)

theorem selectedV729Return :
    Nonempty ((selectedV729Monad A B).obj D ⟶ D) ↔
      selectedV720Zero A B D.family D.glue :=
  (selectedV723Return A B ((selectedV729Monad A B).η.app D)).trans
    (selectedV728Zero A B D)

theorem selectedV729Fixed :
    Nonempty (D ≅ (selectedV729Monad A B).obj D) ↔
      selectedV720Zero A B D.family D.glue := by
  constructor
  · rintro ⟨i⟩
    exact (selectedV729Return A B D).mp ⟨i.inv⟩
  · intro z
    letI := (selectedV728Zero A B D).mpr z
    exact ⟨asIso ((selectedV728Adjunction A B).unit.app D)⟩

theorem selectedV729Unique :
    (∃! r : (selectedV729Monad A B).obj D ⟶ D, (selectedV729Monad A B).η.app D ≫ r = 𝟙 D) ↔
      selectedV720Zero A B D.family D.glue := by
  constructor
  · rintro ⟨r,_,_⟩
    exact (selectedV729Return A B D).mp ⟨r⟩
  · intro z
    letI : IsIso ((selectedV729Monad A B).η.app D) := (selectedV728Zero A B D).mpr z
    refine ⟨inv ((selectedV729Monad A B).η.app D), selectedV723End A B _, ?_⟩
    intro r _
    apply (cancel_epi ((selectedV729Monad A B).η.app D)).mp
    exact (selectedV723End A B ((selectedV729Monad A B).η.app D ≫ r)).trans
      (selectedV723End A B _).symm

def selectedV729Algebra (r : (selectedV729Monad A B).obj D ⟶ D) :
    (selectedV729Monad A B).Algebra where
  A := D
  a := r
  unit := selectedV723End A B _
  assoc := by
    let T := selectedV729Monad A B
    haveI : IsIso (T.η.app (T.obj D)) :=
      (selectedV728Zero A B _).mpr (selectedV729Reflected A B D)
    change T.μ.app D ≫ r = T.map r ≫ r
    apply (cancel_epi (T.η.app (T.obj D))).mp
    rw [← Category.assoc, T.left_unit, Category.id_comp, ← Category.assoc,
      ← CategoryTheory.Monad.unit_naturality _ T r, Category.assoc, selectedV723End A B (T.η.app D ≫ r)]
    exact (Category.comp_id r).symm

theorem selectedV729Carrier :
    (∃ X : (selectedV729Monad A B).Algebra, X.A = D) ↔
      selectedV720Zero A B D.family D.glue := by
  constructor
  · rintro ⟨X,rfl⟩
    exact (selectedV729Return A B X.A).mp ⟨X.a⟩
  · intro z
    obtain ⟨r⟩ := (selectedV729Return A B D).mpr z
    exact ⟨selectedV729Algebra A B D r,rfl⟩

theorem selectedV729Weight :
    (∀ (s : Site) (q : SelectedV623Over s) (e : Edge),
      selectedV718Weight A B s (((selectedV729Monad A B).η.app D).val s) q e = 0) ↔
      selectedV720Zero A B D.family D.glue := by
  refine Iff.trans ?_ (selectedV728Zero A B D)
  rw [selectedV721Iso]
  exact forall_congr' fun s =>
    (selectedV718Classification A B s (((selectedV729Monad A B).η.app D).val s)).symm

theorem selectedV729Faces :
    (∀ (s : Site) (q : SelectedV623Over s) (e : Edge),
      selectedV720Weight A B D.family D.glue
        (show s ≤ Site.face (selectedV623Face q.val) from q.property) ⟨q.val, le_rfl⟩ e = 0) ↔
      selectedV720Zero A B D.family D.glue := by
  refine Iff.trans ?_ (selectedV729Weight A B D)
  exact forall_congr' fun s => forall_congr' fun q => forall_congr' fun e =>
    iff_of_eq (congrArg (fun n => n = 0) (selectedV728Weight A B D s q e).symm)

theorem selectedV729Horizontal (C : SelectedV688Vertex a b) (E : SelectedV721Object B C) :
    Nonempty (selectedV724Object A B C D E ≅
      (selectedV729Monad A C).obj (selectedV724Object A B C D E)) ↔
    Nonempty (D ≅ (selectedV729Monad A B).obj D) ∧
      Nonempty (E ≅ (selectedV729Monad B C).obj E) := by
  rw [selectedV729Fixed, selectedV729Fixed, selectedV729Fixed]
  exact selectedV724Zero A B C D E

theorem selectedV729Closed :
    ∃ (P : SelectedV688Vertex 0 0) (X : SelectedV721Object P P),
      (∃ (s t : Site) (h : s ≤ t) (q : SelectedV623Over t) (e : Edge),
        selectedV720Weight P P X.family X.glue h q e = 1) ∧
      IsEmpty ((selectedV729Monad P P).obj X ⟶ X) ∧
      ¬ ∃ Y : (selectedV729Monad P P).Algebra, Y.A = X := by
  obtain ⟨P,X,pos,_,hn⟩ := selectedV728Closed
  have nz := mt (selectedV728Zero P P X).mpr hn
  exact ⟨P,X,pos,⟨fun r => nz ((selectedV729Return P P X).mp ⟨r⟩)⟩,
    mt (selectedV729Carrier P P X).mp nz⟩

#print axioms selectedV729Monad
#print axioms selectedV729Mu
#print axioms selectedV729Idempotent
#print axioms selectedV729Coincide
#print axioms selectedV729Reflected
#print axioms selectedV729Return
#print axioms selectedV729Fixed
#print axioms selectedV729Unique
#print axioms selectedV729Algebra
#print axioms selectedV729Carrier
#print axioms selectedV729Weight
#print axioms selectedV729Faces
#print axioms selectedV729Horizontal
#print axioms selectedV729Closed
end
end KUOS.Architecture.QiC60SharedEdgeV729
