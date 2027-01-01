import KUOS.Architecture.DependentOriginationEtaPrimeLiftGrid

/-! Three readings, split extensions and reachable covers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeCube
open KUOS.Architecture.DependentOriginationEtaPrimeLiftGrid
open KUOS.Architecture.DependentOriginationEtaPrimeFront
open KUOS.Architecture.DependentOriginationEtaPrimePatch
open KUOS.Architecture.DependentOriginationEtaPrimeBridge
open KUOS.Architecture.DependentOriginationEtaPrimeCycle
open KUOS.Architecture.DependentOriginationEtaPrimeObjects
open KUOS.Architecture.DependentOriginationEtaPrimeSieve
open KUOS.Architecture.DependentOriginationEtaPrimeDescentSites
open KUOS.Architecture.DependentOriginationEtaPrimeTriad
open KUOS.Architecture.DependentOriginationEtaPrimeCut
open KUOS.Architecture.DependentOriginationEtaPrimeOrbit
open KUOS.Architecture.DependentOriginationEtaPrimeFamily
open KUOS.Architecture.DependentOriginationEtaPrimeCenter
open KUOS.Architecture.DependentOriginationEtaPrimeSpan
open KUOS.Architecture.DependentOriginationEtaPrimeChord
open KUOS.Architecture.DependentOriginationEtaPrimeFiber
open KUOS.Architecture.DependentOriginationEtaPrimeDuplex
open KUOS.Architecture.DependentOriginationEtaPrimeStage
open KUOS.Architecture.DependentOriginationEtaPrimeRank
open KUOS.Architecture.DependentOriginationEtaPrimeSuffix
open KUOS.Architecture.DependentOriginationEtaV141 (AdmissibleOnly)
open KUOS.Architecture.DependentOriginationEtaV181
open KUOS.Architecture.DependentOriginationEtaV193
open KUOS.Architecture.DependentOriginationEtaV190 (identity190 defect190)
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
open KUOS.Architecture.DependentOriginationEtaV25 (forwardModification reverseModification)
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

open KUOS.Architecture.DependentOriginationEtaV46
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV50
open KUOS.Architecture.DependentOriginationEtaV52 (diagram generatorNerve phiTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves yonedaRecovery nerve weighted injections weightedUniversal leftLift liftUnit leftCocont)
open KUOS.Architecture.DependentOriginationEtaV54 (restrictedHasWeights reextension)
open KUOS.Architecture.DependentOriginationEtaV55Recovery (explicitEquivalence explicitForward)

open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV114 (descentIff)
open KUOS.Architecture.DependentOriginationEtaV115 (splitIntermediate effective arrows)

open KUOS.Architecture.DependentOriginationEtaV55 (changeLegs interchange)
open KUOS.Architecture.DependentOriginationEtaV57 (chain carry compositeCriterion)
open KUOS.Architecture.DependentOriginationEtaV117 (admRestriction admCriterion admLift admExtension stackNerveOf)
open KUOS.Architecture.DependentOriginationEtaV52 (evaluate evaluationSquareAt evaluationSquare evaluationEquivalence repEvaluation)
open KUOS.Architecture.DependentOriginationEtaV53 (extensionUnit)

open KUOS.Architecture.DependentOriginationEtaV118
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV127 (allStackWeights)
open KUOS.Architecture.DependentOriginationEtaV66 (catWeights)

open KUOS.Architecture.DependentOriginationEtaV5 (pseudoAssocEq)
open KUOS.Architecture.DependentOriginationEtaV59 (comparisonSquare)
open KUOS.Architecture.DependentOriginationEtaV65 (includeFull includeLocal includeCriterionIff)
open KUOS.Architecture.DependentOriginationEtaV114 (intermediateDescent)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions AdmissibleOnly restriction
  recoverContext extendContext presentation inverseRestriction universalCriterion
  restrictionLocal rawAdmissible)

open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV59 (precomposeEquivalence rightIdentity)
open KUOS.Architecture.DependentOriginationEtaV62 (leftIdentityEq)
open KUOS.Architecture.DependentOriginationEtaV63 (restrictedPull restrictedComp restrictedId)

open KUOS.Architecture.DependentOriginationEtaV143

open KUOS.Architecture.DependentOriginationEtaV144 (liftedIso liftedMap)
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV146

open KUOS.Architecture.DependentOriginationEtaV147
open KUOS.Architecture.DependentOriginationEtaV148
open KUOS.Architecture.DependentOriginationEtaV148Transfer hiding Change
open KUOS.Architecture.DependentOriginationEtaV149
open KUOS.Architecture.DependentOriginationEtaV149Cells
open KUOS.Architecture.DependentOriginationEtaV25 (actualUnit actualCounit forwardUnit forwardCounit reverseCounit)

open KUOS.Architecture.DependentOriginationEtaV150

open KUOS.Architecture.DependentOriginationEtaV151Frames

open KUOS.Architecture.DependentOriginationEtaV152

open KUOS.Architecture.DependentOriginationEtaV153

open KUOS.Architecture.DependentOriginationEtaV154

open KUOS.Architecture.DependentOriginationEtaV155

open KUOS.Architecture.DependentOriginationEtaV156
open KUOS.Architecture.DependentOriginationEtaV157

open KUOS.Architecture.DependentOriginationEtaV158

open KUOS.Architecture.DependentOriginationEtaV159
open KUOS.Architecture.DependentOriginationEtaV160
open KUOS.Architecture.QiC60SharedEdgeV7133
open KUOS.Architecture.QiC60SharedEdgeV7138
open KUOS.Architecture.QiC60SharedEdgeV7136
open KUOS.Architecture.QiC60SharedEdgeV7135
open KUOS.Architecture.QiC60SharedEdgeV7134
open KUOS.Architecture.QiC60SharedEdgeV7132
open KUOS.Architecture.QiC60SharedEdgeV7131
open KUOS.Architecture.QiC60SharedEdgeV7130
open KUOS.Architecture.QiC60SharedEdgeV7129
open KUOS.Architecture.QiC60SharedEdgeV7128
open KUOS.Architecture.QiC60SharedEdgeV7127
open KUOS.Architecture.QiC60SharedEdgeV7126
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.QiC60SharedEdgeV7125
open KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675

open KUOS.Architecture.DependentOriginationEtaV161

open KUOS.Architecture.DependentOriginationEtaV162

open KUOS.Architecture.DependentOriginationEtaV163

open KUOS.Architecture.DependentOriginationEtaV164

open KUOS.Architecture.DependentOriginationEtaV165

open KUOS.Architecture.DependentOriginationEtaV166

open KUOS.Architecture.DependentOriginationEtaV167

open KUOS.Architecture.DependentOriginationEtaV168

open KUOS.Architecture.DependentOriginationEtaV168Supplement

open KUOS.Architecture.DependentOriginationEtaV169

open KUOS.Architecture.DependentOriginationEtaV170

open KUOS.Architecture.DependentOriginationEtaV171

open KUOS.Architecture.DependentOriginationEtaV172

open KUOS.Architecture.DependentOriginationEtaV173
open KUOS.Architecture.DependentOriginationEtaV174
open KUOS.Architecture.DependentOriginationEtaV175
open KUOS.Architecture.DependentOriginationEtaV176
open KUOS.Architecture.DependentOriginationEtaV177
open KUOS.Architecture.DependentOriginationEtaV178
open KUOS.Architecture.DependentOriginationEtaV179
open KUOS.Architecture.DependentOriginationEtaV180

open KUOS.Architecture.DependentOriginationEtaV181
open KUOS.Architecture.DependentOriginationEtaV182
open KUOS.Architecture.DependentOriginationEtaV183

open KUOS.Architecture.DependentOriginationEtaV184
open KUOS.Architecture.DependentOriginationEtaV185
open KUOS.Architecture.DependentOriginationEtaV186
open KUOS.Architecture.DependentOriginationEtaV187
open KUOS.Architecture.DependentOriginationEtaV188
open KUOS.Architecture.DependentOriginationEtaV189

open KUOS.Architecture.DependentOriginationEtaV190
open KUOS.Architecture.DependentOriginationEtaV191

open KUOS.Architecture.DependentOriginationEtaV192

open KUOS.Architecture.DependentOriginationEtaV193
open KUOS.Architecture.DependentOriginationEtaV65 (emptyHomIff)

open KUOS.Architecture.DependentOriginationEtaPrimeMiddle
open KUOS.Architecture.DependentOriginationEtaV194 (detect194 kill194 site194 empty194)
open KUOS.Architecture.DependentOriginationEtaV190 (exact190)
open KUOS.Architecture.DependentOriginationEtaPrimeAnchor
open KUOS.Architecture.DependentOriginationEtaPrimeEnds
open KUOS.Architecture.DependentOriginationEtaPrimeSix
open KUOS.Architecture.DependentOriginationEtaPrimeTower
open KUOS.Architecture.DependentOriginationEtaPrimeLift
open KUOS.Architecture.DependentOriginationEtaPrimePrism
open KUOS.Architecture.DependentOriginationEtaPrimeTorsion
open KUOS.Architecture.DependentOriginationEtaPrimeBoundary
open KUOS.Architecture.DependentOriginationEtaV186
open KUOS.Architecture.DependentOriginationEtaPrimeWeight
open KUOS.Architecture.DependentOriginationEtaV149Cells
open KUOS.Architecture.DependentOriginationEtaV183 (frame183 chain183)
open KUOS.Architecture.DependentOriginationEtaV189 (squares189)
open KUOS.Architecture.DependentOriginationEtaPrimeOverlap
open KUOS.Architecture.DependentOriginationEtaPrimeIncidence
open KUOS.Architecture.DependentOriginationEtaPrimeRelay
open KUOS.Architecture.DependentOriginationEtaPrimeDescent
open KUOS.Architecture.DependentOriginationEtaPrimeNorm
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.C60PoleExchange
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum
open KUOS.Architecture.DependentOriginationEtaV22 (LocalAndEssential)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible)
open KUOS.Architecture.DependentOriginationEtaV118 (generators)
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions restriction inverseRestriction)
open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV143
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV146 (observe)
open KUOS.Architecture.DependentOriginationEtaV158
open KUOS.Architecture.DependentOriginationEtaV159
open KUOS.Architecture.DependentOriginationEtaV160
open KUOS.Architecture.DependentOriginationEtaV161
open KUOS.Architecture.DependentOriginationEtaV165
open KUOS.Architecture.DependentOriginationEtaV176
open KUOS.Architecture.DependentOriginationEtaV177
open KUOS.Architecture.DependentOriginationEtaV183 (face183)
open KUOS.Architecture.DependentOriginationEtaV180
open KUOS.Architecture.DependentOriginationEtaV186 (observeGroup186)
open KUOS.Architecture.DependentOriginationEtaV188
open KUOS.Architecture.DependentOriginationEtaV192
open KUOS.Architecture.DependentOriginationEtaV199
open KUOS.Architecture.DependentOriginationEtaV201
open KUOS.Architecture.DependentOriginationEtaV208
open KUOS.Architecture.DependentOriginationEtaV209
open KUOS.Architecture.DependentOriginationEtaV212
open KUOS.Architecture.DependentOriginationEtaV213
open KUOS.Architecture.DependentOriginationEtaV214
open KUOS.Architecture.DependentOriginationEtaV215
open KUOS.Architecture.DependentOriginationEtaV216
open KUOS.Architecture.DependentOriginationEtaV216Prime
open KUOS.Architecture.DependentOriginationEtaMandalaV1
open KUOS.Architecture.DependentOriginationEtaPrimeTransfer
open KUOS.Architecture.DependentOriginationEtaPrimeResidual
open KUOS.Architecture.DependentOriginationEtaPrimeLimit
open KUOS.Architecture.DependentOriginationEtaPrimeCompletion
open KUOS.Architecture.DependentOriginationEtaPrimeCone
open KUOS.Architecture.DependentOriginationEtaPrimeWindow
open KUOS.Architecture.DependentOriginationEtaPrimeSignal
open KUOS.Architecture.DependentOriginationEtaPrimeFocus

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u w

open KUOS.Architecture.DependentOriginationEtaV115 (compareCover glue)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV14
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 64000000

open KUOS.Architecture.DependentOriginationEtaV196 (retract196 point196)
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV195


open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)


open KUOS.Architecture.DependentOriginationEtaV196 (rigid196)
section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

def reachablePC (x : L) : Prop :=
  ∃ z, chartFT T z ∧ Relation.ReflTransGen (edgeLG T) z x
#print axioms reachablePC

def legsPC (x : L) : Presieve x := fun {y} _ => reachablePC T y
#print axioms legsPC


theorem sievePC (x : L) : coverLG T x ↔ Sieve.generate (legsPC T x) ∈ T x := by
  constructor
  · rintro ⟨I,D,g,cov,h⟩
    apply T.superset_covering _ cov
    rw [Sieve.generate_le_iff]
    rintro y a ⟨i⟩
    exact Sieve.le_generate _ _ _ (h i)
  intro h
  let I := Σ y : L, {g : y ⟶ x // legsPC T x g}
  refine ⟨I,fun i => i.1,fun i => i.2.val,?_,fun i => i.2.property⟩
  apply T.superset_covering _ h
  rw [Sieve.generate_le_iff]
  intro y g hg
  exact Sieve.le_generate _ _ _ (Presieve.ofArrows.mk (show I from ⟨y,g,hg⟩))
#print axioms sievePC


theorem leafPC (x : L) (h : reachablePC T x) : coverLG T x := by
  apply (sievePC T x).mpr
  have eq : Sieve.generate (legsPC T x) = ⊤ := by
    apply Sieve.id_mem_iff_eq_top.mp
    apply Sieve.le_generate
    exact h
  rw [eq]
  exact T.top_mem _
#print axioms leafPC

theorem residualPC : persistsFT T {x | ¬ coverLG T x} := by
  intro x hx
  constructor
  · exact fun h => hx (leafPC T x ⟨x,h,.refl⟩)
  intro S cov
  by_contra no
  apply hx
  apply (sievePC T x).mpr
  refine @T.transitive' x S cov (Sieve.generate (legsPC T x)) ?_
  intro y g hg
  by_contra miss
  apply no
  refine ⟨y,g,hg,?_⟩
  intro z b c eq ok
  apply miss
  rw [← eq]
  apply T.superset_covering _ (T.pullback_stable b ((sievePC T z).mp ok))
  intro w a ha
  have le : Sieve.generate (legsPC T z) ≤ (Sieve.generate (legsPC T x)).pullback c := by
    rw [Sieve.generate_le_iff]
    intro t d hd
    change Sieve.generate (legsPC T x) (d ≫ c)
    exact Sieve.le_generate _ _ _ hd
  change Sieve.generate (legsPC T x) (a ≫ b ≫ c)
  rw [← Category.assoc]
  exact le (a ≫ b) ha
#print axioms residualPC

def pathsPC (x : L) : Prop :=
  ∀ a : ℕ → L, a 0 = x → (∀ n, properOG L (a (n+1)) (a n)) →
    ∃ n, reachablePC T (a n)
#print axioms pathsPC

theorem buildPC (x : L) (h : pathsPC T x) : coverLG T x := by
  by_contra miss
  obtain ⟨a,e,k⟩ := infiniteFT T (residualPC T) x miss
  obtain ⟨n,r⟩ := h a e (fun i => (k i).2)
  exact (k n).1 (leafPC T _ r)
#print axioms buildPC

variable {T} {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}

theorem rankPC (d : Change J T Cat.{u,u})
    (h : ∀ x, pathsPC T (d.val.obj x).as.unop.unop) : rankRK d :=
  rankLG d (fun x => buildPC T _ (h x))
#print axioms rankPC

end Sites

section Split
variable {A B : Cat.{u,u}} (F : A ⟶ B) (a b : A) (g : b ⟶ a)

def sectionPC : Prop :=
  ∃ s : F.toFunctor.obj a ⟶ F.toFunctor.obj b, s ≫ F.toFunctor.map g = 𝟙 _ ∧
    ∀ u : CategoryTheory.Aut (F.toFunctor.obj b),
      (F.toFunctor.map g ≫ s) ≫ u.hom = u.hom ≫ (F.toFunctor.map g ≫ s)
#print axioms sectionPC

theorem splitPC (h : sectionPC F a b g) :
    jointlyLG F a (fun _ : PUnit.{u+1} => b) (fun _ => g) ∧
    extendLG F a (fun _ : PUnit.{u+1} => b) (fun _ => g) := by
  obtain ⟨s,e,c⟩ := h
  constructor
  · intro t w k
    have eq := congrArg (fun v => s ≫ v) (k PUnit.unit)
    change s ≫ F.toFunctor.map g ≫ t = s ≫ F.toFunctor.map g ≫ w at eq
    simpa only [← Category.assoc,e,Category.id_comp] using eq
  intro v
  refine ⟨s ≫ (v PUnit.unit).hom ≫ F.toFunctor.map g,?_⟩
  rintro ⟨⟩
  rw [← Category.assoc,← Category.assoc,c,Category.assoc,Category.assoc,e,Category.comp_id]
#print axioms splitPC

def localPC (F : A ⟶ B) (a : A) : Prop :=
  ∃ (b : A) (g : b ⟶ a), sectionPC F a b g ∧
    ∀ z : CategoryTheory.Aut (F.toFunctor.obj b), centralCT z →
      ∃ p q : CategoryTheory.Aut (F.toFunctor.obj b), z = p*q/(q*p)
#print axioms localPC

theorem inputPC (h : localPC F a) : localLG F a := by
  obtain ⟨y,k,H,C⟩ := h
  obtain ⟨joint,ext⟩ := splitPC F a y k H
  exact ⟨PUnit.{u+1},fun _ => y,fun _ => k,joint,ext,fun _ => C⟩
#print axioms inputPC

end Split

section Cube
variable {H : Type u} [Group H] (α : charsR H 11) (R : H →* H)

def deltaPC : charsR H 11 :=
  ⟨fun a => α.val a - α.val (R a),by
    intro a b
    change α.val (a*b) - α.val (R (a*b)) = _
    rw [map_mul,α.property,α.property,add_sub_add_comm]⟩
#print axioms deltaPC

theorem pairPC (cube : ∀ a, R (R (R a)) = a)
    (bad : ¬ ∀ a, α.val a = 0 → α.val (R a) = 0) :
    Function.Surjective (fun a => (α.val a - α.val (R a),α.val (R a) - α.val (R (R a)))) := by
  apply gridLG (deltaPC α R) R
  intro stable
  obtain ⟨r,h⟩ := scaleSV _ _ stable
  apply bad
  intro a zero
  have c := h (R (R a))
  rw [cube] at c
  have e := cycleTD _ _ _ r (h a).symm (h (R a)).symm c.symm
  change α.val a - α.val (R a) = α.val (R a) - α.val (R (R a)) ∧
    α.val (R a) - α.val (R (R a)) = α.val (R (R a)) - α.val (R (R (R a))) at e
  rw [cube,zero] at e
  have small : ∀ x y : ZMod 11, 0 - x = x - y ∧ x - y = y - 0 → x = 0 := by decide +kernel
  exact small _ _ e
#print axioms pairPC

theorem zeroPlanePC (cube : ∀ a, R (R (R a)) = a)
    (bad : ¬ ∀ a, α.val a = 0 → α.val (R a) = 0) (x y : ZMod 11) :
    ∃ a, α.val a = x ∧ α.val (R a) = y ∧ α.val (R (R a)) = -(x+y) := by
  obtain ⟨t,e⟩ := pairPC α R cube bad (x,y)
  have u : α.val t - α.val (R t) = x := congrArg Prod.fst e
  have v : α.val (R t) - α.val (R (R t)) = y := congrArg Prod.snd e
  refine ⟨t / R t,?_,?_,?_⟩
  · rw [diffSV,u]
  · rw [map_div,diffSV,v]
  rw [map_div,map_div,cube,diffSV,← u,← v,sub_add_sub_cancel,neg_sub]
#print axioms zeroPlanePC

theorem diagonalPC (cube : ∀ a, R (R (R a)) = a) (b : H)
    (nz : α.val b + α.val (R b) + α.val (R (R b)) ≠ 0) (d : ZMod 11) :
    ∃ a, α.val a = d ∧ α.val (R a) = d ∧ α.val (R (R a)) = d := by
  have solve : ∀ x y : ZMod 11, x ≠ 0 → ∃ s : ZMod 11, s*x = y := by decide +kernel
  obtain ⟨k,h⟩ := solve _ d nz
  refine ⟨(b*R b*R (R b))^k.val,?_,?_,?_⟩
  · rw [powerSV,ZMod.natCast_zmod_val,α.property,α.property,h]
  · simp only [map_pow,map_mul,cube,powerSV,ZMod.natCast_zmod_val,α.property]
    rw [add_comm _ (α.val b),← add_assoc,h]
  simp only [map_pow,map_mul,cube,powerSV,ZMod.natCast_zmod_val,α.property]
  rw [add_assoc,add_comm (α.val (R (R b))),h]
#print axioms diagonalPC

theorem cubePC (cube : ∀ a, R (R (R a)) = a)
    (bad : ¬ ∀ a, α.val a = 0 → α.val (R a) = 0) (b : H)
    (nz : α.val b + α.val (R b) + α.val (R (R b)) ≠ 0) :
    Function.Surjective (fun a => (α.val a,α.val (R a),α.val (R (R a)))) := by
  rintro ⟨x,y,z⟩
  have solve : ∀ v : ZMod 11, ∃ d : ZMod 11, d+d+d = v := by decide +kernel
  obtain ⟨d,h⟩ := solve (x+y+z)
  obtain ⟨a,p,q,r⟩ := zeroPlanePC α R cube bad (x-d) (y-d)
  obtain ⟨w,i,j,k⟩ := diagonalPC α R cube b nz d
  refine ⟨a*w,?_⟩
  simp only [map_mul,α.property,p,q,r,i,j,k,sub_add_cancel]
  have last : -((x-d)+(y-d))+d = z := by
    rw [← add_sub_add_comm,neg_sub,sub_add_eq_add_sub,h,add_sub_cancel_left]
  rw [last]
#print axioms cubePC

end Cube

section Rotation
variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

def totalPC : charsR (G × G × G) 11 :=
  ⟨fun a => χ.val a.1 + χ.val a.2.1 + χ.val a.2.2,by
    intro a b
    change χ.val (a.1*b.1) + χ.val (a.2.1*b.2.1) + χ.val (a.2.2*b.2.2) = _
    rw [χ.property,χ.property,χ.property,
      add_add_add_comm (χ.val a.1) (χ.val b.1) (χ.val a.2.1) (χ.val b.2.1),
      add_add_add_comm (χ.val a.1 + χ.val a.2.1) (χ.val b.1 + χ.val b.2.1)
        (χ.val a.2.2) (χ.val b.2.2)]⟩
#print axioms totalPC

theorem flatPC (h : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0) (t : hullRC v) :
    χ.val t.val.1 + χ.val t.val.2.1 + χ.val t.val.2.2 = 0 := by
  let α := totalPC χ
  let S : Subgroup (G × G × G) := {
    carrier := {a | α.val a = 0}
    one_mem' := zeroSV α
    mul_mem' := by
      intro a b ha hb
      change α.val a = 0 at ha
      change α.val b = 0 at hb
      change α.val (a*b) = 0
      rw [α.property,ha,hb,add_zero]
    inv_mem' := by
      intro a ha
      change α.val a = 0 at ha
      have e := α.property a a⁻¹
      rw [mul_inv_cancel,zeroSV,ha,zero_add] at e
      exact e.symm }
  have le : hullRC v ≤ S := by
    unfold hullRC
    apply (Subgroup.closure_le _).mpr
    intro a ha
    simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at ha
    rcases ha with e|e|e
    · rw [e]; exact h
    · rw [e]
      change χ.val v.2.1 + χ.val v.2.2 + χ.val v.1 = 0
      rw [add_comm _ (χ.val v.1),← add_assoc,h]
    rw [e]
    change χ.val v.2.2 + χ.val v.1 + χ.val v.2.1 = 0
    rw [add_assoc,add_comm (χ.val v.2.2),h]
  exact le t.property
#print axioms flatPC

def hiddenPC : Prop :=
  ∃ a : hullRC v, viewBG v a = 1 ∧
    (χ.val a.val.2.1 ≠ 0 ∨ χ.val a.val.2.2 ≠ 0)
#print axioms hiddenPC

theorem exactPlanePC
    (full : ∀ x y : ZMod 11, ∃ a, readingsRC χ v a = (x,y,-(x+y)))
    (h : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0) :
    Set.range (readingsRC χ v) = {p | p.1 + p.2.1 + p.2.2 = 0} := by
  ext p
  constructor
  · rintro ⟨a,rfl⟩
    exact flatPC χ v h a
  rcases p with ⟨x,y,z⟩
  intro k
  change x+y+z = 0 at k
  have eq : z = -(x+y) := eq_neg_of_add_eq_zero_left ((add_comm z (x+y)).trans k)
  rw [eq]
  exact full x y
#print axioms exactPlanePC

theorem blindPC (h : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0) :
    hiddenPC χ v ↔ blindLG χ v := by
  constructor
  · rintro ⟨a,p,e⟩
    refine ⟨a,p,?_⟩
    intro q
    change χ.val a.val.2.1 = 0 at q
    change a.val.1 = 1 at p
    have m := flatPC χ v h a
    rw [p,zeroSV,q,zero_add,zero_add] at m
    exact e.elim (fun k => k q) (fun k => k m)
  rintro ⟨a,p,e⟩
  exact ⟨a,p,Or.inl e⟩
#print axioms blindPC

theorem failurePC (h : hiddenPC χ v) : ¬ Function.Injective (viewBG v) := by
  rintro inj
  obtain ⟨a,e,k⟩ := h
  have t : a = 1 := inj (e.trans (map_one _).symm)
  subst a
  exact k.elim (fun m => m (zeroSV χ)) (fun m => m (zeroSV χ))
#print axioms failurePC

theorem rangePC (all : Function.Surjective (readingsRC χ v)) (h : ¬ hiddenPC χ v) :
    ∃ f : (ZMod 11 × ZMod 11 × ZMod 11) → (viewBG v).range, Function.Injective f := by
  classical
  choose s e using all
  refine ⟨fun x => projectedBG v (s x),?_⟩
  intro x y eq
  have p : viewBG v (s x) = viewBG v (s y) := congrArg Subtype.val eq
  have k : χ.val (s x / s y).val.2.1 = 0 ∧ χ.val (s x / s y).val.2.2 = 0 := by
    by_contra bad
    apply h
    refine ⟨s x / s y,by rw [map_div,div_eq_one]; exact p,?_⟩
    exact not_and_or.mp bad
  change χ.val ((s x).val.2.1 / (s y).val.2.1) = 0 ∧
    χ.val ((s x).val.2.2 / (s y).val.2.2) = 0 at k
  rw [diffSV,diffSV,sub_eq_zero,sub_eq_zero] at k
  exact (e x).symm.trans ((show readingsRC χ v (s x) = readingsRC χ v (s y) from
    Prod.ext (congrArg χ.val p) (Prod.ext k.1 k.2)).trans (e y))
#print axioms rangePC

theorem boundPC (all : Function.Surjective (readingsRC χ v)) (h : ¬ hiddenPC χ v)
    [Finite (viewBG v).range] : 1331 ≤ Nat.card (viewBG v).range := by
  obtain ⟨f,inj⟩ := rangePC χ v all h
  have big := Nat.card_le_card_of_injective _ inj
  rw [Nat.card_prod,Nat.card_prod,Nat.card_eq_fintype_card,ZMod.card] at big
  exact big
#print axioms boundPC

end Rotation

def countPC (flat : Bool) (t013 t023 : ℕ) : ℕ :=
  let t012 : ℕ := 1
  let t123 := (t023 + t012 + 11 - t013) % 11
  if ((570 >>> t123) &&& 1) = 0 then 0 else
  sumEnds (fun t014 =>
    sumEnds (fun t024 =>
      let t124 := (t024 + t012 + 11 - t014) % 11
      if ((570 >>> t124) &&& 1) = 0 then 0 else
      sumEnds (fun t034 =>
        let t134 := (t034 + t013 + 11 - t014) % 11
        if ((570 >>> t134) &&& 1) = 0 then 0 else
        let t234 := (t034 + t023 + 11 - t024) % 11
        if ((570 >>> t234) &&& 1) = 0 then 0 else
        sumEnds (fun t015 =>
          sumEnds (fun t025 =>
            let t125 := (t025 + t012 + 11 - t015) % 11
            if ((570 >>> t125) &&& 1) = 0 then 0 else
            sumEnds (fun t035 =>
              let t135 := (t035 + t013 + 11 - t015) % 11
              if ((570 >>> t135) &&& 1) = 0 then 0 else
              let t235 := (t035 + t023 + 11 - t025) % 11
              if ((570 >>> t235) &&& 1) = 0 then 0 else
              sumEnds (fun t045 =>
                let t145 := (t045 + t014 + 11 - t015) % 11
                if ((570 >>> t145) &&& 1) = 0 then 0 else
                let t245 := (t045 + t024 + 11 - t025) % 11
                if ((570 >>> t245) &&& 1) = 0 then 0 else
                let t345 := (t045 + t034 + 11 - t035) % 11
                if ((570 >>> t345) &&& 1) = 0 then 0 else
                let m012 := (1 : ℕ) <<< t012
                let m013 := (1 : ℕ) <<< t013
                let m023 := (1 : ℕ) <<< t023
                let m123 := (1 : ℕ) <<< t123
                let m014 := (1 : ℕ) <<< t014
                let m024 := (1 : ℕ) <<< t024
                let m124 := (1 : ℕ) <<< t124
                let m034 := (1 : ℕ) <<< t034
                let m134 := (1 : ℕ) <<< t134
                let m234 := (1 : ℕ) <<< t234
                let m015 := (1 : ℕ) <<< t015
                let m025 := (1 : ℕ) <<< t025
                let m125 := (1 : ℕ) <<< t125
                let m035 := (1 : ℕ) <<< t035
                let m135 := (1 : ℕ) <<< t135
                let m235 := (1 : ℕ) <<< t235
                let m045 := (1 : ℕ) <<< t045
                let m145 := (1 : ℕ) <<< t145
                let m245 := (1 : ℕ) <<< t245
                let m345 := (1 : ℕ) <<< t345
                if (m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235 ||| m045 ||| m145 ||| m245 ||| m345) ≠ 570 then 0 else
                if (m123 ||| m124 ||| m134 ||| m234 ||| m125 ||| m135 ||| m235 ||| m145 ||| m245 ||| m345) = 570 then 0 else
                if (m023 ||| m024 ||| m034 ||| m234 ||| m025 ||| m035 ||| m235 ||| m045 ||| m245 ||| m345) = 570 then 0 else
                if (m013 ||| m014 ||| m034 ||| m134 ||| m015 ||| m035 ||| m135 ||| m045 ||| m145 ||| m345) = 570 then 0 else
                if (m012 ||| m014 ||| m024 ||| m124 ||| m015 ||| m025 ||| m125 ||| m045 ||| m145 ||| m245) = 570 then 0 else
                if (m012 ||| m013 ||| m023 ||| m123 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235) = 570 then 0 else
                if (m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234) = 570 then 0 else
                if decide ((t012 + t234 + t045) % 11 = (t123 + t345 + t015) % 11) = flat then 1 else 0)))))))
#print axioms countPC

theorem censusPC :
    sumEnds (fun a => sumEnds (countPC true a)) = 36 ∧
    sumEnds (fun a => sumEnds (countPC false a)) = 288 := by
  constructor <;> decide +kernel
#print axioms censusPC

section Actual



variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true




theorem rulePC (sites : ∀ s, i ≤ s → s+4 ≤ j →
    ∀ x, pathsPC (J (s+4)) ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  exact rankPC _ (sites s lo hi)
#print axioms rulePC


local notation "Br" => DependentOriginationEtaV158.Bracket

theorem distributedPC (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (t013 t023 t014 t024 t034 t015 t025 t035 t045 : ℕ) :
    let V := differencesRC hc f x a b c d u v w
    let t012 : ℕ := 1
    let t123 := (t023 + t012 + 11 - t013) % 11
    let t124 := (t024 + t012 + 11 - t014) % 11
    let t134 := (t034 + t013 + 11 - t014) % 11
    let t234 := (t034 + t023 + 11 - t024) % 11
    let t125 := (t025 + t012 + 11 - t015) % 11
    let t135 := (t035 + t013 + 11 - t015) % 11
    let t235 := (t035 + t023 + 11 - t025) % 11
    let t145 := (t045 + t014 + 11 - t015) % 11
    let t245 := (t045 + t024 + 11 - t025) % 11
    let t345 := (t045 + t034 + 11 - t035) % 11
    let m012 := (1 : ℕ) <<< t012
    let m013 := (1 : ℕ) <<< t013
    let m023 := (1 : ℕ) <<< t023
    let m123 := (1 : ℕ) <<< t123
    let m014 := (1 : ℕ) <<< t014
    let m024 := (1 : ℕ) <<< t024
    let m124 := (1 : ℕ) <<< t124
    let m034 := (1 : ℕ) <<< t034
    let m134 := (1 : ℕ) <<< t134
    let m234 := (1 : ℕ) <<< t234
    let m015 := (1 : ℕ) <<< t015
    let m025 := (1 : ℕ) <<< t025
    let m125 := (1 : ℕ) <<< t125
    let m035 := (1 : ℕ) <<< t035
    let m135 := (1 : ℕ) <<< t135
    let m235 := (1 : ℕ) <<< t235
    let m045 := (1 : ℕ) <<< t045
    let m145 := (1 : ℕ) <<< t145
    let m245 := (1 : ℕ) <<< t245
    let m345 := (1 : ℕ) <<< t345
    digitCU t013 ∧
    digitCU t023 ∧
    digitCU t014 ∧
    digitCU t024 ∧
    digitCU t034 ∧
    digitCU t015 ∧
    digitCU t025 ∧
    digitCU t035 ∧
    digitCU t045 ∧
    ¬ (((570 >>> t123) &&& 1) = 0) ∧
    ¬ (((570 >>> t124) &&& 1) = 0) ∧
    ¬ (((570 >>> t134) &&& 1) = 0) ∧
    ¬ (((570 >>> t234) &&& 1) = 0) ∧
    ¬ (((570 >>> t125) &&& 1) = 0) ∧
    ¬ (((570 >>> t135) &&& 1) = 0) ∧
    ¬ (((570 >>> t235) &&& 1) = 0) ∧
    ¬ (((570 >>> t145) &&& 1) = 0) ∧
    ¬ (((570 >>> t245) &&& 1) = 0) ∧
    ¬ (((570 >>> t345) &&& 1) = 0) ∧
    ¬ ((m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235 ||| m045 ||| m145 ||| m245 ||| m345) ≠ 570) ∧
    ¬ ((m123 ||| m124 ||| m134 ||| m234 ||| m125 ||| m135 ||| m235 ||| m145 ||| m245 ||| m345) = 570) ∧
    ¬ ((m023 ||| m024 ||| m034 ||| m234 ||| m025 ||| m035 ||| m235 ||| m045 ||| m245 ||| m345) = 570) ∧
    ¬ ((m013 ||| m014 ||| m034 ||| m134 ||| m015 ||| m035 ||| m135 ||| m045 ||| m145 ||| m345) = 570) ∧
    ¬ ((m012 ||| m014 ||| m024 ||| m124 ||| m015 ||| m025 ||| m125 ||| m045 ||| m145 ||| m245) = 570) ∧
    ¬ ((m012 ||| m013 ||| m023 ||| m123 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235) = 570) ∧
    ¬ ((m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234) = 570) →
    χ.val V.1 = (t012 : ZMod 11) - t123 →
    χ.val V.2.1 = (t234 : ZMod 11) - t345 →
    χ.val V.2.2 = (t045 : ZMod 11) - t015 →
    (∀ x y : ZMod 11, ∃ a, readingsRC χ V a = (x,y,-(x+y))) ∧
    (χ.val V.1 + χ.val V.2.1 + χ.val V.2.2 ≠ 0 → Function.Surjective (readingsRC χ V)) := by
  intro V t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345 guards ha hb hd
  let r := shiftRC V
  let z := startRC V
  have bad : ¬ ∀ a, (firstRC χ V).val a = 0 → (firstRC χ V).val (r a) = 0 := by
    intro stable
    exact excludeOG (firstRC χ V) r stable z (r z) (r (r z))
      rfl rfl (Subtype.ext (threeRC V)) t013 t023 t014 t024 t034 t015 t025 t035 t045
      guards ha hb hd
  constructor
  · intro x y
    obtain ⟨a,h,k,l⟩ := zeroPlanePC _ _ (cubeBG V) bad x y
    exact ⟨a,Prod.ext h (Prod.ext k l)⟩
  exact fun nz => cubePC _ _ (cubeBG V) bad z nz
#print axioms distributedPC

def inputsPC (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, let G := CategoryTheory.Aut (F.toFunctor.obj (s i))
         separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
          (separateRC G KUOS.Architecture.C60PolarDoubleCover.Cover ∧
            localPC F (s i))
#print axioms inputsPC

theorem actionRulePC (run : ∀ x : Obs, inputsPC hc f x) : rulePB hc f i j := by
  apply actionRuleLG hc f
  intro x
  obtain ⟨I,s,h,k⟩ := run x
  refine ⟨I,s,h,?_⟩
  intro a
  rcases k a with t|⟨t,r⟩
  · exact Or.inl t
  exact Or.inr ⟨t,inputPC _ _ r⟩
#print axioms actionRulePC

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeCube
