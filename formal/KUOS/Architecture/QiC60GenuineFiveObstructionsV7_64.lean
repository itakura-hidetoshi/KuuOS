import KUOS.Architecture.QiC60FiveDiamondsV7_63

/-! Genuine Five exchange, root separation and higher extension obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV764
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




local notation "π₅" => selectedV675Project
open scoped Classical

theorem selectedV764Exchange {r s : Rte} {f g h : Tri r s}
    {a a' : Four f g} {b b' : Four g h}
    (u : Five a a') (v : Five b b') (hu : SelectedV754Form u) (hv : SelectedV754Form v) :
    selectedV763Diamond f h (step (.vcomp u (.refl b))) (step (.vcomp (.refl a) v))
      (step (.vcomp u v)) := by
  exact ⟨step (.vcomp (.refl a') v),step (.vcomp u (.refl b')),
    ⟨_,.right a' v hv,rfl⟩,⟨_,.left b' u hu,rfl⟩,
    (selectedV675SplitLR u v).symm,(selectedV675SplitRL u v).symm⟩

theorem selectedV764Transport {r s t l : Rte} (f g : Tri r s) (k m : Tri t l)
    (F : S f g ⥤ S k m)
    (weight : ∀ {A B : S f g} (u : A ⟶ B),
      selectedV677Weight k m (F.map u) = selectedV677Weight f g u)
    {X Y Z T : S f g} (u : X ⟶ Y) (v : X ⟶ Z) (w : X ⟶ T)
    (hw : selectedV763Diamond f g u v w) :
    selectedV763Diamond k m (F.map u) (F.map v) (F.map w) := by
  obtain ⟨i,j,hi,hj,a,b⟩ := hw
  refine ⟨F.map i,F.map j,?_,?_,?_,?_⟩
  · rw [selectedV763One,weight]
    exact (selectedV763One f g i).mp hi
  · rw [selectedV763One,weight]
    exact (selectedV763One f g j).mp hj
  · rw [← F.map_comp,a]
  · rw [← F.map_comp,b]

theorem selectedV764Pre {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    {X Y Z T : S f g} (u : X ⟶ Y) (v : X ⟶ Z) (w : X ⟶ T)
    (hw : selectedV763Diamond f g u v w) :
    selectedV763Diamond (.trans k f) (.trans k g)
      ((selectedV675Pre k f g).map u) ((selectedV675Pre k f g).map v)
      ((selectedV675Pre k f g).map w) :=
  selectedV764Transport f g _ _ (selectedV675Pre k f g)
    (fun a => selectedV677PreWeight k f g a) u v w hw

theorem selectedV764Post {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    {X Y Z T : S f g} (u : X ⟶ Y) (v : X ⟶ Z) (w : X ⟶ T)
    (hw : selectedV763Diamond f g u v w) :
    selectedV763Diamond (.trans f k) (.trans g k)
      ((selectedV675Post f g k).map u) ((selectedV675Post f g k).map v)
      ((selectedV675Post f g k).map w) :=
  selectedV764Transport f g _ _ (selectedV675Post f g k)
    (fun a => selectedV677PostWeight f g k a) u v w hw

/-- The first root consumes at least one unit of weight, even in a long composite. -/
theorem selectedV764Drop {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) :
    ∀ (T : S f g) (a : T ⟶ (π₅ f g).obj ⟨beta⟩), selectedV754Start w T = some a →
      selectedV677Weight f g a < selectedV676Weight w := by
  induction w
  case trans u v iu iv =>
    intro T a ha
    simp only [selectedV754Start] at ha
    cases e : selectedV754Start u T with
    | none =>
      rw [e] at ha
      have small := iv T a ha
      simp only [selectedV676Weight]
      omega
    | some b =>
      rw [e] at ha
      have eq : b ≫ step v = a := Option.some.inj ha
      rw [← eq,selectedV677WeightComp,selectedV677WeightStep]
      simp only [selectedV676Weight]
      exact Nat.add_lt_add_right (iu T b e) _
  case refl => simp [selectedV754Start]
  case pre => simp [selectedV754Start]
  case post => simp [selectedV754Start]
  case vcomp => simp [selectedV754Start]
  all_goals
    intro T a ha
    simp only [selectedV754Start] at ha
    split at ha
    · rename_i e
      subst T
      have eq := Option.some.inj ha
      subst a
      change selectedV677Weight _ _ (𝟙 _) < 1
      rw [selectedV677WeightId]
      exact Nat.zero_lt_one
    · contradiction

theorem selectedV764Quiet {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) (h : SelectedV754Form w) (nr : ¬ selectedV754Root w)
    (T : S f g) : selectedV754Start w T = none := by
  cases h with
  | root _ h => exact (nr h).elim
  | pre | post | left | right => rfl

theorem selectedV764Separate {r s : Rte} {f g : Tri r s} {alpha beta gamma : Four f g}
    (u : Five alpha beta) (v : Five alpha gamma)
    (hu : selectedV754Root u) (hv : SelectedV754Form v)
    (quiet : selectedV754Start v ((π₅ f g).obj ⟨beta⟩) = none) :
    ¬ ∃ (T : S f g) (w : (π₅ f g).obj ⟨alpha⟩ ⟶ T),
      selectedV763Upper f g (step u) (step v) w := by
  rintro ⟨T,w,⟨i,l⟩,⟨j,r⟩⟩
  have equal : selectedV677Weight f g i = selectedV677Weight f g j := by
    have q : selectedV677Weight f g (step u ≫ i) = selectedV677Weight f g (step v ≫ j) :=
      congrArg (fun a => selectedV677Weight f g a) (l.trans r.symm)
    rw [selectedV677WeightComp,selectedV677WeightComp,selectedV677WeightStep,
      selectedV677WeightStep,selectedV754Weight u (.root u hu),selectedV754Weight v hv] at q
    omega
  obtain ⟨a,ha⟩ := selectedV748Realize f g i
  obtain ⟨b,hb⟩ := selectedV748Realize f g j
  subst i
  subst j
  have k := selectedV754Read (.trans u a) (.trans v b)
    ((selectedV675Comp u a).trans ((l.trans r.symm).trans (selectedV675Comp v b).symm))
    ((π₅ f g).obj ⟨beta⟩)
  have start : selectedV754Start b ((π₅ f g).obj ⟨beta⟩) = some (step a) := by
    simpa only [selectedV754Start,selectedV754Mark u hu,quiet,Category.id_comp] using k.symm
  have drop := selectedV764Drop b _ _ start
  rw [selectedV677WeightStep] at drop
  rw [selectedV677WeightStep,selectedV677WeightStep] at equal
  omega

theorem selectedV764Mixed {r s : Rte} {f g : Tri r s} {alpha beta gamma : Four f g}
    (u : Five alpha beta) (v : Five alpha gamma)
    (hu : selectedV754Root u) (hv : SelectedV754Form v) (nr : ¬ selectedV754Root v) :
    ¬ ∃ (T : S f g) (w : (π₅ f g).obj ⟨alpha⟩ ⟶ T),
      selectedV763Upper f g (step u) (step v) w :=
  selectedV764Separate u v hu hv (selectedV764Quiet v hv nr _)

theorem selectedV764Roots {r s : Rte} {f g : Tri r s} {alpha beta gamma : Four f g}
    (u : Five alpha beta) (v : Five alpha gamma)
    (hu : selectedV754Root u) (hv : selectedV754Root v) (ne : beta ≠ gamma) :
    ¬ ∃ (T : S f g) (w : (π₅ f g).obj ⟨alpha⟩ ⟶ T),
      selectedV763Upper f g (step u) (step v) w := by
  apply selectedV764Separate u v hu (.root v hv)
  have sep : (π₅ f g).obj ⟨beta⟩ ≠ (π₅ f g).obj ⟨gamma⟩ :=
    fun e => ne (congrArg (fun X : S f g => X.as.val) e)
  clear ne
  revert sep
  cases v <;> simp only [selectedV754Root] at hv <;>
    first | exact hv.elim | (intro h; simp [selectedV754Start,h])

theorem selectedV764Parallel {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (u v : Five alpha beta) (hu : selectedV754Root u) (hv : selectedV754Root v)
    {T : S f g} (i j : (π₅ f g).obj ⟨beta⟩ ⟶ T) (e : step u ≫ i = step v ≫ j) :
    i = j := by
  obtain ⟨a,ha⟩ := selectedV748Realize f g i
  obtain ⟨b,hb⟩ := selectedV748Realize f g j
  subst i
  subst j
  have k := selectedV754Read (.trans u a) (.trans v b)
    ((selectedV675Comp u a).trans (e.trans (selectedV675Comp v b).symm))
    ((π₅ f g).obj ⟨beta⟩)
  simpa only [selectedV754Start,selectedV754Mark u hu,selectedV754Mark v hv,
    Category.id_comp,Option.some.injEq] using k

theorem selectedV764ParallelDiamond {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (u v : Five alpha beta) (hu : selectedV754Root u) (hv : selectedV754Root v) :
    (∃ (T : S f g) (w : (π₅ f g).obj ⟨alpha⟩ ⟶ T),
      selectedV763Diamond f g (step u) (step v) w) ↔
    ∃ (T : S f g) (k : (π₅ f g).obj ⟨beta⟩ ⟶ T),
      selectedV763Genuine f g k ∧ step u ≫ k = step v ≫ k := by
  constructor
  · rintro ⟨T,w,i,j,hi,_,l,r⟩
    have e := l.trans r.symm
    have q := selectedV764Parallel u v hu hv i j e
    subst j
    exact ⟨T,i,hi,e⟩
  · rintro ⟨T,k,h,e⟩
    exact ⟨T,step u ≫ k,k,k,h,h,rfl,e.symm⟩

/-- Same source and target, different positions, no common extension at any weight. -/
theorem selectedV764Counter {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      ¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w := by
  let a : Four f f := .ident f
  let b : Four f f := .trans a a
  let u : Five b b := .symm (.refl b)
  let t : Five a a := .symm (.refl a)
  let v : Five b b := .vcomp t (.refl a)
  have hu : selectedV754Root u := trivial
  have hv : SelectedV754Form v := .left a t (.root t trivial)
  exact ⟨(π₅ f f).obj ⟨b⟩,step u,step v,⟨u,.root u hu,rfl⟩,⟨v,hv,rfl⟩,
    selectedV764Mixed u v hu hv (fun h => False.elim h)⟩

theorem selectedV764Higher {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (hu : selectedV677Weight f g u = 1)
    (hv : selectedV677Weight f g v = 1) (bad : ¬ selectedV761Compare u v)
    (no : ¬ ∃ (M : S f g) (q : X ⟶ M), selectedV763Diamond f g u v q)
    (w : X ⟶ T) (k : Nat) :
    (selectedV763Upper f g u v w ∧ selectedV677Weight f g w = k + 3) ↔
    ∃ (L R : S f g) (i : Y ⟶ L) (j : Z ⟶ R) (l : L ⟶ T) (m : R ⟶ T),
      selectedV763Genuine f g i ∧ selectedV763Genuine f g j ∧
      selectedV677Weight f g l = k + 1 ∧ selectedV677Weight f g m = k + 1 ∧
      u ≫ i ≫ l = w ∧ v ≫ j ≫ m = w ∧ (¬ selectedV761Compare (u ≫ i) (v ≫ j)) := by
  constructor
  · rintro ⟨⟨⟨a,ha⟩,⟨b,hb⟩⟩,hw⟩
    obtain ⟨_,_,pa,pb⟩ := selectedV762Residual f g u v hu hv bad a b (ha.trans hb.symm)
    obtain ⟨L,x,l,hx,_,ex⟩ := pa
    obtain ⟨R,y,m,hy,_,ey⟩ := pb
    have hi : selectedV763Genuine f g (step x) := ⟨x,hx,rfl⟩
    have hj : selectedV763Genuine f g (step y) := ⟨y,hy,rfl⟩
    have ea : u ≫ step x ≫ l = w := by rw [ex,ha]
    have eb : v ≫ step y ≫ m = w := by rw [ey,hb]
    have wi : selectedV677Weight f g (u ≫ step x) = 2 := by
      rw [selectedV677WeightComp,hu,(selectedV763One f g _).mp hi]
    have wj : selectedV677Weight f g (v ≫ step y) = 2 := by
      rw [selectedV677WeightComp,hv,(selectedV763One f g _).mp hj]
    refine ⟨L,R,step x,step y,l,m,hi,hj,?_,?_,ea,eb,?_⟩
    · rw [← ea,← Category.assoc,selectedV677WeightComp,wi] at hw
      omega
    · rw [← eb,← Category.assoc,selectedV677WeightComp,wj] at hw
      omega
    · rintro (⟨t,ht⟩|⟨t,ht⟩)
      · exact no ⟨R,v ≫ step y,(selectedV763Exact f g u v hu hv _).mpr
          ⟨⟨⟨step x ≫ t,by rw [← Category.assoc,ht]⟩,⟨step y,rfl⟩⟩,wj⟩⟩
      · exact no ⟨L,u ≫ step x,(selectedV763Exact f g u v hu hv _).mpr
          ⟨⟨⟨step x,rfl⟩,⟨step y ≫ t,by rw [← Category.assoc,ht]⟩⟩,wi⟩⟩
  · rintro ⟨L,R,i,j,l,m,hi,_,wl,_,ea,eb,_⟩
    refine ⟨⟨⟨i ≫ l,ea⟩,⟨j ≫ m,eb⟩⟩,?_⟩
    rw [← ea,selectedV677WeightComp,selectedV677WeightComp,hu,(selectedV763One f g i).mp hi,wl]
    omega

end Native

#print axioms selectedV764Exchange
#print axioms selectedV764Transport
#print axioms selectedV764Pre
#print axioms selectedV764Post
#print axioms selectedV764Drop
#print axioms selectedV764Quiet
#print axioms selectedV764Separate
#print axioms selectedV764Mixed
#print axioms selectedV764Roots
#print axioms selectedV764Parallel
#print axioms selectedV764ParallelDiamond
#print axioms selectedV764Counter
#print axioms selectedV764Higher
end
end KUOS.Architecture.QiC60SharedEdgeV764
