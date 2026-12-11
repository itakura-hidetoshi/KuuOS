import KUOS.Architecture.QiC60StrictLocalGlobalIsomorphismV6_70

/-! Qi v6.71 R1: evidence-coherent strict Kuu transport.
Retain the actual v6.21 four-cell terms and TYPE-valued five-cell
naturality witnesses at all physical generators and flags. The quotient
of parallel four-cells is exactly the existing formal five-cell relation.
Choice of a representative or witness is not raw-term equality or a
geometric filler. No new quotient, relation, or strict 3-category axiom. -/
namespace KUOS.Architecture.QiC60SharedEdgeV671
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV655W
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV667
open KUOS.Architecture.QiC60SharedEdgeV668
open KUOS.Architecture.QiC60SharedEdgeV669
open KUOS.Architecture.QiC60SharedEdgeV670
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
variable {a b c : Fin 9}

abbrev SelectedV671Raw (F G : SelectedV665Receiver a b) :=
  (e : Edge) → (q : SelectedV623Flag) →
    NativeV621Four (F.obj (selectedV664Project.obj e) q).term
      (G.obj (selectedV664Project.obj e) q).term

def selectedV671Class {F G : SelectedV665Receiver a b}
    (r : SelectedV671Raw F G) : SelectedV665Components F G :=
  fun e q => nativeV621Class (r e q)

/-- Preserve chosen representatives of receiver action on actual
SharedSite generators. The source and target flag types are fixed. -/
structure SelectedV671Steps (F : SelectedV665Receiver a b) where
  step : (g : SelectedV658Generator) → (q : SelectedV623Flag) →
    NativeV621Four (F.obj (selectedV664Project.obj g.1) q).term
      (F.obj (selectedV664Project.obj g.2.1) q).term
  sound : ∀ g q, nativeV621Class (step g q) =
    F.map (selectedV664Project.map (Quiver.Hom.toPath g.2.2)) q

def selectedV671StepsOf (F : SelectedV665Receiver a b) : SelectedV671Steps F where
  step g q := (selectedV655WRep (q := q)
    (F.map (selectedV664Project.map (Quiver.Hom.toPath g.2.2)) q)).val
  sound g q := (selectedV655WRep (q := q)
    (F.map (selectedV664Project.map (Quiver.Hom.toPath g.2.2)) q)).property

abbrev SelectedV671Squares {F G : SelectedV665Receiver a b}
    (A : SelectedV671Steps F) (B : SelectedV671Steps G)
    (r : SelectedV671Raw F G) :=
  (g : SelectedV658Generator) → (q : SelectedV623Flag) →
    NativeV621Five (.trans (A.step g q) (r g.2.1 q))
      (.trans (r g.1 q) (B.step g q))

def SelectedV671Coherent {F G : SelectedV665Receiver a b}
    (A : SelectedV671Steps F) (B : SelectedV671Steps G)
    (r : SelectedV671Raw F G) : Prop :=
  ∀ g q, Nonempty (NativeV621Five
    (.trans (A.step g q) (r g.2.1 q))
    (.trans (r g.1 q) (B.step g q)))

theorem selectedV671Natural_iff {F G : SelectedV665Receiver a b}
    (A : SelectedV671Steps F) (B : SelectedV671Steps G)
    (r : SelectedV671Raw F G) :
    SelectedV665GeneratorNatural (selectedV671Class r) ↔
      SelectedV671Coherent A B r := by
  constructor
  · intro h g q
    apply (nativeV621Class_exact _ _).1
    change nativeV622Comp (nativeV621Class (A.step g q))
      (nativeV621Class (r g.2.1 q)) =
      nativeV622Comp (nativeV621Class (r g.1 q)) (nativeV621Class (B.step g q))
    rw [A.sound g q, B.sound g q]
    exact h g q
  · intro h g q
    have k := (nativeV621Class_exact _ _).2 (h g q)
    change nativeV622Comp (nativeV621Class (A.step g q))
      (nativeV621Class (r g.2.1 q)) =
      nativeV622Comp (nativeV621Class (r g.1 q)) (nativeV621Class (B.step g q)) at k
    rw [A.sound g q, B.sound g q] at k
    exact k

/-- Store the raw terms and actual witnesses, not a proof-irrelevant
assertion that naturality holds. -/
structure SelectedV671Witnessed {F G : SelectedV665Receiver a b}
    (A : SelectedV671Steps F) (B : SelectedV671Steps G) where
  raw : SelectedV671Raw F G
  squares : SelectedV671Squares A B raw

def selectedV671OfNatural {F G : SelectedV665Receiver a b}
    (A : SelectedV671Steps F) (B : SelectedV671Steps G)
    (r : SelectedV671Raw F G)
    (h : SelectedV665GeneratorNatural (selectedV671Class r)) :
    SelectedV671Witnessed A B where
  raw := r
  squares g q := Classical.choice ((selectedV671Natural_iff A B r).1 h g q)

def selectedV671Compatible {F G : SelectedV665Receiver a b}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G}
    (W : SelectedV671Witnessed A B) : SelectedV665Compatible F G :=
  ⟨selectedV671Class W.raw,
    (selectedV671Natural_iff A B W.raw).2 (fun g q => ⟨W.squares g q⟩)⟩

def selectedV671Lift {F G : SelectedV665Receiver a b}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G}
    (W : SelectedV671Witnessed A B) : F ⟶ G :=
  selectedV665Lift (selectedV671Compatible W)

theorem selectedV671Lift_app {F G : SelectedV665Receiver a b}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G}
    (W : SelectedV671Witnessed A B) (e : Edge) (q : SelectedV623Flag) :
    (selectedV671Lift W).app (selectedV664Project.obj e) q =
      nativeV621Class (W.raw e q) := rfl

theorem selectedV671Unique_iff {F G : SelectedV665Receiver a b}
    (A : SelectedV671Steps F) (B : SelectedV671Steps G)
    (r : SelectedV671Raw F G) :
    (∃! α : F ⟶ G, ∀ e, α.app (selectedV664Project.obj e) =
      selectedV671Class r e) ↔ Nonempty (SelectedV671Squares A B r) := by
  refine (selectedV665Unique_iff (selectedV671Class r)).trans ((selectedV671Natural_iff A B r).trans ?_)
  constructor
  · intro h
    exact ⟨fun g q => Classical.choice (h g q)⟩
  · rintro ⟨w⟩ g q
    exact ⟨w g q⟩

theorem selectedV671Obstruction {F G : SelectedV665Receiver a b}
    (A : SelectedV671Steps F) (B : SelectedV671Steps G)
    (r : SelectedV671Raw F G) (g : SelectedV658Generator) (q : SelectedV623Flag)
    (h : ¬ Nonempty (NativeV621Five
      (.trans (A.step g q) (r g.2.1 q)) (.trans (r g.1 q) (B.step g q)))) :
    ¬ ∃ α : F ⟶ G, ∀ e, α.app (selectedV664Project.obj e) =
      selectedV671Class r e := by
  apply selectedV665Obstruction
  intro hn
  exact h ((selectedV671Natural_iff A B r).1 hn g q)

/-- Change of representatives is allowed precisely along the old five-cell
relation; equality of lifted comparisons is not raw-term equality. -/
theorem selectedV671Lift_eq_iff {F G : SelectedV665Receiver a b}
    {A A' : SelectedV671Steps F} {B B' : SelectedV671Steps G}
    (W : SelectedV671Witnessed A B) (V : SelectedV671Witnessed A' B') :
    selectedV671Lift W = selectedV671Lift V ↔
      ∀ e q, Nonempty (NativeV621Five (W.raw e q) (V.raw e q)) := by
  rw [selectedV668FlagReflect]
  constructor
  · intro h e q
    exact (nativeV621Class_exact _ _).1 (h e q)
  · intro h e q
    exact (nativeV621Class_exact _ _).2 (h e q)

def selectedV671ReadRaw {F G : SelectedV665Receiver a b}
    (α : F ⟶ G) : SelectedV671Raw F G :=
  fun e q => (selectedV655WRep (q := q)
    (α.app (selectedV664Project.obj e) q)).val

theorem selectedV671ReadRaw_class {F G : SelectedV665Receiver a b}
    (α : F ⟶ G) : selectedV671Class (selectedV671ReadRaw α) =
      (selectedV665Read α).val := by
  funext e q
  exact (selectedV655WRep (q := q) (α.app (selectedV664Project.obj e) q)).property

def selectedV671Read {F G : SelectedV665Receiver a b}
    (A : SelectedV671Steps F) (B : SelectedV671Steps G)
    (α : F ⟶ G) : SelectedV671Witnessed A B :=
  selectedV671OfNatural A B (selectedV671ReadRaw α)
    (by rw [selectedV671ReadRaw_class]; exact (selectedV665Read α).property)

theorem selectedV671Lift_read {F G : SelectedV665Receiver a b}
    (A : SelectedV671Steps F) (B : SelectedV671Steps G)
    (α : F ⟶ G) : selectedV671Lift (selectedV671Read A B α) = α := by
  apply (selectedV665ComparisonEquiv F G).injective
  change selectedV665Read (selectedV665Lift (selectedV671Compatible
    (selectedV671Read A B α))) = selectedV665Read α
  rw [selectedV665Read_lift]
  apply Subtype.ext
  exact selectedV671ReadRaw_class α

theorem selectedV671Read_lift {F G : SelectedV665Receiver a b}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G}
    (W : SelectedV671Witnessed A B) :
    selectedV665Read (selectedV671Lift W) = selectedV671Compatible W :=
  selectedV665Read_lift _

/-- Vertical composition carries the two INPUT witnesses explicitly
through the existing associativity and vertical-composition constructors. -/
def selectedV671Comp {F G H : SelectedV665Receiver a b}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G} {C : SelectedV671Steps H}
    (W : SelectedV671Witnessed A B) (V : SelectedV671Witnessed B C) :
    SelectedV671Witnessed A C where
  raw e q := .trans (W.raw e q) (V.raw e q)
  squares g q :=
    .trans (.symm (.vAssoc (A.step g q) (W.raw g.2.1 q) (V.raw g.2.1 q)))
      (.trans (.vcomp (W.squares g q) (.refl (V.raw g.2.1 q)))
        (.trans (.vAssoc (W.raw g.1 q) (B.step g q) (V.raw g.2.1 q))
          (.trans (.vcomp (.refl (W.raw g.1 q)) (V.squares g q))
            (.symm (.vAssoc (W.raw g.1 q) (V.raw g.1 q) (C.step g q))))))

theorem selectedV671Lift_comp {F G H : SelectedV665Receiver a b}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G} {C : SelectedV671Steps H}
    (W : SelectedV671Witnessed A B) (V : SelectedV671Witnessed B C) :
    selectedV671Lift (selectedV671Comp W V) =
      selectedV671Lift W ≫ selectedV671Lift V := by
  apply (selectedV668FlagReflect _ _).2
  intro e q
  rfl

/-- Native horizontal composition preserves the raw component terms.
For the composed receiver action, choose a representative and a formal
square from the certified v6.66 compatibility closure. No canonical
choice of a five-cell representative is asserted. -/
def selectedV671HorizontalRaw
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (r : SelectedV671Raw F G) (s : SelectedV671Raw H I) :
    SelectedV671Raw (selectedV666Receiver F H) (selectedV666Receiver G I) :=
  fun e q => nativeV621Horizontal (r e q) (s e q)

theorem selectedV671Horizontal_class
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (r : SelectedV671Raw F G) (s : SelectedV671Raw H I) :
    selectedV671Class (selectedV671HorizontalRaw r s) =
      selectedV666Components (selectedV671Class r) (selectedV671Class s) := rfl

def selectedV671Horizontal
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I}
    (W : SelectedV671Witnessed A B) (V : SelectedV671Witnessed C D) :
    SelectedV671Witnessed (selectedV671StepsOf (selectedV666Receiver F H))
      (selectedV671StepsOf (selectedV666Receiver G I)) :=
  selectedV671OfNatural _ _ (selectedV671HorizontalRaw W.raw V.raw)
    (by rw [selectedV671Horizontal_class]
        exact selectedV666GeneratorClosed (selectedV671Compatible W)
          (selectedV671Compatible V))

theorem selectedV671Lift_horizontal
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I}
    (W : SelectedV671Witnessed A B) (V : SelectedV671Witnessed C D) :
    selectedV671Lift (selectedV671Horizontal W V) =
      selectedV666GlobalHorizontal (selectedV671Lift W) (selectedV671Lift V) := by
  apply (selectedV668FlagReflect _ _).2
  intro e q
  rfl

/-- The actual strict pseudofunctor of v6.70 acts on the witnessed
comparison by its certified Lift, not an invented comparison map. -/
theorem selectedV671ActualLift {X Y : SelectedV669Object}
    {F G : X ⟶ Y}
    {A : SelectedV671Steps F.receiver} {B : SelectedV671Steps G.receiver}
    (W : SelectedV671Witnessed A B) :
    selectedV670Lift.map₂ (show F ⟶ G from selectedV671Compatible W) =
      selectedV671Lift W := rfl

theorem selectedV671ActualRead {X Y : SelectedV668Object}
    {F G : X ⟶ Y} (α : F ⟶ G)
    (A : SelectedV671Steps F) (B : SelectedV671Steps G) :
    selectedV671Compatible (selectedV671Read A B α) =
      selectedV670Read.map₂ α := by
  apply Subtype.ext
  exact selectedV671ReadRaw_class α

theorem selectedV671NoNOne (F : SelectedV665Receiver a a)
    (e : Edge) (q : SelectedV623Flag)
    (h : nativeK5NaturalityCount
      (F.obj (selectedV664Project.obj e) q).term.p94cGroupWord = 1) :
    ¬ Nonempty (SelectedV671Raw F (selectedV667Unit a)) := by
  rintro ⟨r⟩
  exact (nativeV622NoNOne (F.obj (selectedV664Project.obj e) q).term h)
    ⟨nativeV621Class (r e q)⟩

#print axioms SelectedV671Raw
#print axioms selectedV671Class
#print axioms SelectedV671Steps
#print axioms selectedV671StepsOf
#print axioms SelectedV671Squares
#print axioms SelectedV671Coherent
#print axioms selectedV671Natural_iff
#print axioms SelectedV671Witnessed
#print axioms selectedV671OfNatural
#print axioms selectedV671Compatible
#print axioms selectedV671Lift
#print axioms selectedV671Lift_app
#print axioms selectedV671Unique_iff
#print axioms selectedV671Obstruction
#print axioms selectedV671Lift_eq_iff
#print axioms selectedV671ReadRaw
#print axioms selectedV671ReadRaw_class
#print axioms selectedV671Read
#print axioms selectedV671Lift_read
#print axioms selectedV671Read_lift
#print axioms selectedV671Comp
#print axioms selectedV671Lift_comp
#print axioms selectedV671HorizontalRaw
#print axioms selectedV671Horizontal_class
#print axioms selectedV671Horizontal
#print axioms selectedV671Lift_horizontal
#print axioms selectedV671ActualLift
#print axioms selectedV671ActualRead
#print axioms selectedV671NoNOne
end
end KUOS.Architecture.QiC60SharedEdgeV671
