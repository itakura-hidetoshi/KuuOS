import KUOS.Architecture.QiC60FactorBudgetV7_41
import Mathlib.CategoryTheory.Filtered.Basic
import Mathlib.CategoryTheory.Comma.StructuredArrow.Basic

/-! Filtered entrances and simultaneous genuine minima.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV740
open KUOS.Architecture.QiC60SharedEdgeV739
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV737
open KUOS.Architecture.QiC60SharedEdgeV736
open KUOS.Architecture.QiC60SharedEdgeV734
open KUOS.Architecture.QiC60SharedEdgeV733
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




/-- Outgoing arrows from a minimal object are invertible. A common target
then supplies a factor, and a genuine coequalizing arrow gives uniqueness. -/
theorem selectedV742Terminal {C : Type} [Category.{0} C] (X : C)
    [IsFiltered C] (rigid : ∀ {Y : C} (f : X ⟶ Y), IsIso f) :
    Nonempty (IsTerminal X) := by
  let lift (Y : C) : Y ⟶ X := by
    letI := rigid (IsFiltered.rightToMax Y X)
    exact IsFiltered.leftToMax Y X ≫ inv (IsFiltered.rightToMax Y X)
  refine ⟨IsTerminal.ofUniqueHom lift ?_⟩
  intro Y f
  letI := rigid (IsFiltered.coeqHom f (lift Y))
  exact (cancel_mono (IsFiltered.coeqHom f (lift Y))).mp
    (IsFiltered.coeq_condition f (lift Y))

variable {a b : Fin 9}
variable (A B : SelectedV688Vertex a b) (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

def selectedV742Profile (X : E₂) (q : SelectedV623Flag) (e : Edge) : Nat :=
  selectedV718Weight A B (Site.face (selectedV623Face q))
    (X.hom.val (Site.face (selectedV623Face q))) ⟨q,le_rfl⟩ e

def selectedV742Rank (X : E₂) : Nat :=
  ∑ i : SelectedV623Flag × Edge, selectedV742Profile A B D X i.1 i.2

theorem selectedV742Balance {X Y : E₂} (f : X ⟶ Y) (q : SelectedV623Flag) (e : Edge) :
    selectedV742Profile A B D X q e =
      selectedV709Weight A B f.left q e + selectedV742Profile A B D Y q e := by
  unfold selectedV742Profile
  rw [← CostructuredArrow.w f]
  exact selectedV723Pre A B Y.hom (t := Site.face (selectedV623Face q)) ⟨q,le_rfl⟩ e f.left

theorem selectedV742Order {X Y : E₂} (f : X ⟶ Y) (q : SelectedV623Flag) (e : Edge) :
    selectedV742Profile A B D Y q e ≤ selectedV742Profile A B D X q e := by
  rw [selectedV742Balance A B D f q e]
  exact Nat.le_add_left _ _

theorem selectedV742Decrease {X Y : E₂} (f : X ⟶ Y) :
    selectedV742Rank A B D Y ≤ selectedV742Rank A B D X :=
  Finset.sum_le_sum fun i _ => selectedV742Order A B D f i.1 i.2

theorem selectedV742Rigid {X Y : E₂} (f : X ⟶ Y) :
    IsIso f ↔ selectedV742Rank A B D X = selectedV742Rank A B D Y := by
  constructor
  · intro h
    exact Nat.le_antisymm (selectedV742Decrease A B D (inv f)) (selectedV742Decrease A B D f)
  · intro h
    have eq := (Finset.sum_eq_sum_iff_of_le
      (s := (Finset.univ : Finset (SelectedV623Flag × Edge)))
      (fun i _ => selectedV742Order A B D f i.1 i.2)).mp h.symm
    haveI : IsIso f.left := by
      apply (selectedV709Classification A B f.left).mpr
      intro q e
      have he : selectedV742Profile A B D Y q e = selectedV742Profile A B D X q e :=
        eq (q,e) (Finset.mem_univ _)
      have hb := selectedV742Balance A B D f q e
      omega
    let i : X ≅ Y := CostructuredArrow.isoMk (asIso f.left) (CostructuredArrow.w f)
    have he : f = i.hom := CostructuredArrow.hom_ext _ _ rfl
    rw [he]
    infer_instance

theorem selectedV742Minimum (h : Nonempty E₂) :
    ∃ X : E₂, ∀ Y : E₂, selectedV742Rank A B D X ≤ selectedV742Rank A B D Y := by
  classical
  obtain ⟨Z⟩ := h
  have ex : ∃ n : Nat, ∃ X : E₂, selectedV742Rank A B D X = n := ⟨_,Z,rfl⟩
  obtain ⟨X,hX⟩ := Nat.find_spec ex
  exact ⟨X,fun Y => hX.le.trans (Nat.find_min' ex ⟨Y,rfl⟩)⟩

theorem selectedV742Criterion (X : E₂) :
    Nonempty (IsTerminal X) ↔ IsFiltered E₂ ∧
      ∀ Y : E₂, selectedV742Rank A B D X ≤ selectedV742Rank A B D Y := by
  constructor
  · rintro ⟨h⟩
    exact ⟨IsFiltered.of_isTerminal _ h,fun Y => selectedV742Decrease A B D (h.from Y)⟩
  · rintro ⟨hf,hm⟩
    apply selectedV742Terminal X
    intro Y f
    exact (selectedV742Rigid A B D f).mpr
      (Nat.le_antisymm (hm Y) (selectedV742Decrease A B D f))

theorem selectedV742Filtered :
    (∃ X : E₂, Nonempty (IsTerminal X)) ↔ IsFiltered E₂ := by
  constructor
  · rintro ⟨X,h⟩
    exact ((selectedV742Criterion A B D X).mp h).1
  · intro hf
    obtain ⟨X,hX⟩ := selectedV742Minimum A B D IsFiltered.nonempty
    exact ⟨X,(selectedV742Criterion A B D X).mpr ⟨hf,hX⟩⟩

theorem selectedV742Universal :
    (∃ G, ∃ r : (R₂).obj G ⟶ D, ∀ U, ∀ f : (R₂).obj U ⟶ D,
      ∃! g : U ⟶ G, (R₂).map g ≫ r = f) ↔ IsFiltered E₂ := by
  rw [← selectedV742Filtered A B D]
  constructor
  · rintro ⟨G,r,hr⟩
    let X : E₂ := CostructuredArrow.mk r
    have aux (Y : E₂) : ∃ g : Y.left ⟶ G, (R₂).map g ≫ r = Y.hom ∧
        ∀ k : Y.left ⟶ G, (R₂).map k ≫ r = Y.hom → k = g := hr Y.left Y.hom
    choose g fac uniq using aux
    refine ⟨X,⟨IsTerminal.ofUniqueHom (fun Y => CostructuredArrow.homMk (g Y) (fac Y)) ?_⟩⟩
    intro Y f
    exact CostructuredArrow.hom_ext _ _ (uniq Y f.left (CostructuredArrow.w f))
  · rintro ⟨X,⟨h⟩⟩
    exact ⟨X.left,X.hom,fun _ f =>
      CostructuredArrow.IsUniversal.existsUnique h (CostructuredArrow.mk f)⟩

theorem selectedV742Faces :
    (∀ P : Polygon, ∃ V, ∃ c : selectedV738Cone A B D P V,
      selectedV738Terminal A B D P c) ↔ IsFiltered E₂ :=
  (selectedV739Universal A B D).symm.trans (selectedV742Universal A B D)

theorem selectedV742Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔
      ∀ Y : SelectedV721Object A B, IsFiltered (CostructuredArrow (R₂) Y) :=
  (selectedV739Adjunction A B).trans (forall_congr' fun Y => selectedV742Faces A B Y)

theorem selectedV742Simultaneous (X : E₂) :
    Nonempty (IsTerminal X) ↔ IsFiltered E₂ ∧
      ∀ q e m, selectedV741Realized A B D q e m → selectedV742Profile A B D X q e ≤ m := by
  constructor
  · rintro ⟨h⟩
    refine ⟨IsFiltered.of_isTerminal _ h,?_⟩
    rintro q e m ⟨U,r,rfl⟩
    exact selectedV742Order A B D (h.from (CostructuredArrow.mk r)) q e
  · rintro ⟨hf,hm⟩
    apply (selectedV742Criterion A B D X).mpr
    refine ⟨hf,fun Y => Finset.sum_le_sum ?_⟩
    intro i _
    exact hm i.1 i.2 _ ⟨Y.left,Y.hom,rfl⟩

theorem selectedV742Saturation (X : E₂) (h : IsTerminal X)
    (q : SelectedV623Flag) (e : Edge) :
    selectedV741Realized A B D q e (selectedV741Budget A B D q e) ↔
      ∀ n ∈ Finset.range (D.family (Site.face (selectedV623Face q))).1.length,
        ∃ s : SelectedV737Support q,
          selectedV741Weight s.val (X.hom.val s.val) ⟨q,s.property⟩ e n = 0 := by
  rw [← selectedV741Sharp A B D q e X.left X.hom]
  constructor
  · intro hr
    exact Nat.le_antisymm (selectedV741Necessary A B D q e X.left X.hom)
      (((selectedV742Simultaneous A B D X).mp ⟨h⟩).2 q e _ hr)
  · intro he
    exact ⟨X.left,X.hom,he.symm⟩

#print axioms selectedV742Terminal
#print axioms selectedV742Profile
#print axioms selectedV742Rank
#print axioms selectedV742Balance
#print axioms selectedV742Order
#print axioms selectedV742Decrease
#print axioms selectedV742Rigid
#print axioms selectedV742Minimum
#print axioms selectedV742Criterion
#print axioms selectedV742Filtered
#print axioms selectedV742Universal
#print axioms selectedV742Faces
#print axioms selectedV742Adjunction
#print axioms selectedV742Simultaneous
#print axioms selectedV742Saturation
end
end KUOS.Architecture.QiC60SharedEdgeV742
