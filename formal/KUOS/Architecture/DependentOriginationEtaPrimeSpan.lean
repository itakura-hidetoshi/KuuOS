import KUOS.Architecture.DependentOriginationEtaPrimeChord

/-! Conjugate tests, cyclic cut identities and common divisibility.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeSpan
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

section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E]

local notation "Obj" => AdmissibleOnly T E

def quietSP (d : Change J T E) (x : Index K)
    (b : ∀ Y : Obj, 𝟙 (Y.val.obj (d.val.obj x)) ⟶ 𝟙 (Y.val.obj (d.val.obj x))) : Prop :=
  (∀ Y, ∃ c, b Y ≫ c = 𝟙 _ ∧ c ≫ b Y = 𝟙 _) ∧
  ∀ (X Y : Obj) (f : X ⟶ Y),
    let u := f.hom.app (d.val.obj x)
    ∃ e : (u ≫ 𝟙 _) ≅ (𝟙 _ ≫ u), (u ◁ b Y) ≫ e.hom = e.hom ≫ (b X ▷ u)
#print axioms quietSP

def completeSP (d : Change J T E) : Prop :=
  ∀ x b, quietSP d x b → ∀ Y, b Y = 𝟙 _
#print axioms completeSP

theorem forgetSP (d : Change J T E) (x : Index K) (b) (h : quietSP d x b) :
    quietCH d x b := by
  refine ⟨h.1,?_⟩
  intro X Y f
  obtain ⟨e,eq⟩ := h.2 X Y f
  exact cancelFB e _ _ eq
#print axioms forgetSP

theorem fromChordSP (d : Change J T E) (ok : completeCH d) : completeSP d :=
  fun x b h => ok x b (forgetSP d x b h)
#print axioms fromChordSP

theorem pullSP (d : Change J T E) (ok : completeSP d) :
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
  refine ok x b ⟨?_,?_⟩ W
  · intro Y
    exact ⟨(z.inv.as.app Y).hom.as.app x,
      congrArg (fun a => (a.as.app Y).hom.as.app x) z.hom_inv_id,
      congrArg (fun a => (a.as.app Y).hom.as.app x) z.inv_hom_id⟩
  · intro X Y f
    let p : P ⟶ P := 𝟙 P
    let n := p.naturality f
    let e : Iso _ _ := ⟨n.hom.hom.as.app x,n.inv.hom.as.app x,
      congrArg (fun a => a.hom.as.app x) n.hom_inv_id,
      congrArg (fun a => a.hom.as.app x) n.inv_hom_id⟩
    have rel : (f.hom.app (d.val.obj x) ◁ b Y) ≫ e.hom =
        e.hom ≫ (b X ▷ f.hom.app (d.val.obj x)) :=
      congrArg (fun a => a.hom.as.app x) (z.hom.as.naturality f)
    exact ⟨e,rel⟩
#print axioms pullSP

end Sites

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

def windowsSP (i j : ℕ) : Prop :=
  ∀ s, i ≤ s → s+4 ≤ j → completeSP (prefix158 (site158 f) s (s+4) (by omega))
#print axioms windowsSP

theorem extendSP (run : windowsSP f i j) {a b : ℕ} (lo : i ≤ a) (hi : b ≤ j)
    (len : a+4 ≤ b) : completeSP (prefix158 (site158 f) a b (by omega)) := by
  obtain ⟨s,rfl⟩ : ∃ s, b = s+4 := ⟨b-4,by omega⟩
  obtain ⟨p⟩ := (generated158 s (s+4)).mpr (by omega)
  have eq := extend158 (site158 f) p (show a ≤ s by omega)
  rw [normal158] at eq
  rw [← eq]
  intro x
  exact run s (by omega) hi ((prefix158 (site158 f) a s (by omega)).val.obj x)
#print axioms extendSP

theorem ruleSP (run : windowsSP f i j) : rulePB hc f i j := by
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
    criterion193.mpr (reverse193 w (transfer193 hc _ (pullSP _ (extendSP f run lo hi len))))
  obtain ⟨g,u,v,y,_,_,co⟩ := pair
  obtain ⟨_,_,eq⟩ := arithmetic192 hc f p q s t h g u v y co
  exact (exact190 hc f p q s t).mpr ((identity190 hc f p q s t).mpr eq)
#print axioms ruleSP

theorem jointSP (run : windowsSP f i j) {a b : ℕ} (lo : i ≤ a) (hi : b ≤ j)
    (e : a ≤ b) (x : Br a b) : joint199 hc f e x = ⊥ :=
  (allRoots199 hc f).mp ((exactPP hc f).mp (ruleSP hc f run)) lo hi e x
#print axioms jointSP

theorem failureSP (bad : ¬ rulePB hc f i j) :
    ∃ s, i ≤ s ∧ s+4 ≤ j ∧
      ∃ x b, quietSP (prefix158 (site158 f) s (s+4) (Nat.le_add_right s 4)) x b ∧
        ∃ Y, b Y ≠ 𝟙 _ := by
  by_contra no
  apply bad
  apply ruleSP hc f
  intro s lo hi x b h Y
  by_contra ne
  exact no ⟨s,lo,hi,x,b,h,Y,ne⟩
#print axioms failureSP

local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199

theorem readSP (x : Obs) (g : prefix158 (source158 hc f) x.s x.t x.le ⟶
      prefix158 (source158 hc f) x.s x.t x.le)
    (s : g ⟶ 𝟙 _) [Epi s] (z : Joint hc f x.le x.root) :
    orderOf (baseH hc f x z) ∣ Nat.card (CategoryTheory.Aut g) := by
  have eq : z ^ Nat.card (CategoryTheory.Aut g) = 1 :=
    Subtype.ext (orderOf_dvd_iff_pow_eq_one.mp
      (bound199 (path180 hc f x.le x.root) g s z.val))
  exact orderOf_dvd_iff_pow_eq_one.mpr (by rw [← map_pow,eq,map_one])
#print axioms readSP

theorem squareSP (x : Obs) (p : ℕ) (χ : charsR (Joint hc f x.le x.root) p)
    (h : focusF hc f x p χ) (no : ¬ visiblePL hc f x p)
    (g : prefix158 (source158 hc f) x.s x.t x.le ⟶
      prefix158 (source158 hc f) x.s x.t x.le)
    (s : g ⟶ 𝟙 _) [Epi s] : p*p ∣ Nat.card (CategoryTheory.Aut g) :=
  dvd_trans (squareCH hc f x p χ h no) (readSP hc f x g s (seed216 hc f x))
#print axioms squareSP

theorem forceSP (x : Obs) (p : ℕ) (χ : charsR (Joint hc f x.le x.root) p)
    (h : focusF hc f x p χ)
    (g : prefix158 (source158 hc f) x.s x.t x.le ⟶
      prefix158 (source158 hc f) x.s x.t x.le)
    (s : g ⟶ 𝟙 _) [Epi s] (small : ¬ p*p ∣ Nat.card (CategoryTheory.Aut g)) :
    visiblePL hc f x p := by
  by_contra no
  exact small (squareSP hc f x p χ h no g s)
#print axioms forceSP

theorem commonSP (x : Obs) (p : ℕ) (χ : charsR (Joint hc f x.le x.root) p)
    (h : focusF hc f x p χ) (no : ¬ visiblePL hc f x p)
    (g k : prefix158 (source158 hc f) x.s x.t x.le ⟶
      prefix158 (source158 hc f) x.s x.t x.le)
    (s : g ⟶ 𝟙 _) (t : k ⟶ 𝟙 _) [Epi s] [Epi t] :
    p*p ∣ Nat.gcd (Nat.card (CategoryTheory.Aut g)) (Nat.card (CategoryTheory.Aut k)) :=
  Nat.dvd_gcd (squareSP hc f x p χ h no g s) (squareSP hc f x p χ h no k t)
#print axioms commonSP

def smallSP (x : Obs) (p : ℕ) : Prop :=
  ∃ (g : prefix158 (source158 hc f) x.s x.t x.le ⟶
      prefix158 (source158 hc f) x.s x.t x.le) (s : g ⟶ 𝟙 _),
    Epi s ∧ ¬ p*p ∣ Nat.card (CategoryTheory.Aut g)
#print axioms smallSP

theorem sieveSP
    (run : ∀ (x : Obs) (p : ℕ), scan hc f x = x → requestH hc f x p →
      smallSP hc f x p ∧ ¬ visiblePL hc f x p) : rulePB hc f i j := by
  by_contra bad
  obtain ⟨x,p,c,h,r,_⟩ := forkCH hc f bad
  obtain ⟨⟨g,s,epi,small⟩,no⟩ := run x p h.1 r
  letI := epi
  exact no (forceSP hc f x p c h g s small)
#print axioms sieveSP

/-- D1 = D2, using faces 1234 and 0145. -/
theorem secondSP (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t) :
    markSX hc f x (DependentOriginationEtaV158.Bracket.fork a b) c d (DependentOriginationEtaV158.Bracket.fork u (DependentOriginationEtaV158.Bracket.fork v w)) / markSX hc f x a (DependentOriginationEtaV158.Bracket.fork b (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork c d) u)) v w =
    markSX hc f x (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork a b) c) d u (DependentOriginationEtaV158.Bracket.fork v w) / markSX hc f x a b (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork c d) u) v) w ↔
    markSX hc f x (DependentOriginationEtaV158.Bracket.fork a b) c (DependentOriginationEtaV158.Bracket.fork d u) (DependentOriginationEtaV158.Bracket.fork v w) / markSX hc f x (DependentOriginationEtaV158.Bracket.fork a b) (DependentOriginationEtaV158.Bracket.fork c d) u (DependentOriginationEtaV158.Bracket.fork v w) =
    markSX hc f x (DependentOriginationEtaV158.Bracket.fork a b) (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork c d) u) v w / markSX hc f x a b (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork c d) u) (DependentOriginationEtaV158.Bracket.fork v w) := by
  have h := faceCH hc f x low a b (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork c d) u) v w
  have q := differenceEnds (commH hc f x) (faceCH hc f x low (DependentOriginationEtaV158.Bracket.fork a b) c d u (DependentOriginationEtaV158.Bracket.fork v w))
  have r := differenceEnds (commH hc f x) ((commH hc f x _ _).trans (h.trans (commH hc f x _ _)))
  exact (exchangeCH (commH hc f x)).trans (Iff.of_eq (congrArg₂ Eq q r))
#print axioms secondSP

/-- D2 = -D0, using faces 2345 and 0125. -/
theorem thirdSP (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t) :
    markSX hc f x (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork a b) c) d u (DependentOriginationEtaV158.Bracket.fork v w) / markSX hc f x a b (DependentOriginationEtaV158.Bracket.fork c (DependentOriginationEtaV158.Bracket.fork d (DependentOriginationEtaV158.Bracket.fork u v))) w =
    markSX hc f x (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork a b) c) d) u v w / markSX hc f x a b c (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork d (DependentOriginationEtaV158.Bracket.fork u v)) w) ↔
    markSX hc f x (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork a b) c) d (DependentOriginationEtaV158.Bracket.fork u v) w / markSX hc f x (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork a b) c) (DependentOriginationEtaV158.Bracket.fork d u) v w =
    markSX hc f x a (DependentOriginationEtaV158.Bracket.fork b c) (DependentOriginationEtaV158.Bracket.fork d (DependentOriginationEtaV158.Bracket.fork u v)) w / markSX hc f x (DependentOriginationEtaV158.Bracket.fork a b) c (DependentOriginationEtaV158.Bracket.fork d (DependentOriginationEtaV158.Bracket.fork u v)) w := by
  have h := faceCH hc f x low a b c (DependentOriginationEtaV158.Bracket.fork d (DependentOriginationEtaV158.Bracket.fork u v)) w
  have q := differenceEnds (commH hc f x) (faceCH hc f x low (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork a b) c) d u v w)
  have r := differenceEnds (commH hc f x) ((commH hc f x _ _).trans h.symm)
  exact (exchangeCH (commH hc f x)).trans (Iff.of_eq (congrArg₂ Eq q r))
#print axioms thirdSP

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeSpan
