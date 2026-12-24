import KUOS.Architecture.DependentOriginationEtaV108
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Actions, origin and current-state recovery, and protective memory.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV109
open KUOS.Architecture.DependentOriginationEtaV45
open KUOS.Architecture.DependentOriginationEtaV44
open KUOS.Architecture.DependentOriginationEtaV43
open KUOS.Architecture.DependentOriginationEtaV33
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.DependentOriginationStrongTransPostcompositionIdentityTriangulatorV5_63
open KUOS.Architecture.DependentOriginationEtaV41
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV40
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV39

open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

open KUOS.Architecture.DependentOriginationEtaV46
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV50
open KUOS.Architecture.DependentOriginationEtaV52 (diagram unitsIffNerves emptyGeneratorTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves admissibleIff yonedaRecovery)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV56
open KUOS.Architecture.DependentOriginationEtaV57
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactUniversalAmbientRestrictionHomEquivalenceV4_92
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFaithfulSplitV4_93
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFullV4_94
open KUOS.DependentOriginationExactUniversalAmbientStrongTransExtensionV4_95
open KUOS.DependentOriginationExactUniversalAmbientStrongTransCoherentExtensionV5_08
open KUOS.Architecture.DependentOriginationEtaV58
open KUOS.Architecture.DependentOriginationEtaV5 (ordinaryCompEq pseudoDataEq pseudoAssocEq undoDoubleOpposite)
open KUOS.Architecture.DependentOriginationEtaV20 (PreservesAllInternal)
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.Architecture.DependentOriginationEtaV59
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 2000000
noncomputable section
open KUOS.Architecture.DependentOriginationEtaV61
open KUOS.Architecture.DependentOriginationEtaV62
open KUOS.Architecture.DependentOriginationEtaV60
open KUOS.Architecture.DependentOriginationEtaV63
open KUOS.Architecture.DependentOriginationEtaV64
universe u w v t
open KUOS.Architecture.DependentOriginationEtaV65
open KUOS.Architecture.DependentOriginationEtaV66
open KUOS.Architecture.DependentOriginationEtaV67

open KUOS.Architecture.DependentOriginationEtaV68
open KUOS.Architecture.DependentOriginationEtaV69
open KUOS.Architecture.DependentOriginationEtaV70
open KUOS.Architecture.DependentOriginationEtaV71

open KUOS.Architecture.DependentOriginationEtaV72

open KUOS.Architecture.DependentOriginationEtaV73

open KUOS.Architecture.DependentOriginationEtaV74

open KUOS.Architecture.DependentOriginationEtaV75

open KUOS.Architecture.DependentOriginationEtaV76
open CategoryTheory.Functor (isoWhiskerLeft isoWhiskerRight)

open KUOS.Architecture.DependentOriginationEtaV78

open KUOS.Architecture.DependentOriginationEtaV83
open KUOS.Architecture.DependentOriginationEtaV84
open KUOS.Architecture.DependentOriginationEtaV85
open KUOS.DependentOriginationFreePathEvaluatorV2_57

open KUOS.Architecture.DependentOriginationEtaV86

open KUOS.Architecture.DependentOriginationEtaV87

open KUOS.Architecture.DependentOriginationEtaV88

open KUOS.Architecture.DependentOriginationEtaV89

open KUOS.Architecture.DependentOriginationEtaV90

open KUOS.Architecture.DependentOriginationEtaV91
open KUOS.Architecture.DependentOriginationEtaV79

open KUOS.Architecture.DependentOriginationEtaV92

open KUOS.Architecture.DependentOriginationEtaV93

open KUOS.Architecture.DependentOriginationEtaV94

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

open KUOS.Architecture.DependentOriginationEtaV95

open KUOS.Architecture.DependentOriginationEtaV96

open KUOS.Architecture.DependentOriginationEtaV97
open KUOS.Architecture.DependentOriginationEtaV98
open KUOS.Architecture.DependentOriginationEtaV99
open KUOS.Architecture.DependentOriginationEtaV100
local notation "SiteW" => LocalizedContext W
local notation "TopW" => GrothendieckTopology (LocalizedContext W)



open KUOS.Architecture.DependentOriginationEtaV101
open KUOS.Architecture.DependentOriginationEtaV80

open KUOS.Architecture.DependentOriginationEtaV102

open KUOS.Architecture.DependentOriginationEtaV103
open scoped Classical

open KUOS.Architecture.DependentOriginationEtaV104

open KUOS.Architecture.DependentOriginationEtaV105
universe l m

open KUOS.Architecture.DependentOriginationEtaV106
open KUOS.Architecture.DependentOriginationEtaV107

open KUOS.Architecture.DependentOriginationEtaV108
section Actions
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  (step : ∀ q, X → R q → X → Prop) (g : X → D)

def canStart (S : X → Prop) (q : Q) :=
  ∃ k : R q → Plan R D, accepts step g (.ask q k) S

theorem startIff (S : X → Prop) (live : ∃ a, S a) (q : Q) :
    canStart step g S q ↔ enabled step S q ∧
      ∀ r, ¬ lostSet step g (afterRead step S q r) := by
  constructor
  · rintro ⟨k,h⟩
    rw [accepts] at h
    exact ⟨h.1,fun r l₁ => l₁.2 ⟨k r,h.2 r l₁.1⟩⟩
  · rintro ⟨en,h⟩
    obtain ⟨a,_⟩ := live
    have branches : ∀ r, ∃ p, (∃ b, afterRead step S q r b) →
        accepts step g p (afterRead step S q r) := by
      intro r
      by_cases e : ∃ b, afterRead step S q r b
      · have s : ∃ p, accepts step g p (afterRead step S q r) :=
          Classical.byContradiction fun n => h r ⟨e,n⟩
        exact ⟨s.choose,fun _ => s.choose_spec⟩
      · exact ⟨.done (g a),fun w₁ => (e w₁).elim⟩
    choose k hk using branches
    exact ⟨k,by rw [accepts]; exact ⟨en,hk⟩⟩

theorem startFailure (S : X → Prop) (live : ∃ a, S a) (q : Q) :
    ¬ canStart step g S q ↔ (∃ a, S a ∧ ∀ r b, ¬ step q a r b) ∨
      ∃ r, lostSet step g (afterRead step S q r) := by
  rw [startIff step g S live q]
  constructor
  · intro h
    by_cases en : enabled step S q
    · exact .inr (Classical.byContradiction fun n => h ⟨en,fun r e => n ⟨r,e⟩⟩)
    · left
      by_contra k
      exact en fun a ha => Classical.byContradiction fun n =>
        k ⟨a,ha,fun r b e => n ⟨r,b,e⟩⟩
  · rintro (⟨a,ha,m⟩ | ⟨r,l₁⟩) h
    · obtain ⟨r,b,e⟩ := h.1 a ha
      exact m r b e
    · exact h.2 r l₁

theorem unavoidable (S : X → Prop) (h : lostSet step g S) (q : Q)
    (en : enabled step S q) : ∃ r, lostSet step g (afterRead step S q r) := by
  rcases ((lossFixed step g S).mp h).2.2 q with ⟨a,ha,m⟩ | ⟨r,_,k⟩
  · obtain ⟨r,b,e⟩ := en a ha
    exact (m r b e).elim
  · exact ⟨r,k⟩

theorem generationIff (S : X → Prop) (ok : ∃ p, accepts step g p S)
    (q : Q) (r : R q) :
    lostSet step g (afterRead step S q r) ↔
      ¬ lostSet step g S ∧ ¬ canStart step g S q ∧
      (∃ b, afterRead step S q r b) ∧
      ∃ F : (X → Prop) → Prop, F (afterRead step S q r) ∧ ∀ T, F T → blocked step g F T := by
  constructor
  · intro l₁
    obtain ⟨_,a,ha,_⟩ := l₁.1
    have live : ∃ x, S x := ⟨a,ha⟩
    exact ⟨fun h => h.2 ok,fun k => ((startIff step g S live q).mp k).2 r l₁,
      l₁.1,(trapIff step g _ l₁.1).mp l₁.2⟩
  · rintro ⟨_,_,e,f⟩
    exact ⟨e,(trapIff step g _ e).mpr f⟩

theorem escapeIff (S : X → Prop) (q : Q) (r : R q) (e : ∃ b, afterRead step S q r b) :
    (∃ p, accepts step g p (afterRead step S q r)) ↔
      ∀ F : (X → Prop) → Prop, (∀ T, F T → blocked step g F T) → ¬ F (afterRead step S q r) := by
  constructor
  · rintro ⟨p,h⟩ F c f
    exact trapSound step g F c p _ f h
  · intro h
    by_contra n
    obtain ⟨F,f,c⟩ := (trapIff step g _ e).mp n
    exact h F c f

/-- External changes to the transition law are distinguished from an old action. -/
theorem changedLaw (newStep : ∀ q, X → R q → X → Prop) (S : X → Prop)
    (old : lostSet step g S) :
    (∃ p, accepts newStep g p S) ↔
      ∃ q, enabled newStep S q ∧ ∀ r, ¬ lostSet newStep g (afterRead newStep S q r) := by
  constructor
  · rintro ⟨p,h⟩
    cases p with
    | done d =>
      rw [accepts] at h
      exact ((lossClosed step g S old).2.1 ⟨d,h⟩).elim
    | ask q k => exact ⟨q,(startIff newStep g S old.1 q).mp ⟨k,h⟩⟩
  · rintro ⟨q,b⟩
    obtain ⟨k,h⟩ := (startIff newStep g S old.1 q).mpr b
    exact ⟨.ask q k,h⟩

/-- An adversarial silent reply may recur while another reply identifies the bit. -/
def partialBit (_ : Unit) (x r y : Bool) := x = y ∧ (r = false ∨ x = true)

theorem possibleOnly :
    lostSet (R := fun _ => Bool) partialBit id (fun _ => True) ∧
    enabled (R := fun _ => Bool) partialBit (fun _ => True) () ∧
    (∃ x, afterRead (R := fun _ => Bool) partialBit (fun _ => True) () true x) ∧
    accepts (R := fun _ => Bool) partialBit id (.done true)
      (afterRead (R := fun _ => Bool) partialBit (fun _ => True) () true) := by
  refine ⟨?_,fun x _ => ⟨false,x,rfl,.inl rfl⟩,⟨true,true,trivial,rfl,.inr rfl⟩,?_⟩
  · refine greatestTrap (R := fun _ => Bool) partialBit id (fun S => S true ∧ S false)
      ?_ _ ⟨trivial,trivial⟩
    intro S h
    refine ⟨⟨true,h.1⟩,?_,?_⟩
    · rintro ⟨d,k⟩
      have e := (k true h.1).trans (k false h.2).symm
      cases e
    · intro q
      have a : afterRead (R := fun _ => Bool) partialBit S q false true :=
        ⟨true,h.1,rfl,.inl rfl⟩
      exact .inr ⟨false,⟨true,a⟩,a,false,h.2,rfl,.inl rfl⟩
  · rw [accepts]
    rintro y ⟨x,_,rfl,h⟩
    exact h.resolve_left (by decide)
end Actions

section Origin
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  (step : ∀ q, X → R q → X → Prop) (g : X → D)

/-- The origin is a semantic index, never a controller input. -/
def tracked (q : Q) (a : X × X) (r : R q) (b : X × X) :=
  a.1 = b.1 ∧ step q a.2 r b.2

def initial (S : X → Prop) (a : X × X) := S a.1 ∧ a.1 = a.2

def conflict (S : X × X → Prop) :=
  ∃ a b x, S (a,x) ∧ S (b,x) ∧ g a ≠ g b

theorem trackedAfter (S : X → Prop) (q : Q) (r : R q) (a x : X) :
    afterRead (tracked step) (initial S) q r (a,x) ↔ S a ∧ step q a r x := by
  constructor
  · rintro ⟨⟨b,c⟩,⟨hb,hc⟩,ha,e⟩
    change b = c at hc
    change b = a at ha
    subst c
    subst b
    exact ⟨hb,e⟩
  · exact fun h => ⟨(a,a),⟨h.1,rfl⟩,rfl,h.2⟩

theorem conflictTrap (S : X × X → Prop) (h : conflict g S) :
    blocked (tracked step) (fun a => g a.1) (conflict g) S := by
  obtain ⟨a,b,x,u₁,u₂,d⟩ := h
  refine ⟨⟨(a,x),u₁⟩,?_,?_⟩
  · rintro ⟨y,k⟩
    exact d ((k _ u₁).trans (k _ u₂).symm)
  · intro q
    by_cases e : ∃ r y, step q x r y
    · obtain ⟨r,y,t₁⟩ := e
      have v₁ : afterRead (tracked step) S q r (a,y) := ⟨(a,x),u₁,rfl,t₁⟩
      have v₂ : afterRead (tracked step) S q r (b,y) := ⟨(b,x),u₂,rfl,t₁⟩
      exact .inr ⟨r,⟨_,v₁⟩,a,b,y,v₁,v₂,d⟩
    · exact .inl ⟨(a,x),u₁,fun r y k => e ⟨r,y.2,k.2⟩⟩

theorem conflictLost (S : X × X → Prop) (h : conflict g S) :
    lostSet (tracked step) (fun a => g a.1) S :=
  greatestTrap _ _ _ (conflictTrap step g) S h

def snapshot (q : Q) (decode : R q → X) :=
  ∀ x, (∃ r y, step q x r y) ∧ ∀ r y, step q x r y → decode r = x

theorem snapshotIff (q : Q) (decode : R q → X) (snap : snapshot step q decode)
    (S : X × X → Prop) (live : ∃ a, S a) :
    lostSet (tracked step) (fun a => g a.1) S ↔ conflict g S := by
  refine ⟨?_,conflictLost step g S⟩
  intro l₁
  by_contra no
  obtain ⟨a,_⟩ := live
  let fits := fun r b => S (b,decode r)
  let d := fun r => if h : ∃ b, fits r b then g h.choose else g a.1
  apply l₁.2
  refine ⟨.ask q (fun r => .done (d r)),?_⟩
  rw [accepts]
  constructor
  · intro x _
    obtain ⟨r,y,e⟩ := (snap x.2).1
    exact ⟨r,(x.1,y),rfl,e⟩
  · intro r _
    rw [accepts]
    rintro y ⟨x,hx,eq,t₁⟩
    have k := (snap x.2).2 r y.2 t₁
    have m : fits r x.1 := by unfold fits; rw [k]; exact hx
    have e : ∃ b, fits r b := ⟨x.1,m⟩
    unfold d
    rw [dif_pos e,← eq]
    exact Classical.byContradiction fun ne => no ⟨x.1,e.choose,decode r,m,e.choose_spec,ne⟩

theorem causeIff (q : Q) (decode : R q → X) (snap : snapshot step q decode)
    (S : X → Prop) (act : Q) (r : R act) :
    lostSet (tracked step) (fun a => g a.1) (afterRead (tracked step) (initial S) act r) ↔
    ∃ a b x, S a ∧ S b ∧ step act a r x ∧ step act b r x ∧ g a ≠ g b := by
  constructor
  · intro h
    obtain ⟨a,b,x,ha,hb,n⟩ := (snapshotIff step g q decode snap _ h.1).mp h
    obtain ⟨u₁,v₁⟩ := (trackedAfter step S act r a x).mp ha
    obtain ⟨u₂,v₂⟩ := (trackedAfter step S act r b x).mp hb
    exact ⟨a,b,x,u₁,u₂,v₁,v₂,n⟩
  · rintro ⟨a,b,x,u₁,u₂,v₁,v₂,n⟩
    exact conflictLost step g _ ⟨a,b,x,(trackedAfter step S act r a x).mpr ⟨u₁,v₁⟩,
      (trackedAfter step S act r b x).mpr ⟨u₂,v₂⟩,n⟩
end Origin

section Order
variable {X : Type u} {M : Type l} (erase : X → X) (write : X)

/-- false reads the pre-state and writes a fixed value. true emits only the erased state. -/
def device (q : Bool) (a r b : X) : Prop :=
  if q then r = erase a ∧ b = erase a else r = a ∧ b = write

def machine := tracked (R := fun _ => X) (device erase write)

theorem readNow : snapshot (R := fun _ => X) (device erase write) false id := by
  intro a
  exact ⟨⟨a,write,rfl,rfl⟩,fun _ _ h => h.1⟩

theorem totalDevice (S : X × X → Prop) (q : Bool) :
    enabled (machine erase write) S q := by
  intro a _
  cases q with
  | false => exact ⟨a.2,(a.1,write),rfl,rfl,rfl⟩
  | true => exact ⟨erase a.2,(a.1,erase a.2),rfl,rfl,rfl⟩

theorem readThenErase (S : X → Prop) :
    accepts (machine erase write) Prod.fst
      (.ask false (fun r => .ask true (fun _ => .done r))) (initial S) := by
  rw [accepts]
  refine ⟨totalDevice _ _ _ _,?_⟩
  intro r _
  rw [accepts]
  refine ⟨totalDevice _ _ _ _,?_⟩
  intro s _
  rw [accepts]
  rintro y ⟨x,hx,eq,_⟩
  obtain ⟨a,ha,e,k⟩ := hx
  have ar : r = a.2 := k.1
  exact eq.symm.trans (e.symm.trans (ha.2.trans ar.symm))

theorem erasedCurrent (S : X → Prop) :
    accepts (machine erase write) Prod.snd (.ask true (fun r => .done r)) (initial S) := by
  rw [accepts]
  refine ⟨totalDevice _ _ _ _,?_⟩
  intro r _
  rw [accepts]
  rintro b ⟨a,_,_,e⟩
  have h : r = erase a.2 ∧ b.2 = erase a.2 := e
  exact h.2.trans h.1.symm

theorem erasedOrigin (S : X → Prop) (r : X) :
    lostSet (machine erase write) Prod.fst (afterRead (machine erase write) (initial S) true r) ↔
      ∃ a b, S a ∧ S b ∧ erase a = r ∧ erase b = r ∧ a ≠ b := by
  have t₁ := causeIff (R := fun _ => X) (device erase write) id false id
    (readNow erase write) S true r
  constructor
  · intro h
    obtain ⟨a,b,_,ha,hb,u₁,u₂,n⟩ := t₁.mp h
    exact ⟨a,b,ha,hb,u₁.1.symm,u₂.1.symm,n⟩
  · rintro ⟨a,b,ha,hb,e,f,n⟩
    exact t₁.mpr ⟨a,b,r,ha,hb,⟨e.symm,e.symm⟩,⟨f.symm,f.symm⟩,n⟩

theorem eraseFirstIff (S : X → Prop) :
    canStart (machine erase write) Prod.fst (initial S) true ↔
    ∀ a b, S a → S b → erase a = erase b → a = b := by
  constructor
  · intro h a b ha hb eq
    have live : ∃ x, initial S x := ⟨(a,a),ha,rfl⟩
    by_contra n
    exact ((startIff _ _ _ live true).mp h).2 (erase a)
      ((erasedOrigin erase write S _).mpr ⟨a,b,ha,hb,rfl,eq.symm,n⟩)
  · intro sep
    let d := fun r => if h : ∃ a, S a ∧ erase a = r then h.choose else write
    refine ⟨fun r => .done (d r),?_⟩
    rw [accepts]
    refine ⟨totalDevice _ _ _ _,?_⟩
    intro r _
    rw [accepts]
    rintro b ⟨a,ha,eq,k⟩
    have ar : r = erase a.2 := k.1
    have e : erase a.1 = r := (congrArg erase ha.2).trans ar.symm
    have p : ∃ x, S x ∧ erase x = r := ⟨a.1,ha.1,e⟩
    unfold d
    rw [dif_pos p,← eq]
    exact sep _ _ ha.1 p.choose_spec.1 (e.trans p.choose_spec.2.symm)

theorem orderEffect (a b : X) (different : a ≠ b) (same : erase a = erase b) :
    accepts (machine erase write) Prod.fst
      (.ask false (fun r => .ask true (fun _ => .done r))) (initial (fun _ => True)) ∧
    ¬ canStart (machine erase write) Prod.fst (initial (fun _ => True)) true ∧
    accepts (machine erase write) Prod.snd (.ask true (fun r => .done r)) (initial (fun _ => True)) :=
  ⟨readThenErase _ _ _,fun h => different ((eraseFirstIff _ _ _).mp h a b trivial trivial same),
    erasedCurrent _ _ _⟩

theorem noncommuting (h : erase write ≠ write) (a : X) :
    (erase ∘ (fun _ : X => write)) a ≠ ((fun _ : X => write) ∘ erase) a := h

def protectedBy (c : X → M) :=
  ∀ z, canStart (machine erase write) Prod.fst (initial (fun a => c a = z)) true

theorem protectionIff (c : X → M) :
    protectedBy erase write c ↔ ∀ a b, erase a = erase b → c a = c b → a = b := by
  constructor
  · intro h a b eq k
    exact (eraseFirstIff _ _ _).mp (h (c b)) a b k rfl eq
  · intro h z
    exact (eraseFirstIff _ _ _).mpr fun a b ha hb eq => h a b eq (ha.trans hb.symm)

theorem decoderIff (c : X → M) :
    protectedBy erase write c ↔ ∃ d : X → M → X, ∀ a, d (erase a) (c a) = a := by
  rw [protectionIff]
  constructor
  · intro sep
    let d := fun y z => if p : ∃ a, erase a = y ∧ c a = z then p.choose else write
    refine ⟨d,?_⟩
    intro a
    have p : ∃ b, erase b = erase a ∧ c b = c a := ⟨a,rfl,rfl⟩
    unfold d
    rw [dif_pos p]
    exact sep _ _ p.choose_spec.1 p.choose_spec.2
  · rintro ⟨d,k⟩ a b e h
    rw [← k a,← k b]
    exact congrArg₂ d e h

theorem oneReadEnough (c : X → M) :
    protectedBy erase write c ↔ ∃ d : X → M → X, ∀ z,
      accepts (machine erase write) Prod.fst (.ask true (fun r => .done (d r z)))
        (initial (fun a => c a = z)) := by
  constructor
  · intro h
    obtain ⟨d,k⟩ := (decoderIff erase write c).mp h
    refine ⟨d,?_⟩
    intro z
    rw [accepts]
    refine ⟨totalDevice _ _ _ _,?_⟩
    intro r _
    rw [accepts]
    rintro b ⟨a,ha,eq,e⟩
    have ar : r = erase a.2 := e.1
    have az : c a.1 = z := ha.1
    rw [← eq,ar,← ha.2,← az,k]
  · rintro ⟨d,h⟩ z
    exact ⟨fun r => .done (d r z),h z⟩
end Order

section Trace
variable {M : Type l}

theorem blindIff (A B : List TopW) (write : Signal W J) :
    canStart (machine (forgetExtra W J hi A B) write) Prod.fst (initial (fun _ => True)) true ↔
      Subsingleton (Increment W J A B) := by
  rw [eraseFirstIff,← forgetFull W J hi A B]
  constructor
  · exact fun h a => h _ _ trivial trivial (forgetIdem W J hi A B a)
  · intro h a b _ _ e
    exact (h a).symm.trans (e.trans (h b))

theorem traceOrder (A B : List TopW) (h : ¬ Subsingleton (Increment W J A B)) :
    ∃ w₁ : Signal W J, (∀ a, (forgetExtra W J hi A B ∘ (fun _ : Signal W J => w₁)) a ≠
      ((fun _ : Signal W J => w₁) ∘ forgetExtra W J hi A B) a) ∧
      accepts (machine (forgetExtra W J hi A B) w₁) Prod.fst
        (.ask false (fun r => .ask true (fun _ => .done r))) (initial (fun _ => True)) ∧
      ¬ canStart (machine (forgetExtra W J hi A B) w₁) Prod.fst (initial (fun _ => True)) true ∧
      accepts (machine (forgetExtra W J hi A B) w₁) Prod.snd
        (.ask true (fun r => .done r)) (initial (fun _ => True)) := by
  obtain ⟨a,n⟩ := not_forall.mp (mt (forgetFull W J hi A B).mp h)
  exact ⟨a,noncommuting _ _ n,orderEffect _ a _ _ n (forgetIdem W J hi A B a)⟩

theorem traceSeparation (A B : List TopW) (write : Signal W J) (c : Signal W J → M) :
    protectedBy (forgetExtra W J hi A B) write c ↔
      ∀ (y : Retained W J (A ++ B)) (o : Lost W J A) (z z' : Increment W J A B),
        c ((staged W J hi A B).symm (y,o,z)) = c ((staged W J hi A B).symm (y,o,z')) → z = z' := by
  rw [decoderIff]
  have t₁ := exactRead W J hi A B (fun a m => c a = m)
  constructor
  · rintro ⟨d,h⟩ y o z z' e
    refine t₁.mp ⟨d,?_⟩ y o z z' _ e rfl
    rintro a _ rfl
    exact h a
  · intro sep
    obtain ⟨d,h⟩ := t₁.mpr (fun y o z z' _ e f => sep y o z z' (e.trans f.symm))
    exact ⟨d,fun a => h a _ rfl⟩

theorem protectiveCapacity (A B : List TopW) (write : Signal W J) :
    (∃ c : Retained W J A → M, protectedBy (forgetExtra W J hi A B) write
      (fun a => c (keepPart W J hi A a))) ↔ Nonempty (Increment W J A B ↪ M) := by
  constructor
  · rintro ⟨c,h⟩
    let y := keepPart W J hi (A ++ B) (blank W J)
    let o := emptyMemory W J A
    exact ⟨⟨fun z => c (keepPart W J hi A ((staged W J hi A B).symm (y,o,z))),
      fun z z' e => (traceSeparation W J hi A B write _).mp h y o z z' e⟩⟩
  · intro cap
    obtain ⟨c,d,h⟩ := (extraCapacity W J hi A B).mpr cap
    refine ⟨c,(protectionIff _ _ _).mpr ?_⟩
    intro a b e k
    obtain ⟨u₁,u₂⟩ := (forgetFibres W J hi A B a b).mp e
    exact (h a).symm.trans ((congrArg₂ (fun y o => d y o (c (keepPart W J hi A a))) u₁ u₂).trans
      ((congrArg (d (keepPart W J hi (A ++ B) b) (memory W J hi A b)) k).trans (h b)))
end Trace
end
#print axioms canStart
#print axioms startIff
#print axioms startFailure
#print axioms unavoidable
#print axioms generationIff
#print axioms escapeIff
#print axioms changedLaw
#print axioms partialBit
#print axioms possibleOnly
#print axioms tracked
#print axioms initial
#print axioms conflict
#print axioms trackedAfter
#print axioms conflictTrap
#print axioms conflictLost
#print axioms snapshot
#print axioms snapshotIff
#print axioms causeIff
#print axioms device
#print axioms machine
#print axioms readNow
#print axioms totalDevice
#print axioms readThenErase
#print axioms erasedCurrent
#print axioms erasedOrigin
#print axioms eraseFirstIff
#print axioms orderEffect
#print axioms noncommuting
#print axioms protectedBy
#print axioms protectionIff
#print axioms decoderIff
#print axioms oneReadEnough
#print axioms blindIff
#print axioms traceOrder
#print axioms traceSeparation
#print axioms protectiveCapacity
end KUOS.Architecture.DependentOriginationEtaV109
