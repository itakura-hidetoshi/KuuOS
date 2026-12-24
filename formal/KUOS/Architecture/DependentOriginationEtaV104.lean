import KUOS.Architecture.DependentOriginationEtaV103
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Finite restriction, minimal auxiliary memory and reversible extension.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV104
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

/-- The observable invariant. The original comparisons are retained in their own type. -/
abbrev Signal := {a : Family W // Central W a ∧ Supported W J a}

def readout (a : Symmetry W hi J) : Signal W J :=
  ⟨traceAt W J hi a.hom,traceCentral W J hi a.hom,traceSupported W J hi a.hom⟩

theorem readoutOnto : Function.Surjective (readout W J hi) := by
  intro a
  exact ⟨realize W J hi a.val a.property.1,Subtype.ext (realizeSupported W J hi _ _ a.property.2)⟩

theorem readoutIff (a b : Symmetry W hi J) :
    readout W J hi a = readout W J hi b ↔ Nonempty (a.hom ≅ b.hom) :=
  ⟨fun h => (traceIff W J hi _ _).mpr (congrArg Subtype.val h),
    fun h => Subtype.ext ((traceIff W J hi _ _).mp h)⟩

def survives (ts : List TopW) (x : C) : Prop := ∀ T ∈ ts, Visible W T x

include hi in
theorem stableMask (ts : List TopW) {x y : C} (f : W.Q.obj x ⟶ W.Q.obj y) :
    survives W ts x ↔ survives W ts y := by
  unfold survives
  exact forall_congr' fun T => forall_congr' fun _ => not_congr (emptyAlong hi T f)

def splice (ts : List TopW) (a b : Signal W J) : Signal W J := by
  refine ⟨fun x => if survives W ts x then a.val x else b.val x,?_,?_⟩
  · intro x y f
    change f ≫ (if survives W ts y then a.val y else b.val y) = (if survives W ts x then a.val x else b.val x) ≫ f
    by_cases h : survives W ts x
    · rw [if_pos h,if_pos ((stableMask W hi ts f).mp h)]
      exact a.property.1 x y f
    · rw [if_neg h,if_neg (mt (stableMask W hi ts f).mpr h)]
      exact b.property.1 x y f
  · intro x n
    change (if survives W ts x then a.val x else b.val x) = 𝟙 _
    split
    · exact a.property.2 x n
    · exact b.property.2 x n

def blank : Signal W J :=
  ⟨oneFamily W,by intro x y f; simp [oneFamily],by intro x _; rfl⟩

def project (ts : List TopW) (a : Signal W J) : Signal W J :=
  splice W J hi ts a (blank W J)

theorem projectAt (ts : List TopW) (a : Signal W J) (x : C) :
    (project W J hi ts a).val x = if survives W ts x then a.val x else 𝟙 _ := rfl

theorem travelProject (ts : List TopW) (a : Symmetry W hi J) :
    readout W J hi (travel W J hi ts J a) = project W J hi ts (readout W J hi a) := by
  apply Subtype.ext
  funext x
  rw [projectAt]
  by_cases v : Visible W J x
  · split
    · exact kept W J hi J a ts x v (by assumption)
    · exact erased W J hi J a ts x v (by assumption)
  · rw [(readout W J hi (travel W J hi ts J a)).property.2 x v,(readout W J hi a).property.2 x v]
    simp

theorem projectAppend (ts us : List TopW) (a : Signal W J) :
    project W J hi (ts ++ us) a = project W J hi us (project W J hi ts a) := by
  apply Subtype.ext
  funext x
  have h : survives W (ts ++ us) x ↔ survives W ts x ∧ survives W us x := by
    simp only [survives,List.mem_append]
    exact ⟨fun h => ⟨fun T m => h T (.inl m),fun T m => h T (.inr m)⟩,
      fun h T m => m.elim (h.1 T) (h.2 T)⟩
  rw [projectAt,projectAt,projectAt]
  by_cases v : survives W us x <;> simp [h,v]

theorem projectIdem (ts : List TopW) (a : Signal W J) :
    project W J hi ts (project W J hi ts a) = project W J hi ts a := by
  apply Subtype.ext
  funext x
  by_cases h : survives W ts x <;> simp [projectAt,h]

theorem projectComm (ts us : List TopW) (a : Signal W J) :
    project W J hi ts (project W J hi us a) = project W J hi us (project W J hi ts a) := by
  apply Subtype.ext
  funext x
  by_cases h : survives W ts x <;> simp [projectAt,h]

theorem lossMonotone (ts us : List TopW) (a b : Signal W J)
    (h : project W J hi ts a = project W J hi ts b) :
    project W J hi (ts ++ us) a = project W J hi (ts ++ us) b := by
  rw [projectAppend,projectAppend,h]

theorem travelCompose (ts us : List TopW) (a : Symmetry W hi J) :
    Nonempty ((travel W J hi (ts ++ us) J a).hom ≅
      (travel W J hi us J (travel W J hi ts J a)).hom) := by
  rw [← readoutIff W J hi,travelProject,travelProject,travelProject,projectAppend]

abbrev Retained (ts : List TopW) :=
  {a : Signal W J // ∀ x, ¬ survives W ts x → a.val x = 𝟙 _}

abbrev Lost (ts : List TopW) :=
  {a : Signal W J // ∀ x, survives W ts x → a.val x = 𝟙 _}

def keepPart (ts : List TopW) (a : Signal W J) : Retained W J ts :=
  ⟨project W J hi ts a,fun x h => by rw [projectAt,if_neg h]⟩

def memory (ts : List TopW) (a : Signal W J) : Lost W J ts :=
  ⟨splice W J hi ts (blank W J) a,fun x h => by
    change (if survives W ts x then 𝟙 (W.Q.obj x) else a.val x) = _
    rw [if_pos h]⟩

def emptyMemory (ts : List TopW) : Lost W J ts := ⟨blank W J,fun _ _ => rfl⟩

def decompose (ts : List TopW) :
    Signal W J ≃ Retained W J ts × Lost W J ts where
  toFun a := (keepPart W J hi ts a,memory W J hi ts a)
  invFun z := splice W J hi ts z.1.val z.2.val
  left_inv a := by
    apply Subtype.ext
    funext x
    by_cases h : survives W ts x <;> simp [keepPart,project,memory,splice,h]
  right_inv := by
    rintro ⟨b,c⟩
    apply Prod.ext
    · apply Subtype.ext
      apply Subtype.ext
      funext x
      by_cases h : survives W ts x
      · simp [keepPart,project,splice,h]
      · simp [keepPart,project,splice,h,blank,oneFamily,b.property x h]
    · apply Subtype.ext
      apply Subtype.ext
      funext x
      by_cases h : survives W ts x
      · simp [memory,splice,h,blank,oneFamily,c.property x h]
      · simp [memory,splice,h]

theorem memoryEmptyIff (ts : List TopW) (a : Symmetry W hi J) :
    memory W J hi ts (readout W J hi a) = emptyMemory W J ts ↔
      Nonempty ((travel W J hi ts J a).hom ≅ a.hom) := by
  rw [recoverIff]
  constructor
  · intro e x n
    change survives W ts x
    by_contra h
    have v := congrArg (fun z : Lost W J ts => z.val.val x) e
    apply n
    change (if survives W ts x then 𝟙 _ else traceAt W J hi a.hom x) = 𝟙 _ at v
    rw [if_neg h] at v
    exact v
  · intro h
    apply Subtype.ext
    apply Subtype.ext
    funext x
    change (if survives W ts x then 𝟙 _ else traceAt W J hi a.hom x) = 𝟙 _
    split
    · rfl
    · rename_i n
      exact not_not.mp (mt (h x) n)

section Codes
variable {Y : Type w} {Z : Type v} {M : Type t}

def Sufficient (f : Y → Z → M) : Prop :=
  ∀ y, Function.Injective (f y)

def Coarser {N : Type u} (g : Y → Z → N) (f : Y → Z → M) : Prop :=
  ∀ y z y' z', f y z = f y' z' → g y z = g y' z'

theorem decoderIff (f : Y → Z → M) (z₀ : Z) :
    (∃ d : Y → M → Z, ∀ y z, d y (f y z) = z) ↔ Sufficient f := by
  constructor
  · rintro ⟨d,h⟩ y z z' e
    exact (h y z).symm.trans ((congrArg (d y) e).trans (h y z'))
  · intro h
    letI : Nonempty Z := ⟨z₀⟩
    exact ⟨fun y => Function.invFun (f y),fun y => Function.leftInverse_invFun (h y)⟩

theorem tightMinimal {N : Type u} (f : Y → Z → M) (g : Y → Z → N)
    (onto : ∀ y, Function.Surjective (f y)) (s : Sufficient g) (c : Coarser g f) :
    Coarser f g := by
  intro y z y' z' e
  obtain ⟨a,k⟩ := onto y (f y' z')
  have t : z = a := s y (e.trans (c y a y' z' k).symm)
  exact (congrArg (f y) t).trans k

theorem exactRename {N : Type u} (f : Y → Z → M) (g : Y → Z → N)
    (a : ∀ y, Function.Bijective (f y)) (b : ∀ y, Function.Bijective (g y)) :
    ∃! e : Y → M ≃ N, ∀ y z, e y (f y z) = g y z := by
  let e := fun y => (Equiv.ofBijective (f y) (a y)).symm.trans (Equiv.ofBijective (g y) (b y))
  have h : ∀ y z, e y (f y z) = g y z := by
    intro y z
    exact congrArg (g y) ((Equiv.ofBijective (f y) (a y)).symm_apply_apply z)
  refine ⟨e,h,?_⟩
  intro d k
  funext y
  apply Equiv.ext
  intro m
  obtain ⟨z,rfl⟩ := (a y).2 m
  exact (k y z).trans (h y z).symm

def labelSwap (y₀ : Y) (a b : Z) (y : Y) : Z ≃ Z :=
  if y = y₀ then Equiv.swap a b else Equiv.refl Z

theorem competing (y₀ y₁ : Y) (a b : Z) (p : y₀ ≠ y₁) (q : a ≠ b) :
    ∃ f g : Y → Z → Z, (∀ y, Function.Bijective (f y)) ∧
      (∀ y, Function.Bijective (g y)) ∧ ¬ Coarser g f ∧ ¬ Coarser f g := by
  let g := fun y => labelSwap y₀ a b y
  have e : g y₀ a = b := by simp [g,labelSwap]
  have k : ∀ z, g y₁ z = z := by intro z; simp [g,labelSwap,Ne.symm p]
  refine ⟨fun _ => id, fun y => g y,fun _ => Function.bijective_id,fun y => (g y).bijective,?_,?_⟩
  · intro h
    exact q ((k a).symm.trans ((h y₀ a y₁ a rfl).symm.trans e))
  · intro h
    exact q (h y₀ a y₁ b (e.trans (k b).symm))

theorem leastIff :
    (∃ f : Y → Z → Z, Sufficient f ∧ ∀ g : Y → Z → Z, Sufficient g → Coarser f g) ↔
      Subsingleton Y ∨ Subsingleton Z := by
  constructor
  · rintro ⟨f,s,h⟩
    by_cases t : Subsingleton Y
    · exact .inl t
    right
    have k : Nontrivial Y := not_subsingleton_iff_nontrivial.mp t
    obtain ⟨y,y',p⟩ := k.exists_pair_ne
    constructor
    intro a b
    by_contra n
    obtain ⟨u,v,hu,hv,c,_⟩ := competing y y' a b p n
    have d := tightMinimal v f (fun i => (hv i).2) s (h v (fun i => (hv i).1))
    exact c (fun i x j z e => d i x j z (h u (fun l => (hu l).1) i x j z e))
  · intro h
    refine ⟨fun _ => id,fun _ => Function.injective_id,?_⟩
    intro g s y z y' z' e
    rcases h with k | k
    · have t := k.elim y y'
      subst y'
      exact s y e
    · exact k.elim z z'
end Codes

section Recovery
variable {M : Type t}

def encode (ts : List TopW) (f : Signal W J → M) (y : Retained W J ts) (z : Lost W J ts) : M :=
  f ((decompose W J hi ts).symm (y,z))

theorem decodeSignal (ts : List TopW) (f : Signal W J → M) :
    (∃ d : Retained W J ts → M → Signal W J,
      ∀ a, d (keepPart W J hi ts a) (f a) = a) ↔ Sufficient (encode W J hi ts f) := by
  let e := decompose W J hi ts
  constructor
  · rintro ⟨d,h⟩ y z z' k
    have eq : ∀ b : Lost W J ts, d y (encode W J hi ts f y b) = e.symm (y,b) := by
      intro b
      have t := h (e.symm (y,b))
      change d (e (e.symm (y,b))).1 (encode W J hi ts f y b) = _ at t
      rw [e.apply_symm_apply] at t
      exact t
    have t := (eq z).symm.trans ((congrArg (d y) k).trans (eq z'))
    exact congrArg Prod.snd (e.symm.injective t)
  · intro h
    obtain ⟨d,k⟩ := (decoderIff (encode W J hi ts f) (emptyMemory W J ts)).mpr h
    refine ⟨fun y m => e.symm (y,d y m),?_⟩
    intro a
    have t := k (e a).1 (e a).2
    change d (e a).1 (f (e.symm (e a))) = (e a).2 at t
    rw [e.symm_apply_apply] at t
    change e.symm ((e a).1,d (e a).1 (f a)) = a
    rw [t]
    exact e.symm_apply_apply a

theorem capacityIff (ts : List TopW) :
    (∃ (f : Signal W J → M) (d : Retained W J ts → M → Signal W J),
      ∀ a, d (keepPart W J hi ts a) (f a) = a) ↔ Nonempty (Lost W J ts ↪ M) := by
  constructor
  · rintro ⟨f,d,h⟩
    have s := (decodeSignal W J hi ts f).mp ⟨d,h⟩
    let y := keepPart W J hi ts (blank W J)
    exact ⟨⟨encode W J hi ts f y,s y⟩⟩
  · rintro ⟨i⟩
    refine ⟨fun a => i (memory W J hi ts a),(decodeSignal W J hi ts _).mpr ?_⟩
    intro y z z' k
    let e := decompose W J hi ts
    change i (e (e.symm (y,z))).2 = i (e (e.symm (y,z'))).2 at k
    rw [e.apply_symm_apply,e.apply_symm_apply] at k
    exact i.injective k

theorem memoryOrder (ts : List TopW) :
    (∃ f : Retained W J ts → Lost W J ts → Lost W J ts, Sufficient f ∧
      ∀ g : Retained W J ts → Lost W J ts → Lost W J ts, Sufficient g → Coarser f g) ↔
      Subsingleton (Retained W J ts) ∨ Subsingleton (Lost W J ts) :=
  leastIff

def exchange (ts : List TopW) (p : Signal W J × Lost W J ts) : Signal W J × Lost W J ts :=
  ((decompose W J hi ts).symm (keepPart W J hi ts p.1,p.2),memory W J hi ts p.1)

theorem exchangeTwice (ts : List TopW) : Function.Involutive (exchange W J hi ts) := by
  rintro ⟨a,m⟩
  let e := decompose W J hi ts
  change (e.symm ((e (e.symm ((e a).1,m))).1,(e a).2),(e (e.symm ((e a).1,m))).2) = (a,m)
  rw [e.apply_symm_apply]
  exact congrArg (fun b => (b,m)) (e.symm_apply_apply a)

def reversible (ts : List TopW) : Equiv.Perm (Signal W J × Lost W J ts) :=
  ⟨exchange W J hi ts,exchange W J hi ts,exchangeTwice W J hi ts,exchangeTwice W J hi ts⟩

theorem cleanRun (ts : List TopW) (a : Symmetry W hi J) :
    reversible W J hi ts (readout W J hi a,emptyMemory W J ts) =
      (readout W J hi (travel W J hi ts J a),memory W J hi ts (readout W J hi a)) := by
  rw [travelProject]
  apply Prod.ext
  · apply Subtype.ext
    funext x
    change (splice W J hi ts (project W J hi ts (readout W J hi a)) (blank W J)).val x = _
    by_cases h : survives W ts x <;> simp [project,splice,h]
  · rfl
end Recovery
end
#print axioms Signal
#print axioms readout
#print axioms readoutOnto
#print axioms readoutIff
#print axioms survives
#print axioms stableMask
#print axioms splice
#print axioms blank
#print axioms project
#print axioms projectAt
#print axioms travelProject
#print axioms projectAppend
#print axioms projectIdem
#print axioms projectComm
#print axioms lossMonotone
#print axioms travelCompose
#print axioms Retained
#print axioms Lost
#print axioms keepPart
#print axioms memory
#print axioms emptyMemory
#print axioms decompose
#print axioms memoryEmptyIff
#print axioms Sufficient
#print axioms Coarser
#print axioms decoderIff
#print axioms tightMinimal
#print axioms exactRename
#print axioms labelSwap
#print axioms competing
#print axioms leastIff
#print axioms encode
#print axioms decodeSignal
#print axioms capacityIff
#print axioms memoryOrder
#print axioms exchange
#print axioms exchangeTwice
#print axioms reversible
#print axioms cleanRun
end KUOS.Architecture.DependentOriginationEtaV104
