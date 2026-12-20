import KUOS.Architecture.QiC60UnitCancellationV7_53
import Mathlib.CategoryTheory.Types.Basic

/-! Primitive cancellation and contextual forms of weight-one Five arrows.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV753
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV750
open KUOS.Architecture.QiC60SharedEdgeV748
open KUOS.Architecture.QiC60SharedEdgeV679
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV677
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 64000000
noncomputable section
universe uD vD uE vE

variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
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
local notation "Obj" => SelectedV674Obj
local notation "arr" => selectedV674Arrow
local notation "π₅" => selectedV675Project

/-- The 22 primitive constructor families. In particular symm and reverse
retain their whole argument. Neither is an inverse law for the projection. -/
def selectedV754Root {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) : Prop :=
  match w with
  | .refl _ | .trans _ _ | .vcomp _ _ | .pre _ _ | .post _ _ => False
  | _ => True

open scoped Classical
/-- Start recording at the first unwhiskered primitive. In a composite,
continue recording in the original v6.75 category once the marker is set. -/
def selectedV754Start {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) : (T : S f g) → Option (T ⟶ (π₅ f g).obj ⟨beta⟩) :=
  match w with
  | .refl _ | .vcomp _ _ | .pre _ _ | .post _ _ => fun _ => none
  | .trans u v => fun T =>
    match selectedV754Start u T with
    | none => selectedV754Start v T
    | some a => some (a ≫ step v)
  | _ => fun T => if h : T = (π₅ f g).obj ⟨beta⟩ then some (eqToHom h) else none
termination_by structural w

def selectedV754Pref {r s : Rte} (f g : Tri r s) (T : S f g) :
    Obj f g ⥤q Type (max (max uD uE) (max vD vE)) where
  obj X := Option (T ⟶ (π₅ f g).obj X)
  map w := TypeCat.ofHom fun z =>
    match z with
    | none => selectedV754Start w T
    | some a => some (a ≫ step w)

def selectedV754Raw {r s : Rte} (f g : Tri r s) (T : S f g) :
    Kuu.Raw (Obj f g) ⥤ Type (max (max uD uE) (max vD vE)) :=
  Paths.lift (selectedV754Pref f g T)

theorem selectedV754Arrow {r s : Rte} {f g : Tri r s} (T : S f g)
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV754Raw f g T).map (arr w) none = selectedV754Start w T := by
  have e : (selectedV754Raw f g T).map (arr w) = (selectedV754Pref f g T).map w :=
    Paths.lift_toPath (selectedV754Pref f g T) w
  rw [e]
  rfl

theorem selectedV754Some {r s : Rte} (f g : Tri r s) (T : S f g)
    {X Y : Obj f g} (l : Quiver.Path X Y) (a : T ⟶ (π₅ f g).obj X) :
    (selectedV754Raw f g T).map l (some a) = some (a ≫ (π₅ f g).map l) := by
  revert a
  refine Paths.induction (fun {U _} m => ∀ a : T ⟶ (π₅ f g).obj U,
    (selectedV754Raw f g T).map m (some a) = some (a ≫ (π₅ f g).map m)) ?_ ?_ l
  · intro U a
    rw [CategoryTheory.Functor.map_id,CategoryTheory.Functor.map_id,Category.comp_id]
    rfl
  · intro U V W m v ih a
    change (selectedV754Raw f g T).map (m ≫ arr v) (some a) =
      some (a ≫ (π₅ f g).map (m ≫ arr v))
    rw [Functor.map_comp,types_comp_apply,ih,Functor.map_comp,← Category.assoc]
    have e : (selectedV754Raw f g T).map (arr v) = (selectedV754Pref f g T).map v :=
      Paths.lift_toPath (selectedV754Pref f g T) v
    rw [e]
    rfl

theorem selectedV754Quiet {r s t u : Rte} (f g : Tri r s) (k l : Tri t u)
    (T : S k l) (F : Kuu.Raw (Obj f g) ⥤ Kuu.Raw (Obj k l))
    (he : ∀ {alpha beta : Four f g} (w : Five alpha beta),
      (selectedV754Raw k l T).map (F.map (arr w)) none = none)
    {X Y : Obj f g} (m : Quiver.Path X Y) :
    (selectedV754Raw k l T).map (F.map m) none = none := by
  refine Paths.induction (fun {_ _} p =>
    (selectedV754Raw k l T).map (F.map p) none = none) ?_ ?_ m
  · intro U
    rw [F.map_id,CategoryTheory.Functor.map_id]
    rfl
  · intro U V W p v ih
    change (selectedV754Raw k l T).map (F.map (p ≫ arr v)) none = none
    rw [F.map_comp,Functor.map_comp,types_comp_apply,ih]
    exact he v
theorem selectedV754Pre {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    (T : S (.trans k f) (.trans k g)) {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV754Raw (.trans k f) (.trans k g) T).map ((selectedV675PreRaw k f g).map l) none = none := by
  apply selectedV754Quiet f g
  intro alpha beta w
  rw [show (selectedV675PreRaw k f g).map (arr w) = arr (.pre k w) from
    Paths.lift_toPath (selectedV675PrePref k f g) w]
  exact selectedV754Arrow T (.pre k w)

theorem selectedV754Post {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    (T : S (.trans f k) (.trans g k)) {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV754Raw (.trans f k) (.trans g k) T).map ((selectedV675PostRaw f g k).map l) none = none := by
  apply selectedV754Quiet f g
  intro alpha beta w
  rw [show (selectedV675PostRaw f g k).map (arr w) = arr (.post w k) from
    Paths.lift_toPath (selectedV675PostPref f g k) w]
  exact selectedV754Arrow T (.post w k)

theorem selectedV754Left {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h)
    (T : S f h) {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV754Raw f h T).map ((selectedV675LeftRaw f g beta₀).map l) none = none := by
  apply selectedV754Quiet f g
  intro alpha beta w
  rw [show (selectedV675LeftRaw f g beta₀).map (arr w) = arr (.vcomp w (.refl beta₀)) from
    Paths.lift_toPath (selectedV675LeftPref f g beta₀) w]
  exact selectedV754Arrow T (.vcomp w (.refl beta₀))

theorem selectedV754Right {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s)
    (T : S f h) {X Y : Obj g h} (l : Quiver.Path X Y) :
    (selectedV754Raw f h T).map ((selectedV675RightRaw alpha₀ h).map l) none = none := by
  apply selectedV754Quiet g h
  intro alpha beta w
  rw [show (selectedV675RightRaw alpha₀ h).map (arr w) = arr (.vcomp (.refl alpha₀) w) from
    Paths.lift_toPath (selectedV675RightPref alpha₀ h) w]
  exact selectedV754Arrow T (.vcomp (.refl alpha₀) w)

theorem selectedV754Pair {r s : Rte} {f g : Tri r s} (T : S f g)
    {alpha beta gamma : Four f g} (u : Five alpha beta) (v : Five beta gamma) :
    (selectedV754Raw f g T).map ((arr u).comp (arr v)) none =
    (selectedV754Raw f g T).map (arr v) (selectedV754Start u T) := by
  change (selectedV754Raw f g T).map (arr u ≫ arr v) none = _
  rw [Functor.map_comp,types_comp_apply,selectedV754Arrow]

theorem selectedV754None {r s : Rte} (f g : Tri r s) (T : S f g)
    {X Y : Obj f g} {l m : Quiver.Path X Y} (h : SelectedV675Rel f g l m) :
    (selectedV754Raw f g T).map l none = (selectedV754Raw f g T).map m none := by
  cases h with
  | sequential e =>
    cases e with
    | ident a =>
      rw [selectedV754Arrow]
      change none = (selectedV754Raw f g T).map (𝟙 _) none
      rw [CategoryTheory.Functor.map_id]
      rfl
    | compose u v =>
      rw [selectedV754Arrow,selectedV754Pair,selectedV754Start]
      dsimp only
      cases selectedV754Start u T with
      | none => exact (selectedV754Arrow T v).symm
      | some a => exact (selectedV754Some _ _ T (arr v) a).symm
  | preContext _ _ => rw [selectedV754Pre,selectedV754Pre]
  | postContext _ _ => rw [selectedV754Post,selectedV754Post]
  | leftContext _ _ => rw [selectedV754Left,selectedV754Left]
  | rightContext _ _ => rw [selectedV754Right,selectedV754Right]
  | preId _ _ | postId _ _ | leftId _ _ | rightId _ _ =>
    rw [selectedV754Arrow,selectedV754Arrow]
    rfl
  | preComp _ _ _ | postComp _ _ _ | leftComp _ _ _ | rightComp _ _ _ | splitLR _ _ | splitRL _ _ =>
    simp only [selectedV754Pair,selectedV754Arrow,selectedV754Start]

theorem selectedV754Respects {r s : Rte} (f g : Tri r s) (T : S f g) :
    Kuu.Respects (selectedV675Relations f g) (selectedV754Raw f g T) := by
  intro X Y l m h
  apply ConcreteCategory.hom_ext
  intro z
  change Option (T ⟶ (π₅ f g).obj X) at z
  cases z with
  | none => exact selectedV754None f g T h
  | some a =>
    exact (selectedV754Some f g T l a).trans
      ((congrArg (fun k => some (a ≫ k))
        (Kuu.declared_replacement (selectedV675Relations f g) h)).trans
          (selectedV754Some f g T m a).symm)

theorem selectedV754Read {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (u v : Five alpha beta) (e : step u = step v) (T : S f g) :
    selectedV754Start u T = selectedV754Start v T := by
  let F := Kuu.descend (selectedV675Relations f g) (selectedV754Raw f g T)
    (selectedV754Respects f g T)
  have h : (selectedV754Raw f g T).map (arr u) = (selectedV754Raw f g T).map (arr v) :=
    congrArg (fun k => F.map k) e
  rw [← selectedV754Arrow,← selectedV754Arrow,h]

theorem selectedV754Mark {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) (h : selectedV754Root w) :
    selectedV754Start w ((π₅ f g).obj ⟨beta⟩) = some (𝟙 _) := by
  cases w <;> simp only [selectedV754Root] at h <;>
    first | exact h.elim | simp [selectedV754Start]

theorem selectedV754Cancel {r s : Rte} {f g : Tri r s} {alpha beta gamma : Four f g}
    (w : Five alpha beta) (h : selectedV754Root w) (u v : Five beta gamma)
    (e : step w ≫ step u = step w ≫ step v) : step u = step v := by
  have k := selectedV754Read (.trans w u) (.trans w v)
    ((selectedV675Comp w u).trans (e.trans (selectedV675Comp w v).symm))
    ((π₅ f g).obj ⟨beta⟩)
  simpa only [selectedV754Start,selectedV754Mark w h,Category.id_comp,Option.some.injEq] using k

theorem selectedV754Epi {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) (h : selectedV754Root w) : Epi (step w) := by
  apply (selectedV750Epi w).mpr
  rintro ⟨gamma,u,v,_,_,e,n⟩
  have k := (selectedV675Exact (.trans w u) (.trans w v)).mpr e
  rw [selectedV675Comp,selectedV675Comp] at k
  exact n ((selectedV675Exact u v).mp (selectedV754Cancel w h u v k))

/-- A primitive inside a finite sequence of the four existing contexts. -/
inductive SelectedV754Form : {r s : Rte} → {f g : Tri r s} →
    {alpha beta : Four f g} → Five alpha beta → Prop where
  | root {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
      (w : Five alpha beta) (h : selectedV754Root w) : SelectedV754Form w
  | pre {r s t : Rte} (k : Tri r s) {f g : Tri s t} {alpha beta : Four f g}
      (w : Five alpha beta) (h : SelectedV754Form w) : SelectedV754Form (.pre k w)
  | post {r s t : Rte} {f g : Tri r s} (k : Tri s t) {alpha beta : Four f g}
      (w : Five alpha beta) (h : SelectedV754Form w) : SelectedV754Form (.post w k)
  | left {r s : Rte} {f g h : Tri r s} {alpha beta : Four f g} (b : Four g h)
      (w : Five alpha beta) (hw : SelectedV754Form w) : SelectedV754Form (.vcomp w (.refl b))
  | right {r s : Rte} {f g h : Tri r s} (a : Four f g) {alpha beta : Four g h}
      (w : Five alpha beta) (hw : SelectedV754Form w) : SelectedV754Form (.vcomp (.refl a) w)

theorem selectedV754Weight {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) (h : SelectedV754Form w) : selectedV676Weight w = 1 := by
  induction h with
  | root w h => cases w <;> first | rfl | exact False.elim h
  | pre _ _ _ ih | post _ _ _ ih => exact ih
  | left _ _ _ ih | right _ _ _ ih => simp only [selectedV676Weight,ih,Nat.zero_add,Nat.add_zero]

theorem selectedV754Normal {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) (wt : selectedV676Weight w = 1) :
    ∃ v : Five alpha beta, SelectedV754Form v ∧ step v = step w := by
  induction w
  case refl a => exact False.elim (Nat.zero_ne_one wt)
  case trans u v iu iv =>
    have h : selectedV676Weight u + selectedV676Weight v = 1 := wt
    by_cases z : selectedV676Weight u = 0
    · obtain ⟨e,k⟩ := selectedV678ZeroWeightStep u z
      cases e
      change step u = 𝟙 _ at k
      rw [selectedV675Comp,k,Category.id_comp]
      exact iv (by omega)
    · have t : selectedV676Weight v = 0 := by omega
      obtain ⟨e,k⟩ := selectedV678ZeroWeightStep v t
      cases e
      change step v = 𝟙 _ at k
      rw [selectedV675Comp,k,Category.comp_id]
      exact iu (by omega)
  case vcomp f₁ f₂ f₃ a a' b b' u v iu iv =>
    have h : selectedV676Weight u + selectedV676Weight v = 1 := wt
    by_cases z : selectedV676Weight u = 0
    · obtain ⟨e,k⟩ := selectedV678ZeroWeightStep u z
      cases e
      change step u = 𝟙 _ at k
      obtain ⟨t,ht,et⟩ := iv (by omega)
      refine ⟨_,.right a t ht,?_⟩
      rw [selectedV675SplitLR u v,← selectedV675LeftStep,← selectedV675RightStep,
        ← selectedV675RightStep,k,CategoryTheory.Functor.map_id,et]
      exact (Category.id_comp ((selectedV675Right a f₃).map (step v))).symm
    · have t : selectedV676Weight v = 0 := by omega
      obtain ⟨e,k⟩ := selectedV678ZeroWeightStep v t
      cases e
      change step v = 𝟙 _ at k
      obtain ⟨m,hm,em⟩ := iu (by omega)
      refine ⟨_,.left b m hm,?_⟩
      rw [selectedV675SplitLR u v,← selectedV675RightStep,← selectedV675LeftStep,
        ← selectedV675LeftStep,k,CategoryTheory.Functor.map_id,em]
      exact (Category.comp_id ((selectedV675Left f₁ f₂ b).map (step u))).symm
  case pre k kf kg a b u hu =>
    obtain ⟨t,ht,e⟩ := hu wt
    exact ⟨_,.pre k t ht,by rw [← selectedV675PreStep,← selectedV675PreStep,e]⟩
  case post u k hu =>
    obtain ⟨t,ht,e⟩ := hu wt
    exact ⟨_,.post k t ht,by rw [← selectedV675PostStep,← selectedV675PostStep,e]⟩
  all_goals
    refine ⟨_,?_,rfl⟩
    exact .root _ trivial

theorem selectedV754Classify {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) :
    selectedV676Weight w = 1 ↔
      ∃ v : Five alpha beta, SelectedV754Form v ∧ step v = step w := by
  refine ⟨selectedV754Normal w,?_⟩
  rintro ⟨v,h,e⟩
  exact (selectedV676WeightSound v w e).symm.trans (selectedV754Weight v h)

theorem selectedV754Residual {r s : Rte} (f g : Tri r s) :
    (∀ (X Y : S f g) (a : X ⟶ Y), Epi a) ↔
    ∀ (alpha beta : Four f g) (w : Five alpha beta),
      SelectedV754Form w → ¬ selectedV754Root w → ¬ selectedV750Kernel w := by
  constructor
  · intro all alpha beta w _ _
    exact (selectedV750Epi w).mp (all _ _ _)
  · intro test
    apply (selectedV753AllEpi f g).mpr
    intro alpha beta w wt
    obtain ⟨v,h,e⟩ := selectedV754Normal w wt
    apply (selectedV750Epi w).mp
    rw [← e]
    by_cases root : selectedV754Root v
    · exact selectedV754Epi v root
    · exact (selectedV750Epi v).mpr (test alpha beta v h root)
#print axioms selectedV754Root
#print axioms selectedV754Start
#print axioms selectedV754Pref
#print axioms selectedV754Raw
#print axioms selectedV754Arrow
#print axioms selectedV754Some
#print axioms selectedV754Quiet
#print axioms selectedV754Pre
#print axioms selectedV754Post
#print axioms selectedV754Left
#print axioms selectedV754Right
#print axioms selectedV754Pair
#print axioms selectedV754None
#print axioms selectedV754Respects
#print axioms selectedV754Read
#print axioms selectedV754Mark
#print axioms selectedV754Cancel
#print axioms selectedV754Epi
#print axioms SelectedV754Form
#print axioms selectedV754Weight
#print axioms selectedV754Normal
#print axioms selectedV754Classify
#print axioms selectedV754Residual
end
end KUOS.Architecture.QiC60SharedEdgeV754
