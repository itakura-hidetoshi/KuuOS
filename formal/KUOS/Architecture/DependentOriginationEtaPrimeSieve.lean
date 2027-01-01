import KUOS.Architecture.DependentOriginationEtaPrimeDescentSites

/-! Joint descent, cyclic transport and orders on a generating family.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeSieve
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
section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

theorem memberSV (x : L) (hx : pointDS T x) {z : L} (S : Sieve z) (cov : S ∈ T z)
    (a : x ⟶ z) : S a := by
  have h := Sieve.id_mem_iff_eq_top.mpr (hx _ (T.pullback_stable a cov))
  change S (𝟙 x ≫ a) at h
  rwa [Category.id_comp] at h
#print axioms memberSV

theorem cancelSV {C : Type u} [Category.{u} C] {a b c : C}
    {d : b ⟶ c} {r : c ⟶ b} (right : d ≫ r = 𝟙 b)
    {f g : a ⟶ b} (join : f ≫ d = g ≫ d) : f = g := by
  have h : (f ≫ d) ≫ r = (g ≫ d) ≫ r := congrArg (fun l => l ≫ r) join
  rwa [Category.assoc,Category.assoc,right,Category.comp_id,Category.comp_id] at h
#print axioms cancelSV

theorem glueSV (x : L) (hx : pointDS T x) (Z : Cat.{u,u})
    {z : L} (S : Sieve z) (cov : S ∈ T z) :
    glue (compareCover (targetLegs (rep (op (op x))) Z) S) := by
  let X := op (op x)
  let B := op (op z)
  let F := targetLegs (rep X) Z
  let C := compareCover F S
  let idx (a : X ⟶ B) : S.arrows.category :=
    ⟨Over.mk a.unop.unop,memberSV T x hx S cov a.unop.unop⟩
  intro A D m
  let P : (X ⟶ B) → Type u := fun a =>
    A.toFunctor.obj (Discrete.mk a) ⟶ D.toFunctor.obj (Discrete.mk a)
  let readAt (a : X ⟶ B) : P (𝟙 X ≫ a) :=
    (m.hom (idx a)).toNatTrans.app (Discrete.mk (𝟙 X))
  have pick (a : X ⟶ B) : ∃ t : P a, ∀ f : A ⟶ D,
      f.toNatTrans.app (Discrete.mk a) = t ↔
      f.toNatTrans.app (Discrete.mk (𝟙 X ≫ a)) = readAt a := by
    generalize readAt a = v
    revert v
    rw [Category.id_comp]
    exact fun v => ⟨v,fun _ => Iff.rfl⟩
  let f : A ⟶ D := NatTrans.toCatHom₂
    (Discrete.natTrans (I := X ⟶ B) (F := A.toFunctor) (G := D.toFunctor)
      (fun a => Classical.choose (pick a.as)))
  have good (a : X ⟶ B) :
      ((C.map f).hom (idx a)).toNatTrans.app (Discrete.mk (𝟙 X)) =
      (m.hom (idx a)).toNatTrans.app (Discrete.mk (𝟙 X)) :=
    (Classical.choose_spec (pick a) f).mp rfl
  refine ⟨f,?_,?_⟩
  · apply Pseudofunctor.DescentData.hom_ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext b
    let p : x ⟶ i.obj.left := b.as.unop.unop
    let q := p ≫ i.obj.hom
    let j := idx q.op.op
    have e : 𝟙 x ≫ j.obj.hom = q := Category.id_comp q
    have h := (C.map f).comm q (i₁ := i) (i₂ := j) p (𝟙 x) rfl e
    have k := m.comm q (i₁ := i) (i₂ := j) p (𝟙 x) rfl e
    have t := congrArg (fun v => v.toNatTrans.app (Discrete.mk (𝟙 X))) h
    have w := congrArg (fun v => v.toNatTrans.app (Discrete.mk (𝟙 X))) k

    have eq := good q.op.op
    change ((C.map f).hom j).toNatTrans.app (Discrete.mk (𝟙 X)) =
      (m.hom j).toNatTrans.app (Discrete.mk (𝟙 X)) at eq
    have aux : ((C.map f).hom i).toNatTrans.app (Discrete.mk (𝟙 X ≫ p.op.op)) =
        (m.hom i).toNatTrans.app (Discrete.mk (𝟙 X ≫ p.op.op)) := by
      let d := (C.obj D).hom q (i₁ := i) (i₂ := j) p (𝟙 x) rfl e
      let c := (C.obj A).hom q (i₁ := i) (i₂ := j) p (𝟙 x) rfl e
      let rev := (C.obj D).hom q (i₁ := j) (i₂ := i) (𝟙 x) p e rfl
      have right : d ≫ rev = 𝟙 _ := by
        refine Eq.trans ?_ ((C.obj D).hom_self q (i := i) p rfl)
        apply (C.obj D).hom_comp
      let idX := Discrete.mk (𝟙 X)
      have right' : d.toNatTrans.app idX ≫ rev.toNatTrans.app idX = 𝟙 _ :=
        congrArg (fun v => v.toNatTrans.app idX) right
      have eq' : ((C.map f).hom j).toNatTrans.app (Discrete.mk (𝟙 X ≫ 𝟙 X)) =
          (m.hom j).toNatTrans.app (Discrete.mk (𝟙 X ≫ 𝟙 X)) := by
        rw [Category.id_comp]
        exact eq
      have mid := congrArg (fun l => c.toNatTrans.app idX ≫ l) eq'
      suffices join : ((C.map f).hom i).toNatTrans.app (Discrete.mk (𝟙 X ≫ p.op.op)) ≫
          d.toNatTrans.app idX =
          (m.hom i).toNatTrans.app (Discrete.mk (𝟙 X ≫ p.op.op)) ≫ d.toNatTrans.app idX by
        exact cancelSV right' join
      exact t.trans (mid.trans w.symm)
    rw [Category.id_comp] at aux
    exact aux
  · intro g hg
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    apply (Classical.choose_spec (pick a.as) g).mpr
    exact congrArg (fun v => (v.hom (idx a.as)).toNatTrans.app (Discrete.mk (𝟙 X))) hg
#print axioms glueSV

variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}

def objectsSV : Prop :=
  ∀ x : L, pointDS T x → ∀ Z : Cat.{u,u}, effective T (targetLegs (rep (op (op x))) Z)
#print axioms objectsSV

theorem pointSV (obj : objectsSV T) (x : L) (h : pointDS T x) :
    admissible (rep (op (op x))) T := by
  intro Z
  apply (descentIff _ _).mpr
  refine ⟨?_,(splitIntermediate _ _).mpr ⟨obj x h Z,?_⟩⟩
  · intro y hy
    apply (emptyHomIff ((rep (op (op x))).obj ⟨op (op y)⟩)).mpr _ Z
    change IsEmpty (Discrete (op (op x) ⟶ op (op y)))
    exact ⟨fun a => memberSV T x h ⊥ hy a.as.unop.unop⟩
  exact fun _ S cov _ _ => glueSV T x h Z S cov
#print axioms pointSV

theorem descentSV (obj : objectsSV T)
    (R : L → L → Prop) (wf : WellFounded R)
    (down : ∀ z : L, ∀ S : Sieve z, S ∈ T z → S ≠ ⊤ →
      ∀ {y : L} (g : y ⟶ z), S g → R y z) (d : Change J T Cat.{u,u}) : rankRK d := by
  apply rankTD
  refine ⟨R,?_,fun _ => wf.apply _⟩
  intro z bad
  have miss : ¬ pointDS T z := fun h => bad (pointSV T obj z h)
  unfold pointDS at miss
  push Not at miss
  obtain ⟨S,cov,ne⟩ := miss
  exact ⟨S,cov,down z S cov ne⟩
#print axioms descentSV

theorem rankSV (sk : skeletonDS L)
    (split : ∀ (x : L) (g : x ⟶ x), ∃ f : x ⟶ x, f ≫ g = 𝟙 x)
    (obj : objectsSV T) (d : Change J T Cat.{u,u}) : rankRK d := by
  obtain ⟨m,lt⟩ := skeletonMeasureDS sk split
  exact descentSV T obj (fun y z => m y < m z) (measure m).wf
    (fun z S _ ne => lt z S ne) d
#print axioms rankSV
end Sites

section Rotation
variable {G : Type*} [Group G] (χ : charsR G 11)

theorem zeroSV : χ.val 1 = 0 := vanishC χ 1 ⟨1,by rw [one_pow]⟩
#print axioms zeroSV

theorem diffSV (a b : G) : χ.val (a/b) = χ.val a - χ.val b := by
  apply eq_sub_iff_add_eq.mpr
  rw [← χ.property,div_mul_cancel]
#print axioms diffSV

theorem powerSV (a : G) (n : ℕ) : χ.val (a^n) = (n : ZMod 11) * χ.val a := by
  induction n with
  | zero => rw [pow_zero,zeroSV,Nat.cast_zero,zero_mul]
  | succ n ih => rw [pow_succ,χ.property,ih,Nat.cast_succ,add_mul,one_mul]
#print axioms powerSV

theorem scaleSV (R : G →* G)
    (stable : ∀ a, χ.val a = 0 → χ.val (R a) = 0) :
    ∃ r : ZMod 11, ∀ a, χ.val (R a) = r * χ.val a := by
  by_cases h : ∀ a, χ.val a = 0
  · exact ⟨0,fun a => (h _).trans (zero_mul _).symm⟩
  push Not at h
  obtain ⟨b,hb⟩ := h
  have solve : ∀ u v : ZMod 11, u ≠ 0 → ∃ r : ZMod 11, r*u = v := by decide +kernel
  obtain ⟨r,hr⟩ := solve _ (χ.val (R b)) hb
  refine ⟨r,fun a => ?_⟩
  obtain ⟨k,hk⟩ := solve _ (χ.val a) hb
  have en : (k.val : ZMod 11) = k := ZMod.natCast_zmod_val _
  have t := stable (a/b^k.val) (by rw [diffSV,powerSV,en,hk,sub_self])
  rw [map_div,map_pow,diffSV,powerSV,en,sub_eq_zero] at t
  rw [t,← hr,← hk,mul_left_comm]
#print axioms scaleSV

theorem stableSV (R : G →* G) (b : G) (cyc : ∀ a : G, ∃ (n : ℕ) (w : G), a = b^n*w^11)
    (a : G) (ha : χ.val a = 0) : χ.val (R a) = 0 := by
  have read : ∀ (z w : G) (n : ℕ), χ.val (z^n*w^11) = (n : ZMod 11)*χ.val z := by
    intro z w n
    rw [χ.property,vanishC χ (w^11) ⟨w,rfl⟩,add_zero,powerSV]
  obtain ⟨n,w,e⟩ := cyc a
  rw [e,read] at ha
  rw [e,map_mul,map_pow,map_pow,read]
  have no : ∀ y z : ZMod 11, y*z = 0 → y = 0 ∨ z = 0 := by decide +kernel
  rcases no _ _ ha with zero|zero
  · rw [zero,zero_mul]
  obtain ⟨k,v,h⟩ := cyc (R b)
  rw [h,read,zero,mul_zero,mul_zero]
#print axioms stableSV

theorem failureSV :
    ∃ (R : ZMod 11 × ZMod 11 → ZMod 11 × ZMod 11) (a : ZMod 11 × ZMod 11),
      (∀ u v, R (u+v) = R u + R v) ∧ (∀ u, R (R (R u)) = u) ∧
      a.1 = 0 ∧ (R a).1 ≠ 0 ∧ ¬ ∃ r : ZMod 11, ∀ u, (R u).1 = r*u.1 := by
  refine ⟨fun u => (u.2,-u.1-u.2),(0,1),?_,?_,rfl,by decide,?_⟩
  · decide +kernel
  · decide +kernel
  · rintro ⟨r,h⟩
    have e : (1 : ZMod 11) = r*0 := h (0,1)
    exact (show (1 : ZMod 11) ≠ 0 by decide) (e.trans (mul_zero r))
#print axioms failureSV

theorem orbitSV (R : G →* G)
    (stable : ∀ a, χ.val a = 0 → χ.val (R a) = 0)
    (a b c d e g : G)
    (u : R (a/b) = c/d) (v : R (c/d) = e/g) (w : R (e/g) = a/b) :
    χ.val a - χ.val b = χ.val c - χ.val d ∧ χ.val c - χ.val d = χ.val e - χ.val g := by
  obtain ⟨r,hr⟩ := scaleSV χ R stable
  simp only [← diffSV χ]
  exact cycleTD _ _ _ r ((hr _).symm.trans (congrArg χ.val u))
    ((hr _).symm.trans (congrArg χ.val v)) ((hr _).symm.trans (congrArg χ.val w))
#print axioms orbitSV
end Rotation

section Probes
variable {A B : Cat.{u,u}} (F : A ⟶ B) {I : Type u} (s : I → A)

theorem boundSV (h : spansDS F s) (z : CategoryTheory.Aut F) {n : ℕ}
    (hlocal : ∀ i, evalCU F (s i) z ^ n = 1) : orderOf z ∣ n := by
  apply orderOf_dvd_of_pow_eq_one
  apply detectDS F s h
  intro i
  rw [map_pow,hlocal]
#print axioms boundSV

theorem noSquareSV (h : spansDS F s) (z : CategoryTheory.Aut F) {n : ℕ}
    (hlocal : ∀ i, evalCU F (s i) z ^ n = 1) (hn : ¬ 121 ∣ n) :
    ¬ 121 ∣ orderOf z := fun d => hn (dvd_trans d (boundSV F s h z hlocal))
#print axioms noSquareSV

theorem smallSV (h : spansDS F s) (z : CategoryTheory.Aut F)
    (size : ∀ i, ¬ 121 ∣ Nat.card (CategoryTheory.Aut (F.toFunctor.obj (s i))))
    (nz : orderOf z ≠ 0) (cent : ∀ i, centralCT (evalCU F (s i) z)) :
    ¬ 121 ∣ orderOf z := by
  intro d
  obtain ⟨i,y,_,e⟩ := localDS F s h z 11 1 (by decide) nz d cent
  exact size i (e ▸ orderOf_dvd_natCard y : 11^(1+1) ∣ Nat.card _)
#print axioms smallSV
theorem uniformSV (h : spansDS F s) (z : CategoryTheory.Aut F) (N : ℕ)
    (fin : ∀ i, Finite (CategoryTheory.Aut (F.toFunctor.obj (s i))))
    (size : ∀ i, Nat.card (CategoryTheory.Aut (F.toFunctor.obj (s i))) ≤ N) :
    orderOf z ≠ 0 := by
  have dvd : orderOf z ∣ Nat.factorial N := by
    apply boundSV F s h
    intro i
    letI := fin i
    apply orderOf_dvd_iff_pow_eq_one.mp
    exact dvd_trans (orderOf_dvd_natCard _) (Nat.dvd_factorial Nat.card_pos (size i))
  intro e
  rw [e,zero_dvd_iff] at dvd
  exact (Nat.factorial_pos N).ne' dvd
#print axioms uniformSV
end Probes

section Actual
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true


theorem ruleSV
    (sites : ∀ s, i ≤ s → s+4 ≤ j →
      skeletonDS (K (s+4)) ∧
      (∀ (a : K (s+4)) (g : a ⟶ a), ∃ b : a ⟶ a, b ≫ g = 𝟙 a) ∧
      objectsSV (J (s+4))) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  obtain ⟨sk,split,obj⟩ := sites s lo hi
  exact rankSV _ sk split obj _
#print axioms ruleSV

theorem rotateSV (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (R : Joint hc f x.le x.root →* Joint hc f x.le x.root)
    (stable : ∀ a, χ.val a = 0 → χ.val (R a) = 0)
    (a b c d e g : Joint hc f x.le x.root)
    (u : R (a/b) = c/d) (v : R (c/d) = e/g) (w : R (e/g) = a/b) :
    χ.val a - χ.val b = χ.val c - χ.val d ∧ χ.val c - χ.val d = χ.val e - χ.val g :=
  orbitSV χ R stable a b c d e g u v w
#print axioms rotateSV
def boundedSV (x : Obs) (p : ℕ) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _) (N : ℕ), spansDS F s ∧
    (∀ i, Finite (CategoryTheory.Aut (F.toFunctor.obj (s i)))) ∧
    (∀ i, Nat.card (CategoryTheory.Aut (F.toFunctor.obj (s i))) ≤ N) ∧
    ((∀ i, ¬ p ∣ Nat.card (CategoryTheory.Aut (F.toFunctor.obj (s i)))) ∨
     (p = 11 ∧ ¬ visiblePL hc f x 11 ∧ N < 121))
#print axioms boundedSV

theorem boundedRuleSV (run : ∀ (x : Obs) (p : ℕ), scan hc f x = x →
    requestH hc f x p → boundedSV hc f x p) : rulePB hc f i j := by
  by_contra bad
  obtain ⟨x,p,χ,h,req,_⟩ := forkCH hc f bad
  obtain ⟨I,s,N,span,fin,size,small⟩ := run x p h.1 req
  let z := value209 hc f x
  have nz := uniformSV _ s span z N fin size
  have cent := fun i => pointTD hc f x z (s i)
  rcases small with free|⟨rfl,no,lt⟩
  · obtain ⟨i,y,_,e⟩ := localDS _ s span z p 0 h.2.1 nz
      (dvd_trans (dvd_of_eq (pow_one p)) (pointF hc f x p χ h).1) cent
    letI := fin i
    have dvd := orderOf_dvd_natCard y
    rw [e,pow_one] at dvd
    exact free i dvd
  apply smallSV _ s span z _ nz cent (squareCH hc f x 11 χ h no)
  intro i d
  letI := fin i
  exact (not_le_of_gt (lt_of_le_of_lt (size i) lt)) (Nat.le_of_dvd Nat.card_pos d)
#print axioms boundedRuleSV
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeSieve