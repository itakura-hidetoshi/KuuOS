import KUOS.Architecture.QiC60AtomicSupportLocalizationV7_45

/-! Transported C60 supports and genuine local peak lifting.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV746
open KUOS.Architecture.QiC60SharedEdgeV745
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV744
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
local notation "H₂" => selectedV688GlobalH
local notation "P₂" => SelectedV688Space selectedV688GlobalH A B
local notation "R₂" => selectedV722Comparison A B
local notation "K₂" => Nat × SelectedV623Flag

def selectedV746Support {U V : P₂} (f : U ⟶ V) (k : K₂) : Prop := by
  rcases U with ⟨p,x⟩
  rcases V with ⟨q,y⟩
  change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H₂ r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk u => exact selectedV745Support p u k.1 k.2

def selectedV746Part {U V : P₂} (f : U ⟶ V) (k : K₂) (e : Edge) : Nat := by
  rcases U with ⟨p,x⟩
  rcases V with ⟨q,y⟩
  change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H₂ r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk u => exact selectedV745Part p u k.1 k.2 e

theorem selectedV746Detect {U V : P₂} (f : U ⟶ V) (k : K₂) :
    selectedV746Support f k ↔ k.1 < U.1.length ∧ ∃ e, 0 < selectedV746Part f k e := by
  rcases U with ⟨p,x⟩
  rcases V with ⟨q,y⟩
  change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H₂ r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk u =>
    have hw := selectedV745SupportWeight p x _ u k.1 k.2
    exact ⟨fun h => ⟨selectedV745SupportBound p x _ u k.1 k.2 h,hw.mp h⟩,
      fun h => hw.mpr h.2⟩

theorem selectedV746Base {U V : P₂} (f : U ⟶ V) (h : selectedV745Atom f) :
    ∃! k : K₂, selectedV746Support f k := by
  rcases U with ⟨p,x⟩
  rcases V with ⟨q,y⟩
  change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H₂ r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk u => exact selectedV745Unique p x _ u (selectedV745Fibre H₂ p u h)

variable (D : SelectedV721Object A B)
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D


theorem selectedV746Entrance {X Y : CostructuredArrow (selectedV722Comparison A B) D}
    (f : X ⟶ Y) (h : selectedV743Atom A B D f) :
    X.left.1 = Y.left.1 ∧ ∃! k : K₂, selectedV746Support f.left k :=
  ⟨selectedV745EntranceShape D f,
    selectedV746Base f.left (selectedV744Underlying (selectedV722Comparison A B) D f h)⟩

theorem selectedV746Positive {X Y : CostructuredArrow (selectedV722Comparison A B) D}
    (f : X ⟶ Y) (h : selectedV743Atom A B D f) :
    ∃! k : K₂, k.1 < X.left.1.length ∧ ∃ e, 0 < selectedV746Part f.left k e := by
  obtain ⟨k,hk,hu⟩ := (selectedV746Entrance D f h).2
  exact ⟨k,(selectedV746Detect f.left k).mp hk,
    fun l hl => hu l ((selectedV746Detect f.left l).mpr hl)⟩

def selectedV746Lift {X Y Z : CostructuredArrow (selectedV722Comparison A B) D}
    (f : X ⟶ Y) (g : X ⟶ Z) : Prop :=
  ∃ V : P₂, ∃ u : Y.left ⟶ V, ∃ v : Z.left ⟶ V,
    f.left ≫ u = g.left ≫ v ∧ ∃ r : (R₂).obj V ⟶ D,
      (R₂).map u ≫ r = Y.hom ∧ (R₂).map v ≫ r = Z.hom

theorem selectedV746Square {X Y Z : CostructuredArrow (selectedV722Comparison A B) D}
    (f : X ⟶ Y) (g : X ⟶ Z) :
    (∃ W : E₂, ∃ u : Y ⟶ W, ∃ v : Z ⟶ W, f ≫ u = g ≫ v) ↔
      selectedV746Lift D f g := by
  constructor
  · rintro ⟨W,u,v,h⟩
    exact ⟨W.left,u.left,v.left,congrArg (fun t : X ⟶ W => t.left) h,
      W.hom,CostructuredArrow.w u,CostructuredArrow.w v⟩
  · rintro ⟨V,u,v,h,r,hu,hv⟩
    let W : E₂ := CostructuredArrow.mk r
    let i : Y ⟶ W := CostructuredArrow.homMk u hu
    let j : Z ⟶ W := CostructuredArrow.homMk v hv
    refine ⟨W,i,j,?_⟩
    apply CostructuredArrow.hom_ext
    exact h

def selectedV746Peaks (rel : (K₂) → (K₂) → Prop) : Prop :=
  ∀ (U V W : E₂) (f : U ⟶ V) (g : U ⟶ W),
    selectedV743Atom A B D f → selectedV743Atom A B D g →
    ∀ k l, selectedV746Support f.left k → selectedV746Support g.left l →
      rel k l → selectedV746Lift D f g

theorem selectedV746Local :
    selectedV743Local A B D ↔
      selectedV746Peaks D Eq ∧ selectedV746Peaks D (fun k l => k ≠ l) := by
  classical
  constructor
  · intro h
    have all : ∀ rel, selectedV746Peaks D rel := by
      intro rel U V W f g hf hg _ _ _ _ _
      exact (selectedV746Square D f g).mp (h U V W f g hf hg)
    exact ⟨all _,all _⟩
  · rintro ⟨same,diff⟩ U V W f g hf hg
    obtain ⟨k,hk,_⟩ := (selectedV746Entrance D f hf).2
    obtain ⟨l,hl,_⟩ := (selectedV746Entrance D g hg).2
    apply (selectedV746Square D f g).mpr
    by_cases h : k = l
    · exact same U V W f g hf hg k l hk hl h
    · exact diff U V W f g hf hg k l hk hl h

theorem selectedV746Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧
      selectedV746Peaks T Eq ∧ selectedV746Peaks T (fun k l => k ≠ l) :=
  (selectedV743Adjunction A B).trans (forall_congr' fun T =>
    and_congr Iff.rfl (and_congr Iff.rfl (selectedV746Local T)))

#print axioms selectedV746Support
#print axioms selectedV746Part
#print axioms selectedV746Detect
#print axioms selectedV746Base
#print axioms selectedV746Entrance
#print axioms selectedV746Positive
#print axioms selectedV746Lift
#print axioms selectedV746Square
#print axioms selectedV746Peaks
#print axioms selectedV746Local
#print axioms selectedV746Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV746
