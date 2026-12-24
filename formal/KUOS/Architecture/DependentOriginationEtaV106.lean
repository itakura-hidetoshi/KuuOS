import KUOS.Architecture.DependentOriginationEtaV105
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Future demands, nondeterministic reobservation and reacquisition.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV106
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

section Queries
variable {I : Type w} {O : I → Type t} {R : I → Type v} {M : Type l}
  (watch : ∀ i, Signal W J → O i)
  (read : ∀ i, Signal W J → R i → Prop)
  (code : Signal W J → M)

/-- No assumption that the read returns, or that it is single valued. -/
def Available (P : I → Prop) : Prop :=
  ∀ i, P i → ∀ a, ∃ r, read i a r

def Collision (A B : List TopW) (P : I → Prop) (a b : Signal W J) : Prop :=
  forgetExtra W J hi A B a = forgetExtra W J hi A B b ∧
    ∃ i, P i ∧ watch i a ≠ watch i b ∧ ∃ r, read i a r ∧ read i b r

def Distinguishes (A B : List TopW) (P : I → Prop) : Prop :=
  ∀ a b, Collision W J hi watch read A B P a b → code a ≠ code b

def Decodable (A B : List TopW) (P : I → Prop) : Prop :=
  ∃ d : ∀ i, Signal W J → M → R i → O i,
    ∀ i, P i → ∀ a r, read i a r →
      d i (forgetExtra W J hi A B a) (code a) r = watch i a

theorem decodeIff (A B : List TopW) (P : I → Prop) :
    Decodable W J hi watch read code A B P ↔ Distinguishes W J hi watch read code A B P := by
  constructor
  · rintro ⟨d,h⟩ a b ⟨f,i,p,n,r,u,v⟩ k
    apply n
    rw [← h i p a r u,← h i p b r v,f,k]
  · intro h
    let fitsRead := fun (i : I) (y : Signal W J) (z : M) (r : R i) (a : Signal W J) =>
      forgetExtra W J hi A B a = y ∧ code a = z ∧ read i a r
    let d := fun (i : I) (y : Signal W J) (z : M) (r : R i) =>
      if e : ∃ a, fitsRead i y z r a then watch i (Classical.choose e) else watch i (blank W J)
    refine ⟨d,?_⟩
    intro i p a r u
    have e : ∃ b, fitsRead i (forgetExtra W J hi A B a) (code a) r b := ⟨a,rfl,rfl,u⟩
    unfold d
    rw [dif_pos e]
    obtain ⟨f,k,v⟩ := Classical.choose_spec e
    by_contra n
    exact h _ _ ⟨f,i,p,n,r,v,u⟩ k

def Ready (A B : List TopW) (P : I → Prop) : Prop :=
  Available W J read P ∧ Decodable W J hi watch read code A B P

theorem failureIff (A B : List TopW) (P : I → Prop) :
    ¬ Ready W J hi watch read code A B P ↔
      (∃ i, P i ∧ ∃ a, ∀ r, ¬ read i a r) ∨
      ∃ a b, Collision W J hi watch read A B P a b ∧ code a = code b := by
  constructor
  · intro n
    by_cases t : Available W J read P
    · right
      by_contra h
      apply n
      refine ⟨t,(decodeIff W J hi watch read code A B P).mpr ?_⟩
      exact fun a b c e => h ⟨a,b,c,e⟩
    · left
      by_contra h
      apply t
      intro i p a
      by_contra k
      exact h ⟨i,p,a,fun r u => k ⟨r,u⟩⟩
  · rintro (⟨i,p,a,h⟩ | ⟨a,b,c,e⟩) s
    · obtain ⟨r,k⟩ := s.1 i p a
      exact h r k
    · exact (decodeIff W J hi watch read code A B P).mp s.2 a b c e

theorem responseOnly (A B : List TopW) (P : I → Prop) :
    Decodable W J hi watch read (fun _ => ()) A B P ↔
      ∀ a b, ¬ Collision W J hi watch read A B P a b := by
  rw [decodeIff]
  exact ⟨fun h a b c => h a b c rfl,fun h a b c => (h a b c).elim⟩

theorem codingIff (A B : List TopW) (P : I → Prop) :
    (∃ f : Signal W J → M, Ready W J hi watch read f A B P) ↔
    Available W J read P ∧ ∃ f : Signal W J → M,
      ∀ a b, Collision W J hi watch read A B P a b → f a ≠ f b := by
  constructor
  · rintro ⟨f,t,d⟩
    exact ⟨t,f,(decodeIff W J hi watch read f A B P).mp d⟩
  · rintro ⟨t,f,h⟩
    exact ⟨f,t,(decodeIff W J hi watch read f A B P).mpr h⟩

theorem restrictRequests (A B : List TopW) {P Q : I → Prop} (h : ∀ i, P i → Q i)
    (s : Ready W J hi watch read code A B Q) :
    Ready W J hi watch read code A B P := by
  obtain ⟨t,d,k⟩ := s
  exact ⟨fun i p => t i (h i p),d,fun i p => k i (h i p)⟩

theorem refineRead (A B : List TopW) (P : I → Prop) {T : I → Type m}
    (read' : ∀ i, Signal W J → T i → Prop)
    (h : ∀ i, P i → ∀ a b r, read' i a r → read' i b r → ∃ s, read i a s ∧ read i b s)
    (s : Decodable W J hi watch read code A B P) :
    Decodable W J hi watch read' code A B P := by
  rw [decodeIff] at s ⊢
  rintro a b ⟨f,i,p,n,r,u,v⟩
  exact s a b ⟨f,i,p,n,h i p a b r u v⟩

variable (requests : ℕ → I → Prop)

def Due (n : ℕ) (i : I) := ∃ k ≤ n, requests k i
def Future (i : I) := ∃ k, requests k i

theorem horizonIff (A B : List TopW) :
    Ready W J hi watch read code A B (Future requests) ↔
      ∀ n, Ready W J hi watch read code A B (Due requests n) := by
  constructor
  · intro h n
    refine restrictRequests W J hi watch read code A B ?_ h
    rintro i ⟨k,_,p⟩
    exact ⟨k,p⟩
  · intro h
    constructor
    · rintro i ⟨n,p⟩
      exact (h n).1 i ⟨n,le_rfl,p⟩
    · rw [decodeIff]
      rintro a b ⟨f,i,⟨n,p⟩,c,r,u,v⟩
      exact (decodeIff W J hi watch read code A B _).mp (h n).2 a b
        ⟨f,i,⟨n,le_rfl,p⟩,c,r,u,v⟩

theorem firstFailure (A B : List TopW)
    (now : Ready W J hi watch read code A B (Due requests 0))
    (later : ¬ Ready W J hi watch read code A B (Future requests)) :
    ∃ n : ℕ, 0 < n ∧ (¬ Ready W J hi watch read code A B (Due requests n)) ∧
      ∀ k < n, Ready W J hi watch read code A B (Due requests k) := by
  have t := not_forall.mp (mt (horizonIff W J hi watch read code requests A B).mpr later)
  refine ⟨Nat.find t,Nat.pos_of_ne_zero ?_,Nat.find_spec t,?_⟩
  · intro e
    have k := Nat.find_spec t
    rw [e] at k
    exact k now
  · intro k h
    exact not_not.mp (Nat.find_min t h)
end Queries

section After
variable {I : Type w} {O : I → Type t} {R : I → Type v}
  (watch : ∀ i, Signal W J → O i)
  (read : ∀ i, Signal W J → R i → Prop)

def PostOnly (A B : List TopW) : Prop :=
  ∀ i a r, read i a r ↔ read i (forgetExtra W J hi A B a) r

theorem postOnlyIff (A B : List TopW) (P : I → Prop)
    (post : PostOnly W J hi read A B) (live : Available W J read P) :
    Ready W J hi watch read (fun _ => ()) A B P ↔
      ∀ i, P i → ∀ a, watch i (forgetExtra W J hi A B a) = watch i a := by
  constructor
  · rintro ⟨_,d,h⟩ i p a
    obtain ⟨r,u⟩ := live i p a
    have v := h i p _ r ((post i a r).mp u)
    rw [forgetIdem] at v
    exact v.symm.trans (h i p a r u)
  · intro h
    exact ⟨live,fun i y _ _ => watch i y,fun i p a _ _ => h i p a⟩

theorem postFactor (A B : List TopW) (post : PostOnly W J hi read A B)
    (live : Available W J read (fun _ => True)) :
    Ready W J hi watch read (fun _ => ()) A B (fun _ => True) ↔
      ∃ d : ∀ i, Retained W J (A ++ B) → Lost W J A → O i,
        ∀ i a, d i (keepPart W J hi (A ++ B) a) (memory W J hi A a) = watch i a := by
  rw [postOnlyIff W J hi watch read _ _ _ post live,← safeForget W J hi A B watch]
  exact ⟨fun h i => h i trivial,fun h i _ => h i⟩

theorem becomesNecessary (A B : List TopW) (P Q : I → Prop)
    (post : PostOnly W J hi read A B)
    (live : Available W J read Q)
    (now : Ready W J hi watch read (fun _ => ()) A B P) :
    (¬ Ready W J hi watch read (fun _ => ()) A B Q) ↔
    ∃ i, Q i ∧ ¬ P i ∧ ∃ a, watch i (forgetExtra W J hi A B a) ≠ watch i a := by
  have h := (postOnlyIff W J hi watch read A B P post now.1).mp now
  rw [postOnlyIff W J hi watch read A B Q post live]
  constructor
  · intro n
    by_contra k
    apply n
    intro i q a
    by_contra e
    exact k ⟨i,q,fun p => e (h i p a),a,e⟩
  · rintro ⟨i,q,_,a,n⟩ t
    exact n (t i q a)
end After

def reload (A B : List TopW) (y : Signal W J) (z : Increment W J A B) : Signal W J :=
  (staged W J hi A B).symm ((staged W J hi A B y).1,(staged W J hi A B y).2.1,z)

theorem reloadIff (A B : List TopW) (a : Signal W J) (z : Increment W J A B) :
    reload W J hi A B (forgetExtra W J hi A B a) z = a ↔
      z = collect W J hi A B (keepPart W J hi A a) := by
  let e := staged W J hi A B
  have k : e (forgetExtra W J hi A B a) =
      (keepPart W J hi (A ++ B) a,memory W J hi A a,zeroIncrement W J A B) :=
    e.apply_symm_apply _
  change e.symm ((e (forgetExtra W J hi A B a)).1,(e (forgetExtra W J hi A B a)).2.1,z) = a ↔ _
  rw [k,e.symm_apply_eq]
  change (keepPart W J hi (A ++ B) a,memory W J hi A a,z) = staged W J hi A B a ↔ _
  rw [stagedAt]
  simp

theorem forgetFibres (A B : List TopW) (a b : Signal W J) :
    forgetExtra W J hi A B a = forgetExtra W J hi A B b ↔
      keepPart W J hi (A ++ B) a = keepPart W J hi (A ++ B) b ∧
      memory W J hi A a = memory W J hi A b := by
  unfold forgetExtra
  rw [(staged W J hi A B).symm.injective.eq_iff]
  simp

theorem reloadOnStage (A B : List TopW) (y : Retained W J (A ++ B)) (o : Lost W J A)
    (z : Increment W J A B) :
    reload W J hi A B (forgetExtra W J hi A B ((staged W J hi A B).symm (y,o,z))) z =
      (staged W J hi A B).symm (y,o,z) := by
  rw [forgetAt]
  unfold reload
  rw [Equiv.apply_symm_apply]

theorem fullPostOnly (A B : List TopW) {R : Type v}
    (r : Signal W J → R → Prop)
    (live : ∀ a, ∃ t, r a t)
    (post : ∀ a t, r a t ↔ r (forgetExtra W J hi A B a) t) :
    (∃ d : Signal W J → R → Signal W J, ∀ a t, r a t →
      d (forgetExtra W J hi A B a) t = a) ↔ Subsingleton (Increment W J A B) := by
  rw [← forgetFull W J hi A B]
  constructor
  · rintro ⟨d,h⟩ a
    obtain ⟨t,u⟩ := live a
    have k := h _ t ((post a t).mp u)
    rw [forgetIdem] at k
    exact k.symm.trans (h a t u)
  · intro h
    exact ⟨fun y _ => y,fun a _ _ => h a⟩

theorem exactRead (A B : List TopW) {T : Type v} (r : Signal W J → T → Prop) :
    (∃ d : Signal W J → T → Signal W J, ∀ a t, r a t → d (forgetExtra W J hi A B a) t = a) ↔
    ∀ (y : Retained W J (A ++ B)) (o : Lost W J A) (z z' : Increment W J A B) (t : T),
      r ((staged W J hi A B).symm (y,o,z)) t →
      r ((staged W J hi A B).symm (y,o,z')) t → z = z' := by
  let e := staged W J hi A B
  constructor
  · rintro ⟨d,h⟩ y o z z' t u v
    have a := h _ t u
    have b := h _ t v
    rw [forgetAt] at a b
    exact congrArg (fun p : Retained W J (A ++ B) × Lost W J A × Increment W J A B => p.2.2)
      (e.symm.injective (a.symm.trans b))
  · intro sep
    let ok := fun (y : Signal W J) (t : T) (z : Increment W J A B) => r (reload W J hi A B y z) t
    refine ⟨fun y t => if h : ∃ z, ok y t z then reload W J hi A B y (Classical.choose h) else y,?_⟩
    intro a t ha
    let z := collect W J hi A B (keepPart W J hi A a)
    let y := forgetExtra W J hi A B a
    have recov : reload W J hi A B y z = a := (reloadIff W J hi A B a z).mpr rfl
    have v : r (reload W J hi A B y z) t := by rw [recov]; exact ha
    have h : ∃ b, ok y t b := ⟨z,v⟩
    change (if h' : ∃ b, ok y t b then reload W J hi A B y (Classical.choose h') else y) = a
    rw [dif_pos h]
    have k := sep (e y).1 (e y).2.1 (Classical.choose h) z t (Classical.choose_spec h) v
    rw [k]
    exact recov

theorem jointCapacity (A B : List TopW) {M : Type l} {T : Type v} :
    (∃ (f : Retained W J A → M) (r : Retained W J A → T)
        (d : Retained W J (A ++ B) → Lost W J A → M → T → Signal W J),
      ∀ a, d (keepPart W J hi (A ++ B) a) (memory W J hi A a)
        (f (keepPart W J hi A a)) (r (keepPart W J hi A a)) = a) ↔
    Nonempty (Increment W J A B ↪ (M × T)) := by
  rw [← extraCapacity W J hi A B]
  constructor
  · rintro ⟨f,r,d,h⟩
    exact ⟨fun y => (f y,r y),fun y o p => d y o p.1 p.2,h⟩
  · rintro ⟨g,d,h⟩
    exact ⟨fun y => (g y).1,fun y => (g y).2,fun y o m t => d y o (m,t),h⟩
end
#print axioms Available
#print axioms Collision
#print axioms Distinguishes
#print axioms Decodable
#print axioms decodeIff
#print axioms Ready
#print axioms failureIff
#print axioms responseOnly
#print axioms codingIff
#print axioms restrictRequests
#print axioms refineRead
#print axioms Due
#print axioms Future
#print axioms horizonIff
#print axioms firstFailure
#print axioms PostOnly
#print axioms postOnlyIff
#print axioms postFactor
#print axioms becomesNecessary
#print axioms reload
#print axioms reloadIff
#print axioms forgetFibres
#print axioms reloadOnStage
#print axioms fullPostOnly
#print axioms exactRead
#print axioms jointCapacity
end KUOS.Architecture.DependentOriginationEtaV106
