import KUOS.Architecture.C60PhaseObservationV20
import Mathlib.Tactic.Ring
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: input-dependent defects and descent of binary operations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV21
open CategoryTheory CategoryTheory.Bicategory Opposite TopologicalSpace TopologicalSpace.Opens
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.DependentOriginationEtaV3 KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.C60PhaseObservationV1 KUOS.Architecture.C60PhaseObservationV2
open KUOS.DependentOriginationHigherStackCarrierV2_9

open KUOS.Architecture.C60PhaseObservationV5
open KUOS.Architecture.DependentOriginationEtaV11

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1800000
set_option maxRecDepth 8192
noncomputable section

open KUOS.Architecture.C60PhaseObservationV4 KUOS.Architecture.C60PhaseObservationV6
open KUOS.Architecture.DependentOriginationEtaV6

open KUOS.Architecture.C60PhaseObservationV7 KUOS.Architecture.C60PhaseObservationV8

open KUOS.Architecture.C60PhaseObservationV9


open KUOS.Architecture.C60PhaseObservationV10

open KUOS.Architecture.C60PhaseObservationV11

open KUOS.Architecture.C60PhaseObservationV12

open KUOS.Architecture.C60PhaseObservationV13

open KUOS.Architecture.C60PhaseObservationV14

open KUOS.Architecture.C60PhaseObservationV15

open KUOS.Architecture.C60PhaseObservationV16

open KUOS.Architecture.C60PhaseObservationV17

open KUOS.Architecture.C60PhaseObservationV18

open KUOS.Architecture.C60PhaseObservationV19
open KUOS.Architecture.WuxingCyclicPaths KUOS.Architecture.WuxingPentagonUnified

open KUOS.Architecture.C60PhaseObservationV20

abbrev Sections (U : Opens base60) := ↥(ringSheaf.obj.obj (op U))

abbrev ErrorTerm (U : Opens base60) := Sections U → Sections U → Sections U

variable {U : Opens base60} (w d : ErrorTerm U) (a b c : Sections U)

def product (w : ErrorTerm U) (a b : Sections U) : Sections U := a*b + w a b

def assocError (w : ErrorTerm U) (a b c : Sections U) : Sections U :=
  product w (product w a b) c - product w a (product w b c)

def distError (w : ErrorTerm U) (a b c : Sections U) : Sections U :=
  product w a b + product w a c - product w a (b+c)

theorem assocFormula :
    assocError w a b c =
      (w a b * c + w (product w a b) c) - (a * w b c + w a (product w b c)) := by
  unfold assocError product
  ring

theorem distFormula :
    distError w a b c = w a b + w a c - w a (b+c) := by
  unfold distError product
  ring

def AssocLaw (w : ErrorTerm U) : Prop :=
  ∀ a b c, product w (product w a b) c = product w a (product w b c)

def DistLaw (w : ErrorTerm U) : Prop :=
  ∀ a b c, product w a (b+c) = product w a b + product w a c

theorem assocCriterion : AssocLaw w ↔
    ∀ a b c, w a b * c + w (product w a b) c = a * w b c + w a (product w b c) := by
  unfold AssocLaw
  refine forall_congr' fun a => forall_congr' fun b => forall_congr' fun c => ?_
  have h : assocError w a b c = 0 ↔
      w a b * c + w (product w a b) c = a * w b c + w a (product w b c) := by
    rw [assocFormula, sub_eq_zero]
  unfold assocError at h
  rw [sub_eq_zero] at h
  exact h

theorem distCriterion : DistLaw w ↔ ∀ a b c, w a (b+c) = w a b + w a c := by
  unfold DistLaw
  refine forall_congr' fun a => forall_congr' fun b => forall_congr' fun c => ?_
  have h : distError w a b c = 0 ↔ w a b + w a c = w a (b+c) := by
    rw [distFormula, sub_eq_zero]
  unfold distError at h
  rw [sub_eq_zero] at h
  exact eq_comm.trans (h.trans eq_comm)

def Fixes (w d : ErrorTerm U) : Prop :=
  ∀ a b, product w a b - d a b = a*b

theorem recoverInput : product w a b - a*b = w a b := by
  unfold product
  ring

theorem fixesIff : Fixes w d ↔ d = w := by
  constructor
  · intro h
    funext a b
    have e : a*b + w a b = a*b + d a b := sub_eq_iff_eq_add.mp (h a b)
    exact (add_left_cancel e).symm
  · rintro rfl a b
    exact add_sub_cancel_right _ _

theorem uniqueInput : ∃! d : ErrorTerm U, Fixes w d :=
  ⟨w, (fixesIff w w).mpr rfl, fun d => (fixesIff w d).mp⟩

theorem residualInput :
    product w a b - d a b = product (U := U) (fun r s => w r s - d r s) a b := by
  unfold product
  ring

theorem constantCase (k : Sec) (r s u : Sec) :
    assocError (U := ⊤) (fun _ _ => k) r s u = k*(u-r) ∧
    distError (U := ⊤) (fun _ _ => k) r s u = k :=
  ⟨assocScalar k r s u, distScalar k r s u⟩

theorem constantFix (k l : Sec) :
    Fixes (U := ⊤) (fun _ _ => k) (fun _ _ => l) ↔ Restores k l := by
  rw [fixesIff, restoresIff]
  exact ⟨fun h => congrFun (congrFun h 0) 0, fun h => by rw [h]⟩

theorem invisible :
    ∃ w : ErrorTerm ⊤, w ≠ (fun _ _ => 0) ∧ AssocLaw w ∧ DistLaw w := by
  refine ⟨fun a b => a*b, ?_, ?_, ?_⟩
  · intro h
    have e : (1 : Sec) * 1 = 0 := congrFun (congrFun h 1) 1
    rw [mul_one] at e
    let p : ↥(⊤ : Opens base60) := ⟨Dart.first (.northSpoke 0), trivial⟩
    have hn : (1 : ZMod 5) ≠ 0 := by decide
    exact hn (congrFun e p)
  · intro a b c
    unfold product
    ring
  · intro a b c
    unfold product
    ring

def res (j : U ⟶ ⊤) (x : Sec) : Sections U := ringSheaf.obj.map j.op x

theorem resOnto (j : U ⟶ ⊤) : Function.Surjective (res j) := by
  classical
  intro f
  let g : Sec := fun p => if h : p.val ∈ U then f ⟨p.val, h⟩ else 0
  refine ⟨g, ?_⟩
  funext p
  change (if h : p.val ∈ U then f ⟨p.val, h⟩ else 0) = f p
  exact dif_pos p.property

variable {ι : Type} (W : ι → Opens base60) (j : ∀ i, W i ⟶ ⊤) (cover : ⊤ ≤ iSup W)
  (f : ∀ i, ErrorTerm (W i)) (ω δ : ErrorTerm ⊤)

def Restricts (ω : ErrorTerm ⊤) : Prop :=
  ∀ i (r s : Sec), res (j i) (ω r s) = f i (res (j i) r) (res (j i) s)

def CompatibleOutputs : Prop :=
  ∀ r s : Sec, TopCat.Presheaf.IsCompatible ringSheaf.obj W
    (fun i => f i (res (j i) r) (res (j i) s))

include cover in
theorem descendIff : CompatibleOutputs W j f ↔ ∃! ω : ErrorTerm ⊤, Restricts W j f ω := by
  constructor
  · intro h
    have H (r s : Sec) := glueCorrections W j cover _ (h r s)
    let g : ErrorTerm ⊤ := fun r s => Classical.choose (H r s)
    refine ⟨g, fun i r s => (Classical.choose_spec (H r s)).1 i, ?_⟩
    intro u hu
    funext r s
    exact (Classical.choose_spec (H r s)).2 (u r s) (fun i => hu i r s)
  · rintro ⟨g, hg, _⟩ r s
    have e : (fun i => f i (res (j i) r) (res (j i) s)) =
        (fun i => res (j i) (g r s)) := funext fun i => (hg i r s).symm
    rw [e]
    intro i l
    rfl

theorem restrictInput (h : Restricts W j f ω) (i : ι) (r s : Sec) :
    res (j i) (product ω r s) = product (f i) (res (j i) r) (res (j i) s) := by
  change res (j i) r * res (j i) s + res (j i) (ω r s) = _
  rw [h i r s]
  rfl

theorem restrictAssoc (h : Restricts W j f ω) (i : ι) (r s u : Sec) :
    res (j i) (assocError ω r s u) =
      assocError (f i) (res (j i) r) (res (j i) s) (res (j i) u) := by
  change res (j i) (product ω (product ω r s) u) -
    res (j i) (product ω r (product ω s u)) = _
  simp only [restrictInput W j f ω h, assocError]

theorem restrictDist (h : Restricts W j f ω) (i : ι) (r s u : Sec) :
    res (j i) (distError ω r s u) =
      distError (f i) (res (j i) r) (res (j i) s) (res (j i) u) := by
  change res (j i) (product ω r s) + res (j i) (product ω r u) -
    res (j i) (product ω r (s+u)) = _
  simp only [restrictInput W j f ω h, distError]
  rfl

include cover in
theorem localZero (A : Sec → Sec → Sec → Sec)
    (B : ∀ i, Sections (W i) → Sections (W i) → Sections (W i) → Sections (W i))
    (h : ∀ i r s u, res (j i) (A r s u) = B i (res (j i) r) (res (j i) s) (res (j i) u)) :
    (∀ r s u, A r s u = 0) ↔ ∀ i r s u, B i r s u = 0 := by
  constructor
  · intro ha i r s u
    obtain ⟨x, rfl⟩ := resOnto (j i) r
    obtain ⟨y, rfl⟩ := resOnto (j i) s
    obtain ⟨z, rfl⟩ := resOnto (j i) u
    rw [← h, ha]
    rfl
  · intro hb r s u
    apply ringSheaf.eq_of_locally_eq' W ⊤ j cover
    intro i
    exact (h i r s u).trans (hb i _ _ _)

include cover in
theorem assocLocal (h : Restricts W j f ω) :
    AssocLaw ω ↔ ∀ i, AssocLaw (f i) := by
  have e := localZero W j cover (assocError ω) (fun i => assocError (f i))
    (restrictAssoc W j f ω h)
  simpa only [assocError, sub_eq_zero, AssocLaw] using e

include cover in
theorem distLocal (h : Restricts W j f ω) :
    DistLaw ω ↔ ∀ i, DistLaw (f i) := by
  have e := localZero W j cover (distError ω) (fun i => distError (f i))
    (restrictDist W j f ω h)
  simp only [distError, sub_eq_zero] at e
  exact ⟨fun hd i r s u => (e.mp (fun a b c => (hd a b c).symm) i r s u).symm,
    fun hd r s u => (e.mpr (fun i a b c => (hd i a b c).symm) r s u).symm⟩

include cover in
theorem fixLocal (g : ∀ i, ErrorTerm (W i)) (h : Restricts W j f ω)
    (q : Restricts W j g δ) : Fixes ω δ ↔ ∀ i, Fixes (f i) (g i) := by
  simp only [fixesIff]
  constructor
  · intro e i
    funext r s
    obtain ⟨a, rfl⟩ := resOnto (j i) r
    obtain ⟨b, rfl⟩ := resOnto (j i) s
    rw [← q i a b, ← h i a b, e]
  · intro e
    funext r s
    apply ringSheaf.eq_of_locally_eq' W ⊤ j cover
    intro i
    exact (q i r s).trans ((congrArg (fun t : ErrorTerm (W i) =>
      t (res (j i) r) (res (j i) s)) (e i)).trans (h i r s).symm)

theorem inputCharts (s : Site) (g : NativeC60FivePhaseGauge) :
    Fixes ω δ ↔ ∀ a b : Sec, ∀ v : Vertex,
      let i : support (.face (.pentagon v)) ⟶ ⊤ := homOfLE le_top
      readChart g v (observations.map i.op (δ a b)) =
        readChart g v (observations.map i.op (ω a b)) := by
  rw [fixesIff]
  constructor
  · intro h a b
    exact (chartDetection (ω a b) (δ a b) s g).mp
      ((restoresIff _ _).mpr (by rw [h]))
  · intro h
    funext a b
    exact (restoresIff _ _).mp ((chartDetection _ _ s g).mpr (h a b))

end
#print axioms Sections
#print axioms ErrorTerm
#print axioms product
#print axioms assocError
#print axioms distError
#print axioms assocFormula
#print axioms distFormula
#print axioms AssocLaw
#print axioms DistLaw
#print axioms assocCriterion
#print axioms distCriterion
#print axioms Fixes
#print axioms recoverInput
#print axioms fixesIff
#print axioms uniqueInput
#print axioms residualInput
#print axioms constantCase
#print axioms constantFix
#print axioms invisible
#print axioms res
#print axioms resOnto
#print axioms Restricts
#print axioms CompatibleOutputs
#print axioms descendIff
#print axioms restrictInput
#print axioms restrictAssoc
#print axioms restrictDist
#print axioms localZero
#print axioms assocLocal
#print axioms distLocal
#print axioms fixLocal
#print axioms inputCharts
end KUOS.Architecture.C60PhaseObservationV21
