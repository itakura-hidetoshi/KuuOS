import KUOS.Architecture.QiC60NativeRootedPathCoherenceV6_57

/-!
Qi v6.58 R1: finite actual C60 overlap generators, and the exact
finite-generator root equation criterion for formal path independence.
The index remembers the shared physical site, not merely an edge pair.
Only existing v6.21 formal five-cells are used. No geometric filler,
unconditional flatness, arbitrary F47 lift or hyperdescent is claimed.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV658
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
open KUOS.Architecture.QiC60SharedEdgeV656N
open KUOS.Architecture.QiC60SharedEdgeV657
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

/-- Computable decision over the original physical incidence predicate. -/
def selectedV658FaceDec (e : Edge) (f : Polygon) : Decidable (edgeOnFace e f) := by
  cases e <;> cases f <;> unfold edgeOnFace <;> infer_instance

def selectedV658StarDec (e : Edge) (s : Site) : Decidable (star e s) := by
  cases s with
  | vertex d =>
    change Decidable ((d = (edgeEndpoints e).1 ∨ d = (edgeEndpoints e).2) ∨ False)
    infer_instance
  | edge f =>
    change Decidable (f = e ∨ e = f)
    infer_instance
  | face f =>
    change Decidable (False ∨ edgeOnFace e f)
    letI := selectedV658FaceDec e f
    infer_instance

def selectedV658StarEdges (s : Site) : Finset Edge := by
  letI : DecidablePred (fun e : Edge => star e s) := fun e => selectedV658StarDec e s
  exact Finset.univ.filter (fun e => star e s)

theorem selectedV658MemStar (s : Site) (e : Edge) :
    e ∈ selectedV658StarEdges s ↔ star e s := by
  unfold selectedV658StarEdges
  simp only [Finset.mem_filter, Finset.mem_univ, true_and]

/-- Ordered distinct edge pairs at each actual common site. -/
def selectedV658Generators : Finset (Σ _ : Site, Edge × Edge) :=
  (Finset.univ : Finset Site).sigma (fun s => (selectedV658StarEdges s).offDiag)

abbrev SelectedV658Index := ↥selectedV658Generators

abbrev SelectedV658Generator := Σ e : Edge, Σ f : Edge, SharedSite e f

def selectedV658GeneratorEquiv : SelectedV658Generator ≃ SelectedV658Index where
  toFun g :=
    ⟨⟨g.2.2.common, (g.1, g.2.1)⟩,
      Finset.mem_sigma.mpr ⟨Finset.mem_univ _,
        Finset.mem_offDiag.mpr
          ⟨(selectedV658MemStar _ _).2 g.2.2.first,
            (selectedV658MemStar _ _).2 g.2.2.second, g.2.2.distinct⟩⟩⟩
  invFun t := by
    have h := Finset.mem_offDiag.mp (Finset.mem_sigma.mp t.property).2
    exact ⟨t.val.2.1, t.val.2.2,
      ⟨h.2.2, t.val.1, (selectedV658MemStar _ _).1 h.1,
        (selectedV658MemStar _ _).1 h.2.1⟩⟩
  left_inv g := by
    rcases g with ⟨e, f, W⟩
    cases W
    rfl
  right_inv t := by
    rcases t with ⟨⟨s, e, f⟩, h⟩
    rfl

instance selectedV658GeneratorFintype : Fintype SelectedV658Generator :=
  Fintype.ofEquiv SelectedV658Index selectedV658GeneratorEquiv.symm

/-- Kernel finite decision: never native evaluation or a cardinality axiom. -/
theorem selectedV658IndexCount : selectedV658Generators.card = 1200 := by
  decide

theorem selectedV658GeneratorCount : Fintype.card SelectedV658Generator = 1200 := by
  calc
    _ = Fintype.card SelectedV658Index := Fintype.card_congr selectedV658GeneratorEquiv
    _ = selectedV658Generators.card := Fintype.card_coe _
    _ = 1200 := selectedV658IndexCount

variable {a b : Fin 9}

/-- Existing chosen physical paths provide a root potential. The finite
condition compares each generator followed by the target root path
with the source root path, at one fixed actual receiver. -/
def SelectedV658FiniteCheck (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (root x : Edge) (i j : Bool) : Prop :=
  ∀ g : SelectedV658Generator,
    Nonempty (NativeV621Five
      (.trans (selectedV621RealizeFour x i j (S g.1 g.2.1 g.2.2))
        (selectedV621RealizeFour x i j (selectedV657FromSteps w S root g.2.1)))
      (selectedV621RealizeFour x i j (selectedV657FromSteps w S root g.1)))

def SelectedV658PathIndependent (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool) : Prop :=
  ∀ (e f : Edge) (p q : Quiver.Path e f),
    Nonempty (NativeV621Five
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S p))
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S q)))

/-- Cancel the target root path using only the certified formal five-cell
vertical groupoid laws. No raw four-cell equality is inferred. -/
def selectedV658AlignedOfFinite (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (root x : Edge) (i j : Bool)
    (H : SelectedV658FiniteCheck w S root x i j) :
    SelectedV657Aligned S (selectedV657FromSteps w S root) x i j := by
  intro e f W
  let A := selectedV621RealizeFour x i j (S e f W)
  let B := selectedV621RealizeFour x i j (selectedV657FromSteps w S root f)
  let C := selectedV621RealizeFour x i j (selectedV657FromSteps w S root e)
  have K : NativeV621Five (.trans A B) C := Classical.choice (H ⟨e, f, W⟩)
  exact .trans (.symm (.vRight A))
    (.trans (.vcomp (.refl A) (.symm (.vInvRight B)))
      (.trans (.symm (.vAssoc A B (.reverse B)))
        (.vcomp K (.refl (.reverse B)))))

theorem selectedV658PathOfFinite (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (root x : Edge) (i j : Bool)
    (H : SelectedV658FiniteCheck w S root x i j) :
    SelectedV658PathIndependent w S x i j := by
  intro e f p q
  exact ⟨selectedV657PathIndependent S (selectedV657FromSteps w S root)
    x i j (selectedV658AlignedOfFinite w S root x i j H) p q⟩

theorem selectedV658FiniteOfPath (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (root x : Edge) (i j : Bool)
    (H : SelectedV658PathIndependent w S x i j) :
    SelectedV658FiniteCheck w S root x i j := by
  rintro ⟨e, f, W⟩
  let p : Quiver.Path e f := .cons .nil W
  let q := selectedV656NBetween f root
  let A := selectedV621RealizeFour x i j (S e f W)
  let B := selectedV621RealizeFour x i j (selectedV657FromSteps w S root f)
  obtain ⟨K⟩ := H e root (p.comp q) (selectedV656NBetween e root)
  exact ⟨.trans (.symm (.vcomp (.vLeft A) (.refl B)))
    (.trans (.symm (selectedV656NAppendFive w S p q x i j)) K)⟩

/-- All arbitrary finite paths are compared iff every actual generator
has its root equation. The root and receiver are arbitrary but fixed. -/
theorem selectedV658Finite_iff (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (root x : Edge) (i j : Bool) :
    SelectedV658FiniteCheck w S root x i j ↔
      SelectedV658PathIndependent w S x i j :=
  ⟨selectedV658PathOfFinite w S root x i j,
    selectedV658FiniteOfPath w S root x i j⟩

theorem selectedV658GeneratorObstruction (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (root x : Edge) (i j : Bool)
    (g : SelectedV658Generator)
    (h : ¬ Nonempty (NativeV621Five
      (.trans (selectedV621RealizeFour x i j (S g.1 g.2.1 g.2.2))
        (selectedV621RealizeFour x i j (selectedV657FromSteps w S root g.2.1)))
      (selectedV621RealizeFour x i j (selectedV657FromSteps w S root g.1)))) :
    ¬ SelectedV658PathIndependent w S x i j :=
  fun H => h (selectedV658FiniteOfPath w S root x i j H g)

/-- Root choice does not change the finite test's truth value. -/
theorem selectedV658RootIndependent (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (r t x : Edge) (i j : Bool) :
    SelectedV658FiniteCheck w S r x i j ↔ SelectedV658FiniteCheck w S t x i j :=
  (selectedV658Finite_iff w S r x i j).trans (selectedV658Finite_iff w S t x i j).symm

#print axioms selectedV658FaceDec
#print axioms selectedV658StarDec
#print axioms selectedV658StarEdges
#print axioms selectedV658MemStar
#print axioms selectedV658Generators
#print axioms SelectedV658Index
#print axioms SelectedV658Generator
#print axioms selectedV658GeneratorEquiv
#print axioms selectedV658GeneratorFintype
#print axioms selectedV658IndexCount
#print axioms selectedV658GeneratorCount
#print axioms SelectedV658FiniteCheck
#print axioms SelectedV658PathIndependent
#print axioms selectedV658AlignedOfFinite
#print axioms selectedV658PathOfFinite
#print axioms selectedV658FiniteOfPath
#print axioms selectedV658Finite_iff
#print axioms selectedV658GeneratorObstruction
#print axioms selectedV658RootIndependent
end
end KUOS.Architecture.QiC60SharedEdgeV658
