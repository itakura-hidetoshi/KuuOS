import KUOS.Architecture.QiC60VertexFaceCornerCoherenceV6_63

/-!
Qi v6.64 R1 candidate. Reuse Kuu.Presentation, Kuu.Strict and the
v6.25 exact physical-flag limit. Declare only the genuine site relations
and retained vertex-face corner relations. The raw path and witness data
remain separate from the strict presentation. The receiver descends iff
the corresponding v6.63 conditions hold at every physical flag.
No raw witness equality, geometric filler or global strict 3-category
is asserted. This is a strict Kuu observer/descent construction.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV664
open CategoryTheory
open Kuu.F112.Physical
open KUOS.F112ActualHistoricalF36F40BridgeP4.GenuineOriginalC60Geometry
open KUOS.DependentOriginationTruncatedIcosahedralEdgesV3_85
open KUOS.DependentOriginationC60PhysicalIncidenceHigherNerveV5_223
open KUOS.DependentOriginationC60KuuActualIncidenceOverlapRefinementV5_260
open KUOS.Architecture.QiC60IncidenceV608Core
open KUOS.Architecture.QiC60SharedEdgeV612
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV620
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV656N
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV659
open KUOS.Architecture.QiC60SharedEdgeV660
open KUOS.Architecture.QiC60SharedEdgeV663
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 32000000
noncomputable section

/-- Relations are physical boundary data, independent of all receivers. -/
inductive SelectedV664Rel : {e f : Edge} → Quiver.Path e f → Quiver.Path e f → Prop where
  | site (g : SelectedV658Generator) : SelectedV664Rel
      ((selectedV659ArmPath selectedV660Anchor g.2.2.common g.1 g.2.2.first).comp
        (.cons .nil g.2.2))
      (selectedV659ArmPath selectedV660Anchor g.2.2.common g.2.1 g.2.2.second)
  | corner (c : SelectedV663CornerIndex) (h : c ≠ selectedV663RootCorner) :
      SelectedV664Rel (.cons .nil (selectedV663VertexWitness c))
        (.cons .nil (selectedV663FaceWitness c))

def selectedV664Relations : Kuu.Relations Edge :=
  fun {_ _} p q => SelectedV664Rel p q

abbrev SelectedV664Space := Kuu.Space Edge selectedV664Relations

def selectedV664Project : Kuu.Raw Edge ⥤ SelectedV664Space :=
  Kuu.project Edge selectedV664Relations

theorem selectedV664Project_exact {e f : Edge} (p q : Quiver.Path e f) :
    selectedV664Project.map p = selectedV664Project.map q ↔
      Kuu.Replaceable selectedV664Relations p q :=
  Kuu.project_exact selectedV664Relations p q

variable {a b : Fin 9}

def selectedV664Conditions (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (q : SelectedV623Flag) : Prop :=
  SelectedV659SiteCoherence w S selectedV660Anchor q.1 q.2.1 q.2.2 ∧
    SelectedV663CornerCheck w S q.1 q.2.1 q.2.2

/-- The path action uses the exact old native receiver, not a new quotient. -/
def selectedV664Raw (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (q : SelectedV623Flag) :
    Kuu.Raw Edge ⥤ SelectedV623Local q a b where
  obj e := nativeV622Object (selectedV613Realize q.1 q.2.1 q.2.2 (w e))
  map p := nativeV621Class (selectedV621RealizeFour q.1 q.2.1 q.2.2
    (selectedV656NPathFour w S p))
  map_id _ := rfl
  map_comp p r := nativeV622ClassOfFive
    (selectedV656NAppendFive w S p r q.1 q.2.1 q.2.2)

theorem selectedV664Map_exact (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (q : SelectedV623Flag)
    {e f : Edge} (p r : Quiver.Path e f) :
    (selectedV664Raw w S q).map p = (selectedV664Raw w S q).map r ↔
      Nonempty (NativeV621Five
        (selectedV621RealizeFour q.1 q.2.1 q.2.2 (selectedV656NPathFour w S p))
        (selectedV621RealizeFour q.1 q.2.1 q.2.2 (selectedV656NPathFour w S r))) :=
  nativeV621Class_exact _ _

theorem selectedV664Respects_iff (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (q : SelectedV623Flag) :
    Kuu.Respects selectedV664Relations (selectedV664Raw w S q) ↔
      selectedV664Conditions w S q := by
  constructor
  · intro H
    constructor
    · intro g
      let p := selectedV659ArmPath selectedV660Anchor g.2.2.common g.1 g.2.2.first
      let t : Quiver.Path g.1 g.2.1 := .cons .nil g.2.2
      let r := selectedV659ArmPath selectedV660Anchor g.2.2.common g.2.1 g.2.2.second
      obtain ⟨h⟩ := (selectedV664Map_exact w S q (p.comp t) r).1
        (H _ _ _ _ (SelectedV664Rel.site g))
      exact ⟨.trans (.symm (.trans
        (selectedV656NAppendFive w S p t q.1 q.2.1 q.2.2)
        (.vcomp (.refl _) (.vLeft _)))) h⟩
    · intro c hc
      let p : Quiver.Path (selectedV663From c) (selectedV663To c) :=
        .cons .nil (selectedV663VertexWitness c)
      let r : Quiver.Path (selectedV663From c) (selectedV663To c) :=
        .cons .nil (selectedV663FaceWitness c)
      obtain ⟨h⟩ := (selectedV664Map_exact w S q p r).1
        (H _ _ _ _ (SelectedV664Rel.corner c hc))
      exact ⟨.trans (.symm (.vLeft _)) (.trans h (.vLeft _))⟩
  · intro H e f p r _
    exact (selectedV664Map_exact w S q p r).2
      ((selectedV663CornerCoherence_iff w S q.1 q.2.1 q.2.2).1 H e f p r)

def selectedV664GlobalRaw (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) : Kuu.Raw Edge ⥤ SelectedV625Global a b :=
  Functor.pi' (fun q : SelectedV623Flag => selectedV664Raw w S q)

theorem selectedV664GlobalRespects_iff (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) :
    Kuu.Respects selectedV664Relations (selectedV664GlobalRaw w S) ↔
      ∀ q : SelectedV623Flag, selectedV664Conditions w S q := by
  constructor
  · intro H q
    apply (selectedV664Respects_iff w S q).1
    intro e f p r hr
    exact congrFun (H e f p r hr) q
  · intro H e f p r hr
    funext q
    exact (selectedV664Respects_iff w S q).2 (H q) e f p r hr

def selectedV664GlobalStrict (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w)
    (H : ∀ q : SelectedV623Flag, selectedV664Conditions w S q) :
    SelectedV664Space ⥤ SelectedV625Global a b :=
  Kuu.descend selectedV664Relations (selectedV664GlobalRaw w S)
    ((selectedV664GlobalRespects_iff w S).2 H)

theorem selectedV664GlobalStrict_spec (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w)
    (H : ∀ q : SelectedV623Flag, selectedV664Conditions w S q) :
    selectedV664Project ⋙ selectedV664GlobalStrict w S H = selectedV664GlobalRaw w S :=
  Kuu.descend_spec selectedV664Relations _ _

theorem selectedV664RespectsOfFactor (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (F : SelectedV664Space ⥤ SelectedV625Global a b)
    (h : selectedV664Project ⋙ F = selectedV664GlobalRaw w S) :
    Kuu.Respects selectedV664Relations (selectedV664GlobalRaw w S) := by
  intro e f p r hr
  have k : selectedV664Project.map p = selectedV664Project.map r :=
    Kuu.declared_replacement selectedV664Relations hr
  have j := congrArg (fun m => F.map m) k
  change (selectedV664Project ⋙ F).map p = (selectedV664Project ⋙ F).map r at j
  rwa [h] at j

theorem selectedV664GlobalDescent_iff (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) :
    (∃! F : SelectedV664Space ⥤ SelectedV625Global a b,
      selectedV664Project ⋙ F = selectedV664GlobalRaw w S) ↔
      ∀ q : SelectedV623Flag, selectedV664Conditions w S q := by
  constructor
  · rintro ⟨F, hF, _⟩
    exact (selectedV664GlobalRespects_iff w S).1 (selectedV664RespectsOfFactor w S F hF)
  · intro H
    exact Kuu.observer_existsUnique (selectedV664Relations) _
      ((selectedV664GlobalRespects_iff w S).2 H)

theorem selectedV664StrictPathIndependent (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w)
    (H : ∀ q : SelectedV623Flag, selectedV664Conditions w S q)
    {e f : Edge} (p r : Quiver.Path e f) :
    (selectedV664GlobalStrict w S H).map (selectedV664Project.map p) =
      (selectedV664GlobalStrict w S H).map (selectedV664Project.map r) := by
  change (selectedV664Project ⋙ selectedV664GlobalStrict w S H).map p =
    (selectedV664Project ⋙ selectedV664GlobalStrict w S H).map r
  rw [selectedV664GlobalStrict_spec]
  funext q
  exact (selectedV664Map_exact w S q p r).2
    ((selectedV663CornerCoherence_iff w S q.1 q.2.1 q.2.2).1 (H q) e f p r)

theorem selectedV664StrictRestrict (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w)
    (H : ∀ q : SelectedV623Flag, selectedV664Conditions w S q)
    {s t : Site} (h : s ≤ t) :
    (selectedV664GlobalStrict w S H ⋙ selectedV625Project s a b) ⋙
      selectedV623Restrict h a b =
      selectedV664GlobalStrict w S H ⋙ selectedV625Project t a b := by
  rw [Kuu.one_assoc, selectedV625Project_restrict]

theorem selectedV664CornerObstruction (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (q : SelectedV623Flag)
    (h : ¬ SelectedV663CornerCheck w S q.1 q.2.1 q.2.2) :
    ¬ ∃ F : SelectedV664Space ⥤ SelectedV625Global a b,
      selectedV664Project ⋙ F = selectedV664GlobalRaw w S := by
  rintro ⟨F, hF⟩
  exact h (((selectedV664GlobalRespects_iff w S).1
    (selectedV664RespectsOfFactor w S F hF)) q).2

#print axioms SelectedV664Rel
#print axioms selectedV664Relations
#print axioms SelectedV664Space
#print axioms selectedV664Project
#print axioms selectedV664Project_exact
#print axioms selectedV664Conditions
#print axioms selectedV664Raw
#print axioms selectedV664Map_exact
#print axioms selectedV664Respects_iff
#print axioms selectedV664GlobalRaw
#print axioms selectedV664GlobalRespects_iff
#print axioms selectedV664GlobalStrict
#print axioms selectedV664GlobalStrict_spec
#print axioms selectedV664RespectsOfFactor
#print axioms selectedV664GlobalDescent_iff
#print axioms selectedV664StrictPathIndependent
#print axioms selectedV664StrictRestrict
#print axioms selectedV664CornerObstruction

end
end KUOS.Architecture.QiC60SharedEdgeV664
