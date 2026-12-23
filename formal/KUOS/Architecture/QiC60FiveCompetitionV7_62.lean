import KUOS.Architecture.QiC60PeakInterpolationV7_61

/-! Genuine Five competition and simultaneous filling obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV762
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV760
open KUOS.Architecture.QiC60SharedEdgeV759
open KUOS.Architecture.QiC60SharedEdgeV758
open KUOS.Architecture.QiC60SharedEdgeV757
open KUOS.Architecture.QiC60SharedEdgeV753
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV756
open KUOS.Architecture.QiC60SharedEdgeV718
open KUOS.Architecture.QiC60SharedEdgeV755
open KUOS.Architecture.QiC60SharedEdgeV752
open KUOS.Architecture.QiC60SharedEdgeV751
open KUOS.Architecture.QiC60SharedEdgeV750
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV749
open KUOS.Architecture.QiC60SharedEdgeV748
open KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV747
open KUOS.Architecture.QiC60SharedEdgeV746
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV745
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV719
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

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621



section Native



variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)
local notation "S" => SelectedV675Space
local notation "step" => selectedV675Step




theorem selectedV762Common {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1) :
    (∃ (W : S f g) (d : X ⟶ W), 0 < selectedV677Weight f g d ∧
      selectedV761Div d u ∧ selectedV761Div d v) ↔ ∃ i : Y ≅ Z, u ≫ i.hom = v := by
  rw [← selectedV761Unit f g u v hu hv]
  constructor
  · rintro ⟨W,d,pos,⟨i,hi⟩,⟨j,hj⟩⟩
    haveI : IsIso i := by
      apply (selectedV679IsIso_iff_weight_zero f g i).mpr
      rw [← hi,selectedV677WeightComp] at hu
      omega
    exact .inl ⟨inv i ≫ j, by rw [← hi,Category.assoc,IsIso.hom_inv_id_assoc,hj]⟩
  · rintro (h|h)
    · exact ⟨Y,u,by omega,⟨𝟙 _,Category.comp_id _⟩,h⟩
    · exact ⟨Z,v,by omega,h,⟨𝟙 _,Category.comp_id _⟩⟩

theorem selectedV762Residual {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1) (bad : ¬ selectedV761Compare u v)
    (i : Y ⟶ T) (j : Z ⟶ T) (h : u ≫ i = v ≫ j) :
    selectedV677Weight f g i = selectedV677Weight f g j ∧
    2 ≤ selectedV677Weight f g (u ≫ i) ∧ selectedV758Unit f g i ∧ selectedV758Unit f g j := by
  have ni : 0 < selectedV677Weight f g i := Nat.pos_of_ne_zero fun z =>
    bad (selectedV761Post u v i j h (.inl ((selectedV679IsIso_iff_weight_zero f g i).mpr z)))
  have eq : selectedV677Weight f g (u ≫ i) = selectedV677Weight f g (v ≫ j) := by rw [h]
  rw [selectedV677WeightComp,selectedV677WeightComp,hu,hv] at eq
  rw [selectedV677WeightComp,selectedV758Positive,selectedV758Positive]
  exact ⟨by omega,by omega,ni,by omega⟩

theorem selectedV762Square {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1) (bad : ¬ selectedV761Compare u v) :
    (∃ (W : S f g) (w : X ⟶ W), selectedV761Div u w ∧ selectedV761Div v w) ↔
    ∃ (W : S f g) (i : Y ⟶ W) (j : Z ⟶ W),
      selectedV758Unit f g i ∧ selectedV758Unit f g j ∧
      selectedV677Weight f g i = selectedV677Weight f g j ∧ u ≫ i = v ≫ j := by
  constructor
  · rintro ⟨W,w,⟨i,hi⟩,⟨j,hj⟩⟩
    have h := hi.trans hj.symm
    obtain ⟨eq,_,a,b⟩ := selectedV762Residual f g u v hu hv bad i j h
    exact ⟨W,i,j,a,b,eq,h⟩
  · rintro ⟨W,i,j,_,_,_,h⟩
    exact ⟨W,u ≫ i,⟨i,rfl⟩,⟨j,h.symm⟩⟩
end Native

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
section Site
variable (s : Site)
local notation "Hₛ" => selectedV700Site s
local notation "Pₛ" => SelectedV688Space (selectedV700Site s) A B

def selectedV762Head {X Y : Pₛ} (f : X ⟶ Y) (q : SelectedV623Over s) (e : Edge) (n : Nat) : Prop := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨r,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre Hₛ l : Type)) ⟨p,x⟩ ⟨r,y⟩ at f
  cases f with
  | mk f => exact selectedV758At s p f q e n

theorem selectedV762Read {X Y : Pₛ} (f : X ⟶ Y) (q : SelectedV623Over s) (e : Edge) (n : Nat) :
    selectedV762Head s f q e n ↔ 0 < selectedV741Weight s f q e n := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨r,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre Hₛ l : Type)) ⟨p,x⟩ ⟨r,y⟩ at f
  cases f with
  | mk f =>
    exact selectedV758Part s p x _ f q e n

end Site



variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

theorem selectedV762Down {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV760DownPeak D f g P ↔
    ∃ p u v : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P)),
      selectedV760Region (selectedV757Upper D f g P) (selectedV760Anchor D X P) p ∧
      selectedV757Upper D f g P u ∧ selectedV757Upper D f g P v ∧
      selectedV760Atom u p ∧ selectedV760Atom v p ∧
      (¬ ∃ w, selectedV761Test (selectedV757View D f P) w ∧ selectedV761Test (selectedV757View D g P) w ∧
        selectedV761Test w u ∧ selectedV761Test w v) ∧
      ∃ (i : u.dst ⟶ p.dst) (j : v.dst ⟶ p.dst), ∃ n t e,
        u.hom ≫ i = p.hom ∧ v.hom ≫ j = p.hom ∧
        (¬ selectedV761Ready (Site.face P) u.hom v.hom n t e) ∧
        selectedV762Head (Site.face P) i t e n ∧ selectedV762Head (Site.face P) j t e n := by
  unfold selectedV760DownPeak
  rw [selectedV760DownTrace]
  constructor
  · rintro ⟨p,u,v,r,hu,hv,c,d,bad⟩
    obtain ⟨i,hi,_,_⟩ := id c
    obtain ⟨j,hj,_,_⟩ := id d
    obtain ⟨n,t,e,h,l,k⟩ := selectedV761DownBad D f g P p u v hu hv i j hi hj bad
    exact ⟨p,u,v,r,hu,hv,c,d,mt (selectedV761DownIff D f g P u v).mpr bad,
      i,j,n,t,e,hi,hj,h,(selectedV762Read _ _ _ _ _).mpr l,(selectedV762Read _ _ _ _ _).mpr k⟩
  · rintro ⟨p,u,v,r,hu,hv,c,d,bad,_⟩
    exact ⟨p,u,v,r,hu,hv,c,d,mt (selectedV761DownIff D f g P u v).mp bad⟩

theorem selectedV762Up {X Y : E₂} (f : X ⟶ Y) (P : Polygon) :
    selectedV760UpPeak D f P ↔
    ∃ p u v : SelectedV757Arrow (((R₂).obj X.left).family (Site.face P)),
      selectedV760Region (selectedV759Dual (selectedV757Lower D X P)) (OrderDual.toDual (selectedV757View D f P)) (OrderDual.toDual p) ∧
      selectedV757Lower D X P u ∧ selectedV757Lower D X P v ∧
      selectedV760Atom p u ∧ selectedV760Atom p v ∧
      (¬ ∃ w, (∀ s hs, selectedV761Test w (selectedV757Leg D X P s hs)) ∧
        selectedV761Test u w ∧ selectedV761Test v w) ∧
      ∃ (i : p.dst ⟶ u.dst) (j : p.dst ⟶ v.dst), ∃ n t e,
        p.hom ≫ i = u.hom ∧ p.hom ≫ j = v.hom ∧
        (¬ selectedV761Ready (Site.face P) i j n t e) ∧
        selectedV762Head (Site.face P) i t e n ∧ selectedV762Head (Site.face P) j t e n := by
  unfold selectedV760UpPeak
  rw [selectedV760UpTrace]
  constructor
  · rintro ⟨p,u,v,r,hu,hv,c,d,bad⟩
    obtain ⟨i,hi,_,_⟩ := id c
    obtain ⟨j,hj,_,_⟩ := id d
    obtain ⟨n,t,e,h,l,k⟩ := selectedV761UpBad D X P p u v hu hv i j hi hj bad
    exact ⟨p,u,v,r,hu,hv,c,d,mt (selectedV761UpIff D X P u v).mpr bad,
      i,j,n,t,e,hi,hj,h,(selectedV762Read _ _ _ _ _).mpr l,(selectedV762Read _ _ _ _ _).mpr k⟩
  · rintro ⟨p,u,v,r,hu,hv,c,d,bad,_⟩
    exact ⟨p,u,v,r,hu,hv,c,d,mt (selectedV761UpIff D X P u v).mp bad⟩

def selectedV762Miss {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  ∀ w, selectedV761Test (selectedV757View D f P) w →
    selectedV761Test (selectedV757View D g P) w →
    ∃ s hs n t e, ¬ selectedV761Component (Site.face P) w.hom (selectedV757Leg D X P s hs).hom n t e

theorem selectedV762Face {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    ¬ selectedV751Face D f g P ↔ selectedV762Miss D f g P := by
  rw [selectedV761Face]
  constructor
  · intro bad w a b
    have h : ¬ ∀ s hs, selectedV761Test w (selectedV757Leg D X P s hs) :=
      fun k => bad ⟨w,a,b,k⟩
    simp only [selectedV761Test,not_forall] at h
    exact h
  · rintro h ⟨w,a,b,k⟩
    obtain ⟨s,hs,n,t,e,z⟩ := h w a b
    exact z (k s hs n t e)

theorem selectedV762Cut {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV762Miss D f g P ↔ selectedV760Split D f g P ∨
      (¬ selectedV760Split D f g P ∧ selectedV760DownPeak D f g P ∧
        selectedV760UpPeak D f P ∧ selectedV758Failure D f g P) :=
  (selectedV762Face D f g P).symm.trans (selectedV760Exact D f g P)

theorem selectedV762Global {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV746Lift D f g ↔ ∀ P, ¬ selectedV762Miss D f g P := by
  rw [selectedV751Descent]
  simp only [← selectedV762Face,not_not]

theorem selectedV762Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧
      ∀ (U V W : CostructuredArrow R₂ T) (f : U ⟶ V) (g : U ⟶ W),
        selectedV743Atom A B T f → selectedV743Atom A B T g → ∀ P, ¬ selectedV762Miss T f g P := by
  rw [selectedV761Adjunction]
  simp only [← selectedV762Face,not_not,selectedV761Face]

#print axioms selectedV762Common
#print axioms selectedV762Residual
#print axioms selectedV762Square
#print axioms selectedV762Head
#print axioms selectedV762Read
#print axioms selectedV762Down
#print axioms selectedV762Up
#print axioms selectedV762Miss
#print axioms selectedV762Face
#print axioms selectedV762Cut
#print axioms selectedV762Global
#print axioms selectedV762Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV762
