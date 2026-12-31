import KUOS.Architecture.DependentOriginationEtaPrimeRank

/-! Least observation stages, closed families and opposite cuts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeStage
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

section Tables
/-- Little-endian bins for none, each single equality, and multiple equalities. -/
def binST (a b c : Bool) : ℕ :=
  if a then (if b || c then 1000^4 else 1000)
  else if b then (if c then 1000^4 else 1000^2)
  else if c then 1000^3 else 1
#print axioms binST

def branchST (t013 t023 : ℕ) : ℕ :=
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
                binST (t012 == t345) (t123 == t045) (t234 == t015))))))))
#print axioms branchST

def censusST : ℕ := sumEnds (fun b => sumEnds (branchST b))
#print axioms censusST

set_option maxHeartbeats 60000000 in
theorem countST : censusST = 264 + 20 * 1000 + 20 * 1000^2 + 20 * 1000^3 := by
  decide +kernel
#print axioms countST

end Tables

section Roots
variable {A B : Type*} [Group A] [Group B]

theorem primaryST (q : A →* B) (N : ℕ) (g : A)
    (bound : ∀ a : A, ∀ n : ℕ, N ≤ n →
      q (a^(11^(n+1))) = 1 → q (a^(11^n)) = 1)
    (all : depthsTW q 11 g) (k : ℕ) (h : q (g^(11^k)) = 1) : q g = 1 := by
  induction k with
  | zero => simpa using h
  | succ k ih =>
    apply ih
    by_contra low
    exact stopRK q k N g low h bound all
#print axioms primaryST

theorem coprimeST (q : A →* B) (g : A) (k : ℕ)
    (period : q (g^(k*11+1)) = 1)
    (vanish : ∀ a : A, depthsTW q 11 a → q a = 1) : q g = 1 :=
  vanish g (levelsTW _ _ _ (periodTW q 11 k g period))
#print axioms coprimeST

theorem separateST (q : A →* B) (N k m : ℕ) (g : A)
    (bound : ∀ a : A, ∀ n : ℕ, N ≤ n →
      q (a^(11^(n+1))) = 1 → q (a^(11^n)) = 1)
    (period : q (g^((m*11+1)*11^k)) = 1) :
    depthsTW q 11 g ↔ q (g^(m*11+1)) = 1 := by
  constructor
  · intro all
    rw [pow_mul] at period
    apply primaryST q N _ bound _ k period
    intro n
    obtain ⟨a,h⟩ := all n
    refine ⟨a^(m*11+1),?_⟩
    rw [← pow_mul,Nat.mul_comm (m*11+1),pow_mul,map_pow,h,← map_pow]
  intro h
  exact levelsTW _ _ _ (periodTW q 11 m g h)
#print axioms separateST

end Roots

section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E]

local notation "Obj" => AdmissibleOnly T E

def stepST (d : Change J T E) (S : Set Obj) : Set Obj :=
  {Y | ∀ (x : Index K)
    (b c : 𝟙 (Y.val.obj (d.val.obj x)) ⟶ 𝟙 (Y.val.obj (d.val.obj x))),
    b ≫ c = 𝟙 _ → c ≫ b = 𝟙 _ →
    (∀ (X : Obj) (f : X ⟶ Y), X ∈ S →
      f.hom.app (d.val.obj x) ◁ b = 𝟙 _) → b = 𝟙 _}
#print axioms stepST

theorem monoST (d : Change J T E) {S U : Set Obj} (inc : S ⊆ U) :
    stepST d S ⊆ stepST d U := by
  intro Y h x b c l r test
  exact h x b c l r (fun X f hx => test X f (inc hx))
#print axioms monoST

def stageST (d : Change J T E) : ℕ → Set Obj
  | 0 => ∅
  | n+1 => stepST d (stageST d n)
#print axioms stageST

theorem growsST (d : Change J T E) : Monotone (stageST d) := by
  apply monotone_nat_of_le_succ
  intro n
  induction n with
  | zero => exact Set.empty_subset _
  | succ n ih => exact monoST d ih
#print axioms growsST

theorem rankST (d : Change J T E) :
    rankRK d ↔ ∀ Y : Obj, ∃ n, Y ∈ stageST d n := by
  classical
  constructor
  · rintro ⟨r,test⟩
    have aux : ∀ n : ℕ, ∀ Y : Obj, r Y < n → Y ∈ stageST d n := by
      intro n
      induction n with
      | zero => intro Y h; omega
      | succ n ih =>
        intro Y h
        rw [stageST]
        intro x b c l u seen
        exact test Y x b c l u (fun X f low => seen X f (ih X (by omega)))
    exact fun Y => ⟨r Y + 1,aux _ Y (by omega)⟩
  intro all
  refine ⟨fun Y => Nat.find (all Y),?_⟩
  intro Y x b c l u seen
  have hy := Nat.find_spec (all Y)
  cases eq : Nat.find (all Y) with
  | zero =>
    rw [eq,stageST] at hy
    exact False.elim hy
  | succ n =>
    rw [eq,stageST] at hy
    apply hy x b c l u
    intro X f hx
    apply seen X f
    change Nat.find (all X) < Nat.find (all Y)
    rw [eq]
    exact Nat.lt_succ_of_le (Nat.find_min' (all X) hx)
#print axioms rankST

def completeST (d : Change J T E) : Prop :=
  ∀ S : Set Obj, stepST d S ⊆ S → ∀ Y : Obj, Y ∈ S
#print axioms completeST

theorem finiteST (d : Change J T E) (ok : rankRK d) : completeST d := by
  intro S close Y
  obtain ⟨n,h⟩ := (rankST d).mp ok Y
  have aux : ∀ m, stageST d m ⊆ S := by
    intro m
    induction m with
    | zero => exact Set.empty_subset _
    | succ m ih => exact Set.Subset.trans (monoST d ih) close
  exact aux n h
#print axioms finiteST

theorem blindST (d : Change J T E) : ¬ completeST d ↔
    ∃ B : Set Obj, B.Nonempty ∧ ∀ Y ∈ B, Y ∉ stepST d Bᶜ := by
  constructor
  · intro bad
    by_contra no
    apply bad
    intro S h Y
    by_contra hy
    apply no
    refine ⟨Sᶜ,⟨Y,hy⟩,?_⟩
    rw [compl_compl]
    exact fun _ hb hit => hb (h hit)
  rintro ⟨B,⟨Y,hy⟩,miss⟩ full
  have sub : stepST d Bᶜ ⊆ Bᶜ := fun X hx hb => miss X hb hx
  exact full Bᶜ sub Y hy
#print axioms blindST

theorem pullST (d : Change J T E) (ok : completeST d) :
    probe181 (pull J T E d.val d.property) := by
  let P := pull J T E d.val d.property
  apply probe193
  intro z
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro W
  refine ok {Y | z.hom.as.app Y = 𝟙 _} ?_ W
  intro Y test
  change z.hom.as.app Y = 𝟙 _
  apply cellExt
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  refine test x _ ((z.inv.as.app Y).hom.as.app x) ?_ ?_ ?_
  · exact congrArg (fun a => (a.as.app Y).hom.as.app x) z.hom_inv_id
  · exact congrArg (fun a => (a.as.app Y).hom.as.app x) z.inv_hom_id
  intro X f zero
  have hit : P.map f ◁ z.hom.as.app Y = 𝟙 _ := hit193 (𝟙 P) z f zero
  exact congrArg (fun a => a.hom.as.app x) hit
#print axioms pullST

end Sites

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

def windowsST (i j : ℕ) : Prop :=
  ∀ s, i ≤ s → s+4 ≤ j → completeST (prefix158 (site158 f) s (s+4) (by omega))
#print axioms windowsST

theorem extendST (run : windowsST f i j) {a b : ℕ} (lo : i ≤ a) (hi : b ≤ j)
    (len : a+4 ≤ b) : completeST (prefix158 (site158 f) a b (by omega)) := by
  obtain ⟨s,rfl⟩ : ∃ s, b = s+4 := ⟨b-4,by omega⟩
  obtain ⟨p⟩ := (generated158 s (s+4)).mpr (by omega)
  have eq := extend158 (site158 f) p (show a ≤ s by omega)
  rw [normal158] at eq
  rw [← eq]
  intro S close Y
  refine run s (by omega) hi S ?_ Y
  intro X test
  apply close
  intro x
  exact test ((prefix158 (site158 f) a s (by omega)).val.obj x)
#print axioms extendST

theorem ruleST (run : windowsST f i j) : rulePB hc f i j := by
  apply (exactPP hc f).mpr
  intro a b c d e lo hi p q s t
  let x := DependentOriginationEtaV158.Bracket.fork (.fork (.fork p q) s) t
  let h := (span158 x).le
  have len : a+4 ≤ e := by
    have A := span158 p
    have B := span158 q
    have C := span158 s
    have D := span158 t
    omega
  obtain ⟨w,_⟩ := path180 hc f h x
  have pair : pair193 (prefix158 (source158 hc f) a e h) :=
    criterion193.mpr (reverse193 w (transfer193 hc _ (pullST _ (extendST f run lo hi len))))
  obtain ⟨g,u,v,y,_,_,co⟩ := pair
  obtain ⟨_,_,eq⟩ := arithmetic192 hc f p q s t h g u v y co
  exact (exact190 hc f p q s t).mpr ((identity190 hc f p q s t).mpr eq)
#print axioms ruleST

theorem jointST (run : windowsST f i j) {a b : ℕ} (lo : i ≤ a) (hi : b ≤ j)
    (e : a ≤ b) (x : Br a b) : joint199 hc f e x = ⊥ :=
  (allRoots199 hc f).mp ((exactPP hc f).mp (ruleST hc f run)) lo hi e x
#print axioms jointST

theorem failureST (bad : ¬ rulePB hc f i j) :
    ∃ s, i ≤ s ∧ s+4 ≤ j ∧
      ∃ B : Set (AdmissibleOnly (J (s+4)) E), B.Nonempty ∧
        ∀ Y ∈ B, Y ∉ stepST (prefix158 (site158 f) s (s+4) (by omega)) Bᶜ := by
  by_contra no
  apply bad
  apply ruleST hc f
  intro s lo hi
  by_contra miss
  exact no ⟨s,lo,hi,(blindST _).mp miss⟩
#print axioms failureST

local notation "Obs" => Sample209 hc f i j

theorem directST (x : Obs)
    (ok : completeST (prefix158 (site158 f) x.s x.t x.le))
    {k l m : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m) (d : Br m x.t) :
    markSX hc f x a b c d = 1 := by
  obtain ⟨w,_⟩ := path180 hc f x.le x.root
  have pair : pair193 (prefix158 (source158 hc f) x.s x.t x.le) :=
    criterion193.mpr (reverse193 w (transfer193 hc _ (pullST _ ok)))
  obtain ⟨g,u,v,y,_,_,co⟩ := pair
  obtain ⟨_,_,eq⟩ := arithmetic192 hc f a b c d x.le g u v y co
  have h := (period199 hc f x.le x.root a b c d 1).mpr
    (by rw [pow_one]; exact (identity190 hc f a b c d).mpr eq)
  rw [pow_one] at h
  exact Subtype.ext h
#print axioms directST

theorem oppositeST (x : Obs)
    (ok : completeST (prefix158 (site158 f) x.s x.t x.le))
    {k l m p q r : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m) (d : Br m x.t)
    (u : Br x.s p) (v : Br p q) (y : Br q r) (z : Br r x.t) :
    markSX hc f x a b c d = markSX hc f x u v y z :=
  (directST hc f x ok a b c d).trans (directST hc f x ok u v y z).symm
#print axioms oppositeST

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeStage
