import KUOS.Architecture.DependentOriginationEtaPrimeObjects

/-! Cyclic observations of cut differences and descent along covering cones.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeCycle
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

section Cones
variable {L : Type u} [Category.{u} L] {T : GrothendieckTopology L}

def coneRC (T : GrothendieckTopology L) : Prop :=
  principalDS T ∧ ∃ (t : L) (l : ∀ y : L, y ⟶ t),
    (∀ {a b : L} (g : a ⟶ b), g ≫ l b = l a) ∧
    (∀ y, Mono (l y)) ∧
    ∀ y, Sieve.generate (Presieve.ofArrows (fun _ : Unit => y) (fun _ => l y)) ∈ T t
#print axioms coneRC

abbrev fixedRC (A : Cat.{u,u}) : Pseudofunctor (Index L) Cat.{u,u} :=
  fixedDiagram (C := Lᵒᵖ) A
#print axioms fixedRC

theorem allowedRC (pr : principalDS T) (thin : ∀ a b : L, Subsingleton (a ⟶ b)) (A : Cat.{u,u}) : admissible (fixedRC A) T := by
  intro Z
  apply Pseudofunctor.IsStack.of_isStackFor
  intro x S h
  obtain ⟨y,f,rfl⟩ := pr x S h
  letI : Mono f := ⟨by intros; exact (thin _ _).elim _ _⟩
  apply (monoTest _ f).mpr
  exact (densityPre (Bicategory.Equivalence.id A) Z).isEquivalence_functor
#print axioms allowedRC

variable {t : L} (l : ∀ y : L, y ⟶ t)
    (nat : ∀ {a b : L} (g : a ⟶ b), g ≫ l b = l a)

def legRC (X : Index L) : X ⟶ LocallyDiscrete.mk (op (op t)) :=
  (l X.as.unop.unop).op.op.toLoc
#print axioms legRC

include nat in
theorem legCompRC {X Y : Index L} (f : X ⟶ Y) :
    f ≫ legRC l Y = legRC l X :=
  congrArg (fun g : X.as.unop.unop ⟶ t => g.op.op.toLoc) (nat f.as.unop.unop)
#print axioms legCompRC

def unitRC (coh : ∀ {a b : L} (g : a ⟶ b), g ≫ l b = l a) (F : Pseudofunctor (Index L) Cat.{u,u}) : F ⟶ fixedRC (F.obj ⟨op (op t)⟩) where
  app X := F.map (legRC l X)
  naturality {X Y} f := (F.mapComp' f (legRC l Y) (legRC l X) (legCompRC l coh f)).symm
  naturality_naturality {X Y f g} m := by
    have e := LocallyDiscrete.eq_of_hom m
    subst g
    have k : m = 𝟙 f := Subsingleton.elim _ _
    subst m
    simp
  naturality_id X := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    change (F.mapComp' (𝟙 X) (legRC l X) (legRC l X) (Category.id_comp _)).inv.toNatTrans.app x ≫ 𝟙 _ =
      (F.map (legRC l X)).toFunctor.map ((F.mapId X).hom.toNatTrans.app x) ≫ 𝟙 _ ≫ 𝟙 _
    rw [F.mapComp'_id_comp_inv]
    simp
  naturality_comp {X Y Z} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    have e := congrArg (fun m => m.toNatTrans.app x)
      (F.mapComp'₀₂₃_inv f g (legRC l Z) (f ≫ g) (legRC l Y) (legRC l X)
        rfl (legCompRC l coh g) (legCompRC l coh (f ≫ g)))
    rw [F.mapComp'_eq_mapComp] at e
    simpa [fixedRC,fixedDiagram] using e

#print axioms unitRC

def constantRC (L : Type u) [Category.{u} L] (A : Cat.{u,u}) (z : A) :
    fixedRC (L := L) (Cat.of (Discrete PUnit.{u+1})) ⟶ fixedRC A where
  app _ := ((Functor.const (Discrete PUnit.{u+1})).obj z).toCatHom
  naturality _ := Iso.refl _
  naturality_naturality := by intros; simp [fixedDiagram]
  naturality_id := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]
  naturality_comp := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]
#print axioms constantRC

include nat in
theorem constantEquivRC (mono : ∀ y, Mono (l y))
    (covers : ∀ y, Sieve.generate (Presieve.ofArrows (fun _ : Unit => y) (fun _ => l y)) ∈ T t)
    (Y : AdmissibleOnly T Cat.{u,u}) :
    Nonempty (Bicategory.Equivalence Y.val (fixedRC (Y.val.obj ⟨op (op t)⟩))) := by
  refine ⟨promote (unitRC l nat Y.val) ?_⟩
  intro x
  let a := l x.as.unop.unop
  letI : Mono a := mono _
  let f := Y.val.map (legRC l x)
  have h (Z : Cat.{u,u}) : (Bicategory.precomp Z f).IsEquivalence := by
    let F := targetLegs Y.val Z
    letI : F.IsStack T := Y.property Z
    exact (monoTest F a).mp (F.isStackFor' _ (covers _))
  obtain ⟨r,⟨e⟩⟩ := identityOfPrecomp f (h _)
  let q := liftEquiv f r e (h _)
  let t := CategoryTheory.Equivalence.mk f.toFunctor r.toFunctor
    (Cat.Hom.toNatIso q.unit) (Cat.Hom.toNatIso q.counit)
  exact t.isEquivalence_functor
#print axioms constantEquivRC

theorem chainRC {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
    (d : Change J T Cat.{u,u}) (run : coneRC T) : retract196 d := by
  obtain ⟨pr,t,l,coh,mono,cov⟩ := run
  have thin : ∀ a b : L, Subsingleton (a ⟶ b) := by
    intro a b
    letI := mono b
    exact ⟨fun g k => (cancel_mono (l b)).mp ((coh g).trans (coh k).symm)⟩
  intro Y x
  let a := (d.val.obj x).as.unop.unop
  refine ⟨PUnit.{u+1},fun _ => a,fun _ => 𝟙 a,?_,?_⟩
  · have top : Sieve.generate (Presieve.ofArrows (fun _ : PUnit.{u+1} => a) (fun _ => 𝟙 a)) = ⊤ :=
      Sieve.id_mem_iff_eq_top.mp (Sieve.le_generate _ _ _ (Presieve.ofArrows.mk PUnit.unit))
    rw [top]
    exact T.top_mem _
  intro i y
  obtain ⟨e⟩ := constantEquivRC l coh mono cov Y
  let X : AdmissibleOnly T Cat.{u,u} :=
    ⟨fixedRC (Cat.of (Discrete PUnit.{u+1})),allowedRC pr thin _⟩
  let j := d.val.obj x
  let t := (Y.val.map (𝟙 a).op.op.toLoc).toFunctor.obj y
  let z := (e.hom.app j).toFunctor.obj t
  let f : X ⟶ Y := InducedBicategory.mkHom (constantRC L _ z ≫ e.inv)
  let q : 𝟙 (Y.val.obj j) ≅ e.hom.app j ≫ e.inv.app j :=
    ⟨e.unit.hom.as.app j,e.unit.inv.as.app j,
      congrArg (fun m => m.as.app j) e.unit.hom_inv_id,
      congrArg (fun m => m.as.app j) e.unit.inv_hom_id⟩
  let u := (Cat.Hom.toNatIso q).app t
  refine ⟨X,f,Discrete.mk PUnit.unit,?_,u.hom,u.inv,u.hom_inv_id⟩
  intro k
  constructor
  intro m n
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext b
  exact (show ∀ (a c : (show Discrete PUnit.{u+1} from b) ⟶ (show Discrete PUnit.{u+1} from b)), a = c
    from fun _ _ => Subsingleton.elim _ _) _ _
#print axioms chainRC


theorem rankRC {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
    (d : Change J T Cat.{u,u}) (run : coneRC T) : rankRK d :=
  basicRK d (point196 d (chainRC d run))
#print axioms rankRC
end Cones

section Flags
open KUOS.Architecture.C60StrictPolarReal KUOS.Architecture.C60PolarEquivariance
open KUOS.Architecture.C60PolarDoubleCover KUOS.Architecture.C60PoleExchange

/-- The six edge families with their local signed phase charts. -/
abbrev FlagsRC := Fin 6 × Cover
#print axioms FlagsRC

def edgeRC (i : Fin 6) (p : Fin 5) : OrigEdge :=
  match i with
  | 0 => .northSpoke p
  | 1 => .southSpoke p
  | 2 => .upperRing p
  | 3 => .lowerRing p
  | 4 => .crossAligned p
  | 5 => .crossShifted p
#print axioms edgeRC

def labelRC (a : FlagsRC) : OrigEdge × C60FourImage :=
  (edgeRC a.1 (act a.2.base 0),imageOf a.2)
#print axioms labelRC

theorem faithfulRC : Function.Injective labelRC := by
  have edge : ∀ (i j : Fin 6) (p q : Fin 5),
      edgeRC i p = edgeRC j q → i = j ∧ p = q := by decide +kernel
  have state : ∀ g h : Cover, act g.base 0 = act h.base 0 →
      imageOf g = imageOf h → g = h := by decide +kernel
  rintro ⟨i,g⟩ ⟨j,h⟩ eq
  obtain ⟨left,right⟩ := Prod.mk.inj eq
  obtain ⟨rfl,phase⟩ := edge i j _ _ left
  exact congrArg (Prod.mk i) (state g h phase right)
#print axioms faithfulRC

def actionRC : Cover →* Equiv.Perm FlagsRC where
  toFun g := {
    toFun := fun a => (a.1,g*a.2)
    invFun := fun a => (a.1,g⁻¹*a.2)
    left_inv := by intro a; simp
    right_inv := by intro a; simp }
  map_one' := by ext a <;> simp
  map_mul' := by
    intro g h
    apply Equiv.ext
    intro a
    exact Prod.ext rfl (mul_assoc g h a.2)
#print axioms actionRC

theorem transportRC (g : Cover) (a : FlagsRC) :
    labelRC (actionRC g a) =
      (edgeRC a.1 (act g.base (act a.2.base 0)),rotate g (labelRC a).2) := by
  change (edgeRC a.1 (act (g.base*a.2.base) 0),imageOf (g*a.2)) = _
  rw [actionLaw,imageEquivariant]
  rfl
#print axioms transportRC

theorem sizeRC : Nat.card FlagsRC = 120 := by
  rw [Nat.card_prod,Nat.card_eq_fintype_card,Nat.card_eq_fintype_card,Fintype.card_fin,
    KUOS.Architecture.C60PolarDoubleCover.size]
#print axioms sizeRC

theorem fixedRC120 (a : FlagsRC) : Nat.card (fixedOG actionRC a) = 120 := by
  have all : fixedOG actionRC a = Set.univ := by
    apply Set.eq_univ_of_forall
    intro b g h
    have eq : g*a.2 = a.2 := congrArg Prod.snd h
    have eg : g = 1 := mul_right_cancel (eq.trans (one_mul a.2).symm)
    rw [eg,map_one]
    rfl
  rw [all,Nat.card_congr (Equiv.Set.univ FlagsRC),sizeRC]
#print axioms fixedRC120

theorem windowRC (a : FlagsRC) : windowOG Cover 120 := by
  refine ⟨FlagsRC,actionRC,a,?_,inferInstance,(fixedRC120 a).le⟩
  intro g h e
  have t := e 1
  rw [map_one] at t
  exact mul_right_cancel (show g*a.2 = h*a.2 from congrArg Prod.snd t)
#print axioms windowRC

theorem exponentRC (z : Cover) (h : centralCT z) : z^2 = 1 := by
  have test : ∀ w : Cover, w*step = step*w → w*turn = turn*w → w^2 = 1 := by decide +kernel
  exact test z (h step) (h turn)
#print axioms exponentRC
end Flags

section Dihedral
open KUOS.Architecture.C60PoleExchange KUOS.Architecture.C60PolarDoubleCover
variable {G H : Type*} [Group G] [Group H]

def separateRC (G H : Type*) [Group G] [Group H] : Prop :=
  ∀ a : G, (∀ q : G →* H, Function.Surjective q → q a = 1) → a = 1
#print axioms separateRC

theorem ontoRC (q : G →* H) (sur : Function.Surjective q)
    (z : G) (c : centralCT z) : centralCT (q z) := by
  intro y
  obtain ⟨x,rfl⟩ := sur y
  rw [← map_mul,← map_mul,c x]
#print axioms ontoRC

theorem doubleRC (sep : separateRC G Cover) (z : G) (c : centralCT z) : z^2 = 1 := by
  apply sep
  intro q h
  rw [map_pow]
  exact exponentRC _ (ontoRC q h z c)
#print axioms doubleRC

theorem singleRC (sep : separateRC G D5) (z : G) (c : centralCT z) : z = 1 := by
  have check : ∀ w : D5, w*S = S*w → w*Y = Y*w → w = 1 := by decide +kernel
  apply sep
  intro q h
  exact check _ (ontoRC q h z c S) (ontoRC q h z c Y)
#print axioms singleRC

theorem signRC : ¬ separateRC Cover D5 := by
  intro sep
  have h : centralCT KUOS.Architecture.C60PolarDoubleCover.central := by
    unfold centralCT
    decide +kernel
  exact (show KUOS.Architecture.C60PolarDoubleCover.central ≠ 1 by decide +kernel)
    (singleRC sep _ h)
#print axioms signRC
end Dihedral

section Rotation
variable {G : Type*} [Group G]

def cycleRC (G : Type*) [Group G] : (G × G × G) →* (G × G × G) where
  toFun v := (v.2.1,v.2.2,v.1)
  map_one' := rfl
  map_mul' _ _ := rfl
#print axioms cycleRC

theorem threeRC (v : G × G × G) : cycleRC G (cycleRC G (cycleRC G v)) = v := rfl
#print axioms threeRC

def hullRC (v : G × G × G) : Subgroup (G × G × G) :=
  Subgroup.closure {v,cycleRC G v,cycleRC G (cycleRC G v)}
#print axioms hullRC

theorem closedRC (v : G × G × G) :
    hullRC v ≤ (hullRC v).comap (cycleRC G) := by
  unfold hullRC
  apply (Subgroup.closure_le _).mpr
  intro a h
  change cycleRC G a ∈ hullRC v
  apply Subgroup.subset_closure
  simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at h ⊢
  rcases h with h|h|h
  · exact Or.inr (Or.inl (congrArg (cycleRC G) h))
  · exact Or.inr (Or.inr (congrArg (cycleRC G) h))
  · exact Or.inl ((congrArg (cycleRC G) h).trans (threeRC v))
#print axioms closedRC

def shiftRC (v : G × G × G) : hullRC v →* hullRC v where
  toFun a := ⟨cycleRC G a.val,closedRC v a.property⟩
  map_one' := rfl
  map_mul' _ _ := rfl
#print axioms shiftRC

def startRC (v : G × G × G) : hullRC v :=
  ⟨v,Subgroup.subset_closure (Or.inl rfl)⟩
#print axioms startRC

def firstRC (χ : charsR G 11) (v : G × G × G) : charsR (hullRC v) 11 :=
  ⟨fun a => χ.val a.val.1, fun a b => χ.property a.val.1 b.val.1⟩
#print axioms firstRC

def readingsRC (χ : charsR G 11) (v : G × G × G) (a : hullRC v) :=
  (χ.val a.val.1,χ.val a.val.2.1,χ.val a.val.2.2)
#print axioms readingsRC

theorem stableRC (χ : charsR G 11) (v : G × G × G)
    (code : (ZMod 11 × ZMod 11 × ZMod 11) → FlagsRC)
    (sep : Set.InjOn code (Set.range (readingsRC χ v))) :
    ∀ a, (firstRC χ v).val a = 0 → (firstRC χ v).val (shiftRC v a) = 0 := by
  have lift (a b : hullRC v) (h : code (readingsRC χ v a) = code (readingsRC χ v b)) :
      readingsRC χ v a = readingsRC χ v b :=
    sep (Set.mem_range_self a) (Set.mem_range_self b) h
  apply gridOG _ _ (fun a => code (readingsRC χ v a)) (by rw [sizeRC]; decide)
  · intro a b h
    exact congrArg (fun t : ZMod 11 × ZMod 11 × ZMod 11 => code (t.2.1,t.2.2,t.1)) (lift a b h)
  exact fun a b h => congrArg Prod.fst (lift a b h)
#print axioms stableRC

theorem equalRC (χ : charsR G 11) (v : G × G × G)
    (code : (ZMod 11 × ZMod 11 × ZMod 11) → FlagsRC)
    (sep : Set.InjOn code (Set.range (readingsRC χ v))) :
    χ.val v.1 = χ.val v.2.1 ∧ χ.val v.2.1 = χ.val v.2.2 := by
  obtain ⟨r,h⟩ := scaleSV _ _ (stableRC χ v code sep)
  let a := startRC v
  exact cycleTD _ _ _ r (h a).symm (h (shiftRC v a)).symm
    (h (shiftRC v (shiftRC v a))).symm
#print axioms equalRC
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


theorem ruleRC (sites : ∀ s, i ≤ s → s+4 ≤ j →
    coneRC (J (s+4)) ∨ WellFounded (properOG (K (s+4)))) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  rcases sites s lo hi with h|h
  · exact rankRC _ h
  · exact wfRankOG _ h _
#print axioms ruleRC

def probesRC (x : Obs) (H : Type) [Group H] : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, separateRC (CategoryTheory.Aut (F.toFunctor.obj (s i))) H
#print axioms probesRC

theorem signedRC (x : Obs) (h : probesRC hc f x KUOS.Architecture.C60PolarDoubleCover.Cover) :
    orderOf (value209 hc f x) ∣ 2 := by
  obtain ⟨I,s,span,sep⟩ := h
  apply boundSV _ s span
  intro i
  exact doubleRC (sep i) _ (pointTD hc f x _ (s i))
#print axioms signedRC

theorem probeRuleRC (run : ∀ x : Obs, probesRC hc f x KUOS.Architecture.C60PoleExchange.D5) :
    rulePB hc f i j := by
  apply (exactPP hc f).mpr
  apply (observe209 hc f).mpr
  intro x
  obtain ⟨I,s,span,sep⟩ := run x
  apply detectDS _ s span
  intro i
  exact singleRC (sep i) _ (pointTD hc f x _ (s i))
#print axioms probeRuleRC

local notation "Br" => DependentOriginationEtaV158.Bracket
def differencesRC (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t) : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root :=
    let A := DependentOriginationEtaV158.Bracket.fork (.fork a b) c
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let B := DependentOriginationEtaV158.Bracket.fork (.fork c d) u
    (markSX hc f x a b c (.fork d Z) / markSX hc f x (.fork a b) c d Z,
     markSX hc f x A d u (.fork v w) / markSX hc f x (.fork A d) u v w,
     markSX hc f x a (.fork b B) v w / markSX hc f x a b (.fork B v) w)
#print axioms differencesRC
theorem recutRC (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t) :
    let A := DependentOriginationEtaV158.Bracket.fork (.fork a b) c
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let B := DependentOriginationEtaV158.Bracket.fork (.fork c d) u
    cycleRC _ (differencesRC hc f x a b c d u v w) =
      (markSX hc f x A d (.fork u v) w / markSX hc f x A (.fork d u) v w,
       markSX hc f x (.fork a b) B v w / markSX hc f x a b B (.fork v w),
       markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z) := by
  intro A Z B
  obtain ⟨h₀,h₁,h₂⟩ := cutsTD hc f x low a b c d u v w
  exact Prod.ext h₁ (Prod.ext h₂ h₀)
#print axioms recutRC

theorem distributedRC (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (code : (ZMod 11 × ZMod 11 × ZMod 11) → FlagsRC)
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
    ¬ Set.InjOn code (Set.range (readingsRC χ V)) := by
  intro V t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345 guards ha hb hd sep
  let r := shiftRC V
  let z := startRC V
  exact excludeOG (firstRC χ V) r (stableRC χ V code sep) z (r z) (r (r z))
    rfl rfl (Subtype.ext (threeRC V)) t013 t023 t014 t024 t034 t015 t025 t035 t045
    guards ha hb hd
#print axioms distributedRC
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeCycle