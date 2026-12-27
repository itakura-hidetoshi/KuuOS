import KUOS.Architecture.DependentOriginationEtaV179

/-! Yoneda detection of central rotation defects and nonstationary recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV180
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
set_option maxHeartbeats 2300000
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
set_option maxHeartbeats 8500000

section Scalars
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {U V U' V' : D}

def invertible180 (p : U ⟶ V) := ∃ e : Bicategory.Equivalence U V, e.hom = p
#print axioms invertible180

theorem named180 (p : U ⟶ V) (e : Bicategory.Equivalence U V) (h : p = e.hom) :
    invertible180 p := ⟨e,h.symm⟩
#print axioms named180

theorem shift180 (s : U = U') (t' : V = V') (p : U ⟶ V) (h : invertible180 p) :
    invertible180 (movePath s t' p) := by
  cases s
  cases t'
  exact h
#print axioms shift180

theorem unitComm180 (p q : 𝟙 U ⟶ 𝟙 U) : p ≫ q = q ≫ p := by
  have h := Bicategory.whisker_exchange q p
  rw [Bicategory.id_whiskerLeft,Bicategory.whiskerRight_id,
    Bicategory.unitors_equal,Bicategory.unitors_inv_equal] at h
  apply (cancel_epi (ρ_ (𝟙 U)).hom).mp
  apply (cancel_mono (ρ_ (𝟙 U)).inv).mp
  simpa only [Category.assoc,Iso.inv_hom_id_assoc] using h
#print axioms unitComm180

def scalar180 (e : Bicategory.Equivalence U V) (z : e.hom ≅ e.hom) : 𝟙 U ≅ 𝟙 U :=
  e.unit ≪≫ Bicategory.whiskerRightIso z e.inv ≪≫ e.unit.symm
#print axioms scalar180

theorem inject180 (e : Bicategory.Equivalence U V) : Function.Injective (scalar180 e) := by
  intro z w h
  apply Iso.ext
  apply cancel177 e.inv e.hom e.counit.hom
  apply (cancel_epi e.unit.hom).mp
  apply (cancel_mono e.unit.inv).mp
  rw [Category.assoc,Category.assoc]
  exact congrArg Iso.hom h
#print axioms inject180

theorem multiply180 (e : Bicategory.Equivalence U V) (z w : e.hom ≅ e.hom) :
    scalar180 e (z ≪≫ w) = scalar180 e z ≪≫ scalar180 e w := by
  apply Iso.ext
  change e.unit.hom ≫ (z.hom ≫ w.hom) ▷ e.inv ≫ e.unit.inv =
    (e.unit.hom ≫ z.hom ▷ e.inv ≫ e.unit.inv) ≫ e.unit.hom ≫ w.hom ▷ e.inv ≫ e.unit.inv
  simp only [Bicategory.comp_whiskerRight,Category.assoc,Iso.inv_hom_id_assoc]
#print axioms multiply180

theorem commute180 {p : U ⟶ V} (h : invertible180 p) (z w : p ≅ p) :
    z ≪≫ w = w ≪≫ z := by
  obtain ⟨e,rfl⟩ := h
  apply inject180 e
  rw [multiply180,multiply180]
  exact Iso.ext (unitComm180 _ _)
#print axioms commute180
end Scalars

section Yoneda
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  {E : Type w} [Bicategory.{u,u} E]

theorem evaluation180 {L : Type u} [Category.{u} L]
    (x : L) (Y : Pseudofunctor (LocallyDiscrete L) Cat.{u,u})
    {a b : rep x ⟶ Y} (m n : a ⟶ b)
    (atId : (repEvaluation x Y).map m = (repEvaluation x Y).map n) : m = n :=
  (DependentOriginationEtaV52.repEquivalence x Y).functor.map_injective atId
#print axioms evaluation180

theorem faithful180 {A B : Extensions J E} {p q : A ⟶ B} (m n : p ⟶ q)
    (same : ∀ b : Index K, ((restriction J E).map₂ m).hom.as.app b =
      ((restriction J E).map₂ n).hom.as.app b) : m = n := by
  let R := (restriction J E).mapFunctor A B
  letI : R.IsEquivalence := restrictionLocal J E A B
  apply R.map_injective
  apply cellExt
  apply Pseudofunctor.StrongTrans.homCategory.ext
  exact same
#print axioms faithful180

end Yoneda

section Detection
universe a b c
variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
  {E : Type w} [Bicategory.{u,u} E] {D : Type a} [Bicategory.{c,b} D]
  {F G : Pseudofunctor D (Extensions J E)}
  (e : Bicategory.Equivalence F G)

theorem scalarTest180 (z : e.hom ≅ e.hom) :
    z = Iso.refl _ ↔ ∀ (A : D) (b : Index K),
      ((restriction J E).map₂ ((scalar180 e z).hom.as.app A)).hom.as.app b = 𝟙 _ := by
  have id : scalar180 e (Iso.refl _) = Iso.refl _ := by
    apply Iso.ext
    change e.unit.hom ≫ (𝟙 e.hom) ▷ e.inv ≫ e.unit.inv = 𝟙 _
    rw [Bicategory.id_whiskerRight,Category.id_comp,Iso.hom_inv_id]
  constructor
  · rintro rfl A b
    rw [id]
    rfl
  · intro h
    apply inject180 e
    rw [id]
    apply Iso.ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro A
    exact faithful180 J _ _ (h A)
#print axioms scalarTest180
end Detection
section Assembly
universe b₀ b₁ b₂ c₀ c₁ c₂ d₀ d₁ d₂
variable {X : Type b₀} [Bicategory.{b₂,b₁} X]
  {Y : Type c₀} [Bicategory.{c₂,c₁} Y]
  {Z : Type d₀} [Bicategory.{d₂,d₁} Z]
  {P F : Pseudofunctor Y Z} {Q G : Pseudofunctor X Y} {U : Pseudofunctor X Z}

theorem combine180 {a : P ⟶ F} {b : Q ⟶ G} {d : G.comp F ⟶ U}
    (ha : invertible180 a) (hb : invertible180 b) (hd : invertible180 d) :
    invertible180 (combine159 a b d) := by
  obtain ⟨p,rfl⟩ := ha
  obtain ⟨q,rfl⟩ := hb
  obtain ⟨r,rfl⟩ := hd
  exact ⟨chain (precomposeEquivalence Q p) (chain (postEquiv q F) r),rfl⟩
#print axioms combine180

theorem id180 (P : Pseudofunctor Y Z) : invertible180 (𝟙 P) :=
  ⟨Bicategory.Equivalence.id P,rfl⟩
#print axioms id180
end Assembly

set_option maxHeartbeats 350000
section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket











theorem direct180 (a : Change (J i) (J j) E) (b : Change (J j) (J k) E) :
    invertible180 (δ₁ hc a b) :=
  named180 (δ₁ hc a b)
    (transferComp (J i) (J j) (J k) E hc a.val a.property b.val b.property)
    (congrFun (congrFun (directFamily (J := J i) (T := J j) (S := J k) hc) a) b)
#print axioms direct180

theorem gather180 (x : Br i j) : invertible180 (gather159 hc f x).leg := by
  induction x with
  | tip n => exact id180 (trSite hc (f n))
  | fork a b ia ib =>
    exact combine180 ia ib
      (direct180 (J := J) hc (gather159 hc f a).change (gather159 hc f b).change)
#print axioms gather180

theorem path180 (h : i ≤ j) (r : Br i j) : invertible180 (path159 hc f r h) :=
  shift180 ((source159 hc f r).trans (normal158 (source158 hc f) r))
    (congrArg (trSite hc) ((base159 hc f r).trans (normal158 (site158 f) r))) _ (gather180 hc f r)
#print axioms path180

theorem rotations180 (h : i ≤ j) (r : Br i j) {x y a b : Br i j}
    (s : Spin161 x y) (t : Spin161 a b) :
    defect165 hc f h r s ≪≫ defect165 hc f h r t =
    defect165 hc f h r t ≪≫ defect165 hc f h r s :=
  commute180 (path180 hc f h r) _ _
#print axioms rotations180

theorem commutator180 (h : i ≤ j) (r : Br i j) {x y a b : Br i j}
    (s : Spin161 x y) (t : Spin161 a b) :
    (defect165 hc f h r s ≪≫ defect165 hc f h r t) ≪≫
      (defect165 hc f h r t ≪≫ defect165 hc f h r s).symm = Iso.refl _ := by
  rw [rotations180 hc f h r s t]
  apply Iso.ext
  exact Iso.hom_inv_id _
#print axioms commutator180

theorem detect180 (h : i ≤ j) (r : Br i j)
    (z : path159 hc f r h ≅ path159 hc f r h)
    (trivial : ∀ (A : Extensions (J j) E) (b : Index (K i)),
      let X := ((restriction (J i) E).obj ((prefix158 (source158 hc f) i j h).obj A)).val.obj b
      Subsingleton (𝟙 X ≅ 𝟙 X)) : z = Iso.refl _ := by
  have general {F G : Pseudofunctor (Extensions (J j) E) (Extensions (J i) E)}
      (p : F ⟶ G) (ok : invertible180 p) (w : p ≅ p)
      (thin : ∀ (A : Extensions (J j) E) (b : Index (K i)),
        let X := ((restriction (J i) E).obj (F.obj A)).val.obj b
        Subsingleton (𝟙 X ≅ 𝟙 X)) : w = Iso.refl _ := by
    obtain ⟨e,rfl⟩ := ok
    apply (scalarTest180 e w).mpr
    intro A b
    let u := restrictIso (scalar180 e w)
    let a := (observe (𝟙 F)).app A
    let t : a.hom ≅ a.hom :=
      { hom := (u.hom.as.app A).hom
        inv := (u.inv.as.app A).hom
        hom_inv_id := congrArg (fun m => (m.as.app A).hom) u.hom_inv_id
        inv_hom_id := congrArg (fun m => (m.as.app A).hom) u.inv_hom_id }
    have eq : at179 a.hom t b = Iso.refl _ := (thin A b).elim _ _
    exact congrArg Iso.hom eq
  exact general _ (path180 hc f h r) z trivial
#print axioms detect180

theorem universal180 (h : i ≤ j) (r : Br i j)
    (trivial : ∀ (A : Extensions (J j) E) (b : Index (K i)),
      let X := ((restriction (J i) E).obj ((prefix158 (source158 hc f) i j h).obj A)).val.obj b
      Subsingleton (𝟙 X ≅ 𝟙 X))
    (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) ∧
    (∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  have d := (oneRoot164 hc f h r).mp ((elementary165 hc f h r).mpr
    (fun _ _ s => detect180 hc f h r (defect165 hc f h r s) trivial))
  exact universal177 hc f h r ((coreTest177 hc f h r).mp d) F
#print axioms universal180
end Sites
set_option maxHeartbeats 2300000
section Tower
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)

def live180 (P Q : Tower159 H) :=
  ∀ n, Function.Bijective (fun a : P.obj (n+1) ⟶ Q.obj (n+1) => (H n).map a)
#print axioms live180

def grow180 (P Q : Tower159 H) (live : live180 H P Q) (a : P.obj 0 ⟶ Q.obj 0) :
    ∀ n, P.obj n ⟶ Q.obj n
  | 0 => a
  | n+1 => Classical.choose ((live n).2
      ((P.glue n).inv ≫ grow180 P Q live a n ≫ (Q.glue n).hom))
#print axioms grow180

theorem zero180 (P Q : Tower159 H) (live : live180 H P Q) :
    Function.Bijective (fun a : P ⟶ Q => a.val 0) := by
  constructor
  · intro a b h
    apply Subtype.ext
    funext n
    induction n with
    | zero => exact h
    | succ n ih =>
      apply (live n).1
      apply (cancel_epi (P.glue n).hom).mp
      change (P.glue n).hom ≫ (H n).map (a.val (n+1)) =
        (P.glue n).hom ≫ (H n).map (b.val (n+1))
      rw [← a.property,← b.property,ih]
  · intro a
    refine ⟨⟨grow180 H P Q live a,?_⟩,rfl⟩
    intro n
    have eq := Classical.choose_spec ((live n).2
      ((P.glue n).inv ≫ grow180 H P Q live a n ≫ (Q.glue n).hom))
    dsimp only at eq
    rw [grow180,eq,Iso.hom_inv_id_assoc]
#print axioms zero180

theorem extend180 (live : ∀ P Q : Tower159 H, live180 H P Q)
    (P Q : Tower159 H) (e : P.obj 0 ≅ Q.obj 0) : Nonempty (P ≅ Q) := by
  obtain ⟨a,ha⟩ := (zero180 H P Q (live P Q)).2 e.hom
  obtain ⟨b,hb⟩ := (zero180 H Q P (live Q P)).2 e.inv
  change a.val 0 = _ at ha
  change b.val 0 = _ at hb
  refine ⟨⟨a,b,(zero180 H P P (live P P)).1 ?_,(zero180 H Q Q (live Q Q)).1 ?_⟩⟩
  · change a.val 0 ≫ b.val 0 = 𝟙 _
    rw [ha,hb,e.hom_inv_id]
  · change b.val 0 ≫ a.val 0 = 𝟙 _
    rw [ha,hb,e.inv_hom_id]
#print axioms extend180

variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  {L : D}

theorem limit180 (P : View166 X d L)
    (live : ∀ T (Q R : View166 X d T),
      live180 (B := fun n => T ⟶ X n) (transition161 X d T) Q R) :
    (∀ T, (cone167 X d P T).IsEquivalence) ↔
    ∀ T, (∀ Q : View166 X d T, ∃ a : T ⟶ L, Nonempty (a ≫ P.obj 0 ≅ Q.obj 0)) ∧
      ∀ a b : T ⟶ L, Function.Bijective (fun e : a ⟶ b => e ▷ P.obj 0) := by
  rw [represent167]
  constructor
  · intro h T
    obtain ⟨obj,arr⟩ := h T
    constructor
    · intro Q
      obtain ⟨a,⟨e⟩⟩ := obj Q
      exact ⟨a,⟨(project159 (B := fun n => T ⟶ X n) (transition161 X d T) 0).mapIso e⟩⟩
    · intro a b
      exact (zero180 (B := fun n => T ⟶ X n) (transition161 X d T) ((pull166 X d a).obj P)
        ((pull166 X d b).obj P) (live T _ _)).comp (arr a b)
  · intro h T
    obtain ⟨obj,arr⟩ := h T
    constructor
    · intro Q
      obtain ⟨a,⟨e⟩⟩ := obj Q
      exact ⟨a,extend180 (B := fun n => T ⟶ X n) (transition161 X d T)
        (live T) ((pull166 X d a).obj P) Q e⟩
    · intro a b
      have stage := zero180 (B := fun n => T ⟶ X n) (transition161 X d T)
        ((pull166 X d a).obj P) ((pull166 X d b).obj P) (live T _ _)
      constructor
      · intro u v e
        exact (arr a b).1 (congrArg (fun m => m.val 0) e)
      · intro m
        obtain ⟨e,h⟩ := (arr a b).2 (m.val 0)
        exact ⟨e,stage.1 h⟩
#print axioms limit180
end Tower

section Repair
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

def rules180 (S : Set (Joint177 i)) (x old : Joint177 i) :=
  {r : Joint177 i → Joint177 i | Continuous r ∧ (∀ z, best179 i S z (r z)) ∧
    (best179 i S x old → r x = old)}
#print axioms rules180

theorem history180 (S : Set (Joint177 i)) (closed : IsClosed S)
    (x old y : Joint177 i) :
    (∃ r ∈ rules180 i S x old, r x = y) ↔
      best179 i S x y ∧ (best179 i S x old → y = old) := by
  constructor
  · rintro ⟨r,⟨_,h,k⟩,rfl⟩
    exact ⟨h x,k⟩
  · rintro ⟨h,k⟩
    obtain ⟨r,c,p,e⟩ := patch179 i S closed x y h
    exact ⟨r,⟨c,p,fun b => e.trans (k b)⟩,e⟩
#print axioms history180

theorem choose180 (S : Set (Joint177 i)) (closed : IsClosed S) (live : S.Nonempty)
    (x old : Joint177 i) :
    (rules180 i S x old).Nonempty ∧
      ((∃! y, ∃ r ∈ rules180 i S x old, r x = y) ↔
        best179 i S x old ∨ ∃! y, best179 i S x y) := by
  classical
  obtain ⟨r,c,h,_⟩ := classify179 i S closed live
  by_cases a : best179 i S x old
  · obtain ⟨q,hq,e⟩ := (history180 i S closed x old old).mpr ⟨a,fun _ => rfl⟩
    refine ⟨⟨q,hq⟩,iff_of_true ⟨old,⟨q,hq,e⟩,?_⟩ (Or.inl a)⟩
    intro y hy
    exact ((history180 i S closed x old y).mp hy).2 a
  · refine ⟨⟨r,c,h,fun b => False.elim (a b)⟩,?_⟩
    simp only [history180 i S closed,a,false_implies,and_true,false_or]
#print axioms choose180
end Repair

section Game
variable {Ω : Type} {k : ℕ} [NeZero k] (μ : Set Ω → ℝ)
  (play : ℕ → Ω → Fin k)

def moving180 (B : ℝ) (N : ℕ) (y : Word169 k) :=
  2 * (N : ℝ) + (∑ t ∈ Finset.range N, μ {ω | play (t+1) ω ≠ play t ω}) +
    bill179 μ (fun t _ => play (t+1)) B N y
#print axioms moving180

theorem fixed180 (B : ℝ) (pos : 0 ≤ B) (N : ℕ)
    (law : ∀ t, ∑ i : Fin k, μ {ω | play (t+1) ω = i} = 1)
    (nonneg : ∀ A, 0 ≤ μ A) :
    ∃ i : Fin k, (2 + B * (1 - 1 / (k : ℝ))) * (N : ℝ) ≤
      moving180 μ play B N (fun _ => i) := by
  classical
  let count := fun i : Fin k => ∑ t ∈ Finset.range N, μ {ω | play (t+1) ω = i}
  obtain ⟨i,_,h⟩ := Finset.exists_min_image Finset.univ count Finset.univ_nonempty
  have total : ∑ j : Fin k, count j = (N : ℝ) := by
    unfold count
    rw [Finset.sum_comm]
    simp [law]
  have b := Finset.sum_le_sum h
  rw [total] at b
  have small : count i ≤ (N : ℝ) / (k : ℝ) := by
    apply (le_div_iff₀ (by exact_mod_cast (NeZero.pos k) : 0 < (k : ℝ))).mpr
    simpa [mul_comm] using b
  have cost : bill179 μ (fun t _ => play (t+1)) B N (fun _ => i) =
      B * ((N : ℝ) - count i) := by
    unfold bill179 count
    rw [← Finset.mul_sum,Finset.sum_sub_distrib]
    simp
  have motion : 0 ≤ ∑ t ∈ Finset.range N, μ {ω | play (t+1) ω ≠ play t ω} :=
    Finset.sum_nonneg (fun _ _ => nonneg _)
  refine ⟨i,?_⟩
  rw [moving180,cost]
  have eq : (2 + B * (1 - 1 / (k : ℝ))) * (N : ℝ) =
      2 * N + B * ((N : ℝ) - N / (k : ℝ)) := by ring
  rw [eq]
  exact add_le_add (le_add_of_nonneg_right motion)
    (mul_le_mul_of_nonneg_left (sub_le_sub_left small _) pos)
#print axioms fixed180

omit [NeZero k] in
theorem static180 (B : ℝ) (N : ℕ) (draw : Ω → Fin k)
    (zero : μ ∅ = 0) (uniform : ∀ i, μ {ω | draw ω = i} = 1 / (k : ℝ))
    (y : Word169 k) :
    moving180 μ (fun _ => draw) B N y =
      (1 + B * (1 - 1 / (k : ℝ)) / 2) * (2 * (N : ℝ)) := by
  rw [moving180,equalizer179 μ (fun _ _ => draw) B N (fun _ _ => uniform)]
  simp [zero]
  ring
#print axioms static180
end Game

section Recovery
variable {I V : Type} [DecidableEq V] (m : ℕ → I → Option V) (v : V)
  {k : ℕ} (q : Fin k → I) (lag : ℕ)

def delayed180 (q : Fin k → I) (lag t : ℕ) :=
  report177 m q (slot178 k) (t-lag)
#print axioms delayed180

omit [DecidableEq V] in
theorem causal180 (t : ℕ) (i : Fin k) : (delayed180 m q lag t i).1 ≤ t :=
  (causal177 (slot178 k) (t-lag) i).trans (Nat.sub_le t lag)
#print axioms causal180

theorem safety180 (t : ℕ)
    (ok : barrier174 v (delayed180 m q lag) (epoch179 m v q t) t = true) :
    ∀ i, m t (q i) = some v :=
  safeEpoch175 m v q _ (fun _ _ => rfl) (causal180 m q lag) _ (valid179 m v q) t ok
#print axioms safety180

theorem stable180 {a t : ℕ} (le : a ≤ t)
    (good : ∀ i s, a ≤ s → s ≤ t → m s (q i) = some v) : epoch179 m v q t ≤ a := by
  induction le with
  | refl => exact epochBound179 m v q a
  | @step t le ih =>
    have h : ready179 m v q (t+1) = true := by
      rw [ready179,decide_eq_true_eq]
      exact fun i => good i (t+1) (Nat.le.step le) le_rfl
    rw [epoch179,if_pos h]
    exact ih (fun i s lo hi => good i s lo (by omega))
#print axioms stable180

theorem liveWindow180 (n : ℕ)
    (good : ∀ i s, n*(k+1) ≤ s → s ≤ n*(k+1)+k+lag → m s (q i) = some v) :
    barrier174 v (delayed180 m q lag) (epoch179 m v q (n*(k+1)+k+lag))
      (n*(k+1)+k+lag) = true := by
  let t := n*(k+1)+k
  let epoch := fun s => epoch179 m v q (s+lag)
  have w := schedule178 m v q epoch n (stable180 m v q (by omega) good)
    (fun i s lo hi => good i s lo (by omega))
  have hit := reconnect177 m v q (slot178 k) epoch t w
  change barrier174 v (report177 m q (slot178 k)) (epoch t) (t+lag-lag) = true
  rw [Nat.add_sub_cancel]
  exact hit
#print axioms liveWindow180

theorem restart180 (loss : ∀ N, ∃ t ≥ N, ∃ i, m t (q i) ≠ some v)
    (blocks : ∀ N, ∃ n ≥ N,
      ∀ i s, n*(k+1) ≤ s → s ≤ n*(k+1)+k+lag → m s (q i) = some v) :
    ∀ N, ∃ t ≥ N, barrier174 v (delayed180 m q lag) (epoch179 m v q t) t = false ∧
      ∃ s > t, barrier174 v (delayed180 m q lag) (epoch179 m v q s) s = true := by
  intro N
  obtain ⟨t,ht,i,bad⟩ := loss N
  obtain ⟨n,hn,good⟩ := blocks (t+1)
  refine ⟨t,ht,?_,n*(k+1)+k+lag,by rw [Nat.mul_add,Nat.mul_one]; omega,
    liveWindow180 m v q lag n good⟩
  cases e : barrier174 v (delayed180 m q lag) (epoch179 m v q t) t with
  | false => rfl
  | true => exact False.elim (bad (safety180 m v q lag t e i))
#print axioms restart180
end Recovery
end
end KUOS.Architecture.DependentOriginationEtaV180
