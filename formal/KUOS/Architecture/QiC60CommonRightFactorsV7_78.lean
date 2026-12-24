import KUOS.Architecture.QiC60FiveMonicityV7_77

/-! Greatest prefixes of leg families and common right factors of native Five arrows.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV778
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


def selectedV778Prefix {r s : Rte} {f g : Tri r s} {A : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i)
    {W : S f g} (p₀ : A ⟶ W) : Prop :=
  (∀ i, selectedV761Div p₀ (x i)) ∧
    ∀ (V : S f g) (a₀ : A ⟶ V), (∀ i, selectedV761Div a₀ (x i)) → selectedV761Div a₀ p₀

/-- Minimize the remaining weight at one index. Bounded joins make this
choice greatest among prefixes common to every leg, even for infinite families. -/
theorem selectedV778Greatest {r s : Rte} {f g : Tri r s} {A : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i) (o : I) :
    ∃ W, ∃ p₀ : A ⟶ W, selectedV778Prefix R x p₀ := by
  classical
  have ex : ∃ n : Nat, ∃ W, ∃ p₀ : A ⟶ W, ∃ z : W ⟶ R o,
      (∀ i, selectedV761Div p₀ (x i)) ∧ p₀ ≫ z = x o ∧ selectedV677Weight f g z = n :=
    ⟨_,A,𝟙 A,x o,fun i => ⟨x i,Category.id_comp _⟩,Category.id_comp _,rfl⟩
  obtain ⟨W,p₀,z,hp,hz,wt⟩ := Nat.find_spec ex
  refine ⟨W,p₀,hp,?_⟩
  intro V a₀ ha
  letI : Nonempty I := ⟨o⟩
  obtain ⟨M,m,⟨u,hu⟩,hm,h⟩ := (selectedV771Between f g p₀ a₀ R x).mpr
    (fun i => ⟨hp i,ha i⟩)
  obtain ⟨v,hv⟩ := h o
  have eq : u ≫ v = z := (selectedV755Cancel p₀ _ _).mp (by
    rw [← Category.assoc,hu,hv,hz])
  have le : selectedV677Weight f g z ≤ selectedV677Weight f g v :=
    wt.le.trans (Nat.find_min' ex ⟨M,m,v,h,hv,rfl⟩)
  rw [← eq,selectedV677WeightComp] at le
  haveI := (selectedV679IsIso_iff_weight_zero f g u).mpr (by omega)
  exact selectedV766Trans hm ⟨inv u,by rw [← hu,Category.assoc,IsIso.hom_inv_id,Category.comp_id]⟩

theorem selectedV778Unique {r s : Rte} {f g : Tri r s} {A : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i)
    {W V : S f g} (p₀ : A ⟶ W) (q₀ : A ⟶ V)
    (hp : selectedV778Prefix R x p₀) (hq : selectedV778Prefix R x q₀) :
    ∃! e : W ≅ V, p₀ ≫ e.hom = q₀ := by
  obtain ⟨u,hu⟩ := hq.2 _ _ hp.1
  obtain ⟨v,hv⟩ := hp.2 _ _ hq.1
  have uv : u ≫ v = 𝟙 W := (selectedV755Cancel p₀ _ _).mp (by
    rw [← Category.assoc,hu,hv,Category.comp_id])
  have vu : v ≫ u = 𝟙 V := (selectedV755Cancel q₀ _ _).mp (by
    rw [← Category.assoc,hv,hu,Category.comp_id])
  refine ⟨⟨u,v,uv,vu⟩,hu,?_⟩
  intro e he
  exact CategoryTheory.Iso.ext ((selectedV755Cancel p₀ e.hom u).mp (he.trans hu.symm))

theorem selectedV778Reduced {r s : Rte} {f g : Tri r s} {A : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i)
    {W : S f g} (p₀ : A ⟶ W) (hp : selectedV778Prefix R x p₀)
    (z : ∀ i, W ⟶ R i) (hz : ∀ i, p₀ ≫ z i = x i)
    {V : S f g} (a₀ : W ⟶ V) (ha : ∀ i, selectedV761Div a₀ (z i)) : IsIso a₀ := by
  have d : ∀ i, selectedV761Div (p₀ ≫ a₀) (x i) := by
    intro i
    obtain ⟨u,hu⟩ := ha i
    exact ⟨u,by rw [Category.assoc,hu,hz]⟩
  obtain ⟨k,hk⟩ := hp.2 _ _ d
  have ak : a₀ ≫ k = 𝟙 W := (selectedV755Cancel p₀ _ _).mp (by
    rw [← Category.assoc,hk,Category.comp_id])
  exact ⟨⟨k,ak,(selectedV755Cancel a₀ _ _).mp (by
    rw [← Category.assoc,ak,Category.id_comp,Category.comp_id])⟩⟩

def selectedV778Right {r s : Rte} {f g : Tri r s} {A B H : S f g}
    {W : S f g} (x : A ⟶ H) (y : B ⟶ H) (z : W ⟶ H) : Prop :=
  (∃ u : A ⟶ W, u ≫ z = x) ∧ (∃ v : B ⟶ W, v ≫ z = y)

def selectedV778Contains {r s : Rte} {f g : Tri r s} {H : S f g}
    {V W : S f g} (z : W ⟶ H) (t : V ⟶ H) : Prop :=
  ∃ k : W ⟶ V, k ≫ t = z

theorem selectedV778Maximal {r s : Rte} {f g : Tri r s} {A B H : S f g}
    (x : A ⟶ H) (y : B ⟶ H) :
    ∃ W, ∃ z : W ⟶ H, selectedV778Right x y z ∧
      ∀ V, ∀ t : V ⟶ H, selectedV778Right x y t →
        ∀ k : V ⟶ W, k ≫ z = t → IsIso k := by
  classical
  have ex : ∃ n : Nat, ∃ W, ∃ z : W ⟶ H, ∃ u : A ⟶ W,
      u ≫ z = x ∧ (∃ v : B ⟶ W, v ≫ z = y) ∧ selectedV677Weight f g u = n :=
    ⟨_,H,𝟙 H,x,Category.comp_id _,⟨y,Category.comp_id _⟩,rfl⟩
  obtain ⟨W,z,u,hu,hv,wt⟩ := Nat.find_spec ex
  refine ⟨W,z,⟨⟨u,hu⟩,hv⟩,?_⟩
  rintro V t ⟨⟨i,hi⟩,hj⟩ k hk
  have eq : i ≫ k = u := (selectedV777Cancel z _ _).mp (by rw [Category.assoc,hk,hi,hu])
  have le : selectedV677Weight f g u ≤ selectedV677Weight f g i :=
    wt.le.trans (Nat.find_min' ex ⟨V,t,i,hi,hj,rfl⟩)
  rw [← eq,selectedV677WeightComp] at le
  exact (selectedV679IsIso_iff_weight_zero f g k).mpr (by omega)

theorem selectedV778GreatestRight {r s : Rte} {f g : Tri r s} {A B H : S f g}
    (x : A ⟶ H) (y : B ⟶ H) :
    (∃ W, ∃ z : W ⟶ H, selectedV778Right x y z ∧
      ∀ V, ∀ t : V ⟶ H, selectedV778Right x y t → selectedV778Contains z t) ↔
    ∀ U V, ∀ u : U ⟶ H, ∀ v : V ⟶ H, selectedV778Right x y u → selectedV778Right x y v →
      ∃ W, ∃ w : W ⟶ H, selectedV778Right x y w ∧
        selectedV778Contains w u ∧ selectedV778Contains w v := by
  constructor
  · rintro ⟨W,w,hw,h⟩ U V u v hu hv
    exact ⟨W,w,hw,h U u hu,h V v hv⟩
  · intro h
    obtain ⟨W,z,hz,hm⟩ := selectedV778Maximal x y
    refine ⟨W,z,hz,?_⟩
    intro V t ht
    obtain ⟨M,w,hw,⟨i,hi⟩,⟨j,hj⟩⟩ := h W V z t hz ht
    haveI := hm M w hw i hi
    exact ⟨inv i ≫ j,by rw [Category.assoc,hj,← hi,IsIso.inv_hom_id_assoc]⟩

/-- The family has a common factorization exactly when one reduced leg at
the chosen target admits a left factor. The maps to that target are monic. -/
theorem selectedV778Test {r s : Rte} {f g : Tri r s} {A B : S f g} {I : Type}
    (R : I → S f g) (x : ∀ i, A ⟶ R i) (y : ∀ i, B ⟶ R i)
    (o : I) (d : ∀ i, R i ⟶ R o) (hx : ∀ i, x i ≫ d i = x o)
    (hy : ∀ i, y i ≫ d i = y o)
    {W : S f g} (p₀ : A ⟶ W) (hp : selectedV778Prefix R x p₀)
    (z : ∀ i, W ⟶ R i) (hz : ∀ i, p₀ ≫ z i = x i) :
    (∃ V, ∃ u : A ⟶ V, ∃ v : B ⟶ V, ∀ i, ∃ r₀ : V ⟶ R i,
      u ≫ r₀ = x i ∧ v ≫ r₀ = y i) ↔ ∃! j : B ⟶ W, j ≫ z o = y o := by
  constructor
  · rintro ⟨V,u,v,h⟩
    choose l hl using h
    obtain ⟨k,hk⟩ := hp.2 V u (fun i => ⟨l i,(hl i).1⟩)
    have eq : k ≫ z o = l o := (selectedV755Cancel u _ _).mp (by
      rw [← Category.assoc,hk,hz,(hl o).1])
    have e : (v ≫ k) ≫ z o = y o := by rw [Category.assoc,eq,(hl o).2]
    exact ⟨v ≫ k,e,fun j hj => (selectedV777Cancel (z o) _ _).mp (hj.trans e.symm)⟩
  · rintro ⟨j,hj,_⟩
    refine ⟨W,p₀,j,?_⟩
    intro i
    have eq : z i ≫ d i = z o := (selectedV755Cancel p₀ _ _).mp (by
      rw [← Category.assoc,hz,hx,hz])
    exact ⟨z i,hz i,(selectedV777Cancel (d i) _ _).mp (by
      rw [Category.assoc,eq,hj,hy])⟩
end Native

variable {a b : Fin 9}
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {U V : SelectedV685Local L M q}
variable (P : Polygon)
local notation "S₈" => Site.face P
local notation "I₈" => {s : Site // s ≤ Site.face P}

theorem selectedV778Edge {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U) (e : Edge) :
    ∃ W : SelectedV685At F G q e, ∃ p₀ : selectedV685Object U e ⟶ W,
      ∃ z : ∀ a : I₈, W ⟶ selectedV685Object (X a.val a.property) e,
        selectedV778Prefix (fun a : I₈ => selectedV685Object (X a.val a.property) e)
          (fun a => (x.val a.val a.property).app e) p₀ ∧
        (∀ a, p₀ ≫ z a = (x.val a.val a.property).app e) ∧
        ∀ {V : SelectedV685Local L M q} (y : selectedV739Cone P X d V),
          ((∃ T i j, selectedV775Edge P x y e T i j) ↔
          ∃! j : selectedV685Object V e ⟶ W, j ≫ z ⟨S₈,le_rfl⟩ = (y.val S₈ le_rfl).app e) := by
  let o : I₈ := ⟨S₈,le_rfl⟩
  let R := fun a : I₈ => selectedV685Object (X a.val a.property) e
  let l : ∀ a, selectedV685Object U e ⟶ R a := fun a => (x.val a.val a.property).app e
  let t : ∀ a, R a ⟶ R o := fun a => (d a.val S₈ a.property le_rfl).app e
  obtain ⟨W,p₀,hp⟩ := selectedV778Greatest R l o
  choose z hz using hp.1
  refine ⟨W,p₀,z,hp,hz,?_⟩
  intro V y
  let m : ∀ a, selectedV685Object V e ⟶ R a := fun a => (y.val a.val a.property).app e
  have hx : ∀ i, l i ≫ t i = l o := fun i =>
    congrArg (fun u : U ⟶ X S₈ le_rfl => u.app e) (x.property _ _ i.property le_rfl)
  have hy : ∀ i, m i ≫ t i = m o := fun i =>
    congrArg (fun u : V ⟶ X S₈ le_rfl => u.app e) (y.property _ _ i.property le_rfl)
  refine Iff.trans ?_ (selectedV778Test R l m o t hx hy p₀ hp z hz)
  constructor
  · rintro ⟨T,i,j,h⟩
    exact ⟨T,i,j,fun a => h a.val a.property⟩
  · rintro ⟨T,i,j,h⟩
    exact ⟨T,i,j,fun s k => h ⟨s,k⟩⟩

theorem selectedV778Common {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U) :
    ∃ W : ∀ e, SelectedV685At F G q e,
      ∃ t : ∀ e, W e ⟶ selectedV685Object (X S₈ le_rfl) e,
        ∀ {V : SelectedV685Local L M q} (y : selectedV739Cone P X d V),
          selectedV774Common P x y ↔ ∀ e, ∃! j : selectedV685Object V e ⟶ W e,
            j ≫ t e = (y.val S₈ le_rfl).app e := by
  choose W p₀ z h using selectedV778Edge P x
  exact ⟨W,fun e => z e ⟨S₈,le_rfl⟩,fun {_} y =>
    (selectedV777Common P x y).trans (forall_congr' fun e => (h e).2.2 y)⟩

#print axioms selectedV778Prefix
#print axioms selectedV778Greatest
#print axioms selectedV778Unique
#print axioms selectedV778Reduced
#print axioms selectedV778Right
#print axioms selectedV778Contains
#print axioms selectedV778Maximal
#print axioms selectedV778GreatestRight
#print axioms selectedV778Test
#print axioms selectedV778Edge
#print axioms selectedV778Common
end
end KUOS.Architecture.QiC60SharedEdgeV778
