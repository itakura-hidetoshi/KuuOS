import KUOS.Architecture.QiC60NativeInterpolationV7_67

/-! Least extensions and inequivalent minimal witnesses under vertical composition.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV768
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
local notation "B₅" => selectedV676Bifunctor
local notation "pair₅" => selectedV755Both

def selectedV768Least {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) : Prop :=
  ∃ (M : S f g) (m : X ⟶ M), selectedV763Least f g u v m

def selectedV768Fork {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) : Prop :=
  ∃ (M N : S f g) (m : X ⟶ M) (n : X ⟶ N),
    selectedV767Min f g u v m ∧ selectedV767Min f g u v n ∧
      ¬ ∃ e : M ≅ N, m ≫ e.hom = n

theorem selectedV768Classify {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) :
    selectedV768Fork f g u v ↔ selectedV765Join u v ∧ ¬ selectedV768Least f g u v := by
  constructor
  · rintro ⟨M,N,m,n,hm,hn,bad⟩
    refine ⟨(selectedV765Native f g u v).mpr ⟨M,m,hm.1⟩,fun least => ?_⟩
    obtain ⟨e,he,_⟩ := ((selectedV767Least f g u v).mp least).2 M N m n hm hn
    exact bad ⟨e,he⟩
  · rintro ⟨j,bad⟩
    by_contra no
    apply bad
    apply (selectedV767Least f g u v).mpr
    refine ⟨j,?_⟩
    intro M N m n hm hn
    have h : ∃ e : M ≅ N, m ≫ e.hom = n := by
      by_contra k
      exact no ⟨M,N,m,n,hm,hn,k⟩
    obtain ⟨e,he⟩ := h
    haveI : Epi m := selectedV755AllEpi f g X M m
    exact ⟨e,he,fun i hi => Iso.ext ((cancel_epi m).mp (hi.trans he.symm))⟩

def selectedV768Prefix {r s : Rte} {f g h : Tri r s}
    {a : Four f g} {b : Four g h} {c : Four f h} (w : Five (.trans a b) c) :
    (selectedV755Frame (B₅ f g h) ((π₅ f g).obj ⟨a⟩,(π₅ g h).obj ⟨b⟩)
      ((π₅ f h).obj ⟨c⟩)).carrier :=
  selectedV755Act w ((π₅ f h).obj ⟨c⟩) ((selectedV755At c _).put (𝟙 _))

theorem selectedV768Recover {r s : Rte} {f g h : Tri r s}
    {a : Four f g} {b : Four g h} {c : Four f h} (w : Five (.trans a b) c) :
    selectedV761Div ((B₅ f g h).map (selectedV768Prefix w).2.1) (step w) := by
  refine ⟨(selectedV768Prefix w).2.2,?_⟩
  have e := selectedV755Recover w ((π₅ f h).obj ⟨c⟩) ((selectedV755At c _).put (𝟙 _))
  rw [(selectedV755At c _).recover,Category.comp_id] at e
  exact e

theorem selectedV768Read {r s : Rte} {f g h : Tri r s}
    {a a' : Four f g} {b b' : Four g h} {c : Four f h}
    (w : Five (.trans a b) c) (i : Five a a') (j : Five b b')
    (d : selectedV761Div (step (.vcomp i j)) (step w)) :
    selectedV761Div (step i) (selectedV768Prefix w).2.1.1 ∧
    selectedV761Div (step j) (selectedV768Prefix w).2.1.2 := by
  obtain ⟨k,hk⟩ := d
  obtain ⟨t,ht⟩ := selectedV748Realize f h k
  rw [← ht] at hk
  let T := (π₅ f h).obj ⟨c⟩
  have e := selectedV755Read w (.trans (.vcomp i j) t)
    (hk.symm.trans (selectedV675Comp _ _).symm) T
  unfold selectedV768Prefix
  rw [e]
  exact ⟨⟨(selectedV768Prefix t).2.1.1,rfl⟩,⟨(selectedV768Prefix t).2.1.2,rfl⟩⟩

theorem selectedV768Map {r s : Rte} (f g h : Tri r s)
    {X Y Z : S f g} {U V W : S g h}
    (i : X ⟶ Y) (k : X ⟶ Z) (j : U ⟶ V) (l : U ⟶ W)
    (p₁ : selectedV761Div i k) (p₂ : selectedV761Div j l) :
    selectedV761Div ((B₅ f g h).map (pair₅ i j)) ((B₅ f g h).map (pair₅ k l)) := by
  obtain ⟨t,ht⟩ := p₁
  obtain ⟨u,hu⟩ := p₂
  refine ⟨(B₅ f g h).map (pair₅ t u),?_⟩
  rw [← Functor.map_comp,← ht,← hu]
  rfl

theorem selectedV768Extract {r s : Rte} (f g h : Tri r s)
    {X Y : S f g} {U V : S g h} (i : X ⟶ Y) (j : U ⟶ V)
    {c : Four f h} (w : Five (.trans X.as.val U.as.val) c)
    (d : selectedV761Div ((B₅ f g h).map (pair₅ i j)) (step w)) :
    selectedV761Div i (selectedV768Prefix w).2.1.1 ∧
    selectedV761Div j (selectedV768Prefix w).2.1.2 := by
  obtain ⟨a',ha⟩ := selectedV748Realize f g i
  obtain ⟨b',hb⟩ := selectedV748Realize g h j
  rw [← ha,← hb] at d ⊢
  have e : (B₅ f g h).map (pair₅ (step a') (step b')) = step (.vcomp a' b') :=
    selectedV676BifunctorStep f g h a' b'
  rw [e] at d
  exact selectedV768Read w a' b' d

theorem selectedV768Reflect {r s : Rte} (f g h : Tri r s)
    {X Y Z : S f g} {U V W : S g h}
    (i : X ⟶ Y) (k : X ⟶ Z) (j : U ⟶ V) (l : U ⟶ W)
    (d : selectedV761Div ((B₅ f g h).map (pair₅ i j)) ((B₅ f g h).map (pair₅ k l))) :
    selectedV761Div i k ∧ selectedV761Div j l := by
  obtain ⟨a',ha⟩ := selectedV748Realize f g k
  obtain ⟨b',hb⟩ := selectedV748Realize g h l
  rw [← ha,← hb] at d
  have e : (B₅ f g h).map (pair₅ (step a') (step b')) = step (.vcomp a' b') :=
    selectedV676BifunctorStep f g h a' b'
  rw [e] at d
  have q := selectedV768Extract f g h i j (.vcomp a' b') d
  change selectedV761Div i (step a' ≫ 𝟙 _) ∧ selectedV761Div j (step b' ≫ 𝟙 _) at q
  rw [Category.comp_id,Category.comp_id,ha,hb] at q
  exact q

theorem selectedV768Factor {r s : Rte} (f g h : Tri r s)
    {X Y Z : S f g} {U V W : S g h}
    (i : X ⟶ Y) (k : X ⟶ Z) (j : U ⟶ V) (l : U ⟶ W)
    {T : S f h} (z : (B₅ f g h).obj (X,U) ⟶ T)
    (hz : selectedV763Upper f h ((B₅ f g h).map (pair₅ i j)) ((B₅ f g h).map (pair₅ k l)) z) :
    ∃ (A : S f g) (C : S g h) (u : X ⟶ A) (v : U ⟶ C),
      selectedV763Upper f g i k u ∧ selectedV763Upper g h j l v ∧
      selectedV761Div ((B₅ f g h).map (pair₅ u v)) z := by
  obtain ⟨w,hw⟩ := selectedV748Realize f h z
  rw [← hw] at hz ⊢
  have a₁ := selectedV768Extract f g h i j w hz.1
  have a₂ := selectedV768Extract f g h k l w hz.2
  exact ⟨_,_,_,_,⟨a₁.1,a₂.1⟩,⟨a₁.2,a₂.2⟩,selectedV768Recover w⟩

theorem selectedV768Join {r s : Rte} (f g h : Tri r s)
    {X Y Z : S f g} {U V W : S g h}
    (i : X ⟶ Y) (k : X ⟶ Z) (j : U ⟶ V) (l : U ⟶ W) :
    selectedV765Join ((B₅ f g h).map (pair₅ i j)) ((B₅ f g h).map (pair₅ k l)) ↔
      selectedV765Join i k ∧ selectedV765Join j l := by
  rw [selectedV765Native f h,selectedV765Native f g,selectedV765Native g h]
  constructor
  · rintro ⟨T,z,hz⟩
    obtain ⟨A,C,u,v,hu,hv,_⟩ := selectedV768Factor f g h i k j l z hz
    exact ⟨⟨A,u,hu⟩,⟨C,v,hv⟩⟩
  · rintro ⟨⟨A,u,hu⟩,⟨C,v,hv⟩⟩
    exact ⟨_,_,selectedV768Map f g h i u j v hu.1 hv.1,selectedV768Map f g h k u l v hu.2 hv.2⟩

theorem selectedV768Build {r s : Rte} (f g h : Tri r s)
    {X Y Z : S f g} {U V W : S g h}
    (i : X ⟶ Y) (k : X ⟶ Z) (j : U ⟶ V) (l : U ⟶ W)
    {A : S f g} {C : S g h} (u : X ⟶ A) (v : U ⟶ C)
    (hu : selectedV763Least f g i k u) (hv : selectedV763Least g h j l v) :
    selectedV763Least f h ((B₅ f g h).map (pair₅ i j)) ((B₅ f g h).map (pair₅ k l))
      ((B₅ f g h).map (pair₅ u v)) := by
  refine ⟨⟨selectedV768Map f g h i u j v hu.1.1 hv.1.1,
    selectedV768Map f g h k u l v hu.1.2 hv.1.2⟩,?_⟩
  intro T z hz
  obtain ⟨A',C',u',v',hu',hv',d⟩ := selectedV768Factor f g h i k j l z hz
  exact selectedV766Trans (selectedV768Map f g h u u' v v' (hu.2 A' u' hu') (hv.2 C' v' hv')) d

theorem selectedV768Product {r s : Rte} (f g h : Tri r s)
    {X Y Z : S f g} {U V W : S g h}
    (i : X ⟶ Y) (k : X ⟶ Z) (j : U ⟶ V) (l : U ⟶ W) :
    selectedV768Least f h ((B₅ f g h).map (pair₅ i j)) ((B₅ f g h).map (pair₅ k l)) ↔
      selectedV768Least f g i k ∧ selectedV768Least g h j l := by
  constructor
  · rintro ⟨T,z,hz⟩
    obtain ⟨A,C,u,v,hu,hv,d⟩ := selectedV768Factor f g h i k j l z hz.1
    have compare (A' : S f g) (C' : S g h) (u' : X ⟶ A') (v' : U ⟶ C')
        (hu' : selectedV763Upper f g i k u') (hv' : selectedV763Upper g h j l v') :
        selectedV761Div u u' ∧ selectedV761Div v v' := by
      apply selectedV768Reflect f g h u u' v v'
      exact selectedV766Trans d (hz.2 _ _ ⟨selectedV768Map f g h i u' j v' hu'.1 hv'.1,
        selectedV768Map f g h k u' l v' hu'.2 hv'.2⟩)
    exact ⟨⟨A,u,hu,fun B t ht => (compare B C t v ht hv).1⟩,
      ⟨C,v,hv,fun B t ht => (compare A B u t hu ht).2⟩⟩
  · rintro ⟨⟨A,u,hu⟩,⟨C,v,hv⟩⟩
    exact ⟨_,_,selectedV768Build f g h i k j l u v hu hv⟩

theorem selectedV768Competition {r s : Rte} (f g h : Tri r s)
    {X Y Z : S f g} {U V W : S g h}
    (i : X ⟶ Y) (k : X ⟶ Z) (j : U ⟶ V) (l : U ⟶ W) :
    selectedV768Fork f h ((B₅ f g h).map (pair₅ i j)) ((B₅ f g h).map (pair₅ k l)) ↔
      (selectedV768Fork f g i k ∧ selectedV765Join j l) ∨
      (selectedV765Join i k ∧ selectedV768Fork g h j l) := by
  rw [selectedV768Classify f h,selectedV768Classify f g,selectedV768Classify g h,
    selectedV768Join f g h,selectedV768Product f g h]
  constructor
  · rintro ⟨⟨hi,hj⟩,bad⟩
    by_cases q : selectedV768Least f g i k
    · exact Or.inr ⟨hi,hj,fun t => bad ⟨q,t⟩⟩
    · exact Or.inl ⟨⟨hi,q⟩,hj⟩
  · rintro (⟨⟨hi,bad⟩,hj⟩|⟨hi,hj,bad⟩)
    · exact ⟨⟨hi,hj⟩,fun t => bad t.1⟩
    · exact ⟨⟨hi,hj⟩,fun t => bad t.2⟩

theorem selectedV768Diamond {r s : Rte} (f g h : Tri r s)
    {X Y : S f g} {U V : S g h} (i : X ⟶ Y) (j : U ⟶ V) :
    selectedV763Least f h ((B₅ f g h).map (pair₅ i (𝟙 U)))
      ((B₅ f g h).map (pair₅ (𝟙 X) j)) ((B₅ f g h).map (pair₅ i j)) := by
  apply selectedV768Build f g h i (𝟙 X) (𝟙 U) j i j
  · exact ⟨⟨⟨𝟙 _,Category.comp_id _⟩,⟨i,Category.id_comp _⟩⟩,fun _ _ q => q.1⟩
  · exact ⟨⟨⟨j,Category.id_comp _⟩,⟨𝟙 _,Category.comp_id _⟩⟩,fun _ _ q => q.2⟩

theorem selectedV768Unique {r s : Rte} (f g h : Tri r s)
    {X Y : S f g} {U V : S g h} (i : X ⟶ Y) (j : U ⟶ V) :
    selectedV767Unique f h ((B₅ f g h).map (pair₅ i (𝟙 U)))
      ((B₅ f g h).map (pair₅ (𝟙 X) j)) :=
  ((selectedV767Least f h _ _).mp ⟨_,_,selectedV768Diamond f g h i j⟩).2

end Native

#print axioms selectedV768Least
#print axioms selectedV768Fork
#print axioms selectedV768Classify
#print axioms selectedV768Prefix
#print axioms selectedV768Recover
#print axioms selectedV768Read
#print axioms selectedV768Map
#print axioms selectedV768Extract
#print axioms selectedV768Reflect
#print axioms selectedV768Factor
#print axioms selectedV768Join
#print axioms selectedV768Build
#print axioms selectedV768Product
#print axioms selectedV768Competition
#print axioms selectedV768Diamond
#print axioms selectedV768Unique
end
end KUOS.Architecture.QiC60SharedEdgeV768
