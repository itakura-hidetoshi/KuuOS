import KUOS.Architecture.DependentOriginationEtaV174
import Mathlib.Topology.MetricSpace.HausdorffAlexandroff

/-! Intrinsic detection depths, naturality across cuts, tail towers and renewal.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV175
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
section Propagation
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)


open scoped Classical

def depth175 (x : X) : Option ℕ :=
  if h : ∃ n, reached173 p n x then some (Nat.find h) else none
#print axioms depth175

theorem depthSpec175 (x : X) (n : ℕ) :
    depth175 p x = some n ↔ reached173 p n x ∧ ∀ m < n, ¬ reached173 p m x := by
  unfold depth175
  split
  · rename_i h
    rw [Option.some.injEq]
    constructor
    · rintro rfl
      exact ⟨Nat.find_spec h,fun _ e => Nat.find_min h e⟩
    · rintro ⟨a,b⟩
      exact le_antisymm (Nat.find_min' h a)
        (le_of_not_gt (fun z => b _ z (Nat.find_spec h)))
  · rename_i h
    exact iff_of_false (by simp) (fun e => h ⟨n,e.1⟩)
#print axioms depthSpec175

theorem absent175 (x : X) :
    depth175 p x = none ↔ ∀ n, ¬ reached173 p n x := by
  unfold depth175
  split
  · rename_i h
    obtain ⟨n,hn⟩ := h
    exact iff_of_false (by simp) (fun e => e n hn)
  · rename_i h
    exact iff_of_true rfl (fun n hn => h ⟨n,hn⟩)
#print axioms absent175

theorem mono175 {m n : ℕ} (h : m ≤ n) (x : X) (z : reached173 p m x) :
    reached173 p n x := by
  induction h with
  | refl => exact z
  | step _ ih => rw [reached173]; exact Or.inl ih
#print axioms mono175

def detects175 (S : Set X) (x : X) (u : p.app x ≅ p.app x) :=
  ∃ y ∈ S, (∃ f : y ⟶ x, F.map f ◁ u.hom ≠ 𝟙 _) ∨ (∃ f : x ⟶ y, u.hom ▷ G.map f ≠ 𝟙 _)
#print axioms detects175

def finiteCut175 :=
  ∀ S : Set X, S.Nonempty → ∃ x ∈ S, reached173 p 0 x ∨
    ∃ T : Finset X, (∀ y ∈ T, y ∉ S) ∧
      ∀ u : p.app x ≅ p.app x, u.hom ≠ 𝟙 _ → detects175 p (↑T) x u
#print axioms finiteCut175

theorem cover175 (cut : finiteCut175 p) : covers173 p := by
  intro a
  by_contra bad
  let S : Set X := {x | ¬ ∃ n, reached173 p n x}
  obtain ⟨x,hx,h⟩ := cut S ⟨a,bad⟩
  apply hx
  rcases h with h|⟨T,out,hit⟩
  · exact ⟨0,h⟩
  have bound : ∃ n, ∀ y ∈ T, reached173 p n y := by
    have aux : ∀ U : Finset X, (∀ y ∈ U, y ∉ S) → ∃ n, ∀ y ∈ U, reached173 p n y := by
      intro U
      induction U using Finset.induction_on with
      | empty => exact fun _ => ⟨0,by simp⟩
      | @insert y U _ ih =>
        intro e
        obtain ⟨m,hm⟩ := not_not.mp (show ¬ ¬ ∃ n, reached173 p n y from e y (by simp))
        obtain ⟨n,hn⟩ := ih (fun z hz => e z (Finset.mem_insert_of_mem hz))
        refine ⟨max m n,?_⟩
        intro z hz
        rcases Finset.mem_insert.mp hz with rfl|h
        · exact mono175 p (le_max_left _ _) _ hm
        · exact mono175 p (le_max_right _ _) _ (hn z h)
    exact aux T out
  obtain ⟨n,hn⟩ := bound
  refine ⟨n+1,?_⟩
  rw [reached173]
  right
  intro u l r
  by_contra ne
  obtain ⟨y,hy,d⟩ := hit u ne
  rcases d with ⟨f,df⟩|⟨f,df⟩
  · exact df (l y (hn y hy) f)
  · exact df (r y (hn y hy) f)
#print axioms cover175

def naturalCut175 :=
  ∀ S : Set X, S.Nonempty → ∃ x ∈ S, ∀ u : p.app x ≅ p.app x, u.hom ≠ 𝟙 _ →
    (∀ f : x ⟶ x, F.map f ◁ u.hom ≫ (p.naturality f).hom =
        (p.naturality f).hom ≫ u.hom ▷ G.map f) → detects175 p Sᶜ x u
#print axioms naturalCut175

theorem force175 (cut : naturalCut175 p) (w : p ≅ p) (a : X) :
    w.hom.as.app a = 𝟙 _ := by
  by_contra bad
  let S : Set X := {x | w.hom.as.app x ≠ 𝟙 _}
  obtain ⟨x,hx,test⟩ := cut S ⟨a,bad⟩
  let u : p.app x ≅ p.app x :=
    { hom := w.hom.as.app x
      inv := w.inv.as.app x
      hom_inv_id := congrArg (fun m => m.as.app x) w.hom_inv_id
      inv_hom_id := congrArg (fun m => m.as.app x) w.inv_hom_id }
  obtain ⟨y,hy,d⟩ := test u hx (fun f => w.hom.as.naturality f)
  have eq : w.hom.as.app y = 𝟙 _ := not_not.mp hy
  rcases d with ⟨f,df⟩|⟨f,df⟩
  · apply df
    apply (cancel_mono (p.naturality f).hom).mp
    change F.map f ◁ w.hom.as.app x ≫ _ = _
    rw [w.hom.as.naturality f,eq,Bicategory.id_whiskerRight,Category.comp_id,Category.id_comp]
  · apply df
    apply (cancel_epi (p.naturality f).hom).mp
    change _ ≫ w.hom.as.app x ▷ G.map f = _
    rw [← w.hom.as.naturality f,eq,Bicategory.whiskerLeft_id,Category.id_comp,Category.comp_id]
#print axioms force175

end Propagation
section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket






def siteDepth175 (h : i ≤ j) (r : Br i j) (A : Extensions (J j) E) :=
  depth175 (((observe (path159 hc f r h)).app A).hom)
#print axioms siteDepth175

theorem resolve175 (h : i ≤ j) (r : Br i j)
    (cut : ∀ A : Extensions (J j) E, finiteCut175 (((observe (path159 hc f r h)).app A).hom)) :
    resolved173 hc f h r ∧ ∀ A b, ∃ n, siteDepth175 hc f h r A b = some n := by
  have all : resolved173 hc f h r := fun A => cover175 _ (cut A)
  refine ⟨all,?_⟩
  intro A b
  unfold siteDepth175 depth175
  rw [dif_pos (all A b)]
  exact ⟨_,rfl⟩
#print axioms resolve175

def cut175 (h : i ≤ j) (r : Br i j) :=
  ∀ A : Extensions (J j) E, naturalCut175 (((observe (path159 hc f r h)).app A).hom)
#print axioms cut175

theorem root175 (h : i ≤ j) (r : Br i j) (hR : cut175 hc f h r) :
    independent163 hc f h := by
  apply (oneRoot164 hc f h r).mp
  intro z _ A b
  let a := ((observe (path159 hc f r h)).app A).hom
  let w : a ≅ a :=
    { hom := ((restrictIso z).hom.as.app A).hom
      inv := ((restrictIso z).inv.as.app A).hom
      hom_inv_id := congrArg (fun m => (m.as.app A).hom) (restrictIso z).hom_inv_id
      inv_hom_id := congrArg (fun m => (m.as.app A).hom) (restrictIso z).inv_hom_id }
  exact force175 a (hR A) w b
#print axioms root175

theorem independent175 (h : i ≤ j) (r : Br i j)
    (ok : j ≤ i + 3 ∨ resolved173 hc f h r ∨ cut175 hc f h r) :
    independent163 hc f h := by
  rcases ok with a|a|a
  · exact short165 hc f h r a
  · exact root173 hc f h r a
  · exact root175 hc f h r a
#print axioms independent175

theorem separate175 (h : i ≤ j) (r : Br i j)
    (ok : j ≤ i + 3 ∨ resolved173 hc f h r ∨ cut175 hc f h r)
    {Z : prefix158 (source158 hc f) i j h ⟶ trSite hc (prefix158 (site158 f) i j h)}
    (p q : path159 hc f r h ⟶ Z)
    (eq : ∀ {W : prefix158 (source158 hc f) i j h ⟶ trSite hc (prefix158 (site158 f) i j h)}
      (a : W ⟶ path159 hc f r h), invariant172 hc f h r a → a ≫ p = a ≫ q) :
    p = q := (separates172 hc f h r).mp (independent175 hc f h r ok) p q eq
#print axioms separate175

theorem pentagon175 {m : ℕ} (h : i ≤ m) (a : Br i j) (b : Br j k)
    (c : Br k l) (d : Br l m)
    (good : cut175 hc f h (.fork (.fork (.fork a b) c) d)) :
    let x := spin161 hc f h (.left (.top a b c) d)
    let y := spin161 hc f h (.top a (.fork b c) d)
    let z := spin161 hc f h (.right a (.top b c d))
    let u := spin161 hc f h (.top (.fork a b) c d)
    let v := spin161 hc f h (.top a b (.fork c d))
    let w := residue172 x y z u v
    w = Iso.refl _ := by
  intro x y z u v w
  have ind := root175 hc f h (.fork (.fork (.fork a b) c) d) good
  have atom {s t : Br i m} (e : Spin161 s t) :
      Route160 (move161 hc f h) s t (spin161 hc f h e) := .atom ⟨e,rfl⟩
  apply (residualLaw172 x y z u v).1.mp
  exact ind _ _ _ _ (.cat (atom (.top (.fork a b) c d)) (atom (.top a b (.fork c d))))
    (.cat (atom (.left (.top a b c) d)) (.cat (atom (.top a (.fork b c) d)) (atom (.right a (.top b c d)))))
#print axioms pentagon175

theorem universal175 (h : i ≤ j) (r : Br i j) (good : j ≤ i + 3 ∨ resolved173 hc f h r ∨ cut175 hc f h r)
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
  have d := independent175 hc f h r good
  have ok : invariant172 hc f h r (𝟙 _) := by
    intro x y s
    rw [(elementary165 hc f h r).mp ((oneRoot164 hc f h r).mpr d) x y s,
      Iso.refl_hom,Category.comp_id]
  exact universal172 hc f h r (𝟙 _) ok F
#print axioms universal175

theorem obstruction175 (h : i ≤ j) (r : Br i j) (bad : ¬ independent163 hc f h) :
    i + 3 < j ∧ ¬ cut175 hc f h r ∧
    ∃ A b, siteDepth175 hc f h r A b = none := by
  obtain ⟨⟨A,b,no⟩,_⟩ := obstruct174 hc f h r bad
  exact ⟨lt_of_not_ge (fun e => bad (short165 hc f h r e)),
    fun e => bad (root175 hc f h r e),A,b,(absent175 _ _).mpr no⟩
#print axioms obstruction175

end Sites

section Tower
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)

theorem split175 (k : X 0 ⟶ X 1) (z : d 0 ≫ k ≅ 𝟙 (X 1)) :
    Nonempty ((k ≫ d 0) ≫ (k ≫ d 0) ≅ k ≫ d 0) := by
  exact ⟨(α_ k (d 0) (k ≫ d 0)) ≪≫ Bicategory.whiskerLeftIso k
    ((α_ (d 0) k (d 0)).symm ≪≫ Bicategory.whiskerRightIso z (d 0) ≪≫ (λ_ (d 0)))⟩
#print axioms split175

variable (tailLift : ∀ n (a : X 1 ⟶ X (n+1)), ∃ b,
    Nonempty ((transition161 X d (X 1) (n+1)).obj b ≅ a))
include tailLift

theorem tail175 : inAll169 X d (d 0) := by
  intro n
  cases n with
  | zero => exact ⟨d 0,⟨Iso.refl _⟩⟩
  | succ n =>
    induction n with
    | zero =>
      rw [down169,down169]
      exact ⟨𝟙 _,⟨λ_ (d 0)⟩⟩
    | succ n ih =>
      obtain ⟨a,⟨h⟩⟩ := ih
      obtain ⟨b,⟨z⟩⟩ := tailLift n a
      rw [down169]
      exact ⟨b,⟨(down169 X d (X 1) (n+1)).mapIso z ≪≫ h⟩⟩
#print axioms tail175

variable [∀ T n, (transition161 X d T n).Full] [∀ T n, (transition161 X d T n).Faithful]

theorem apex175 :
    ∃ P : View166 X d (X 1), Nonempty (P.obj 0 ≅ d 0) ∧
      ∀ T, (cone167 X d P T).IsEquivalence := by
  apply intersection169 X d (d 0) (tail175 X d tailLift)
  · intro T a ha
    obtain ⟨b,⟨z⟩⟩ := ha 1
    rw [down169,down169] at z
    exact ⟨b,⟨z⟩⟩
  · intro T a b
    exact ⟨(transition161 X d T 0).map_injective, (transition161 X d T 0).map_surjective⟩
#print axioms apex175

end Tower
section Five
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {Y : Tower159 H} (p q : Y ⟶ Y)

variable {U : Type} [TopologicalSpace U] [T2Space U]
  (readout : ∀ n (Z : B n), (Y.obj n ⟶ Z) → U)
  {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)


theorem raw175 (n : ℕ) [MetricSpace (Raw171 H p q n)] [CompactSpace (Raw171 H p q n)]
    [Nonempty (Raw171 H p q n)] :
    ∃ D : Set.range (joint174 i) → Raw171 H p q n, Continuous D ∧ Function.Surjective D := by
  obtain ⟨f,c,h⟩ := exists_nat_bool_continuous_surjective_of_compact (Raw171 H p q n)
  refine ⟨fun x => f x.val.1,c.comp (continuous_fst.comp continuous_subtype_val),?_⟩
  intro x
  obtain ⟨w,hw⟩ := h x
  refine ⟨⟨joint174 i (w,w),⟨(w,w),rfl⟩⟩,?_⟩
  change f (code166 i w) = x
  rw [faithful166,hw]
#print axioms raw175

theorem rawIff175 (n : ℕ) [MetricSpace (Raw171 H p q n)] :
    (∃ D : Set.range (joint174 i) → Raw171 H p q n, Continuous D ∧ Function.Surjective D) ↔
      Nonempty (Raw171 H p q n) ∧ CompactSpace (Raw171 H p q n) := by
  constructor
  · rintro ⟨D,c,h⟩
    let w : ℕ → Bool := fun _ => false
    letI : CompactSpace (Set.range (joint174 i)) := isCompact_iff_compactSpace.mp (compact174 i)
    exact ⟨⟨D ⟨_,⟨(w,w),rfl⟩⟩⟩,compact173 D h c⟩
  · rintro ⟨h,c⟩
    exact raw175 H p q i n
#print axioms rawIff175

end Five

section Learning

def flip175 : ℕ → Bool
  | 0 => false
  | n+1 => !(flip175 n)
#print axioms flip175

def pool175 (_ : ℕ) : Finset (Finset Bool) := {{false},{true}}
#print axioms pool175

def noise175 (_ : Unit) (n : ℕ) (A : Finset Bool) : ℕ :=
  if A = {flip175 (n+1)} then 0 else 1
#print axioms noise175

def play175 (seen : ℕ → Finset Bool → Bool) :=
  play171 pool175 (signal172 (fun _ _ => 0) (fun _ => 0) seen)
    (fun _ => 0) noise175 {false} ()
#print axioms play175

theorem choice175 (seen : ℕ → Finset Bool → Bool) (n : ℕ) :
    play175 seen n = {flip175 n} := by
  cases n with
  | zero => rfl
  | succ n =>
    let F := signal172 (fun _ _ => 0) (fun _ => 0) seen
    have mem (A : Finset Bool) (m : ℕ) :
        memory172 (fun _ _ => 0) (fun _ => 0) seen m A = 0 := by
      induction m with
      | zero => rfl
      | succ m ih => rw [memory172,ih]; simp
    have pred (A : Finset Bool) : prediction171 F (fun _ => 0) n A = 0 := by
      have e : prediction171 F (fun _ => 0) n A =
          memory172 (fun _ _ => 0) (fun _ => 0) seen n A := by cases n <;> rfl
      exact e.trans (mem A n)
    have hit : ({flip175 (n+1)} : Finset Bool) ∈ pool175 n := by
      cases flip175 (n+1) <;> simp [pool175]
    have best : play175 seen (n+1) ∈ pool175 n ∧
        score171 F (fun _ => 0) noise175 () n (play175 seen (n+1)) ≤
        score171 F (fun _ => 0) noise175 () n {flip175 (n+1)} := by
      have h : (pool175 n).Nonempty := ⟨_,hit⟩
      unfold play175
      rw [play171,dif_pos h]
      have t := (Finset.exists_min_image (pool175 n) (score171 F (fun _ => 0) noise175 () n) h).choose_spec
      exact ⟨t.1,t.2 _ hit⟩
    obtain ⟨a,b⟩ := best
    have card : (play175 seen (n+1)).card = 1 := by
      simp only [pool175,Finset.mem_insert,Finset.mem_singleton] at a
      rcases a with e|e <;> rw [e,Finset.card_singleton]
    by_contra bad
    simp [score171,pred,card,noise175,bad] at b
#print axioms choice175

theorem cost175 (seen : ℕ → Finset Bool → Bool) (N : ℕ) :
    total165 (fun _ _ => 0) (play175 seen) N = 3*N ∧
    total165 (fun _ _ => 0) (fun _ : ℕ => ({false} : Finset Bool)) N = 2*N := by
  induction N with
  | zero => simp [total165]
  | succ n ih =>
    obtain ⟨a,b⟩ := ih
    unfold total165 at a b ⊢
    have flip : flip175 (n+1) = (!(flip175 n)) := by rw [flip175]
    have step (z : Bool) : (({!z} : Finset Bool) \ {z}).card = 1 := by
      cases z <;> decide
    rw [Finset.sum_range_succ,Finset.sum_range_succ,a,b,balance165,balance165,
      choice175,choice175,flip,step]
    simp only [Finset.card_singleton,Finset.sdiff_self,Finset.card_empty]
    omega
#print axioms cost175

theorem sharp175 (seen : ℕ → Finset Bool → Bool) (a b K : ℕ)
    (bound : ∀ N, b * total165 (fun _ _ => 0) (play175 seen) N ≤
      a * total165 (fun _ _ => 0) (fun _ : ℕ => ({false} : Finset Bool)) N + K) :
    3*b ≤ 2*a := by
  have h := bound (K+1)
  rw [(cost175 seen _).1,(cost175 seen _).2,← Nat.mul_assoc,← Nat.mul_assoc] at h
  by_contra bad
  have e := Nat.mul_le_mul_right (K+1) (show a*2+1 ≤ b*3 by omega)
  rw [Nat.add_mul,one_mul] at e
  omega
#print axioms sharp175

end Learning


section Reports
variable {I V : Type} [DecidableEq V] (m : ℕ → I → Option V) (v : V)
    {k : ℕ} (q : Fin k → I) (report : ℕ → Fin k → ℕ × Option V)


variable (valid : ∀ n i, (report n i).2 = m (report n i).1 (q i))
  (causal : ∀ t i, (report t i).1 ≤ t)
  (fair : ∀ e i, ∃ N, ∀ t, N ≤ t → e ≤ (report t i).1)
include valid causal fair

theorem renewal175 (stable : ∀ e i s t, e ≤ s → s ≤ t →
    m s (q i) = some v → m t (q i) = some v) :
    (∃ e N, ∀ t ≥ N, barrier174 v report e t = true) ↔
      ∃ N, ∀ t ≥ N, ∀ i, m t (q i) = some v := by
  constructor
  · rintro ⟨e,N,h⟩
    exact ⟨N,fun t ht => sound174 m v q report valid e t (causal t)
      (fun i s => stable e i s t) (h t ht)⟩
  · rintro ⟨e,h⟩
    exact ⟨e,live174 m v q report valid e (fun i s hs => h s hs i) (fair e)⟩
#print axioms renewal175

omit fair in
theorem safeEpoch175 (epoch : ℕ → ℕ)
    (invalidate : ∀ t i s, s ≤ t → m s (q i) = some v → m t (q i) ≠ some v → s < epoch t)
    (t : ℕ) (h : barrier174 v report (epoch t) t = true) :
    ∀ i, m t (q i) = some v := by
  apply sound174 m v q report valid _ t (causal t) _ h
  intro i s fresh past good
  by_contra bad
  exact (not_lt_of_ge fresh) (invalidate t i s past good bad)
#print axioms safeEpoch175

theorem eventual175 (epoch : ℕ → ℕ)
    (invalidate : ∀ t i s, s ≤ t → m s (q i) = some v → m t (q i) ≠ some v → s < epoch t)
    (bounded : ∃ E, ∀ t, epoch t ≤ E) :
    (∃ N, ∀ t ≥ N, barrier174 v report (epoch t) t = true) ↔
      ∃ N, ∀ t ≥ N, ∀ i, m t (q i) = some v := by
  constructor
  · rintro ⟨N,h⟩
    exact ⟨N,fun t ht => safeEpoch175 m v q report valid causal epoch invalidate t (h t ht)⟩
  · rintro ⟨e,h⟩
    obtain ⟨E,he⟩ := bounded
    obtain ⟨N,hN⟩ := live174 m v q report valid (max E e)
      (fun i s hs => h s (le_trans (le_max_right _ _) hs) i) (fair _)
    refine ⟨N,?_⟩
    intro t ht
    have z := hN t ht
    rw [barrier174,decide_eq_true_eq] at z ⊢
    exact fun i => ⟨le_trans (he t) (le_trans (le_max_left _ _) (z i).1),(z i).2⟩
#print axioms eventual175

end Reports
end
end KUOS.Architecture.DependentOriginationEtaV175
