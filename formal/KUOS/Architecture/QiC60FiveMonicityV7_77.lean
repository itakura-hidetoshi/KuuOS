import KUOS.Architecture.QiC60ResidualDetectionV7_76

/-! Terminal contextual segments and right cancellation for native Five arrows.
The last primitive retains the arrow entering it. No new quotient is used.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV777
open KUOS.Architecture.QiC60SharedEdgeV755
open KUOS.Architecture.QiC60SharedEdgeV754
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
set_option maxRecDepth 32768
set_option maxHeartbeats 96000000
noncomputable section
universe uD vD uE vE

section Native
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

structure SelectedV777Frame (X T : B) where
  carrier : Type u
  put : (T ⟶ X) → (Σ Y : B, T ⟶ Y) → carrier
  read : carrier → (T ⟶ X)
  mark : carrier → (Σ Y : B, T ⟶ Y)
  recover : ∀ a b, read (put a b) = a
  marked : ∀ a b, mark (put a b) = b

def selectedV777Frame (F : C ⥤ B) (X : C) (T : B) : SelectedV777Frame (F.obj X) T where
  carrier := Σ Y : C, (Y ⟶ X) × (T ⟶ F.obj Y) × (Σ Z : B, T ⟶ Z)
  put a b := ⟨X,𝟙 X,a,b⟩
  read s := s.2.2.1 ≫ F.map s.2.1
  mark s := s.2.2.2
  recover a b := by rw [F.map_id,Category.comp_id]
  marked _ _ := rfl

def selectedV777Push (F : C ⥤ B) (T : B) {X Y : C} (a : X ⟶ Y)
    (s : (selectedV777Frame F X T).carrier) : (selectedV777Frame F Y T).carrier :=
  ⟨s.1,s.2.1 ≫ a,s.2.2⟩

theorem selectedV777PushId (F : C ⥤ B) (T : B) (X : C) :
    selectedV777Push F T (𝟙 X) = id := by
  funext s
  rcases s with ⟨Y,b,c⟩
  change (⟨Y,b ≫ 𝟙 X,c⟩ : Σ Z : C, (Z ⟶ X) × (T ⟶ F.obj Z) × (Σ W : B, T ⟶ W)) = ⟨Y,b,c⟩
  rw [Category.comp_id]

theorem selectedV777PushComp (F : C ⥤ B) (T : B) {X Y Z : C} (a : X ⟶ Y) (b : Y ⟶ Z) :
    selectedV777Push F T (a ≫ b) = selectedV777Push F T b ∘ selectedV777Push F T a := by
  funext s
  rcases s with ⟨W,c,d⟩
  change (⟨W,c ≫ a ≫ b,d⟩ : Σ U : C, (U ⟶ Z) × (T ⟶ F.obj U) × (Σ V : B, T ⟶ V)) =
    ⟨W,(c ≫ a) ≫ b,d⟩
  rw [Category.assoc]

theorem selectedV777BothComp {A : Type u} [Category.{u} A] (F : C × B ⥤ A) (T : A)
    {X Y Z : C} {U V W : B} (a : X ⟶ Y) (b : U ⟶ V) (c : Y ⟶ Z) (d : V ⟶ W) :
    selectedV777Push F T (selectedV755Both c d) ∘ selectedV777Push F T (selectedV755Both a b) =
      selectedV777Push F T (selectedV755Both (a ≫ c) (b ≫ d)) :=
  (selectedV777PushComp F T (selectedV755Both a b) (selectedV755Both c d)).symm

theorem selectedV777PushRead (F : C ⥤ B) (T : B) {X Y : C} (a : X ⟶ Y)
    (s : (selectedV777Frame F X T).carrier) :
    (selectedV777Frame F Y T).read (selectedV777Push F T a s) =
      (selectedV777Frame F X T).read s ≫ F.map a := by
  change s.2.2.1 ≫ F.map (s.2.1 ≫ a) = (s.2.2.1 ≫ F.map s.2.1) ≫ F.map a
  rw [F.map_comp,Category.assoc]

theorem selectedV777Inject (F : C ⥤ B) (T : B) {X Y : C} (a : X ⟶ Y) (ha : Mono a) :
    Function.Injective (selectedV777Push F T a) := by
  rintro ⟨U,b,c⟩ ⟨V,d,e⟩ h
  change (⟨U,b ≫ a,c⟩ : Σ Z : C, (Z ⟶ Y) × (T ⟶ F.obj Z) × (Σ W : B, T ⟶ W)) =
    ⟨V,d ≫ a,e⟩ at h
  obtain ⟨p,q⟩ := Sigma.mk.inj h
  subst V
  have k : (b ≫ a,c) = (d ≫ a,e) := eq_of_heq q
  obtain ⟨l,r⟩ := _root_.Prod.mk.inj k
  have bd := (cancel_mono a).mp l
  subst d
  subst e
  rfl

theorem selectedV777Prod {X Y : C} {U V : B}
    (a : X ⟶ Y) (b : U ⟶ V) (ha : Mono a) (hb : Mono b) :
    Mono (selectedV755Both a b) := by
  constructor
  intro Z i j h
  change (i.1 ≫ a,i.2 ≫ b) = (j.1 ≫ a,j.2 ≫ b) at h
  obtain ⟨l,r⟩ := _root_.Prod.mk.inj h
  exact _root_.Prod.ext ((cancel_mono a).mp l) ((cancel_mono b).mp r)
end Segment

def selectedV777At {r s : Rte} {f g : Tri r s} (a : Four f g) :
    (T : S f g) → SelectedV777Frame ((π₅ f g).obj ⟨a⟩) T :=
  match a with
  | .precompose k b => selectedV777Frame (selectedV675Pre k _ _) ((π₅ _ _).obj ⟨b⟩)
  | .postcompose b k => selectedV777Frame (selectedV675Post _ _ k) ((π₅ _ _).obj ⟨b⟩)
  | .trans b c => selectedV777Frame (selectedV676Bifunctor _ _ _)
      ((π₅ _ _).obj ⟨b⟩,(π₅ _ _).obj ⟨c⟩)
  | b => selectedV777Frame (𝟭 _) ((π₅ _ _).obj ⟨b⟩)

def selectedV777Act {r s : Rte} {f g : Tri r s} {a b : Four f g} (w : Five a b) :
    (T : S f g) → (selectedV777At a T).carrier → (selectedV777At b T).carrier :=
  match w with
  | .refl _ => fun _ => id
  | .trans u v => fun T => selectedV777Act v T ∘ selectedV777Act u T
  | .pre k u => fun T => selectedV777Push (selectedV675Pre k _ _) T (step u)
  | .post u k => fun T => selectedV777Push (selectedV675Post _ _ k) T (step u)
  | .vcomp u v => fun T => selectedV777Push (selectedV676Bifunctor _ _ _) T
      (selectedV755Both (step u) (step v))
  | v => fun T z => (selectedV777At _ T).put ((selectedV777At _ T).read z ≫ step v)
      ⟨_,(selectedV777At _ T).read z⟩
termination_by structural w

theorem selectedV777Recover {r s : Rte} {f g : Tri r s} {a b : Four f g}
    (w : Five a b) (T : S f g) (z : (selectedV777At a T).carrier) :
    (selectedV777At b T).read (selectedV777Act w T z) = (selectedV777At a T).read z ≫ step w := by
  induction w
  case refl a =>
    rw [selectedV675Refl,Category.comp_id]
    rfl
  case trans u v iu iv =>
    rw [selectedV675Comp,← Category.assoc]
    exact (iv T (selectedV777Act u T z)).trans
      (congrArg (fun l => l ≫ step v) (iu T z))
  case pre k f g a b u _ =>
    rw [← selectedV675PreStep]
    exact selectedV777PushRead (selectedV675Pre k f g) T (step u) z
  case post u k _ =>
    rw [← selectedV675PostStep]
    exact selectedV777PushRead (selectedV675Post _ _ k) T (step u) z
  case vcomp f g h a a' b b' u v _ _ =>
    rw [← selectedV676BifunctorStep]
    exact selectedV777PushRead (selectedV676Bifunctor f g h) T
      (selectedV755Both (step u) (step v)) z
  all_goals exact (selectedV777At _ T).recover _ _

def selectedV777Pref {r s : Rte} (f g : Tri r s) (T : S f g) :
    Obj f g ⥤q Type (max (max uD uE) (max vD vE)) where
  obj X := (selectedV777At X.val T).carrier
  map w := TypeCat.ofHom (selectedV777Act w T)

def selectedV777Raw {r s : Rte} (f g : Tri r s) (T : S f g) :
    Kuu.Raw (Obj f g) ⥤ Type (max (max uD uE) (max vD vE)) :=
  Paths.lift (selectedV777Pref f g T)

def selectedV777Eval {r s : Rte} (f g : Tri r s) (T : S f g)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV777At X.val T).carrier → (selectedV777At Y.val T).carrier :=
  fun z => ((selectedV777Raw f g T).map l) z

theorem selectedV777Arrow {r s : Rte} {f g : Tri r s} (T : S f g)
    {a b : Four f g} (w : Five a b) :
    selectedV777Eval f g T (arr w) = selectedV777Act w T := by
  unfold selectedV777Eval
  have e : (selectedV777Raw f g T).map (arr w) = (selectedV777Pref f g T).map w :=
    Paths.lift_toPath (selectedV777Pref f g T) w
  rw [e]
  rfl

theorem selectedV777Id {r s : Rte} (f g : Tri r s) (T : S f g) (X : Obj f g) :
    selectedV777Eval f g T (Quiver.Path.nil : Quiver.Path X X) = id := by
  let U : Kuu.Raw (Obj f g) := X
  change (fun z => ((selectedV777Raw f g T).map (𝟙 U)) z) = _
  rw [CategoryTheory.Functor.map_id]
  rfl

theorem selectedV777Pair {r s : Rte} (f g : Tri r s) (T : S f g)
    {X Y Z : Obj f g} (l : Quiver.Path X Y) (m : Quiver.Path Y Z) :
    selectedV777Eval f g T (l.comp m) = selectedV777Eval f g T m ∘ selectedV777Eval f g T l := by
  unfold selectedV777Eval
  change (fun z => ((selectedV777Raw f g T).map (l ≫ m)) z) = _
  rw [Functor.map_comp]
  rfl

theorem selectedV777Pre {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    (T : S (.trans k f) (.trans k g)) {X Y : Obj f g} (l : Quiver.Path X Y) :
    selectedV777Eval (.trans k f) (.trans k g) T ((selectedV675PreRaw k f g).map l) = selectedV777Push (selectedV675Pre k f g) T ((π₅ f g).map l) := by
  have single {u v : Four f g} (w : Five u v) :
      selectedV777Eval (.trans k f) (.trans k g) T ((selectedV675PreRaw k f g).map (arr w)) = selectedV777Push (selectedV675Pre k f g) T ((π₅ f g).map (arr w)) := by
    rw [show (selectedV675PreRaw k f g).map (arr w) = arr (.pre k w) from
      Paths.lift_toPath (selectedV675PrePref k f g) w]
    rw [selectedV777Arrow]
    rfl
  refine Paths.induction (fun {_ _} m => selectedV777Eval (.trans k f) (.trans k g) T ((selectedV675PreRaw k f g).map m) = selectedV777Push (selectedV675Pre k f g) T ((π₅ f g).map m)) ?_ ?_ l
  · intro U
    rw [(selectedV675PreRaw k f g).map_id,(π₅ f g).map_id]
    exact (selectedV777Id _ _ T _).trans (selectedV777PushId (selectedV675Pre k f g) T _).symm
  · intro U V W m v ih
    change selectedV777Eval (.trans k f) (.trans k g) T ((selectedV675PreRaw k f g).map (m ≫ arr v)) = selectedV777Push (selectedV675Pre k f g) T ((π₅ f g).map (m ≫ arr v))
    rw [(selectedV675PreRaw k f g).map_comp,(π₅ f g).map_comp]
    refine (selectedV777Pair _ _ T ((selectedV675PreRaw k f g).map m) ((selectedV675PreRaw k f g).map (arr v))).trans ?_
    rw [ih,single,selectedV777PushComp]

theorem selectedV777Post {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    (T : S (.trans f k) (.trans g k)) {X Y : Obj f g} (l : Quiver.Path X Y) :
    selectedV777Eval (.trans f k) (.trans g k) T ((selectedV675PostRaw f g k).map l) = selectedV777Push (selectedV675Post f g k) T ((π₅ f g).map l) := by
  have single {u v : Four f g} (w : Five u v) :
      selectedV777Eval (.trans f k) (.trans g k) T ((selectedV675PostRaw f g k).map (arr w)) = selectedV777Push (selectedV675Post f g k) T ((π₅ f g).map (arr w)) := by
    rw [show (selectedV675PostRaw f g k).map (arr w) = arr (.post w k) from
      Paths.lift_toPath (selectedV675PostPref f g k) w]
    rw [selectedV777Arrow]
    rfl
  refine Paths.induction (fun {_ _} m => selectedV777Eval (.trans f k) (.trans g k) T ((selectedV675PostRaw f g k).map m) = selectedV777Push (selectedV675Post f g k) T ((π₅ f g).map m)) ?_ ?_ l
  · intro U
    rw [(selectedV675PostRaw f g k).map_id,(π₅ f g).map_id]
    exact (selectedV777Id _ _ T _).trans (selectedV777PushId (selectedV675Post f g k) T _).symm
  · intro U V W m v ih
    change selectedV777Eval (.trans f k) (.trans g k) T ((selectedV675PostRaw f g k).map (m ≫ arr v)) = selectedV777Push (selectedV675Post f g k) T ((π₅ f g).map (m ≫ arr v))
    rw [(selectedV675PostRaw f g k).map_comp,(π₅ f g).map_comp]
    refine (selectedV777Pair _ _ T ((selectedV675PostRaw f g k).map m) ((selectedV675PostRaw f g k).map (arr v))).trans ?_
    rw [ih,single,selectedV777PushComp]

theorem selectedV777Left {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h)
    (T : S f h) {X Y : Obj f g} (l : Quiver.Path X Y) :
    selectedV777Eval f h T ((selectedV675LeftRaw f g beta₀).map l) = selectedV777Push (selectedV676Bifunctor f g h) T (selectedV755Both ((π₅ f g).map l) (𝟙 ((π₅ g h).obj ⟨beta₀⟩))) := by
  have single {u v : Four f g} (w : Five u v) :
      selectedV777Eval f h T ((selectedV675LeftRaw f g beta₀).map (arr w)) = selectedV777Push (selectedV676Bifunctor f g h) T (selectedV755Both ((π₅ f g).map (arr w)) (𝟙 ((π₅ g h).obj ⟨beta₀⟩))) := by
    rw [show (selectedV675LeftRaw f g beta₀).map (arr w) = arr (.vcomp w (.refl beta₀)) from
      Paths.lift_toPath (selectedV675LeftPref f g beta₀) w]
    rw [selectedV777Arrow,selectedV777Act,selectedV675Refl]
    rfl
  refine Paths.induction (fun {_ _} m => selectedV777Eval f h T ((selectedV675LeftRaw f g beta₀).map m) = selectedV777Push (selectedV676Bifunctor f g h) T (selectedV755Both ((π₅ f g).map m) (𝟙 ((π₅ g h).obj ⟨beta₀⟩)))) ?_ ?_ l
  · intro U
    rw [(selectedV675LeftRaw f g beta₀).map_id,(π₅ f g).map_id]
    exact (selectedV777Id _ _ T _).trans (selectedV777PushId (selectedV676Bifunctor f g h) T _).symm
  · intro U V W m v ih
    change selectedV777Eval f h T ((selectedV675LeftRaw f g beta₀).map (m ≫ arr v)) = selectedV777Push (selectedV676Bifunctor f g h) T (selectedV755Both ((π₅ f g).map (m ≫ arr v)) (𝟙 ((π₅ g h).obj ⟨beta₀⟩)))
    rw [(selectedV675LeftRaw f g beta₀).map_comp,(π₅ f g).map_comp]
    refine (selectedV777Pair _ _ T ((selectedV675LeftRaw f g beta₀).map m) ((selectedV675LeftRaw f g beta₀).map (arr v))).trans ?_
    rw [ih,single,selectedV777BothComp,Category.id_comp]

theorem selectedV777Right {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s)
    (T : S f h) {X Y : Obj g h} (l : Quiver.Path X Y) :
    selectedV777Eval f h T ((selectedV675RightRaw alpha₀ h).map l) = selectedV777Push (selectedV676Bifunctor f g h) T (selectedV755Both (𝟙 ((π₅ f g).obj ⟨alpha₀⟩)) ((π₅ g h).map l)) := by
  have single {u v : Four g h} (w : Five u v) :
      selectedV777Eval f h T ((selectedV675RightRaw alpha₀ h).map (arr w)) = selectedV777Push (selectedV676Bifunctor f g h) T (selectedV755Both (𝟙 ((π₅ f g).obj ⟨alpha₀⟩)) ((π₅ g h).map (arr w))) := by
    rw [show (selectedV675RightRaw alpha₀ h).map (arr w) = arr (.vcomp (.refl alpha₀) w) from
      Paths.lift_toPath (selectedV675RightPref alpha₀ h) w]
    rw [selectedV777Arrow,selectedV777Act,selectedV675Refl]
    rfl
  refine Paths.induction (fun {_ _} m => selectedV777Eval f h T ((selectedV675RightRaw alpha₀ h).map m) = selectedV777Push (selectedV676Bifunctor f g h) T (selectedV755Both (𝟙 ((π₅ f g).obj ⟨alpha₀⟩)) ((π₅ g h).map m))) ?_ ?_ l
  · intro U
    rw [(selectedV675RightRaw alpha₀ h).map_id,(π₅ g h).map_id]
    exact (selectedV777Id _ _ T _).trans (selectedV777PushId (selectedV676Bifunctor f g h) T _).symm
  · intro U V W m v ih
    change selectedV777Eval f h T ((selectedV675RightRaw alpha₀ h).map (m ≫ arr v)) = selectedV777Push (selectedV676Bifunctor f g h) T (selectedV755Both (𝟙 ((π₅ f g).obj ⟨alpha₀⟩)) ((π₅ g h).map (m ≫ arr v)))
    rw [(selectedV675RightRaw alpha₀ h).map_comp,(π₅ g h).map_comp]
    refine (selectedV777Pair _ _ T ((selectedV675RightRaw alpha₀ h).map m) ((selectedV675RightRaw alpha₀ h).map (arr v))).trans ?_
    rw [ih,single,selectedV777BothComp,Category.id_comp]

theorem selectedV777RespectEval {r s : Rte} (f g : Tri r s) (T : S f g)
    {X Y : Obj f g} {l m : Quiver.Path X Y} (h : SelectedV675Rel f g l m) :
    selectedV777Eval f g T l = selectedV777Eval f g T m := by
  cases h with
  | sequential e =>
    cases e with
    | ident a => rw [selectedV777Arrow,selectedV777Id]; rfl
    | compose u v => rw [selectedV777Arrow,selectedV777Pair,selectedV777Arrow,selectedV777Arrow]; rfl
  | @preContext r s t k f g X Y l m e =>
    have eq : (π₅ f g).map l = (π₅ f g).map m := Kuu.declared_replacement (selectedV675Relations f g) e
    rw [selectedV777Pre,selectedV777Pre,eq]
  | @postContext r s t f g k X Y l m e =>
    have eq : (π₅ f g).map l = (π₅ f g).map m := Kuu.declared_replacement (selectedV675Relations f g) e
    rw [selectedV777Post,selectedV777Post,eq]
  | @leftContext r s f g h beta₀ X Y l m e =>
    have eq : (π₅ f g).map l = (π₅ f g).map m := Kuu.declared_replacement (selectedV675Relations f g) e
    rw [selectedV777Left,selectedV777Left,eq]
  | @rightContext _ _ _ mid _ alpha₀ X Y l m e =>
    have eq : (π₅ mid g).map l = (π₅ mid g).map m := Kuu.declared_replacement (selectedV675Relations mid g) e
    rw [selectedV777Right,selectedV777Right,eq]
  | preId _ _ | postId _ _ | leftId _ _ | rightId _ _ =>
    simp only [selectedV777Arrow,selectedV777Act,selectedV675Refl]
    exact selectedV777PushId _ _ _
  | preComp _ _ _ | postComp _ _ _ =>
    simp only [selectedV777Pair,selectedV777Arrow,selectedV777Act,selectedV675Comp,selectedV777PushComp]
  | leftComp _ _ _ | rightComp _ _ _ =>
    simp only [selectedV777Pair,selectedV777Arrow,selectedV777Act,selectedV675Comp,selectedV675Refl]
    rw [selectedV777BothComp,Category.id_comp]
  | splitLR _ _ | splitRL _ _ =>
    simp only [selectedV777Pair,selectedV777Arrow,selectedV777Act,selectedV675Refl]
    rw [selectedV777BothComp,Category.id_comp,Category.comp_id]

theorem selectedV777Respects {r s : Rte} (f g : Tri r s) (T : S f g) :
    Kuu.Respects (selectedV675Relations f g) (selectedV777Raw f g T) := by
  intro X Y l m h
  apply ConcreteCategory.hom_ext
  intro z
  exact congrFun (selectedV777RespectEval f g T h) z

theorem selectedV777Read {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (u v : Five alpha beta) (e : step u = step v) (T : S f g) :
    selectedV777Act u T = selectedV777Act v T := by
  let F := Kuu.descend (selectedV675Relations f g) (selectedV777Raw f g T)
    (selectedV777Respects f g T)
  have h : (selectedV777Raw f g T).map (arr u) = (selectedV777Raw f g T).map (arr v) :=
    congrArg (fun k => F.map k) e
  rw [← selectedV777Arrow,← selectedV777Arrow]
  unfold selectedV777Eval
  rw [h]


theorem selectedV777Criterion {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta)
    (test : ∀ T, ∀ z z' : (selectedV777At alpha T).carrier,
      selectedV777Act w T z = selectedV777Act w T z' →
      (selectedV777At alpha T).read z = (selectedV777At alpha T).read z') :
    Mono (step w) := by
  constructor
  intro T i j h
  obtain ⟨u,hu⟩ := selectedV748Realize f g i
  obtain ⟨v,hv⟩ := selectedV748Realize f g j
  have e : step (.trans u w) = step (.trans v w) := by
    rw [selectedV675Comp,selectedV675Comp,hu,hv,h]
  let z := (selectedV777At T.as.val T).put (𝟙 T) ⟨T,𝟙 T⟩
  have k := test T (selectedV777Act u T z) (selectedV777Act v T z)
    (congrFun (selectedV777Read (.trans u w) (.trans v w) e T) z)
  have d := (selectedV777Recover u T z).symm.trans (k.trans (selectedV777Recover v T z))
  unfold z at d
  rw [SelectedV777Frame.recover,Category.id_comp,Category.id_comp,hu,hv] at d
  exact d

theorem selectedV777Context {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) (inj : ∀ T, Function.Injective (selectedV777Act w T)) :
    Mono (step w) :=
  selectedV777Criterion w (fun T _ _ h => congrArg (selectedV777At alpha T).read (inj T h))

theorem selectedV777Mark {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) (h : selectedV754Root w) (T : S f g)
    (z : (selectedV777At alpha T).carrier) :
    (selectedV777At beta T).mark (selectedV777Act w T z) =
      ⟨(π₅ f g).obj ⟨alpha⟩,(selectedV777At alpha T).read z⟩ := by
  cases w <;> simp only [selectedV754Root] at h <;>
    first | exact h.elim | exact (selectedV777At _ T).marked _ _

theorem selectedV777Root {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) (h : selectedV754Root w) : Mono (step w) := by
  apply selectedV777Criterion
  intro T z z' e
  have m := congrArg (selectedV777At beta T).mark e
  rw [selectedV777Mark w h,selectedV777Mark w h] at m
  exact eq_of_heq (Sigma.mk.inj m).2

theorem selectedV777Step {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) : Mono (step w) := by
  induction w
  case refl a =>
    rw [selectedV675Refl]
    infer_instance
  case trans u v iu iv =>
    rw [selectedV675Comp]
    letI := iu
    letI := iv
    infer_instance
  case pre k f g a b u ih =>
    apply selectedV777Context
    intro T
    exact selectedV777Inject (selectedV675Pre k f g) T (step u) ih
  case post u k ih =>
    apply selectedV777Context
    intro T
    exact selectedV777Inject (selectedV675Post _ _ k) T (step u) ih
  case vcomp f g h a a' b b' u v iu iv =>
    apply selectedV777Context
    intro T
    exact selectedV777Inject (selectedV676Bifunctor f g h) T _
      (selectedV777Prod (step u) (step v) iu iv)
  all_goals apply selectedV777Root
  all_goals exact True.intro

theorem selectedV777AllMono {r s : Rte} (f g : Tri r s) (X Y : S f g) (a : X ⟶ Y) :
    Mono a := by
  obtain ⟨w,hw⟩ := selectedV748Realize f g a
  rw [← hw]
  exact selectedV777Step w

theorem selectedV777Cancel {r s : Rte} {f g : Tri r s} {X Y Z : S f g}
    (a : Y ⟶ Z) (u v : X ⟶ Y) : u ≫ a = v ≫ a ↔ u = v := by
  haveI := selectedV777AllMono f g Y Z a
  exact cancel_mono a

theorem selectedV777BothWays {r s : Rte} {f g : Tri r s} {X Y : S f g} (a : X ⟶ Y) :
    Epi a ∧ Mono a := ⟨selectedV755AllEpi f g X Y a,selectedV777AllMono f g X Y a⟩
end Native

open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV776
open KUOS.Architecture.QiC60SharedEdgeV775
open KUOS.Architecture.QiC60SharedEdgeV765
open KUOS.Architecture.QiC60SharedEdgeV736
open KUOS.Architecture.QiC60SharedEdgeV774
open KUOS.Architecture.QiC60SharedEdgeV766
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV756
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV771
open KUOS.Architecture.QiC60SharedEdgeV739
variable {a b : Fin 9}
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag}
variable {U V T : SelectedV685Local L M q}
variable (P : Polygon)
local notation "S₇" => Site.face P

theorem selectedV777Flag (i : U ⟶ V) : Mono i := by
  constructor
  intro R u v h
  apply selectedV685Hom_ext
  intro e
  exact (selectedV777Cancel (i.app e) (u.app e) (v.app e)).mp
    (congrArg (fun f : R ⟶ V => f.app e) h)

theorem selectedV777Residual {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (z : selectedV739Cone P X d T)
    (g : SelectedV658Generator) (s : Site) (k : s ≤ S₇) :
    Mono ((selectedV685Outgoing F M g q).map ((z.val s k).app g.1)) :=
  selectedV777AllMono _ _ _ _ _

theorem selectedV777Joint {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (z : selectedV739Cone P X d T) (g : SelectedV658Generator)
    (R : SelectedV675Space (F.obj (selectedV664Project.obj g.1) q).term
      (G.obj (selectedV664Project.obj g.2.1) q).term)
    (u v : R ⟶ (selectedV685Outgoing F M g q).obj (selectedV685Object T g.1)) :
    (∀ s k, u ≫ (selectedV685Outgoing F M g q).map ((z.val s k).app g.1) =
      v ≫ (selectedV685Outgoing F M g q).map ((z.val s k).app g.1)) ↔ u = v := by
  constructor
  · intro h
    exact (selectedV777Cancel _ u v).mp (h S₇ le_rfl)
  · rintro rfl s k
    rfl

theorem selectedV777Common {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) :
    selectedV774Common P x y ↔ ∀ e, ∃ W i j, selectedV775Edge P x y e W i j := by
  constructor
  · intro h
    obtain ⟨W,i,j,he,_⟩ := (selectedV775Common P x y).mp h
    exact fun e => ⟨_,_,_,he e⟩
  · intro h
    obtain ⟨R,z,i,j,hi,hj⟩ := (selectedV776Lift P x y).mp h
    exact selectedV776Detect P x y z i j hi hj
      (fun g => ⟨S₇,le_rfl,selectedV777Residual P z g S₇ le_rfl⟩)

theorem selectedV777Obstruction {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) :
    ¬ selectedV774Common P x y ↔ ∃ e, ∀ W i j, ¬ selectedV775Edge P x y e W i j := by
  rw [selectedV777Common P x y,not_forall]
  simp only [not_exists]

#print axioms SelectedV777Frame
#print axioms selectedV777Frame
#print axioms selectedV777Push
#print axioms selectedV777PushId
#print axioms selectedV777PushComp
#print axioms selectedV777BothComp
#print axioms selectedV777PushRead
#print axioms selectedV777Inject
#print axioms selectedV777Prod
#print axioms selectedV777At
#print axioms selectedV777Act
#print axioms selectedV777Recover
#print axioms selectedV777Pref
#print axioms selectedV777Raw
#print axioms selectedV777Eval
#print axioms selectedV777Arrow
#print axioms selectedV777Id
#print axioms selectedV777Pair
#print axioms selectedV777Pre
#print axioms selectedV777Post
#print axioms selectedV777Left
#print axioms selectedV777Right
#print axioms selectedV777RespectEval
#print axioms selectedV777Respects
#print axioms selectedV777Read
#print axioms selectedV777Criterion
#print axioms selectedV777Context
#print axioms selectedV777Mark
#print axioms selectedV777Root
#print axioms selectedV777Step
#print axioms selectedV777AllMono
#print axioms selectedV777Cancel
#print axioms selectedV777BothWays
#print axioms selectedV777Flag
#print axioms selectedV777Residual
#print axioms selectedV777Joint
#print axioms selectedV777Common
#print axioms selectedV777Obstruction
end
end KUOS.Architecture.QiC60SharedEdgeV777
