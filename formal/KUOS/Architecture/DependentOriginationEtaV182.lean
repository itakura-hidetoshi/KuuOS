import KUOS.Architecture.DependentOriginationEtaV181

/-! Jointly detecting cells, varying towers, repeated observations and resource clocks.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV182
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
open KUOS.Architecture.DependentOriginationEtaV180
set_option maxHeartbeats 2300000


open KUOS.Architecture.DependentOriginationEtaV181
section Center
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {U V W : D}


def separates182 (U : D) (P : (U ⟶ U) → Prop) :=
  ∀ a b : 𝟙 U ⟶ 𝟙 U, (∀ (g : U ⟶ U), P g → ∀ m : g ⟶ 𝟙 U, m ≫ a = m ≫ b) → a = b
#print axioms separates182

theorem cells182 (z : 𝟙 U ≅ 𝟙 U) (P : (U ⟶ U) → Prop) (sep : separates182 U P) :
    z = Iso.refl _ ↔ ∀ (g : U ⟶ U), P g → ∀ m : g ⟶ 𝟙 U,
      ((center181 U z).val U g).hom ≫ m = m := by
  have key (g : U ⟶ U) (m : g ⟶ 𝟙 U) :
      ((center181 U z).val U g).hom ≫ m = m ≫ z.hom := by
    have h := actNatural181 z m
    rw [actId181] at h
    exact h.symm
  constructor
  · intro h g _ m
    rw [key,h,Iso.refl_hom,Category.comp_id]
  · intro h
    apply Iso.ext
    apply sep
    intro g hg m
    rw [← key,Iso.refl_hom,Category.comp_id]
    exact h g hg m
#print axioms cells182

theorem split182 (g : U ⟶ U) (m : g ⟶ 𝟙 U) [Epi m]
    (rigid : ∀ q : g ≅ g, (∀ a : g ⟶ g, a ≫ q.hom = q.hom ≫ a) → q = Iso.refl _) :
    probe181 U := by
  refine ⟨U,𝟙 U,𝟙 U,⟨ρ_ _⟩,?_⟩
  intro z _
  have e := actNatural181 z m
  rw [actId181,rigid _ (fun a => actNatural181 z a),Iso.refl_hom,Category.id_comp] at e
  apply Iso.ext
  apply (cancel_epi m).mp
  rw [e,Iso.refl_hom,Category.comp_id]
#print axioms split182

end Center

section Detection
universe a b c
variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
  {E : Type w} [Bicategory.{u,u} E] {D : Type a} [Bicategory.{c,b} D]
  {F G : Pseudofunctor D (Extensions J E)}
  (e : Bicategory.Equivalence F G)


def tests182 (z : e.hom ≅ e.hom) :=
  ∀ (A : D) (b : Index K), let U := value181 F A b;
    ∃ P : (U ⟶ U) → Prop, separates182 U P ∧ ∀ (g : U ⟶ U), P g →
      ∀ m : g ⟶ 𝟙 U, (act181 (local181 e z A b) g).hom ≫ m = m
#print axioms tests182

theorem detect182 (z : e.hom ≅ e.hom) : z = Iso.refl _ ↔ tests182 e z := by
  constructor
  · intro h A b
    have eq : local181 e z A b = Iso.refl _ :=
      Iso.ext ((scalarTest180 e z).mp h A b)
    have sep : separates182 (value181 F A b) (fun _ => True) := by
      intro a c ha
      simpa using ha (𝟙 (value181 F A b)) trivial (𝟙 _)
    exact ⟨_,sep,(cells182 _ _ sep).mp eq⟩
  · intro h
    apply (witness181 e z).mpr
    intro A b
    obtain ⟨P,sep,ok⟩ := h A b
    refine ⟨_,𝟙 _,𝟙 _,⟨ρ_ _⟩,?_⟩
    rw [actId181]
    exact (cells182 _ P sep).mpr ok
#print axioms detect182

def read182 (p : F ⟶ G)
    (_ok : invertible180 p) (z : p ≅ p) : Prop := by
  exact ∀ (a : Bicategory.Equivalence F G) (h : a.hom = p),
    tests182 a (h.symm ▸ z)
#print axioms read182

theorem readIff182 (p : F ⟶ G) (ok : invertible180 p) (z : p ≅ p) :
    read182 p ok z ↔ z = Iso.refl _ := by
  constructor
  · obtain ⟨a,rfl⟩ := ok
    intro h
    exact (detect182 a z).mpr (h a rfl)
  · intro hz a ha
    subst p
    exact (detect182 a z).mp hz
#print axioms readIff182
end Detection

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket


theorem rotation182 (h : i ≤ j) (r : Br i j) :
    balance181 hc f h r ↔ ∀ (x y : Br i j) (s : Spin161 x y),
      read182 _ (path180 hc f h r) (defect165 hc f h r s) := by
  simp only [individual181,readIff182]
#print axioms rotation182


theorem coreRoutes182 (h : i ≤ j) (r : Br i j) :
    balance181 hc f h r ↔
      ∀ (x y : Br i j) (s : Spin161 x y) (A : Extensions (J j) E)
        (b : Index (K i)), b ∈ core176 (((observe (path159 hc f r h)).app A).hom) →
        ((restrictIso (spin161 hc f h s ≪≫ route165 hc f h y r)).hom.as.app A).hom.as.app b =
        ((restrictIso (route165 hc f h x r)).hom.as.app A).hom.as.app b := by
  constructor
  · intro bal x y s A b _
    have eq := (individual181 hc f h r).mp bal x y s
    have m := congrArg (fun z : path159 hc f r h ≅ path159 hc f r h =>
      (route165 hc f h x r).hom ≫ z.hom) eq
    have p : spin161 hc f h s ≪≫ route165 hc f h y r = route165 hc f h x r := by
      apply Iso.ext
      simpa [defect165] using m
    rw [p]
  · intro test
    rw [individual181,← elementary165 hc f h r,oneRoot164 hc f h r,coreTest177 hc f h r]
    intro x y s A b hb
    let p := route165 hc f h x r
    have a := test x y s A b hb
    change ((restrictIso p).inv.as.app A).hom.as.app b ≫
      ((restrictIso (spin161 hc f h s ≪≫ route165 hc f h y r)).hom.as.app A).hom.as.app b = _
    rw [a]
    exact congrArg (fun m => (m.as.app A).hom.as.app b) (restrictIso p).inv_hom_id
#print axioms coreRoutes182

theorem universal182 (h : i ≤ j) (r : Br i j)
    (test : ∀ (x y : Br i j) (s : Spin161 x y),
      read182 _ (path180 hc f h r) (defect165 hc f h r s))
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
  exact balanced181 hc f h r ((rotation182 hc f h r).mpr test) F
#print axioms universal182
end Sites

section Towers
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  (R : ∀ n, B n ⥤ B (n+1)) (e : ∀ n, R n ⋙ H n ≅ 𝟭 (B n))


def restore182 (n : ℕ) [(H n).Full] [(H n).Faithful] (x : B (n+1)) :
    (R n).obj ((H n).obj x) ≅ x :=
  (H n).preimageIso ((e n).app ((H n).obj x))
#print axioms restore182

theorem lifts182 [∀ n, (H n).Full] [∀ n, (H n).Faithful] (P Q : Tower159 H) :
    live180 H P Q ∧ ∀ n, (H n).map (restore182 H R e n (P.obj (n+1))).hom =
      (e n).hom.app ((H n).obj (P.obj (n+1))) := by
  have lift (n : ℕ) (x : B (n+1)) :
      (H n).map (restore182 H R e n x).hom = (e n).hom.app ((H n).obj x) := by
    unfold restore182
    change (H n).map ((H n).preimage _) = _
    exact (H n).map_preimage _
  refine ⟨recover181 H R e P Q (fun n => restore182 H R e n _)
    (fun n => restore182 H R e n _) (fun n => lift n _) (fun n => lift n _) ?_,
    fun n => lift n _⟩
  intro n a
  apply (H n).map_injective
  rw [Functor.map_comp,Functor.map_comp,lift,lift]
  exact (e n).hom.naturality ((H n).map a)
#print axioms lifts182

variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)


theorem limit182 (eqv : ∀ T n, (transition161 X d T n).IsEquivalence) :
    ∃ P : View166 X d (X 0), ∀ T, (cone167 X d P T).IsEquivalence := by
  letI := eqv
  apply apex181 X d (fun n => (transition161 X d (X 0) n).asEquivalence.inverse)
    (fun n => (transition161 X d (X 0) n).asEquivalence.counitIso)
  intro T Q S n
  let H := transition161 X d T n
  constructor
  · intro a b h
    exact H.map_injective h
  · intro a
    exact ⟨H.preimage a,H.map_preimage a⟩
#print axioms limit182

end Towers
section Repair
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)


theorem history182 {L : Type} (S : Set (Joint177 i)) (closed : IsClosed S)
    (x old menu : List L → ℕ → Joint177 i)
    (best : ∀ h j, best179 i S (x h j) (menu h j))
    (keep : ∀ h j, best179 i S (x h j) (old h j) → menu h j = old h j) :
    ∃ r : List L → ℕ → Joint177 i → Joint177 i, ∀ h j,
      r h j ∈ rules180 i S (x h j) (old h j) ∧ r h j (x h j) = menu h j := by
  have ex (h j) := (history180 i S closed (x h j) (old h j) (menu h j)).mpr
    ⟨best h j,keep h j⟩
  choose r a b using ex
  exact ⟨r,fun h j => ⟨a h j,b h j⟩⟩
#print axioms history182

theorem mean182 (p : ℕ → ℝ) (law : HasSum p 1) (w : ℕ) (L : ℝ) :
    HasSum (fun j => p j * (if j = w then 0 else L)) (L * (1 - p w)) := by
  have one : HasSum (fun j : ℕ => if j = w then p w * L else 0) (p w * L) :=
    by
      let a : ℕ → ℝ := fun j => if j = w then p w * L else 0
      have ha : HasSum a (a w) := hasSum_single w (fun j hj => by simp [a,hj])
      simpa [a] using ha
  have a := (law.mul_right L).sub one
  convert a using 1
  · funext j
    by_cases h : j = w <;> simp [h]
  · ring
#print axioms mean182

theorem rounds182 {k : ℕ} (B : ℝ) (pos : 0 ≤ B)
    (d n : ℕ → ℕ) (w x : ℕ → Fin k) (N : ℕ) :
    IsLeast (Set.range (fun y : ℕ → Fin k =>
      ∑ t ∈ Finset.range N, cost181 B (d t) (n t) (w t) (x t) (y t)))
      (∑ t ∈ Finset.range N, if x t = w t then 0 else d t * B + min 1 (n t * B)) := by
  have a (t) := reveal181 B pos (d t) (n t) (w t) (x t)
  choose y hy using fun t => (a t).1
  constructor
  · exact ⟨y,Finset.sum_congr rfl (fun t _ => hy t)⟩
  · rintro _ ⟨z,rfl⟩
    exact Finset.sum_le_sum (fun t _ => (a t).2 ⟨z t,rfl⟩)
#print axioms rounds182
end Repair

section Resources
variable (income spend : ℕ → ℕ)

def budget182 (t : ℕ) := income t - spend t
#print axioms budget182

theorem clock182 {a t : ℕ} (le : a ≤ t) :
    ticks181 (budget182 income spend) t = ticks181 (budget182 income spend) a +
      ∑ s ∈ Finset.Ico a t, if spend (s+1) < income (s+1) then 1 else 0 := by
  induction le with
  | refl => simp
  | @step t le ih =>
    rw [ticks181,ih,Finset.sum_Ico_succ_top le,Nat.add_assoc]
    simp [budget182]
#print axioms clock182

variable {I V : Type} [DecidableEq V] {k : ℕ} (m : ℕ → I → Option V) (v : V)
  (q : Fin k → I) (lag : ℕ → Fin k → ℕ)

def funded182 (t : ℕ) :=
  ∃ a ≤ t, (∀ i s, a ≤ s → s ≤ t → m s (q i) = some v) ∧ ∀ i,
    a ≤ t-lag t i ∧ 2*k+1 ≤
      ∑ s ∈ Finset.Ico a (t-lag t i), if spend (s+1) < income (s+1) then 1 else 0
#print axioms funded182

omit [DecidableEq V] in
theorem block182 (t : ℕ) (h : funded182 income spend m v q lag t) :
    block181 (budget182 income spend) m v q lag t := by
  obtain ⟨a,le,good,hi⟩ := h
  let u := ticks181 (budget182 income spend) a
  have div := Nat.mod_add_div u (k+1)
  have rem : u % (k+1) < k+1 := Nat.mod_lt u (by omega)
  refine ⟨a,le,good,u/(k+1)+1,?_,?_⟩
  · change u < _
    rw [Nat.add_mul,Nat.one_mul,Nat.mul_comm (u/(k+1))]
    exact lt_of_eq_of_lt div.symm (by rw [Nat.add_comm (u % (k+1))]; exact Nat.add_lt_add_left rem _)
  · intro i
    obtain ⟨l,r⟩ := hi i
    refine ⟨l,?_⟩
    rw [clock182 income spend l,Nat.add_mul,Nat.one_mul,Nat.mul_comm (u/(k+1))]
    unfold u at *
    omega
#print axioms block182

theorem restart182 (loss : ∀ N, ∃ t ≥ N, ∃ i, m t (q i) ≠ some v)
    (fund : ∀ N, ∃ s > N, funded182 income spend m v q lag s) :
    ∀ N, ∃ t ≥ N,
      barrier174 v (arrival181 (budget182 income spend) m q lag) (epoch179 m v q t) t = false ∧
      ∃ s > t, barrier174 v (arrival181 (budget182 income spend) m q lag)
        (epoch179 m v q s) s = true := by
  apply restart181 _ m v q lag loss
  intro N
  obtain ⟨s,h,r⟩ := fund N
  exact ⟨s,h,block182 income spend m v q lag s r⟩
#print axioms restart182
end Resources
end
end KUOS.Architecture.DependentOriginationEtaV182
