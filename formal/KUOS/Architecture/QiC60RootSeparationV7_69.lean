import KUOS.Architecture.QiC60MinimalCompetitionV7_68

/-! First primitive observation and cancellation of common prefixes.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV769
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
local notation "Obj" => SelectedV674Obj
local notation "arr" => selectedV674Arrow

/-- Retain both endpoints and the actual raw Five witness. -/
def selectedV769Tag {r s : Rte} (f g : Tri r s) :=
  Σ α β : Four f g, Five α β

def selectedV769Start {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) : Option (selectedV769Tag f g) :=
  match w with
  | .refl _ | .vcomp _ _ | .pre _ _ | .post _ _ => none
  | .trans u v =>
    match selectedV769Start u with
    | none => selectedV769Start v
    | some a => some a
  | z => some ⟨_,_,z⟩
termination_by structural w

def selectedV769Pref {r s : Rte} (f g : Tri r s) :
    Obj f g ⥤q Type where
  obj _ := Option (selectedV769Tag f g)
  map w := TypeCat.ofHom fun z =>
    match z with
    | none => selectedV769Start w
    | some a => some a

def selectedV769Raw {r s : Rte} (f g : Tri r s) :
    Kuu.Raw (Obj f g) ⥤ Type :=
  Paths.lift (selectedV769Pref f g)

theorem selectedV769Arrow {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV769Raw f g).map (arr w) none = selectedV769Start w := by
  have e : (selectedV769Raw f g).map (arr w) = (selectedV769Pref f g).map w :=
    Paths.lift_toPath (selectedV769Pref f g) w
  rw [e]
  rfl

theorem selectedV769Some {r s : Rte} (f g : Tri r s)
    {X Y : Obj f g} (l : Quiver.Path X Y) (a : selectedV769Tag f g) :
    (selectedV769Raw f g).map l (some a) = some a := by
  refine Paths.induction (fun {_ _} m =>
    (selectedV769Raw f g).map m (some a) = some a) ?_ ?_ l
  · intro U
    rw [CategoryTheory.Functor.map_id]
    rfl
  · intro U V W m v ih
    change (selectedV769Raw f g).map (m ≫ arr v) (some a) = some a
    rw [Functor.map_comp,types_comp_apply,ih]
    have e : (selectedV769Raw f g).map (arr v) = (selectedV769Pref f g).map v :=
      Paths.lift_toPath (selectedV769Pref f g) v
    rw [e]
    rfl

theorem selectedV769Quiet {r s t u : Rte} (f g : Tri r s) (k l : Tri t u)
     (F : Kuu.Raw (Obj f g) ⥤ Kuu.Raw (Obj k l))
    (he : ∀ {alpha beta : Four f g} (w : Five alpha beta),
      (selectedV769Raw k l).map (F.map (arr w)) none = none)
    {X Y : Obj f g} (m : Quiver.Path X Y) :
    (selectedV769Raw k l).map (F.map m) none = none := by
  refine Paths.induction (fun {_ _} p =>
    (selectedV769Raw k l).map (F.map p) none = none) ?_ ?_ m
  · intro U
    rw [F.map_id,CategoryTheory.Functor.map_id]
    rfl
  · intro U V W p v ih
    change (selectedV769Raw k l).map (F.map (p ≫ arr v)) none = none
    rw [F.map_comp,Functor.map_comp,types_comp_apply,ih]
    exact he v
theorem selectedV769Pre {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV769Raw (.trans k f) (.trans k g)).map ((selectedV675PreRaw k f g).map l) none = none := by
  apply selectedV769Quiet f g
  intro alpha beta w
  rw [show (selectedV675PreRaw k f g).map (arr w) = arr (.pre k w) from
    Paths.lift_toPath (selectedV675PrePref k f g) w]
  exact selectedV769Arrow (.pre k w)

theorem selectedV769Post {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV769Raw (.trans f k) (.trans g k)).map ((selectedV675PostRaw f g k).map l) none = none := by
  apply selectedV769Quiet f g
  intro alpha beta w
  rw [show (selectedV675PostRaw f g k).map (arr w) = arr (.post w k) from
    Paths.lift_toPath (selectedV675PostPref f g k) w]
  exact selectedV769Arrow (.post w k)

theorem selectedV769Left {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h)
     {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV769Raw f h).map ((selectedV675LeftRaw f g beta₀).map l) none = none := by
  apply selectedV769Quiet f g
  intro alpha beta w
  rw [show (selectedV675LeftRaw f g beta₀).map (arr w) = arr (.vcomp w (.refl beta₀)) from
    Paths.lift_toPath (selectedV675LeftPref f g beta₀) w]
  exact selectedV769Arrow (.vcomp w (.refl beta₀))

theorem selectedV769Right {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s)
     {X Y : Obj g h} (l : Quiver.Path X Y) :
    (selectedV769Raw f h).map ((selectedV675RightRaw alpha₀ h).map l) none = none := by
  apply selectedV769Quiet g h
  intro alpha beta w
  rw [show (selectedV675RightRaw alpha₀ h).map (arr w) = arr (.vcomp (.refl alpha₀) w) from
    Paths.lift_toPath (selectedV675RightPref alpha₀ h) w]
  exact selectedV769Arrow (.vcomp (.refl alpha₀) w)

theorem selectedV769Pair {r s : Rte} {f g : Tri r s}
    {alpha beta gamma : Four f g} (u : Five alpha beta) (v : Five beta gamma) :
    (selectedV769Raw f g).map ((arr u).comp (arr v)) none =
    (selectedV769Raw f g).map (arr v) (selectedV769Start u) := by
  change (selectedV769Raw f g).map (arr u ≫ arr v) none = _
  rw [Functor.map_comp,types_comp_apply,selectedV769Arrow]

theorem selectedV769None {r s : Rte} (f g : Tri r s)
    {X Y : Obj f g} {l m : Quiver.Path X Y} (h : SelectedV675Rel f g l m) :
    (selectedV769Raw f g).map l none = (selectedV769Raw f g).map m none := by
  cases h with
  | sequential e =>
    cases e with
    | ident a =>
      rw [selectedV769Arrow]
      change none = (selectedV769Raw f g).map (𝟙 _) none
      rw [CategoryTheory.Functor.map_id]
      rfl
    | compose u v =>
      rw [selectedV769Arrow,selectedV769Pair,selectedV769Start]
      dsimp only
      cases selectedV769Start u with
      | none => exact (selectedV769Arrow v).symm
      | some a => exact (selectedV769Some _ _ (arr v) a).symm
  | preContext _ _ => rw [selectedV769Pre,selectedV769Pre]
  | postContext _ _ => rw [selectedV769Post,selectedV769Post]
  | leftContext _ _ => rw [selectedV769Left,selectedV769Left]
  | rightContext _ _ => rw [selectedV769Right,selectedV769Right]
  | preId _ _ | postId _ _ | leftId _ _ | rightId _ _ =>
    rw [selectedV769Arrow,selectedV769Arrow]
    rfl
  | preComp _ _ _ | postComp _ _ _ | leftComp _ _ _ | rightComp _ _ _ | splitLR _ _ | splitRL _ _ =>
    simp only [selectedV769Pair,selectedV769Arrow,selectedV769Start]

theorem selectedV769Respects {r s : Rte} (f g : Tri r s)  :
    Kuu.Respects (selectedV675Relations f g) (selectedV769Raw f g) := by
  intro X Y l m h
  apply ConcreteCategory.hom_ext
  intro z
  change Option (selectedV769Tag f g) at z
  cases z with
  | none => exact selectedV769None f g h
  | some a => exact (selectedV769Some f g l a).trans (selectedV769Some f g m a).symm

theorem selectedV769Read {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (u v : Five alpha beta) (e : step u = step v)  :
    selectedV769Start u = selectedV769Start v := by
  let F := Kuu.descend (selectedV675Relations f g) (selectedV769Raw f g)
    (selectedV769Respects f g)
  have h : (selectedV769Raw f g).map (arr u) = (selectedV769Raw f g).map (arr v) :=
    congrArg (fun k => F.map k) e
  rw [← selectedV769Arrow,← selectedV769Arrow,h]

theorem selectedV769Mark {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) (h : selectedV754Root w) :
    selectedV769Start w = some ⟨alpha,beta,w⟩ := by
  cases w <;> simp only [selectedV754Root] at h <;>
    first | exact h.elim | simp only [selectedV769Start]

theorem selectedV769Parallel {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (u v : Five alpha beta) (hu : selectedV754Root u) (hv : selectedV754Root v)
    {T : S f g} (i j : (π₅ f g).obj ⟨beta⟩ ⟶ T) :
    step u ≫ i = step v ≫ j ↔ u = v ∧ i = j := by
  constructor
  · intro e
    refine ⟨?_,selectedV764Parallel u v hu hv i j e⟩
    obtain ⟨c,hc⟩ := selectedV748Realize f g i
    obtain ⟨d,hd⟩ := selectedV748Realize f g j
    subst i
    subst j
    have k := selectedV769Read (.trans u c) (.trans v d)
      ((selectedV675Comp u c).trans (e.trans (selectedV675Comp v d).symm))
    simp only [selectedV769Start,selectedV769Mark u hu,selectedV769Mark v hv,
      Option.some.injEq] at k
    have h₁ := eq_of_heq (Sigma.mk.inj k).2
    exact eq_of_heq (Sigma.mk.inj h₁).2
  · rintro ⟨rfl,rfl⟩
    rfl

theorem selectedV769Join {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (u v : Five alpha beta) (hu : selectedV754Root u) (hv : selectedV754Root v) :
    selectedV765Join (step u) (step v) ↔ u = v := by
  constructor
  · rintro ⟨T,i,j,h⟩
    exact ((selectedV769Parallel u v hu hv i j).mp h).1
  · rintro rfl
    exact ⟨_,𝟙 _,𝟙 _,rfl⟩

theorem selectedV769RootLeast {r s : Rte} {f g : Tri r s} {alpha beta gamma : Four f g}
    (u : Five alpha beta) (v : Five alpha gamma)
    (hu : selectedV754Root u) (hv : SelectedV754Form v)
    (j : selectedV765Join (step u) (step v)) :
    selectedV763Least f g (step u) (step v) (step u) := by
  have w := (selectedV765Native f g _ _).mp j
  by_cases h : selectedV754Root v
  · have e : beta = gamma := by
      by_contra ne
      exact selectedV764Roots u v hu h ne w
    subst gamma
    have q := (selectedV769Join u v hu h).mp j
    subst v
    exact ⟨⟨⟨𝟙 _,Category.comp_id _⟩,⟨𝟙 _,Category.comp_id _⟩⟩,fun _ _ z => z.1⟩
  · exact (selectedV764Mixed u v hu hv h w).elim

theorem selectedV769NoFork {r s : Rte} {f g : Tri r s} {alpha beta gamma : Four f g}
    (u : Five alpha beta) (v : Five alpha gamma)
    (hu : selectedV754Root u) (hv : SelectedV754Form v) :
    ¬ selectedV768Fork f g (step u) (step v) := by
  intro k
  obtain ⟨j,bad⟩ := (selectedV768Classify f g _ _).mp k
  exact bad ⟨_,_,selectedV769RootLeast u v hu hv j⟩

theorem selectedV769PrefixJoin {r s : Rte} (f g : Tri r s) {A X Y Z : S f g}
    (p₀ : A ⟶ X) (u : X ⟶ Y) (v : X ⟶ Z) :
    selectedV765Join (p₀ ≫ u) (p₀ ≫ v) ↔ selectedV765Join u v := by
  haveI : Epi p₀ := selectedV755AllEpi f g A X p₀
  constructor
  · rintro ⟨T,i,j,h⟩
    rw [Category.assoc,Category.assoc] at h
    exact ⟨T,i,j,(cancel_epi p₀).mp h⟩
  · rintro ⟨T,i,j,h⟩
    exact ⟨T,i,j,by rw [Category.assoc,Category.assoc,h]⟩

theorem selectedV769PrefixDiv {r s : Rte} (f g : Tri r s) {A X Y Z : S f g}
    (p₀ : A ⟶ X) (u : X ⟶ Y) (v : X ⟶ Z) :
    selectedV761Div (p₀ ≫ u) (p₀ ≫ v) ↔ selectedV761Div u v := by
  haveI : Epi p₀ := selectedV755AllEpi f g A X p₀
  constructor
  · rintro ⟨t,ht⟩
    rw [Category.assoc] at ht
    exact ⟨t,(cancel_epi p₀).mp ht⟩
  · rintro ⟨t,ht⟩
    exact ⟨t,by rw [Category.assoc,ht]⟩

theorem selectedV769PrefixUpper {r s : Rte} (f g : Tri r s) {A X Y Z : S f g}
    (p₀ : A ⟶ X) (u : X ⟶ Y) (v : X ⟶ Z)
    {T : S f g} (z : X ⟶ T) :
    selectedV763Upper f g (p₀ ≫ u) (p₀ ≫ v) (p₀ ≫ z) ↔ selectedV763Upper f g u v z :=
  and_congr (selectedV769PrefixDiv f g p₀ u z) (selectedV769PrefixDiv f g p₀ v z)

theorem selectedV769PrefixLeast {r s : Rte} (f g : Tri r s) {A X Y Z : S f g}
    (p₀ : A ⟶ X) (u : X ⟶ Y) (v : X ⟶ Z) :
    selectedV768Least f g (p₀ ≫ u) (p₀ ≫ v) ↔ selectedV768Least f g u v := by
  constructor
  · rintro ⟨M,m,hm⟩
    obtain ⟨i,hi⟩ := hm.1.1
    rw [Category.assoc] at hi
    subst m
    refine ⟨M,u ≫ i,(selectedV769PrefixUpper f g p₀ u v _).mp hm.1,?_⟩
    intro T z hz
    exact (selectedV769PrefixDiv f g p₀ _ z).mp
      (hm.2 T _ ((selectedV769PrefixUpper f g p₀ u v z).mpr hz))
  · rintro ⟨M,m,hm⟩
    refine ⟨M,p₀ ≫ m,(selectedV769PrefixUpper f g p₀ u v m).mpr hm.1,?_⟩
    intro T z hz
    obtain ⟨i,hi⟩ := hz.1
    rw [Category.assoc] at hi
    subst z
    exact (selectedV769PrefixDiv f g p₀ m _).mpr
      (hm.2 T _ ((selectedV769PrefixUpper f g p₀ u v _).mp hz))

theorem selectedV769PrefixFork {r s : Rte} (f g : Tri r s) {A X Y Z : S f g}
    (p₀ : A ⟶ X) (u : X ⟶ Y) (v : X ⟶ Z) :
    selectedV768Fork f g (p₀ ≫ u) (p₀ ≫ v) ↔ selectedV768Fork f g u v := by
  rw [selectedV768Classify,selectedV768Classify,selectedV769PrefixJoin f g,
    selectedV769PrefixLeast f g]

theorem selectedV769Residual {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (u v : Five alpha beta) (hu : selectedV754Root u) (hv : selectedV754Root v)
    {Y Z : S f g} (i : (π₅ f g).obj ⟨beta⟩ ⟶ Y) (j : (π₅ f g).obj ⟨beta⟩ ⟶ Z) :
    selectedV768Fork f g (step u ≫ i) (step v ≫ j) ↔ u = v ∧ selectedV768Fork f g i j := by
  constructor
  · intro h
    obtain ⟨T,k,l,e⟩ := ((selectedV768Classify f g _ _).mp h).1
    rw [Category.assoc,Category.assoc] at e
    have q := ((selectedV769Parallel u v hu hv _ _).mp e).1
    subst v
    exact ⟨rfl,(selectedV769PrefixFork f g _ _ _).mp h⟩
  · rintro ⟨rfl,h⟩
    exact (selectedV769PrefixFork f g _ _ _).mpr h

theorem selectedV769Simultaneous {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (u v : Five alpha beta) (hu : selectedV754Root u) (hv : selectedV754Root v)
    {I : Type} (R : I → S f g)
    (l : ∀ i, (π₅ f g).obj ⟨alpha⟩ ⟶ R i) :
    selectedV766Between (step u) (step v) R l ↔
      u = v ∧ ∀ i, selectedV761Div (step u) (l i) := by
  constructor
  · rintro ⟨M,m,a₁,a₂,d⟩
    have h := (selectedV765Native f g (step u) (step v)).mpr ⟨M,m,a₁,a₂⟩
    exact ⟨(selectedV769Join u v hu hv).mp h,fun i => selectedV766Trans a₁ (d i)⟩
  · rintro ⟨rfl,d⟩
    exact ⟨_,step u,⟨𝟙 _,Category.comp_id _⟩,⟨𝟙 _,Category.comp_id _⟩,d⟩

end Native

section Flag
variable {a b : Fin 9}
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {X Y : SelectedV685Local L M q}

theorem selectedV769Incidence (i j : X ⟶ Y) (k : SelectedV658Generator)
    (u v : NativeV621Five (X.raw k.2.1) (Y.raw k.2.1))
    (hu : selectedV754Root u) (hv : selectedV754Root v)
    (hi : selectedV675Step u = i.app k.2.1) (hj : selectedV675Step v = j.app k.2.1) :
    u = v := by
  apply (selectedV769Join u v hu hv).mp
  rw [hi,hj]
  exact selectedV765Pair i j k

end Flag

#print axioms selectedV769Tag
#print axioms selectedV769Start
#print axioms selectedV769Pref
#print axioms selectedV769Raw
#print axioms selectedV769Arrow
#print axioms selectedV769Some
#print axioms selectedV769Quiet
#print axioms selectedV769Pre
#print axioms selectedV769Post
#print axioms selectedV769Left
#print axioms selectedV769Right
#print axioms selectedV769Pair
#print axioms selectedV769None
#print axioms selectedV769Respects
#print axioms selectedV769Read
#print axioms selectedV769Mark
#print axioms selectedV769Parallel
#print axioms selectedV769Join
#print axioms selectedV769RootLeast
#print axioms selectedV769NoFork
#print axioms selectedV769PrefixJoin
#print axioms selectedV769PrefixDiv
#print axioms selectedV769PrefixUpper
#print axioms selectedV769PrefixLeast
#print axioms selectedV769PrefixFork
#print axioms selectedV769Residual
#print axioms selectedV769Simultaneous
#print axioms selectedV769Incidence
end
end KUOS.Architecture.QiC60SharedEdgeV769
