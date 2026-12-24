import KUOS.Architecture.QiC60ResidualComponentsV7_79

/-! Atomic stripping of common incidence multiples in native Five.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV780
open KUOS.Architecture.QiC60SharedEdgeV779
open KUOS.Architecture.QiC60SharedEdgeV778
open KUOS.Architecture.QiC60SharedEdgeV773
open KUOS.Architecture.QiC60SharedEdgeV772
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV777
open KUOS.Architecture.QiC60SharedEdgeV776
open KUOS.Architecture.QiC60SharedEdgeV775
open KUOS.Architecture.QiC60SharedEdgeV774
open KUOS.Architecture.QiC60SharedEdgeV771
open KUOS.Architecture.QiC60SharedEdgeV739
open KUOS.Architecture.QiC60SharedEdgeV770
open KUOS.Architecture.QiC60SharedEdgeV769
open KUOS.Architecture.QiC60SharedEdgeV768
open KUOS.Architecture.QiC60SharedEdgeV767
open KUOS.Architecture.QiC60SharedEdgeV766
open KUOS.Architecture.QiC60SharedEdgeV765
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV763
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
set_option maxHeartbeats 96000000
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

local notation "π₅" => selectedV675Project




def selectedV780Fit {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H W : S f g} (d : ∀ i, R i ⟶ H) (w : W ⟶ H) : Prop :=
  ∀ i, selectedV778Contains w (d i)

def selectedV780Core {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H W : S f g} (d : ∀ i, R i ⟶ H) (w : W ⟶ H) : Prop :=
  selectedV780Fit d w ∧ ∀ V, ∀ a₀ : W ⟶ V, ∀ t : V ⟶ H,
    selectedV763Genuine f g a₀ → a₀ ≫ t = w → ¬ selectedV780Fit d t

theorem selectedV780Minimal {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H W : S f g} (d : ∀ i, R i ⟶ H) (w : W ⟶ H) (hw : selectedV780Fit d w) :
    selectedV780Core d w ↔ ∀ V, ∀ a₀ : W ⟶ V, ∀ t : V ⟶ H,
      a₀ ≫ t = w → selectedV780Fit d t → IsIso a₀ := by
  constructor
  · intro h V a₀ t ha ht
    rcases selectedV753First f g a₀ with iso | ⟨U,u,v,e,hu⟩
    · exact iso
    subst a₀
    exfalso
    apply h.2 U u (v ≫ t) ((selectedV763One f g u).mpr hu) (by rw [← Category.assoc,ha])
    intro i
    obtain ⟨k,hk⟩ := ht i
    exact ⟨v ≫ k,by rw [Category.assoc,hk]⟩
  · refine fun h => ⟨hw,?_⟩
    intro V a₀ t hg ha ht
    have z := (selectedV679IsIso_iff_weight_zero f g a₀).mp (h V a₀ t ha ht)
    have u := (selectedV763One f g a₀).mp hg
    omega

theorem selectedV780Reduce {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H W : S f g} (d : ∀ i, R i ⟶ H) (w : W ⟶ H) (hw : selectedV780Fit d w) :
    ∃ V, ∃ t : V ⟶ H, selectedV778Contains w t ∧ selectedV780Core d t := by
  classical
  have ex : ∃ n : Nat, ∃ V, ∃ t : V ⟶ H, selectedV778Contains w t ∧
      selectedV780Fit d t ∧ selectedV677Weight f g t = n :=
    ⟨_,W,w,⟨𝟙 W,Category.id_comp _⟩,hw,rfl⟩
  obtain ⟨V,t,⟨k,hk⟩,ht,wt⟩ := Nat.find_spec ex
  refine ⟨V,t,⟨k,hk⟩,ht,?_⟩
  intro U u l hu he hl
  have le : selectedV677Weight f g t ≤ selectedV677Weight f g l :=
    wt.le.trans (Nat.find_min' ex ⟨U,l,⟨k ≫ u,by rw [Category.assoc,he,hk]⟩,hl,rfl⟩)
  rw [← he,selectedV677WeightComp,(selectedV763One f g u).mp hu] at le
  omega

theorem selectedV780Raw {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u : X ⟶ X), selectedV763Genuine f f u ∧
      selectedV780Core (R := fun _ : Unit => X) (fun _ => u) u ∧
      ¬ selectedV778Contains (𝟙 X) u := by
  obtain ⟨X,u,_,hu,_,_⟩ := selectedV764Counter f
  have one := (selectedV763One f f u).mp hu
  refine ⟨X,u,hu,⟨fun _ => ⟨𝟙 X,Category.id_comp _⟩,?_⟩,?_⟩
  · intro V a₀ t ha e h
    obtain ⟨k,hk⟩ := h ()
    change k ≫ u = t at hk
    subst t
    have eq := congrArg (fun z : X ⟶ X => selectedV677Weight f f z) e
    simp only [selectedV677WeightComp,(selectedV763One f f a₀).mp ha] at eq
    omega
  · rintro ⟨k,hk⟩
    have z := (selectedV679IsIso_iff_weight_zero f f (𝟙 X)).mp (by infer_instance)
    rw [← hk,selectedV677WeightComp] at z
    omega

def selectedV780Shared {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H A B : S f g} (d : ∀ i, R i ⟶ H) (u : A ⟶ H) (v : B ⟶ H) : Prop :=
  ∃ W, ∃ w : W ⟶ H, selectedV780Core d w ∧ selectedV778Right u v w

theorem selectedV780Test {r s : Rte} {f g : Tri r s} {A B : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i) (y : ∀ i, B ⟶ R i)
    (o : I) (d : ∀ i, R i ⟶ R o) (hx : ∀ i, x i ≫ d i = x o)
    (hy : ∀ i, y i ≫ d i = y o) :
    selectedV779Pass R x y o ↔ selectedV780Shared d (x o) (y o) := by
  obtain ⟨W,p₀,hp⟩ := selectedV778Greatest R x o
  choose z hz using hp.1
  rw [selectedV779Factor R x y o p₀ hp z hz,← selectedV778Test R x y o d hx hy p₀ hp z hz]
  constructor
  · rintro ⟨V,u,v,h⟩
    choose l hl using h
    have fit : selectedV780Fit d (l o) := by
      intro i
      exact ⟨l i,(selectedV755Cancel u _ _).mp (by
        rw [← Category.assoc,(hl i).1,hx,(hl o).1])⟩
    obtain ⟨T,t,⟨k,hk⟩,ht⟩ := selectedV780Reduce d (l o) fit
    exact ⟨T,t,ht,⟨u ≫ k,by rw [Category.assoc,hk,(hl o).1]⟩,
      ⟨v ≫ k,by rw [Category.assoc,hk,(hl o).2]⟩⟩
  · rintro ⟨V,w,hw,⟨u,hu⟩,⟨v,hv⟩⟩
    refine ⟨V,u,v,?_⟩
    intro i
    obtain ⟨k,hk⟩ := hw.1 i
    exact ⟨k,(selectedV777Cancel (d i) _ _).mp (by rw [Category.assoc,hk,hu,hx]),
      (selectedV777Cancel (d i) _ _).mp (by rw [Category.assoc,hk,hv,hy])⟩

theorem selectedV780Collision {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H A B : S f g} (d : ∀ i, R i ⟶ H) (u : A ⟶ H) (v : B ⟶ H)
    (hu : selectedV780Core d u) (hv : selectedV780Core d v) :
    selectedV780Shared d u v ↔ ∃! e : A ≅ B, e.hom ≫ v = u := by
  constructor
  · rintro ⟨W,w,hw,⟨i,hi⟩,⟨j,hj⟩⟩
    haveI := (selectedV780Minimal d u hu.1).mp hu W i w hi hw.1
    haveI := (selectedV780Minimal d v hv.1).mp hv W j w hj hw.1
    let e := asIso i ≪≫ (asIso j).symm
    have he : e.hom ≫ v = u := by
      change (i ≫ inv j) ≫ v = u
      rw [Category.assoc,← hj,IsIso.inv_hom_id_assoc,hi]
    exact ⟨e,he,fun a ha => CategoryTheory.Iso.ext ((selectedV777Cancel v _ _).mp
      (ha.trans he.symm))⟩
  · rintro ⟨e,he,_⟩
    exact ⟨B,v,hv,⟨e.hom,he⟩,⟨𝟙 B,Category.id_comp _⟩⟩

theorem selectedV780Existence {r s : Rte} {f g : Tri r s} {I : Type}
    (R : I → S f g) (o : I) (d : ∀ i, R i ⟶ R o) (ho : d o = 𝟙 (R o)) :
    (∃ A B, ∃ x : ∀ i, A ⟶ R i, ∃ y : ∀ i, B ⟶ R i,
      (∀ i, x i ≫ d i = x o) ∧ (∀ i, y i ≫ d i = y o) ∧ ¬ selectedV779Pass R x y o) ↔
    ∃ U V, ∃ u : U ⟶ R o, ∃ v : V ⟶ R o, selectedV780Core d u ∧ selectedV780Core d v ∧
      ¬ ∃! e : U ≅ V, e.hom ≫ v = u := by
  constructor
  · rintro ⟨A,B,x,y,hx,hy,h⟩
    obtain ⟨U,u,⟨i,hi⟩,hu⟩ := selectedV780Reduce d (x o) (fun a => ⟨x a,hx a⟩)
    obtain ⟨V,v,⟨j,hj⟩,hv⟩ := selectedV780Reduce d (y o) (fun a => ⟨y a,hy a⟩)
    refine ⟨U,V,u,v,hu,hv,?_⟩
    rintro ⟨e,he,_⟩
    exact h ((selectedV780Test R x y o d hx hy).mpr
      ⟨V,v,hv,⟨i ≫ e.hom,by rw [Category.assoc,he,hi]⟩,⟨j,hj⟩⟩)
  · rintro ⟨U,V,u,v,hu,hv,h⟩
    choose x hx using hu.1
    choose y hy using hv.1
    have ex : x o = u := by simpa only [ho,Category.comp_id] using hx o
    have ey : y o = v := by simpa only [ho,Category.comp_id] using hy o
    have a₀ := fun i => (hx i).trans ex.symm
    have b₀ := fun i => (hy i).trans ey.symm
    refine ⟨U,V,x,y,a₀,b₀,?_⟩
    rw [selectedV780Test R x y o d a₀ b₀,ex,ey,selectedV780Collision d u v hu hv]
    exact h

theorem selectedV780Dominant {r s : Rte} {f g : Tri r s} {A B : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i) (y : ∀ i, B ⟶ R i)
    (o : I) (d : ∀ i, R i ⟶ R o) (hx : ∀ i, x i ≫ d i = x o)
    (hy : ∀ i, y i ≫ d i = y o) (k : I) (hk : selectedV780Fit d (d k)) :
    selectedV779Pass R x y o := by
  obtain ⟨W,w,⟨l,hl⟩,hw⟩ := selectedV780Reduce d (d k) hk
  exact (selectedV780Test R x y o d hx hy).mpr
    ⟨W,w,hw,⟨x k ≫ l,by rw [Category.assoc,hl,hx]⟩,⟨y k ≫ l,by rw [Category.assoc,hl,hy]⟩⟩
end Native



variable {a b : Fin 9}
section Flag
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {U V : SelectedV685Local L M q}
variable (P : Polygon)
local notation "S₈" => Site.face P
local notation "I₈" => {s : Site // s ≤ Site.face P}


def selectedV780Edge {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) (e : Edge) : Prop :=
  selectedV780Shared (R := fun a : I₈ => selectedV685Object (X a.val a.property) e)
    (fun a : I₈ => (d a.val S₈ a.property le_rfl).app e)
    ((x.val S₈ le_rfl).app e) ((y.val S₈ le_rfl).app e)

theorem selectedV780Coordinate {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) (e : Edge) :
    selectedV779Edge P x y e ↔ selectedV780Edge P x y e := by
  exact selectedV780Test (fun a : I₈ => selectedV685Object (X a.val a.property) e)
    (fun a => (x.val a.val a.property).app e) (fun a => (y.val a.val a.property).app e)
    ⟨S₈,le_rfl⟩ (fun a => (d a.val S₈ a.property le_rfl).app e)
    (fun i => congrArg (fun u : U ⟶ X S₈ le_rfl => u.app e) (x.property _ _ i.property le_rfl))
    (fun i => congrArg (fun u : V ⟶ X S₈ le_rfl => u.app e) (y.property _ _ i.property le_rfl))

theorem selectedV780Obstruction {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) :
    ¬ selectedV774Common P x y ↔ ∃ e, ¬ selectedV780Edge P x y e := by
  rw [selectedV779Flag P x y,not_forall]
  exact exists_congr fun e => not_congr (selectedV780Coordinate P x y e)
end Flag

#print axioms selectedV780Fit
#print axioms selectedV780Core
#print axioms selectedV780Minimal
#print axioms selectedV780Reduce
#print axioms selectedV780Raw
#print axioms selectedV780Shared
#print axioms selectedV780Test
#print axioms selectedV780Collision
#print axioms selectedV780Existence
#print axioms selectedV780Dominant
#print axioms selectedV780Edge
#print axioms selectedV780Coordinate
#print axioms selectedV780Obstruction
end
end KUOS.Architecture.QiC60SharedEdgeV780
