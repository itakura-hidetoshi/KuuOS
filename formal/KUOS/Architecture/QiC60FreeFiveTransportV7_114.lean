import KUOS.Architecture.QiC60IntrinsicLoopsV7_113

/-! Free binary histories in a genuine same-root Five conflict.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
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


local notation "Obj" => SelectedV674Obj
local notation "arr" => selectedV674Arrow
variable {M : Type} [Monoid M] (P Q : M)

/-- The two sides of a vertical interchange use powers of the same element.
Unwhiskered roots need not commute with these powers. -/
def selectedV7114Value {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) : M :=
  match w with
  | .refl _ => 1
  | .trans u v => selectedV7114Value v * selectedV7114Value u
  | .pre _ u => Q ^ selectedV676Weight u
  | .post u _ => Q ^ selectedV676Weight u
  | .vcomp u v => Q ^ (selectedV676Weight u + selectedV676Weight v)
  | _ => P
termination_by structural w

def selectedV7114Pref {r s : Rte} (f g : Tri r s) : Obj f g ⥤q SingleObj M where
  obj _ := SingleObj.star M
  map w := selectedV7114Value P Q w

def selectedV7114Raw {r s : Rte} (f g : Tri r s) :
    Kuu.Raw (Obj f g) ⥤ SingleObj M :=
  Paths.lift (selectedV7114Pref P Q f g)

theorem selectedV7114Arrow {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV7114Raw P Q f g).map (arr w) = selectedV7114Value P Q w :=
  Paths.lift_toPath (selectedV7114Pref P Q f g) w

def selectedV7114Power (z : (Multiplicative Nat)ᵐᵒᵖ) : M :=
  Q ^ Multiplicative.toAdd (MulOpposite.unop z)

theorem selectedV7114Context {r s t u : Rte} {f g : Tri r s} {k l : Tri t u}
    (F : Kuu.Raw (Obj f g) ⥤ Kuu.Raw (Obj k l))
    (he : ∀ {alpha beta : Four f g} (w : Five alpha beta),
      (selectedV7114Raw P Q k l).map (F.map (arr w)) = Q ^ selectedV676Weight w) :
    ∀ {X Y : Obj f g} (w : Quiver.Path X Y),
      (selectedV7114Raw P Q k l).map (F.map w) =
        selectedV7114Power Q ((selectedV676RawWeight f g).map w) := by
  refine Paths.induction (fun {_ _} w =>
    (selectedV7114Raw P Q k l).map (F.map w) =
      selectedV7114Power Q ((selectedV676RawWeight f g).map w)) ?_ ?_
  · intro X
    rw [F.map_id,CategoryTheory.Functor.map_id,CategoryTheory.Functor.map_id]
    exact (pow_zero Q).symm
  · intro X Y Z w v ih
    change (selectedV7114Raw P Q k l).map (F.map (w ≫ arr v)) =
      selectedV7114Power Q ((selectedV676RawWeight f g).map (w ≫ arr v))
    have hv := he (alpha := Y.val) (beta := Z.val) v
    rw [F.map_comp,Functor.map_comp,Functor.map_comp]
    refine (congrArg₂ (fun a b : M => b * a) ih hv).trans ?_
    have t := selectedV676RawWeightArrow (f := f) (g := g) (alpha := Y.val) (beta := Z.val) v
    refine Eq.trans ?_ (congrArg (fun z : (Multiplicative Nat)ᵐᵒᵖ =>
      selectedV7114Power Q (z * (selectedV676RawWeight f g).map w)) t.symm)
    let n := Multiplicative.toAdd (MulOpposite.unop ((selectedV676RawWeight f g).map w))
    change Q ^ selectedV676Weight v * Q ^ n = Q ^ (n + selectedV676Weight v)
    rw [← pow_add,Nat.add_comm]

theorem selectedV7114Pre {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV7114Raw P Q (.trans k f) (.trans k g)).map ((selectedV675PreRaw k f g).map l) =
      selectedV7114Power Q ((selectedV676RawWeight f g).map l) := by
  apply selectedV7114Context
  intro alpha beta w
  rw [show (selectedV675PreRaw k f g).map (arr w) = arr (.pre k w) from
    Paths.lift_toPath (selectedV675PrePref k f g) w]
  exact selectedV7114Arrow P Q (.pre k w)

theorem selectedV7114Post {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV7114Raw P Q (.trans f k) (.trans g k)).map ((selectedV675PostRaw f g k).map l) =
      selectedV7114Power Q ((selectedV676RawWeight f g).map l) := by
  apply selectedV7114Context
  intro alpha beta w
  rw [show (selectedV675PostRaw f g k).map (arr w) = arr (.post w k) from
    Paths.lift_toPath (selectedV675PostPref f g k) w]
  exact selectedV7114Arrow P Q (.post w k)

theorem selectedV7114Left {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV7114Raw P Q f h).map ((selectedV675LeftRaw f g beta₀).map l) =
      selectedV7114Power Q ((selectedV676RawWeight f g).map l) := by
  apply selectedV7114Context
  intro alpha beta w
  rw [show (selectedV675LeftRaw f g beta₀).map (arr w) = arr (.vcomp w (.refl beta₀)) from
    Paths.lift_toPath (selectedV675LeftPref f g beta₀) w]
  exact selectedV7114Arrow P Q (.vcomp w (.refl beta₀))

theorem selectedV7114Right {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s)
    {X Y : Obj g h} (l : Quiver.Path X Y) :
    (selectedV7114Raw P Q f h).map ((selectedV675RightRaw alpha₀ h).map l) =
      selectedV7114Power Q ((selectedV676RawWeight g h).map l) := by
  apply selectedV7114Context
  intro alpha beta w
  rw [show (selectedV675RightRaw alpha₀ h).map (arr w) = arr (.vcomp (.refl alpha₀) w) from
    Paths.lift_toPath (selectedV675RightPref alpha₀ h) w]
  refine (selectedV7114Arrow P Q (.vcomp (.refl alpha₀) w)).trans ?_
  simp only [selectedV7114Value,selectedV676Weight,Nat.zero_add]


theorem selectedV7114Pair {r s : Rte} {f g : Tri r s}
    {alpha beta gamma : Four f g} (u : Five alpha beta) (v : Five beta gamma) :
    (selectedV7114Raw P Q f g).map ((arr u).comp (arr v)) =
      selectedV7114Value P Q v * selectedV7114Value P Q u := by
  change (selectedV7114Raw P Q f g).map (arr u ≫ arr v) = _
  rw [Functor.map_comp,selectedV7114Arrow,selectedV7114Arrow]
  rfl

theorem selectedV7114Descent {r s : Rte} (f g : Tri r s) :
    Kuu.Respects (selectedV675Relations f g) (selectedV7114Raw P Q f g) := by
  intro X Y l m e
  cases e with
  | sequential d =>
    cases d with
    | ident a =>
      rw [selectedV7114Arrow]
      rfl
    | compose u v =>
      rw [selectedV7114Pair,selectedV7114Arrow]
      rfl
  | preContext _ h =>
    rw [selectedV7114Pre,selectedV7114Pre]
    exact congrArg (selectedV7114Power Q) (selectedV676WeightRespects _ _ _ _ _ _ h)
  | postContext _ h =>
    rw [selectedV7114Post,selectedV7114Post]
    exact congrArg (selectedV7114Power Q) (selectedV676WeightRespects _ _ _ _ _ _ h)
  | leftContext _ h =>
    rw [selectedV7114Left,selectedV7114Left]
    exact congrArg (selectedV7114Power Q) (selectedV676WeightRespects _ _ _ _ _ _ h)
  | rightContext _ h =>
    rw [selectedV7114Right,selectedV7114Right]
    exact congrArg (selectedV7114Power Q) (selectedV676WeightRespects _ _ _ _ _ _ h)
  | preId _ _ | postId _ _ | leftId _ _ | rightId _ _ =>
    simp only [selectedV7114Arrow,selectedV7114Value,selectedV676Weight,Nat.add_zero,pow_zero]
  | preComp _ _ _ | postComp _ _ _ | leftComp _ _ _ | rightComp _ _ _ | splitLR _ _ | splitRL _ _ =>
    simp only [selectedV7114Pair,selectedV7114Arrow,selectedV7114Value,
      selectedV676Weight,Nat.zero_add,← pow_add,Nat.add_comm]

def selectedV7114System {r s : Rte} (f g : Tri r s) : S f g ⥤ SingleObj M :=
  Kuu.descend _ (selectedV7114Raw P Q f g) (selectedV7114Descent P Q f g)

theorem selectedV7114Step {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV7114System P Q f g).map (step w) = selectedV7114Value P Q w :=
  selectedV7114Arrow P Q w

/-- The same pair works simultaneously for every monoid and every assignment. -/
theorem selectedV7114Universal {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      ∀ (N : Type) [Monoid N] (a b : N),
        (selectedV7114System a b f f).map u = a ∧
        (selectedV7114System a b f f).map v = b := by
  let a : Four f f := .ident f
  let b : Four f f := .trans a a
  let u : Five b b := .symm (.refl b)
  let t : Five a a := .symm (.refl a)
  let v : Five b b := .vcomp t (.refl a)
  have hu : selectedV754Root u := trivial
  have hv : SelectedV754Form v := .left a t (.root t trivial)
  refine ⟨(π₅ f f).obj ⟨b⟩,step u,step v,⟨u,.root u hu,rfl⟩,⟨v,hv,rfl⟩,
    selectedV764Mixed u v hu hv (fun h => False.elim h),?_⟩
  intro N _ c d
  exact ⟨selectedV7114Step c d u,(selectedV7114Step c d v).trans (pow_one d)⟩

end Native

section Tape
abbrev SelectedV7114Tape := ℤ × (ℤ → Bool)
local notation "T₄" => SelectedV7114Tape

def selectedV7114Toggle (b : Bool) (i : ℤ) (t : ℤ → Bool) : ℤ → Bool :=
  fun j => if j = i then if b then !(t j) else t j else t j

theorem selectedV7114Twice (b : Bool) (i : ℤ) (t : ℤ → Bool) :
    selectedV7114Toggle b i (selectedV7114Toggle b i t) = t := by
  funext j
  by_cases h : j = i <;> cases b <;> simp [selectedV7114Toggle,h]

def selectedV7114Letter (b : Bool) : Equiv.Perm T₄ where
  toFun z := (z.1 + 1,selectedV7114Toggle b z.1 z.2)
  invFun z := (z.1 - 1,selectedV7114Toggle b (z.1 - 1) z.2)
  left_inv z := by simp [selectedV7114Twice]
  right_inv z := by simp [selectedV7114Twice]

local notation "L₄" => selectedV7114Letter

def selectedV7114Run : List Bool → Equiv.Perm T₄
  | [] => 1
  | b :: w => selectedV7114Run w * L₄ b

local notation "R₄" => selectedV7114Run

theorem selectedV7114Length (w : List Bool) (z : T₄) :
    (R₄ w z).1 = z.1 + (w.length : ℤ) := by
  induction w generalizing z with
  | nil => exact (add_zero _).symm
  | cons b w ih =>
    change (R₄ w (L₄ b z)).1 = _
    rw [ih,List.length_cons]
    change z.1 + 1 + (w.length : ℤ) = _
    omega

theorem selectedV7114Past (w : List Bool) (z : T₄) (i : ℤ) (h : i < z.1) :
    (R₄ w z).2 i = z.2 i := by
  induction w generalizing z with
  | nil => rfl
  | cons b w ih =>
    change (R₄ w (L₄ b z)).2 i = _
    rw [ih (L₄ b z) (show i < z.1 + 1 by omega)]
    exact if_neg (ne_of_lt h)

theorem selectedV7114First (b : Bool) (w : List Bool) :
    (R₄ (b :: w) (0,fun _ => false)).2 0 = b := by
  let z : T₄ := (0,fun _ => false)
  change (R₄ w (L₄ b z)).2 0 = b
  rw [selectedV7114Past w (L₄ b z) 0 (show (0 : ℤ) < 0 + 1 by decide)]
  cases b <;> rfl

theorem selectedV7114Faithful : Function.Injective R₄ := by
  intro u
  induction u with
  | nil =>
    intro v h
    have p := selectedV7114Length v (0,fun _ => false)
    rw [← h] at p
    change (0 : ℤ) = 0 + (v.length : ℤ) at p
    exact (List.length_eq_zero_iff.mp (show v.length = 0 by omega)).symm
  | cons b u ih =>
    intro v h
    cases v with
    | nil =>
      have p := selectedV7114Length (b :: u) (0,fun _ => false)
      rw [h,List.length_cons] at p
      change (0 : ℤ) = 0 + ((u.length + 1 : Nat) : ℤ) at p
      omega
    | cons c v =>
      have e := selectedV7114First b u
      rw [h,selectedV7114First] at e
      subst c
      change R₄ u * L₄ b = R₄ v * L₄ b at h
      exact congrArg (List.cons b) (ih (mul_right_cancel h))

end Tape

section Words
variable {C : Type} [Category.{0} C] {x : C} (u v : x ⟶ x)
local notation "T₄" => SelectedV7114Tape
local notation "G₄" => CategoryTheory.SingleObj (Equiv.Perm T₄)
local notation "L₄" => selectedV7114Letter

def selectedV7114History : List Bool → (x ⟶ x)
  | [] => 𝟙 x
  | b :: w => (if b then v else u) ≫ selectedV7114History w

local notation "H₄" => selectedV7114History u v
variable (D : C ⥤ G₄)
  (h : D.map u = L₄ false) (k : D.map v = L₄ true)
include h k

theorem selectedV7114Compute (w : List Bool) :
    D.map (H₄ w) = selectedV7114Run w := by
  induction w with
  | nil => exact D.map_id x
  | cons b w ih =>
    rw [selectedV7114History,D.map_comp,ih]
    cases b
    · change selectedV7114Run w * (show Equiv.Perm T₄ from D.map u) = _
      rw [h]
      rfl
    · change selectedV7114Run w * (show Equiv.Perm T₄ from D.map v) = _
      rw [k]
      rfl

theorem selectedV7114Recover : Function.Injective (fun w => D.map (H₄ w)) := by
  intro s t p
  apply selectedV7114Faithful
  exact (selectedV7114Compute u v D h k s).symm.trans
    (p.trans (selectedV7114Compute u v D h k t))

theorem selectedV7114Natural :
    Function.Injective (fun w => (selectedV7113Trace G₄ (H₄ w)).hom) :=
  fun _ _ e => selectedV7114Recover u v D h k (congrArg (fun t => t.app D) e)

theorem selectedV7114Noncommuting :
    D.map u ≫ D.map v ≠ D.map v ≫ D.map u := by
  intro e
  have p : [false,true] = [true,false] := by
    apply selectedV7114Recover u v D h k
    change D.map (u ≫ v ≫ 𝟙 x) = D.map (v ≫ u ≫ 𝟙 x)
    rw [Category.comp_id,Category.comp_id,D.map_comp,D.map_comp,e]
  cases p

theorem selectedV7114Transfer {B : Type} [Category.{0} B]
    (F : C ⥤ B) (K : B ⥤ G₄) (e : F ⋙ K ≅ D) :
    Function.Injective (fun w => F.map (H₄ w)) := by
  intro s t p
  apply selectedV7114Recover u v D h k
  change D.map (H₄ s) = D.map (H₄ t)
  apply (cancel_epi (e.hom.app x)).mp
  rw [← e.hom.naturality,← e.hom.naturality]
  exact congrArg (fun z => K.map z ≫ e.hom.app x) p

theorem selectedV7114Ho :
    Function.Injective (fun w => (selectedV7112Ho G₄).inverse.map (D.map (H₄ w))) :=
  fun _ _ p => selectedV7114Recover u v D h k ((selectedV7112Ho G₄).inverse.map_injective p)

end Words

section Obstruction
variable {C : Type} [Category.{0} C] {x : C} (u v : x ⟶ x)
variable {B : Type} [Groupoid.{0} B] (F : C ⥤ B)

theorem selectedV7114Fill :
    ∃ w : F.obj x ⟶ F.obj x, (∃ i, F.map u ≫ i = w) ∧ (∃ j, F.map v ≫ j = w) :=
  ⟨𝟙 _,⟨inv _,IsIso.hom_inv_id _⟩,⟨inv _,IsIso.hom_inv_id _⟩⟩

end Obstruction

section NativeWitness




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


local notation "G₄" => CategoryTheory.SingleObj (Equiv.Perm SelectedV7114Tape)
local notation "L₄" => selectedV7114Letter

theorem selectedV7114Conflict {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X) (D : S f f ⥤ G₄),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      selectedV677Weight f f u = selectedV677Weight f f v ∧
      ¬ IsIso u ∧ ¬ IsIso v ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      D.map u ≫ D.map v ≠ D.map v ≫ D.map u ∧
      Function.Injective (fun w => D.map (selectedV7114History u v w)) ∧
      Function.Injective (fun w => (selectedV7113Trace G₄ (selectedV7114History u v w)).hom) := by
  obtain ⟨X,u,v,hu,hv,bad,p⟩ := selectedV7114Universal f
  let H := selectedV7114System (L₄ false) (L₄ true) f f
  obtain ⟨h,k⟩ := p _ (L₄ false) (L₄ true)
  have a₀ := (selectedV763One _ _ u).mp hu
  have b₀ := (selectedV763One _ _ v).mp hv
  exact ⟨X,u,v,H,hu,hv,a₀.trans b₀.symm,
    fun e => Nat.one_ne_zero (a₀.symm.trans ((selectedV679IsIso_iff_weight_zero _ _ u).mp e)),
    fun e => Nat.one_ne_zero (b₀.symm.trans ((selectedV679IsIso_iff_weight_zero _ _ v).mp e)),
    bad,selectedV7114Noncommuting u v H h k,selectedV7114Recover u v H h k,
    selectedV7114Natural u v H h k⟩

end NativeWitness

section Weak
open Simplicial SSet
local notation "N₄" => CategoryTheory.nerve
local notation "M₄" => CategoryTheory.nerveMap
local notation "R₄" => selectedV7109Rezk
local notation "T₄" => selectedV7110RezkMap

variable {I : Type} (K : I → SSet.{0}) (A : I → Cat.{0,0}) (P : I → I → Type)
    (a : ∀ i j, P i j → (K i ⟶ K j)) (b : ∀ i j, P i j → (A i ⥤ A j))

abbrev SelectedV7114Tests :=
  {g : ∀ i, hoFunctor.obj (K i) ⥤ A i // ∀ i j t,
    (hoFunctor.map (a i j t)).toFunctor ⋙ g j = g i ⋙ b i j t}

abbrev SelectedV7114Extensions :=
  {F : ∀ i, R₄ (hoFunctor.obj (K i)) ⟶ R₄ (A i) // ∀ i j t,
    T₄ (hoFunctor.map (a i j t)).toFunctor ≫ F j = F i ≫ T₄ (b i j t)}

def selectedV7114Promote (g : SelectedV7114Tests K A P a b) : SelectedV7114Extensions K A P a b :=
  ⟨fun i => T₄ (g.val i),by
    intro i j t
    rw [← selectedV7112MapComp,← selectedV7112MapComp,g.property]⟩

theorem selectedV7114Unique : Function.Bijective (selectedV7114Promote K A P a b) := by
  constructor
  · intro f g h
    apply Subtype.ext
    funext i
    exact selectedV7112Faithful _ _ (congrFun (congrArg Subtype.val h) i)
  · intro F
    obtain ⟨g,⟨e,p⟩,_⟩ := selectedV7112RestoreAll (fun i => hoFunctor.obj (K i)) A P
      (fun i j t => (hoFunctor.map (a i j t)).toFunctor) b F.val F.property
    exact ⟨⟨g,p⟩,Subtype.ext (funext e)⟩

/-- Arbitrary simplicial inputs, ordinary classification targets, strict direction squares. -/
def selectedV7114Reflection :
    {f : ∀ i, K i ⟶ N₄ (A i) // ∀ i j t, a i j t ≫ f j = f i ≫ M₄ (b i j t)} ≃
      SelectedV7114Extensions K A P a b :=
  (selectedV7112WeakAll K A P a b).trans
    (Equiv.ofBijective _ (selectedV7114Unique K A P a b))

end Weak

#print axioms selectedV7114Value
#print axioms selectedV7114Pref
#print axioms selectedV7114Raw
#print axioms selectedV7114Arrow
#print axioms selectedV7114Power
#print axioms selectedV7114Context
#print axioms selectedV7114Pre
#print axioms selectedV7114Post
#print axioms selectedV7114Left
#print axioms selectedV7114Right
#print axioms selectedV7114Pair
#print axioms selectedV7114Descent
#print axioms selectedV7114System
#print axioms selectedV7114Step
#print axioms selectedV7114Universal
#print axioms SelectedV7114Tape
#print axioms selectedV7114Toggle
#print axioms selectedV7114Twice
#print axioms selectedV7114Letter
#print axioms selectedV7114Run
#print axioms selectedV7114Length
#print axioms selectedV7114Past
#print axioms selectedV7114First
#print axioms selectedV7114Faithful
#print axioms selectedV7114History
#print axioms selectedV7114Compute
#print axioms selectedV7114Recover
#print axioms selectedV7114Natural
#print axioms selectedV7114Noncommuting
#print axioms selectedV7114Transfer
#print axioms selectedV7114Ho
#print axioms selectedV7114Fill
#print axioms selectedV7114Conflict
#print axioms SelectedV7114Tests
#print axioms SelectedV7114Extensions
#print axioms selectedV7114Promote
#print axioms selectedV7114Unique
#print axioms selectedV7114Reflection
end
end KUOS.Architecture.QiC60SharedEdgeV7114
