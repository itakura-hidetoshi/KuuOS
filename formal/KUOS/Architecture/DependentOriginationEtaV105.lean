import KUOS.Architecture.DependentOriginationEtaV104
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Incremental storage, coherent recoding and observation-preserving forgetting.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV105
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

theorem survivesAppend (A B : List TopW) (x : C) :
    survives W (A ++ B) x ↔ survives W A x ∧ survives W B x := by
  simp only [survives,List.mem_append]
  exact ⟨fun h => ⟨fun T m => h T (.inl m),fun T m => h T (.inr m)⟩,
    fun h T m => m.elim (h.1 T) (h.2 T)⟩

theorem memoryAt (A : List TopW) (a : Signal W J) (x : C) :
    (memory W J hi A a).val.val x = if survives W A x then 𝟙 _ else a.val x := rfl

theorem spliceAt (A : List TopW) (a b : Signal W J) (x : C) :
    (splice W J hi A a b).val x = if survives W A x then a.val x else b.val x := rfl

/-- A part lost in B, with no stored value at points already lost in A. -/
abbrev Increment (A B : List TopW) :=
  {d : Lost W J B // ∀ x, ¬ survives W A x → d.val.val x = 𝟙 _}

def zeroIncrement (A B : List TopW) : Increment W J A B :=
  ⟨emptyMemory W J B,fun _ _ => rfl⟩

def collect (A B : List TopW) (y : Retained W J A) : Increment W J A B := by
  refine ⟨memory W J hi B y.val,?_⟩
  intro x n
  rw [memoryAt,y.property x n]
  simp

theorem collectAt (A B : List TopW) (a : Signal W J) (x : C) :
    (collect W J hi A B (keepPart W J hi A a)).val.val.val x =
      if survives W A x ∧ ¬ survives W B x then a.val x else 𝟙 _ := by
  change (memory W J hi B (project W J hi A a)).val.val x = _
  rw [memoryAt,projectAt]
  by_cases h : survives W B x <;> simp [h]

def divide (A B : List TopW) (m : Lost W J (A ++ B)) :
    Lost W J A × Increment W J A B := by
  refine ⟨memory W J hi A m.val,⟨⟨project W J hi A m.val,?_⟩,?_⟩⟩
  · intro x b
    rw [projectAt]
    split
    · exact m.property x ((survivesAppend W A B x).mpr ⟨by assumption,b⟩)
    · rfl
  · intro x n
    change (project W J hi A m.val).val x = _
    rw [projectAt,if_neg n]

def pack (A B : List TopW) (m : Lost W J A × Increment W J A B) :
    Lost W J (A ++ B) := by
  refine ⟨splice W J hi A m.2.val.val m.1.val,?_⟩
  intro x h
  obtain ⟨a,b⟩ := (survivesAppend W A B x).mp h
  rw [spliceAt,if_pos a]
  exact m.2.val.property x b

def lossSplit (A B : List TopW) :
    Lost W J (A ++ B) ≃ Lost W J A × Increment W J A B where
  toFun := divide W J hi A B
  invFun := pack W J hi A B
  left_inv m := by
    apply Subtype.ext
    exact (decompose W J hi A).symm_apply_apply m.val
  right_inv m := by
    let r : Retained W J A := ⟨m.2.val.val,m.2.property⟩
    have e := (decompose W J hi A).apply_symm_apply (r,m.1)
    apply Prod.ext
    · exact congrArg Prod.snd e
    · apply Subtype.ext
      apply Subtype.ext
      exact congrArg (fun z : Retained W J A × Lost W J A => z.1.val) e

theorem online (A B : List TopW) (a : Signal W J) :
    lossSplit W J hi A B (memory W J hi (A ++ B) a) =
      (memory W J hi A a,collect W J hi A B (keepPart W J hi A a)) := by
  apply Prod.ext
  · apply Subtype.ext
    apply Subtype.ext
    funext x
    change (memory W J hi A (memory W J hi (A ++ B) a).val).val.val x =
      (memory W J hi A a).val.val x
    rw [memoryAt,memoryAt,memoryAt]
    by_cases h : survives W A x
    · rw [if_pos h,if_pos h]
    · have k : ¬ survives W (A ++ B) x := fun v => h ((survivesAppend W A B x).mp v).1
      rw [if_neg h,if_neg h,if_neg k]
  · apply Subtype.ext
    apply Subtype.ext
    apply Subtype.ext
    funext x
    change (project W J hi A (memory W J hi (A ++ B) a).val).val x =
      (collect W J hi A B (keepPart W J hi A a)).val.val.val x
    rw [collectAt,projectAt,memoryAt]
    rw [survivesAppend]
    by_cases h : survives W A x
    · by_cases k : survives W B x <;> simp [h,k]
    · simp [h]

theorem repeated (A : List TopW) : Subsingleton (Increment W J A A) := by
  constructor
  intro d e
  apply Subtype.ext
  apply Subtype.ext
  apply Subtype.ext
  funext x
  by_cases h : survives W A x
  · exact (d.val.property x h).trans (e.val.property x h).symm
  · exact (d.property x h).trans (e.property x h).symm

theorem retainedUpdate (A B : List TopW) (a : Signal W J) :
    (keepPart W J hi (A ++ B) a).val =
      project W J hi B (keepPart W J hi A a).val :=
  projectAppend W J hi A B a

theorem travelUpdate (A B : List TopW) (a : Symmetry W hi J) :
    Nonempty ((travel W J hi (A ++ B) J a).hom ≅
      (travel W J hi B J (travel W J hi A J a)).hom) ∧
    lossSplit W J hi A B (memory W J hi (A ++ B) (readout W J hi a)) =
      (memory W J hi A (readout W J hi a),collect W J hi A B (keepPart W J hi A (readout W J hi a))) :=
  ⟨travelCompose W J hi A B a,online W J hi A B _⟩


def overlapOK (A B : List TopW) (a : Lost W J A) (b : Lost W J B) : Prop :=
  ∀ x, ¬ survives W A x → ¬ survives W B x → a.val.val x = b.val.val x

include hi in
theorem pairIff (A B : List TopW) (a : Lost W J A) (b : Lost W J B) :
    (∃ s : Signal W J, memory W J hi A s = a ∧ memory W J hi B s = b) ↔
      overlapOK W J A B a b := by
  constructor
  · rintro ⟨s,rfl,rfl⟩ x h k
    rw [memoryAt,memoryAt,if_neg h,if_neg k]
  · intro h
    refine ⟨splice W J hi A b.val a.val,?_,?_⟩
    · apply Subtype.ext
      apply Subtype.ext
      funext x
      rw [memoryAt,spliceAt]
      by_cases v : survives W A x
      · rw [if_pos v,a.property x v]
      · simp [v]
    · apply Subtype.ext
      apply Subtype.ext
      funext x
      rw [memoryAt,spliceAt]
      by_cases v : survives W B x
      · rw [if_pos v,b.property x v]
      · rw [if_neg v]
        split
        · rfl
        · exact h x (by assumption) v

abbrev Layout (A : List TopW) := Retained W J A × Lost W J A

def recode (A B : List TopW) : Layout W J A ≃ Layout W J B :=
  (decompose W J hi A).symm.trans (decompose W J hi B)

theorem recodeChain (A B D : List TopW) (s : Layout W J A) :
    recode W J hi B D (recode W J hi A B s) = recode W J hi A D s := by
  unfold recode
  simp only [Equiv.trans_apply,Equiv.symm_apply_apply]

theorem recodeReturn (A B : List TopW) (s : Layout W J A) :
    recode W J hi B A (recode W J hi A B s) = s := by
  rw [recodeChain]
  exact (decompose W J hi A).apply_symm_apply s

def staged (A B : List TopW) :
    Signal W J ≃ Retained W J (A ++ B) × Lost W J A × Increment W J A B :=
  (decompose W J hi (A ++ B)).trans
    (Equiv.prodCongr (Equiv.refl _) (lossSplit W J hi A B))

theorem stagedAt (A B : List TopW) (a : Signal W J) :
    staged W J hi A B a =
      (keepPart W J hi (A ++ B) a,memory W J hi A a,collect W J hi A B (keepPart W J hi A a)) :=
  congrArg (fun z => (keepPart W J hi (A ++ B) a,z)) (online W J hi A B a)

theorem recodeAppend (A B : List TopW) (s : Layout W J A) :
    (recode W J hi A (A ++ B) s).1.val = project W J hi B s.1.val ∧
    lossSplit W J hi A B (recode W J hi A (A ++ B) s).2 =
      (s.2,collect W J hi A B s.1) := by
  obtain ⟨a,rfl⟩ := (decompose W J hi A).surjective s
  have e : recode W J hi A (A ++ B) (decompose W J hi A a) =
      decompose W J hi (A ++ B) a :=
    congrArg (decompose W J hi (A ++ B)) ((decompose W J hi A).symm_apply_apply a)
  rw [e]
  exact ⟨retainedUpdate W J hi A B a,online W J hi A B a⟩

theorem orderChange (A B : List TopW) (a : Signal W J) :
    project W J hi (A ++ B) a = project W J hi (B ++ A) a ∧
    (memory W J hi (A ++ B) a).val = (memory W J hi (B ++ A) a).val := by
  constructor
  · rw [projectAppend,projectAppend,projectComm]
  · apply Subtype.ext
    funext x
    rw [memoryAt,memoryAt,survivesAppend,survivesAppend,and_comm]

theorem repeatedOutput (A : List TopW) (a : Signal W J) :
    project W J hi (A ++ A) a = project W J hi A a :=
  (projectAppend W J hi A A a).trans (projectIdem W J hi A a)

theorem totalCapacity (A B : List TopW) {M : Type t} :
    (∃ (f : Signal W J → M) (d : Retained W J (A ++ B) → M → Signal W J),
      ∀ a, d (keepPart W J hi (A ++ B) a) (f a) = a) ↔
      Nonempty ((Lost W J A × Increment W J A B) ↪ M) := by
  rw [capacityIff W J hi (A ++ B)]
  let e := lossSplit W J hi A B
  exact ⟨fun ⟨f⟩ => ⟨e.symm.toEmbedding.trans f⟩,fun ⟨f⟩ => ⟨e.toEmbedding.trans f⟩⟩

theorem decodingTest (A B : List TopW) {M : Type t} (f : Signal W J → M) :
    (∃ d : Retained W J (A ++ B) → M → Signal W J,
      ∀ a, d (keepPart W J hi (A ++ B) a) (f a) = a) ↔
    ∀ y, Function.Injective (fun z => f ((staged W J hi A B).symm (y,z))) := by
  rw [decodeSignal W J hi (A ++ B)]
  let e := lossSplit W J hi A B
  constructor
  · intro h y u v k
    apply e.symm.injective
    apply h y
    exact k
  · intro h y u v k
    apply e.injective
    apply h y
    change f ((decompose W J hi (A ++ B)).symm (y,e.symm (e u))) =
      f ((decompose W J hi (A ++ B)).symm (y,e.symm (e v)))
    rw [e.symm_apply_apply,e.symm_apply_apply]
    exact k

theorem extraCapacity (A B : List TopW) {M : Type t} :
    (∃ (f : Retained W J A → M)
       (d : Retained W J (A ++ B) → Lost W J A → M → Signal W J),
       ∀ a, d (keepPart W J hi (A ++ B) a) (memory W J hi A a)
         (f (keepPart W J hi A a)) = a) ↔ Nonempty (Increment W J A B ↪ M) := by
  let e := staged W J hi A B
  constructor
  · rintro ⟨f,d,h⟩
    let y := keepPart W J hi (A ++ B) (blank W J)
    let o := emptyMemory W J A
    let input := fun z : Increment W J A B => e.symm (y,o,z)
    let code := fun z => f (keepPart W J hi A (input z))
    have t : ∀ z, d y o (code z) = input z := by
      intro z
      have k := h (input z)
      have m : (keepPart W J hi (A ++ B) (input z),memory W J hi A (input z),
          collect W J hi A B (keepPart W J hi A (input z))) = (y,o,z) :=
        (stagedAt W J hi A B (input z)).symm.trans (e.apply_symm_apply _)
      rw [Prod.mk.injEq,Prod.mk.injEq] at m
      rw [m.1,m.2.1] at k
      exact k
    refine ⟨⟨code,?_⟩⟩
    intro z z' k
    have u := (t z).symm.trans ((congrArg (d y o) k).trans (t z'))
    exact congrArg (fun p : Retained W J (A ++ B) × Lost W J A × Increment W J A B => p.2.2)
      (e.symm.injective u)
  · rintro ⟨i⟩
    letI : Nonempty (Increment W J A B) := ⟨zeroIncrement W J A B⟩
    refine ⟨fun y => i (collect W J hi A B y),fun y o m => e.symm (y,o,Function.invFun i m),?_⟩
    intro a
    change e.symm (keepPart W J hi (A ++ B) a,memory W J hi A a,
      Function.invFun i (i (collect W J hi A B (keepPart W J hi A a)))) = a
    rw [Function.leftInverse_invFun i.injective,← stagedAt W J hi A B a]
    exact e.symm_apply_apply a

/-- Restore with the extra memory erased. The old memory is left intact. -/
def forgetExtra (A B : List TopW) (a : Signal W J) : Signal W J :=
  (staged W J hi A B).symm (keepPart W J hi (A ++ B) a,memory W J hi A a,zeroIncrement W J A B)

theorem forgetAt (A B : List TopW) (y : Retained W J (A ++ B)) (o : Lost W J A)
    (z : Increment W J A B) :
    forgetExtra W J hi A B ((staged W J hi A B).symm (y,o,z)) =
      (staged W J hi A B).symm (y,o,zeroIncrement W J A B) := by
  let e := staged W J hi A B
  let a := e.symm (y,o,z)
  have m := (stagedAt W J hi A B a).symm.trans (e.apply_symm_apply (y,o,z))
  rw [Prod.mk.injEq,Prod.mk.injEq] at m
  change e.symm (keepPart W J hi (A ++ B) a,memory W J hi A a,zeroIncrement W J A B) = _
  rw [m.1,m.2.1]

theorem forgetIdem (A B : List TopW) (a : Signal W J) :
    forgetExtra W J hi A B (forgetExtra W J hi A B a) = forgetExtra W J hi A B a :=
  forgetAt W J hi A B _ _ _

theorem forgetFull (A B : List TopW) :
    (∀ a, forgetExtra W J hi A B a = a) ↔ Subsingleton (Increment W J A B) := by
  let e := staged W J hi A B
  constructor
  · intro h
    let y := keepPart W J hi (A ++ B) (blank W J)
    let o := emptyMemory W J A
    have k : ∀ z, zeroIncrement W J A B = z := by
      intro z
      have t := (forgetAt W J hi A B y o z).symm.trans (h _)
      exact congrArg (fun p : Retained W J (A ++ B) × Lost W J A × Increment W J A B => p.2.2)
        (e.symm.injective t)
    exact ⟨fun z z' => (k z).symm.trans (k z')⟩
  · intro h a
    obtain ⟨⟨y,o,z⟩,rfl⟩ := e.symm.surjective a
    exact (forgetAt W J hi A B y o z).trans
      (congrArg (fun u => e.symm (y,o,u)) (h.elim _ z))

theorem safeForget (A B : List TopW) {D : Type w} {O : D → Type t}
    (watch : ∀ i, Signal W J → O i) :
    (∀ i a, watch i (forgetExtra W J hi A B a) = watch i a) ↔
      ∃ d : ∀ i, Retained W J (A ++ B) → Lost W J A → O i,
        ∀ i a, d i (keepPart W J hi (A ++ B) a) (memory W J hi A a) = watch i a := by
  constructor
  · intro h
    exact ⟨fun i y o => watch i ((staged W J hi A B).symm (y,o,zeroIncrement W J A B)),h⟩
  · rintro ⟨d,h⟩ i a
    have m := (stagedAt W J hi A B (forgetExtra W J hi A B a)).symm.trans
      ((staged W J hi A B).apply_symm_apply
        (keepPart W J hi (A ++ B) a,memory W J hi A a,zeroIncrement W J A B))
    rw [Prod.mk.injEq,Prod.mk.injEq] at m
    rw [← h i (forgetExtra W J hi A B a),m.1,m.2.1,h i a]
end
#print axioms survivesAppend
#print axioms memoryAt
#print axioms spliceAt
#print axioms Increment
#print axioms zeroIncrement
#print axioms collect
#print axioms collectAt
#print axioms divide
#print axioms pack
#print axioms lossSplit
#print axioms online
#print axioms repeated
#print axioms retainedUpdate
#print axioms travelUpdate
#print axioms overlapOK
#print axioms pairIff
#print axioms Layout
#print axioms recode
#print axioms recodeChain
#print axioms recodeReturn
#print axioms staged
#print axioms stagedAt
#print axioms recodeAppend
#print axioms orderChange
#print axioms repeatedOutput
#print axioms totalCapacity
#print axioms decodingTest
#print axioms extraCapacity
#print axioms forgetExtra
#print axioms forgetAt
#print axioms forgetIdem
#print axioms forgetFull
#print axioms safeForget
end KUOS.Architecture.DependentOriginationEtaV105
