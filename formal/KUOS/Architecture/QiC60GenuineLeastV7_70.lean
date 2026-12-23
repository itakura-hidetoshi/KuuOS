import KUOS.Architecture.QiC60RootSeparationV7_69

/-! Least common extensions of all joinable genuine Five pairs.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV770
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
theorem selectedV770Swap {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z)
    (h : ¬ selectedV768Fork f g u v) : ¬ selectedV768Fork f g v u := by
  intro k
  obtain ⟨⟨T,i,j,e⟩,bad⟩ := (selectedV768Classify f g v u).mp k
  apply h
  apply (selectedV768Classify f g u v).mpr
  refine ⟨⟨T,j,i,e.symm⟩,?_⟩
  rintro ⟨M,m,hm⟩
  exact bad ⟨M,m,⟨hm.1.2,hm.1.1⟩,fun W w hw => hm.2 W w ⟨hw.2,hw.1⟩⟩

theorem selectedV770Id {r s : Rte} (f g : Tri r s) {X Y : S f g}
    (u : X ⟶ Y) :
    ¬ selectedV768Fork f g u (𝟙 X) := by
  intro k
  exact ((selectedV768Classify f g _ _).mp k).2
    ⟨Y,u,⟨⟨𝟙 _,Category.comp_id _⟩,⟨u,Category.id_comp _⟩⟩,fun _ _ q => q.1⟩

theorem selectedV770Map {C B : Type} [Category.{0} C] [Category.{0} B]
    (F : C ⥤ B) {X Y Z : C} {u : X ⟶ Y} {v : X ⟶ Z} (d : selectedV761Div u v) :
    selectedV761Div (F.map u) (F.map v) := by
  obtain ⟨i,e⟩ := d
  exact ⟨F.map i,by rw [← F.map_comp,e]⟩

/-- Common bounds in the larger category can be refined inside the context. -/
theorem selectedV770Lift {r s t p' : Rte} (f g : Tri r s) (h l : Tri t p')
    (F : S f g ⥤ S h l) {X Y Z : S f g} (u : X ⟶ Y) (v : X ⟶ Z)
    (factor : ∀ (T : S h l) (z : F.obj X ⟶ T), selectedV763Upper h l (F.map u) (F.map v) z →
      ∃ (M : S f g) (m : X ⟶ M), selectedV763Upper f g u v m ∧ selectedV761Div (F.map m) z)
    (no : ¬ selectedV768Fork f g u v) :
    ¬ selectedV768Fork h l (F.map u) (F.map v) := by
  intro k
  obtain ⟨join,bad⟩ := (selectedV768Classify h l _ _).mp k
  obtain ⟨T,z,hz⟩ := (selectedV765Native h l _ _).mp join
  obtain ⟨M,m,hm,_⟩ := factor T z hz
  have least : selectedV768Least f g u v := by
    by_contra n
    exact no ((selectedV768Classify f g u v).mpr
      ⟨(selectedV765Native f g _ _).mpr ⟨M,m,hm⟩,n⟩)
  obtain ⟨W,w,hw⟩ := least
  apply bad
  refine ⟨_,F.map w,⟨selectedV770Map F hw.1.1,selectedV770Map F hw.1.2⟩,?_⟩
  intro R a' ha
  obtain ⟨N,q,hq,d⟩ := factor R a' ha
  exact selectedV766Trans (selectedV770Map F (hw.2 N q hq)) d

def selectedV770PrePrefix {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    {α : Four f g} {c : Four (.trans k f) (.trans k g)} (w : Five (.precompose k α) c) :
    (selectedV755Frame (selectedV675Pre k f g) ((π₅ f g).obj ⟨α⟩)
      ((π₅ (.trans k f) (.trans k g)).obj ⟨c⟩)).carrier :=
  selectedV755Act w ((π₅ (.trans k f) (.trans k g)).obj ⟨c⟩) ((selectedV755At c _).put (𝟙 _))

theorem selectedV770PreRead {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    {α β : Four f g} {c : Four (.trans k f) (.trans k g)} (w : Five (.precompose k α) c) (i : Five α β)
    (d : selectedV761Div (step (.pre k i)) (step w)) :
    selectedV761Div (step i) (selectedV770PrePrefix k f g w).2.1 := by
  obtain ⟨k',hk⟩ := d
  obtain ⟨t',ht⟩ := selectedV748Realize (.trans k f) (.trans k g) k'
  rw [← ht] at hk
  have e := selectedV755Read w (.trans (.pre k i) t')
    (hk.symm.trans (selectedV675Comp _ _).symm) ((π₅ (.trans k f) (.trans k g)).obj ⟨c⟩)
  unfold selectedV770PrePrefix
  rw [e]
  exact ⟨(selectedV770PrePrefix k f g t').2.1,rfl⟩

theorem selectedV770Pre {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    {α β γ : Four f g} (i : Five α β) (j : Five α γ)
    (no : ¬ selectedV768Fork f g (step i) (step j)) :
    ¬ selectedV768Fork (.trans k f) (.trans k g) (step (.pre k i)) (step (.pre k j)) := by
  rw [← selectedV675PreStep,← selectedV675PreStep]
  refine selectedV770Lift f g (.trans k f) (.trans k g) (selectedV675Pre k f g) (step i) (step j) ?_ no
  intro T z hz
  obtain ⟨w,hw⟩ := selectedV748Realize (.trans k f) (.trans k g) z
  rw [← hw] at hz ⊢
  unfold selectedV763Upper at hz
  rw [selectedV675PreStep,selectedV675PreStep] at hz
  refine ⟨_,(selectedV770PrePrefix k f g w).2.1,
    ⟨selectedV770PreRead k f g w i hz.1,selectedV770PreRead k f g w j hz.2⟩,
    (selectedV770PrePrefix k f g w).2.2,?_⟩
  have e := selectedV755Recover w T ((selectedV755At T.as.val T).put (𝟙 _))
  rw [(selectedV755At T.as.val T).recover,Category.comp_id] at e
  exact e

def selectedV770PostPrefix {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    {α : Four f g} {c : Four (.trans f k) (.trans g k)} (w : Five (.postcompose α k) c) :
    (selectedV755Frame (selectedV675Post f g k) ((π₅ f g).obj ⟨α⟩)
      ((π₅ (.trans f k) (.trans g k)).obj ⟨c⟩)).carrier :=
  selectedV755Act w ((π₅ (.trans f k) (.trans g k)).obj ⟨c⟩) ((selectedV755At c _).put (𝟙 _))

theorem selectedV770PostRead {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    {α β : Four f g} {c : Four (.trans f k) (.trans g k)} (w : Five (.postcompose α k) c) (i : Five α β)
    (d : selectedV761Div (step (.post i k)) (step w)) :
    selectedV761Div (step i) (selectedV770PostPrefix f g k w).2.1 := by
  obtain ⟨k',hk⟩ := d
  obtain ⟨t',ht⟩ := selectedV748Realize (.trans f k) (.trans g k) k'
  rw [← ht] at hk
  have e := selectedV755Read w (.trans (.post i k) t')
    (hk.symm.trans (selectedV675Comp _ _).symm) ((π₅ (.trans f k) (.trans g k)).obj ⟨c⟩)
  unfold selectedV770PostPrefix
  rw [e]
  exact ⟨(selectedV770PostPrefix f g k t').2.1,rfl⟩

theorem selectedV770Post {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    {α β γ : Four f g} (i : Five α β) (j : Five α γ)
    (no : ¬ selectedV768Fork f g (step i) (step j)) :
    ¬ selectedV768Fork (.trans f k) (.trans g k) (step (.post i k)) (step (.post j k)) := by
  rw [← selectedV675PostStep,← selectedV675PostStep]
  refine selectedV770Lift f g (.trans f k) (.trans g k) (selectedV675Post f g k) (step i) (step j) ?_ no
  intro T z hz
  obtain ⟨w,hw⟩ := selectedV748Realize (.trans f k) (.trans g k) z
  rw [← hw] at hz ⊢
  unfold selectedV763Upper at hz
  rw [selectedV675PostStep,selectedV675PostStep] at hz
  refine ⟨_,(selectedV770PostPrefix f g k w).2.1,
    ⟨selectedV770PostRead f g k w i hz.1,selectedV770PostRead f g k w j hz.2⟩,
    (selectedV770PostPrefix f g k w).2.2,?_⟩
  have e := selectedV755Recover w T ((selectedV755At T.as.val T).put (𝟙 _))
  rw [(selectedV755At T.as.val T).recover,Category.comp_id] at e
  exact e

theorem selectedV770Vertical {r s : Rte} {f g h : Tri r s}
    {a b c : Four f g} {d e l : Four g h}
    (i : Five a b) (k : Five a c) (j : Five d e) (m : Five d l)
    (left : ¬ selectedV768Fork f g (step i) (step k))
    (right : ¬ selectedV768Fork g h (step j) (step m)) :
    ¬ selectedV768Fork f h (step (.vcomp i j)) (step (.vcomp k m)) := by
  rw [← selectedV676BifunctorStep,← selectedV676BifunctorStep]
  intro bad
  rcases (selectedV768Competition f g h (step i) (step k) (step j) (step m)).mp bad with q|q
  · exact left q.1
  · exact right q.2

theorem selectedV770Refl {r s : Rte} {f g : Tri r s} {α β : Four f g}
    (u : Five α β) : ¬ selectedV768Fork f g (step u) (step (.refl α)) := by
  rw [selectedV675Refl]
  exact selectedV770Id f g (step u)

/-- Induct on the actual generating position, retaining both raw targets. -/
theorem selectedV770Form {r s : Rte} {f g : Tri r s} {α β : Four f g}
    (u : Five α β) (hu : SelectedV754Form u) :
    ∀ {γ : Four f g} (v : Five α γ), SelectedV754Form v →
      ¬ selectedV768Fork f g (step u) (step v) := by
  induction hu with
  | root w h =>
    intro γ v hv
    exact selectedV769NoFork w v h hv
  | pre k w hw ih =>
    intro γ v hv
    cases hv
    case root =>
      apply selectedV770Swap
      apply selectedV769NoFork _ _ _ (.pre k w hw)
      assumption
    case pre =>
      apply selectedV770Pre
      apply ih
      assumption
  | post k w hw ih =>
    intro γ v hv
    cases hv
    case root =>
      apply selectedV770Swap
      apply selectedV769NoFork _ _ _ (.post k w hw)
      assumption
    case post =>
      apply selectedV770Post
      apply ih
      assumption
  | left b w hw ih =>
    intro γ v hv
    cases hv
    case root =>
      apply selectedV770Swap
      apply selectedV769NoFork _ _ _ (.left b w hw)
      assumption
    case left =>
      apply selectedV770Vertical
      · apply ih
        assumption
      · exact selectedV770Refl _
    case right =>
      apply selectedV770Vertical
      · exact selectedV770Refl _
      · apply selectedV770Swap
        exact selectedV770Refl _
  | right a w hw ih =>
    intro γ v hv
    cases hv
    case root =>
      apply selectedV770Swap
      apply selectedV769NoFork _ _ _ (.right a w hw)
      assumption
    case left =>
      apply selectedV770Vertical
      · apply selectedV770Swap
        exact selectedV770Refl _
      · exact selectedV770Refl _
    case right =>
      apply selectedV770Vertical
      · exact selectedV770Refl _
      · apply ih
        assumption

theorem selectedV770NoFork {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z)
    (hu : selectedV763Genuine f g u) (hv : selectedV763Genuine f g v) :
    ¬ selectedV768Fork f g u v := by
  obtain ⟨i,hi,ei⟩ := hu
  obtain ⟨j,hj,ej⟩ := hv
  rw [← ei,← ej]
  exact selectedV770Form i hi j hj

theorem selectedV770Least {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z)
    (hu : selectedV677Weight f g u = 1) (hv : selectedV677Weight f g v = 1) :
    selectedV765Join u v ↔ selectedV768Least f g u v := by
  constructor
  · intro j
    by_contra bad
    exact selectedV770NoFork f g u v ((selectedV763One f g u).mpr hu)
      ((selectedV763One f g v).mpr hv) ((selectedV768Classify f g u v).mpr ⟨j,bad⟩)
  · exact fun h => ((selectedV767Least f g u v).mp h).1

theorem selectedV770Unique {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z)
    (hu : selectedV677Weight f g u = 1) (hv : selectedV677Weight f g v = 1) :
    selectedV767Unique f g u v := by
  intro T W w z hw hz
  have j := (selectedV765Native f g u v).mpr ⟨T,w,hw.1⟩
  exact ((selectedV767Least f g u v).mp
    ((selectedV770Least f g u v hu hv).mp j)).2 T W w z hw hz

theorem selectedV770Between {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z)
    (hu : selectedV677Weight f g u = 1) (hv : selectedV677Weight f g v = 1)
    {I : Type} [Nonempty I] (R : I → S f g) (l : ∀ i, X ⟶ R i) :
    selectedV766Between u v R l ↔ ∀ i, selectedV763Upper f g u v (l i) := by
  constructor
  · rintro ⟨M,m,d,e,h⟩ i
    exact ⟨selectedV766Trans d (h i),selectedV766Trans e (h i)⟩
  · exact (selectedV767All f g u v).mp (selectedV770Unique f g u v hu hv) I inferInstance R l

end Native

#print axioms selectedV770Swap
#print axioms selectedV770Id
#print axioms selectedV770Map
#print axioms selectedV770Lift
#print axioms selectedV770PrePrefix
#print axioms selectedV770PreRead
#print axioms selectedV770Pre
#print axioms selectedV770PostPrefix
#print axioms selectedV770PostRead
#print axioms selectedV770Post
#print axioms selectedV770Vertical
#print axioms selectedV770Refl
#print axioms selectedV770Form
#print axioms selectedV770NoFork
#print axioms selectedV770Least
#print axioms selectedV770Unique
#print axioms selectedV770Between
end
end KUOS.Architecture.QiC60SharedEdgeV770
