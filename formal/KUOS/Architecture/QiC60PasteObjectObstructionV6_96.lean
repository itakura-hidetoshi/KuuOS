import KUOS.Architecture.QiC60OuterLeftPasteObstructionV6_95

/-! Second-level charge detects an object-level obstruction to paste.
Adapted from v6.76, v6.77 and v6.95. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV696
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

def selectedV696Weight {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) : Nat :=
  match w with
  | .refl _ => 0
  | .trans u v => selectedV696Weight u + selectedV696Weight v
  | .vcomp u v => selectedV695Weight u + selectedV695Weight v
  | .pre _ u => selectedV696Weight u
  | .post u _ => selectedV696Weight u
  | _ => 1
termination_by structural w

def selectedV696WeightPref {r s : Rte} (f g : Tri r s) :
    Obj f g ⥤q SingleObj (Multiplicative Nat)ᵐᵒᵖ where
  obj _ := SingleObj.star _
  map w := MulOpposite.op (Multiplicative.ofAdd (selectedV696Weight w))

def selectedV696RawWeight {r s : Rte} (f g : Tri r s) :
    Kuu.Raw (Obj f g) ⥤ SingleObj (Multiplicative Nat)ᵐᵒᵖ :=
  Paths.lift (selectedV696WeightPref f g)

theorem selectedV696RawWeightArrow {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV696RawWeight f g).map (arr w) =
      MulOpposite.op (Multiplicative.ofAdd (selectedV696Weight w)) :=
  Paths.lift_toPath (selectedV696WeightPref f g) w

/-- Extend an equality on generators to every raw path. -/
theorem selectedV696RawInvariant {r s t u : Rte} {f g : Tri r s} {k l : Tri t u}
    (F : Kuu.Raw (Obj f g) ⥤ Kuu.Raw (Obj k l))
    (he : ∀ {alpha beta : Four f g} (w : Five alpha beta),
      (selectedV696RawWeight k l).map (F.map (arr w)) =
        (selectedV696RawWeight f g).map (arr w)) :
    ∀ {X Y : Obj f g} (w : Quiver.Path X Y),
      (selectedV696RawWeight k l).map (F.map w) = (selectedV696RawWeight f g).map w := by
  refine Paths.induction (fun {_ _} w =>
    (selectedV696RawWeight k l).map (F.map w) = (selectedV696RawWeight f g).map w) ?_ ?_
  · intro X
    simp only [F.map_id, (selectedV696RawWeight k l).map_id,
      (selectedV696RawWeight f g).map_id]; rfl
  · intro X Y Z w v ih
    change (selectedV696RawWeight k l).map (F.map (w ≫ arr v)) =
      (selectedV696RawWeight f g).map (w ≫ arr v)
    have hv := he (alpha := Y.val) (beta := Z.val) v
    rw [F.map_comp, (selectedV696RawWeight k l).map_comp,
      (selectedV696RawWeight f g).map_comp, ih]
    exact congrArg (fun z => (selectedV696RawWeight f g).map w ≫ z) hv

theorem selectedV696PreInvariant {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV696RawWeight (.trans k f) (.trans k g)).map ((selectedV675PreRaw k f g).map l) =
      (selectedV696RawWeight f g).map l := by
  apply selectedV696RawInvariant
  intro alpha beta w
  rw [show (selectedV675PreRaw k f g).map (arr w) = arr (.pre k w) from
    Paths.lift_toPath (selectedV675PrePref k f g) w]
  have hl := selectedV696RawWeightArrow (f := .trans k f) (g := .trans k g) (.pre k w)
  have hr := selectedV696RawWeightArrow (f := f) (g := g) w
  have heq : selectedV696Weight (.pre k w) = selectedV696Weight w := rfl
  exact hl.trans ((congrArg (fun n : Nat => MulOpposite.op (Multiplicative.ofAdd n)) heq).trans hr.symm)

theorem selectedV696PostInvariant {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV696RawWeight (.trans f k) (.trans g k)).map ((selectedV675PostRaw f g k).map l) =
      (selectedV696RawWeight f g).map l := by
  apply selectedV696RawInvariant
  intro alpha beta w
  rw [show (selectedV675PostRaw f g k).map (arr w) = arr (.post w k) from
    Paths.lift_toPath (selectedV675PostPref f g k) w]
  have hl := selectedV696RawWeightArrow (f := .trans f k) (g := .trans g k) (.post w k)
  have hr := selectedV696RawWeightArrow (f := f) (g := g) w
  have heq : selectedV696Weight (.post w k) = selectedV696Weight w := rfl
  exact hl.trans ((congrArg (fun n : Nat => MulOpposite.op (Multiplicative.ofAdd n)) heq).trans hr.symm)

theorem selectedV696RawLeft {r s t u : Rte} {f g : Tri r s} {k l : Tri t u}
    (F : Kuu.Raw (Obj f g) ⥤ Kuu.Raw (Obj k l))
    (he : ∀ {alpha beta : Four f g} (w : Five alpha beta),
      (selectedV696RawWeight k l).map (F.map (arr w)) =
        (selectedV695RawWeight f g).map (arr w)) :
    ∀ {X Y : Obj f g} (w : Quiver.Path X Y),
      (selectedV696RawWeight k l).map (F.map w) = (selectedV695RawWeight f g).map w := by
  refine Paths.induction (fun {_ _} w =>
    (selectedV696RawWeight k l).map (F.map w) = (selectedV695RawWeight f g).map w) ?_ ?_
  · intro X
    simp only [F.map_id, (selectedV696RawWeight k l).map_id,
      (selectedV695RawWeight f g).map_id]; rfl
  · intro X Y Z w v ih
    change (selectedV696RawWeight k l).map (F.map (w ≫ arr v)) =
      (selectedV695RawWeight f g).map (w ≫ arr v)
    have hv := he (alpha := Y.val) (beta := Z.val) v
    rw [F.map_comp, (selectedV696RawWeight k l).map_comp,
      (selectedV695RawWeight f g).map_comp, ih]
    exact congrArg (fun z => (selectedV695RawWeight f g).map w ≫ z) hv

theorem selectedV696LeftInvariant {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV696RawWeight f h).map ((selectedV675LeftRaw f g beta₀).map l) =
      (selectedV695RawWeight f g).map l := by
  apply selectedV696RawLeft
  intro alpha beta w
  rw [show (selectedV675LeftRaw f g beta₀).map (arr w) = arr (.vcomp w (.refl beta₀)) from
    Paths.lift_toPath (selectedV675LeftPref f g beta₀) w]
  have hl := selectedV696RawWeightArrow (f := f) (g := h) (.vcomp w (.refl beta₀))
  have hr := selectedV695RawWeightArrow (f := f) (g := g) w
  have heq : selectedV696Weight (.vcomp w (.refl beta₀)) = selectedV695Weight w := rfl
  exact hl.trans ((congrArg (fun n : Nat => MulOpposite.op (Multiplicative.ofAdd n)) heq).trans hr.symm)

theorem selectedV696RightInvariant {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s)
    {X Y : Obj g h} (l : Quiver.Path X Y) :
    (selectedV696RawWeight f h).map ((selectedV675RightRaw alpha₀ h).map l) =
      (selectedV695RawWeight g h).map l := by
  apply selectedV696RawLeft
  intro alpha beta w
  rw [show (selectedV675RightRaw alpha₀ h).map (arr w) = arr (.vcomp (.refl alpha₀) w) from
    Paths.lift_toPath (selectedV675RightPref alpha₀ h) w]
  have hl := selectedV696RawWeightArrow (f := f) (g := h) (.vcomp (.refl alpha₀) w)
  have hr := selectedV695RawWeightArrow (f := g) (g := h) w
  have heq : selectedV696Weight (.vcomp (.refl alpha₀) w) = selectedV695Weight w := by
    simp only [selectedV696Weight, selectedV695Weight, Nat.zero_add]
  exact hl.trans ((congrArg (fun n : Nat => MulOpposite.op (Multiplicative.ofAdd n)) heq).trans hr.symm)

theorem selectedV696WeightRespects {r s : Rte} (f g : Tri r s) :
    Kuu.Respects (selectedV675Relations f g) (selectedV696RawWeight f g) := by
  have wc : ∀ {r₁ s₁ : Rte} {F G : Tri r₁ s₁}
      {alpha beta gamma : Four F G} (u : Five alpha beta) (v : Five beta gamma),
      (selectedV696RawWeight F G).map ((arr u).comp (arr v)) =
        MulOpposite.op (Multiplicative.ofAdd (selectedV696Weight u + selectedV696Weight v)) := by
    intro r₁ s₁ F G alpha beta gamma u v
    change (selectedV696RawWeight F G).map (arr u ≫ arr v) = _
    rw [(selectedV696RawWeight F G).map_comp,
      selectedV696RawWeightArrow (f := F) (g := G) u,
      selectedV696RawWeightArrow (f := F) (g := G) v]; rfl
  intro X Y l r' e
  induction e with
  | sequential e =>
      cases e with
      | ident alpha =>
          rw [selectedV696RawWeightArrow]
          rfl
      | compose u v =>
          rw [wc u v, selectedV696RawWeightArrow];
          rfl
  | preId _ _ =>
      simp only [selectedV696RawWeightArrow, selectedV696Weight]
  | preComp k u v =>
      rw [wc (.pre k u) (.pre k v), selectedV696RawWeightArrow];
      simp only [selectedV696Weight]
  | preContext _ _ ih =>
      simp only [selectedV696PreInvariant]; exact ih
  | postId _ _ =>
      simp only [selectedV696RawWeightArrow, selectedV696Weight]
  | postComp k u v =>
      rw [wc (.post u k) (.post v k), selectedV696RawWeightArrow];
      simp only [selectedV696Weight]
  | postContext _ _ ih =>
      simp only [selectedV696PostInvariant]; exact ih
  | leftId _ _ =>
      simp only [selectedV696RawWeightArrow, selectedV696Weight, selectedV695Weight]
  | leftComp beta₀ u v =>
      rw [wc (.vcomp u (.refl beta₀)) (.vcomp v (.refl beta₀)), selectedV696RawWeightArrow];
      simp only [selectedV696Weight, selectedV695Weight, Nat.add_zero]
  | leftContext _ e _ =>
      simp only [selectedV696LeftInvariant]; exact selectedV695WeightRespects _ _ _ _ _ _ e
  | rightId _ _ =>
      simp only [selectedV696RawWeightArrow, selectedV696Weight, selectedV695Weight]
  | rightComp alpha₀ u v =>
      rw [wc (.vcomp (.refl alpha₀) u) (.vcomp (.refl alpha₀) v), selectedV696RawWeightArrow];
      simp only [selectedV696Weight, selectedV695Weight, Nat.zero_add]
  | rightContext _ e _ =>
      simp only [selectedV696RightInvariant]; exact selectedV695WeightRespects _ _ _ _ _ _ e
  | splitLR u v =>
      rw [wc (.vcomp u (.refl _)) (.vcomp (.refl _) v), selectedV696RawWeightArrow];
      simp only [selectedV696Weight, selectedV695Weight, Nat.zero_add, Nat.add_zero]
  | splitRL u v =>
      rw [wc (.vcomp (.refl _) v) (.vcomp u (.refl _)), selectedV696RawWeightArrow];
      simp only [selectedV696Weight, selectedV695Weight, Nat.zero_add, Nat.add_zero]
      rw [Nat.add_comm (selectedV695Weight u) (selectedV695Weight v)]

def selectedV696Observer {r s : Rte} (f g : Tri r s) :
    S f g ⥤ SingleObj (Multiplicative Nat)ᵐᵒᵖ :=
  Kuu.descend _ (selectedV696RawWeight f g) (selectedV696WeightRespects f g)

theorem selectedV696ObserverStep {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV696Observer f g).map (step w) =
      MulOpposite.op (Multiplicative.ofAdd (selectedV696Weight w)) := by
  change (selectedV696RawWeight f g).map (arr w) = _
  exact selectedV696RawWeightArrow w

def selectedV696Charge {r s : Rte} (f g : Tri r s)
    {X Y : S f g} (w : X ⟶ Y) : Nat :=
  Multiplicative.toAdd (MulOpposite.unop ((selectedV696Observer f g).map w))

theorem selectedV696ChargeId {r s : Rte} (f g : Tri r s) (X : S f g) :
    selectedV696Charge f g (𝟙 X) = 0 := by
  unfold selectedV696Charge
  rw [(selectedV696Observer f g).map_id]; rfl

theorem selectedV696ChargeComp {r s : Rte} (f g : Tri r s)
    {X Y Z : S f g} (u : X ⟶ Y) (v : Y ⟶ Z) :
    selectedV696Charge f g (u ≫ v) =
      selectedV696Charge f g u + selectedV696Charge f g v := by
  unfold selectedV696Charge
  rw [(selectedV696Observer f g).map_comp]; rfl

theorem selectedV696ChargeStep {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    selectedV696Charge f g (step w) = selectedV696Weight w := by
  unfold selectedV696Charge
  rw [selectedV696ObserverStep]; rfl

theorem selectedV696Left {r s : Rte} (f g : Tri r s) {h : Tri r s}
    (b₀ : Four g h) {X Y : S f g} (w : X ⟶ Y) :
    selectedV696Charge f h ((selectedV675Left f g b₀).map w) =
      selectedV695Charge f g w := by
  let F := selectedV675Left f g b₀
  refine selectedV676Induction f g
    (fun {_ _} u => selectedV696Charge f h (F.map u) = selectedV695Charge f g u)
    ?_ ?_ ?_ w
  · intro T
    rw [F.map_id, selectedV696ChargeId, selectedV695ChargeId]
  · intro T U V u v hu hv
    rw [F.map_comp, selectedV696ChargeComp, selectedV695ChargeComp, hu, hv]
  · intro alpha beta u
    rw [selectedV675LeftStep f g b₀ u, selectedV696ChargeStep, selectedV695ChargeStep]
    rfl

theorem selectedV696Right {r s : Rte} {f g : Tri r s}
    (a₀ : Four f g) (h : Tri r s) {X Y : S g h} (w : X ⟶ Y) :
    selectedV696Charge f h ((selectedV675Right a₀ h).map w) = selectedV695Charge g h w := by
  let F := selectedV675Right a₀ h
  refine selectedV676Induction g h
    (fun {_ _} u => selectedV696Charge f h (F.map u) = selectedV695Charge g h u)
    ?_ ?_ ?_ w
  · intro T
    rw [F.map_id, selectedV696ChargeId, selectedV695ChargeId]
  · intro T U V u v hu hv
    rw [F.map_comp, selectedV696ChargeComp, selectedV695ChargeComp, hu, hv]
  · intro alpha beta u
    rw [selectedV675RightStep a₀ h u, selectedV696ChargeStep, selectedV695ChargeStep]
    exact Nat.zero_add _

end Native



variable {a b : Fin 9}
variable {F G H : SelectedV665Receiver a b}
variable {A : SelectedV671Steps F} {B : SelectedV671Steps G}
variable {C : SelectedV671Steps H} {q : SelectedV623Flag}

variable {W W' : SelectedV685Local A B q} {V V' : SelectedV685Local B C q}


def selectedV696Outer (X : SelectedV685Local A B q) (g : SelectedV658Generator) : Nat :=
  selectedV695Charge _ _ (selectedV685Square X g)

def selectedV696Inner (X : SelectedV685Local A B q) (g : SelectedV658Generator) : Nat :=
  selectedV696Charge _ _ (selectedV685Square X g)

def selectedV696Cycle (X : SelectedV685Local A B q) (g : SelectedV658Generator) : Nat :=
  selectedV696Inner X g + selectedV696Inner X (selectedV685Reverse g)

theorem selectedV696Growth (u : W ⟶ W') (g : SelectedV658Generator) :
    selectedV696Outer W g + selectedV685ComponentWeight u g.1 =
      selectedV696Outer W' g := by
  have h := congrArg (fun k => selectedV695Charge _ _ k) (u.comm g)
  simp only [selectedV685Incoming, selectedV685Outgoing, selectedV695ChargeComp,
    selectedV695Left, selectedV695Right, Nat.zero_add] at h
  exact h

theorem selectedV696Balance (u : W ⟶ W') (g : SelectedV658Generator) :
    selectedV696Inner W g + selectedV695Charge _ _ (u.app g.1) =
      selectedV695Charge _ _ (u.app g.2.1) + selectedV696Inner W' g := by
  have h := congrArg (fun k => selectedV696Charge _ _ k) (u.comm g)
  simp only [selectedV685Incoming, selectedV685Outgoing, selectedV696ChargeComp,
    selectedV696Left, selectedV696Right] at h
  exact h

theorem selectedV696Invariant (u : W ⟶ W') (g : SelectedV658Generator) :
    selectedV696Cycle W g = selectedV696Cycle W' g := by
  have h := selectedV696Balance u g
  have k := selectedV696Balance u (selectedV685Reverse g)
  change selectedV696Inner W (selectedV685Reverse g) + selectedV695Charge _ _ (u.app g.2.1) =
    selectedV695Charge _ _ (u.app g.1) + selectedV696Inner W' (selectedV685Reverse g) at k
  unfold selectedV696Cycle
  omega

theorem selectedV696Paste (X : SelectedV685Local A B q) (Y : SelectedV685Local B C q)
    (g : SelectedV658Generator) :
    selectedV696Inner (selectedV687Paste X Y) g =
      selectedV696Outer X g + selectedV696Outer Y g + 3 := by
  unfold selectedV696Inner selectedV696Outer selectedV685Square
  rw [selectedV696ChargeStep, selectedV695ChargeStep, selectedV695ChargeStep]
  simp only [selectedV687Paste, selectedV696Weight, selectedV695Weight]
  omega

theorem selectedV696Delta (u : W ⟶ W') (v : V ⟶ V') (g : SelectedV658Generator) :
    selectedV696Cycle (selectedV687Paste W V) g +
      selectedV685ComponentWeight u g.1 + selectedV685ComponentWeight v g.1 +
      selectedV685ComponentWeight u g.2.1 + selectedV685ComponentWeight v g.2.1 =
    selectedV696Cycle (selectedV687Paste W' V') g := by
  unfold selectedV696Cycle
  simp only [selectedV696Paste, ← selectedV696Growth u, ← selectedV696Growth v]
  change selectedV696Outer W g + selectedV696Outer V g + 3 +
      (selectedV696Outer W (selectedV685Reverse g) + selectedV696Outer V (selectedV685Reverse g) + 3) +
      selectedV685ComponentWeight u g.1 + selectedV685ComponentWeight v g.1 +
      selectedV685ComponentWeight u g.2.1 + selectedV685ComponentWeight v g.2.1 =
    selectedV696Outer W g + selectedV685ComponentWeight u g.1 +
      (selectedV696Outer V g + selectedV685ComponentWeight v g.1) + 3 +
      (selectedV696Outer W (selectedV685Reverse g) + selectedV685ComponentWeight u g.2.1 +
      (selectedV696Outer V (selectedV685Reverse g) + selectedV685ComponentWeight v g.2.1) + 3)
  omega

theorem selectedV696Necessary (u : W ⟶ W') (v : V ⟶ V')
    (h : ∀ g, selectedV696Cycle (selectedV687Paste W V) g =
          selectedV696Cycle (selectedV687Paste W' V') g) :
    SelectedV693Comm u v := by
  have k (e : Edge) : selectedV685ComponentWeight u e = 0 ∧
      selectedV685ComponentWeight v e = 0 := by
    obtain ⟨g, rfl⟩ := selectedV695Coverage e
    have d := selectedV696Delta u v g
    rw [h g] at d
    omega
  exact selectedV694Zero u v (fun e => (k e).1) (fun e => (k e).2)

theorem selectedV696Hom (u : W ⟶ W') (v : V ⟶ V') :
    Nonempty (selectedV687Paste W V ⟶ selectedV687Paste W' V') ↔
      SelectedV693Comm u v := by
  constructor
  · rintro ⟨t⟩
    exact selectedV696Necessary u v (selectedV696Invariant t)
  · intro h
    exact ⟨⟨selectedV687Component u v, h⟩⟩

theorem selectedV696Separated (u : W ⟶ W') (v : V ⟶ V') (h : ¬ SelectedV693Comm u v) :
    (¬ Nonempty (selectedV687Paste W V ⟶ selectedV687Paste W' V')) ∧
    (¬ Nonempty (selectedV687Paste W' V' ⟶ selectedV687Paste W V)) := by
  refine ⟨fun t => h ((selectedV696Hom u v).mp t), ?_⟩
  rintro ⟨t⟩
  exact h (selectedV696Necessary u v (fun g => (selectedV696Invariant t g).symm))

theorem selectedV696NoFunctor (X : SelectedV685Local A B q) (Y : SelectedV685Local B C q)
    (M : (SelectedV685Local A B q × SelectedV685Local B C q) ⥤ SelectedV685Local A C q) :
    ¬ (∀ U T, Nonempty (M.obj (U, T) ≅ selectedV687Paste U T)) := by
  intro h
  obtain ⟨i⟩ := h (selectedV695Before X) Y
  obtain ⟨j⟩ := h (selectedV695After X) Y
  have k := (selectedV695Counterexample X Y).1
  exact (selectedV696Separated (selectedV695Move X) (𝟙 Y) k).1
    ⟨i.inv ≫ M.map ((selectedV695Move X, 𝟙 Y) :
      (selectedV695Before X, Y) ⟶ (selectedV695After X, Y)) ≫ j.hom⟩

theorem selectedV696GlobalNoFunctor (A : SelectedV671Steps F)
    (M : (SelectedV685Global A A × SelectedV685Global A A) ⥤ SelectedV685Global A A) :
    ¬ (∀ U T, Nonempty (M.obj (U, T) ≅ selectedV687GlobalPaste U T)) := by
  intro h
  let Y := selectedV685SelfGlobal A
  let L : SelectedV685Global A A := fun p => selectedV695Before (Y p)
  let R : SelectedV685Global A A := fun p => selectedV695After (Y p)
  let u : L ⟶ R := fun p => selectedV695Move (Y p)
  obtain ⟨i⟩ := h L Y
  obtain ⟨j⟩ := h R Y
  let t : selectedV687GlobalPaste L Y ⟶ selectedV687GlobalPaste R Y :=
    i.inv ≫ M.map ((u, 𝟙 Y) : (L, Y) ⟶ (R, Y)) ≫ j.hom
  have hq : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  obtain ⟨p⟩ := hq
  exact (selectedV696Separated (selectedV695Move (Y p)) (𝟙 (Y p))
    (selectedV695Counterexample (Y p) (Y p)).1).1 ⟨t p⟩

#print axioms selectedV696Weight
#print axioms selectedV696WeightPref
#print axioms selectedV696RawWeight
#print axioms selectedV696RawWeightArrow
#print axioms selectedV696RawInvariant
#print axioms selectedV696PreInvariant
#print axioms selectedV696PostInvariant
#print axioms selectedV696RawLeft
#print axioms selectedV696LeftInvariant
#print axioms selectedV696RightInvariant
#print axioms selectedV696WeightRespects
#print axioms selectedV696Observer
#print axioms selectedV696ObserverStep
#print axioms selectedV696Charge
#print axioms selectedV696ChargeId
#print axioms selectedV696ChargeComp
#print axioms selectedV696ChargeStep
#print axioms selectedV696Left
#print axioms selectedV696Right
#print axioms selectedV696Outer
#print axioms selectedV696Inner
#print axioms selectedV696Cycle
#print axioms selectedV696Growth
#print axioms selectedV696Balance
#print axioms selectedV696Invariant
#print axioms selectedV696Paste
#print axioms selectedV696Delta
#print axioms selectedV696Necessary
#print axioms selectedV696Hom
#print axioms selectedV696Separated
#print axioms selectedV696NoFunctor
#print axioms selectedV696GlobalNoFunctor
end
end KUOS.Architecture.QiC60SharedEdgeV696
