import KUOS.Architecture.QiC60FacewiseHigherAssemblyV6_9
import Kuu.F112.PolygonNativeC60PhysicalGaugeAtlas

/-!
Qi v6.10 R3: genuine shared-edge higher boundary transport.
For each actual edge and either incident polygon choose its unique
actual boundary sector. Retain both polygon indices; no original
face-to-face morphism is fabricated. Construct the shared-edge zigzag
and its vertex-detour alternatives, an actual FaceRewrite certificate,
and exact localization equality. Preserve the gauge-curvature
obstruction. The witness-quotient transport criterion is necessary and
sufficient for a GIVEN raw map on the selected P89/P93 homs. It neither
creates that map nor asserts a functor on the entire local category.
In particular, full boundary-sector bijections cannot be required
at the sixty mixed pentagon/hexagon edges.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV610
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60FacewiseV609
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section

/-- All 180 edge-face occurrences have their actual polygon side. -/
theorem selectedV610Anchor_exists :
    ∀ (e : Edge) (j : Bool), ∃ k : Fin 6,
      k.val < polygonSideCount (faceAt e j) ∧
        cyclicBoundaryEdge (faceAt e j) k.val = e := by
  decide

theorem selectedV610Anchor_unique :
    ∀ (e : Edge) (j : Bool) (k l : Fin 6),
      k.val < polygonSideCount (faceAt e j) →
      l.val < polygonSideCount (faceAt e j) →
      cyclicBoundaryEdge (faceAt e j) k.val = e →
      cyclicBoundaryEdge (faceAt e j) l.val = e → k = l := by
  decide

def selectedV610Anchor (e : Edge) (j : Bool) :
    PolygonBoundarySector (faceAt e j) :=
  ⟨Classical.choose (selectedV610Anchor_exists e j),
    (Classical.choose_spec (selectedV610Anchor_exists e j)).1⟩

theorem selectedV610Anchor_edge (e : Edge) (j : Bool) :
    cyclicBoundaryEdge (faceAt e j) (selectedV610Anchor e j).1.val = e :=
  (Classical.choose_spec (selectedV610Anchor_exists e j)).2

theorem selectedV610Anchor_exact (e : Edge) (j : Bool)
    (k : PolygonBoundarySector (faceAt e j)) :
    cyclicBoundaryEdge (faceAt e j) k.1.val = e ↔
      k = selectedV610Anchor e j := by
  constructor
  · intro h
    apply Subtype.ext
    exact selectedV610Anchor_unique e j k.1 (selectedV610Anchor e j).1
      k.2 (selectedV610Anchor e j).2 h (selectedV610Anchor_edge e j)
  · intro h
    rw [h]
    exact selectedV610Anchor_edge e j

/-- Both endpoint flags belong to the actual oriented boundary side;
the polygon orientation may choose either physical endpoint first. -/
theorem selectedV610FlagEndpoint (e : Edge) (i j : Bool) :
    flagVertex e i =
        cyclicBoundaryDart (faceAt e j) (selectedV610Anchor e j).1.val ∨
    flagVertex e i =
        cyclicBoundaryDart (faceAt e j) ((selectedV610Anchor e j).1.val + 1) := by
  have h := (cyclicBoundarySide_real (faceAt e j)
    (selectedV610Anchor e j).1 (selectedV610Anchor e j).2).1
  rw [selectedV610Anchor_edge e j] at h
  rcases h with h | h
  · cases i
    · exact Or.inl (congrArg Prod.fst h)
    · exact Or.inr (congrArg Prod.snd h)
  · cases i
    · exact Or.inr (congrArg Prod.fst h)
    · exact Or.inl (congrArg Prod.snd h)

theorem selectedV610Face_ne (e : Edge) (j : Bool) :
    faceAt e j ≠ faceAt e (!j) := by
  cases j
  · exact everyPhysicalEdge_two_distinct_faces e
  · exact (everyPhysicalEdge_two_distinct_faces e).symm

theorem selectedV610NoDirectFaceArrow (e : Edge) (j : Bool) :
    ¬ Nonempty (Site.face (faceAt e j) ⟶ Site.face (faceAt e (!j))) := by
  rintro ⟨f⟩
  have h := leOfHom f
  change faceAt e j = faceAt e (!j) at h
  exact selectedV610Face_ne e j h

/-- A real span with its shared-edge apex; only a formal reverse leg
is introduced in Zigzag, never inside the original incidence poset. -/
def selectedV610Span (e : Edge) (j : Bool) :
    Kuu.F112.Physical.Zigzag (Site.face (faceAt e j)) (Site.face (faceAt e (!j))) :=
  append (backward (homOfLE (flag_edge_face e j)))
    (forward (homOfLE (flag_edge_face e (!j))))

def selectedV610Prefix (e : Edge) (i j : Bool) :
    Kuu.F112.Physical.Zigzag (Site.face (faceAt e j)) (Site.vertex (flagVertex e i)) :=
  append (backward (homOfLE (flag_edge_face e j)))
    (backward (homOfLE (flag_vertex_edge e i)))

def selectedV610Detour (e : Edge) (i j : Bool) :
    Kuu.F112.Physical.Zigzag (Site.face (faceAt e j)) (Site.face (faceAt e (!j))) :=
  append (selectedV610Prefix e i j) (flagRawTwoStep e i (!j))

def selectedV610Reduced (e : Edge) (i j : Bool) :
    Kuu.F112.Physical.Zigzag (Site.face (faceAt e j)) (Site.face (faceAt e (!j))) :=
  append (selectedV610Prefix e i j) (flagRawDiagonal e i (!j))

def selectedV610Rewrite (e : Edge) (i j : Bool) :
    FaceRewrite (selectedV610Detour e i j) (selectedV610Reduced e i j) :=
  .leftContext (selectedV610Prefix e i j) (.physicalFlag e i (!j))

theorem selectedV610Raw_ne (e : Edge) (i j : Bool) :
    selectedV610Detour e i j ≠ selectedV610Reduced e i j := by
  intro h
  have h' := congrArg (fun z => zigzagLegCount z) h
  change (4 : Nat) = 3 at h'
  exact (by decide : (4 : Nat) ≠ 3) h'

theorem selectedV610Span_raw_ne (e : Edge) (i j : Bool) :
    selectedV610Span e j ≠ selectedV610Detour e i j := by
  intro h
  have h' := congrArg (fun z => zigzagLegCount z) h
  change (2 : Nat) = 4 at h'
  exact (by decide : (2 : Nat) ≠ 4) h'

theorem selectedV610Rewrite_kernel (e : Edge) (i j : Bool) :
    zigzagKernelQ.map (selectedV610Detour e i j) =
      zigzagKernelQ.map (selectedV610Reduced e i j) :=
  (selectedV610Rewrite e i j).kernel_sound

/-- The actual backtracking detour cancels only after localization.
The proof uses the genuine inverse law of Mathlib's localized incidence. -/
theorem selectedV610Span_localized (e : Edge) (i j : Bool) :
    zigzagToLocalization (selectedV610Detour e i j) =
      zigzagToLocalization (selectedV610Span e j) := by
  let a := homOfLE (flag_edge_face e j)
  let b := homOfLE (flag_vertex_edge e i)
  let c := homOfLE (flag_edge_face e (!j))
  change zigzagToLocalization
      (append (append (backward a) (backward b))
        (append (forward b) (forward c))) =
    zigzagToLocalization (append (backward a) (forward c))
  simp only [zigzagToLocalization_append, rawBackward_localized,
    rawForward_localized, Category.assoc]
  let ia := Localization.Construction.wIso
    (W := (⊤ : MorphismProperty Site)) a (by trivial)
  let ib := Localization.Construction.wIso
    (W := (⊤ : MorphismProperty Site)) b (by trivial)
  change ia.inv ≫ (ib.inv ≫ ib.hom ≫ siteLocalizationQ.map c) =
    ia.inv ≫ siteLocalizationQ.map c
  exact congrArg (fun q => ia.inv ≫ q)
    (ib.inv_hom_id_assoc (siteLocalizationQ.map c))

theorem selectedV610Span_kernel (e : Edge) (i j : Bool) :
    zigzagKernelQ.map (selectedV610Reduced e i j) =
      zigzagKernelQ.map (selectedV610Span e j) :=
  (selectedV610Rewrite_kernel e i j).symm.trans
    ((zigzagKernel_exact _ _).2 (selectedV610Span_localized e i j))

/-- The same typed comparison has an exact gauge-observer obstruction:
the common prefix cancels, leaving precisely the original flag curvature. -/
theorem selectedV610GaugeDifference {A : Type} [AddCommGroup A]
    (field : NativeC60IncidenceGaugeField A) (e : Edge) (i j : Bool) :
    nativeC60GaugeIntegral field (selectedV610Detour e i j) -
      nativeC60GaugeIntegral field (selectedV610Reduced e i j) =
        nativeC60FlagGaugeCurvature field e i (!j) := by
  unfold selectedV610Detour selectedV610Reduced nativeC60FlagGaugeCurvature
  rw [nativeC60GaugeIntegral_append, nativeC60GaugeIntegral_append]
  abel

theorem selectedV610GaugeCompatible_iff {A : Type} [AddCommGroup A]
    (field : NativeC60IncidenceGaugeField A) (e : Edge) (i j : Bool) :
    nativeC60GaugeIntegral field (selectedV610Detour e i j) =
      nativeC60GaugeIntegral field (selectedV610Reduced e i j) ↔
        nativeC60FlagGaugeCurvature field e i (!j) = 0 := by
  rw [← selectedV610GaugeDifference field e i j, sub_eq_zero]

/-- Six-to-six sector types admit the explicit index equivalence.
Five-to-six do not. This is not a claim of geometric functoriality. -/
def selectedV610CrossSectorEquiv (e : OrigEdge) :
    PolygonBoundarySector (faceAt (.cross e) false) ≃
      PolygonBoundarySector (faceAt (.cross e) true) :=
  Equiv.refl _

theorem selectedV610Around_no_equiv (a : AroundEdge) :
    ¬ Nonempty (PolygonBoundarySector (faceAt (.around a) false) ≃
      PolygonBoundarySector (faceAt (.around a) true)) := by
  rintro ⟨E⟩
  have h := Fintype.card_congr E
  rw [polygonBoundarySector_card, polygonBoundarySector_card] at h
  change (5 : Nat) = 6 at h
  exact (by decide : (5 : Nat) ≠ 6) h

/-- Retain both separate local categories at the actual shared edge. -/
def selectedV610P89Pair (e : Edge) : Cat × Cat :=
  (selectedV609P89Cat (faceAt e false) (selectedV610Anchor e false),
   selectedV609P89Cat (faceAt e true) (selectedV610Anchor e true))

def selectedV610P93Pair (e : Edge) : Cat × Cat :=
  (selectedV609P93Cat (faceAt e false) (selectedV610Anchor e false),
   selectedV609P93Cat (faceAt e true) (selectedV610Anchor e true))

abbrev selectedV610P89Raw (e : Edge) (j : Bool) :=
  KuuNativeF45Tree.DepthRotationRoute.PresentedCell (faceAt e j)
    (selectedV609Long (faceAt e j) (selectedV610Anchor e j))
    (selectedV609Short (faceAt e j) (selectedV610Anchor e j))

abbrev selectedV610P93Raw (e : Edge) (j : Bool) :=
  NativeF55P92AssocComparison (faceAt e j)
    (selectedV609Long (faceAt e j) (selectedV610Anchor e j))
    (selectedV609Short (faceAt e j) (selectedV610Anchor e j))

def selectedV610P89Setoid (e : Edge) (j : Bool) : Setoid (selectedV610P89Raw e j) :=
  nativeF55P89FourSetoid
    (selectedV609Start (faceAt e j) (selectedV610Anchor e j))
    (selectedV609Finish (faceAt e j) (selectedV610Anchor e j)) _ _

def selectedV610P93Setoid (e : Edge) (j : Bool) : Setoid (selectedV610P93Raw e j) :=
  nativeF55P93AssocFourSetoid
    (selectedV609Start (faceAt e j) (selectedV610Anchor e j))
    (selectedV609Finish (faceAt e j) (selectedV610Anchor e j)) _ _

/-- Exact universal criterion for a GIVEN raw function to descend.
No equality of an observer or scalar is substituted for the witnesses. -/
theorem selectedV610QuotientTransport_iff {A B : Type}
    (R : Setoid A) (S : Setoid B) (f : A → B) :
    (∃ F : _root_.Quotient R → _root_.Quotient S,
      ∀ x, F (_root_.Quotient.mk R x) = _root_.Quotient.mk S (f x)) ↔
    ∀ x y, R.r x y → S.r (f x) (f y) := by
  constructor
  · rintro ⟨F, hF⟩ x y h
    apply _root_.Quotient.exact
    rw [← hF x, ← hF y]
    exact congrArg F (_root_.Quotient.sound h)
  · intro h
    refine ⟨_root_.Quotient.lift (fun x => _root_.Quotient.mk S (f x))
      (by intro x y hxy; exact _root_.Quotient.sound (h x y hxy)), ?_⟩
    intro x
    rfl

/-- P89 true witness-kernel condition on the selected local homs. -/
theorem selectedV610P89Transport_iff (e : Edge) (j : Bool)
    (f : selectedV610P89Raw e j → selectedV610P89Raw e (!j)) :
    (∃ F : _root_.Quotient (selectedV610P89Setoid e j) →
        _root_.Quotient (selectedV610P89Setoid e (!j)),
      ∀ x, F (_root_.Quotient.mk _ x) = _root_.Quotient.mk _ (f x)) ↔
    ∀ x y, Nonempty (NativeF55P89InterchangeFourCell x y) →
      Nonempty (NativeF55P89InterchangeFourCell (f x) (f y)) :=
  selectedV610QuotientTransport_iff (selectedV610P89Setoid e j)
    (selectedV610P89Setoid e (!j)) f

theorem selectedV610P93Transport_iff (e : Edge) (j : Bool)
    (f : selectedV610P93Raw e j → selectedV610P93Raw e (!j)) :
    (∃ F : _root_.Quotient (selectedV610P93Setoid e j) →
        _root_.Quotient (selectedV610P93Setoid e (!j)),
      ∀ x, F (_root_.Quotient.mk _ x) = _root_.Quotient.mk _ (f x)) ↔
    ∀ x y, Nonempty (NativeF55P93AssocFourCell x y) →
      Nonempty (NativeF55P93AssocFourCell (f x) (f y)) :=
  selectedV610QuotientTransport_iff (selectedV610P93Setoid e j)
    (selectedV610P93Setoid e (!j)) f

#print axioms selectedV610Anchor_exists
#print axioms selectedV610Anchor_unique
#print axioms selectedV610Anchor
#print axioms selectedV610Anchor_edge
#print axioms selectedV610Anchor_exact
#print axioms selectedV610FlagEndpoint
#print axioms selectedV610Face_ne
#print axioms selectedV610NoDirectFaceArrow
#print axioms selectedV610Span
#print axioms selectedV610Prefix
#print axioms selectedV610Detour
#print axioms selectedV610Reduced
#print axioms selectedV610Rewrite
#print axioms selectedV610Raw_ne
#print axioms selectedV610Span_raw_ne
#print axioms selectedV610Rewrite_kernel
#print axioms selectedV610Span_localized
#print axioms selectedV610Span_kernel
#print axioms selectedV610GaugeDifference
#print axioms selectedV610GaugeCompatible_iff
#print axioms selectedV610CrossSectorEquiv
#print axioms selectedV610Around_no_equiv
#print axioms selectedV610P89Pair
#print axioms selectedV610P93Pair
#print axioms selectedV610P89Raw
#print axioms selectedV610P93Raw
#print axioms selectedV610P89Setoid
#print axioms selectedV610P93Setoid
#print axioms selectedV610QuotientTransport_iff
#print axioms selectedV610P89Transport_iff
#print axioms selectedV610P93Transport_iff

end
end KUOS.Architecture.QiC60SharedEdgeV610
