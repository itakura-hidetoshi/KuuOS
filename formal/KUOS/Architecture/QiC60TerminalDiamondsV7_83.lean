import KUOS.Architecture.QiC60TerminalAtomsV7_82

/-! Terminal diamonds by recovering the final contextual segment.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV783
open KUOS.Architecture.QiC60SharedEdgeV782
open KUOS.Architecture.QiC60SharedEdgeV781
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


section Segment
variable {C B : Type} [Category.{0} C] [Category.{0} B]

def selectedV783Has {X Y Z : C} (x : X ⟶ Z) (u : Y ⟶ Z) : Prop :=
  ∃ i : X ⟶ Y, i ≫ u = x

def selectedV783Diamond {U V H : C} (u : U ⟶ H) (v : V ⟶ H) : Prop :=
  ∀ X Y, ∀ x : X ⟶ H, ∀ y : Y ⟶ H,
    selectedV783Has x u → selectedV783Has y u →
    selectedV783Has x v → selectedV783Has y v →
    ∃ W, ∃ w : W ⟶ H, selectedV783Has x w ∧ selectedV783Has y w ∧
      selectedV783Has w u ∧ selectedV783Has w v

theorem selectedV783Swap {U V H : C} {u : U ⟶ H} {v : V ⟶ H}
    (h : selectedV783Diamond u v) : selectedV783Diamond v u := by
  intro X Y x y a₀ b₀ c d
  obtain ⟨W,w,i,j,k,l⟩ := h X Y x y c d a₀ b₀
  exact ⟨W,w,i,j,l,k⟩

theorem selectedV783Id {U H : C} (u : U ⟶ H) : selectedV783Diamond u (𝟙 H) :=
  fun _ _ _ _ i j _ _ => ⟨U,u,i,j,⟨𝟙 U,Category.id_comp _⟩,⟨u,Category.comp_id _⟩⟩

theorem selectedV783Prod {U V H : C} {L M N : B}
    {u : U ⟶ H} {v : V ⟶ H} {l : L ⟶ N} {m : M ⟶ N}
    (h : selectedV783Diamond u v) (k : selectedV783Diamond l m) :
    selectedV783Diamond (selectedV755Both u l) (selectedV755Both v m) := by
  rintro X Y x y ⟨i,hi⟩ ⟨j,hj⟩ ⟨a₀,ha⟩ ⟨b₀,hb⟩
  obtain ⟨W,w,⟨c,hc⟩,⟨d,hd⟩,⟨e,he⟩,⟨p₀,hp⟩⟩ := h X.1 Y.1 x.1 y.1
    ⟨i.1,congrArg _root_.Prod.fst hi⟩ ⟨j.1,congrArg _root_.Prod.fst hj⟩
    ⟨a₀.1,congrArg _root_.Prod.fst ha⟩ ⟨b₀.1,congrArg _root_.Prod.fst hb⟩
  obtain ⟨Z,z,⟨c',hc'⟩,⟨d',hd'⟩,⟨e',he'⟩,⟨p',hp'⟩⟩ := k X.2 Y.2 x.2 y.2
    ⟨i.2,congrArg _root_.Prod.snd hi⟩ ⟨j.2,congrArg _root_.Prod.snd hj⟩
    ⟨a₀.2,congrArg _root_.Prod.snd ha⟩ ⟨b₀.2,congrArg _root_.Prod.snd hb⟩
  exact ⟨(W,Z),(w,z),⟨(c,c'),_root_.Prod.ext hc hc'⟩,⟨(d,d'),_root_.Prod.ext hd hd'⟩,
    ⟨(e,e'),_root_.Prod.ext he he'⟩,⟨(p₀,p'),_root_.Prod.ext hp hp'⟩⟩

theorem selectedV783Tail (F : C ⥤ B) {U H : C} {T : B} (u : U ⟶ H)
    (z : (selectedV777Frame F H T).carrier)
    (a₀ : (selectedV777Frame F U T).carrier) (h : selectedV777Push F T u a₀ = z) :
    selectedV783Has z.2.1 u := by
  subst z
  exact ⟨a₀.2.1,rfl⟩

theorem selectedV783Lift (F : C ⥤ B) {U V H : C} (u : U ⟶ H) (v : V ⟶ H)
    (h : selectedV783Diamond u v)
    (extract : ∀ T, ∀ x : T ⟶ F.obj H, selectedV783Has x (F.map u) →
      selectedV783Has x (F.map v) → ∃ Z, ∃ w : Z ⟶ H, selectedV783Has x (F.map w) ∧
        selectedV783Has w u ∧ selectedV783Has w v) :
    selectedV783Diamond (F.map u) (F.map v) := by
  intro X Y x y a₀ b₀ c d
  obtain ⟨P,p₀,⟨i,hi⟩,pu,pv⟩ := extract X x a₀ c
  obtain ⟨Q,q₀,⟨j,hj⟩,qu,qv⟩ := extract Y y b₀ d
  obtain ⟨W,w,⟨l,hl⟩,⟨m,hm⟩,⟨k,hk⟩,⟨n₀,hn⟩⟩ := h P Q p₀ q₀ pu qu pv qv
  exact ⟨F.obj W,F.map w,⟨i ≫ F.map l,by rw [Category.assoc,← F.map_comp,hl,hi]⟩,
    ⟨j ≫ F.map m,by rw [Category.assoc,← F.map_comp,hm,hj]⟩,
    ⟨F.map k,by rw [← F.map_comp,hk]⟩,⟨F.map n₀,by rw [← F.map_comp,hn]⟩⟩
end Segment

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







theorem selectedV783Run {r s : Rte} {f g : Tri r s} {β : Four f g}
    (T : S f g) (x₀ : T ⟶ (π₅ f g).obj ⟨β⟩) :
    ∃ z : (selectedV777At β T).carrier, (selectedV777At β T).read z = x₀ ∧
      ∀ {α : Four f g} (u : Five α β) (i : T ⟶ (π₅ f g).obj ⟨α⟩), i ≫ step u = x₀ →
        ∃ t : (selectedV777At α T).carrier, selectedV777Act u T t = z ∧
          (selectedV777At α T).read t = i := by
  obtain ⟨w,hw⟩ := selectedV748Realize f g x₀
  let a₀ := (selectedV777At T.as.val T).put (𝟙 T) ⟨T,𝟙 T⟩
  refine ⟨selectedV777Act w T a₀,?_,?_⟩
  · rw [selectedV777Recover]
    unfold a₀
    rw [SelectedV777Frame.recover,Category.id_comp,hw]
  · intro α u i hi
    obtain ⟨k,hk⟩ := selectedV748Realize f g i
    have e : step (.trans k u) = step w := by rw [selectedV675Comp,hk,hi,hw]
    refine ⟨selectedV777Act k T a₀,congrFun (selectedV777Read _ _ e T) a₀,?_⟩
    rw [selectedV777Recover]
    unfold a₀
    rw [SelectedV777Frame.recover,Category.id_comp,hk]

theorem selectedV783Put {r s : Rte} {f g : Tri r s} {α β : Four f g}
    (u : Five α β) (hu : selectedV754Root u) (T : S f g)
    (t : (selectedV777At α T).carrier) :
    selectedV777Act u T t = (selectedV777At β T).put
      ((selectedV777At α T).read t ≫ step u) ⟨_,(selectedV777At α T).read t⟩ := by
  cases u <;> simp only [selectedV754Root] at hu <;> first | exact hu.elim | rfl

theorem selectedV783Roots {r s : Rte} {f g : Tri r s} {α β γ : Four f g}
    (u : Five α γ) (v : Five β γ) (hu : selectedV754Root u) (hv : selectedV754Root v)
    {T : S f g} (i : T ⟶ (π₅ f g).obj ⟨α⟩) (j : T ⟶ (π₅ f g).obj ⟨β⟩)
    (e : i ≫ step u = j ≫ step v) : α = β ∧ HEq u v ∧ HEq i j := by
  obtain ⟨z,_,h⟩ := selectedV783Run T (j ≫ step v)
  obtain ⟨a₀,ha,ia⟩ := h u i e
  obtain ⟨b₀,hb,jb⟩ := h v j rfl
  have m := congrArg (selectedV777At γ T).mark (ha.trans hb.symm)
  rw [selectedV777Mark u hu,selectedV777Mark v hv,ia,jb] at m
  have ab : α = β := congrArg (fun W : S f g => W.as.val) (Sigma.mk.inj m).1
  subst β
  have ij : i = j := eq_of_heq (Sigma.mk.inj m).2
  rw [← ij] at e
  have uv := (selectedV755Cancel i _ _).mp e
  have k := selectedV769Read u v uv
  rw [selectedV769Mark u hu,selectedV769Mark v hv] at k
  have key := eq_of_heq (Sigma.mk.inj (Option.some.inj k)).2
  exact ⟨rfl,(Sigma.mk.inj key).2,heq_of_eq ij⟩

theorem selectedV783NoUnit {r s : Rte} {f g : Tri r s} {C : Type} [Category.{0} C]
    (F : C ⥤ S f g) {U H : C} (u : U ⟶ H) (h : selectedV677Weight f g (F.map u) = 1)
    (k : selectedV783Has (𝟙 H) u) : False := by
  obtain ⟨i,hi⟩ := k
  have e : F.map i ≫ F.map u = 𝟙 (F.obj H) := by rw [← F.map_comp,hi,F.map_id]
  have z := (selectedV679IsIso_iff_weight_zero f g (𝟙 (F.obj H))).mp (by infer_instance)
  rw [← e,selectedV677WeightComp,h] at z
  omega

theorem selectedV783Block {r s : Rte} {f g : Tri r s} {C : Type} [Category.{0} C]
    (F : C ⥤ S f g) {U H : C} (u : U ⟶ H) (h : selectedV677Weight f g (F.map u) = 1)
    (T : S f g) (t : (selectedV777Frame F U T).carrier) (x₀ : T ⟶ F.obj H)
    (m : Σ Z : S f g, T ⟶ Z)
    (e : selectedV777Push F T u t = (selectedV777Frame F H T).put x₀ m) : False :=
  selectedV783NoUnit F u h (selectedV783Tail F u _ t e)

theorem selectedV783Mixed {r s : Rte} {f g : Tri r s} {α β : Four f g}
    (v : Five α β) (hv : SelectedV754Form v) (nr : ¬ selectedV754Root v)
    (T : S f g) (t : (selectedV777At α T).carrier) (x₀ : T ⟶ (π₅ f g).obj ⟨β⟩)
    (m : Σ Z : S f g, T ⟶ Z)
    (e : selectedV777Act v T t = (selectedV777At β T).put x₀ m) : False := by
  have one := (selectedV763One f g (step v)).mp ⟨v,hv,rfl⟩
  cases v
  case refl => cases hv; contradiction
  case trans => cases hv; contradiction
  case pre k f g a b u =>
    rw [← selectedV675PreStep] at one
    exact selectedV783Block (selectedV675Pre k f g) (step u) one T t x₀ m e
  case post u k =>
    rw [← selectedV675PostStep] at one
    exact selectedV783Block (selectedV675Post _ _ k) (step u) one T t x₀ m e
  case vcomp f g h a a' b b' u w =>
    rw [← selectedV676BifunctorStep] at one
    exact selectedV783Block (selectedV676Bifunctor f h g)
      (selectedV755Both (step b) (step w)) one T t x₀ m e
  all_goals exact nr True.intro

theorem selectedV783Root {r s : Rte} {f g : Tri r s} {α β γ : Four f g}
    (u : Five α γ) (v : Five β γ) (hu : selectedV754Root u) (hv : SelectedV754Form v) :
    selectedV783Diamond (step u) (step v) := by
  rintro X Y x₀ y₀ ⟨i,hi⟩ hy ⟨j,hj⟩ _
  by_cases h : selectedV754Root v
  · obtain ⟨ab,uv,_⟩ := selectedV783Roots u v hu h i j (hi.trans hj.symm)
    subst β
    have eq : u = v := eq_of_heq uv
    subst v
    exact ⟨_,step u,⟨i,hi⟩,hy,⟨𝟙 _,Category.id_comp _⟩,⟨𝟙 _,Category.id_comp _⟩⟩
  · obtain ⟨z,_,read⟩ := selectedV783Run X x₀
    obtain ⟨a₀,ha,_⟩ := read u i hi
    obtain ⟨b₀,hb,_⟩ := read v j hj
    exact (selectedV783Mixed v hv h X b₀ _ _
      (hb.trans (ha.symm.trans (selectedV783Put u hu X a₀)))).elim

theorem selectedV783Pre {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    {α β γ : Four f g} (i : Five α γ) (j : Five β γ)
    (h : selectedV783Diamond (step i) (step j)) :
    selectedV783Diamond (step (.pre k i)) (step (.pre k j)) := by
  rw [← selectedV675PreStep,← selectedV675PreStep]
  apply selectedV783Lift (selectedV675Pre k f g) (step i) (step j) h
  rintro T x₀ ⟨a₀,ha⟩ ⟨b₀,hb⟩
  rw [selectedV675PreStep] at ha hb
  obtain ⟨z,hz,read⟩ := selectedV783Run T x₀
  obtain ⟨p₀,hp,_⟩ := read (.pre k i) a₀ ha
  obtain ⟨q₀,hq,_⟩ := read (.pre k j) b₀ hb
  exact ⟨z.1,z.2.1,⟨z.2.2.1,hz⟩,
    selectedV783Tail (selectedV675Pre k f g) (step i) z p₀ hp,
    selectedV783Tail (selectedV675Pre k f g) (step j) z q₀ hq⟩

theorem selectedV783Post {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    {α β γ : Four f g} (i : Five α γ) (j : Five β γ)
    (h : selectedV783Diamond (step i) (step j)) :
    selectedV783Diamond (step (.post i k)) (step (.post j k)) := by
  rw [← selectedV675PostStep,← selectedV675PostStep]
  apply selectedV783Lift (selectedV675Post f g k) (step i) (step j) h
  rintro T x₀ ⟨a₀,ha⟩ ⟨b₀,hb⟩
  rw [selectedV675PostStep] at ha hb
  obtain ⟨z,hz,read⟩ := selectedV783Run T x₀
  obtain ⟨p₀,hp,_⟩ := read (.post i k) a₀ ha
  obtain ⟨q₀,hq,_⟩ := read (.post j k) b₀ hb
  exact ⟨z.1,z.2.1,⟨z.2.2.1,hz⟩,
    selectedV783Tail (selectedV675Post f g k) (step i) z p₀ hp,
    selectedV783Tail (selectedV675Post f g k) (step j) z q₀ hq⟩

theorem selectedV783Vertical {r s : Rte} {f g h : Tri r s}
    {α β γ : Four f g} (i : Five α γ) (j : Five β γ)
    {a b c : Four g h} (l : Five a c) (m : Five b c)
    (left : selectedV783Diamond (step i) (step j))
    (right : selectedV783Diamond (step l) (step m)) :
    selectedV783Diamond (step (.vcomp i l)) (step (.vcomp j m)) := by
  rw [← selectedV676BifunctorStep,← selectedV676BifunctorStep]
  apply selectedV783Lift (selectedV676Bifunctor f g h) (selectedV755Both (step i) (step l)) (selectedV755Both (step j) (step m)) (selectedV783Prod left right)
  rintro T x₀ ⟨a₀,ha⟩ ⟨b₀,hb⟩
  change a₀ ≫ (selectedV676Bifunctor f g h).map (step i,step l) = x₀ at ha
  change b₀ ≫ (selectedV676Bifunctor f g h).map (step j,step m) = x₀ at hb
  rw [selectedV676BifunctorStep] at ha hb
  obtain ⟨z,hz,read⟩ := selectedV783Run T x₀
  obtain ⟨p₀,hp,_⟩ := read (.vcomp i l) a₀ ha
  obtain ⟨q₀,hq,_⟩ := read (.vcomp j m) b₀ hb
  exact ⟨z.1,z.2.1,⟨z.2.2.1,hz⟩,
    selectedV783Tail (selectedV676Bifunctor f g h) (selectedV755Both (step i) (step l)) z p₀ hp,
    selectedV783Tail (selectedV676Bifunctor f g h) (selectedV755Both (step j) (step m)) z q₀ hq⟩

theorem selectedV783Refl {r s : Rte} {f g : Tri r s} {α β : Four f g}
    (u : Five α β) : selectedV783Diamond (step u) (step (.refl β)) := by
  rw [selectedV675Refl]
  exact selectedV783Id _

theorem selectedV783Form {r s : Rte} {f g : Tri r s} {α β : Four f g}
    (u : Five β α) (hu : SelectedV754Form u) :
    ∀ {γ : Four f g} (v : Five γ α), SelectedV754Form v →
      selectedV783Diamond (step u) (step v) := by
  induction hu with
  | root w h =>
    intro γ v hv
    exact selectedV783Root w v h hv
  | pre k w hw ih =>
    intro γ v hv
    cases hv
    case root =>
      apply selectedV783Swap
      apply selectedV783Root _ _ _ (.pre k w hw)
      assumption
    case pre =>
      apply selectedV783Pre
      apply ih
      assumption
  | post k w hw ih =>
    intro γ v hv
    cases hv
    case root =>
      apply selectedV783Swap
      apply selectedV783Root _ _ _ (.post k w hw)
      assumption
    case post =>
      apply selectedV783Post
      apply ih
      assumption
  | left b w hw ih =>
    intro γ v hv
    cases hv
    case root =>
      apply selectedV783Swap
      apply selectedV783Root _ _ _ (.left b w hw)
      assumption
    case left =>
      apply selectedV783Vertical
      · apply ih
        assumption
      · exact selectedV783Refl _
    case right =>
      apply selectedV783Vertical
      · exact selectedV783Refl _
      · apply selectedV783Swap
        exact selectedV783Refl _
  | right a w hw ih =>
    intro γ v hv
    cases hv
    case root =>
      apply selectedV783Swap
      apply selectedV783Root _ _ _ (.right a w hw)
      assumption
    case left =>
      apply selectedV783Vertical
      · apply selectedV783Swap
        exact selectedV783Refl _
      · exact selectedV783Refl _
    case right =>
      apply selectedV783Vertical
      · exact selectedV783Refl _
      · apply ih
        assumption


theorem selectedV783Local {r s : Rte} {f g : Tri r s} {A B H : S f g}
    (x₀ : A ⟶ H) (y₀ : B ⟶ H) : selectedV782Local x₀ y₀ := by
  intro U V u v hu hv
  obtain ⟨i,hi,ei⟩ := hu
  obtain ⟨j,hj,ej⟩ := hv
  rw [← ei,← ej]
  intro a₀ b₀
  obtain ⟨W,w,l,m,c,d⟩ := selectedV783Form i hi j hj A B x₀ y₀ a₀.1 a₀.2 b₀.1 b₀.2
  exact ⟨W,w,⟨l,m⟩,c,d⟩

theorem selectedV783Greatest {r s : Rte} {f g : Tri r s} {A B H : S f g}
    (x₀ : A ⟶ H) (y₀ : B ⟶ H) : selectedV782Greatest x₀ y₀ :=
  (selectedV782Criterion x₀ y₀).mpr (fun _ _ i j _ _ => selectedV783Local i j)

theorem selectedV783Unique {r s : Rte} {f g : Tri r s} {H : S f g}
    {I : Type} {R : I → S f g} (d : ∀ i, R i ⟶ H) : selectedV781Unique d :=
  selectedV781Reduction d ((selectedV781Binary H).mpr (fun _ _ i j => selectedV783Greatest i j))
end Native






variable {a b : Fin 9}
section Flag
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {U V : SelectedV685Local L M q}
variable (P : Polygon)






theorem selectedV783Flag {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) : selectedV774Common P x y := by
  by_contra h
  obtain ⟨_,_,_,u,v,_,_,bad⟩ := selectedV782Flag P x y h
  exact bad ((selectedV782Criterion u v).mp (selectedV783Greatest u v))
end Flag

variable (A B : SelectedV688Vertex a b) (D : SelectedV721Object A B)
variable (P : Polygon)
local notation "S₃" => Site.face P
local notation "H₃" => selectedV700Site (Site.face P)

theorem selectedV783Path (p : Quiver.Path A B)
    (X : ∀ s : Site, s ≤ S₃ → selectedV688Fibre H₃ p)
    (d : SelectedV739Arrows P X) {L M : selectedV688Fibre H₃ p}
    (x : selectedV739Cone P X d L) (y : selectedV739Cone P X d M) :
    selectedV774Common P x y := by
  induction p with
  | nil => exact selectedV774Nil P X d x y
  | @cons U V p e ih =>
    apply (selectedV774Split A P p e X d x y).mpr
    let l := selectedV739Split A P p e X d L x
    let m := selectedV739Split A P p e X d M y
    exact ⟨ih (fun s k => (X s k).1) (fun s t u k => (d s t u k).1) l.1 m.1,
      fun q => selectedV783Flag P (l.2 q) (m.2 q)⟩

theorem selectedV783Face : ¬ selectedV779Bad A B D P := by
  rintro ⟨p,_,X,d,F,_,L,M,x,y,n,q,i,h⟩
  exact h ((selectedV779Path A B P p X d (F L x) (F M y)).mp
    (selectedV783Path A B P p X d (F L x) (F M y)) n q i)

theorem selectedV783Connected :
    IsConnected (CostructuredArrow (selectedV722Comparison A B) D) ↔
    Nonempty (CostructuredArrow (selectedV722Comparison A B) D) := by
  rw [selectedV779Connected A B D,selectedV772Entrance A B D]
  exact ⟨fun h => h.1,fun h => ⟨h,selectedV783Face A B D⟩⟩

theorem selectedV783Adjunction :
    (∃ G, Nonempty ((selectedV722Comparison A B) ⊣ G)) ↔
    ∀ Y : SelectedV721Object A B, Nonempty (CostructuredArrow (selectedV722Comparison A B) Y) :=
  (selectedV772Adjunction A B).trans (forall_congr' fun Y => selectedV783Connected A B Y)

#print axioms selectedV783Has
#print axioms selectedV783Diamond
#print axioms selectedV783Swap
#print axioms selectedV783Id
#print axioms selectedV783Prod
#print axioms selectedV783Tail
#print axioms selectedV783Lift
#print axioms selectedV783Run
#print axioms selectedV783Put
#print axioms selectedV783Roots
#print axioms selectedV783NoUnit
#print axioms selectedV783Block
#print axioms selectedV783Mixed
#print axioms selectedV783Root
#print axioms selectedV783Pre
#print axioms selectedV783Post
#print axioms selectedV783Vertical
#print axioms selectedV783Refl
#print axioms selectedV783Form
#print axioms selectedV783Local
#print axioms selectedV783Greatest
#print axioms selectedV783Unique
#print axioms selectedV783Flag
#print axioms selectedV783Path
#print axioms selectedV783Face
#print axioms selectedV783Connected
#print axioms selectedV783Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV783
