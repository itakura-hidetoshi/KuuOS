import KUOS.Architecture.QiC60WeakIncidenceWitnessTransportV6_55W

/-!
Qi v6.56X R1: candidate for genuine cross-edge higher witness transport.
Reuse the historical F112 witnessed overlap paths and v6.08 exact
geometric equivalence. No edge-to-edge arrow is added to the incidence
poset. The additional comparison on each actual overlap is a supplied
typed common four-cell, not an inferred comparison from F47 or word equality.
Compose those witnesses, compare concatenation with formal five-cells,
reanchor v6.55W joint evidence and retain its noncommutative obstruction.
No arbitrary native fibre equivalence, geometric five-cell or hyperdescent.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV656X
open CategoryTheory
open Kuu.F112.Physical
open KUOS.F112ActualHistoricalF36F40BridgeP4.GenuineOriginalC60Geometry
open KUOS.DependentOriginationTruncatedIcosahedralEdgesV3_85
open KUOS.DependentOriginationC60PhysicalIncidenceHigherNerveV5_223
open KUOS.DependentOriginationC60KuuActualIncidenceOverlapRefinementV5_260
open KUOS.DependentOriginationC60KuuTwoActualFaceInterchangeV5_265
open KUOS.DependentOriginationC60KuuCrossEdgePhysicalOverlapF47V5_277
open KUOS.DependentOriginationC60KuuWitnessedOverlapPathGrothendieckV5_278
open KUOS.Architecture.QiC60IncidenceV608Core
open KUOS.Architecture.QiC60SharedEdgeV612
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV620
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV655W
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

def selectedV656XEdge {n : Nat} (C : C60F108BothFaceContexts n) (k : Fin n) : Edge :=
  edgeEquiv.symm (C.edge k)

theorem selectedV656XEdge_exact {n : Nat} (C : C60F108BothFaceContexts n) (k : Fin n) :
    selectedV608SiteEquiv (Site.edge (selectedV656XEdge C k)) =
      C60F69PhysicalCellSite.edge (C.edge k) := by
  change C60F69PhysicalCellSite.edge (edgeEquiv (edgeEquiv.symm (C.edge k))) = _
  rw [Equiv.apply_symm_apply]

theorem selectedV656XEdge_surj {n : Nat} (C : C60F108BothFaceContexts n)
    (h : Function.Surjective C.edge) : Function.Surjective (selectedV656XEdge C) := by
  intro e
  obtain ⟨k, hk⟩ := h (edgeEquiv e)
  exact ⟨k, by unfold selectedV656XEdge; rw [hk, Equiv.symm_apply_apply]⟩

def selectedV656XSite {n : Nat} {C : C60F108BothFaceContexts n} {i j : Fin n}
    (W : C60F112DistinctEdgeOverlap C i j) : Site :=
  selectedV608SiteEquiv.symm W.common.1

theorem selectedV656XSite_exact {n : Nat} {C : C60F108BothFaceContexts n} {i j : Fin n}
    (W : C60F112DistinctEdgeOverlap C i j) :
    selectedV608SiteEquiv (selectedV656XSite W) = W.common.1 :=
  selectedV608SiteEquiv.apply_symm_apply _

theorem selectedV656XStar_iff {n : Nat} (C : C60F108BothFaceContexts n)
    (k : Fin n) (s : Site) :
    (s ≤ Site.edge (selectedV656XEdge C k) ∨ Site.edge (selectedV656XEdge C k) ≤ s) ↔
      c60F106IncidenceStar (C.edge k) (selectedV608SiteEquiv s) := by
  unfold c60F106IncidenceStar
  rw [← selectedV656XEdge_exact C k]
  exact or_congr (selectedV608Incidence_iff s _) (selectedV608Incidence_iff _ s)

theorem selectedV656XActualOverlap {n : Nat} {C : C60F108BothFaceContexts n} {i j : Fin n}
    (W : C60F112DistinctEdgeOverlap C i j) (k : Fin n) (hk : k ∈ ({i,j} : Finset (Fin n))) :
    selectedV656XSite W ≤ Site.edge (selectedV656XEdge C k) ∨
      Site.edge (selectedV656XEdge C k) ≤ selectedV656XSite W := by
  apply (selectedV656XStar_iff C k (selectedV656XSite W)).2
  rw [selectedV656XSite_exact]
  exact W.common.2 k hk

theorem selectedV656XNoDirect {n : Nat} {C : C60F108BothFaceContexts n} {i j : Fin n}
    (W : C60F112DistinctEdgeOverlap C i j) :
    ¬ Site.edge (selectedV656XEdge C i) ≤ Site.edge (selectedV656XEdge C j) := by
  intro h
  change selectedV656XEdge C i = selectedV656XEdge C j at h
  exact W.edge_ne (edgeEquiv.symm.injective h)

def selectedV656XNativeSites {n : Nat} {C : C60F108BothFaceContexts n} {i j : Fin n}
    (p : C60F112WitnessedOverlapPath C i j) : List Site :=
  (c60F112WitnessedOverlapSites p).map selectedV608SiteEquiv.symm

theorem selectedV656XNativeSites_exact {n : Nat} {C : C60F108BothFaceContexts n} {i j : Fin n}
    (p : C60F112WitnessedOverlapPath C i j) :
    (selectedV656XNativeSites p).map selectedV608SiteEquiv = c60F112WitnessedOverlapSites p := by
  unfold selectedV656XNativeSites
  rw [List.map_map]
  simp only [Function.comp_apply, Equiv.apply_symm_apply, List.map_id_fun]

section Higher
variable {n : Nat} {C : C60F108BothFaceContexts n} {a b : Fin 9}

/-- This additional datum is indexed by the actual historical overlap,
not by a synthetic edge between two unrelated charts. -/
abbrev SelectedV656XStepData (w : Fin n → SelectedV613Three a b) :=
  ∀ (i j : Fin n), C60F112DistinctEdgeOverlap C i j → SelectedV620FormalFour (w i) (w j)

def selectedV656XPathFour (w : Fin n → SelectedV613Three a b)
    (S : SelectedV656XStepData (C := C) w) {i j : Fin n}
    (p : C60F112WitnessedOverlapPath C i j) : SelectedV620FormalFour (w i) (w j) := by
  induction p with
  | nil i => exact .ident (w i)
  | @step i j k W _ ih => exact .trans (S i j W) ih

/-- Concatenation is compared after actual realization at any physical flag.
The two four-cell histories are retained and compared by a formal five-cell. -/
def selectedV656XAppendFive (w : Fin n → SelectedV613Three a b)
    (S : SelectedV656XStepData (C := C) w) {i j k : Fin n}
    (p : C60F112WitnessedOverlapPath C i j) (q : C60F112WitnessedOverlapPath C j k)
    (e : Edge) (l m : Bool) : NativeV621Five
      (selectedV621RealizeFour e l m (selectedV656XPathFour w S (c60F112WitnessedOverlapAppend p q)))
      (.trans (selectedV621RealizeFour e l m (selectedV656XPathFour w S p))
        (selectedV621RealizeFour e l m (selectedV656XPathFour w S q))) := by
  induction p with
  | nil _ =>
      exact .symm (.vLeft (selectedV621RealizeFour e l m (selectedV656XPathFour w S q)))
  | @step i j k W tail ih =>
      let alpha := selectedV621RealizeFour e l m (S i j W)
      let beta := selectedV621RealizeFour e l m (selectedV656XPathFour w S tail)
      let gamma := selectedV621RealizeFour e l m (selectedV656XPathFour w S q)
      exact .trans (.vcomp (.refl alpha) ih) (.symm (.vAssoc alpha beta gamma))

/-- Reanchor the actual v6.55W common-source witness, without changing
either native term or identifying its two physical face types. -/
def selectedV656XReanchor {e : Edge} {l : Bool} {A : SelectedV655WPair e l a b}
    (J : SelectedV655WJoint A) {u : SelectedV613Three a b}
    (alpha : SelectedV620FormalFour J.common u) : SelectedV655WJoint A where
  common := u
  witness m := .trans (J.witness m) (selectedV621RealizeFour e l m alpha)

def selectedV656XReanchorRoundTrip {e : Edge} {l : Bool} {A : SelectedV655WPair e l a b}
    (J : SelectedV655WJoint A) {u : SelectedV613Three a b}
    (alpha : SelectedV620FormalFour J.common u) (m : Bool) :
    NativeV621Five
      ((selectedV656XReanchor (selectedV656XReanchor J alpha) (.reverse alpha)).witness m)
      (J.witness m) := by
  let z := selectedV621RealizeFour e l m alpha
  exact .trans (.vAssoc (J.witness m) z (.reverse z))
    (.trans (.vcomp (.refl (J.witness m)) (.vInvRight z)) (.vRight (J.witness m)))

variable {side : Fin n → Bool}
variable {A : (k : Fin n) → SelectedV655WPair (selectedV656XEdge C k) (side k) a b}

def selectedV656XAtRoot (J : (k : Fin n) → SelectedV655WJoint (A k))
    (S : SelectedV656XStepData (C := C) (fun k => (J k).common))
    {root k : Fin n} (p : C60F112WitnessedOverlapPath C root k) :
    SelectedV655WJoint (A k) :=
  selectedV656XReanchor (J k) (.reverse (selectedV656XPathFour (fun t => (J t).common) S p))

theorem selectedV656XAtRoot_common (J : (k : Fin n) → SelectedV655WJoint (A k))
    (S : SelectedV656XStepData (C := C) (fun k => (J k).common))
    {root k : Fin n} (p : C60F112WitnessedOverlapPath C root k) :
    (selectedV656XAtRoot J S p).common = (J root).common := rfl

/-- On any supplied rooted family of actual paths, produce a single
common raw source for all charts with the respective typed witnesses. -/
theorem selectedV656XRootedRecovery (J : (k : Fin n) → SelectedV655WJoint (A k))
    (S : SelectedV656XStepData (C := C) (fun k => (J k).common)) (root : Fin n)
    (paths : (k : Fin n) → C60F112WitnessedOverlapPath C root k) :
    ∃ u : SelectedV613Three a b, ∀ (k : Fin n) (m : Bool),
      Nonempty (NativeV621Four (A k m).term
        (selectedV613Realize (selectedV656XEdge C k) (side k) m u)) := by
  refine ⟨(J root).common, ?_⟩
  intro k m
  exact ⟨(selectedV656XAtRoot J S (paths k)).witness m⟩

def selectedV656XCommonWord (u : SelectedV613Three a b) :
    NativeK5UniversalWordQuotient (D := Site) (E := Site) :=
  nativeK5UniversalWordClass (D := Site) (E := Site) (selectedV613Word u)

theorem selectedV656XRealizeWord (e : Edge) (l m : Bool) (u : SelectedV613Three a b) :
    selectedV655WWordClass (q := (e,l,m))
      (nativeV622Object (selectedV613Realize e l m u)) = selectedV656XCommonWord u :=
  congrArg (nativeK5UniversalWordClass (D := Site) (E := Site)) (selectedV613Realize_word e l m u)

theorem selectedV656XFormalWord (e : Edge) (l m : Bool) {u v : SelectedV613Three a b}
    (alpha : SelectedV620FormalFour u v) :
    selectedV656XCommonWord u = selectedV656XCommonWord v := by
  let x : SelectedV623Local (e,l,m) a b := nativeV622Object (selectedV613Realize e l m u)
  let y : SelectedV623Local (e,l,m) a b := nativeV622Object (selectedV613Realize e l m v)
  exact (selectedV656XRealizeWord e l m u).symm.trans
    ((selectedV655WFour_word (q := (e,l,m)) (x := x) (y := y)
      (selectedV621RealizeFour e l m alpha)).trans (selectedV656XRealizeWord e l m v))

theorem selectedV656XJointWord {e : Edge} {l : Bool} {B : SelectedV655WPair e l a b}
    (J : SelectedV655WJoint B) (m : Bool) :
    selectedV655WWordClass (B m) = selectedV656XCommonWord J.common := by
  let y : SelectedV623Local (e,l,m) a b := nativeV622Object (selectedV613Realize e l m J.common)
  exact (selectedV655WFour_word (q := (e,l,m)) (x := B m) (y := y)
    (J.witness m)).trans (selectedV656XRealizeWord e l m J.common)

theorem selectedV656XCrossWord (J : (k : Fin n) → SelectedV655WJoint (A k))
    (S : SelectedV656XStepData (C := C) (fun k => (J k).common))
    {i j : Fin n} (p : C60F112WitnessedOverlapPath C i j) (l m : Bool) :
    selectedV655WWordClass (A i l) = selectedV655WWordClass (A j m) := by
  exact (selectedV656XJointWord (J i) l).trans
    ((selectedV656XFormalWord (selectedV656XEdge C i) (side i) l
      (selectedV656XPathFour (fun k => (J k).common) S p)).trans
      (selectedV656XJointWord (J j) m).symm)

theorem selectedV656XCrossObstruction (J : (k : Fin n) → SelectedV655WJoint (A k))
    {i j : Fin n} (p : C60F112WitnessedOverlapPath C i j) (l m : Bool)
    (h : selectedV655WWordClass (A i l) ≠ selectedV655WWordClass (A j m)) :
    ¬ Nonempty (SelectedV656XStepData (C := C) (fun k => (J k).common)) := by
  rintro ⟨S⟩
  exact h (selectedV656XCrossWord J S p l m)
end Higher

#print axioms selectedV656XEdge
#print axioms selectedV656XEdge_exact
#print axioms selectedV656XEdge_surj
#print axioms selectedV656XSite
#print axioms selectedV656XSite_exact
#print axioms selectedV656XStar_iff
#print axioms selectedV656XActualOverlap
#print axioms selectedV656XNoDirect
#print axioms selectedV656XNativeSites
#print axioms selectedV656XNativeSites_exact
#print axioms SelectedV656XStepData
#print axioms selectedV656XPathFour
#print axioms selectedV656XAppendFive
#print axioms selectedV656XReanchor
#print axioms selectedV656XReanchorRoundTrip
#print axioms selectedV656XAtRoot
#print axioms selectedV656XAtRoot_common
#print axioms selectedV656XRootedRecovery
#print axioms selectedV656XCommonWord
#print axioms selectedV656XRealizeWord
#print axioms selectedV656XFormalWord
#print axioms selectedV656XJointWord
#print axioms selectedV656XCrossWord
#print axioms selectedV656XCrossObstruction
end
end KUOS.Architecture.QiC60SharedEdgeV656X
