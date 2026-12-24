import KUOS.Architecture.QiC60AtomicIncidenceV7_80

/-! Minimal incidence arrows, common predecessors and binary competition.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV781
open KUOS.Architecture.QiC60SharedEdgeV780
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





def selectedV781Meet {r s : Rte} {f g : Tri r s} {A B H : S f g}
    (u : A ⟶ H) (v : B ⟶ H) : Prop :=
  ∃ T, ∃ i : T ⟶ A, ∃ j : T ⟶ B, i ≫ u = j ≫ v

theorem selectedV781Interpolate {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H A B : S f g} (d : ∀ i, R i ⟶ H) (u : A ⟶ H) (v : B ⟶ H)
    (hu : selectedV780Fit d u) (hv : selectedV780Fit d v)
    (h : selectedV781Meet u v) : selectedV780Shared d u v := by
  obtain ⟨T,i,j,e⟩ := h
  choose x hx using hu
  choose y hy using hv
  have eq (a₀ : I) : i ≫ x a₀ = j ≫ y a₀ :=
    (selectedV777Cancel (d a₀) _ _).mp (by rw [Category.assoc,hx,Category.assoc,hy,e])
  let L : Option I → S f g := fun a₀ => Option.elim a₀ H R
  let l : ∀ a₀, T ⟶ L a₀
    | none => i ≫ u
    | some a₀ => i ≫ x a₀
  have upper : ∀ a₀, selectedV763Upper f g i j (l a₀) := by
    intro a₀
    cases a₀ with
    | none => exact ⟨⟨u,rfl⟩,⟨v,e.symm⟩⟩
    | some k => exact ⟨⟨x k,rfl⟩,⟨y k,(eq k).symm⟩⟩
  obtain ⟨M,m,⟨a₀,ha⟩,⟨b₀,hb⟩,hm⟩ :=
    (selectedV771Between f g i j L l).mpr upper
  obtain ⟨w,hw⟩ := hm none
  change m ≫ w = i ≫ u at hw
  have fit : selectedV780Fit d w := by
    intro k
    obtain ⟨t,ht⟩ := hm (some k)
    change m ≫ t = i ≫ x k at ht
    exact ⟨t,(selectedV755Cancel m _ _).mp (by rw [← Category.assoc,ht,Category.assoc,hx,hw])⟩
  have left : a₀ ≫ w = u := (selectedV755Cancel i _ _).mp (by
    rw [← Category.assoc,ha,hw])
  have right : b₀ ≫ w = v := (selectedV755Cancel j _ _).mp (by
    rw [← Category.assoc,hb,hw,e])
  obtain ⟨W,z,⟨k,hk⟩,hz⟩ := selectedV780Reduce d w fit
  exact ⟨W,z,hz,⟨a₀ ≫ k,by rw [Category.assoc,hk,left]⟩,
    ⟨b₀ ≫ k,by rw [Category.assoc,hk,right]⟩⟩

theorem selectedV781Iso {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H A B : S f g} (d : ∀ i, R i ⟶ H) (u : A ⟶ H) (v : B ⟶ H)
    (hu : selectedV780Core d u) (hv : selectedV780Core d v) :
    selectedV781Meet u v ↔ ∃! e : A ≅ B, e.hom ≫ v = u := by
  constructor
  · exact fun h => (selectedV780Collision d u v hu hv).mp
      (selectedV781Interpolate d u v hu.1 hv.1 h)
  · rintro ⟨e,he,_⟩
    exact ⟨A,𝟙 A,e.hom,by rw [Category.id_comp,he]⟩

theorem selectedV781Disjoint {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H A B : S f g} (d : ∀ i, R i ⟶ H) (u : A ⟶ H) (v : B ⟶ H)
    (hu : selectedV780Core d u) (hv : selectedV780Core d v) :
    (¬ ∃! e : A ≅ B, e.hom ≫ v = u) ↔
      ∀ T, ∀ i : T ⟶ A, ∀ j : T ⟶ B, i ≫ u ≠ j ≫ v := by
  rw [← selectedV781Iso d u v hu hv]
  simp only [selectedV781Meet,not_exists]

theorem selectedV781Classify {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H A B U V : S f g} (d : ∀ i, R i ⟶ H) (x : A ⟶ H) (y : B ⟶ H)
    (u : U ⟶ H) (v : V ⟶ H) (hu : selectedV780Core d u) (hv : selectedV780Core d v)
    (hx : selectedV778Contains x u) (hy : selectedV778Contains y v) :
    selectedV780Shared d x y ↔ ∃! e : U ≅ V, e.hom ≫ v = u := by
  obtain ⟨i,hi⟩ := hx
  obtain ⟨j,hj⟩ := hy
  constructor
  · rintro ⟨W,w,hw,⟨k,hk⟩,⟨l,hl⟩⟩
    obtain ⟨e,he,_⟩ := (selectedV781Iso d u w hu hw).mp ⟨A,i,k,hi.trans hk.symm⟩
    apply (selectedV781Iso d u v hu hv).mp
    exact ⟨B,l ≫ e.inv,j,by rw [Category.assoc,← he,Iso.inv_hom_id_assoc,hl,hj]⟩
  · rintro ⟨e,he,_⟩
    exact ⟨V,v,hv,⟨i ≫ e.hom,by rw [Category.assoc,he,hi]⟩,⟨j,hj⟩⟩

def selectedV781Unique {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H : S f g} (d : ∀ i, R i ⟶ H) : Prop :=
  ∀ A B, ∀ u : A ⟶ H, ∀ v : B ⟶ H, selectedV780Core d u → selectedV780Core d v →
    ∃! e : A ≅ B, e.hom ≫ v = u

theorem selectedV781All {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H : S f g} (d : ∀ i, R i ⟶ H) :
    selectedV781Unique d ↔ ∀ A B, ∀ x : A ⟶ H, ∀ y : B ⟶ H,
      selectedV780Fit d x → selectedV780Fit d y → selectedV780Shared d x y := by
  constructor
  · intro h A B x y hx hy
    obtain ⟨U,u,i,hu⟩ := selectedV780Reduce d x hx
    obtain ⟨V,v,j,hv⟩ := selectedV780Reduce d y hy
    exact (selectedV781Classify d x y u v hu hv i j).mpr (h U V u v hu hv)
  · intro h A B u v hu hv
    exact (selectedV780Collision d u v hu hv).mp (h A B u v hu.1 hv.1)

theorem selectedV781Binary {r s : Rte} {f g : Tri r s} (H : S f g) :
    (∀ (R : Bool → S f g) (d : ∀ i, R i ⟶ H), selectedV781Unique d) ↔
    ∀ A B, ∀ x : A ⟶ H, ∀ y : B ⟶ H,
      ∃ W, ∃ w : W ⟶ H, selectedV778Right x y w ∧
        ∀ V, ∀ t : V ⟶ H, selectedV778Right x y t → selectedV778Contains w t := by
  constructor
  · intro h A B x y
    apply (selectedV778GreatestRight x y).mpr
    intro U V u v hu hv
    let R : Bool → S f g | false => U | true => V
    let d : ∀ i, R i ⟶ H | false => u | true => v
    have hx : selectedV780Fit d x := by
      intro i
      cases i with
      | false => exact hu.1
      | true => exact hv.1
    have hy : selectedV780Fit d y := by
      intro i
      cases i with
      | false => exact hu.2
      | true => exact hv.2
    obtain ⟨W,w,hw,e⟩ := (selectedV781All d).mp (h R d) A B x y hx hy
    exact ⟨W,w,e,hw.1 false,hw.1 true⟩
  · intro h R d
    apply (selectedV781All d).mpr
    intro A B x y hx hy
    obtain ⟨W,w,⟨⟨i,hi⟩,⟨j,hj⟩⟩,hw⟩ := h A B x y
    obtain ⟨T,t,⟨k,hk⟩,ht⟩ := selectedV780Reduce d w
      (fun a₀ => hw _ _ ⟨hx a₀,hy a₀⟩)
    exact ⟨T,t,ht,⟨i ≫ k,by rw [Category.assoc,hk,hi]⟩,
      ⟨j ≫ k,by rw [Category.assoc,hk,hj]⟩⟩

theorem selectedV781Reduction {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H : S f g} (d : ∀ i, R i ⟶ H)
    (h : ∀ (P : Bool → S f g) (l : ∀ i, P i ⟶ H), selectedV781Unique l) :
    selectedV781Unique d := by
  intro A B u v hu hv
  obtain ⟨W,w,⟨⟨i,hi⟩,⟨j,hj⟩⟩,hw⟩ := (selectedV781Binary H).mp h A B u v
  obtain ⟨T,t,⟨k,hk⟩,ht⟩ := selectedV780Reduce d w
    (fun a₀ => hw _ _ ⟨hu.1 a₀,hv.1 a₀⟩)
  exact (selectedV780Collision d u v hu hv).mp
    ⟨T,t,ht,⟨i ≫ k,by rw [Category.assoc,hk,hi]⟩,⟨j ≫ k,by rw [Category.assoc,hk,hj]⟩⟩

theorem selectedV781Witness {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H : S f g} (d : ∀ i, R i ⟶ H) (h : ¬ selectedV781Unique d) :
    ∃ P : Bool → S f g, ∃ l : ∀ i, P i ⟶ H,
      ∃ A B, ∃ u : A ⟶ H, ∃ v : B ⟶ H, selectedV780Core l u ∧ selectedV780Core l v ∧
        ¬ selectedV781Meet u v := by
  by_contra bad
  apply h
  apply selectedV781Reduction d
  intro P l A B u v hu hv
  apply (selectedV781Iso l u v hu hv).mp
  by_contra n
  exact bad ⟨P,l,A,B,u,v,hu,hv,n⟩
end Native




variable {a b : Fin 9}
section Flag
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {U V : SelectedV685Local L M q}
variable (P : Polygon)
local notation "S₈" => Site.face P
local notation "I₈" => {s : Site // s ≤ Site.face P}



theorem selectedV781Edge {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) (e : Edge) :
    let R := fun a : I₈ => selectedV685Object (X a.val a.property) e
    let l : ∀ a : I₈, R a ⟶ selectedV685Object (X S₈ le_rfl) e :=
      fun a => (d a.val S₈ a.property le_rfl).app e
    ∃ A B : SelectedV685At F G q e,
      ∃ u : A ⟶ selectedV685Object (X S₈ le_rfl) e,
      ∃ v : B ⟶ selectedV685Object (X S₈ le_rfl) e,
        selectedV780Core l u ∧ selectedV780Core l v ∧
        selectedV778Contains ((x.val S₈ le_rfl).app e) u ∧
        selectedV778Contains ((y.val S₈ le_rfl).app e) v ∧
        (selectedV780Edge P x y e ↔ selectedV781Meet u v) := by
  intro R l
  have hx : selectedV780Fit l ((x.val S₈ le_rfl).app e) := fun a =>
    ⟨(x.val a.val a.property).app e,
      congrArg (fun m : U ⟶ X S₈ le_rfl => m.app e) (x.property _ _ a.property le_rfl)⟩
  have hy : selectedV780Fit l ((y.val S₈ le_rfl).app e) := fun a =>
    ⟨(y.val a.val a.property).app e,
      congrArg (fun m : V ⟶ X S₈ le_rfl => m.app e) (y.property _ _ a.property le_rfl)⟩
  obtain ⟨A,u,i,hu⟩ := selectedV780Reduce l _ hx
  obtain ⟨B,v,j,hv⟩ := selectedV780Reduce l _ hy
  exact ⟨A,B,u,v,hu,hv,i,j,(selectedV781Classify l _ _ u v hu hv i j).trans
    (selectedV781Iso l u v hu hv).symm⟩

theorem selectedV781Flag {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) (h : ¬ selectedV774Common P x y) :
    ∃ e : Edge, ∃ Z : Bool → SelectedV685At F G q e,
      ∃ t : ∀ i, Z i ⟶ selectedV685Object (X S₈ le_rfl) e,
      ∃ A B : SelectedV685At F G q e,
      ∃ u : A ⟶ selectedV685Object (X S₈ le_rfl) e,
      ∃ v : B ⟶ selectedV685Object (X S₈ le_rfl) e,
        selectedV780Core t u ∧ selectedV780Core t v ∧ ¬ selectedV781Meet u v := by
  obtain ⟨e,he⟩ := (selectedV780Obstruction P x y).mp h
  obtain ⟨A,B,u,v,hu,hv,_,_,hc⟩ := selectedV781Edge P x y e
  let l : ∀ a : I₈, selectedV685Object (X a.val a.property) e ⟶
      selectedV685Object (X S₈ le_rfl) e := fun a => (d a.val S₈ a.property le_rfl).app e
  refine ⟨e,selectedV781Witness l ?_⟩
  intro h₀
  exact he (hc.mpr ((selectedV781Iso l u v hu hv).mpr (h₀ A B u v hu hv)))
end Flag

#print axioms selectedV781Meet
#print axioms selectedV781Interpolate
#print axioms selectedV781Iso
#print axioms selectedV781Disjoint
#print axioms selectedV781Classify
#print axioms selectedV781Unique
#print axioms selectedV781All
#print axioms selectedV781Binary
#print axioms selectedV781Reduction
#print axioms selectedV781Witness
#print axioms selectedV781Edge
#print axioms selectedV781Flag
end
end KUOS.Architecture.QiC60SharedEdgeV781
