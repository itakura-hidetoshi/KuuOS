import KUOS.Architecture.DependentOriginationEtaPrimeSieve

/-! Effectivity at points and consequences for rotation and central orders.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeObjects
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

open Pseudofunctor.LocallyDiscreteOpToCat
section Descent
variable {L : Type u} [Category.{u} L]
  {F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u}}
  {I : Type u} {z : L} {Y : I → L} {f : ∀ i, Y i ⟶ z}
  (D E : F.DescentData f) (e : ∀ i, D.obj i ≅ E.obj i)
  {x : L} {Z : Cat.{u,u}} (U : F.obj ⟨op x⟩ ⥤ Z)

theorem transportOG {y : L} (g : x ⟶ y) (q : y ⟶ z) {i j : I}
    (a : y ⟶ Y i) (b : y ⟶ Y j) (ha : a ≫ f i = q) (hb : b ≫ f j = q)
    (localEq : ∀ (r : x ⟶ z) (p : x ⟶ Y i) (s : x ⟶ Y j)
      (hp : p ≫ f i = r) (hs : s ≫ f j = r),
      U.map ((F.map p.op.toLoc).toFunctor.map (e i).hom ≫ E.hom r p s hp hs) =
      U.map (D.hom r p s hp hs ≫ (F.map s.op.toLoc).toFunctor.map (e j).hom)) :
    U.map ((F.map g.op.toLoc).toFunctor.map
      ((F.map a.op.toLoc).toFunctor.map (e i).hom ≫ E.hom q a b ha hb)) =
    U.map ((F.map g.op.toLoc).toFunctor.map
      (D.hom q a b ha hb ≫ (F.map b.op.toLoc).toFunctor.map (e j).hom)) := by
  have pa : (g ≫ a) ≫ f i = g ≫ q := by rw [Category.assoc,ha]
  have pb : (g ≫ b) ≫ f j = g ≫ q := by rw [Category.assoc,hb]
  let A := F.mapComp' a.op.toLoc g.op.toLoc (g ≫ a).op.toLoc rfl
  let B := F.mapComp' b.op.toLoc g.op.toLoc (g ≫ b).op.toLoc rfl
  have left := A.inv.toNatTrans.naturality (e i).hom
  have right := B.hom.toNatTrans.naturality (e j).hom
  rw [(F.map g.op.toLoc).toFunctor.map_comp,(F.map g.op.toLoc).toFunctor.map_comp,
    map_eq_pullHom (E.hom q a b ha hb) g (g ≫ a) (g ≫ b) rfl rfl,
    map_eq_pullHom (D.hom q a b ha hb) g (g ≫ a) (g ≫ b) rfl rfl,
    E.pullHom_hom g q (g ≫ q) rfl a b ha hb _ _ rfl rfl,
    D.pullHom_hom g q (g ≫ q) rfl a b ha hb _ _ rfl rfl]
  have h := localEq (g ≫ q) (g ≫ a) (g ≫ b) pa pb
  rw [Functor.map_comp,Functor.map_comp] at h
  change U.map ((F.map g.op.toLoc).toFunctor.map ((F.map a.op.toLoc).toFunctor.map (e i).hom) ≫
      A.inv.toNatTrans.app (E.obj i) ≫ E.hom (g ≫ q) (g ≫ a) (g ≫ b) pa pb ≫ B.hom.toNatTrans.app (E.obj j)) =
    U.map ((A.inv.toNatTrans.app (D.obj i) ≫ D.hom (g ≫ q) (g ≫ a) (g ≫ b) pa pb ≫ B.hom.toNatTrans.app (D.obj j)) ≫
      (F.map g.op.toLoc).toFunctor.map ((F.map b.op.toLoc).toFunctor.map (e j).hom))
  have le : (F.map g.op.toLoc).toFunctor.map ((F.map a.op.toLoc).toFunctor.map (e i).hom) ≫
      A.inv.toNatTrans.app (E.obj i) =
      A.inv.toNatTrans.app (D.obj i) ≫ (F.map (g ≫ a).op.toLoc).toFunctor.map (e i).hom := left
  have ri : (F.map (g ≫ b).op.toLoc).toFunctor.map (e j).hom ≫ B.hom.toNatTrans.app (E.obj j) =
      B.hom.toNatTrans.app (D.obj j) ≫
      (F.map g.op.toLoc).toFunctor.map ((F.map b.op.toLoc).toFunctor.map (e j).hom) := right
  rw [← Category.assoc,le,Category.assoc,Category.assoc,Category.assoc,← ri]
  simp only [Functor.map_comp]
  rw [← Category.assoc (U.map ((F.map (g ≫ a).op.toLoc).toFunctor.map (e i).hom)),h,
    Category.assoc]
#print axioms transportOG

theorem joinOG {k : I}
    (r : x ⟶ z) (o : x ⟶ Y k) (ho : o ≫ f k = r)
    (v : U.obj ((F.map o.op.toLoc).toFunctor.obj (D.obj k)) ≅
         U.obj ((F.map o.op.toLoc).toFunctor.obj (E.obj k)))
    (read : ∀ (i : I) (p : x ⟶ Y i) (hp : p ≫ f i = r),
      U.map ((F.map p.op.toLoc).toFunctor.map (e i).hom) =
      U.map (D.hom r p o hp ho) ≫ v.hom ≫ U.map (E.hom r o p ho hp))
    {i j : I} (p : x ⟶ Y i) (s : x ⟶ Y j) (hp : p ≫ f i = r) (hs : s ≫ f j = r) :
    U.map ((F.map p.op.toLoc).toFunctor.map (e i).hom ≫ E.hom r p s hp hs) =
    U.map (D.hom r p s hp hs ≫ (F.map s.op.toLoc).toFunctor.map (e j).hom) := by
  rw [Functor.map_comp,Functor.map_comp,read i p hp,read j s hs,
    Category.assoc,Category.assoc,← Functor.map_comp,E.hom_comp,
    ← Category.assoc (U.map (D.hom r p s hp hs)),← Functor.map_comp,D.hom_comp]
#print axioms joinOG
end Descent

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

theorem objectsOG : objectsSV T := by
  intro x hx Z z S cov _ _
  let X := op (op x)
  let B := op (op z)
  let F := targetLegs (rep X) Z
  let C := compareCover F S
  let idx (r : x ⟶ z) : S.arrows.category :=
    ⟨Over.mk r,memberSV T x hx S cov r⟩
  let U : F.obj ⟨op x⟩ ⥤ Z := {
    obj := fun A => A.toFunctor.obj (Discrete.mk (𝟙 X))
    map := fun m => m.toNatTrans.app (Discrete.mk (𝟙 X))
    map_id := fun _ => rfl
    map_comp := fun _ _ => rfl }
  constructor
  intro E
  let A : F.obj ⟨op z⟩ :=
    (Discrete.functor (fun a : X ⟶ B => U.obj (E.obj (idx a.unop.unop)))).toCatHom
  let D := C.obj A
  let P (i : S.arrows.category) (p : x ⟶ i.obj.left) :=
    (D.obj i).toFunctor.obj (Discrete.mk p.op.op) ≅
    (E.obj i).toFunctor.obj (Discrete.mk p.op.op)
  have base (r : x ⟶ z) : Nonempty (P (idx r) (𝟙 x)) := by
    change Nonempty (U.obj (E.obj (idx (𝟙 x ≫ r))) ≅ U.obj (E.obj (idx r)))
    rw [Category.id_comp]
    exact ⟨Iso.refl _⟩
  let v (r : x ⟶ z) : U.obj ((F.map (𝟙 x).op.toLoc).toFunctor.obj (D.obj (idx r))) ≅
      U.obj ((F.map (𝟙 x).op.toLoc).toFunctor.obj (E.obj (idx r))) :=
    Classical.choice (show Nonempty (P (idx r) (𝟙 x ≫ 𝟙 x)) from by
      rw [Category.id_comp]
      exact base r)
  let raw (i : S.arrows.category) (p : x ⟶ i.obj.left) : P i (𝟙 x ≫ p) :=
    let r := p ≫ i.obj.hom
    let j := idx r
    let h : 𝟙 x ≫ j.obj.hom = r := Category.id_comp r
    let front := U.mapIso (D.iso r (i₁ := i) (i₂ := j) p (𝟙 x) rfl h)
    let back := U.mapIso (E.iso r (i₁ := j) (i₂ := i) (𝟙 x) p h rfl)
    front ≪≫ v r ≪≫ back
  have pick (i : S.arrows.category) : ∃ t : ∀ p, P i p, ∀ p, t (𝟙 x ≫ p) = raw i p := by
    have lift (p : x ⟶ i.obj.left) : ∃ t : P i p, ∀ u : ∀ a, P i a,
        u p = t ↔ u (𝟙 x ≫ p) = raw i p := by
      generalize raw i p = v'
      revert v'
      rw [Category.id_comp]
      exact fun w => ⟨w,fun _ => Iff.rfl⟩
    let t := fun p => Classical.choose (lift p)
    exact ⟨t,fun p => (Classical.choose_spec (lift p) t).mp rfl⟩
  let e (i : S.arrows.category) : D.obj i ≅ E.obj i :=
    Cat.Hom.isoMk (Discrete.natIso (I := X ⟶ op (op i.obj.left))
      (F := (D.obj i).toFunctor) (G := (E.obj i).toFunctor)
      (fun a => Classical.choose (pick i) a.as.unop.unop))
  refine ⟨A,⟨Pseudofunctor.DescentData.isoMk (D₁ := D) (D₂ := E) e ?_⟩⟩
  intro y q i j a b ha hb
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext l
  let g : x ⟶ y := l.as.unop.unop
  have localEq : ∀ (r : x ⟶ z) (p : x ⟶ i.obj.left) (s : x ⟶ j.obj.left)
      (hp : p ≫ i.obj.hom = r) (hs : s ≫ j.obj.hom = r),
      U.map ((F.map p.op.toLoc).toFunctor.map (e i).hom ≫ E.hom r (i₁ := i) (i₂ := j) p s hp hs) =
      U.map (D.hom r (i₁ := i) (i₂ := j) p s hp hs ≫ (F.map s.op.toLoc).toFunctor.map (e j).hom) := by
    intro r p s hp hs
    refine joinOG D E e U (k := idx r) r (𝟙 x) (Category.id_comp r) (v r) ?_ p s hp hs
    intro k t ht
    cases ht
    exact congrArg (fun w : P k (𝟙 x ≫ t) => w.hom) (Classical.choose_spec (pick k) t)
  have h := transportOG D E e U g q (i := i) (j := j) a b ha hb localEq
  let left := (F.map a.op.toLoc).toFunctor.map (e i).hom ≫ E.hom q (i₁ := i) (i₂ := j) a b ha hb
  let right := D.hom q (i₁ := i) (i₂ := j) a b ha hb ≫ (F.map b.op.toLoc).toFunctor.map (e j).hom
  change left.toNatTrans.app (Discrete.mk (𝟙 X ≫ g.op.op)) =
    right.toNatTrans.app (Discrete.mk (𝟙 X ≫ g.op.op)) at h
  rw [Category.id_comp] at h
  exact h
#print axioms objectsOG

theorem chartOG (x : L) (hx : pointDS T x) :
    admissible (rep (op (op x))) T := pointSV T (objectsOG T) x hx
#print axioms chartOG

variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
theorem rankOG (sk : skeletonDS L)
    (split : ∀ (x : L) (g : x ⟶ x), ∃ f : x ⟶ x, f ≫ g = 𝟙 x)
    (d : Change J T Cat.{u,u}) : rankRK d := rankSV T sk split (objectsOG T) d
#print axioms rankOG
def properOG (L : Type u) [Category.{u} L] (y z : L) : Prop :=
  ∃ g : y ⟶ z, ¬ ∃ b : z ⟶ y, b ≫ g = 𝟙 z
#print axioms properOG

theorem wfRankOG (wf : WellFounded (properOG L)) (d : Change J T Cat.{u,u}) : rankRK d := by
  apply descentSV T (objectsOG T) _ wf
  intro z S _ proper y g hg
  refine ⟨g,?_⟩
  rintro ⟨b,h⟩
  apply proper
  apply Sieve.id_mem_iff_eq_top.mp
  rw [← h]
  exact S.downward_closed hg b
#print axioms wfRankOG
end Sites

section Center
variable {G : Type u} [Group G] {X : Type u}

def fixedOG (R : G →* Equiv.Perm X) (a : X) : Set X :=
  {b | ∀ g : G, R g a = a → R g b = b}
#print axioms fixedOG

theorem imageOG (R : G →* Equiv.Perm X) (a : X) (z : G) (h : centralCT z) :
    R z a ∈ fixedOG R a := by
  intro g hg
  change (R g * R z) a = _
  rw [← map_mul,← h g,map_mul]
  exact congrArg (R z) hg
#print axioms imageOG

def windowOG (G : Type u) [Group G] (N : ℕ) : Prop :=
  ∃ (X : Type u) (R : G →* Equiv.Perm X) (a : X),
    (∀ g h : G, (∀ k : G, R g (R k a) = R h (R k a)) → g = h) ∧
    Finite (fixedOG R a) ∧ Nat.card (fixedOG R a) ≤ N
#print axioms windowOG

theorem centerOG {N : ℕ} (h : windowOG G N) :
    Finite (Subgroup.center G) ∧ Nat.card (Subgroup.center G) ≤ N := by
  obtain ⟨Y,R,a,sep,fin,le⟩ := h
  letI := fin
  have central (z : Subgroup.center G) : centralCT z.val :=
    fun k => ((Subgroup.mem_center_iff.mp z.property) k).symm
  let read (z : Subgroup.center G) : fixedOG R a := ⟨R z.val a,imageOG R a _ (central z)⟩
  have inj : Function.Injective read := by
    intro g k eq
    have t : R g.val a = R k.val a := congrArg Subtype.val eq
    apply Subtype.ext
    apply sep
    intro l
    change (R g.val * R l) a = (R k.val * R l) a
    rw [← map_mul,← map_mul,central g l,central k l,map_mul,map_mul]
    exact congrArg (R l) t
  letI := Finite.of_injective read inj
  exact ⟨inferInstance,le_trans (Nat.card_le_card_of_injective read inj) le⟩
#print axioms centerOG

theorem orderOG {N : ℕ} (h : windowOG G N) (z : G) (c : centralCT z) :
    0 < orderOf z ∧ orderOf z ≤ N := by
  obtain ⟨fin,le⟩ := centerOG h
  letI := fin
  let v : Subgroup.center G := ⟨z,Subgroup.mem_center_iff.mpr (fun k => (c k).symm)⟩
  have eq : orderOf z = orderOf v :=
    orderCT (Subgroup.center G).subtype (fun _ _ e => Subtype.ext e) v
  rw [eq]
  exact ⟨orderOf_pos v,le_trans (Nat.le_of_dvd Nat.card_pos (orderOf_dvd_natCard v)) le⟩
#print axioms orderOG

theorem freeOG {N : ℕ} (h : windowOG G N) (z : G) (c : centralCT z) (lt : N < 121) :
    ¬ 121 ∣ orderOf z := fun d =>
  (not_le_of_gt (lt_of_le_of_lt (orderOG h z c).2 lt)) (Nat.le_of_dvd (orderOG h z c).1 d)
#print axioms freeOG
end Center

section Grid
variable {G : Type*} [Group G] {Y : Type*}

theorem gridOG (χ : charsR G 11) (R : G →* G) (obs : G → Y) [Finite Y]
    (small : Nat.card Y < 121)
    (respects : ∀ a b, obs a = obs b → obs (R a) = obs (R b))
    (reads : ∀ a b, obs a = obs b → χ.val a = χ.val b)
    (a : G) (ha : χ.val a = 0) : χ.val (R a) = 0 := by
  by_contra nz
  let word (i : ZMod 11 × ZMod 11) := (R a)^i.1.val * a^i.2.val
  have cancel : ∀ s t v : ZMod 11, v ≠ 0 → s*v = t*v → s = t := by decide +kernel
  have inj : Function.Injective (fun i => obs (word i)) := by
    intro i j h
    have h₁ := reads (word i) (word j) h
    have h₂ := reads _ _ (respects (word i) (word j) h)
    simp only [word,χ.property,powerSV,ZMod.natCast_zmod_val,ha,mul_zero,add_zero] at h₁
    have eq := cancel _ _ _ nz h₁
    simp only [word,map_mul,map_pow,χ.property,powerSV,ZMod.natCast_zmod_val,eq] at h₂
    exact Prod.ext eq (cancel _ _ _ nz (add_left_cancel h₂))
  have big := Nat.card_le_card_of_injective _ inj
  rw [Nat.card_prod,Nat.card_eq_fintype_card,ZMod.card] at big
  exact (not_le_of_gt small) big
#print axioms gridOG
end Grid

section Distributed
theorem excludeOG {G : Type*} [Group G] (χ : charsR G 11) (R : G →* G)
    (stable : ∀ a, χ.val a = 0 → χ.val (R a) = 0)
    (a b c : G) (u : R a = b) (v : R b = c) (w : R c = a)
    (t013 t023 t014 t024 t034 t015 t025 t035 t045 : ℕ) :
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
    χ.val a = (t012 : ZMod 11) - t123 →
    χ.val b = (t234 : ZMod 11) - t345 →
    χ.val c = (t045 : ZMod 11) - t015 → False := by
  intro t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345 guards ha hb hc
  obtain ⟨r,m⟩ := scaleSV χ R stable
  apply excludeTD t013 t023 t014 t024 t034 t015 t025 t035 t045 guards
  apply forceTD _ _ _ _ _ _ r
  · rw [← ha,← hb,← m,u]
  · rw [← hb,← hc,← m,v]
  · rw [← hc,← ha,← m,w]
#print axioms excludeOG
end Distributed

section Actual
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true


theorem ruleOG
    (sites : ∀ s, i ≤ s → s+4 ≤ j →
      skeletonDS (K (s+4)) ∧
      (∀ (a : K (s+4)) (g : a ⟶ a), ∃ b : a ⟶ a, b ≫ g = 𝟙 a)) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  obtain ⟨sk,split⟩ := sites s lo hi
  exact rankOG _ sk split _
#print axioms ruleOG

theorem wfRuleOG (sites : ∀ s, i ≤ s → s+4 ≤ j → WellFounded (properOG (K (s+4)))) :
    rulePB hc f i j :=
  ruleRK hc f (fun s lo hi => wfRankOG _ (sites s lo hi) _)
#print axioms wfRuleOG

theorem wfStableOG (x : Obs) (len : x.s+4 ≤ x.t)
    (wf : WellFounded (properOG (K x.t)))
    (χ : charsR (Joint hc f x.le x.root) 11)
    (R : Joint hc f x.le x.root →* Joint hc f x.le x.root)
    (a : Joint hc f x.le x.root) : χ.val (R a) = 0 := by
  rw [quietTD hc f x len (wfRankOG _ wf _) (R a),zeroSV]
#print axioms wfStableOG

theorem quietOG (x : Obs) (len : x.s+4 ≤ x.t) (sk : skeletonDS (K x.t))
    (split : ∀ (a : K x.t) (g : a ⟶ a), ∃ b : a ⟶ a, b ≫ g = 𝟙 a)
    (z : Joint hc f x.le x.root) : z = 1 :=
  quietTD hc f x len (rankOG _ sk split _) z
#print axioms quietOG

theorem kernelOG (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (R : Joint hc f x.le x.root →* Joint hc f x.le x.root)
    (reads : ∀ a ∈ (baseH hc f x).ker, χ.val a = 0)
    (moves : ∀ a b, baseH hc f x a = baseH hc f x b →
      baseH hc f x (R a) = baseH hc f x (R b))
    (probe : let F := Face x.le x.extensionObj x.pointObj x.root
             ∃ s, spansDS F (fun _ : PUnit.{u+1} => s) ∧
               windowOG (CategoryTheory.Aut (F.toFunctor.obj s)) 120) :
    ∀ a, χ.val a = 0 → χ.val (R a) = 0 := by
  let F := Face x.le x.extensionObj x.pointObj x.root
  obtain ⟨s,span,h⟩ := probe
  let G := CategoryTheory.Aut (F.toFunctor.obj s)
  obtain ⟨fin,le⟩ := centerOG h
  letI : Finite (Subgroup.center G) := fin
  let obs (a : Joint hc f x.le x.root) : Subgroup.center G :=
    ⟨evalCU F s (baseH hc f x a),Subgroup.mem_center_iff.mpr
      (fun k => (pointTD hc f x (baseH hc f x a) s k).symm)⟩
  have lift (a b) (eq : obs a = obs b) : baseH hc f x a = baseH hc f x b :=
    jointDS F (fun _ : PUnit.{u+1} => s) span _ _ (fun _ => congrArg Subtype.val eq)
  apply gridOG χ R obs (Nat.lt_succ_of_le le)
  · intro a b eq
    exact Subtype.ext (congrArg (evalCU F s) (moves a b (lift a b eq)))
  exact fun a b eq => labelsF (baseH hc f x) χ reads a b (lift a b eq)
#print axioms kernelOG

def probesOG (x : Obs) (N : ℕ) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, windowOG (CategoryTheory.Aut (F.toFunctor.obj (s i))) N
#print axioms probesOG

theorem finiteOG (x : Obs) {N : ℕ} (h : probesOG hc f x N) :
    orderOf (value209 hc f x) ≠ 0 := by
  obtain ⟨I,s,span,small⟩ := h
  have dvd : orderOf (value209 hc f x) ∣ Nat.factorial N := by
    apply boundSV _ s span
    intro i
    apply orderOf_dvd_iff_pow_eq_one.mp
    obtain ⟨pos,le⟩ := orderOG (small i) _ (pointTD hc f x (value209 hc f x) (s i))
    exact Nat.dvd_factorial pos le
  intro e
  rw [e,zero_dvd_iff] at dvd
  exact (Nat.factorial_pos N).ne' dvd
#print axioms finiteOG

theorem detectedOG (x : Obs) {N : ℕ} (h : probesOG hc f x N) (p k : ℕ)
    (prime : Nat.Prime p) (dvd : p^(k+1) ∣ orderOf (value209 hc f x)) : p^(k+1) ≤ N := by
  have nz := finiteOG hc f x h
  obtain ⟨I,s,span,small⟩ := h
  obtain ⟨i,y,c,t⟩ := localDS _ s span _ p k prime nz dvd
    (fun i => pointTD hc f x _ (s i))
  rw [← t]
  exact (orderOG (small i) y c).2
#print axioms detectedOG

theorem probeRuleOG (run : ∀ (x : Obs) (p : ℕ), scan hc f x = x → requestH hc f x p →
    ∃ N, probesOG hc f x N ∧ (N < p ∨ (p = 11 ∧ ¬ visiblePL hc f x 11 ∧ N < 121))) :
    rulePB hc f i j := by
  by_contra bad
  obtain ⟨x,p,χ,h,req,_⟩ := forkCH hc f bad
  obtain ⟨N,win,lt⟩ := run x p h.1 req
  rcases lt with l|⟨rfl,no,l⟩
  · have d := detectedOG hc f x win p 0 h.2.1
      (dvd_trans (dvd_of_eq (pow_one p)) (pointF hc f x p χ h).1)
    rw [pow_one] at d
    exact (not_le_of_gt l) d
  exact (not_le_of_gt l) (detectedOG hc f x win 11 1 h.2.1 (squareCH hc f x 11 χ h no))
#print axioms probeRuleOG
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeObjects