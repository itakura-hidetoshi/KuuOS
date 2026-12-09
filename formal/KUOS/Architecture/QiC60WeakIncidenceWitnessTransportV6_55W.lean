import KUOS.Architecture.QiC60SharedEdgeGlobalNativeBicategoryV6_26

/-!
Qi v6.55W R1 candidate, not Lean-certified.
Canonical input 82af4f2c8318fc2d5aaffd950d83576da5e9da40.
Use the genuine C60 incidence site, all 360 physical flags, and the
v6.23/v6.25 native Hom diagram. Replace exact restriction equality by
actual isomorphisms with typed unit/composition coherence. Recover the
weak-section category from its supporting face coordinates. Lift the
actual vertex-edge-face triangles to the existing formal five-cell
presentation and transport common-source four-cell evidence at both
faces of each physical edge. No new relation, higher-cell constructor,
raw equality, or identification of distinct flag coordinates is imposed.
The historical F47 Beck-Chevalley transport (v5.285-289) has a different
source carrier; no unproved comparison functor to that carrier is used.
No arbitrary weak bicategorical bilimit, geometric five-cell, or
hyperdescent claim. The representative choices are not canonical.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV655W
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV612
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

/-- Weak sections of the ACTUAL face-supported C60 Hom diagram.
The transition is an isomorphism in the existing native Hom category,
not an equality of terms or an equivalence of different flag fibres. -/
structure SelectedV655WSection (a b : Fin 9) where
  leg : (s : Site) → SelectedV623Fibre s a b
  transition : ∀ {s t : Site} (h : s ≤ t) (q : SelectedV623Over t),
    leg s (selectedV623Include h q) ≅ leg t q
  unit : ∀ (s : Site) (q : SelectedV623Over s),
    (transition (le_refl s) q).hom = 𝟙 (leg s q)
  cocycle : ∀ {s t u : Site} (h : s ≤ t) (k : t ≤ u)
    (q : SelectedV623Over u),
    (transition h (selectedV623Include k q)).hom ≫ (transition k q).hom =
      (transition (le_trans h k) q).hom

variable {a b : Fin 9}

structure SelectedV655WHom (X Y : SelectedV655WSection a b) where
  app : ∀ (s : Site) (q : SelectedV623Over s), X.leg s q ⟶ Y.leg s q
  naturality : ∀ {s t : Site} (h : s ≤ t) (q : SelectedV623Over t),
    app s (selectedV623Include h q) ≫ (Y.transition h q).hom =
      (X.transition h q).hom ≫ app t q

theorem selectedV655WHom_ext {X Y : SelectedV655WSection a b}
    {f g : SelectedV655WHom X Y} (h : ∀ s q, f.app s q = g.app s q) : f = g := by
  cases f with
  | mk f hf =>
    cases g with
    | mk g hg =>
      change ∀ s q, f s q = g s q at h
      have he : f = g := funext (fun s => funext (h s))
      subst g
      rfl

def selectedV655WId (X : SelectedV655WSection a b) : SelectedV655WHom X X where
  app s q := 𝟙 (X.leg s q)
  naturality := by
    intro s t h q
    exact (Category.id_comp (X.transition h q).hom).trans
      (Category.comp_id (X.transition h q).hom).symm

def selectedV655WComp {X Y Z : SelectedV655WSection a b}
    (f : SelectedV655WHom X Y) (g : SelectedV655WHom Y Z) : SelectedV655WHom X Z where
  app s q := f.app s q ≫ g.app s q
  naturality := by
    intro s t h q
    rw [Category.assoc, g.naturality h q, ← Category.assoc,
      f.naturality h q, Category.assoc]
    rfl

instance selectedV655WCategory : Category (SelectedV655WSection a b) where
  Hom := SelectedV655WHom
  id := selectedV655WId
  comp := selectedV655WComp
  id_comp f := by
    apply selectedV655WHom_ext
    intro s q
    exact Category.id_comp _
  comp_id f := by
    apply selectedV655WHom_ext
    intro s q
    exact Category.comp_id _
  assoc f g h := by
    apply selectedV655WHom_ext
    intro s q
    exact Category.assoc _ _ _

/-- The old exact sections are embedded using identity comparisons. -/
def selectedV655WStrict (G : SelectedV625Global a b) : SelectedV655WSection a b where
  leg _ q := G q.val
  transition _ q := Iso.refl (G q.val)
  unit := by intros; rfl
  cocycle := by intros; exact Category.id_comp _

def selectedV655WStrictFunctor (a b : Fin 9) :
    SelectedV625Global a b ⥤ SelectedV655WSection a b where
  obj := selectedV655WStrict
  map f :=
    { app := fun _ q => f q.val
      naturality := by
        intro s t h q
        change f q.val ≫ 𝟙 _ = 𝟙 _ ≫ f q.val
        exact (Category.comp_id (f q.val)).trans (Category.id_comp (f q.val)).symm }
  map_id G := by apply selectedV655WHom_ext; intros; rfl
  map_comp f g := by apply selectedV655WHom_ext; intros; rfl

/-- Each flag has an actual supporting FACE in C60. -/
def selectedV655WNormalize (X : SelectedV655WSection a b) : SelectedV625Global a b :=
  fun q => X.leg (Site.face (selectedV623Face q)) ⟨q, le_rfl⟩

def selectedV655WNormalizeFunctor (a b : Fin 9) :
    SelectedV655WSection a b ⥤ SelectedV625Global a b where
  obj := selectedV655WNormalize
  map f q := f.app (Site.face (selectedV623Face q)) ⟨q, le_rfl⟩
  map_id X := by funext q; rfl
  map_comp f g := by funext q; rfl

def selectedV655WAnchor (X : SelectedV655WSection a b) (s : Site)
    (q : SelectedV623Over s) : X.leg s q ≅ selectedV655WNormalize X q.val :=
  X.transition q.property ⟨q.val, le_rfl⟩

theorem selectedV655WAnchor_coherent (X : SelectedV655WSection a b)
    {s t : Site} (h : s ≤ t) (q : SelectedV623Over t) :
    (X.transition h q).hom ≫ (selectedV655WAnchor X t q).hom =
      (selectedV655WAnchor X s (selectedV623Include h q)).hom :=
  X.cocycle h q.property ⟨q.val, le_rfl⟩

def selectedV655WNormalizeHom (X : SelectedV655WSection a b) :
    X ⟶ selectedV655WStrict (selectedV655WNormalize X) where
  app s q := (selectedV655WAnchor X s q).hom
  naturality := by
    intro s t h q
    change (selectedV655WAnchor X s (selectedV623Include h q)).hom ≫ 𝟙 _ =
      (X.transition h q).hom ≫ (selectedV655WAnchor X t q).hom
    rw [Category.comp_id, selectedV655WAnchor_coherent X h q]

def selectedV655WNormalizeInv (X : SelectedV655WSection a b) :
    selectedV655WStrict (selectedV655WNormalize X) ⟶ X where
  app s q := (selectedV655WAnchor X s q).inv
  naturality := by
    intro s t h q
    let u := selectedV655WAnchor X s (selectedV623Include h q)
    let v := selectedV655WAnchor X t q
    let z := X.transition h q
    have hc : z.hom ≫ v.hom = u.hom := selectedV655WAnchor_coherent X h q
    change u.inv ≫ z.hom = 𝟙 _ ≫ v.inv
    calc
      u.inv ≫ z.hom = u.inv ≫ (z.hom ≫ 𝟙 _) :=
        congrArg (fun m => u.inv ≫ m) (Category.comp_id z.hom).symm
      _ = u.inv ≫ (z.hom ≫ (v.hom ≫ v.inv)) :=
        congrArg (fun m => u.inv ≫ (z.hom ≫ m)) v.hom_inv_id.symm
      _ = u.inv ≫ ((z.hom ≫ v.hom) ≫ v.inv) :=
        congrArg (fun m => u.inv ≫ m) (Category.assoc z.hom v.hom v.inv).symm
      _ = u.inv ≫ (u.hom ≫ v.inv) :=
        congrArg (fun m => u.inv ≫ (m ≫ v.inv)) hc
      _ = (u.inv ≫ u.hom) ≫ v.inv := (Category.assoc u.inv u.hom v.inv).symm
      _ = 𝟙 _ ≫ v.inv := congrArg (fun m => m ≫ v.inv) u.inv_hom_id

def selectedV655WNormalizeIso (X : SelectedV655WSection a b) :
    X ≅ selectedV655WStrict (selectedV655WNormalize X) where
  hom := selectedV655WNormalizeHom X
  inv := selectedV655WNormalizeInv X
  hom_inv_id := by
    apply selectedV655WHom_ext
    intro s q
    exact (selectedV655WAnchor X s q).hom_inv_id
  inv_hom_id := by
    apply selectedV655WHom_ext
    intro s q
    exact (selectedV655WAnchor X s q).inv_hom_id

theorem selectedV655WNormalize_strict (G : SelectedV625Global a b) :
    selectedV655WNormalize (selectedV655WStrict G) = G := rfl

/-- No fullness is assumed: a compatible map between exact sections is
recovered at each flag's supporting face by its own naturality square. -/
def selectedV655WStrictFullyFaithful (a b : Fin 9) :
    (selectedV655WStrictFunctor a b).FullyFaithful where
  preimage f q := f.app (Site.face (selectedV623Face q)) ⟨q, le_rfl⟩
  map_preimage f := by
    apply selectedV655WHom_ext
    intro s q
    have h := f.naturality q.property ⟨q.val, le_rfl⟩
    change f.app s q ≫ 𝟙 _ = 𝟙 _ ≫
      f.app (Site.face (selectedV623Face q.val)) ⟨q.val, le_rfl⟩ at h
    exact (by simpa only [Category.comp_id, Category.id_comp] using h.symm)
  preimage_map f := by funext q; rfl

def selectedV655WWeakSectionEquivalence (a b : Fin 9) :
    SelectedV625Global a b ≌ SelectedV655WSection a b := by
  let L := selectedV655WStrictFunctor a b
  let ff := selectedV655WStrictFullyFaithful a b
  letI : L.IsEquivalence :=
    { full := ff.full
      faithful := ff.faithful
      essSurj := ⟨fun X => ⟨selectedV655WNormalize X, ⟨(selectedV655WNormalizeIso X).symm⟩⟩⟩ }
  exact L.asEquivalence

/-- Four-cell representatives of an actual existing quotient morphism.
Choice is explicit; equality of two chosen representatives is NOT asserted. -/
def selectedV655WRep {q : SelectedV623Flag} {X Y : SelectedV623Local q a b}
    (m : X ⟶ Y) : {w : NativeV621Four X.term Y.term // nativeV621Class w = m} :=
  ⟨Classical.choose (nativeV622Representable (f := X.term) (g := Y.term) m),
    Classical.choose_spec (nativeV622Representable (f := X.term) (g := Y.term) m)⟩

abbrev SelectedV655WPair (e : Edge) (i : Bool) (a b : Fin 9) :=
  (j : Bool) → SelectedV623Local (e, i, j) a b

def selectedV655WVertexPair (X : SelectedV655WSection a b) (e : Edge) (i : Bool) :
    SelectedV655WPair e i a b :=
  fun j => X.leg (Site.vertex (flagVertex e i))
    ⟨(e, i, j), flag_vertex_face_incidence e i j⟩

def selectedV655WEdgePair (X : SelectedV655WSection a b) (e : Edge) (i : Bool) :
    SelectedV655WPair e i a b :=
  fun j => X.leg (Site.edge e) ⟨(e, i, j), flag_edge_face e j⟩

def selectedV655WFacePair (X : SelectedV655WSection a b) (e : Edge) (i : Bool) :
    SelectedV655WPair e i a b := fun j => selectedV655WNormalize X (e, i, j)

def selectedV655WVE (X : SelectedV655WSection a b) (e : Edge) (i j : Bool) :
    selectedV655WVertexPair X e i j ≅ selectedV655WEdgePair X e i j :=
  X.transition (flag_vertex_edge e i) ⟨(e, i, j), flag_edge_face e j⟩

def selectedV655WEF (X : SelectedV655WSection a b) (e : Edge) (i j : Bool) :
    selectedV655WEdgePair X e i j ≅ selectedV655WFacePair X e i j :=
  selectedV655WAnchor X (Site.edge e) ⟨(e, i, j), flag_edge_face e j⟩

def selectedV655WVF (X : SelectedV655WSection a b) (e : Edge) (i j : Bool) :
    selectedV655WVertexPair X e i j ≅ selectedV655WFacePair X e i j :=
  selectedV655WAnchor X (Site.vertex (flagVertex e i))
    ⟨(e, i, j), flag_vertex_face_incidence e i j⟩

/-- The 360 actual physical two-simplices, not an invented face arrow. -/
theorem selectedV655WFlag_coherent (X : SelectedV655WSection a b) (e : Edge) (i j : Bool) :
    (selectedV655WVE X e i j).hom ≫ (selectedV655WEF X e i j).hom =
      (selectedV655WVF X e i j).hom :=
  selectedV655WAnchor_coherent X (flag_vertex_edge e i) ⟨(e, i, j), flag_edge_face e j⟩

/-- Retain the original three chosen raw four-cell representatives and an
actual TYPE-valued comparison in the existing formal five-cell grammar. -/
structure SelectedV655WFlagEvidence (X : SelectedV655WSection a b) (e : Edge) (i j : Bool) where
  ve : NativeV621Four (selectedV655WVertexPair X e i j).term
    (selectedV655WEdgePair X e i j).term
  ef : NativeV621Four (selectedV655WEdgePair X e i j).term
    (selectedV655WFacePair X e i j).term
  vf : NativeV621Four (selectedV655WVertexPair X e i j).term
    (selectedV655WFacePair X e i j).term
  ve_exact : nativeV621Class ve = (selectedV655WVE X e i j).hom
  ef_exact : nativeV621Class ef = (selectedV655WEF X e i j).hom
  vf_exact : nativeV621Class vf = (selectedV655WVF X e i j).hom
  comparison : NativeV621Five (.trans ve ef) vf

def selectedV655WFlagEvidenceOf (X : SelectedV655WSection a b) (e : Edge) (i j : Bool) :
    SelectedV655WFlagEvidence X e i j := by
  let ve := selectedV655WRep (q := (e, i, j)) (selectedV655WVE X e i j).hom
  let ef := selectedV655WRep (q := (e, i, j)) (selectedV655WEF X e i j).hom
  let vf := selectedV655WRep (q := (e, i, j)) (selectedV655WVF X e i j).hom
  have hc : nativeV621Class (.trans ve.val ef.val) = nativeV621Class vf.val := by
    let comp : NativeV622QHom
        (selectedV655WVertexPair X e i j).term
        (selectedV655WEdgePair X e i j).term →
      NativeV622QHom (selectedV655WEdgePair X e i j).term
        (selectedV655WFacePair X e i j).term →
      NativeV622QHom (selectedV655WVertexPair X e i j).term
        (selectedV655WFacePair X e i j).term := nativeV622Comp
    have hcomp : comp (selectedV655WVE X e i j).hom
        (selectedV655WEF X e i j).hom = (selectedV655WVF X e i j).hom :=
      selectedV655WFlag_coherent X e i j
    have h : comp (nativeV621Class ve.val) (nativeV621Class ef.val) =
        nativeV621Class vf.val :=
      (congrArg₂ comp ve.property ef.property).trans (hcomp.trans vf.property.symm)
    exact h
  exact ⟨ve.val, ef.val, vf.val, ve.property, ef.property, vf.property,
    Classical.choice ((nativeV621Class_exact _ _).1 hc)⟩

/-- Additional COMMON-SOURCE evidence couples the two different physical
face coordinates. It is not a consequence of an arbitrary weak section. -/
structure SelectedV655WJoint {e : Edge} {i : Bool} (A : SelectedV655WPair e i a b) where
  common : SelectedV613Three a b
  witness : (j : Bool) → NativeV621Four (A j).term (selectedV613Realize e i j common)

/-- Transport along explicit raw representatives, retaining the common
source and the two distinct original face boundaries. -/
def selectedV655WJointPush {e : Edge} {i : Bool} {A B : SelectedV655WPair e i a b}
    (J : SelectedV655WJoint A) (w : (j : Bool) → NativeV621Four (A j).term (B j).term) :
    SelectedV655WJoint B where
  common := J.common
  witness j := .trans (.reverse (w j)) (J.witness j)

def selectedV655WJointPull {e : Edge} {i : Bool} {A B : SelectedV655WPair e i a b}
    (J : SelectedV655WJoint B) (w : (j : Bool) → NativeV621Four (A j).term (B j).term) :
    SelectedV655WJoint A where
  common := J.common
  witness j := .trans (w j) (J.witness j)

/-- Round trips recover the same common source and are related by an
explicit formal five-cell; raw four-cell equality is not requested. -/
def selectedV655WJointRoundTrip {e : Edge} {i : Bool} {A B : SelectedV655WPair e i a b}
    (J : SelectedV655WJoint A) (w : (j : Bool) → NativeV621Four (A j).term (B j).term)
    (j : Bool) : NativeV621Five
      ((selectedV655WJointPull (selectedV655WJointPush J w) w).witness j) (J.witness j) :=
  .trans (.symm (.vAssoc (w j) (.reverse (w j)) (J.witness j)))
    (.trans (.vcomp (.vInvRight (w j)) (.refl (J.witness j))) (.vLeft (J.witness j)))

/-- Existence of the extra joint evidence is invariant under actual local
isomorphisms. The inverse constructions operate on raw representatives. -/
theorem selectedV655WJoint_iff {e : Edge} {i : Bool} {A B : SelectedV655WPair e i a b}
    (u : (j : Bool) → A j ≅ B j) : Nonempty (SelectedV655WJoint A) ↔ Nonempty (SelectedV655WJoint B) := by
  let w := fun j => (selectedV655WRep (q := (e, i, j)) (u j).hom).val
  constructor
  · rintro ⟨J⟩
    exact ⟨selectedV655WJointPush J w⟩
  · rintro ⟨J⟩
    exact ⟨selectedV655WJointPull J w⟩

theorem selectedV655WJoint_vertex_edge (X : SelectedV655WSection a b) (e : Edge) (i : Bool) :
    Nonempty (SelectedV655WJoint (selectedV655WVertexPair X e i)) ↔
      Nonempty (SelectedV655WJoint (selectedV655WEdgePair X e i)) :=
  selectedV655WJoint_iff (selectedV655WVE X e i)

theorem selectedV655WJoint_edge_face (X : SelectedV655WSection a b) (e : Edge) (i : Bool) :
    Nonempty (SelectedV655WJoint (selectedV655WEdgePair X e i)) ↔
      Nonempty (SelectedV655WJoint (selectedV655WFacePair X e i)) :=
  selectedV655WJoint_iff (selectedV655WEF X e i)

/-- The noncommutative word quotient, not just an integer or mod-three
observation, is preserved by every actual formal four-cell. -/
def selectedV655WWordClass {q : SelectedV623Flag} (x : SelectedV623Local q a b) :
    NativeK5UniversalWordQuotient (D := Site) (E := Site) :=
  nativeK5UniversalWordClass (D := Site) (E := Site) x.term.p94cGroupWord

theorem selectedV655WFour_word {q : SelectedV623Flag} {x y : SelectedV623Local q a b}
    (w : NativeV621Four x.term y.term) : selectedV655WWordClass x = selectedV655WWordClass y := by
  change QuotientAddGroup.mk' (nativeK5UniversalPentagonatorKernel (D := Site) (E := Site))
    x.term.p94cGroupWord = QuotientAddGroup.mk'
      (nativeK5UniversalPentagonatorKernel (D := Site) (E := Site)) y.term.p94cGroupWord
  exact (QuotientAddGroup.eq_iff_sub_mem).2 (nativeV621WordRelator_mem w)

theorem selectedV655WJoint_word {e : Edge} {i : Bool} {A : SelectedV655WPair e i a b}
    (J : SelectedV655WJoint A) : selectedV655WWordClass (A false) = selectedV655WWordClass (A true) := by
  let x : SelectedV623Local (e, i, false) a b := nativeV622Object (selectedV613Realize e i false J.common)
  let y : SelectedV623Local (e, i, true) a b := nativeV622Object (selectedV613Realize e i true J.common)
  have h0 : selectedV655WWordClass (A false) = selectedV655WWordClass x := selectedV655WFour_word (q := (e, i, false)) (x := A false) (y := x) (J.witness false)
  have h1 : selectedV655WWordClass (A true) = selectedV655WWordClass y := selectedV655WFour_word (q := (e, i, true)) (x := A true) (y := y) (J.witness true)
  have hxy : selectedV655WWordClass x = selectedV655WWordClass y :=
    congrArg (nativeK5UniversalWordClass (D := Site) (E := Site)) (selectedV613BothWords e i J.common)
  exact h0.trans (hxy.trans h1.symm)

theorem selectedV655WJoint_obstruction {e : Edge} {i : Bool} {A : SelectedV655WPair e i a b}
    (h : selectedV655WWordClass (A false) ≠ selectedV655WWordClass (A true)) :
    ¬ Nonempty (SelectedV655WJoint A) := by
  rintro ⟨J⟩
  exact h (selectedV655WJoint_word J)

/-- The comparison is a retained TYPE-valued witness over each genuine
physical flag, not a declaration that the two raw incidence paths are equal. -/
def selectedV655WAllFlagEvidence (X : SelectedV655WSection a b) :
    (q : SelectedV623Flag) → SelectedV655WFlagEvidence X q.1 q.2.1 q.2.2 :=
  fun q => selectedV655WFlagEvidenceOf X q.1 q.2.1 q.2.2

/-- Pull a joint face witness back through the actual edge and then the
actual vertex. All three representatives are supplied in the same packet. -/
def selectedV655WJointTwoStep {X : SelectedV655WSection a b} {e : Edge} {i : Bool}
    (E : (j : Bool) → SelectedV655WFlagEvidence X e i j)
    (J : SelectedV655WJoint (selectedV655WFacePair X e i)) :
    SelectedV655WJoint (selectedV655WVertexPair X e i) :=
  selectedV655WJointPull
    (selectedV655WJointPull J (fun j => (E j).ef)) (fun j => (E j).ve)

def selectedV655WJointDirect {X : SelectedV655WSection a b} {e : Edge} {i : Bool}
    (E : (j : Bool) → SelectedV655WFlagEvidence X e i j)
    (J : SelectedV655WJoint (selectedV655WFacePair X e i)) :
    SelectedV655WJoint (selectedV655WVertexPair X e i) :=
  selectedV655WJointPull J (fun j => (E j).vf)

/-- An explicit five-cell for the two possible transports of the same
common source. It uses the chosen physical flag's genuine comparison
packet, vertical associativity, and vertical composition of five-cells.
No new five-cell generator or equality of raw four-cell histories. -/
def selectedV655WJointFlagFive {X : SelectedV655WSection a b} {e : Edge} {i : Bool}
    (E : (j : Bool) → SelectedV655WFlagEvidence X e i j)
    (J : SelectedV655WJoint (selectedV655WFacePair X e i)) (j : Bool) :
    NativeV621Five ((selectedV655WJointTwoStep E J).witness j)
      ((selectedV655WJointDirect E J).witness j) :=
  .trans (.symm (.vAssoc (E j).ve (E j).ef (J.witness j)))
    (.vcomp (E j).comparison (.refl (J.witness j)))

/-- The complete family of paired-face witnesses can be reconstructed
from vertex, edge or face observations along the supplied weak sections.
This does not compare distinct endpoint pairs or assert cross-edge holonomy. -/
theorem selectedV655WAllJoint_iff (X : SelectedV655WSection a b) :
    (∀ e i, Nonempty (SelectedV655WJoint (selectedV655WVertexPair X e i))) ↔
      (∀ e i, Nonempty (SelectedV655WJoint (selectedV655WFacePair X e i))) := by
  constructor
  · intro h e i
    exact (selectedV655WJoint_edge_face X e i).1 ((selectedV655WJoint_vertex_edge X e i).1 (h e i))
  · intro h e i
    exact (selectedV655WJoint_vertex_edge X e i).2 ((selectedV655WJoint_edge_face X e i).2 (h e i))

/-- The full word-class obstruction is transported without weakening
its noncommutative coefficient group. -/
theorem selectedV655WTransition_word (X : SelectedV655WSection a b)
    {s t : Site} (h : s ≤ t) (q : SelectedV623Over t) :
    selectedV655WWordClass (X.leg s (selectedV623Include h q)) =
      selectedV655WWordClass (X.leg t q) :=
  selectedV655WFour_word (q := q.val)
    (x := X.leg s (selectedV623Include h q)) (y := X.leg t q)
    (selectedV655WRep (q := q.val) (X.transition h q).hom).val

theorem selectedV655WFaceObstruction_persists (X : SelectedV655WSection a b) (e : Edge) (i : Bool)
    (h : selectedV655WWordClass (selectedV655WFacePair X e i false) ≠
      selectedV655WWordClass (selectedV655WFacePair X e i true)) :
    (¬ Nonempty (SelectedV655WJoint (selectedV655WVertexPair X e i))) ∧
      (¬ Nonempty (SelectedV655WJoint (selectedV655WEdgePair X e i))) ∧
      (¬ Nonempty (SelectedV655WJoint (selectedV655WFacePair X e i))) := by
  have hn : ¬ Nonempty (SelectedV655WJoint (selectedV655WFacePair X e i)) :=
    selectedV655WJoint_obstruction h
  exact ⟨fun w => hn ((selectedV655WJoint_edge_face X e i).1
      ((selectedV655WJoint_vertex_edge X e i).1 w)),
    fun w => hn ((selectedV655WJoint_edge_face X e i).1 w), hn⟩

#print axioms SelectedV655WSection
#print axioms SelectedV655WHom
#print axioms selectedV655WHom_ext
#print axioms selectedV655WId
#print axioms selectedV655WComp
#print axioms selectedV655WCategory
#print axioms selectedV655WStrict
#print axioms selectedV655WStrictFunctor
#print axioms selectedV655WNormalize
#print axioms selectedV655WNormalizeFunctor
#print axioms selectedV655WAnchor
#print axioms selectedV655WAnchor_coherent
#print axioms selectedV655WNormalizeHom
#print axioms selectedV655WNormalizeInv
#print axioms selectedV655WNormalizeIso
#print axioms selectedV655WNormalize_strict
#print axioms selectedV655WStrictFullyFaithful
#print axioms selectedV655WWeakSectionEquivalence
#print axioms selectedV655WRep
#print axioms SelectedV655WPair
#print axioms selectedV655WVertexPair
#print axioms selectedV655WEdgePair
#print axioms selectedV655WFacePair
#print axioms selectedV655WVE
#print axioms selectedV655WEF
#print axioms selectedV655WVF
#print axioms selectedV655WFlag_coherent
#print axioms SelectedV655WFlagEvidence
#print axioms selectedV655WFlagEvidenceOf
#print axioms SelectedV655WJoint
#print axioms selectedV655WJointPush
#print axioms selectedV655WJointPull
#print axioms selectedV655WJointRoundTrip
#print axioms selectedV655WJoint_iff
#print axioms selectedV655WJoint_vertex_edge
#print axioms selectedV655WJoint_edge_face
#print axioms selectedV655WWordClass
#print axioms selectedV655WFour_word
#print axioms selectedV655WJoint_word
#print axioms selectedV655WJoint_obstruction
#print axioms selectedV655WAllFlagEvidence
#print axioms selectedV655WJointTwoStep
#print axioms selectedV655WJointDirect
#print axioms selectedV655WJointFlagFive
#print axioms selectedV655WAllJoint_iff
#print axioms selectedV655WTransition_word
#print axioms selectedV655WFaceObstruction_persists
end
end KUOS.Architecture.QiC60SharedEdgeV655W
