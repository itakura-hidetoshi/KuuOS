import KUOS.Architecture.QiC60NativeWitnessedHigherTransportV6_56N
import KUOS.Architecture.QiC60SharedEdgeRawRecoveryBoundaryV6_55H

/-!
Qi v6.57 R1: rooted transport over the actual F112 witnessed overlap paths.
The comparison at an actual overlap is constructed from a supplied common
root potential. Arbitrary step data are compared only under explicit
generator-level five-cell alignment. The nonconstant cycle family uses the
certified H collapse of the genuine nine-face cycle. No old geometric
five-cell, arbitrary F47 lift, or general hyperdescent is asserted.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV657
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
open KUOS.Architecture.QiC60SharedEdgeV655H
open KUOS.Architecture.QiC60SharedEdgeV655W
open KUOS.Architecture.QiC60SharedEdgeV656N
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

variable {a b : Fin 9}

/-- A typed potential is evidence, not a word-class equality. -/
abbrev SelectedV657Potential (w : Edge → SelectedV613Three a b)
    (u : SelectedV613Three a b) :=
  (e : Edge) → SelectedV620FormalFour (w e) u

def selectedV657Bridge {w : Edge → SelectedV613Three a b}
    {u : SelectedV613Three a b} (R : SelectedV657Potential w u)
    (e f : Edge) : SelectedV620FormalFour (w e) (w f) :=
  .trans (R e) (.reverse (R f))

def selectedV657Steps {w : Edge → SelectedV613Three a b}
    {u : SelectedV613Three a b} (R : SelectedV657Potential w u) :
    SelectedV656NStepData w :=
  fun e f _ => selectedV657Bridge R e f

/-- Actual connectedness supplies a potential at any chosen edge from
given typed overlap comparisons. This is not path independence. -/
def selectedV657FromSteps (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (root : Edge) :
    SelectedV657Potential w (w root) :=
  fun e => selectedV656NPathFour w S (selectedV656NBetween e root)

theorem selectedV657Existence_iff (w : Edge → SelectedV613Three a b)
    (root : Edge) : Nonempty (SelectedV656NStepData w) ↔
      Nonempty (SelectedV657Potential w (w root)) := by
  constructor
  · rintro ⟨S⟩
    exact ⟨selectedV657FromSteps w S root⟩
  · rintro ⟨R⟩
    exact ⟨selectedV657Steps R⟩

def selectedV657BridgeUnit {w : Edge → SelectedV613Three a b}
    {u : SelectedV613Three a b} (R : SelectedV657Potential w u)
    (e x : Edge) (i j : Bool) :
    NativeV621Five
      (selectedV621RealizeFour x i j (selectedV657Bridge R e e))
      (.ident (selectedV613Realize x i j (w e))) :=
  .vInvRight (selectedV621RealizeFour x i j (R e))

def selectedV657BridgeReverse {w : Edge → SelectedV613Three a b}
    {u : SelectedV613Three a b} (R : SelectedV657Potential w u)
    (e f x : Edge) (i j : Bool) :
    NativeV621Five
      (.trans
        (selectedV621RealizeFour x i j (selectedV657Bridge R e f))
        (selectedV621RealizeFour x i j (selectedV657Bridge R f e)))
      (selectedV621RealizeFour x i j (selectedV657Bridge R e e)) := by
  let A := selectedV621RealizeFour x i j (R e)
  let B := selectedV621RealizeFour x i j (R f)
  exact .trans (.vAssoc A (.reverse B) (.trans B (.reverse A)))
    (.trans (.vcomp (.refl A) (.symm (.vAssoc (.reverse B) B (.reverse A))))
      (.trans (.vcomp (.refl A) (.vcomp (.vInvLeft B) (.refl (.reverse A))))
        (.vcomp (.refl A) (.vLeft (.reverse A)))))

def selectedV657BridgeCompose {w : Edge → SelectedV613Three a b}
    {u : SelectedV613Three a b} (R : SelectedV657Potential w u)
    (e f g x : Edge) (i j : Bool) :
    NativeV621Five
      (.trans
        (selectedV621RealizeFour x i j (selectedV657Bridge R e f))
        (selectedV621RealizeFour x i j (selectedV657Bridge R f g)))
      (selectedV621RealizeFour x i j (selectedV657Bridge R e g)) := by
  let A := selectedV621RealizeFour x i j (R e)
  let B := selectedV621RealizeFour x i j (R f)
  let C := selectedV621RealizeFour x i j (R g)
  exact .trans (.vAssoc A (.reverse B) (.trans B (.reverse C)))
    (.trans (.vcomp (.refl A) (.symm (.vAssoc (.reverse B) B (.reverse C))))
      (.trans (.vcomp (.refl A) (.vcomp (.vInvLeft B) (.refl (.reverse C))))
        (.vcomp (.refl A) (.vLeft (.reverse C)))))

/-- Alignment is on actual proof-carrying shared sites, at a fixed receiver.
It is not inferred from equality of endpoint word observations. -/
abbrev SelectedV657Aligned {w : Edge → SelectedV613Three a b}
    (S : SelectedV656NStepData w) {u : SelectedV613Three a b}
    (R : SelectedV657Potential w u) (x : Edge) (i j : Bool) :=
  (e f : Edge) → (W : SharedSite e f) →
    NativeV621Five (selectedV621RealizeFour x i j (S e f W))
      (selectedV621RealizeFour x i j (selectedV657Bridge R e f))

def selectedV657OwnAlignment {w : Edge → SelectedV613Three a b}
    {u : SelectedV613Three a b} (R : SelectedV657Potential w u)
    (x : Edge) (i j : Bool) : SelectedV657Aligned (selectedV657Steps R) R x i j :=
  fun e f _ => .refl (selectedV621RealizeFour x i j (selectedV657Bridge R e f))

/-- A generator-wise aligned transport has no additional holonomy along
any finite, genuinely witnessed path, at the chosen receiver. -/
def selectedV657PathAligned {w : Edge → SelectedV613Three a b}
    (S : SelectedV656NStepData w) {u : SelectedV613Three a b}
    (R : SelectedV657Potential w u) (x : Edge) (i j : Bool)
    (H : SelectedV657Aligned S R x i j) {e f : Edge} (p : Quiver.Path e f) :
    NativeV621Five
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S p))
      (selectedV621RealizeFour x i j (selectedV657Bridge R e f)) := by
  induction p with
  | nil => exact .symm (selectedV657BridgeUnit R e x i j)
  | cons p W ih =>
    exact .trans (.vcomp ih (H _ _ W)) (selectedV657BridgeCompose R e _ _ x i j)

def selectedV657PathIndependent {w : Edge → SelectedV613Three a b}
    (S : SelectedV656NStepData w) {u : SelectedV613Three a b}
    (R : SelectedV657Potential w u) (x : Edge) (i j : Bool)
    (H : SelectedV657Aligned S R x i j) {e f : Edge} (p q : Quiver.Path e f) :
    NativeV621Five
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S p))
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S q)) :=
  .trans (selectedV657PathAligned S R x i j H p)
    (.symm (selectedV657PathAligned S R x i j H q))

def selectedV657LoopTrivial {w : Edge → SelectedV613Three a b}
    (S : SelectedV656NStepData w) {u : SelectedV613Three a b}
    (R : SelectedV657Potential w u) (x : Edge) (i j : Bool)
    (H : SelectedV657Aligned S R x i j) {e : Edge} (p : Quiver.Path e e) :
    NativeV621Five
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S p))
      (.ident (selectedV613Realize x i j (w e))) :=
  .trans (selectedV657PathAligned S R x i j H p) (selectedV657BridgeUnit R e x i j)

theorem selectedV657HolonomyObstruction {w : Edge → SelectedV613Three a b}
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    {e : Edge} (p : Quiver.Path e e)
    (h : ¬ Nonempty (NativeV621Five
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S p))
      (.ident (selectedV613Realize x i j (w e))))) :
    ¬ ∃ (u : SelectedV613Three a b) (R : SelectedV657Potential w u),
      Nonempty (SelectedV657Aligned S R x i j) := by
  rintro ⟨u, R, ⟨H⟩⟩
  exact h ⟨selectedV657LoopTrivial S R x i j H p⟩

/-- Arbitrary edge-dependent numbers of genuine nine-face cycles. -/
def selectedV657CyclePotential (n : Edge → Nat) :
    SelectedV657Potential (fun e => selectedV655HLoop (n e)) (.ident 0) :=
  fun e => selectedV655HCollapse (n e)

def selectedV657CycleSteps (n : Edge → Nat) :
    SelectedV656NStepData (fun e => selectedV655HLoop (n e)) :=
  selectedV657Steps (selectedV657CyclePotential n)

def selectedV657CyclePathIndependent (n : Edge → Nat)
    (x : Edge) (i j : Bool) {e f : Edge} (p q : Quiver.Path e f) :
    NativeV621Five
      (selectedV621RealizeFour x i j
        (selectedV656NPathFour (fun k => selectedV655HLoop (n k)) (selectedV657CycleSteps n) p))
      (selectedV621RealizeFour x i j
        (selectedV656NPathFour (fun k => selectedV655HLoop (n k)) (selectedV657CycleSteps n) q)) :=
  selectedV657PathIndependent (selectedV657CycleSteps n) (selectedV657CyclePotential n)
    x i j (selectedV657OwnAlignment (selectedV657CyclePotential n) x i j) p q

theorem selectedV657CycleTermsDistinct (n : Edge → Nat) (e f : Edge)
    (h : n e ≠ n f) : selectedV655HLoop (n e) ≠ selectedV655HLoop (n f) := by
  intro eq
  have hcount := congrArg (fun z : SelectedV613Three 0 0 =>
    nativeK5NaturalityCount (selectedV613Word z)) eq
  change nativeK5NaturalityCount (selectedV613Word (selectedV655HLoop (n e))) =
    nativeK5NaturalityCount (selectedV613Word (selectedV655HLoop (n f))) at hcount
  rw [selectedV655HLoop_count e false false, selectedV655HLoop_count f false false] at hcount
  apply h
  omega

#print axioms SelectedV657Potential
#print axioms selectedV657Bridge
#print axioms selectedV657Steps
#print axioms selectedV657FromSteps
#print axioms selectedV657Existence_iff
#print axioms selectedV657BridgeUnit
#print axioms selectedV657BridgeReverse
#print axioms selectedV657BridgeCompose
#print axioms SelectedV657Aligned
#print axioms selectedV657OwnAlignment
#print axioms selectedV657PathAligned
#print axioms selectedV657PathIndependent
#print axioms selectedV657LoopTrivial
#print axioms selectedV657HolonomyObstruction
#print axioms selectedV657CyclePotential
#print axioms selectedV657CycleSteps
#print axioms selectedV657CyclePathIndependent
#print axioms selectedV657CycleTermsDistinct
end
end KUOS.Architecture.QiC60SharedEdgeV657
