import KUOS.Architecture.QiC60StrictKuuEvidenceCoherentTransportV6_71

/-! Qi v6.72 R1 bounded authored candidate, not certified.
Explicit horizontal composition of the actual input four-cell representatives
and type-valued five-cell naturality witnesses. The two middle-four
witnesses and whiskering of the two input squares are retained.
No representative reselection, new relation, or equality of five-cell
proof terms is asserted. All physical generators and flags are retained. -/
namespace KUOS.Architecture.QiC60SharedEdgeV672
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV668
open KUOS.Architecture.QiC60SharedEdgeV671
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
variable {a b c : Fin 9}

/-- Composite generator representatives are built from the INPUT steps. -/
def selectedV672Steps
    {F : SelectedV665Receiver a b} {H : SelectedV665Receiver b c}
    (A : SelectedV671Steps F) (C : SelectedV671Steps H) :
    SelectedV671Steps (selectedV666Receiver F H) where
  step g q := nativeV621Horizontal (A.step g q) (C.step g q)
  sound g q := by
    change nativeV622HorizontalClass (nativeV621Class (A.step g q))
      (nativeV621Class (C.step g q)) =
      nativeV622HorizontalClass
        (F.map (selectedV664Project.map (Quiver.Hom.toPath g.2.2)) q)
        (H.map (selectedV664Project.map (Quiver.Hom.toPath g.2.2)) q)
    rw [A.sound g q, C.sound g q]

theorem selectedV672Step_raw
    {F : SelectedV665Receiver a b} {H : SelectedV665Receiver b c}
    (A : SelectedV671Steps F) (C : SelectedV671Steps H)
    (g : SelectedV658Generator) (q : SelectedV623Flag) :
    (selectedV672Steps A C).step g q =
      nativeV621Horizontal (A.step g q) (C.step g q) := rfl

/-- Three typed stages: inverse middle-four, horizontal congruence by
whiskering and vertically composing the actual input squares, middle-four.
The middle stage is a Type-valued witness, not a chosen inhabitant. -/
def selectedV672Squares
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I}
    (W : SelectedV671Witnessed A B) (V : SelectedV671Witnessed C D) :
    SelectedV671Squares (selectedV672Steps A C) (selectedV672Steps B D)
      (selectedV671HorizontalRaw W.raw V.raw) :=
  fun g q =>
    .trans
      (.symm (nativeV622MiddleFourWitness
        (A.step g q) (W.raw g.2.1 q) (C.step g q) (V.raw g.2.1 q)))
      (.trans
        (.vcomp
          (.post (W.squares g q) (H.obj (selectedV664Project.obj g.1) q).term)
          (.pre (G.obj (selectedV664Project.obj g.2.1) q).term (V.squares g q)))
        (nativeV622MiddleFourWitness
          (W.raw g.1 q) (B.step g q) (V.raw g.1 q) (D.step g q)))

/-- Both the component representatives and generator squares are explicit. -/
def selectedV672Horizontal
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I}
    (W : SelectedV671Witnessed A B) (V : SelectedV671Witnessed C D) :
    SelectedV671Witnessed (selectedV672Steps A C) (selectedV672Steps B D) where
  raw := selectedV671HorizontalRaw W.raw V.raw
  squares := selectedV672Squares W V

theorem selectedV672Horizontal_raw
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I}
    (W : SelectedV671Witnessed A B) (V : SelectedV671Witnessed C D) :
    (selectedV672Horizontal W V).raw = selectedV671HorizontalRaw W.raw V.raw := rfl

theorem selectedV672Lift_horizontal
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I}
    (W : SelectedV671Witnessed A B) (V : SelectedV671Witnessed C D) :
    selectedV671Lift (selectedV672Horizontal W V) =
      selectedV666GlobalHorizontal (selectedV671Lift W) (selectedV671Lift V) := by
  apply (selectedV668FlagReflect _ _).2
  intro e q
  rfl

/-- The former choice-dependent witness and the explicit witness have the
same descent. Their five-cell terms need not be equal. -/
theorem selectedV672SameDescent
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I}
    (W : SelectedV671Witnessed A B) (V : SelectedV671Witnessed C D) :
    selectedV671Lift (selectedV672Horizontal W V) =
      selectedV671Lift (selectedV671Horizontal W V) :=
  (selectedV672Lift_horizontal W V).trans (selectedV671Lift_horizontal W V).symm

/-- Explicit middle-four comparison of the two RAW component composites.
This is a five-cell between four-cell terms, not an equation of their
naturality five-cells. -/
def selectedV672Interchange
    {F G K : SelectedV665Receiver a b} {H I L : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G} {E : SelectedV671Steps K}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I} {J : SelectedV671Steps L}
    (W : SelectedV671Witnessed A B) (W' : SelectedV671Witnessed B E)
    (V : SelectedV671Witnessed C D) (V' : SelectedV671Witnessed D J)
    (e : Edge) (q : SelectedV623Flag) :
    NativeV621Five
      ((selectedV672Horizontal (selectedV671Comp W W') (selectedV671Comp V V')).raw e q)
      ((selectedV671Comp (selectedV672Horizontal W V) (selectedV672Horizontal W' V')).raw e q) :=
  nativeV622MiddleFourWitness (W.raw e q) (W'.raw e q) (V.raw e q) (V'.raw e q)

theorem selectedV672Lift_interchange
    {F G K : SelectedV665Receiver a b} {H I L : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G} {E : SelectedV671Steps K}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I} {J : SelectedV671Steps L}
    (W : SelectedV671Witnessed A B) (W' : SelectedV671Witnessed B E)
    (V : SelectedV671Witnessed C D) (V' : SelectedV671Witnessed D J) :
    selectedV671Lift (selectedV672Horizontal (selectedV671Comp W W') (selectedV671Comp V V')) =
      selectedV671Lift (selectedV671Comp (selectedV672Horizontal W V) (selectedV672Horizontal W' V')) :=
  (selectedV671Lift_eq_iff _ _).2 (fun e q => ⟨selectedV672Interchange W W' V V' e q⟩)

#print axioms selectedV672Steps
#print axioms selectedV672Step_raw
#print axioms selectedV672Squares
#print axioms selectedV672Horizontal
#print axioms selectedV672Horizontal_raw
#print axioms selectedV672Lift_horizontal
#print axioms selectedV672SameDescent
#print axioms selectedV672Interchange
#print axioms selectedV672Lift_interchange
end
end KUOS.Architecture.QiC60SharedEdgeV672
