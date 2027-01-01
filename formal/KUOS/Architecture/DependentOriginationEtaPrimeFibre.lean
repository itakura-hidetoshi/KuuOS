import KUOS.Architecture.DependentOriginationEtaPrimeCube

/-! Kernel readings, descent along split epimorphisms and intermediate charts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeFibre
open KUOS.Architecture.DependentOriginationEtaPrimeCube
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

def blockedPF (y x : L) : Prop :=
  ∃ g : y ⟶ x, (¬ ∃ b : x ⟶ y, b ≫ g = 𝟙 x) ∧
    ∀ (z : L) (b : y ⟶ z) (c : z ⟶ x), b ≫ c = g → ¬ reachablePC T z
#print axioms blockedPF

theorem stepPF (x : L) (h : ¬ coverLG T x) :
    ∃ y, ¬ coverLG T y ∧ blockedPF T y x := by
  have bad := residualPC T x h
  have miss : ¬ pointDS T x := fun p => bad.1 (pointFT T _ p)
  unfold pointDS at miss
  push Not at miss
  obtain ⟨S,cov,ne⟩ := miss
  obtain ⟨y,g,hg,hy⟩ := bad.2 S cov
  refine ⟨y,hy y (𝟙 y) g (Category.id_comp g),g,?_,?_⟩
  · rintro ⟨b,e⟩
    apply ne
    apply Sieve.id_mem_iff_eq_top.mp
    rw [← e]
    exact S.downward_closed hg b
  intro z b c e r
  exact hy z b c e (leafPC T z r)
#print axioms stepPF

theorem buildPF (x : L) (a : Acc (blockedPF T) x) : coverLG T x := by
  induction a with
  | intro x _ ih =>
    by_contra no
    obtain ⟨y,bad,step⟩ := stepPF T x no
    exact bad (ih y step)
#print axioms buildPF

theorem pathPF (x : L) (h : pathsPC T x) : Acc (blockedPF T) x := by
  classical
  by_contra no
  let U := {z : L // ¬ Acc (blockedPF T) z}
  have step (z : U) : ∃ w : U, blockedPF T w.val z.val := by
    by_contra k
    apply z.property
    constructor
    intro w r
    by_contra t
    exact k ⟨⟨w,t⟩,r⟩
  let a : ℕ → U := Nat.rec ⟨x,no⟩ (fun _ z => Classical.choose (step z))
  have link (n : ℕ) : blockedPF T (a (n+1)).val (a n).val := Classical.choose_spec (step (a n))
  obtain ⟨n,r⟩ := h (fun n => (a n).val) rfl (fun n => by
    obtain ⟨g,k,_⟩ := link n
    exact ⟨g,k⟩)
  obtain ⟨g,_,k⟩ := link n
  exact k _ g (𝟙 _) (Category.comp_id _) r
#print axioms pathPF

variable {T} {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}

theorem rankPF (d : Change J T Cat.{u,u})
    (h : ∀ x, Acc (blockedPF T) (d.val.obj x).as.unop.unop) : rankRK d :=
  rankLG d (fun x => buildPF T _ (h x))
#print axioms rankPF

end Sites

section Splits
variable {A B : Cat.{u,u}} (F : A ⟶ B) (a b : A) (g : b ⟶ a)

def preservePF : Prop :=
  ∀ (X : B) (p q : X ⟶ F.toFunctor.obj b), p ≫ F.toFunctor.map g = q ≫ F.toFunctor.map g →
    ∀ u : CategoryTheory.Aut (F.toFunctor.obj b),
      p ≫ u.hom ≫ F.toFunctor.map g = q ≫ u.hom ≫ F.toFunctor.map g
#print axioms preservePF

theorem descendPF (s : F.toFunctor.obj a ⟶ F.toFunctor.obj b)
    (e : s ≫ F.toFunctor.map g = 𝟙 _) :
    extendLG F a (fun _ : PUnit.{u+1} => b) (fun _ => g) ↔ preservePF F a b g := by
  constructor
  · intro h X p q r u
    obtain ⟨t,k⟩ := h (fun _ => u)
    have m : F.toFunctor.map g ≫ t = u.hom ≫ F.toFunctor.map g := k PUnit.unit
    rw [← m,← Category.assoc,r,Category.assoc]
  intro h v
  refine ⟨s ≫ (v PUnit.unit).hom ≫ F.toFunctor.map g,?_⟩
  rintro ⟨⟩
  have m := h _ (F.toFunctor.map g ≫ s) (𝟙 _) (by rw [Category.assoc,e,Category.comp_id,Category.id_comp]) (v PUnit.unit)
  rw [Category.id_comp,Category.assoc] at m
  exact m
#print axioms descendPF

theorem factorPF (s : F.toFunctor.obj a ⟶ F.toFunctor.obj b)
    (e : s ≫ F.toFunctor.map g = 𝟙 _) :
    preservePF F a b g ↔ ∀ u : CategoryTheory.Aut (F.toFunctor.obj b),
      (F.toFunctor.map g ≫ s) ≫ u.hom ≫ F.toFunctor.map g = u.hom ≫ F.toFunctor.map g := by
  constructor
  · intro h u
    have m := h _ (F.toFunctor.map g ≫ s) (𝟙 _) (by rw [Category.assoc,e,Category.comp_id,Category.id_comp]) u
    rwa [Category.id_comp] at m
  intro h
  apply (descendPF F a b g s e).mp
  intro v
  refine ⟨s ≫ (v PUnit.unit).hom ≫ F.toFunctor.map g,?_⟩
  rintro ⟨⟩
  exact (Category.assoc _ _ _).symm.trans (h _)
#print axioms factorPF

theorem priorPF (h : sectionPC F a b g) : preservePF F a b g := by
  obtain ⟨s,e,k⟩ := h
  exact (descendPF F a b g s e).mp (splitPC F a b g ⟨s,e,k⟩).2
#print axioms priorPF

def localPF (F : A ⟶ B) (a : A) : Prop :=
  ∃ (b : A) (g : b ⟶ a) (s : F.toFunctor.obj a ⟶ F.toFunctor.obj b),
    s ≫ F.toFunctor.map g = 𝟙 _ ∧ preservePF F a b g ∧
    ∀ z : CategoryTheory.Aut (F.toFunctor.obj b), centralCT z →
      ∃ p q : CategoryTheory.Aut (F.toFunctor.obj b), z = p*q/(q*p)
#print axioms localPF

theorem inputPF (h : localPF F a) : localLG F a := by
  obtain ⟨c,f,s,e,k,split⟩ := h
  refine ⟨PUnit.{u+1},fun _ => c,fun _ => f,?_,(descendPF F a c f s e).mpr k,fun _ => split⟩
  intro t w u
  have v := congrArg (fun z => s ≫ z) (u PUnit.unit)
  change s ≫ F.toFunctor.map f ≫ t = s ≫ F.toFunctor.map f ≫ w at v
  simpa only [← Category.assoc,e,Category.id_comp] using v
#print axioms inputPF

end Splits

section Kernel
variable {H B : Type*} [Group H] [Group B] (α : charsR H 11) (q : H →* B)

def returnsPF : Prop :=
  ∀ t, α.val t = 0 → ∃ i j : ZMod 11, i ≠ j ∧ q (t^i.val) = q (t^j.val)
#print axioms returnsPF

theorem smallPF [Finite B] (small : Nat.card B < 121)
    (reads : ∀ a b, q a = q b → α.val a = α.val b)
    (s : H) (one : α.val s = 1) : returnsPF α q := by
  intro t zero
  by_contra no
  let w := fun p : ZMod 11 × ZMod 11 => s^p.1.val * t^p.2.val
  have inj : Function.Injective (fun p => q (w p)) := by
    rintro ⟨i,j⟩ ⟨k,l⟩ h
    have e := reads _ _ h
    simp only [w,α.property,powerSV,ZMod.natCast_zmod_val,one,zero,mul_one,mul_zero,add_zero] at e
    change i = k at e
    subst k
    change q (s^i.val * t^j.val) = q (s^i.val * t^l.val) at h
    rw [map_mul,map_mul] at h
    have eq : j = l := by
      by_contra ne
      exact no ⟨j,l,ne,mul_left_cancel h⟩
    rw [eq]
  have big := Nat.card_le_card_of_injective _ inj
  rw [Nat.card_prod,Nat.card_eq_fintype_card,ZMod.card] at big
  exact (not_le_of_gt small) big
#print axioms smallPF

theorem preserveReadPF (t : H) (i j k : ZMod 11) (h : k*(i-j) = 1) :
    α.val ((t^i.val / t^j.val)^k.val) = α.val t := by
  rw [powerSV,diffSV,powerSV,powerSV,ZMod.natCast_zmod_val,ZMod.natCast_zmod_val,
    ZMod.natCast_zmod_val,← sub_mul,← mul_assoc,h,one_mul]
#print axioms preserveReadPF

theorem realizePF (r : returnsPF α q) (t : H) (zero : α.val t = 0) :
    ∃ w : H, q w = 1 ∧ ∀ β : charsR H 11, β.val w = β.val t := by
  obtain ⟨i,j,ne,e⟩ := r t zero
  have solve : ∀ a : ZMod 11, a ≠ 0 → ∃ b : ZMod 11, b*a = 1 := by decide +kernel
  obtain ⟨k,h⟩ := solve (i-j) (sub_ne_zero.mpr ne)
  refine ⟨(t^i.val / t^j.val)^k.val,?_,fun β => preserveReadPF β t i j k h⟩
  rw [map_pow,map_div,div_eq_one.mpr e,one_pow]
#print axioms realizePF

end Kernel

section Readings
variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

def returnsOnPF : Prop := returnsPF (firstRC χ v) (projectedBG v)
#print axioms returnsOnPF

theorem smallImagePF [Finite (viewBG v).range]
    (small : Nat.card (viewBG v).range < 121)
    (plane : ∀ x y : ZMod 11, ∃ a, readingsRC χ v a = (x,y,-(x+y))) : returnsOnPF χ v := by
  obtain ⟨s,e⟩ := plane 1 0
  refine smallPF _ _ small ?_ s (congrArg Prod.fst e)
  intro a b h
  exact congrArg χ.val (show viewBG v a = viewBG v b from congrArg Subtype.val h)
#print axioms smallImagePF

theorem fibrePF (r : returnsOnPF χ v) (y z : ZMod 11) :
    (∃ t, readingsRC χ v t = (0,y,z)) ↔
      ∃ w, viewBG v w = 1 ∧ readingsRC χ v w = (0,y,z) := by
  constructor
  · rintro ⟨t,e⟩
    obtain ⟨w,h,k⟩ := realizePF _ _ r t (congrArg Prod.fst e)
    let β : charsR (hullRC v) 11 := ⟨fun a => χ.val a.val.2.1,fun a b => χ.property _ _⟩
    let γ : charsR (hullRC v) 11 := ⟨fun a => χ.val a.val.2.2,fun a b => χ.property _ _⟩
    refine ⟨w,congrArg Subtype.val h,?_⟩
    exact (show readingsRC χ v w = readingsRC χ v t from
      Prod.ext (k (firstRC χ v)) (Prod.ext (k β) (k γ))).trans e
  rintro ⟨w,_,e⟩
  exact ⟨w,e⟩
#print axioms fibrePF

theorem testPF (r : returnsOnPF χ v)
    (plane : ∀ x y : ZMod 11, ∃ a, readingsRC χ v a = (x,y,-(x+y))) :
    blindLG χ v ∧ ¬ Function.Injective (viewBG v) := by
  obtain ⟨w,e,k⟩ := (fibrePF χ v r 1 (-(0+1))).mp (plane 0 1)
  have h : χ.val w.val.2.1 = 1 := congrArg (fun t => t.2.1) k
  have ne : χ.val w.val.2.1 ≠ 0 := h.symm ▸ (by decide : (1 : ZMod 11) ≠ 0)
  exact ⟨⟨w,e,ne⟩,failurePC χ v ⟨w,e,Or.inl ne⟩⟩
#print axioms testPF

theorem cubeFibrePF (r : returnsOnPF χ v) (all : Function.Surjective (readingsRC χ v)) :
    ∀ y z : ZMod 11, ∃ w, viewBG v w = 1 ∧ readingsRC χ v w = (0,y,z) :=
  fun y z => (fibrePF χ v r y z).mp (all _)
#print axioms cubeFibrePF

theorem planeFibrePF (r : returnsOnPF χ v)
    (plane : ∀ x y : ZMod 11, ∃ a, readingsRC χ v a = (x,y,-(x+y)))
    (h : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0) (y z : ZMod 11) :
    (∃ w, viewBG v w = 1 ∧ readingsRC χ v w = (0,y,z)) ↔ y+z = 0 := by
  rw [← fibrePF χ v r]
  change (0,y,z) ∈ Set.range (readingsRC χ v) ↔ _
  rw [exactPlanePC χ v plane h]
  change 0+y+z = 0 ↔ _
  rw [zero_add]
#print axioms planeFibrePF

end Readings

section Actual



variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true




theorem rulePF (sites : ∀ s, i ≤ s → s+4 ≤ j →
    ∀ x, Acc (blockedPF (J (s+4))) ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  exact rankPF _ (sites s lo hi)
#print axioms rulePF



local notation "Br" => DependentOriginationEtaV158.Bracket

theorem distributedPF (x : Obs)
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
    ∀ [Finite (viewBG V).range], Nat.card (viewBG V).range < 121 →
    blindLG χ V ∧ ¬ Function.Injective (viewBG V) ∧
    ∀ y z : ZMod 11, (∃ w, viewBG V w = 1 ∧ readingsRC χ V w = (0,y,z)) ↔
      χ.val V.1 + χ.val V.2.1 + χ.val V.2.2 ≠ 0 ∨ y+z = 0 := by
  intro V t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345 guards ha hb hd fin small
  obtain ⟨plane,cube⟩ := distributedPC hc f x a b c d u v w χ
    t013 t023 t014 t024 t034 t015 t025 t035 t045 guards ha hb hd
  have r := smallImagePF χ V small plane
  obtain ⟨blind,fail⟩ := testPF χ V r plane
  refine ⟨blind,fail,?_⟩
  intro y z
  by_cases h : χ.val V.1 + χ.val V.2.1 + χ.val V.2.2 = 0
  · rw [planeFibrePF χ V r plane h,h]
    simp
  exact ⟨fun _ => Or.inl h,fun _ => cubeFibrePF χ V r (cube h) y z⟩
#print axioms distributedPF

def inputsPF (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, let G := CategoryTheory.Aut (F.toFunctor.obj (s i))
         separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
          (separateRC G KUOS.Architecture.C60PolarDoubleCover.Cover ∧
            localPF F (s i))
#print axioms inputsPF

theorem actionRulePF (run : ∀ x : Obs, inputsPF hc f x) : rulePB hc f i j := by
  apply actionRuleLG hc f
  intro x
  obtain ⟨I,s,h,k⟩ := run x
  refine ⟨I,s,h,?_⟩
  intro a
  rcases k a with t|⟨t,r⟩
  · exact Or.inl t
  exact Or.inr ⟨t,inputPF _ _ r⟩
#print axioms actionRulePF

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeFibre
