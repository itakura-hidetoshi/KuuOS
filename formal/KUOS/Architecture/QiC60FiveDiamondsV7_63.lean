import KUOS.Architecture.QiC60FiveCompetitionV7_62

/-! Minimal common extensions and genuine Five diamonds.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV762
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




def selectedV763Genuine {r s : Rte} (f g : Tri r s) {X Y : S f g} (u : X ⟶ Y) : Prop :=
  ∃ w : Five X.as.val Y.as.val, SelectedV754Form w ∧ step w = u

theorem selectedV763One {r s : Rte} (f g : Tri r s) {X Y : S f g} (u : X ⟶ Y) :
    selectedV763Genuine f g u ↔ selectedV677Weight f g u = 1 := by
  obtain ⟨w,hw⟩ := selectedV748Realize f g u
  subst u
  rw [selectedV677WeightStep]
  exact (selectedV754Classify w).symm

theorem selectedV763Two {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1)
    (i : Y ⟶ T) (j : Z ⟶ T) (e : u ≫ i = v ≫ j) :
    selectedV677Weight f g (u ≫ i) = 2 ↔
      selectedV677Weight f g i = 1 ∧ selectedV677Weight f g j = 1 := by
  have q : selectedV677Weight f g (u ≫ i) = selectedV677Weight f g (v ≫ j) := by rw [e]
  rw [selectedV677WeightComp,selectedV677WeightComp,hu,hv] at q
  rw [selectedV677WeightComp,hu]
  omega

def selectedV763Upper {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (w : X ⟶ T) : Prop :=
  selectedV761Div u w ∧ selectedV761Div v w

def selectedV763Diamond {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (w : X ⟶ T) : Prop :=
  ∃ (i : Y ⟶ T) (j : Z ⟶ T), selectedV763Genuine f g i ∧ selectedV763Genuine f g j ∧
    u ≫ i = w ∧ v ≫ j = w

theorem selectedV763Exact {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1) (w : X ⟶ T) :
    selectedV763Diamond f g u v w ↔
      selectedV763Upper f g u v w ∧ selectedV677Weight f g w = 2 := by
  constructor
  · rintro ⟨i,j,hi,_,l,r⟩
    refine ⟨⟨⟨i,l⟩,⟨j,r⟩⟩,?_⟩
    rw [← l,selectedV677WeightComp,hu,(selectedV763One f g i).mp hi]
  · rintro ⟨⟨⟨i,l⟩,⟨j,r⟩⟩,m⟩
    obtain ⟨hi,hj⟩ := (selectedV763Two f g u v hu hv i j (l.trans r.symm)).mp (by rw [l,m])
    exact ⟨i,j,(selectedV763One f g i).mpr hi,(selectedV763One f g j).mpr hj,l,r⟩

theorem selectedV763Bound {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1) (bad : ¬ selectedV761Compare u v)
    (w : X ⟶ T) (hw : selectedV763Upper f g u v w) : 2 ≤ selectedV677Weight f g w := by
  obtain ⟨⟨i,l⟩,⟨j,r⟩⟩ := hw
  rw [← l]
  exact (selectedV762Residual f g u v hu hv bad i j (l.trans r.symm)).2.1

theorem selectedV763Gap {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1) (bad : ¬ selectedV761Compare u v) :
    (¬ ∃ (T : S f g) (w : X ⟶ T), selectedV763Diamond f g u v w) ↔
      ∀ (T : S f g) (w : X ⟶ T), selectedV763Upper f g u v w → 3 ≤ selectedV677Weight f g w := by
  constructor
  · intro none T w hw
    have lo := selectedV763Bound f g u v hu hv bad w hw
    have ne : selectedV677Weight f g w ≠ 2 := fun e =>
      none ⟨T,w,(selectedV763Exact f g u v hu hv w).mpr ⟨hw,e⟩⟩
    omega
  · rintro lower ⟨T,w,h⟩
    obtain ⟨hw,e⟩ := (selectedV763Exact f g u v hu hv w).mp h
    have t := lower T w hw
    omega

theorem selectedV763Minimal {r s : Rte} (f g : Tri r s) {X Y Z T W : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1) (bad : ¬ selectedV761Compare u v)
    (w : X ⟶ T) (hw : selectedV763Diamond f g u v w)
    (z : X ⟶ W) (hz : selectedV763Upper f g u v z)
    (k : W ⟶ T) (hk : z ≫ k = w) : IsIso k := by
  have m := ((selectedV763Exact f g u v hu hv w).mp hw).2
  have lo := selectedV763Bound f g u v hu hv bad z hz
  rw [← hk,selectedV677WeightComp] at m
  exact (selectedV679IsIso_iff_weight_zero f g k).mpr (by omega)

theorem selectedV763Rigid {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (w : X ⟶ Y) (z : X ⟶ Z) (m : selectedV677Weight f g w = selectedV677Weight f g z) :
    selectedV761Compare w z ↔ ∃! i : Y ≅ Z, w ≫ i.hom = z := by
  haveI : Epi w := selectedV755AllEpi f g X Y w
  constructor
  · intro h
    have ex : ∃ i : Y ≅ Z, w ≫ i.hom = z := by
      rcases h with ⟨k,e⟩|⟨k,e⟩
      · haveI : IsIso k := by
          rw [← e,selectedV677WeightComp] at m
          exact (selectedV679IsIso_iff_weight_zero f g k).mpr (by omega)
        exact ⟨asIso k,e⟩
      · haveI : IsIso k := by
          rw [← e,selectedV677WeightComp] at m
          exact (selectedV679IsIso_iff_weight_zero f g k).mpr (by omega)
        refine ⟨(asIso k).symm,?_⟩
        change w ≫ inv k = z
        rw [← e,Category.assoc,IsIso.hom_inv_id,Category.comp_id]
    obtain ⟨i,hi⟩ := ex
    exact ⟨i,hi,fun j hj => Iso.ext ((cancel_epi w).mp (hj.trans hi.symm))⟩
  · rintro ⟨i,h,_⟩
    exact .inl ⟨i.hom,h⟩

def selectedV763Least {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (w : X ⟶ T) : Prop :=
  selectedV763Upper f g u v w ∧ ∀ (W : S f g) (z : X ⟶ W),
    selectedV763Upper f g u v z → selectedV761Div w z

theorem selectedV763Directed {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1) (bad : ¬ selectedV761Compare u v)
    (w : X ⟶ T) (hw : selectedV763Diamond f g u v w) :
    selectedV763Least f g u v w ↔
    ∀ (W : S f g) (z : X ⟶ W), selectedV763Upper f g u v z →
      ∃ (M : S f g) (q : X ⟶ M), selectedV763Upper f g u v q ∧
        selectedV761Div q w ∧ selectedV761Div q z := by
  have upper := ((selectedV763Exact f g u v hu hv w).mp hw).1
  constructor
  · intro least W z hz
    exact ⟨T,w,upper,⟨𝟙 _,Category.comp_id _⟩,least.2 W z hz⟩
  · intro h
    refine ⟨upper,?_⟩
    intro W z hz
    obtain ⟨M,q,hq,⟨k,hk⟩,⟨l,hl⟩⟩ := h W z hz
    haveI : IsIso k := selectedV763Minimal f g u v hu hv bad w hw q hq k hk
    exact ⟨inv k ≫ l,by rw [← hk,Category.assoc,IsIso.hom_inv_id_assoc,hl]⟩

theorem selectedV763Universal {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z)
    (i : Y ⟶ T) (j : Z ⟶ T) (e : u ≫ i = v ≫ j) :
    selectedV763Least f g u v (u ≫ i) ↔
    ∀ (W : S f g) (a : Y ⟶ W) (b : Z ⟶ W), u ≫ a = v ≫ b →
      ∃! k : T ⟶ W, i ≫ k = a ∧ j ≫ k = b := by
  haveI : Epi u := selectedV755AllEpi f g X Y u
  haveI : Epi v := selectedV755AllEpi f g X Z v
  haveI : Epi i := selectedV755AllEpi f g Y T i
  constructor
  · intro least W a b h
    obtain ⟨k,hk⟩ := least.2 W (u ≫ a) ⟨⟨a,rfl⟩,⟨b,h.symm⟩⟩
    have l : i ≫ k = a := (cancel_epi u).mp (by rw [← Category.assoc,hk])
    have r : j ≫ k = b := (cancel_epi v).mp (by rw [← Category.assoc,← e,hk,h])
    exact ⟨k,⟨l,r⟩,fun t ht => (cancel_epi i).mp (ht.1.trans l.symm)⟩
  · intro h
    refine ⟨⟨⟨i,rfl⟩,⟨j,e.symm⟩⟩,?_⟩
    rintro W z ⟨⟨a,ha⟩,⟨b,hb⟩⟩
    obtain ⟨k,⟨l,_⟩,_⟩ := h W a b (ha.trans hb.symm)
    exact ⟨k,by rw [Category.assoc,l,ha]⟩

theorem selectedV763Obstruction {r s : Rte} (f g : Tri r s) {X Y Z T W : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1) (bad : ¬ selectedV761Compare u v)
    (w : X ⟶ T) (hw : selectedV763Diamond f g u v w)
    (z : X ⟶ W) (hz : selectedV763Diamond f g u v z)
    (sep : ¬ ∃ i : T ≅ W, w ≫ i.hom = z) :
    ¬ ∃ (M : S f g) (q : X ⟶ M), selectedV763Least f g u v q := by
  rintro ⟨M,q,hq⟩
  obtain ⟨k,hk⟩ := hq.2 T w ((selectedV763Exact f g u v hu hv w).mp hw).1
  obtain ⟨l,hl⟩ := hq.2 W z ((selectedV763Exact f g u v hu hv z).mp hz).1
  haveI : IsIso k := selectedV763Minimal f g u v hu hv bad w hw q hq.1 k hk
  haveI : IsIso l := selectedV763Minimal f g u v hu hv bad z hz q hq.1 l hl
  apply sep
  refine ⟨(asIso k).symm ≪≫ asIso l,?_⟩
  change w ≫ inv k ≫ l = z
  rw [← hk,Category.assoc,IsIso.hom_inv_id_assoc,hl]

end Native

#print axioms selectedV763Genuine
#print axioms selectedV763One
#print axioms selectedV763Two
#print axioms selectedV763Upper
#print axioms selectedV763Diamond
#print axioms selectedV763Exact
#print axioms selectedV763Bound
#print axioms selectedV763Gap
#print axioms selectedV763Minimal
#print axioms selectedV763Rigid
#print axioms selectedV763Least
#print axioms selectedV763Directed
#print axioms selectedV763Universal
#print axioms selectedV763Obstruction
end
end KUOS.Architecture.QiC60SharedEdgeV763
