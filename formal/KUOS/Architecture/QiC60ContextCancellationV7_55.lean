import KUOS.Architecture.QiC60PrimitiveCancellationV7_54
import Mathlib.CategoryTheory.Types.Basic

/-! Initial contextual segments and cancellation of all native Five arrows.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV755
open KUOS.Architecture.QiC60SharedEdgeV754
open Opposite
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
set_option maxHeartbeats 96000000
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

section Segment
universe u
variable {C B : Type u} [Category.{u} C] [Category.{u} B]
/-- The initial segment and its residual are retained separately. -/
structure SelectedV755Frame (X T : B) where
  carrier : Type u
  put : (X ⟶ T) → carrier
  read : carrier → (X ⟶ T)
  recover : ∀ a, read (put a) = a

def selectedV755Frame (F : C ⥤ B) (X : C) (T : B) : SelectedV755Frame (F.obj X) T where
  carrier := Σ Y : C, (X ⟶ Y) × (F.obj Y ⟶ T)
  put a := ⟨X,𝟙 X,a⟩
  read s := F.map s.2.1 ≫ s.2.2
  recover a := by rw [F.map_id,Category.id_comp]

def selectedV755Pull (F : C ⥤ B) (T : B) {X Y : C} (a : X ⟶ Y)
    (s : (selectedV755Frame F Y T).carrier) : (selectedV755Frame F X T).carrier :=
  ⟨s.1,a ≫ s.2.1,s.2.2⟩

theorem selectedV755PullId (F : C ⥤ B) (T : B) (X : C) :
    selectedV755Pull F T (𝟙 X) = id := by
  funext s
  rcases s with ⟨Y,b,c⟩
  change (⟨Y,𝟙 X ≫ b,c⟩ : Σ Z : C, (X ⟶ Z) × (F.obj Z ⟶ T)) = ⟨Y,b,c⟩
  rw [Category.id_comp]

theorem selectedV755PullComp (F : C ⥤ B) (T : B) {X Y Z : C} (a : X ⟶ Y) (b : Y ⟶ Z) :
    selectedV755Pull F T (a ≫ b) = selectedV755Pull F T a ∘ selectedV755Pull F T b := by
  funext s
  rcases s with ⟨W,c,d⟩
  change (⟨W,(a ≫ b) ≫ c,d⟩ : Σ U : C, (X ⟶ U) × (F.obj U ⟶ T)) = ⟨W,a ≫ b ≫ c,d⟩
  rw [Category.assoc]

def selectedV755Both {X Y : C} {U V : B}
    (a : X ⟶ Y) (b : U ⟶ V) : (X,U) ⟶ (Y,V) := ⟨a,b⟩

theorem selectedV755BothComp {A : Type u} [Category.{u} A] (F : C × B ⥤ A) (T : A)
    {X Y Z : C} {U V W : B} (a : X ⟶ Y) (b : U ⟶ V) (c : Y ⟶ Z) (d : V ⟶ W) :
    selectedV755Pull F T (selectedV755Both a b) ∘ selectedV755Pull F T (selectedV755Both c d) =
      selectedV755Pull F T (selectedV755Both (a ≫ c) (b ≫ d)) :=
  (selectedV755PullComp F T (selectedV755Both a b) (selectedV755Both c d)).symm


theorem selectedV755PullRead (F : C ⥤ B) (T : B) {X Y : C} (a : X ⟶ Y)
    (s : (selectedV755Frame F Y T).carrier) :
    (selectedV755Frame F X T).read (selectedV755Pull F T a s) =
      F.map a ≫ (selectedV755Frame F Y T).read s := by
  change F.map (a ≫ s.2.1) ≫ s.2.2 = F.map a ≫ F.map s.2.1 ≫ s.2.2
  rw [F.map_comp,Category.assoc]

theorem selectedV755Inject (F : C ⥤ B) (T : B) {X Y : C} (a : X ⟶ Y) (ha : Epi a) :
    Function.Injective (selectedV755Pull F T a) := by
  rintro ⟨U,b,c⟩ ⟨V,d,e⟩ h
  change (⟨U,a ≫ b,c⟩ : Σ Z : C, (X ⟶ Z) × (F.obj Z ⟶ T)) = ⟨V,a ≫ d,e⟩ at h
  obtain ⟨p,q⟩ := Sigma.mk.inj h
  subst V
  have k : (a ≫ b,c) = (a ≫ d,e) := eq_of_heq q
  obtain ⟨l,r⟩ := _root_.Prod.mk.inj k
  have bd := (cancel_epi a).mp l
  subst d
  subst e
  rfl

theorem selectedV755Prod {X Y : C} {U V : B}
    (a : X ⟶ Y) (b : U ⟶ V) (ha : Epi a) (hb : Epi b) :
    Epi (selectedV755Both a b) := by
  constructor
  intro Z i j h
  change (a ≫ i.1,b ≫ i.2) = (a ≫ j.1,b ≫ j.2) at h
  obtain ⟨l,r⟩ := _root_.Prod.mk.inj h
  exact _root_.Prod.ext ((cancel_epi a).mp l) ((cancel_epi b).mp r)
end Segment

/-- The outer Four constructor selects the category of the initial segment. -/
def selectedV755At {r s : Rte} {f g : Tri r s} (a : Four f g) :
    (T : S f g) → SelectedV755Frame ((π₅ f g).obj ⟨a⟩) T :=
  match a with
  | .precompose k b => selectedV755Frame (selectedV675Pre k _ _) ((π₅ _ _).obj ⟨b⟩)
  | .postcompose b k => selectedV755Frame (selectedV675Post _ _ k) ((π₅ _ _).obj ⟨b⟩)
  | .trans b c => selectedV755Frame (selectedV676Bifunctor _ _ _)
      ((π₅ _ _).obj ⟨b⟩,(π₅ _ _).obj ⟨c⟩)
  | b => selectedV755Frame (𝟭 _) ((π₅ _ _).obj ⟨b⟩)

def selectedV755Act {r s : Rte} {f g : Tri r s} {a b : Four f g} (w : Five a b) :
    (T : S f g) → (selectedV755At b T).carrier → (selectedV755At a T).carrier :=
  match w with
  | .refl _ => fun _ => id
  | .trans u v => fun T => selectedV755Act u T ∘ selectedV755Act v T
  | .pre k u => fun T => selectedV755Pull (selectedV675Pre k _ _) T (step u)
  | .post u k => fun T => selectedV755Pull (selectedV675Post _ _ k) T (step u)
  | .vcomp u v => fun T => selectedV755Pull (selectedV676Bifunctor _ _ _) T
      (selectedV755Both (step u) (step v))
  | v => fun T z => (selectedV755At _ T).put (step v ≫ (selectedV755At _ T).read z)
termination_by structural w

theorem selectedV755Recover {r s : Rte} {f g : Tri r s} {a b : Four f g}
    (w : Five a b) (T : S f g) (z : (selectedV755At b T).carrier) :
    (selectedV755At a T).read (selectedV755Act w T z) = step w ≫ (selectedV755At b T).read z := by
  induction w
  case refl a =>
    rw [selectedV675Refl,Category.id_comp]
    rfl
  case trans u v iu iv =>
    rw [selectedV675Comp,Category.assoc]
    exact (iu T (selectedV755Act v T z)).trans
      (congrArg (fun l => step u ≫ l) (iv T z))
  case pre k f g a b u _ =>
    rw [← selectedV675PreStep]
    exact selectedV755PullRead (selectedV675Pre k f g) T (step u) z
  case post u k _ =>
    rw [← selectedV675PostStep]
    exact selectedV755PullRead (selectedV675Post _ _ k) T (step u) z
  case vcomp f g h a a' b b' u v _ _ =>
    rw [← selectedV676BifunctorStep]
    exact selectedV755PullRead (selectedV676Bifunctor f g h) T
      (selectedV755Both (step u) (step v)) z
  all_goals exact (selectedV755At _ T).recover _

def selectedV755Pref {r s : Rte} (f g : Tri r s) (T : S f g) :
    Obj f g ⥤q (Type (max (max uD uE) (max vD vE)))ᵒᵖ where
  obj X := op (selectedV755At X.val T).carrier
  map w := (TypeCat.ofHom (selectedV755Act w T)).op

def selectedV755Raw {r s : Rte} (f g : Tri r s) (T : S f g) :
    Kuu.Raw (Obj f g) ⥤ (Type (max (max uD uE) (max vD vE)))ᵒᵖ :=
  Paths.lift (selectedV755Pref f g T)

def selectedV755Eval {r s : Rte} (f g : Tri r s) (T : S f g)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV755At Y.val T).carrier → (selectedV755At X.val T).carrier :=
  fun z => ((selectedV755Raw f g T).map l).unop z

theorem selectedV755Arrow {r s : Rte} {f g : Tri r s} (T : S f g)
    {a b : Four f g} (w : Five a b) :
    selectedV755Eval f g T (arr w) = selectedV755Act w T := by
  unfold selectedV755Eval
  have e : (selectedV755Raw f g T).map (arr w) = (selectedV755Pref f g T).map w :=
    Paths.lift_toPath (selectedV755Pref f g T) w
  rw [e]
  rfl

theorem selectedV755Id {r s : Rte} (f g : Tri r s) (T : S f g) (X : Obj f g) :
    selectedV755Eval f g T (Quiver.Path.nil : Quiver.Path X X) = id := by
  let U : Kuu.Raw (Obj f g) := X
  change (fun z => ((selectedV755Raw f g T).map (𝟙 U)).unop z) = _
  rw [CategoryTheory.Functor.map_id]
  rfl

theorem selectedV755Pair {r s : Rte} (f g : Tri r s) (T : S f g)
    {X Y Z : Obj f g} (l : Quiver.Path X Y) (m : Quiver.Path Y Z) :
    selectedV755Eval f g T (l.comp m) = selectedV755Eval f g T l ∘ selectedV755Eval f g T m := by
  unfold selectedV755Eval
  change (fun z => ((selectedV755Raw f g T).map (l ≫ m)).unop z) = _
  rw [Functor.map_comp]
  rfl

theorem selectedV755Pre {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    (T : S (.trans k f) (.trans k g)) {X Y : Obj f g} (l : Quiver.Path X Y) :
    selectedV755Eval (.trans k f) (.trans k g) T ((selectedV675PreRaw k f g).map l) = selectedV755Pull (selectedV675Pre k f g) T ((π₅ f g).map l) := by
  have single {u v : Four f g} (w : Five u v) :
      selectedV755Eval (.trans k f) (.trans k g) T ((selectedV675PreRaw k f g).map (arr w)) = selectedV755Pull (selectedV675Pre k f g) T ((π₅ f g).map (arr w)) := by
    rw [show (selectedV675PreRaw k f g).map (arr w) = arr (.pre k w) from
      Paths.lift_toPath (selectedV675PrePref k f g) w]
    rw [selectedV755Arrow]
    rfl
  refine Paths.induction (fun {_ _} m => selectedV755Eval (.trans k f) (.trans k g) T ((selectedV675PreRaw k f g).map m) = selectedV755Pull (selectedV675Pre k f g) T ((π₅ f g).map m)) ?_ ?_ l
  · intro U
    rw [(selectedV675PreRaw k f g).map_id,(π₅ f g).map_id]
    exact (selectedV755Id _ _ T _).trans (selectedV755PullId (selectedV675Pre k f g) T _).symm
  · intro U V W m v ih
    change selectedV755Eval (.trans k f) (.trans k g) T ((selectedV675PreRaw k f g).map (m ≫ arr v)) = selectedV755Pull (selectedV675Pre k f g) T ((π₅ f g).map (m ≫ arr v))
    rw [(selectedV675PreRaw k f g).map_comp,(π₅ f g).map_comp]
    refine (selectedV755Pair _ _ T ((selectedV675PreRaw k f g).map m) ((selectedV675PreRaw k f g).map (arr v))).trans ?_
    rw [ih,single,selectedV755PullComp]

theorem selectedV755Post {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    (T : S (.trans f k) (.trans g k)) {X Y : Obj f g} (l : Quiver.Path X Y) :
    selectedV755Eval (.trans f k) (.trans g k) T ((selectedV675PostRaw f g k).map l) = selectedV755Pull (selectedV675Post f g k) T ((π₅ f g).map l) := by
  have single {u v : Four f g} (w : Five u v) :
      selectedV755Eval (.trans f k) (.trans g k) T ((selectedV675PostRaw f g k).map (arr w)) = selectedV755Pull (selectedV675Post f g k) T ((π₅ f g).map (arr w)) := by
    rw [show (selectedV675PostRaw f g k).map (arr w) = arr (.post w k) from
      Paths.lift_toPath (selectedV675PostPref f g k) w]
    rw [selectedV755Arrow]
    rfl
  refine Paths.induction (fun {_ _} m => selectedV755Eval (.trans f k) (.trans g k) T ((selectedV675PostRaw f g k).map m) = selectedV755Pull (selectedV675Post f g k) T ((π₅ f g).map m)) ?_ ?_ l
  · intro U
    rw [(selectedV675PostRaw f g k).map_id,(π₅ f g).map_id]
    exact (selectedV755Id _ _ T _).trans (selectedV755PullId (selectedV675Post f g k) T _).symm
  · intro U V W m v ih
    change selectedV755Eval (.trans f k) (.trans g k) T ((selectedV675PostRaw f g k).map (m ≫ arr v)) = selectedV755Pull (selectedV675Post f g k) T ((π₅ f g).map (m ≫ arr v))
    rw [(selectedV675PostRaw f g k).map_comp,(π₅ f g).map_comp]
    refine (selectedV755Pair _ _ T ((selectedV675PostRaw f g k).map m) ((selectedV675PostRaw f g k).map (arr v))).trans ?_
    rw [ih,single,selectedV755PullComp]

theorem selectedV755Left {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h)
    (T : S f h) {X Y : Obj f g} (l : Quiver.Path X Y) :
    selectedV755Eval f h T ((selectedV675LeftRaw f g beta₀).map l) = selectedV755Pull (selectedV676Bifunctor f g h) T (selectedV755Both ((π₅ f g).map l) (𝟙 ((π₅ g h).obj ⟨beta₀⟩))) := by
  have single {u v : Four f g} (w : Five u v) :
      selectedV755Eval f h T ((selectedV675LeftRaw f g beta₀).map (arr w)) = selectedV755Pull (selectedV676Bifunctor f g h) T (selectedV755Both ((π₅ f g).map (arr w)) (𝟙 ((π₅ g h).obj ⟨beta₀⟩))) := by
    rw [show (selectedV675LeftRaw f g beta₀).map (arr w) = arr (.vcomp w (.refl beta₀)) from
      Paths.lift_toPath (selectedV675LeftPref f g beta₀) w]
    rw [selectedV755Arrow,selectedV755Act,selectedV675Refl]
    rfl
  refine Paths.induction (fun {_ _} m => selectedV755Eval f h T ((selectedV675LeftRaw f g beta₀).map m) = selectedV755Pull (selectedV676Bifunctor f g h) T (selectedV755Both ((π₅ f g).map m) (𝟙 ((π₅ g h).obj ⟨beta₀⟩)))) ?_ ?_ l
  · intro U
    rw [(selectedV675LeftRaw f g beta₀).map_id,(π₅ f g).map_id]
    exact (selectedV755Id _ _ T _).trans (selectedV755PullId (selectedV676Bifunctor f g h) T _).symm
  · intro U V W m v ih
    change selectedV755Eval f h T ((selectedV675LeftRaw f g beta₀).map (m ≫ arr v)) = selectedV755Pull (selectedV676Bifunctor f g h) T (selectedV755Both ((π₅ f g).map (m ≫ arr v)) (𝟙 ((π₅ g h).obj ⟨beta₀⟩)))
    rw [(selectedV675LeftRaw f g beta₀).map_comp,(π₅ f g).map_comp]
    refine (selectedV755Pair _ _ T ((selectedV675LeftRaw f g beta₀).map m) ((selectedV675LeftRaw f g beta₀).map (arr v))).trans ?_
    rw [ih,single,selectedV755BothComp,Category.id_comp]

theorem selectedV755Right {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s)
    (T : S f h) {X Y : Obj g h} (l : Quiver.Path X Y) :
    selectedV755Eval f h T ((selectedV675RightRaw alpha₀ h).map l) = selectedV755Pull (selectedV676Bifunctor f g h) T (selectedV755Both (𝟙 ((π₅ f g).obj ⟨alpha₀⟩)) ((π₅ g h).map l)) := by
  have single {u v : Four g h} (w : Five u v) :
      selectedV755Eval f h T ((selectedV675RightRaw alpha₀ h).map (arr w)) = selectedV755Pull (selectedV676Bifunctor f g h) T (selectedV755Both (𝟙 ((π₅ f g).obj ⟨alpha₀⟩)) ((π₅ g h).map (arr w))) := by
    rw [show (selectedV675RightRaw alpha₀ h).map (arr w) = arr (.vcomp (.refl alpha₀) w) from
      Paths.lift_toPath (selectedV675RightPref alpha₀ h) w]
    rw [selectedV755Arrow,selectedV755Act,selectedV675Refl]
    rfl
  refine Paths.induction (fun {_ _} m => selectedV755Eval f h T ((selectedV675RightRaw alpha₀ h).map m) = selectedV755Pull (selectedV676Bifunctor f g h) T (selectedV755Both (𝟙 ((π₅ f g).obj ⟨alpha₀⟩)) ((π₅ g h).map m))) ?_ ?_ l
  · intro U
    rw [(selectedV675RightRaw alpha₀ h).map_id,(π₅ g h).map_id]
    exact (selectedV755Id _ _ T _).trans (selectedV755PullId (selectedV676Bifunctor f g h) T _).symm
  · intro U V W m v ih
    change selectedV755Eval f h T ((selectedV675RightRaw alpha₀ h).map (m ≫ arr v)) = selectedV755Pull (selectedV676Bifunctor f g h) T (selectedV755Both (𝟙 ((π₅ f g).obj ⟨alpha₀⟩)) ((π₅ g h).map (m ≫ arr v)))
    rw [(selectedV675RightRaw alpha₀ h).map_comp,(π₅ g h).map_comp]
    refine (selectedV755Pair _ _ T ((selectedV675RightRaw alpha₀ h).map m) ((selectedV675RightRaw alpha₀ h).map (arr v))).trans ?_
    rw [ih,single,selectedV755BothComp,Category.id_comp]

theorem selectedV755RespectEval {r s : Rte} (f g : Tri r s) (T : S f g)
    {X Y : Obj f g} {l m : Quiver.Path X Y} (h : SelectedV675Rel f g l m) :
    selectedV755Eval f g T l = selectedV755Eval f g T m := by
  cases h with
  | sequential e =>
    cases e with
    | ident a => rw [selectedV755Arrow,selectedV755Id]; rfl
    | compose u v => rw [selectedV755Arrow,selectedV755Pair,selectedV755Arrow,selectedV755Arrow]; rfl
  | @preContext r s t k f g X Y l m e =>
    have eq : (π₅ f g).map l = (π₅ f g).map m := Kuu.declared_replacement (selectedV675Relations f g) e
    rw [selectedV755Pre,selectedV755Pre,eq]
  | @postContext r s t f g k X Y l m e =>
    have eq : (π₅ f g).map l = (π₅ f g).map m := Kuu.declared_replacement (selectedV675Relations f g) e
    rw [selectedV755Post,selectedV755Post,eq]
  | @leftContext r s f g h beta₀ X Y l m e =>
    have eq : (π₅ f g).map l = (π₅ f g).map m := Kuu.declared_replacement (selectedV675Relations f g) e
    rw [selectedV755Left,selectedV755Left,eq]
  | @rightContext _ _ _ mid _ alpha₀ X Y l m e =>
    have eq : (π₅ mid g).map l = (π₅ mid g).map m := Kuu.declared_replacement (selectedV675Relations mid g) e
    rw [selectedV755Right,selectedV755Right,eq]
  | preId _ _ | postId _ _ | leftId _ _ | rightId _ _ =>
    simp only [selectedV755Arrow,selectedV755Act,selectedV675Refl]
    exact selectedV755PullId _ _ _
  | preComp _ _ _ | postComp _ _ _ =>
    simp only [selectedV755Pair,selectedV755Arrow,selectedV755Act,selectedV675Comp,selectedV755PullComp]
  | leftComp _ _ _ | rightComp _ _ _ =>
    simp only [selectedV755Pair,selectedV755Arrow,selectedV755Act,selectedV675Comp,selectedV675Refl]
    rw [selectedV755BothComp,Category.id_comp]
  | splitLR _ _ | splitRL _ _ =>
    simp only [selectedV755Pair,selectedV755Arrow,selectedV755Act,selectedV675Refl]
    rw [selectedV755BothComp,Category.id_comp,Category.comp_id]

theorem selectedV755Respects {r s : Rte} (f g : Tri r s) (T : S f g) :
    Kuu.Respects (selectedV675Relations f g) (selectedV755Raw f g T) := by
  intro X Y l m h
  apply Quiver.Hom.unop_inj
  apply ConcreteCategory.hom_ext
  intro z
  exact congrFun (selectedV755RespectEval f g T h) z

theorem selectedV755Read {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (u v : Five alpha beta) (e : step u = step v) (T : S f g) :
    selectedV755Act u T = selectedV755Act v T := by
  let F := Kuu.descend (selectedV675Relations f g) (selectedV755Raw f g T)
    (selectedV755Respects f g T)
  have h : (selectedV755Raw f g T).map (arr u) = (selectedV755Raw f g T).map (arr v) :=
    congrArg (fun k => F.map k) e
  rw [← selectedV755Arrow,← selectedV755Arrow]
  unfold selectedV755Eval
  rw [h]

theorem selectedV755Criterion {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) (inj : ∀ T, Function.Injective (selectedV755Act w T)) : Epi (step w) := by
  apply (selectedV750Epi w).mpr
  rintro ⟨gamma,u,v,_,_,e,n⟩
  let T := (π₅ f g).obj ⟨gamma⟩
  let z := (selectedV755At gamma T).put (𝟙 T)
  have k := selectedV755Read (.trans w u) (.trans w v) ((selectedV675Exact _ _).mpr e) T
  have l : selectedV755Act u T z = selectedV755Act v T z := inj T (congrFun k z)
  have d := (selectedV755Recover u T z).symm.trans
    ((congrArg (selectedV755At beta T).read l).trans (selectedV755Recover v T z))
  unfold z at d
  rw [SelectedV755Frame.recover,Category.comp_id,Category.comp_id] at d
  exact n ((selectedV675Exact u v).mp d)

theorem selectedV755Form {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) (h : SelectedV754Form w) : Epi (step w) := by
  induction h with
  | root w h => exact selectedV754Epi w h
  | pre k w _ ih =>
    apply selectedV755Criterion
    intro T
    exact selectedV755Inject (selectedV675Pre k _ _) T (step w) ih
  | post k w _ ih =>
    apply selectedV755Criterion
    intro T
    exact selectedV755Inject (selectedV675Post _ _ k) T (step w) ih
  | left b w _ ih =>
    apply selectedV755Criterion
    intro T
    exact selectedV755Inject (selectedV676Bifunctor _ _ _) T _
      (selectedV755Prod (step w) (step (.refl b)) ih (by rw [selectedV675Refl]; infer_instance))
  | right a w _ ih =>
    apply selectedV755Criterion
    intro T
    exact selectedV755Inject (selectedV676Bifunctor _ _ _) T _
      (selectedV755Prod (step (.refl a)) (step w) (by rw [selectedV675Refl]; infer_instance) ih)

theorem selectedV755AllEpi {r s : Rte} (f g : Tri r s) :
    ∀ (X Y : S f g) (a : X ⟶ Y), Epi a := by
  apply (selectedV754Residual f g).mpr
  intro alpha beta w h _
  exact (selectedV750Epi w).mp (selectedV755Form w h)

theorem selectedV755NoKernel {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) : ¬ selectedV750Kernel w :=
  (selectedV750Epi w).mp (selectedV755AllEpi f g _ _ (step w))

theorem selectedV755Cancel {r s : Rte} {f g : Tri r s} {X Y Z : S f g}
    (a : X ⟶ Y) (u v : Y ⟶ Z) : a ≫ u = a ≫ v ↔ u = v := by
  haveI := selectedV755AllEpi f g X Y a
  exact cancel_epi a

#print axioms SelectedV755Frame
#print axioms selectedV755Frame
#print axioms selectedV755Pull
#print axioms selectedV755PullId
#print axioms selectedV755PullComp
#print axioms selectedV755Both
#print axioms selectedV755BothComp
#print axioms selectedV755PullRead
#print axioms selectedV755Inject
#print axioms selectedV755Prod
#print axioms selectedV755At
#print axioms selectedV755Act
#print axioms selectedV755Recover
#print axioms selectedV755Pref
#print axioms selectedV755Raw
#print axioms selectedV755Eval
#print axioms selectedV755Arrow
#print axioms selectedV755Id
#print axioms selectedV755Pair
#print axioms selectedV755Pre
#print axioms selectedV755Post
#print axioms selectedV755Left
#print axioms selectedV755Right
#print axioms selectedV755RespectEval
#print axioms selectedV755Respects
#print axioms selectedV755Read
#print axioms selectedV755Criterion
#print axioms selectedV755Form
#print axioms selectedV755AllEpi
#print axioms selectedV755NoKernel
#print axioms selectedV755Cancel
end
end KUOS.Architecture.QiC60SharedEdgeV755
