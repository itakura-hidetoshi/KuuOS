import KUOS.Architecture.DependentOriginationEtaPrimeFiber

/-! Simultaneous point tests, opposite differences and seed orders.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeChord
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

section Tables
/-- Count equality of successive opposite differences, cyclically. -/
def binCH (a b c : Bool) : ℕ :=
  if a then (if b || c then 1000^4 else 1000)
  else if b then (if c then 1000^4 else 1000^2)
  else if c then 1000^3 else 1
#print axioms binCH

def branchCH (t013 t023 : ℕ) : ℕ :=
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
                binCH ((t012+t045)%11 == (t345+t123)%11)
                  ((t123+t015)%11 == (t045+t234)%11)
                  ((t234+t012)%11 == (t015+t345)%11))))))))
#print axioms branchCH

def censusCH : ℕ := sumEnds (fun b => sumEnds (branchCH b))
#print axioms censusCH

set_option maxHeartbeats 60000000 in
theorem countCH : censusCH = 288 + 12 * 1000 + 12 * 1000^2 + 12 * 1000^3 := by
  decide +kernel
#print axioms countCH

end Tables

section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E]

local notation "Obj" => AdmissibleOnly T E

def quietCH (d : Change J T E) (x : Index K)
    (b : ∀ Y : Obj, 𝟙 (Y.val.obj (d.val.obj x)) ⟶ 𝟙 (Y.val.obj (d.val.obj x))) : Prop :=
  (∀ Y, ∃ c, b Y ≫ c = 𝟙 _ ∧ c ≫ b Y = 𝟙 _) ∧
  ∀ (X Y : Obj) (f : X ⟶ Y),
    f.hom.app (d.val.obj x) ◁ b Y = 𝟙 _ ↔ b X ▷ f.hom.app (d.val.obj x) = 𝟙 _
#print axioms quietCH

def completeCH (d : Change J T E) : Prop :=
  ∀ x b, quietCH d x b → ∀ Y, b Y = 𝟙 _
#print axioms completeCH

theorem fromFiberCH (d : Change J T E) (ok : completeFB d) : completeCH d := by
  intro x b h W
  refine ok x {Y | b Y = 𝟙 _} ?_ W
  intro Y test
  obtain ⟨c,l,r⟩ := h.1 Y
  refine test (b Y) c l r ?_ ?_
  · intro X f zero
    change b X = 𝟙 _ at zero
    apply (h.2 X Y f).mpr
    rw [zero,Bicategory.id_whiskerRight]
  intro X f zero
  change b X = 𝟙 _ at zero
  apply (h.2 Y X f).mp
  rw [zero]
  apply Bicategory.whiskerLeft_id
#print axioms fromFiberCH

theorem supportCH (d : Change J T E) (x : Index K) (b) (h : quietCH d x b)
    (Y : Obj) (ne : b Y ≠ 𝟙 _) : Y ∉ stepFB d x {X | b X = 𝟙 _} := by
  intro test
  apply ne
  obtain ⟨c,l,r⟩ := h.1 Y
  refine test (b Y) c l r ?_ ?_
  · intro X f zero
    change b X = 𝟙 _ at zero
    apply (h.2 X Y f).mpr
    rw [zero,Bicategory.id_whiskerRight]
  intro X f zero
  change b X = 𝟙 _ at zero
  apply (h.2 Y X f).mp
  rw [zero]
  apply Bicategory.whiskerLeft_id
#print axioms supportCH

theorem pullCH (d : Change J T E) (ok : completeCH d) :
    probe181 (pull J T E d.val d.property) := by
  let P := pull J T E d.val d.property
  apply probe193
  intro z
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro W
  apply cellExt
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  let b (Y : Obj) := (z.hom.as.app Y).hom.as.app x
  have both : ∀ (X Y : Obj) (f : X ⟶ Y),
      f.hom.app (d.val.obj x) ◁ b Y = 𝟙 _ ↔ b X ▷ f.hom.app (d.val.obj x) = 𝟙 _ := by
    intro X Y f
    let p : P ⟶ P := 𝟙 P
    let n := p.naturality f
    let e : Iso _ _ := ⟨n.hom.hom.as.app x,n.inv.hom.as.app x,
      congrArg (fun a => a.hom.as.app x) n.hom_inv_id,
      congrArg (fun a => a.hom.as.app x) n.inv_hom_id⟩
    have rel : (f.hom.app (d.val.obj x) ◁ b Y) ≫ e.hom =
        e.hom ≫ (b X ▷ f.hom.app (d.val.obj x)) :=
      congrArg (fun a => a.hom.as.app x) (z.hom.as.naturality f)
    exact cancelFB e _ _ rel
  refine ok x b ⟨?_,both⟩ W
  intro Y
  exact ⟨(z.inv.as.app Y).hom.as.app x,
    congrArg (fun a => (a.as.app Y).hom.as.app x) z.hom_inv_id,
    congrArg (fun a => (a.as.app Y).hom.as.app x) z.inv_hom_id⟩
#print axioms pullCH

end Sites

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

def windowsCH (i j : ℕ) : Prop :=
  ∀ s, i ≤ s → s+4 ≤ j → completeCH (prefix158 (site158 f) s (s+4) (by omega))
#print axioms windowsCH

theorem extendCH (run : windowsCH f i j) {a b : ℕ} (lo : i ≤ a) (hi : b ≤ j)
    (len : a+4 ≤ b) : completeCH (prefix158 (site158 f) a b (by omega)) := by
  obtain ⟨s,rfl⟩ : ∃ s, b = s+4 := ⟨b-4,by omega⟩
  obtain ⟨p⟩ := (generated158 s (s+4)).mpr (by omega)
  have eq := extend158 (site158 f) p (show a ≤ s by omega)
  rw [normal158] at eq
  rw [← eq]
  intro x
  exact run s (by omega) hi ((prefix158 (site158 f) a s (by omega)).val.obj x)
#print axioms extendCH

theorem ruleCH (run : windowsCH f i j) : rulePB hc f i j := by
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
    criterion193.mpr (reverse193 w (transfer193 hc _ (pullCH _ (extendCH f run lo hi len))))
  obtain ⟨g,u,v,y,_,_,co⟩ := pair
  obtain ⟨_,_,eq⟩ := arithmetic192 hc f p q s t h g u v y co
  exact (exact190 hc f p q s t).mpr ((identity190 hc f p q s t).mpr eq)
#print axioms ruleCH

theorem jointCH (run : windowsCH f i j) {a b : ℕ} (lo : i ≤ a) (hi : b ≤ j)
    (e : a ≤ b) (x : Br a b) : joint199 hc f e x = ⊥ :=
  (allRoots199 hc f).mp ((exactPP hc f).mp (ruleCH hc f run)) lo hi e x
#print axioms jointCH

theorem failureCH (bad : ¬ rulePB hc f i j) :
    ∃ s, i ≤ s ∧ s+4 ≤ j ∧
      ∃ x b, quietCH (prefix158 (site158 f) s (s+4) (Nat.le_add_right s 4)) x b ∧
        ∃ Y, b Y ≠ 𝟙 _ := by
  by_contra no
  apply bad
  apply ruleCH hc f
  intro s lo hi x b h Y
  by_contra ne
  exact no ⟨s,lo,hi,x,b,h,Y,ne⟩
#print axioms failureCH

local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199

theorem squareCH (x : Obs) (p : ℕ) (χ : charsR (Joint hc f x.le x.root) p)
    (h : focusF hc f x p χ) (no : ¬ visiblePL hc f x p) :
    p*p ∣ orderOf (value209 hc f x) := by
  obtain ⟨k,e⟩ := (pointF hc f x p χ h).1
  have pk : p ∣ k := by
    by_contra free
    apply no
    refine ⟨(seed216 hc f x)^k,?_,?_⟩
    · rw [← pow_mul,Nat.mul_comm k,← e,map_pow]
      exact pow_orderOf_eq_one (value209 hc f x)
    rintro ⟨y,hy⟩
    rw [map_pow (baseH hc f x) (seed216 hc f x) k] at hy
    exact noRootF hc f x p χ h k free y hy
  rw [e]
  exact Nat.mul_dvd_mul_left p pk
#print axioms squareCH

theorem orderCH (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 χ) (req : requestH hc f x 11) (no : ¬ visiblePL hc f x 11) :
    orderOf (value209 hc f x ^ (orderOf (value209 hc f x) / 121)) = 121 := by
  have fin : finiteImageH hc f x := by
    rcases req.2 with h₁|h₂
    · exact h₁.1.1
    have fail : (11 : ℕ) = 2 := h₂.1
    omega
  have nz : orderOf (value209 hc f x) ≠ 0 := by
    obtain ⟨n,pos,e⟩ := isOfFinOrder_iff_pow_eq_one.mp (finiteValueH hc f x fin)
    exact fun zero => orderOf_eq_zero_iff'.mp zero n pos e
  exact orderOf_pow_orderOf_div nz (squareCH hc f x 11 χ h no)
#print axioms orderCH

theorem forkCH (bad : ¬ rulePB hc f i j) :
    ∃ (x : Obs) (p : ℕ) (χ : charsR (Joint hc f x.le x.root) p),
      focusF hc f x p χ ∧ requestH hc f x p ∧
      (visiblePL hc f x p ∨ p*p ∣ orderOf (value209 hc f x)) := by
  obtain ⟨x,p,χ,h,r⟩ := chooseH hc f (fun ok => bad ((exactPP hc f).mpr ok))
  refine ⟨x,p,χ,h,r,?_⟩
  by_cases vis : visiblePL hc f x p
  · exact Or.inl vis
  exact Or.inr (squareCH hc f x p χ h vis)
#print axioms forkCH

theorem faceCH (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m) (d : Br m n) (z : Br n x.t) :
    markSX hc f x (.fork a b) c d z * markSX hc f x a b (.fork c d) z =
      markSX hc f x a (.fork b c) d z * markSX hc f x a b c (.fork d z) :=
  Subtype.ext (boundaryPB hc f x.le x.root a b c d z low)
#print axioms faceCH

theorem exchangeCH {A : Type*} [Group A] (ab : ∀ a b : A, a*b = b*a)
    {a b c d : A} : a/b = c/d ↔ a/c = b/d := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  rw [div_eq_div_iff_mul_eq_mul,div_eq_div_iff_mul_eq_mul,mul_comm c b]
#print axioms exchangeCH

theorem chordCH (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t) :
    let A := DependentOriginationEtaV158.Bracket.fork (.fork b c) d
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let L := markSX hc f x a b c (.fork d Z)
    let R := markSX hc f x (.fork a A) u v w
    let M := markSX hc f x (.fork a b) c d Z
    let N := markSX hc f x a (.fork A u) v w
    L/R = M/N ↔
      markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z =
      markSX hc f x a A u (.fork v w) / markSX hc f x a A (.fork u v) w := by
  intro A Z L R M N
  have h := faceCH hc f x low a A u v w
  rw [commH hc f x] at h
  rw [exchangeCH (commH hc f x)]
  apply Iff.of_eq
  exact congrArg₂ Eq (differenceEnds (commH hc f x) (faceCH hc f x low a b c d Z))
    (differenceEnds (commH hc f x) h.symm)
#print axioms chordCH

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeChord
