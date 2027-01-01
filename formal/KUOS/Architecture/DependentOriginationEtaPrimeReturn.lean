import KUOS.Architecture.DependentOriginationEtaPrimeFibre

/-! Rotation tests and descent. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeReturn
open KUOS.Architecture.DependentOriginationEtaPrimeFibre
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


def progressPR (x : L) (D : L → L → Prop) : Prop :=
  ∀ R : Sieve x, R ∈ T x → R ≠ ⊤ → ∃ S : Sieve x, S ∈ T x ∧ S ≤ R ∧ ∀ (y : L) (g : y ⟶ x), S g →
    D y x ∨ ∃ (z : L) (b : y ⟶ z) (c : z ⟶ x), b ≫ c = g ∧ reachablePC T z
#print axioms progressPR

theorem sievePR (D : L → L → Prop) (x : L)
    (a : Acc (fun y z => D y z ∧ blockedPF T y z) x)
    (run : ∀ z, progressPR T z D) : coverLG T x := by
  induction a with
  | intro x _ ih =>
    by_contra no
    have bad := residualPC T x no
    have miss : ¬ pointDS T x := fun p => bad.1 (pointFT T _ p)
    unfold pointDS at miss
    push Not at miss
    obtain ⟨R,cov,ne⟩ := miss
    obtain ⟨S,hs,le,k⟩ := run x R cov ne
    obtain ⟨y,g,hg,hy⟩ := bad.2 S hs
    have block : blockedPF T y x := by
      refine ⟨g,?_,?_⟩
      · rintro ⟨b,e⟩
        apply ne
        apply Sieve.id_mem_iff_eq_top.mp
        rw [← e]
        exact R.downward_closed (le _ hg) b
      intro z b c e r
      exact hy z b c e (leafPC T z r)
    rcases k y g hg with step|⟨z,b,c,e,r⟩
    · exact hy y (𝟙 y) g (Category.id_comp g) (ih y ⟨step,block⟩)
    exact hy z b c e (leafPC T z r)
#print axioms sievePR

end Sites

section Maps
variable {A B : Cat.{u,u}} (F : A ⟶ B) (a b : A) (g : b ⟶ a)

theorem monoPR [Mono (F.toFunctor.map g)] : preservePF F a b g := by
  intro X p q h u
  rw [(cancel_mono (F.toFunctor.map g)).mp h]
#print axioms monoPR

theorem probesPR (s : F.toFunctor.obj a ⟶ F.toFunctor.obj b)
    (e : s ≫ F.toFunctor.map g = 𝟙 _)
    {I : Type u} (X : I → B) (p : ∀ i, X i ⟶ F.toFunctor.obj b)
    (sep : ∀ r t : F.toFunctor.obj b ⟶ F.toFunctor.obj a,
      (∀ i, p i ≫ r = p i ≫ t) → r = t)
    (test : ∀ i (u : CategoryTheory.Aut (F.toFunctor.obj b)),
      p i ≫ F.toFunctor.map g ≫ s ≫ u.hom ≫ F.toFunctor.map g =
      p i ≫ u.hom ≫ F.toFunctor.map g) : preservePF F a b g := by
  apply (factorPF F a b g s e).mpr
  intro u
  apply sep
  intro i
  rw [Category.assoc (F.toFunctor.map g) s]
  exact test i u
#print axioms probesPR

theorem identityPR : preservePF F a a (𝟙 a) := by
  intro X p q h u
  rw [F.toFunctor.map_id,Category.comp_id,Category.comp_id] at h
  rw [h]
#print axioms identityPR

theorem localPR (c : ∀ z : CategoryTheory.Aut (F.toFunctor.obj a), centralCT z →
    ∃ p q : CategoryTheory.Aut (F.toFunctor.obj a), z = p*q/(q*p)) : localPF F a :=
  ⟨a,𝟙 a,𝟙 _,by rw [F.toFunctor.map_id,Category.id_comp],identityPR F a,c⟩
#print axioms localPR
end Maps

section Powers
variable {H B : Type*} [Group H] [Group B] (q : H →* B) (t : H)

def liftPR : Prop := ∃ w : H, q w = 1 ∧ ∀ β : charsR H 11, β.val w = β.val t
#print axioms liftPR

def collidePR : Prop := ∃ i j : ℕ, (i : ZMod 11) ≠ j ∧ q (t^i) = q (t^j)
#print axioms collidePR

theorem oldPR (α : charsR H 11) (h : returnsPF α q) (e : α.val t = 0) : collidePR q t := by
  obtain ⟨i,j,k,m⟩ := h t e
  exact ⟨i.val,j.val,by rwa [ZMod.natCast_zmod_val,ZMod.natCast_zmod_val],m⟩
#print axioms oldPR

theorem collisionPR (h : collidePR q t) : liftPR q t := by
  obtain ⟨i,j,ne,e⟩ := h
  have solve : ∀ a : ZMod 11, a ≠ 0 → ∃ b : ZMod 11, b*a = 1 := by decide +kernel
  obtain ⟨k,m⟩ := solve (i-j) (sub_ne_zero.mpr ne)
  refine ⟨(t^i / t^j)^k.val,?_,?_⟩
  · rw [map_pow,map_div,div_eq_one.mpr e,one_pow]
  intro β
  rw [powerSV,diffSV,powerSV,powerSV,ZMod.natCast_zmod_val,← sub_mul,← mul_assoc,m,one_mul]
#print axioms collisionPR

theorem periodPR (m : ℕ) (ne : (m : ZMod 11) ≠ 0) (e : q t ^ m = 1) : collidePR q t :=
  ⟨m,0,by simpa only [Nat.cast_zero] using ne,by rw [map_pow,e,pow_zero,map_one]⟩
#print axioms periodPR

theorem rootPR (s : H) (e : q t = q s ^ 11) : liftPR q t := by
  refine ⟨t / s^11,by rw [map_div,map_pow,div_eq_one.mpr e],?_⟩
  intro β
  rw [diffSV,powerSV,show ((11 : ℕ) : ZMod 11) = 0 by decide,zero_mul,sub_zero]
#print axioms rootPR
end Powers

section Rotation
variable {G : Type u} [Group G] (χ ψ : charsR G 11) (v : G × G × G)

theorem unitPR (β : charsR G 11) : β.val 1 = 0 := by
  have h := β.property 1 1
  rw [one_mul] at h
  exact add_left_cancel (show β.val 1 + β.val 1 = β.val 1 + 0 by rw [add_zero]; exact h.symm)
#print axioms unitPR

theorem rotatePR (h₀ : ψ.val v.1 = χ.val v.2.1)
    (h₁ : ψ.val v.2.1 = χ.val v.2.2) (h₂ : ψ.val v.2.2 = χ.val v.1)
    (w : hullRC v) : ψ.val (viewBG v w) = χ.val w.val.2.1 := by
  let S : Subgroup (G × G × G) :=
    { carrier := {a | ψ.val a.1 = χ.val a.2.1}
      one_mem' := (unitPR ψ).trans (unitPR χ).symm
      mul_mem' := by
        intro a b ha hb
        exact (ψ.property a.1 b.1).trans ((congrArg₂ (· + ·) ha hb).trans
          (χ.property a.2.1 b.2.1).symm)
      inv_mem' := by
        intro a ha
        change ψ.val a.1⁻¹ = χ.val a.2.1⁻¹
        change ψ.val a.1 = χ.val a.2.1 at ha
        rw [← one_div,← one_div (a.2.1),diffSV,diffSV,unitPR,unitPR,ha] }
  have sub : hullRC v ≤ S := by
    unfold hullRC
    apply (Subgroup.closure_le _).mpr
    intro a h
    simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at h
    rcases h with rfl|rfl|rfl
    · exact h₀
    · exact h₁
    · exact h₂
  exact sub w.property
#print axioms rotatePR

def targetPR : Prop := ∃ w, viewBG v w = 1 ∧ readingsRC χ v w = (0,1,-1)
#print axioms targetPR

theorem excludePR (h₀ : ψ.val v.1 = χ.val v.2.1)
    (h₁ : ψ.val v.2.1 = χ.val v.2.2) (h₂ : ψ.val v.2.2 = χ.val v.1) :
    ¬ targetPR χ v := by
  rintro ⟨w,e,r⟩
  have h := rotatePR χ ψ v h₀ h₁ h₂ w
  have k : χ.val w.val.2.1 = 1 := congrArg (fun a => a.2.1) r
  rw [e,unitPR,k] at h
  exact (by decide : (0 : ZMod 11) ≠ 1) h
#print axioms excludePR

theorem forcePR (t : hullRC v) (r : readingsRC χ v t = (0,1,-1))
    (h : liftPR (viewBG v) t) : targetPR χ v := by
  obtain ⟨w,e,k⟩ := h
  let β : charsR (hullRC v) 11 := ⟨fun a => χ.val a.val.2.1,fun a b => χ.property _ _⟩
  let γ : charsR (hullRC v) 11 := ⟨fun a => χ.val a.val.2.2,fun a b => χ.property _ _⟩
  exact ⟨w,e,(show readingsRC χ v w = readingsRC χ v t from
    Prod.ext (k (firstRC χ v)) (Prod.ext (k β) (k γ))).trans r⟩
#print axioms forcePR

theorem obstructionPR (no : ¬ targetPR χ v) (t : hullRC v)
    (r : readingsRC χ v t = (0,1,-1)) :
    (∀ i j : ℕ, viewBG v (t^i) = viewBG v (t^j) → (i : ZMod 11) = j) ∧
    ∀ s, viewBG v t ≠ viewBG v s ^ 11 := by
  constructor
  · intro i j e
    by_contra ne
    exact no (forcePR χ v t r (collisionPR _ _ ⟨i,j,ne,e⟩))
  intro s e
  exact no (forcePR χ v t r (rootPR _ _ s e))
#print axioms obstructionPR
end Rotation

section Actual



variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true





theorem rulePR (sites : ∀ s, i ≤ s → s+4 ≤ j →
    ∃ D : K (s+4) → K (s+4) → Prop, (∀ z, progressPR (J (s+4)) z D) ∧
    ∀ x, Acc (fun y z => D y z ∧ blockedPF (J (s+4)) y z)
      ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  obtain ⟨D,run,h⟩ := sites s lo hi
  exact rankLG _ (fun x => sievePR _ D _ (h x) run)
#print axioms rulePR

local notation "Br" => DependentOriginationEtaV158.Bracket

theorem distributedPR (x : Obs)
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
    targetPR χ V ∨ ∃ t, readingsRC χ V t = (0,1,-1) ∧
      (∀ i j : ℕ, viewBG V (t^i) = viewBG V (t^j) → (i : ZMod 11) = j) ∧
      ∀ s, viewBG V t ≠ viewBG V s ^ 11 := by
  intro V t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345 guards ha hb hd
  obtain ⟨plane,_⟩ := distributedPC hc f x a b c d u v w χ
    t013 t023 t014 t024 t034 t015 t025 t035 t045 guards ha hb hd
  by_cases ok : targetPR χ V
  · exact Or.inl ok
  obtain ⟨t,r⟩ := plane 0 1
  rw [zero_add] at r
  exact Or.inr ⟨t,r,obstructionPR χ V ok t r⟩
#print axioms distributedPR

theorem recutPR (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ ψ : charsR (Joint hc f x.le x.root) 11) :
    let A := DependentOriginationEtaV158.Bracket.fork (.fork a b) c
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let B := DependentOriginationEtaV158.Bracket.fork (.fork c d) u
    let V := differencesRC hc f x a b c d u v w
    let R :=
      (markSX hc f x A d (.fork u v) w / markSX hc f x A (.fork d u) v w,
       markSX hc f x (.fork a b) B v w / markSX hc f x a b B (.fork v w),
       markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z)
    ψ.val V.1 = χ.val R.1 → ψ.val V.2.1 = χ.val R.2.1 →
    ψ.val V.2.2 = χ.val R.2.2 → ¬ targetPR χ V := by
  intro A Z B V R h₀ h₁ h₂
  have h : cycleRC _ V = R := recutRC hc f x low a b c d u v w
  rw [← h] at h₀ h₁ h₂
  exact excludePR χ ψ V h₀ h₁ h₂
#print axioms recutPR

def inputsPR (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, let G := CategoryTheory.Aut (F.toFunctor.obj (s i))
         separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
          (separateRC G KUOS.Architecture.C60PolarDoubleCover.Cover ∧
            ∀ z : G, centralCT z → ∃ p q : G, z = p*q/(q*p))
#print axioms inputsPR

theorem actionPR (run : ∀ x : Obs, inputsPR hc f x) : rulePB hc f i j := by
  apply actionRulePF hc f
  intro x
  obtain ⟨I,s,h,k⟩ := run x
  refine ⟨I,s,h,?_⟩
  intro a
  rcases k a with t|⟨t,r⟩
  · exact Or.inl t
  exact Or.inr ⟨t,localPR _ _ r⟩
#print axioms actionPR

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeReturn
