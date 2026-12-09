import KUOS.Architecture.QiC60WeakIncidenceWitnessTransportV6_55W
import Kuu.F112.Overlap

/-!
Qi v6.56N R1: separate native-carrier candidate after v6.56X R2.
R2's old F108 context and F112 path depend on six historical
native evaluation axioms; preserve that exact failed candidate.
Reuse the already existing SharedSite and Quiver.Path Edge, not a new
overlap grammar. Compare the physical overlap geometry with F106 using
v6.08's constructorwise incidence equivalence. Construct actual paths
between every pair of the ninety native physical edges.
Given typed common four-cells for the actual overlaps, compose and
reanchor the original v6.55W evidence. Neither old F108 path-context
equivalence nor arbitrary F47 source lifting is claimed.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory
open Kuu.F112.Physical
open KUOS.F112ActualHistoricalF36F40BridgeP4.GenuineOriginalC60Geometry
open KUOS.DependentOriginationTruncatedIcosahedralEdgesV3_85
open KUOS.DependentOriginationC60PhysicalIncidenceHigherNerveV5_223
open KUOS.DependentOriginationC60KuuActualIncidenceOverlapRefinementV5_260
open KUOS.Architecture.QiC60IncidenceV608Core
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

/-- Exactly F106's star predicate, without the old F108 source context. -/
theorem selectedV656NStar_iff (e : Edge) (s : Site) :
    star e s ↔ c60F106IncidenceStar (edgeEquiv e) (selectedV608SiteEquiv s) := by
  change (s ≤ Site.edge e ∨ Site.edge e ≤ s) ↔
    (selectedV608SiteEquiv s ≤ selectedV608SiteEquiv (Site.edge e) ∨
     selectedV608SiteEquiv (Site.edge e) ≤ selectedV608SiteEquiv s)
  exact or_congr (selectedV608Incidence_iff s _) (selectedV608Incidence_iff _ s)

abbrev SelectedV656NOldOverlap (e f : Edge) :=
  {s : C60F69PhysicalCellSite // edgeEquiv e ≠ edgeEquiv f ∧
    c60F106IncidenceStar (edgeEquiv e) s ∧ c60F106IncidenceStar (edgeEquiv f) s}

def selectedV656NToOld {e f : Edge} (W : SharedSite e f) : SelectedV656NOldOverlap e f :=
  ⟨selectedV608SiteEquiv W.common, fun h => W.distinct (edgeEquiv.injective h),
    (selectedV656NStar_iff e W.common).1 W.first,
    (selectedV656NStar_iff f W.common).1 W.second⟩

def selectedV656NFromOld {e f : Edge} (W : SelectedV656NOldOverlap e f) : SharedSite e f where
  distinct := fun h => W.property.1 (congrArg edgeEquiv h)
  common := selectedV608SiteEquiv.symm W.val
  first := (selectedV656NStar_iff e _).2 (by
    rw [Equiv.apply_symm_apply]
    exact W.property.2.1)
  second := (selectedV656NStar_iff f _).2 (by
    rw [Equiv.apply_symm_apply]
    exact W.property.2.2)

theorem selectedV656NShared_ext {e f : Edge} {W V : SharedSite e f}
    (h : W.common = V.common) : W = V := by
  cases W
  cases V
  cases h
  rfl

def selectedV656NOverlapEquiv (e f : Edge) : SharedSite e f ≃ SelectedV656NOldOverlap e f where
  toFun := selectedV656NToOld
  invFun := selectedV656NFromOld
  left_inv W := selectedV656NShared_ext (selectedV608SiteEquiv.symm_apply_apply W.common)
  right_inv W := Subtype.ext (selectedV608SiteEquiv.apply_symm_apply W.val)

theorem selectedV656NNoDirect {e f : Edge} (W : SharedSite e f) :
    ¬ Nonempty (Site.edge e ⟶ Site.edge f) :=
  no_original_direct_edge_arrow W.distinct

/-- Reuse the existing free category of actual native SharedSite edges. -/
def selectedV656NSites {e f : Edge} (p : Quiver.Path e f) : List Site :=
  match p with
  | .nil => []
  | .cons prior W => selectedV656NSites prior ++ [W.common]

theorem selectedV656NSites_comp {e f g : Edge} (p : Quiver.Path e f) (q : Quiver.Path f g) :
    selectedV656NSites (p.comp q) = selectedV656NSites p ++ selectedV656NSites q := by
  induction q with
  | nil => simp [selectedV656NSites]
  | cons q W ih =>
      rw [Quiver.Path.comp_cons]
      simp only [selectedV656NSites, ih, List.append_assoc]

def selectedV656NOldSites {e f : Edge} (p : Quiver.Path e f) : List C60F69PhysicalCellSite :=
  (selectedV656NSites p).map selectedV608SiteEquiv

theorem selectedV656NOldSites_roundtrip {e f : Edge} (p : Quiver.Path e f) :
    (selectedV656NOldSites p).map selectedV608SiteEquiv.symm = selectedV656NSites p := by
  have hlist : ∀ xs : List Site,
      (xs.map selectedV608SiteEquiv).map selectedV608SiteEquiv.symm = xs := by
    intro xs
    induction xs with
    | nil => rfl
    | cons s tail ih =>
        change selectedV608SiteEquiv.symm (selectedV608SiteEquiv s) ::
          (tail.map selectedV608SiteEquiv).map selectedV608SiteEquiv.symm = s :: tail
        rw [Equiv.symm_apply_apply, ih]
  exact hlist (selectedV656NSites p)

def selectedV656NPhysicalPath {e f : Edge} (p : Quiver.Path e f) :
    Kuu.F112.Physical.Zigzag (Site.edge e) (Site.edge f) :=
  witnessedOverlapPaths.map (X := e) (Y := f) p

/-- Actual shared site: identity only for equal edges, otherwise the
existing proof-relevant SharedSite generator. -/
def selectedV656NViaSite {e f : Edge} (s : Site) (he : star e s) (hf : star f s) :
    Quiver.Path e f := by
  by_cases h : e = f
  · subst f
    exact .nil
  · exact .cons .nil (show SharedSite e f from ⟨h, s, he, hf⟩)

def selectedV656NSwap {e f : Edge} (W : SharedSite e f) : SharedSite f e :=
  ⟨Ne.symm W.distinct, W.common, W.second, W.first⟩

def selectedV656NReverse {e f : Edge} (p : Quiver.Path e f) : Quiver.Path f e := by
  induction p with
  | nil => exact .nil
  | cons p W ih =>
      exact (Quiver.Path.cons .nil (selectedV656NSwap W)).comp ih

/-- The actual five slots at each original vertex enumerate its darts.
The small finite check is a kernel decision, not native evaluation. -/
theorem selectedV656NDartSlot : ∀ d : Dart, ∃ s : Slot, incidentDart d.endpoint s = d := by
  decide

def selectedV656NAnchor (v : Vertex) : Edge := .around ⟨v, .s0⟩

def selectedV656NWithinPentagon (v : Vertex) (s t : Slot) :
    Quiver.Path (Edge.around ⟨v,s⟩) (Edge.around ⟨v,t⟩) :=
  selectedV656NViaSite (Site.face (.pentagon v))
    (Or.inr (flag_edge_face (.around ⟨v,s⟩) false))
    (Or.inr (flag_edge_face (.around ⟨v,t⟩) false))

def selectedV656NDartToAnchor (d : Dart) :
    Quiver.Path (Edge.cross d.edge) (selectedV656NAnchor d.endpoint) := by
  let s := Classical.choose (selectedV656NDartSlot d)
  have hs : incidentDart d.endpoint s = d := Classical.choose_spec (selectedV656NDartSlot d)
  have h₁ : star (.cross d.edge) (.vertex d) := by
    left
    cases d with
    | first e => exact Or.inl rfl
    | second e => exact Or.inr rfl
  have h₂ : star (.around ⟨d.endpoint,s⟩) (.vertex d) := by
    left
    exact Or.inl hs.symm
  exact (selectedV656NViaSite (Site.vertex d) h₁ h₂).comp
    (selectedV656NWithinPentagon d.endpoint s .s0)

def selectedV656NAcross (e : OrigEdge) :
    Quiver.Path (selectedV656NAnchor (endpoints e).1) (selectedV656NAnchor (endpoints e).2) :=
  (selectedV656NReverse (selectedV656NDartToAnchor (.first e))).comp
    (selectedV656NDartToAnchor (.second e))

/-- Same explicit north/upper/lower/south routes as the genuine incidence
connectedness argument of v6.28, now retaining the actual edge paths. -/
def selectedV656NFromNorth (v : Vertex) :
    Quiver.Path (selectedV656NAnchor .north) (selectedV656NAnchor v) := by
  cases v with
  | north => exact .nil
  | upper i => exact selectedV656NAcross (.northSpoke i)
  | lower i =>
      exact (selectedV656NAcross (.northSpoke i)).comp (selectedV656NAcross (.crossAligned i))
  | south =>
      exact ((selectedV656NAcross (.northSpoke 0)).comp (selectedV656NAcross (.crossAligned 0))).comp
        (selectedV656NReverse (selectedV656NAcross (.southSpoke 0)))

def selectedV656NToEdge (e : Edge) : Quiver.Path (selectedV656NAnchor .north) e := by
  cases e with
  | cross o =>
      exact (selectedV656NFromNorth (endpoints o).1).comp
        (selectedV656NReverse (selectedV656NDartToAnchor (.first o)))
  | around a =>
      exact (selectedV656NFromNorth a.center).comp
        (selectedV656NWithinPentagon a.center .s0 a.slot)

def selectedV656NBetween (e f : Edge) : Quiver.Path e f :=
  (selectedV656NReverse (selectedV656NToEdge e)).comp (selectedV656NToEdge f)

theorem selectedV656NAllEdgesConnected (e f : Edge) : Nonempty (Quiver.Path e f) :=
  ⟨selectedV656NBetween e f⟩

section Higher
variable {a b : Fin 9}

/-- Extra typed comparisons on actual overlap generators; existence is
not inferred from incidence, F47 shadow, or word equality. -/
abbrev SelectedV656NStepData (w : Edge → SelectedV613Three a b) :=
  ∀ (e f : Edge), SharedSite e f → SelectedV620FormalFour (w e) (w f)

def selectedV656NPathFour (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) {e f : Edge} (p : Quiver.Path e f) :
    SelectedV620FormalFour (w e) (w f) := by
  induction p with
  | nil => exact .ident (w e)
  | cons p W ih => exact .trans ih (S _ _ W)

def selectedV656NAppendFive (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) {e f g : Edge}
    (p : Quiver.Path e f) (q : Quiver.Path f g) (x : Edge) (i j : Bool) :
    NativeV621Five
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S (p.comp q)))
      (.trans (selectedV621RealizeFour x i j (selectedV656NPathFour w S p))
        (selectedV621RealizeFour x i j (selectedV656NPathFour w S q))) := by
  induction q with
  | nil =>
      exact .symm (.vRight (selectedV621RealizeFour x i j (selectedV656NPathFour w S p)))
  | cons q W ih =>
      let alpha := selectedV621RealizeFour x i j (selectedV656NPathFour w S p)
      let beta := selectedV621RealizeFour x i j (selectedV656NPathFour w S q)
      let gamma := selectedV621RealizeFour x i j (S _ _ W)
      exact .trans (.vcomp ih (.refl gamma)) (.vAssoc alpha beta gamma)

def selectedV656NReanchor {e : Edge} {l : Bool} {A : SelectedV655WPair e l a b}
    (J : SelectedV655WJoint A) {u : SelectedV613Three a b}
    (alpha : SelectedV620FormalFour J.common u) : SelectedV655WJoint A where
  common := u
  witness m := .trans (J.witness m) (selectedV621RealizeFour e l m alpha)

def selectedV656NReanchorRoundTrip {e : Edge} {l : Bool} {A : SelectedV655WPair e l a b}
    (J : SelectedV655WJoint A) {u : SelectedV613Three a b}
    (alpha : SelectedV620FormalFour J.common u) (m : Bool) :
    NativeV621Five
      ((selectedV656NReanchor (selectedV656NReanchor J alpha) (.reverse alpha)).witness m)
      (J.witness m) := by
  let z := selectedV621RealizeFour e l m alpha
  exact .trans (.vAssoc (J.witness m) z (.reverse z))
    (.trans (.vcomp (.refl (J.witness m)) (.vInvRight z)) (.vRight (J.witness m)))


variable {side : Edge → Bool}
variable {A : (e : Edge) → SelectedV655WPair e (side e) a b}

def selectedV656NAtRoot (J : (e : Edge) → SelectedV655WJoint (A e))
    (S : SelectedV656NStepData (fun e => (J e).common))
    {root e : Edge} (p : Quiver.Path root e) :
    SelectedV655WJoint (A e) :=
  selectedV656NReanchor (J e) (.reverse (selectedV656NPathFour (fun t => (J t).common) S p))

theorem selectedV656NAtRoot_common (J : (e : Edge) → SelectedV655WJoint (A e))
    (S : SelectedV656NStepData (fun e => (J e).common))
    {root e : Edge} (p : Quiver.Path root e) :
    (selectedV656NAtRoot J S p).common = (J root).common := rfl

/-- Every one of the ninety actual edges has a root path by construction.
The ONLY additional higher data are the joint witnesses and typed
overlap comparisons; no path-connectivity assumption is needed. -/
theorem selectedV656NRootedRecovery (J : (e : Edge) → SelectedV655WJoint (A e))
    (S : SelectedV656NStepData (fun e => (J e).common)) (root : Edge) :
    ∃ u : SelectedV613Three a b, ∀ (e : Edge) (m : Bool),
      Nonempty (NativeV621Four (A e m).term (selectedV613Realize e (side e) m u)) := by
  refine ⟨(J root).common, ?_⟩
  intro e m
  exact ⟨(selectedV656NAtRoot J S (selectedV656NBetween root e)).witness m⟩

def selectedV656NCommonWord (u : SelectedV613Three a b) :
    NativeK5UniversalWordQuotient (D := Site) (E := Site) :=
  nativeK5UniversalWordClass (D := Site) (E := Site) (selectedV613Word u)

theorem selectedV656NRealizeWord (e : Edge) (l m : Bool) (u : SelectedV613Three a b) :
    selectedV655WWordClass (q := (e,l,m))
      (nativeV622Object (selectedV613Realize e l m u)) = selectedV656NCommonWord u :=
  congrArg (nativeK5UniversalWordClass (D := Site) (E := Site)) (selectedV613Realize_word e l m u)

theorem selectedV656NFormalWord (e : Edge) (l m : Bool) {u v : SelectedV613Three a b}
    (alpha : SelectedV620FormalFour u v) :
    selectedV656NCommonWord u = selectedV656NCommonWord v := by
  let x : SelectedV623Local (e,l,m) a b := nativeV622Object (selectedV613Realize e l m u)
  let y : SelectedV623Local (e,l,m) a b := nativeV622Object (selectedV613Realize e l m v)
  exact (selectedV656NRealizeWord e l m u).symm.trans
    ((selectedV655WFour_word (q := (e,l,m)) (x := x) (y := y)
      (selectedV621RealizeFour e l m alpha)).trans (selectedV656NRealizeWord e l m v))

theorem selectedV656NJointWord {e : Edge} {l : Bool} {B : SelectedV655WPair e l a b}
    (J : SelectedV655WJoint B) (m : Bool) :
    selectedV655WWordClass (B m) = selectedV656NCommonWord J.common := by
  let y : SelectedV623Local (e,l,m) a b := nativeV622Object (selectedV613Realize e l m J.common)
  exact (selectedV655WFour_word (q := (e,l,m)) (x := B m) (y := y)
    (J.witness m)).trans (selectedV656NRealizeWord e l m J.common)


theorem selectedV656NCrossWord (J : (e : Edge) → SelectedV655WJoint (A e))
    (S : SelectedV656NStepData (fun e => (J e).common))
    (e f : Edge) (l m : Bool) :
    selectedV655WWordClass (A e l) = selectedV655WWordClass (A f m) := by
  exact (selectedV656NJointWord (J e) l).trans
    ((selectedV656NFormalWord e (side e) l
      (selectedV656NPathFour (fun k => (J k).common) S (selectedV656NBetween e f))).trans
      (selectedV656NJointWord (J f) m).symm)

theorem selectedV656NCrossObstruction (J : (e : Edge) → SelectedV655WJoint (A e))
    (e f : Edge) (l m : Bool)
    (h : selectedV655WWordClass (A e l) ≠ selectedV655WWordClass (A f m)) :
    ¬ Nonempty (SelectedV656NStepData (fun e => (J e).common)) := by
  rintro ⟨S⟩
  exact h (selectedV656NCrossWord J S e f l m)
end Higher

#print axioms selectedV656NStar_iff
#print axioms SelectedV656NOldOverlap
#print axioms selectedV656NToOld
#print axioms selectedV656NFromOld
#print axioms selectedV656NShared_ext
#print axioms selectedV656NOverlapEquiv
#print axioms selectedV656NNoDirect
#print axioms selectedV656NSites
#print axioms selectedV656NSites_comp
#print axioms selectedV656NOldSites
#print axioms selectedV656NOldSites_roundtrip
#print axioms selectedV656NPhysicalPath
#print axioms selectedV656NViaSite
#print axioms selectedV656NSwap
#print axioms selectedV656NReverse
#print axioms selectedV656NDartSlot
#print axioms selectedV656NAnchor
#print axioms selectedV656NWithinPentagon
#print axioms selectedV656NDartToAnchor
#print axioms selectedV656NAcross
#print axioms selectedV656NFromNorth
#print axioms selectedV656NToEdge
#print axioms selectedV656NBetween
#print axioms selectedV656NAllEdgesConnected
#print axioms SelectedV656NStepData
#print axioms selectedV656NPathFour
#print axioms selectedV656NAppendFive
#print axioms selectedV656NReanchor
#print axioms selectedV656NReanchorRoundTrip
#print axioms selectedV656NAtRoot
#print axioms selectedV656NAtRoot_common
#print axioms selectedV656NRootedRecovery
#print axioms selectedV656NCommonWord
#print axioms selectedV656NRealizeWord
#print axioms selectedV656NFormalWord
#print axioms selectedV656NJointWord
#print axioms selectedV656NCrossWord
#print axioms selectedV656NCrossObstruction
end
end KUOS.Architecture.QiC60SharedEdgeV656N
