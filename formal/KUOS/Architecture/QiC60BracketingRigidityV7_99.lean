import KUOS.Architecture.QiC60FiniteEvaluationV7_98
import Mathlib.Data.Nat.Pairing

/-! Root associator observation and rigidity for ordered pasted expressions.
Adapted from v6.76 and v6.77. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV799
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
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV687
open KUOS.Architecture.QiC60SharedEdgeV692
open KUOS.Architecture.QiC60SharedEdgeV693
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV694
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV798
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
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
local notation "Obj" => SelectedV674Obj
local notation "S" => SelectedV675Space
local notation "arr" => selectedV674Arrow
local notation "step" => selectedV675Step

def selectedV799Code {r s : Rte} {f g : Tri r s} (w : Four f g) : Nat :=
  match w with
  | .trans u v => Nat.pair (selectedV799Code u) (selectedV799Code v) + 1
  | _ => 0
termination_by structural w

def selectedV799Weight {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) : Nat :=
  match w with
  | .refl _ => 0
  | .trans u v => selectedV799Weight u + selectedV799Weight v
  | .vAssoc x _ z => Nat.pair (selectedV799Code x) (selectedV799Code z) + 1
  | .pre _ u => selectedV799Weight u
  | .post u _ => selectedV799Weight u
  | _ => 0
termination_by structural w

def selectedV799WeightPref {r s : Rte} (f g : Tri r s) :
    Obj f g ⥤q SingleObj (Multiplicative Nat)ᵐᵒᵖ where
  obj _ := SingleObj.star _
  map w := MulOpposite.op (Multiplicative.ofAdd (selectedV799Weight w))

def selectedV799RawWeight {r s : Rte} (f g : Tri r s) :
    Kuu.Raw (Obj f g) ⥤ SingleObj (Multiplicative Nat)ᵐᵒᵖ :=
  Paths.lift (selectedV799WeightPref f g)

theorem selectedV799RawWeightArrow {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV799RawWeight f g).map (arr w) =
      MulOpposite.op (Multiplicative.ofAdd (selectedV799Weight w)) :=
  Paths.lift_toPath (selectedV799WeightPref f g) w

/-- Extend an equality on generators to every raw path. -/
theorem selectedV799RawInvariant {r s t u : Rte} {f g : Tri r s} {k l : Tri t u}
    (F : Kuu.Raw (Obj f g) ⥤ Kuu.Raw (Obj k l))
    (he : ∀ {alpha beta : Four f g} (w : Five alpha beta),
      (selectedV799RawWeight k l).map (F.map (arr w)) =
        (selectedV799RawWeight f g).map (arr w)) :
    ∀ {X Y : Obj f g} (w : Quiver.Path X Y),
      (selectedV799RawWeight k l).map (F.map w) = (selectedV799RawWeight f g).map w := by
  refine Paths.induction (fun {_ _} w =>
    (selectedV799RawWeight k l).map (F.map w) = (selectedV799RawWeight f g).map w) ?_ ?_
  · intro X
    simp only [F.map_id, (selectedV799RawWeight k l).map_id,
      (selectedV799RawWeight f g).map_id]; rfl
  · intro X Y Z w v ih
    change (selectedV799RawWeight k l).map (F.map (w ≫ arr v)) =
      (selectedV799RawWeight f g).map (w ≫ arr v)
    have hv := he (alpha := Y.val) (beta := Z.val) v
    rw [F.map_comp, (selectedV799RawWeight k l).map_comp,
      (selectedV799RawWeight f g).map_comp, ih]
    exact congrArg (fun z => (selectedV799RawWeight f g).map w ≫ z) hv

theorem selectedV799PreInvariant {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV799RawWeight (.trans k f) (.trans k g)).map ((selectedV675PreRaw k f g).map l) =
      (selectedV799RawWeight f g).map l := by
  apply selectedV799RawInvariant
  intro alpha beta w
  rw [show (selectedV675PreRaw k f g).map (arr w) = arr (.pre k w) from
    Paths.lift_toPath (selectedV675PrePref k f g) w]
  have hl := selectedV799RawWeightArrow (f := .trans k f) (g := .trans k g) (.pre k w)
  have hr := selectedV799RawWeightArrow (f := f) (g := g) w
  have heq : selectedV799Weight (.pre k w) = selectedV799Weight w := rfl
  exact hl.trans ((congrArg (fun n : Nat => MulOpposite.op (Multiplicative.ofAdd n)) heq).trans hr.symm)

theorem selectedV799PostInvariant {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV799RawWeight (.trans f k) (.trans g k)).map ((selectedV675PostRaw f g k).map l) =
      (selectedV799RawWeight f g).map l := by
  apply selectedV799RawInvariant
  intro alpha beta w
  rw [show (selectedV675PostRaw f g k).map (arr w) = arr (.post w k) from
    Paths.lift_toPath (selectedV675PostPref f g k) w]
  have hl := selectedV799RawWeightArrow (f := .trans f k) (g := .trans g k) (.post w k)
  have hr := selectedV799RawWeightArrow (f := f) (g := g) w
  have heq : selectedV799Weight (.post w k) = selectedV799Weight w := rfl
  exact hl.trans ((congrArg (fun n : Nat => MulOpposite.op (Multiplicative.ofAdd n)) heq).trans hr.symm)

theorem selectedV799LeftInvariant {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV799RawWeight f h).map ((selectedV675LeftRaw f g beta₀).map l) =
      MulOpposite.op (Multiplicative.ofAdd (0 : Nat)) := by
  let F := selectedV675LeftRaw f g beta₀
  refine Paths.induction (fun {_ _} w =>
    (selectedV799RawWeight f h).map (F.map w) =
      MulOpposite.op (Multiplicative.ofAdd (0 : Nat))) ?_ ?_ l
  · intro X
    rw [F.map_id, (selectedV799RawWeight f h).map_id]
    rfl
  · intro X Y Z w v ih
    change (selectedV799RawWeight f h).map (F.map (w ≫ arr v)) = _
    rw [F.map_comp, (selectedV799RawWeight f h).map_comp, ih,
      show F.map (arr v) = arr (.vcomp v (.refl beta₀)) from
        Paths.lift_toPath (selectedV675LeftPref f g beta₀) v,
      selectedV799RawWeightArrow]
    rfl

theorem selectedV799RightInvariant {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s)
    {X Y : Obj g h} (l : Quiver.Path X Y) :
    (selectedV799RawWeight f h).map ((selectedV675RightRaw alpha₀ h).map l) =
      MulOpposite.op (Multiplicative.ofAdd (0 : Nat)) := by
  let F := selectedV675RightRaw alpha₀ h
  refine Paths.induction (fun {_ _} w =>
    (selectedV799RawWeight f h).map (F.map w) =
      MulOpposite.op (Multiplicative.ofAdd (0 : Nat))) ?_ ?_ l
  · intro X
    rw [F.map_id, (selectedV799RawWeight f h).map_id]
    rfl
  · intro X Y Z w v ih
    change (selectedV799RawWeight f h).map (F.map (w ≫ arr v)) = _
    rw [F.map_comp, (selectedV799RawWeight f h).map_comp, ih,
      show F.map (arr v) = arr (.vcomp (.refl alpha₀) v) from
        Paths.lift_toPath (selectedV675RightPref alpha₀ h) v,
      selectedV799RawWeightArrow]
    rfl

theorem selectedV799WeightRespects {r s : Rte} (f g : Tri r s) :
    Kuu.Respects (selectedV675Relations f g) (selectedV799RawWeight f g) := by
  have wc : ∀ {r₁ s₁ : Rte} {F G : Tri r₁ s₁}
      {alpha beta gamma : Four F G} (u : Five alpha beta) (v : Five beta gamma),
      (selectedV799RawWeight F G).map ((arr u).comp (arr v)) =
        MulOpposite.op (Multiplicative.ofAdd (selectedV799Weight u + selectedV799Weight v)) := by
    intro r₁ s₁ F G alpha beta gamma u v
    change (selectedV799RawWeight F G).map (arr u ≫ arr v) = _
    rw [(selectedV799RawWeight F G).map_comp,
      selectedV799RawWeightArrow (f := F) (g := G) u,
      selectedV799RawWeightArrow (f := F) (g := G) v]; rfl
  intro X Y l r' e
  induction e with
  | sequential e =>
      cases e with
      | ident alpha =>
          rw [selectedV799RawWeightArrow]
          rfl
      | compose u v =>
          rw [wc u v, selectedV799RawWeightArrow];
          rfl
  | preId _ _ =>
      simp only [selectedV799RawWeightArrow, selectedV799Weight]
  | preComp k u v =>
      rw [wc (.pre k u) (.pre k v), selectedV799RawWeightArrow];
      simp only [selectedV799Weight]
  | preContext _ _ ih =>
      simp only [selectedV799PreInvariant]; exact ih
  | postId _ _ =>
      simp only [selectedV799RawWeightArrow, selectedV799Weight]
  | postComp k u v =>
      rw [wc (.post u k) (.post v k), selectedV799RawWeightArrow];
      simp only [selectedV799Weight]
  | postContext _ _ ih =>
      simp only [selectedV799PostInvariant]; exact ih
  | leftId _ _ =>
      simp only [selectedV799RawWeightArrow, selectedV799Weight]
  | leftComp beta₀ u v =>
      rw [wc (.vcomp u (.refl beta₀)) (.vcomp v (.refl beta₀)), selectedV799RawWeightArrow];
      rfl
  | leftContext _ _ _ =>
      simp only [selectedV799LeftInvariant]
  | rightId _ _ =>
      simp only [selectedV799RawWeightArrow, selectedV799Weight]
  | rightComp alpha₀ u v =>
      rw [wc (.vcomp (.refl alpha₀) u) (.vcomp (.refl alpha₀) v), selectedV799RawWeightArrow];
      rfl
  | rightContext _ _ _ =>
      simp only [selectedV799RightInvariant]
  | splitLR u v =>
      rw [wc (.vcomp u (.refl _)) (.vcomp (.refl _) v), selectedV799RawWeightArrow];
      rfl
  | splitRL u v =>
      rw [wc (.vcomp (.refl _) v) (.vcomp u (.refl _)), selectedV799RawWeightArrow];
      rfl

def selectedV799Observer {r s : Rte} (f g : Tri r s) :
    S f g ⥤ SingleObj (Multiplicative Nat)ᵐᵒᵖ :=
  Kuu.descend _ (selectedV799RawWeight f g) (selectedV799WeightRespects f g)

theorem selectedV799ObserverStep {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV799Observer f g).map (step w) =
      MulOpposite.op (Multiplicative.ofAdd (selectedV799Weight w)) := by
  change (selectedV799RawWeight f g).map (arr w) = _
  exact selectedV799RawWeightArrow w

def selectedV799Charge {r s : Rte} (f g : Tri r s)
    {X Y : S f g} (w : X ⟶ Y) : Nat :=
  Multiplicative.toAdd (MulOpposite.unop ((selectedV799Observer f g).map w))

theorem selectedV799ChargeId {r s : Rte} (f g : Tri r s) (X : S f g) :
    selectedV799Charge f g (𝟙 X) = 0 := by
  unfold selectedV799Charge
  rw [(selectedV799Observer f g).map_id]; rfl

theorem selectedV799ChargeComp {r s : Rte} (f g : Tri r s)
    {X Y Z : S f g} (u : X ⟶ Y) (v : Y ⟶ Z) :
    selectedV799Charge f g (u ≫ v) =
      selectedV799Charge f g u + selectedV799Charge f g v := by
  unfold selectedV799Charge
  rw [(selectedV799Observer f g).map_comp]; rfl

theorem selectedV799ChargeStep {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    selectedV799Charge f g (step w) = selectedV799Weight w := by
  unfold selectedV799Charge
  rw [selectedV799ObserverStep]; rfl

theorem selectedV799Left {r s : Rte} (f g : Tri r s) {h : Tri r s}
    (b₀ : Four g h) {X Y : S f g} (w : X ⟶ Y) :
    selectedV799Charge f h ((selectedV675Left f g b₀).map w) = 0 := by
  let F := selectedV675Left f g b₀
  refine selectedV676Induction f g
    (fun {_ _} u => selectedV799Charge f h (F.map u) = 0)
    ?_ ?_ ?_ w
  · intro T
    rw [F.map_id, selectedV799ChargeId]
  · intro T U V u v hu hv
    rw [F.map_comp, selectedV799ChargeComp, hu, hv]
  · intro alpha beta u
    rw [selectedV675LeftStep f g b₀ u, selectedV799ChargeStep]
    rfl

theorem selectedV799Right {r s : Rte} {f g : Tri r s}
    (a₀ : Four f g) (h : Tri r s) {X Y : S g h} (w : X ⟶ Y) :
    selectedV799Charge f h ((selectedV675Right a₀ h).map w) = 0 := by
  let F := selectedV675Right a₀ h
  refine selectedV676Induction g h
    (fun {_ _} u => selectedV799Charge f h (F.map u) = 0)
    ?_ ?_ ?_ w
  · intro T
    rw [F.map_id, selectedV799ChargeId]
  · intro T U V u v hu hv
    rw [F.map_comp, selectedV799ChargeComp, hu, hv]
  · intro alpha beta u
    rw [selectedV675RightStep a₀ h u, selectedV799ChargeStep]
    rfl


def selectedV799Pad {r s : Rte} {f g : Tri r s} (x : Four f g) : Nat → Five x x
  | 0 => .refl x
  | n + 1 => .trans (selectedV799Pad x n) (.symm (.refl x))

theorem selectedV799PadWeight {r s : Rte} {f g : Tri r s} (x : Four f g) (n : Nat) :
    selectedV676Weight (selectedV799Pad x n) = n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change selectedV676Weight (selectedV799Pad x n) + 1 = n + 1
    rw [ih]

theorem selectedV799Five {r s : Rte} {f g h k : Tri r s}
    (x : Four f g) (y : Four g h) (z : Four h k) (n : Nat) :
    ∃ w : Five (.trans x (.trans y z)) (.trans (.trans x y) z),
      selectedV677Weight _ _ (step w) = n + 3 := by
  refine ⟨.trans (.symm (.vAssoc x y z)) (selectedV799Pad _ (n+2)),?_⟩
  rw [selectedV677WeightStep]
  change 1 + selectedV676Weight (selectedV799Pad (.trans (.trans x y) z) (n+2)) = n + 3
  rw [selectedV799PadWeight]
  omega
end Native
section



variable {a b : Fin 9}
variable {F G H : SelectedV665Receiver a b}
variable {A : SelectedV671Steps F} {B : SelectedV671Steps G}
variable {C : SelectedV671Steps H} {q : SelectedV623Flag}

variable {W W' : SelectedV685Local A B q} {V V' : SelectedV685Local B C q}



theorem selectedV799Invariant (u : W ⟶ W') (g : SelectedV658Generator) :
    selectedV799Charge _ _ (selectedV685Square W g) =
    selectedV799Charge _ _ (selectedV685Square W' g) := by
  have h := congrArg (fun k => selectedV799Charge _ _ k) (u.comm g)
  simp only [selectedV685Incoming,selectedV685Outgoing,selectedV799ChargeComp,
    selectedV799Left,selectedV799Right,Nat.zero_add,Nat.add_zero] at h
  exact h

theorem selectedV799Root (X : SelectedV685Local A B q) (Y : SelectedV685Local B C q)
    (g : SelectedV658Generator) :
    selectedV799Charge _ _ (selectedV685Square (selectedV687Paste X Y) g) =
      Nat.pair (selectedV799Code (X.raw g.1)) (selectedV799Code (Y.raw g.2.1)) + 1 := by
  unfold selectedV685Square
  rw [selectedV799ChargeStep]
  simp only [selectedV687Paste,selectedV799Weight,Nat.zero_add,Nat.add_zero]

variable {I : SelectedV665Receiver a b} {D : SelectedV671Steps I}

theorem selectedV799Read (X : SelectedV685Local A B q) (Y : SelectedV685Local B C q)
    (U : SelectedV685Local A D q) (V : SelectedV685Local D C q)
    (u : selectedV687Paste X Y ⟶ selectedV687Paste U V) (g : SelectedV658Generator) :
    selectedV799Code ((selectedV687Paste X Y).raw g.1) =
      selectedV799Code ((selectedV687Paste U V).raw g.1) := by
  have k := selectedV799Invariant u g
  have l := selectedV799Invariant u (selectedV685Reverse g)
  rw [selectedV799Root,selectedV799Root] at k l
  have x := (Nat.pair_eq_pair.mp (Nat.succ.inj k)).1
  have y : selectedV799Code (Y.raw g.1) = selectedV799Code (V.raw g.1) :=
    (Nat.pair_eq_pair.mp (Nat.succ.inj l)).2
  simp only [selectedV687Paste,selectedV799Code,x,y]

theorem selectedV799NoReverse (X : SelectedV685Local A B q) (Y : SelectedV685Local B C q)
    (Z : SelectedV685Local C D q) :
    ¬ Nonempty (selectedV687Paste X (selectedV687Paste Y Z) ⟶
      selectedV687Paste (selectedV687Paste X Y) Z) := by
  rintro ⟨u⟩
  obtain ⟨g⟩ : Nonempty SelectedV658Generator :=
    Fintype.card_pos_iff.mp (by rw [selectedV658GeneratorCount]; decide)
  have k := selectedV799Invariant u g
  rw [selectedV799Root,selectedV799Root] at k
  have x := (Nat.pair_eq_pair.mp (Nat.succ.inj k)).1
  simp only [selectedV687Paste,selectedV799Code] at x
  have m := Nat.left_le_pair (selectedV799Code (X.raw g.1)) (selectedV799Code (Y.raw g.1))
  omega

theorem selectedV799Point (X : SelectedV685Local A B q) (Y : SelectedV685Local B C q)
    (Z : SelectedV685Local C D q) (g : SelectedV658Generator) :
    ∃ w : NativeV621Five ((selectedV687Paste X (selectedV687Paste Y Z)).raw g.1)
        ((selectedV687Paste (selectedV687Paste X Y) Z).raw g.1),
      selectedV677Weight _ _ (selectedV675Step w) = selectedV685SquareWeight Y g + 3 :=
  selectedV799Five (X.raw g.1) (Y.raw g.1) (Z.raw g.1) _
end

section
variable {α : Type}
inductive SelectedV799Tree (α : Type) where
  | tip (x : α)
  | fork (l r : SelectedV799Tree α)

local notation "T₁" => SelectedV799Tree α
def selectedV799List : T₁ → List α
  | .tip x => [x]
  | .fork l r => selectedV799List l ++ selectedV799List r

def selectedV799Number (f : α → Nat) : T₁ → Nat
  | .tip x => f x
  | .fork l r => Nat.pair (selectedV799Number f l) (selectedV799Number f r) + 1

theorem selectedV799First (f : α → Nat) (t : T₁) (x : α) (a b : List α)
    (h : selectedV799List t ++ a = x :: b) : f x ≤ selectedV799Number f t := by
  induction t generalizing a with
  | tip y =>
    have e : y = x := (List.cons.inj h).1
    subst y
    exact Nat.le_refl _
  | fork l r ih _ =>
    simp only [selectedV799List,List.append_assoc] at h
    exact le_trans (ih _ h) (Nat.le_succ_of_le (Nat.left_le_pair _ _))

theorem selectedV799Prefix (f : α → Nat) (t u : T₁) (a b : List α)
    (h : selectedV799List t ++ a = selectedV799List u ++ b)
    (k : selectedV799Number f t = selectedV799Number f u) : t = u ∧ a = b := by
  induction t generalizing u a b with
  | tip x =>
    cases u with
    | tip y =>
      change x :: a = y :: b at h
      obtain ⟨rfl,rfl⟩ := List.cons.inj h
      exact ⟨rfl,rfl⟩
    | fork l r =>
      simp only [selectedV799List,List.append_assoc] at h
      have z := selectedV799First f l x _ a h.symm
      simp only [selectedV799Number] at k
      have m := Nat.left_le_pair (selectedV799Number f l) (selectedV799Number f r)
      omega
  | fork l r ih jh =>
    cases u with
    | tip y =>
      simp only [selectedV799List,List.append_assoc] at h
      have z := selectedV799First f l y _ b h
      simp only [selectedV799Number] at k
      have m := Nat.left_le_pair (selectedV799Number f l) (selectedV799Number f r)
      omega
    | fork v w =>
      simp only [selectedV799List,List.append_assoc] at h
      simp only [selectedV799Number] at k
      obtain ⟨i,j⟩ := Nat.pair_eq_pair.mp (Nat.succ.inj k)
      obtain ⟨rfl,h'⟩ := ih v _ _ h i
      obtain ⟨rfl,p⟩ := jh w _ _ h' j
      exact ⟨rfl,p⟩
end

section
variable {a b : Fin 9}
local notation "V₁" => SelectedV688Vertex a b
local notation "H₁" => selectedV688GlobalH
abbrev SelectedV799Letter (a b : Fin 9) :=
  Σ A : SelectedV688Vertex a b, Σ B : SelectedV688Vertex a b, H₁ A B
local notation "L₁" => SelectedV799Letter a b
local notation "T₁" => SelectedV799Tree (SelectedV799Letter a b)

inductive SelectedV799Eval : T₁ → L₁ → Prop where
  | tip (x : L₁) : SelectedV799Eval (.tip x) x
  | fork {l r : T₁} {A B C : V₁} {X : H₁ A B} {Y : H₁ B C} :
      SelectedV799Eval l ⟨A,B,X⟩ → SelectedV799Eval r ⟨B,C,Y⟩ →
      SelectedV799Eval (.fork l r) ⟨A,C,selectedV687GlobalPaste X Y⟩

def selectedV799Join (x y : L₁) : Option L₁ := by
  classical
  exact if h : x.2.1 = y.1 then
    some ⟨x.1,y.2.1,selectedV687GlobalPaste x.2.2 (h.symm ▸ y.2.2 : H₁ x.2.1 y.2.1)⟩
    else none

def selectedV799Run : T₁ → Option L₁
  | .tip x => some x
  | .fork l r => (selectedV799Run l).bind fun x =>
      (selectedV799Run r).bind fun y => selectedV799Join x y

theorem selectedV799Sound {t : T₁} {x : L₁} (p : SelectedV799Eval t x) :
    selectedV799Run t = some x := by
  induction p with
  | tip => rfl
  | fork _ _ ih jh =>
    rw [selectedV799Run,ih,jh]
    simp [selectedV799Join]

def selectedV799At (q : SelectedV623Flag) (g : SelectedV658Generator) (x : L₁) :=
  selectedV799Code ((x.2.2 q).raw g.1)

theorem selectedV799Decode (q : SelectedV623Flag) (g : SelectedV658Generator)
    {t : T₁} {x : L₁} (p : SelectedV799Eval t x) :
    selectedV799Number (selectedV799At q g) t = selectedV799At q g x := by
  induction p with
  | tip => rfl
  | fork _ _ ih jh =>
    rw [selectedV799Number,ih,jh]
    rfl

theorem selectedV799Long (t : T₁) : 0 < (selectedV799List t).length := by
  induction t with
  | tip => exact Nat.zero_lt_succ _
  | fork l r ih jh =>
    rw [selectedV799List,List.length_append]
    omega

variable {A B C D : SelectedV688Vertex a b}

theorem selectedV799Rigid {t u : T₁} {X Y : H₁ A B}
    (p : SelectedV799Eval t ⟨A,B,X⟩) (r : SelectedV799Eval u ⟨A,B,Y⟩)
    (h : selectedV799List t = selectedV799List u) (w : X ⟶ Y) : t = u := by
  obtain ⟨q⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  obtain ⟨g⟩ : Nonempty SelectedV658Generator :=
    Fintype.card_pos_iff.mp (by rw [selectedV658GeneratorCount]; decide)
  refine (selectedV799Prefix (selectedV799At q g) t u [] [] (by rw [h]) ?_).1
  rw [selectedV799Decode q g p,selectedV799Decode q g r]
  cases p with
  | tip =>
    cases r with
    | tip =>
      exact congrArg (selectedV799At q g) (List.cons.inj h).1
    | @fork l m _ _ _ _ _ _ _ =>
      have v := congrArg List.length h
      simp only [selectedV799List,List.length_append,List.length_cons,List.length_nil] at v
      have i := selectedV799Long l
      have j := selectedV799Long m
      omega
  | @fork l m _ _ _ x y _ _ =>
    cases r with
    | tip =>
      have v := congrArg List.length h
      simp only [selectedV799List,List.length_append,List.length_cons,List.length_nil] at v
      have i := selectedV799Long l
      have j := selectedV799Long m
      omega
    | @fork _ _ _ _ _ z v _ _ =>
      exact selectedV799Read (x q) (y q) (z q) (v q) (w q) g

theorem selectedV799Classification {t u : T₁} {X Y : H₁ A B}
    (p : SelectedV799Eval t ⟨A,B,X⟩) (r : SelectedV799Eval u ⟨A,B,Y⟩)
    (h : selectedV799List t = selectedV799List u) :
    Nonempty (X ⟶ Y) ↔ t = u := by
  constructor
  · exact fun ⟨w⟩ => selectedV799Rigid p r h w
  · rintro rfl
    have e := Option.some.inj ((selectedV799Sound p).symm.trans (selectedV799Sound r))
    have k : X = Y := eq_of_heq (Sigma.mk.inj (eq_of_heq (Sigma.mk.inj e).2)).2
    subst Y
    exact ⟨𝟙 _⟩

theorem selectedV799Descent {t u : T₁} {X Y : H₁ A B}
    (p : SelectedV799Eval t ⟨A,B,X⟩) (r : SelectedV799Eval u ⟨A,B,Y⟩)
    (h : selectedV799List t = selectedV799List u) :
    (∃ l, selectedV708Compatible A B ((selectedV688GlobalSingle A B).obj X)
      ((selectedV688GlobalSingle A B).obj Y) l) ↔ t = u := by
  rw [← selectedV799Classification p r h,
    ← selectedV688SingleNonempty H₁ (PUnit.unit : A ⟶ B) X Y]
  constructor
  · rintro ⟨l,k⟩
    obtain ⟨w,_,_⟩ := (selectedV708Unique A B _ _ l).mp k
    exact ⟨w⟩
  · rintro ⟨w⟩
    exact ⟨_,selectedV708Necessary A B _ _ w⟩

theorem selectedV799Both (X : H₁ A B) (Y : H₁ B C) (Z : H₁ C D) :
    (¬ Nonempty (selectedV687GlobalPaste (selectedV687GlobalPaste X Y) Z ⟶
      selectedV687GlobalPaste X (selectedV687GlobalPaste Y Z))) ∧
    (¬ Nonempty (selectedV687GlobalPaste X (selectedV687GlobalPaste Y Z) ⟶
      selectedV687GlobalPaste (selectedV687GlobalPaste X Y) Z)) := by
  refine ⟨selectedV798NoAssociator X Y Z,?_⟩
  rintro ⟨u⟩
  obtain ⟨q⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  exact selectedV799NoReverse (X q) (Y q) (Z q) ⟨u q⟩

def SelectedV799Pentagon {P Q R S T : H₁ A B} (i : P ⟶ Q) (j : Q ⟶ R) (k : R ⟶ S)
    (m : P ⟶ T) (n : T ⟶ S) : Prop := i ≫ j ≫ k = m ≫ n

theorem selectedV799PentagonIff {t u v w z : T₁} {P Q R S T : H₁ A B}
    (p : SelectedV799Eval t ⟨A,B,P⟩) (q : SelectedV799Eval u ⟨A,B,Q⟩)
    (r : SelectedV799Eval v ⟨A,B,R⟩) (s : SelectedV799Eval w ⟨A,B,S⟩)
    (d : SelectedV799Eval z ⟨A,B,T⟩)
    (hu : selectedV799List t = selectedV799List u)
    (hv : selectedV799List t = selectedV799List v)
    (hw : selectedV799List t = selectedV799List w)
    (hz : selectedV799List t = selectedV799List z) :
    (∃ i : P ⟶ Q, ∃ j : Q ⟶ R, ∃ k : R ⟶ S, ∃ m : P ⟶ T, ∃ n : T ⟶ S,
      SelectedV799Pentagon i j k m n) ↔ t = u ∧ t = v ∧ t = w ∧ t = z := by
  constructor
  · rintro ⟨i,j,k,m,_,_⟩
    exact ⟨selectedV799Rigid p q hu i,selectedV799Rigid p r hv (i ≫ j),
      selectedV799Rigid p s hw (i ≫ j ≫ k),selectedV799Rigid p d hz m⟩
  · rintro ⟨rfl,rfl,rfl,rfl⟩
    have same : ∀ {X : H₁ A B}, SelectedV799Eval t ⟨A,B,X⟩ → P = X := by
      intro X e
      have a₁ := Option.some.inj ((selectedV799Sound p).symm.trans (selectedV799Sound e))
      exact eq_of_heq (Sigma.mk.inj (eq_of_heq (Sigma.mk.inj a₁).2)).2
    have eqQ := same (X := Q) q
    have eqR := same (X := R) r
    have eqS := same (X := S) s
    have eqT := same (X := T) d
    subst Q R S T
    exact ⟨𝟙 _,𝟙 _,𝟙 _,𝟙 _,𝟙 _,by simp [SelectedV799Pentagon]⟩
end

open KUOS.Architecture.QiC60SharedEdgeV797
section
variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
variable {J K : Type} [Category.{0} J] [Category.{0} K]
local notation "P₁" => SelectedV688Space selectedV688GlobalH
local notation "π₁" => selectedV706Project A B
local notation "T₁" => SelectedV799Tree (SelectedV799Letter a b)
variable (F G : J ⥤ (K ⥤ P₁ A B))

def SelectedV799Presentation (T : J → K → T₁) : Prop :=
  ∀ i j, ∃ X : selectedV688GlobalH A B, SelectedV799Eval (T i j) ⟨A,B,X⟩ ∧
    (F.obj i).obj j = (selectedV688GlobalSingle A B).obj X

theorem selectedV799Obstruction {T U : J → K → T₁}
    (p : SelectedV799Presentation F T) (r : SelectedV799Presentation G U)
    (h : ∀ i j, selectedV799List (T i j) = selectedV799List (U i j))
    (m : F ⟶ G) (i : J) (j : K) : T i j = U i j := by
  obtain ⟨X,hX,eX⟩ := p i j
  obtain ⟨Y,hY,eY⟩ := r i j
  have k := (m.app i).app j
  rw [eX,eY] at k
  exact (selectedV799Classification hX hY (h i j)).mp
    ((selectedV688SingleNonempty selectedV688GlobalH (PUnit.unit : A ⟶ B) X Y).mp ⟨k⟩)

theorem selectedV799Higher {T U : J → K → T₁}
    (p : SelectedV799Presentation F T) (r : SelectedV799Presentation G U)
    (h : ∀ i j, selectedV799List (T i j) = selectedV799List (U i j))
    (l : selectedV797Family F G) :
    (∃! m : F ⟶ G, ∀ i j s, (π₁ s).map ((m.app i).app j) = l i j s) ↔
      (∀ i j, T i j = U i j) ∧ selectedV797Compatible F G l := by
  constructor
  · intro k
    have hc := (selectedV797Modification F G l).mpr k
    obtain ⟨m,_,_⟩ := k
    exact ⟨selectedV799Obstruction F G p r h m,hc⟩
  · exact fun k => (selectedV797Modification F G l).mp k.2

theorem selectedV799HigherPentagon {H M N : J ⥤ (K ⥤ P₁ A B)}
    (u : F ⟶ G) (v : G ⟶ H) (w : H ⟶ M) (x : F ⟶ N) (y : N ⟶ M) :
    u ≫ v ≫ w = x ≫ y ↔ ∀ i j s,
      (π₁ s).map ((u.app i).app j) ≫ (π₁ s).map ((v.app i).app j) ≫
      (π₁ s).map ((w.app i).app j) =
      (π₁ s).map ((x.app i).app j) ≫ (π₁ s).map ((y.app i).app j) := by
  rw [selectedV798Joint]
  simp only [NatTrans.comp_app,Functor.map_comp]
end

#print axioms selectedV799Code
#print axioms selectedV799Weight
#print axioms selectedV799WeightPref
#print axioms selectedV799RawWeight
#print axioms selectedV799RawWeightArrow
#print axioms selectedV799RawInvariant
#print axioms selectedV799PreInvariant
#print axioms selectedV799PostInvariant
#print axioms selectedV799LeftInvariant
#print axioms selectedV799RightInvariant
#print axioms selectedV799WeightRespects
#print axioms selectedV799Observer
#print axioms selectedV799ObserverStep
#print axioms selectedV799Charge
#print axioms selectedV799ChargeId
#print axioms selectedV799ChargeComp
#print axioms selectedV799ChargeStep
#print axioms selectedV799Left
#print axioms selectedV799Right
#print axioms selectedV799Pad
#print axioms selectedV799PadWeight
#print axioms selectedV799Five
#print axioms selectedV799Invariant
#print axioms selectedV799Root
#print axioms selectedV799Read
#print axioms selectedV799NoReverse
#print axioms selectedV799Point
#print axioms SelectedV799Tree
#print axioms selectedV799List
#print axioms selectedV799Number
#print axioms selectedV799First
#print axioms selectedV799Prefix
#print axioms SelectedV799Letter
#print axioms SelectedV799Eval
#print axioms selectedV799Join
#print axioms selectedV799Run
#print axioms selectedV799Sound
#print axioms selectedV799At
#print axioms selectedV799Decode
#print axioms selectedV799Long
#print axioms selectedV799Rigid
#print axioms selectedV799Classification
#print axioms selectedV799Descent
#print axioms selectedV799Both
#print axioms SelectedV799Pentagon
#print axioms selectedV799PentagonIff
#print axioms SelectedV799Presentation
#print axioms selectedV799Obstruction
#print axioms selectedV799Higher
#print axioms selectedV799HigherPentagon
end
end KUOS.Architecture.QiC60SharedEdgeV799
