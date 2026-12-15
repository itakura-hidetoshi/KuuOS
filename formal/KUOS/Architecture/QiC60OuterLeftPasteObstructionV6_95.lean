import KUOS.Architecture.QiC60NoninvertiblePasteReductionV6_94

/-! Outer left weight detects a genuine obstruction in the original paste.
Adapted from v6.76 and v6.77. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV695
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

def selectedV695Weight {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) : Nat :=
  match w with
  | .refl _ => 0
  | .trans u v => selectedV695Weight u + selectedV695Weight v
  | .vcomp u _ => selectedV676Weight u
  | .pre _ u => selectedV695Weight u
  | .post u _ => selectedV695Weight u
  | _ => 1
termination_by structural w

def selectedV695WeightPref {r s : Rte} (f g : Tri r s) :
    Obj f g ⥤q SingleObj (Multiplicative Nat)ᵐᵒᵖ where
  obj _ := SingleObj.star _
  map w := MulOpposite.op (Multiplicative.ofAdd (selectedV695Weight w))

def selectedV695RawWeight {r s : Rte} (f g : Tri r s) :
    Kuu.Raw (Obj f g) ⥤ SingleObj (Multiplicative Nat)ᵐᵒᵖ :=
  Paths.lift (selectedV695WeightPref f g)

theorem selectedV695RawWeightArrow {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV695RawWeight f g).map (arr w) =
      MulOpposite.op (Multiplicative.ofAdd (selectedV695Weight w)) :=
  Paths.lift_toPath (selectedV695WeightPref f g) w

/-- Extend an equality on generators to every raw path. -/
theorem selectedV695RawInvariant {r s t u : Rte} {f g : Tri r s} {k l : Tri t u}
    (F : Kuu.Raw (Obj f g) ⥤ Kuu.Raw (Obj k l))
    (he : ∀ {alpha beta : Four f g} (w : Five alpha beta),
      (selectedV695RawWeight k l).map (F.map (arr w)) =
        (selectedV695RawWeight f g).map (arr w)) :
    ∀ {X Y : Obj f g} (w : Quiver.Path X Y),
      (selectedV695RawWeight k l).map (F.map w) = (selectedV695RawWeight f g).map w := by
  refine Paths.induction (fun {_ _} w =>
    (selectedV695RawWeight k l).map (F.map w) = (selectedV695RawWeight f g).map w) ?_ ?_
  · intro X
    simp only [F.map_id, (selectedV695RawWeight k l).map_id,
      (selectedV695RawWeight f g).map_id]; rfl
  · intro X Y Z w v ih
    change (selectedV695RawWeight k l).map (F.map (w ≫ arr v)) =
      (selectedV695RawWeight f g).map (w ≫ arr v)
    have hv := he (alpha := Y.val) (beta := Z.val) v
    rw [F.map_comp, (selectedV695RawWeight k l).map_comp,
      (selectedV695RawWeight f g).map_comp, ih]
    exact congrArg (fun z => (selectedV695RawWeight f g).map w ≫ z) hv

theorem selectedV695PreInvariant {r s t : Rte} (k : Tri r s) (f g : Tri s t)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV695RawWeight (.trans k f) (.trans k g)).map ((selectedV675PreRaw k f g).map l) =
      (selectedV695RawWeight f g).map l := by
  apply selectedV695RawInvariant
  intro alpha beta w
  rw [show (selectedV675PreRaw k f g).map (arr w) = arr (.pre k w) from
    Paths.lift_toPath (selectedV675PrePref k f g) w]
  have hl := selectedV695RawWeightArrow (f := .trans k f) (g := .trans k g) (.pre k w)
  have hr := selectedV695RawWeightArrow (f := f) (g := g) w
  have heq : selectedV695Weight (.pre k w) = selectedV695Weight w := rfl
  exact hl.trans ((congrArg (fun n : Nat => MulOpposite.op (Multiplicative.ofAdd n)) heq).trans hr.symm)

theorem selectedV695PostInvariant {r s t : Rte} (f g : Tri r s) (k : Tri s t)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV695RawWeight (.trans f k) (.trans g k)).map ((selectedV675PostRaw f g k).map l) =
      (selectedV695RawWeight f g).map l := by
  apply selectedV695RawInvariant
  intro alpha beta w
  rw [show (selectedV675PostRaw f g k).map (arr w) = arr (.post w k) from
    Paths.lift_toPath (selectedV675PostPref f g k) w]
  have hl := selectedV695RawWeightArrow (f := .trans f k) (g := .trans g k) (.post w k)
  have hr := selectedV695RawWeightArrow (f := f) (g := g) w
  have heq : selectedV695Weight (.post w k) = selectedV695Weight w := rfl
  exact hl.trans ((congrArg (fun n : Nat => MulOpposite.op (Multiplicative.ofAdd n)) heq).trans hr.symm)

theorem selectedV695RawLeft {r s t u : Rte} {f g : Tri r s} {k l : Tri t u}
    (F : Kuu.Raw (Obj f g) ⥤ Kuu.Raw (Obj k l))
    (he : ∀ {alpha beta : Four f g} (w : Five alpha beta),
      (selectedV695RawWeight k l).map (F.map (arr w)) =
        (selectedV676RawWeight f g).map (arr w)) :
    ∀ {X Y : Obj f g} (w : Quiver.Path X Y),
      (selectedV695RawWeight k l).map (F.map w) = (selectedV676RawWeight f g).map w := by
  refine Paths.induction (fun {_ _} w =>
    (selectedV695RawWeight k l).map (F.map w) = (selectedV676RawWeight f g).map w) ?_ ?_
  · intro X
    simp only [F.map_id, (selectedV695RawWeight k l).map_id,
      (selectedV676RawWeight f g).map_id]; rfl
  · intro X Y Z w v ih
    change (selectedV695RawWeight k l).map (F.map (w ≫ arr v)) =
      (selectedV676RawWeight f g).map (w ≫ arr v)
    have hv := he (alpha := Y.val) (beta := Z.val) v
    rw [F.map_comp, (selectedV695RawWeight k l).map_comp,
      (selectedV676RawWeight f g).map_comp, ih]
    exact congrArg (fun z => (selectedV676RawWeight f g).map w ≫ z) hv

theorem selectedV695LeftInvariant {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h)
    {X Y : Obj f g} (l : Quiver.Path X Y) :
    (selectedV695RawWeight f h).map ((selectedV675LeftRaw f g beta₀).map l) =
      (selectedV676RawWeight f g).map l := by
  apply selectedV695RawLeft
  intro alpha beta w
  rw [show (selectedV675LeftRaw f g beta₀).map (arr w) = arr (.vcomp w (.refl beta₀)) from
    Paths.lift_toPath (selectedV675LeftPref f g beta₀) w]
  have hl := selectedV695RawWeightArrow (f := f) (g := h) (.vcomp w (.refl beta₀))
  have hr := selectedV676RawWeightArrow (f := f) (g := g) w
  have heq : selectedV695Weight (.vcomp w (.refl beta₀)) = selectedV676Weight w := rfl
  exact hl.trans ((congrArg (fun n : Nat => MulOpposite.op (Multiplicative.ofAdd n)) heq).trans hr.symm)

theorem selectedV695RightInvariant {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s)
    {X Y : Obj g h} (l : Quiver.Path X Y) :
    (selectedV695RawWeight f h).map ((selectedV675RightRaw alpha₀ h).map l) =
      MulOpposite.op (Multiplicative.ofAdd (0 : Nat)) := by
  let F := selectedV675RightRaw alpha₀ h
  refine Paths.induction (fun {_ _} w =>
    (selectedV695RawWeight f h).map (F.map w) =
      MulOpposite.op (Multiplicative.ofAdd (0 : Nat))) ?_ ?_ l
  · intro X
    rw [F.map_id, (selectedV695RawWeight f h).map_id]
    rfl
  · intro X Y Z w v ih
    change (selectedV695RawWeight f h).map (F.map (w ≫ arr v)) = _
    rw [F.map_comp, (selectedV695RawWeight f h).map_comp, ih,
      show F.map (arr v) = arr (.vcomp (.refl alpha₀) v) from
        Paths.lift_toPath (selectedV675RightPref alpha₀ h) v,
      selectedV695RawWeightArrow]
    rfl

theorem selectedV695WeightRespects {r s : Rte} (f g : Tri r s) :
    Kuu.Respects (selectedV675Relations f g) (selectedV695RawWeight f g) := by
  have wc : ∀ {r₁ s₁ : Rte} {F G : Tri r₁ s₁}
      {alpha beta gamma : Four F G} (u : Five alpha beta) (v : Five beta gamma),
      (selectedV695RawWeight F G).map ((arr u).comp (arr v)) =
        MulOpposite.op (Multiplicative.ofAdd (selectedV695Weight u + selectedV695Weight v)) := by
    intro r₁ s₁ F G alpha beta gamma u v
    change (selectedV695RawWeight F G).map (arr u ≫ arr v) = _
    rw [(selectedV695RawWeight F G).map_comp,
      selectedV695RawWeightArrow (f := F) (g := G) u,
      selectedV695RawWeightArrow (f := F) (g := G) v]; rfl
  intro X Y l r' e
  induction e with
  | sequential e =>
      cases e with
      | ident alpha =>
          rw [selectedV695RawWeightArrow]
          rfl
      | compose u v =>
          rw [wc u v, selectedV695RawWeightArrow];
          rfl
  | preId _ _ =>
      simp only [selectedV695RawWeightArrow, selectedV695Weight]
  | preComp k u v =>
      rw [wc (.pre k u) (.pre k v), selectedV695RawWeightArrow];
      simp only [selectedV695Weight]
  | preContext _ _ ih =>
      simp only [selectedV695PreInvariant]; exact ih
  | postId _ _ =>
      simp only [selectedV695RawWeightArrow, selectedV695Weight]
  | postComp k u v =>
      rw [wc (.post u k) (.post v k), selectedV695RawWeightArrow];
      simp only [selectedV695Weight]
  | postContext _ _ ih =>
      simp only [selectedV695PostInvariant]; exact ih
  | leftId _ _ =>
      simp only [selectedV695RawWeightArrow, selectedV695Weight, selectedV676Weight]
  | leftComp beta₀ u v =>
      rw [wc (.vcomp u (.refl beta₀)) (.vcomp v (.refl beta₀)), selectedV695RawWeightArrow];
      simp only [selectedV695Weight, selectedV676Weight]
  | leftContext _ e _ =>
      simp only [selectedV695LeftInvariant]; exact selectedV676WeightRespects _ _ _ _ _ _ e
  | rightId _ _ =>
      simp only [selectedV695RawWeightArrow, selectedV695Weight, selectedV676Weight]
  | rightComp alpha₀ u v =>
      rw [wc (.vcomp (.refl alpha₀) u) (.vcomp (.refl alpha₀) v), selectedV695RawWeightArrow];
      rfl
  | rightContext _ _ _ =>
      simp only [selectedV695RightInvariant]
  | splitLR u v =>
      rw [wc (.vcomp u (.refl _)) (.vcomp (.refl _) v), selectedV695RawWeightArrow];
      simp only [selectedV695Weight, selectedV676Weight, Nat.add_zero]
  | splitRL u v =>
      rw [wc (.vcomp (.refl _) v) (.vcomp u (.refl _)), selectedV695RawWeightArrow];
      simp only [selectedV695Weight, selectedV676Weight, Nat.zero_add]

def selectedV695Observer {r s : Rte} (f g : Tri r s) :
    S f g ⥤ SingleObj (Multiplicative Nat)ᵐᵒᵖ :=
  Kuu.descend _ (selectedV695RawWeight f g) (selectedV695WeightRespects f g)

theorem selectedV695ObserverStep {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV695Observer f g).map (step w) =
      MulOpposite.op (Multiplicative.ofAdd (selectedV695Weight w)) := by
  change (selectedV695RawWeight f g).map (arr w) = _
  exact selectedV695RawWeightArrow w

def selectedV695Charge {r s : Rte} (f g : Tri r s)
    {X Y : S f g} (w : X ⟶ Y) : Nat :=
  Multiplicative.toAdd (MulOpposite.unop ((selectedV695Observer f g).map w))

theorem selectedV695ChargeId {r s : Rte} (f g : Tri r s) (X : S f g) :
    selectedV695Charge f g (𝟙 X) = 0 := by
  unfold selectedV695Charge
  rw [(selectedV695Observer f g).map_id]; rfl

theorem selectedV695ChargeComp {r s : Rte} (f g : Tri r s)
    {X Y Z : S f g} (u : X ⟶ Y) (v : Y ⟶ Z) :
    selectedV695Charge f g (u ≫ v) =
      selectedV695Charge f g u + selectedV695Charge f g v := by
  unfold selectedV695Charge
  rw [(selectedV695Observer f g).map_comp]; rfl

theorem selectedV695ChargeStep {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    selectedV695Charge f g (step w) = selectedV695Weight w := by
  unfold selectedV695Charge
  rw [selectedV695ObserverStep]; rfl

theorem selectedV695Left {r s : Rte} (f g : Tri r s) {h : Tri r s}
    (b₀ : Four g h) {X Y : S f g} (w : X ⟶ Y) :
    selectedV695Charge f h ((selectedV675Left f g b₀).map w) =
      selectedV677Weight f g w := by
  let F := selectedV675Left f g b₀
  refine selectedV676Induction f g
    (fun {_ _} u => selectedV695Charge f h (F.map u) = selectedV677Weight f g u)
    ?_ ?_ ?_ w
  · intro T
    rw [F.map_id, selectedV695ChargeId, selectedV677WeightId]
  · intro T U V u v hu hv
    rw [F.map_comp, selectedV695ChargeComp, selectedV677WeightComp, hu, hv]
  · intro alpha beta u
    rw [selectedV675LeftStep f g b₀ u, selectedV695ChargeStep, selectedV677WeightStep]
    rfl

theorem selectedV695Right {r s : Rte} {f g : Tri r s}
    (a₀ : Four f g) (h : Tri r s) {X Y : S g h} (w : X ⟶ Y) :
    selectedV695Charge f h ((selectedV675Right a₀ h).map w) = 0 := by
  let F := selectedV675Right a₀ h
  refine selectedV676Induction g h
    (fun {_ _} u => selectedV695Charge f h (F.map u) = 0)
    ?_ ?_ ?_ w
  · intro T
    rw [F.map_id, selectedV695ChargeId]
  · intro T U V u v hu hv
    rw [F.map_comp, selectedV695ChargeComp, hu, hv]
  · intro alpha beta u
    rw [selectedV675RightStep a₀ h u, selectedV695ChargeStep]
    rfl

end Native



variable {a b : Fin 9}
variable {F G H : SelectedV665Receiver a b}
variable {A : SelectedV671Steps F} {B : SelectedV671Steps G}
variable {C : SelectedV671Steps H} {q : SelectedV623Flag}

variable {W W' : SelectedV685Local A B q} {V V' : SelectedV685Local B C q}


theorem selectedV695Paste (X : SelectedV685Local A B q) (Y : SelectedV685Local B C q)
    (g : SelectedV658Generator) :
    selectedV695Charge _ _ (selectedV685Square (selectedV687Paste X Y) g) =
      selectedV685SquareWeight X g + 3 := by
  unfold selectedV685Square
  rw [selectedV695ChargeStep]
  simp only [selectedV687Paste, selectedV695Weight, selectedV676Weight, selectedV685SquareWeight]
  omega

theorem selectedV695Component (u : W ⟶ W') (v : V ⟶ V') (e : Edge) :
    selectedV677Weight _ _ (selectedV687Component u v e) =
      selectedV685ComponentWeight u e + selectedV685ComponentWeight v e :=
  selectedV677BifunctorWeight _ _ _ (u.app e) (v.app e)

theorem selectedV695Boundary (u : W ⟶ W') (v : V ⟶ V') (g : SelectedV658Generator) :
    selectedV695Charge _ _ (selectedV685Square (selectedV687Paste W V) g ≫
        (selectedV685Outgoing F C g q).map (selectedV687Component u v g.1)) =
    selectedV695Charge _ _ ((selectedV685Incoming A H g q).map
        (selectedV687Component u v g.2.1) ≫ selectedV685Square (selectedV687Paste W' V') g)
      + selectedV685ComponentWeight u g.2.1 + selectedV685ComponentWeight v g.1 := by
  rw [selectedV695ChargeComp, selectedV695ChargeComp, selectedV695Paste, selectedV695Paste]
  unfold selectedV685Outgoing selectedV685Incoming
  rw [selectedV695Left, selectedV695Right, selectedV695Component]
  have k := selectedV685Balance u g
  omega

theorem selectedV695Necessary (u : W ⟶ W') (v : V ⟶ V') (h : SelectedV693Comm u v)
    (g : SelectedV658Generator) :
    selectedV685ComponentWeight u g.2.1 = 0 ∧ selectedV685ComponentWeight v g.1 = 0 := by
  have k := selectedV695Boundary u v g
  rw [h g] at k
  omega

open KUOS.F112ActualHistoricalF36F40BridgeP4.GenuineOriginalC60Geometry
open KUOS.DependentOriginationTruncatedIcosahedralEdgesV3_85
open KUOS.DependentOriginationC60PhysicalIncidenceHigherNerveV5_223
open KUOS.DependentOriginationC60KuuActualIncidenceOverlapRefinementV5_260

theorem selectedV695Coverage (e : Edge) : ∃ g : SelectedV658Generator, g.1 = e := by
  have allEdges : ∀ i : Edge, ∃ j : Edge, i ≠ j ∧
      ((edgeEndpoints i).1 = (edgeEndpoints j).1 ∨
       (edgeEndpoints i).1 = (edgeEndpoints j).2) := by decide
  obtain ⟨f, hf, h⟩ := allEdges e
  refine ⟨⟨e, f, ⟨hf, .vertex (edgeEndpoints e).1, ?_, ?_⟩⟩, rfl⟩
  · exact Or.inl (Or.inl rfl)
  · exact Or.inl h

theorem selectedV695Exact (u : W ⟶ W') (v : V ⟶ V') :
    SelectedV693Comm u v ↔
      (∀ e, selectedV685ComponentWeight u e = 0) ∧
      (∀ e, selectedV685ComponentWeight v e = 0) := by
  refine ⟨fun h => ⟨?_, ?_⟩, fun h => selectedV694Zero u v h.1 h.2⟩
  · intro e
    obtain ⟨g, rfl⟩ := selectedV695Coverage e
    exact (selectedV695Necessary u v h (selectedV685Reverse g)).1
  · intro e
    obtain ⟨g, rfl⟩ := selectedV695Coverage e
    exact (selectedV695Necessary u v h g).2

def selectedV695Before (X : SelectedV685Local A B q) : SelectedV685Local A B q where
  raw := X.raw
  squares g := .trans (.vcomp (.refl (A.step g q)) (.symm (.refl (X.raw g.2.1)))) (X.squares g)

def selectedV695After (X : SelectedV685Local A B q) : SelectedV685Local A B q where
  raw := X.raw
  squares g := .trans (X.squares g) (.vcomp (.symm (.refl (X.raw g.1))) (.refl (B.step g q)))

def selectedV695Move (X : SelectedV685Local A B q) :
    selectedV695Before X ⟶ selectedV695After X where
  app e := selectedV675Step (.symm (.refl (X.raw e)))
  comm g := by
    simp only [selectedV685Square, selectedV695Before, selectedV695After,
      selectedV685Incoming, selectedV685Outgoing, selectedV675Comp,
      selectedV675LeftStep, selectedV675RightStep, Category.assoc]

theorem selectedV695MoveWeight (X : SelectedV685Local A B q) (e : Edge) :
    selectedV685ComponentWeight (selectedV695Move X) e = 1 :=
  selectedV677WeightStep (.symm (.refl (X.raw e)))

theorem selectedV695Counterexample (X : SelectedV685Local A B q)
    (Y : SelectedV685Local B C q) :
    (¬ SelectedV693Comm (selectedV695Move X) (𝟙 Y)) ∧
    (¬ SelectedV693Comm (𝟙 X) (selectedV695Move Y)) := by
  have hg : Nonempty SelectedV658Generator :=
    Fintype.card_pos_iff.mp (by rw [selectedV658GeneratorCount]; decide)
  obtain ⟨g⟩ := hg
  constructor
  · intro h
    have k := (selectedV695Necessary _ _ h g).1
    rw [selectedV695MoveWeight] at k
    contradiction
  · intro h
    have k := (selectedV695Necessary _ _ h g).2
    rw [selectedV695MoveWeight] at k
    contradiction

theorem selectedV695Local :
    SelectedV687PasteCompatible A B C q ↔
      ¬ (Nonempty (SelectedV685Local A B q) ∧ Nonempty (SelectedV685Local B C q)) := by
  constructor
  · rintro h ⟨⟨X⟩, ⟨Y⟩⟩
    exact (selectedV695Counterexample X Y).1 (h (selectedV695Move X) (𝟙 Y))
  · intro h X X' Y Y' u v
    exact (h ⟨⟨X⟩, ⟨Y⟩⟩).elim

theorem selectedV695Global :
    SelectedV692Compatible a b ↔ IsEmpty (SelectedV665Receiver a b) := by
  constructor
  · intro h
    refine ⟨fun R => ?_⟩
    let T : SelectedV688Vertex a b := ⟨R, selectedV671StepsOf R⟩
    have hq : Nonempty SelectedV623Flag :=
      Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
    obtain ⟨p⟩ := hq
    let X := selectedV685SelfWitness T.steps p
    exact (selectedV695Local.mp (h T T T p)) ⟨⟨X⟩, ⟨X⟩⟩
  · intro h T
    exact (h.false T.receiver).elim

#print axioms selectedV695Weight
#print axioms selectedV695WeightPref
#print axioms selectedV695RawWeight
#print axioms selectedV695RawWeightArrow
#print axioms selectedV695RawInvariant
#print axioms selectedV695PreInvariant
#print axioms selectedV695PostInvariant
#print axioms selectedV695RawLeft
#print axioms selectedV695LeftInvariant
#print axioms selectedV695RightInvariant
#print axioms selectedV695WeightRespects
#print axioms selectedV695Observer
#print axioms selectedV695ObserverStep
#print axioms selectedV695Charge
#print axioms selectedV695ChargeId
#print axioms selectedV695ChargeComp
#print axioms selectedV695ChargeStep
#print axioms selectedV695Left
#print axioms selectedV695Right
#print axioms selectedV695Paste
#print axioms selectedV695Component
#print axioms selectedV695Boundary
#print axioms selectedV695Necessary
#print axioms selectedV695Coverage
#print axioms selectedV695Exact
#print axioms selectedV695Before
#print axioms selectedV695After
#print axioms selectedV695Move
#print axioms selectedV695MoveWeight
#print axioms selectedV695Counterexample
#print axioms selectedV695Local
#print axioms selectedV695Global
end
end KUOS.Architecture.QiC60SharedEdgeV695
