import KUOS.Architecture.DependentOriginationEtaPrimeDuplex

/-! Pointwise two-sided detection, edge offsets and primary witnesses.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeFiber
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

section Algebra
variable {A B : Type*} [Group A] [Group B]

theorem offsetFB (ab : ∀ x y : A, x*y = y*x)
    {a b c d u v w y : A} (s : a*b = c*d) (t : u*v = w*y)
    (g h : A) (outer : b = v*(g*h)) (left : c = w*g) (right : d = y*h) : a = u := by
  refine cancelDX s t ?_
  rw [outer,left,right,inv_mul_cancel_left, mul_assoc w g,← mul_assoc g y,ab g y,
    mul_assoc y g,← mul_assoc w y]
#print axioms offsetFB

theorem secondFB (q : A →* B) (z : A) (kill : q (z^11) = 1) (ne : q z ≠ 1)
    (lift : solublePR q 11 z) :
    ∃ w : A, q (w^121) = 1 ∧ q (w^11) ≠ 1 ∧ q (w^11) = q z := by
  obtain ⟨w,e⟩ := lift
  refine ⟨w,?_,by rw [e]; exact ne,e⟩
  change q (w^(11*11)) = 1
  rw [pow_mul,map_pow,e,← map_pow,kill]
#print axioms secondFB

theorem primaryFB (q : A →* B) (z : A) (k : ℕ)
    (kill : q (z^(11^k)) = 1) (ne : q z ≠ 1) :
    ∃ w : A, q (w^11) = 1 ∧ q w ≠ 1 := by
  induction k with
  | zero => exact (ne (by simpa using kill)).elim
  | succ k ih =>
    by_cases h : q (z^(11^k)) = 1
    · exact ih h
    exact ⟨z^(11^k),by rw [← pow_mul,← pow_succ]; exact kill,h⟩
#print axioms primaryFB

theorem blockedFB (ab : ∀ x y : A, x*y = y*x) (q : A →* B)
    (no : ¬ ∃ z : A, q (z^11) = 1 ∧ ¬ solublePR q 11 z) (z : A) :
    solublePR q 121 (z^11) ↔ solublePR q 11 z := by
  constructor
  · intro h
    by_contra bad
    exact no (nextPL ab q 11 z bad h)
  rintro ⟨w,e⟩
  refine ⟨w,?_⟩
  change q (w^(11*11)) = q (z^11)
  rw [pow_mul,map_pow,e,← map_pow]
#print axioms blockedFB

end Algebra

theorem cancelFB {C : Type*} [Category C] {U V : C}
    (e : U ≅ V) (a : U ⟶ U) (b : V ⟶ V) (h : a ≫ e.hom = e.hom ≫ b) :
    a = 𝟙 _ ↔ b = 𝟙 _ := by
  constructor
  · intro ha
    apply (cancel_epi e.hom).mp
    rw [← h,ha,Category.id_comp,Category.comp_id]
  intro hb
  apply (cancel_mono e.hom).mp
  rw [h,hb,Category.comp_id,Category.id_comp]
#print axioms cancelFB

section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E]

local notation "Obj" => AdmissibleOnly T E

def stepFB (d : Change J T E) (x : Index K) (S : Set Obj) : Set Obj :=
  {Y | ∀
    (b c : 𝟙 (Y.val.obj (d.val.obj x)) ⟶ 𝟙 (Y.val.obj (d.val.obj x))),
    b ≫ c = 𝟙 _ → c ≫ b = 𝟙 _ →
    (∀ (X : Obj) (f : X ⟶ Y), X ∈ S →
      f.hom.app (d.val.obj x) ◁ b = 𝟙 _) →
    (∀ (X : Obj) (f : Y ⟶ X), X ∈ S →
      b ▷ f.hom.app (d.val.obj x) = 𝟙 _) → b = 𝟙 _}
#print axioms stepFB

def completeFB (d : Change J T E) : Prop :=
  ∀ (x : Index K) (S : Set Obj), stepFB d x S ⊆ S → ∀ Y : Obj, Y ∈ S
#print axioms completeFB

theorem fromDuplexFB (d : Change J T E) (ok : completeDX d) : completeFB d := by
  intro x S close
  exact ok S (fun Y h => close (h x))
#print axioms fromDuplexFB

theorem blindFB (d : Change J T E) : ¬ completeFB d ↔
    ∃ (x : Index K) (B : Set Obj), B.Nonempty ∧ ∀ Y ∈ B, Y ∉ stepFB d x Bᶜ := by
  constructor
  · intro bad
    by_contra no
    apply bad
    intro x S h Y
    by_contra hy
    apply no
    refine ⟨x,Sᶜ,⟨Y,hy⟩,?_⟩
    rw [compl_compl]
    exact fun _ hb hit => hb (h hit)
  rintro ⟨x,B,⟨Y,hy⟩,miss⟩ full
  have sub : stepFB d x Bᶜ ⊆ Bᶜ := fun X hx hb => miss X hb hx
  exact full x Bᶜ sub Y hy
#print axioms blindFB

theorem pullFB (d : Change J T E) (ok : completeFB d) :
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
  refine ok x {Y | b Y = 𝟙 _} ?_ W
  intro Y test
  refine test (b Y) ((z.inv.as.app Y).hom.as.app x) ?_ ?_ ?_ ?_
  · exact congrArg (fun a => (a.as.app Y).hom.as.app x) z.hom_inv_id
  · exact congrArg (fun a => (a.as.app Y).hom.as.app x) z.inv_hom_id
  · intro X f zero
    change b X = 𝟙 _ at zero
    apply (both X Y f).mpr
    rw [zero,Bicategory.id_whiskerRight]
  intro X f zero
  change b X = 𝟙 _ at zero
  apply (both Y X f).mp
  rw [zero]
  apply Bicategory.whiskerLeft_id
#print axioms pullFB

end Sites

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

def windowsFB (i j : ℕ) : Prop :=
  ∀ s, i ≤ s → s+4 ≤ j → completeFB (prefix158 (site158 f) s (s+4) (by omega))
#print axioms windowsFB

theorem extendFB (run : windowsFB f i j) {a b : ℕ} (lo : i ≤ a) (hi : b ≤ j)
    (len : a+4 ≤ b) : completeFB (prefix158 (site158 f) a b (by omega)) := by
  obtain ⟨s,rfl⟩ : ∃ s, b = s+4 := ⟨b-4,by omega⟩
  obtain ⟨p⟩ := (generated158 s (s+4)).mpr (by omega)
  have eq := extend158 (site158 f) p (show a ≤ s by omega)
  rw [normal158] at eq
  rw [← eq]
  intro x
  exact run s (by omega) hi ((prefix158 (site158 f) a s (by omega)).val.obj x)
#print axioms extendFB

theorem ruleFB (run : windowsFB f i j) : rulePB hc f i j := by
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
    criterion193.mpr (reverse193 w (transfer193 hc _ (pullFB _ (extendFB f run lo hi len))))
  obtain ⟨g,u,v,y,_,_,co⟩ := pair
  obtain ⟨_,_,eq⟩ := arithmetic192 hc f p q s t h g u v y co
  exact (exact190 hc f p q s t).mpr ((identity190 hc f p q s t).mpr eq)
#print axioms ruleFB

theorem jointFB (run : windowsFB f i j) {a b : ℕ} (lo : i ≤ a) (hi : b ≤ j)
    (e : a ≤ b) (x : Br a b) : joint199 hc f e x = ⊥ :=
  (allRoots199 hc f).mp ((exactPP hc f).mp (ruleFB hc f run)) lo hi e x
#print axioms jointFB

theorem failureFB (bad : ¬ rulePB hc f i j) :
    ∃ s, i ≤ s ∧ s+4 ≤ j ∧
      ∃ (x : Index (K s)) (B : Set (AdmissibleOnly (J (s+4)) E)), B.Nonempty ∧
        ∀ Y ∈ B, Y ∉ stepFB (prefix158 (site158 f) s (s+4) (by omega)) x Bᶜ := by
  by_contra no
  apply bad
  apply ruleFB hc f
  intro s lo hi
  by_contra miss
  exact no ⟨s,lo,hi,(blindFB _).mp miss⟩
#print axioms failureFB

local notation "Obs" => Sample209 hc f i j

local notation "Joint" => joint199

theorem residualFB (x : Obs) (no : ¬ visiblePL hc f x 11)
    (z : Joint hc f x.le x.root) (k : ℕ)
    (kill : baseH hc f x (z^(11^k)) = 1) (ne : baseH hc f x z ≠ 1) :
    ∃ w : Joint hc f x.le x.root,
      baseH hc f x (w^121) = 1 ∧ baseH hc f x (w^11) ≠ 1 := by
  obtain ⟨u,h,n⟩ := primaryFB _ z k kill ne
  have lift : solublePR (baseH hc f x) 11 u := by
    by_contra bad
    exact no ⟨u,h,bad⟩
  obtain ⟨w,a,b,_⟩ := secondFB _ u h n lift
  exact ⟨w,a,b⟩
#print axioms residualFB

theorem signalFB (x : Obs)
    (clean : ∀ w : Joint hc f x.le x.root,
      baseH hc f x (w^121) = 1 → baseH hc f x (w^11) = 1) :
    visiblePL hc f x 11 ↔ ∃ (z : Joint hc f x.le x.root) (k : ℕ),
      baseH hc f x (z^(11^k)) = 1 ∧ baseH hc f x z ≠ 1 := by
  constructor
  · rintro ⟨z,h,bad⟩
    refine ⟨z,1,by simpa using h,?_⟩
    intro e
    exact bad ⟨1,by rw [one_pow,map_one,e]⟩
  rintro ⟨z,k,h,ne⟩
  by_contra no
  obtain ⟨w,a,b⟩ := residualFB hc f x no z k h ne
  exact b (clean w a)
#print axioms signalFB

theorem rootsFB (x : Obs) (no : ¬ visiblePL hc f x 11) :
    exposedPL hc f x ↔ ∃ a b z : Joint hc f x.le x.root,
      pairedPT hc f x a b ∧ baseH hc f x (z^11) = baseH hc f x (b/a) ∧
      ¬ solublePR (baseH hc f x) 11 z := by
  constructor
  · rintro ⟨a,b,h,⟨z,e⟩,stop⟩
    refine ⟨a,b,z,h,e,?_⟩
    intro lift
    obtain ⟨w,hw⟩ := (blockedFB (commH hc f x) (baseH hc f x) no z).mpr lift
    exact stop ⟨w,hw.trans e⟩
  rintro ⟨a,b,z,h,e,stop⟩
  refine ⟨a,b,h,⟨z,e⟩,?_⟩
  rintro ⟨w,hw⟩
  exact stop ((blockedFB (commH hc f x) (baseH hc f x) no z).mp ⟨w,hw.trans e.symm⟩)
#print axioms rootsFB

theorem compareFB (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m p q r : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m) (d : Br m x.t)
    (u : Br x.s p) (v : Br p q) (y : Br q r) (w : Br r x.t)
    (z : Br (x.s+1) k) (t : Br (x.s+1) p)
    (g h : Joint hc f x.le x.root)
    (outer : markSX hc f x (.tip x.s) z (.fork b c) d =
      markSX hc f x (.tip x.s) t (.fork v y) w * (g*h))
    (left : markSX hc f x (.tip x.s) (.fork z b) c d =
      markSX hc f x (.tip x.s) (.fork t v) y w * g)
    (right : markSX hc f x (.tip x.s) z b (.fork c d) =
      markSX hc f x (.tip x.s) t v (.fork y w) * h) :
    markSX hc f x a b c d = markSX hc f x u v y w :=
  offsetFB (commH hc f x) (coneSX hc f x low a b c d z)
    (coneSX hc f x low u v y w t) g h outer left right
#print axioms compareFB

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeFiber
