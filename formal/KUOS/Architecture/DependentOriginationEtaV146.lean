import KUOS.Architecture.DependentOriginationEtaV145

/-! Reflection of modifications and transport of the two native triangulators.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV146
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
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 450000
noncomputable section
universe u w v t l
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
section Global
universe a b c
variable {B : Type a} [Bicategory.{c,b} B]
  {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
  {E : Type w} [Bicategory.{u,u} E]
  {F G : Pseudofunctor B (Extensions J E)}
  (p q : F ⟶ G)


def observe (t : F ⟶ G) :
    F.comp (restriction J E) ⟶ G.comp (restriction J E) :=
  StrongTransPostcomposition.strongTrans (restriction J E) t

abbrev Observed := observe p ≅ observe q

variable {p q}

def restrictIso (z : p ≅ q) : Observed p q :=
  StrongTransPostcomposition.iso (restriction J E) z

def readComponents (z : Observed p q) : Components p q := fun x =>
  { hom := z.hom.as.app x
    inv := z.inv.as.app x
    hom_inv_id := congrArg (fun m => m.as.app x) z.hom_inv_id
    inv_hom_id := congrArg (fun m => m.as.app x) z.inv_hom_id }

theorem readMap (z : Observed p q) (x : B) :
    (restriction J E).map₂ (componentIso p q (readComponents z) x).hom = z.hom.as.app x :=
  liftedMap J E (F.obj x) (G.obj x) (a := p.app x) (b := q.app x) (readComponents z x)

theorem autoSquare (z : Observed p q) : SquareTest p q (readComponents z) := by
  intro x y f
  let H := restriction J E
  have h :
      H.map (F.map f) ◁ z.hom.as.app y ≫
        (MappedSquare.iso H (F.map f) (G.map f) (q.app x) (q.app y) (q.naturality f)).hom =
      (MappedSquare.iso H (F.map f) (G.map f) (p.app x) (p.app y) (p.naturality f)).hom ≫
        z.hom.as.app x ▷ H.map (G.map f) := z.hom.as.naturality f
  apply (cancel_epi ((restriction J E).mapComp (F.map f) (p.app y)).inv).mp
  apply (cancel_mono ((restriction J E).mapComp (q.app x) (G.map f)).hom).mp
  simp only [Category.assoc]
  rw [PrelaxFunctor.map₂_comp, PrelaxFunctor.map₂_comp,
    (restriction J E).map₂_whisker_left, (restriction J E).map₂_whisker_right,
    readMap, readMap]
  simp only [Category.assoc, Iso.inv_hom_id_assoc, Iso.inv_hom_id, Category.comp_id]
  simpa only [H,MappedSquare.iso_hom,Category.assoc] using h

def fromObserved (z : Observed p q) : Frame p q :=
  ⟨readComponents z,autoSquare z⟩

def descend (z : Observed p q) : p ≅ q := normalizePath p q (fromObserved z)

theorem restrictDescend (z : Observed p q) : restrictIso (descend z) = z := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  exact fun x => readMap z x

theorem descendRestrict (z : p ≅ q) : descend (restrictIso z) = z := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  exact (componentForced p q (readComponents (restrictIso z)) z (fun _ => rfl) x).symm

def observedEquiv (a b : F ⟶ G) : (a ≅ b) ≃ Observed a b where
  toFun := restrictIso
  invFun := descend
  left_inv := descendRestrict
  right_inv := restrictDescend

theorem compareIff (z : Observed p q) (w : p ≅ q) :
    descend z = w ↔ z = restrictIso w := by
  constructor
  · rintro rfl
    exact (restrictDescend z).symm
  · rintro rfl
    exact descendRestrict w

def canonicalFrame (z : p ≅ q) : Frame p q := fromObserved (restrictIso z)

theorem canonicalValue (z : p ≅ q) :
    normalizePath p q (canonicalFrame z) = z := descendRestrict z

theorem exactEdge {n : F ⟶ G} (z : p ≅ n) (w : q ≅ n) :
    edge (canonicalFrame z) (canonicalFrame w) = z ≪≫ w.symm := by
  unfold edge
  rw [canonicalValue,canonicalValue]

theorem edgeCriterion {n : F ⟶ G} (a : Observed p n) (b : Observed q n) (m : p ≅ q) :
    edge (fromObserved a) (fromObserved b) = m ↔
      a ≪≫ b.symm = restrictIso m := by
  have e : restrictIso (edge (fromObserved a) (fromObserved b)) = a ≪≫ b.symm := by
    change restrictIso (descend a ≪≫ (descend b).symm) = _
    have k : restrictIso (descend a ≪≫ (descend b).symm) =
        restrictIso (descend a) ≪≫ (restrictIso (descend b)).symm := by
      apply Iso.ext
      apply Pseudofunctor.StrongTrans.homCategory.ext
      intro x
      exact (restriction J E).map₂_comp ((descend a).hom.as.app x) ((descend b).inv.as.app x)
    rw [k,restrictDescend,restrictDescend]
  rw [← e]
  exact (observedEquiv p q).injective.eq_iff.symm
abbrev EndCell (U : Pseudofunctor B (Extensions J E)) (a b : U ⟶ U) := a ≅ b

def pasteThree (X Y Z W : B) {a a' : X ⟶ Y} {b b' : Y ⟶ Z} (d : Z ⟶ W)
    (i : a ≅ a') (j : b ≅ b') : (a ≫ b ≫ d) ≅ (a' ≫ b' ≫ d) :=
  Bicategory.whiskerRightIso i (b ≫ d) ≪≫
    Bicategory.whiskerLeftIso a' (Bicategory.whiskerRightIso j d)

section Transport
universe x y z
variable {D : Type x} [Bicategory.{z,y} D]

def certified {a b : F ⟶ G} (m : a ≅ b) :
    {s : Frame a b // normalizePath a b s = m} :=
  ⟨canonicalFrame m,canonicalValue m⟩

def preCell (L : Pseudofunctor D B) {a b : F ⟶ G} (m : a ≅ b) :
    @CategoryTheory.Iso (L.comp F ⟶ L.comp G) _
      (StrongTransPrecomposition.strongTrans L a)
      (StrongTransPrecomposition.strongTrans L b) :=
  StrongTransPrecomposition.iso L m

def postCell (H : Pseudofunctor D (Extensions J E)) {P Q : Pseudofunctor B D}
    {a b : P ⟶ Q} (m : a ≅ b) :
    @CategoryTheory.Iso (P.comp H ⟶ Q.comp H) _
      (StrongTransPostcomposition.strongTrans H a)
      (StrongTransPostcomposition.strongTrans H b) :=
  StrongTransPostcomposition.iso H m

def pasteCell {P Q : Pseudofunctor D B}
    {a a' : F ⟶ G} {b b' : P ⟶ Q} {W : Pseudofunctor D (Extensions J E)}
    (m : Q.comp G ⟶ W) (i : a ≅ a') (j : b ≅ b') :=
  pasteThree (P.comp F) (P.comp G) (Q.comp G) W
    (a := StrongTransPrecomposition.strongTrans P a)
    (a' := StrongTransPrecomposition.strongTrans P a')
    (b := StrongTransPostcomposition.strongTrans G b)
    (b' := StrongTransPostcomposition.strongTrans G b')
    m (preCell P i) (postCell G j)
end Transport
end Global
section Paths
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f : Change J T E) (g : Change T S E) (h : Change S R E) (i : Change R V E)


def reverseSiteCell :=
  preCell (F := inverseRestriction J E (supply J E hc))
    (G := inverseRestriction J E (supply J E hc))
    (a := KUOS.Architecture.DependentOriginationEtaV25.reverseTriangle (completePresentation J E hc))
    (b := 𝟙 _) (route J T E f.val f.property)
    (reverseModification (completePresentation J E hc))

def forwardSiteCell :=
  postCell (P := restriction T E) (Q := restriction T E)
    (a := KUOS.Architecture.DependentOriginationEtaV25.forwardTriangle (completePresentation T E hc))
    (b := 𝟙 _)
    ((pull J T E f.val f.property).comp (inverseRestriction J E (supply J E hc)))
    (forwardModification (completePresentation T E hc))

def reverseSiteFrame :=
  certified (F := trSite hc f) (G := trSite hc f) (reverseSiteCell hc f)

def forwardSiteFrame :=
  certified (forwardSiteCell hc f)

def horizontal {P : Pseudofunctor (Extensions T E) (Extensions J E)}
    {Q : Pseudofunctor (Extensions S E) (Extensions T E)}
    {a a' : P ⟶ trSite hc f} {b b' : Q ⟶ trSite hc g}
    (u' : a ≅ a') (v' : b ≅ b') :
    contract hc f g a b ≅ contract hc f g a' b' :=
  pasteCell (F := P) (G := trSite hc f) (P := Q) (Q := trSite hc g)
    (W := trSite hc (joinSites f g))
    (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g) u' v'

theorem horizontalAgreement {P : Pseudofunctor (Extensions T E) (Extensions J E)}
    {Q : Pseudofunctor (Extensions S E) (Extensions T E)}
    {a a' : P ⟶ trSite hc f} {b b' : Q ⟶ trSite hc g}
    (u' : a ≅ a') (v' : b ≅ b') :
    descend (restrictIso (horizontal hc f g u' v')) = horizontal hc f g u' v' :=
  descendRestrict _

theorem siteUniversal :
    LocalAndEssential (restriction J E) ∧
    LocalAndEssential (inverseRestriction J E (supply J E hc)) ∧
    Nonempty (Bicategory.Equivalence ((trSite hc f).comp (restriction J E))
      (route J T E f.val f.property)) ∧
    (∀ (p q : trSite hc f ⟶ trSite hc f), Nonempty ((p ≅ q) ≃ Observed p q)) :=
  ⟨(completeUniversal J E hc).1,(completeUniversal J E hc).2,
    ⟨baseSquare J T E hc f.val f.property⟩,fun p q => ⟨observedEquiv p q⟩⟩

theorem unitCoherence
    (a : Observed (insertLeft hc f g) (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g))
    (b : Observed (insertRight hc f g) (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g)) :
    (edge (fromObserved a) (fromObserved b)).hom ≫ (descend b).hom = (descend a).hom := by
  change ((descend a).hom ≫ (descend b).inv) ≫ (descend b).hom = _
  rw [Category.assoc,Iso.inv_hom_id,Category.comp_id]

theorem compositionCoherence
    (a : Observed (path0 hc f g h i) (path3 hc f g h i))
    (b : Observed (path1 hc f g h i) (path3 hc f g h i))
    (c : Observed (path2 hc f g h i) (path3 hc f g h i))
    (e : Observed (path4 hc f g h i) (path3 hc f g h i)) :
    (edge (fromObserved a) (fromObserved b)).hom ≫
      (edge (fromObserved b) (fromObserved c)).hom ≫ (descend c).hom =
    (edge (fromObserved a) (fromObserved e)).hom ≫ (descend e).hom := by
  change ((descend a).hom ≫ (descend b).inv) ≫
    ((descend b).hom ≫ (descend c).inv) ≫ (descend c).hom =
    ((descend a).hom ≫ (descend e).inv) ≫ (descend e).hom
  simp only [Category.assoc,Iso.inv_hom_id,Category.comp_id]
end Paths
end

#print axioms observe
#print axioms Observed
#print axioms restrictIso
#print axioms readComponents
#print axioms readMap
#print axioms autoSquare
#print axioms fromObserved
#print axioms descend
#print axioms restrictDescend
#print axioms descendRestrict
#print axioms observedEquiv
#print axioms compareIff
#print axioms canonicalFrame
#print axioms canonicalValue
#print axioms exactEdge
#print axioms edgeCriterion
#print axioms EndCell
#print axioms pasteThree
#print axioms certified
#print axioms preCell
#print axioms postCell
#print axioms pasteCell
#print axioms reverseSiteCell
#print axioms forwardSiteCell
#print axioms reverseSiteFrame
#print axioms forwardSiteFrame
#print axioms horizontal
#print axioms horizontalAgreement
#print axioms siteUniversal
#print axioms unitCoherence
#print axioms compositionCoherence
end KUOS.Architecture.DependentOriginationEtaV146
