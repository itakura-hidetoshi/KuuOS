import KUOS.Architecture.DependentOriginationEtaV176
import Mathlib.Topology.MetricSpace.HausdorffAlexandroff

/-! Split generators, exact core tests, continuous repairs, bounded games and retries.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV177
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
section Propagation
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)


open scoped Classical




variable {D : Type d} [Bicategory.{g,e} D] {L M : D}
  (u : L ⟶ M) (r : M ⟶ L)

def action177 {T : D} (a : T ⟶ L) (z : u ≫ r ⟶ 𝟙 L) :
    (a ≫ u) ≫ r ⟶ a := (α_ a u r).hom ≫ a ◁ z ≫ (ρ_ a).hom
#print axioms action177

theorem natural177 {T : D} {a b : T ⟶ L} (z : u ≫ r ⟶ 𝟙 L) (e : a ⟶ b) :
    (e ▷ u) ▷ r ≫ action177 u r b z = action177 u r a z ≫ e := by
  unfold action177
  rw [← Category.assoc,Bicategory.associator_naturality_left,Category.assoc,
    ← Category.assoc (e ▷ (u ≫ r)),← Bicategory.whisker_exchange,
    Category.assoc,Bicategory.rightUnitor_naturality]
  simp only [Category.assoc]
#print axioms natural177

theorem cancel177 {T : D} {a b : T ⟶ L} (z : u ≫ r ⟶ 𝟙 L)
    [IsIso (a ◁ z)] : Function.Injective (fun e : a ⟶ b => e ▷ u) := by
  intro e f h
  change e ▷ u = f ▷ u at h
  haveI : IsIso (action177 u r a z) := by unfold action177; infer_instance
  apply (cancel_epi (action177 u r a z)).mp
  rw [← natural177,← natural177,h]
#print axioms cancel177


theorem retract177 {x y : X} (f : x ⟶ y) (s : y ⟶ x) (z : f ≫ s ≅ 𝟙 x) :
    link176 p y x := by
  let q : G.map f ≫ G.map s ≅ 𝟙 (G.obj x) :=
    (G.mapComp f s).symm ≪≫ G.map₂Iso z ≪≫ G.mapId x
  exact Or.inr ⟨f,cancel177 (G.map f) (G.map s) q.hom⟩
#print axioms retract177

theorem generated177 (legs : ∀ x, ∃ y, reached173 p 0 y ∧
    ∃ (f : x ⟶ y) (s : y ⟶ x), Nonempty (f ≫ s ≅ 𝟙 x)) : generated176 p := by
  intro x
  obtain ⟨y,h,f,s,⟨z⟩⟩ := legs x
  exact ⟨y,h,.tail .refl (retract177 p f s z)⟩
#print axioms generated177

theorem fullCore177 : core176 p = Set.univ ↔ ∀ x, ¬ reached173 p 0 x := by
  constructor
  · intro h x hx
    obtain ⟨u,ne,nat,_⟩ := greatest176 p x (by rw [h]; exact Set.mem_univ x)
    rw [reached173] at hx
    exact ne (hx u nat)
  · intro h
    have blind : blind176 p Set.univ := by
      intro x _
      have no := h x
      rw [reached173] at no
      by_contra bad
      apply no
      intro u nat
      by_contra ne
      apply bad
      refine ⟨u,ne,nat,?_⟩
      rintro ⟨y,hy,_⟩
      exact hy (Set.mem_univ y)
    exact Set.eq_univ_of_forall (fun x => ⟨_,blind,Set.mem_univ x⟩)
#print axioms fullCore177

theorem support177 (w : p ≅ p) :
    blind176 p {x | w.hom.as.app x ≠ 𝟙 _} := by
  intro x hx
  let u : p.app x ≅ p.app x :=
    { hom := w.hom.as.app x
      inv := w.inv.as.app x
      hom_inv_id := congrArg (fun m => m.as.app x) w.hom_inv_id
      inv_hom_id := congrArg (fun m => m.as.app x) w.inv_hom_id }
  refine ⟨u,hx,fun f => w.hom.as.naturality f,?_⟩
  rintro ⟨y,hy,d⟩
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
#print axioms support177

theorem outside177 (w : p ≅ p) (x : X) (out : x ∉ core176 p) :
    w.hom.as.app x = 𝟙 _ := by
  by_contra ne
  exact out ⟨_,support177 p w,ne⟩
#print axioms outside177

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








def splitGenerators177 (h : i ≤ j) (r : Br i j) :=
  ∀ (A : Extensions (J j) E) (x : Index (K i)), ∃ y,
    reached173 (((observe (path159 hc f r h)).app A).hom) 0 y ∧
    ∃ (a : x ⟶ y) (b : y ⟶ x), Nonempty (a ≫ b ≅ 𝟙 x)
#print axioms splitGenerators177

theorem site177 (h : i ≤ j) (r : Br i j) (legs : splitGenerators177 hc f h r) :
    generatedSite176 hc f h r ∧ clear176 hc f h r ∧ independent163 hc f h := by
  have g : generatedSite176 hc f h r := fun A => generated177 _ (legs A)
  have c := (site176 hc f h r g).2.1
  exact ⟨g,c,root175 hc f h r ((cut176 hc f h r).mpr c)⟩
#print axioms site177

theorem coreTest177 (h : i ≤ j) (r : Br i j) :
    independent163 hc f h ↔
      ∀ (x y : Br i j) (s : Spin161 x y) (A : Extensions (J j) E)
        (b : Index (K i)), b ∈ core176 (((observe (path159 hc f r h)).app A).hom) →
          ((restrictIso (defect165 hc f h r s)).hom.as.app A).hom.as.app b = 𝟙 _ := by
  constructor
  · intro d x y s A b _
    rw [(elementary165 hc f h r).mp ((oneRoot164 hc f h r).mpr d) x y s]
    rfl
  · intro test
    apply (oneRoot164 hc f h r).mp
    apply (elementary165 hc f h r).mpr
    intro x y s
    apply (detect163 hc f h _ _).mp
    intro A b
    by_cases e : b ∈ core176 (((observe (path159 hc f r h)).app A).hom)
    · exact test x y s A b e
    let z := defect165 hc f h r s
    let a := ((observe (path159 hc f r h)).app A).hom
    let w : a ≅ a :=
      { hom := ((restrictIso z).hom.as.app A).hom
        inv := ((restrictIso z).inv.as.app A).hom
        hom_inv_id := congrArg (fun m => (m.as.app A).hom) (restrictIso z).hom_inv_id
        inv_hom_id := congrArg (fun m => (m.as.app A).hom) (restrictIso z).inv_hom_id }
    exact outside177 a w b e
#print axioms coreTest177

theorem universal177 (h : i ≤ j) (r : Br i j) (good :
      ∀ (x y : Br i j) (s : Spin161 x y) (A : Extensions (J j) E)
        (b : Index (K i)), b ∈ core176 (((observe (path159 hc f r h)).app A).hom) →
          ((restrictIso (defect165 hc f h r s)).hom.as.app A).hom.as.app b = 𝟙 _)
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
  have d := (coreTest177 hc f h r).mpr good
  have ok : invariant172 hc f h r (𝟙 _) := by
    intro x y s
    rw [(elementary165 hc f h r).mp ((oneRoot164 hc f h r).mpr d) x y s,
      Iso.refl_hom,Category.comp_id]
  exact universal172 hc f h r (𝟙 _) ok F
#print axioms universal177

end Sites
section Splitting
variable {C : Type u} [Category.{v} C] {X L : C} (e : X ⟶ X) (j : L ⟶ X)

def equalizes177 :=
  j ≫ e = j ∧ ∀ (T : C) (a : T ⟶ X), a ≫ e = a → ∃! b : T ⟶ L, b ≫ j = a
#print axioms equalizes177

theorem split177 (idem : e ≫ e = e) :
    equalizes177 e j ↔ ∃ k : X ⟶ L, k ≫ j = e ∧ j ≫ k = 𝟙 L := by
  constructor
  · rintro ⟨hj,univ⟩
    obtain ⟨k,hk,_⟩ := univ X e idem
    refine ⟨k,hk,(univ L j hj).unique ?_ ?_⟩
    · rw [Category.assoc,hk,hj]
    · rw [Category.id_comp]
  · rintro ⟨k,hk,hj⟩
    refine ⟨by rw [← hk,← Category.assoc,hj,Category.id_comp],?_⟩
    intro T a ha
    refine ⟨a ≫ k,by change (a ≫ k) ≫ j = a; rw [Category.assoc,hk,ha],?_⟩
    intro b hb
    rw [← hb,Category.assoc,hj,Category.comp_id]
#print axioms split177

theorem unique177 {M : C} (l : M ⟶ X) (idem : e ≫ e = e)
    (h : equalizes177 e j) (g : equalizes177 e l) :
    ∃! z : L ≅ M, z.hom ≫ l = j := by
  obtain ⟨k,hk,hj⟩ := (split177 e j idem).mp h
  obtain ⟨r,hr,hl⟩ := (split177 e l idem).mp g
  let z : L ≅ M :=
    { hom := j ≫ r
      inv := l ≫ k
      hom_inv_id := by rw [Category.assoc,← Category.assoc r,hr,← Category.assoc,h.1,hj]
      inv_hom_id := by rw [Category.assoc,← Category.assoc k,hk,← Category.assoc,g.1,hl] }
  refine ⟨z,?_,?_⟩
  · change (j ≫ r) ≫ l = j
    rw [Category.assoc,hr,h.1]
  · intro w hw
    apply Iso.ext
    change w.hom = j ≫ r
    rw [← hw,Category.assoc,hl,Category.comp_id]
#print axioms unique177

end Splitting

section Repair
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

abbrev Joint177 := Set.range (joint174 i)
#print axioms Joint177

def pack177 (w : ℕ → Bool × Bool) : Joint177 i :=
  ⟨joint174 i (fun n => (w n).1,fun n => (w n).2),⟨_,rfl⟩⟩
#print axioms pack177

def unpack177 (x : Joint177 i) (n : ℕ) : Bool × Bool := (x.val.1 n,x.val.2.1 n)
#print axioms unpack177

theorem round177 (x : Joint177 i) : pack177 i (unpack177 i x) = x := by
  rcases x with ⟨_,⟨⟨a,b⟩,rfl⟩⟩
  apply Subtype.ext
  change joint174 i (code166 i a,code166 i b) = joint174 i (a,b)
  rw [faithful166,faithful166]
#print axioms round177

theorem packCont177 : Continuous (pack177 i) := by
  have c : Continuous (joint174 i) := by
    unfold joint174
    apply Continuous.prodMk ((continuous166 i).comp continuous_fst)
    apply Continuous.prodMk ((continuous166 i).comp continuous_snd)
    apply Continuous.comp (continuous166 i)
    apply continuous_pi
    intro n
    have left : Continuous (fun p : (ℕ → Bool) × (ℕ → Bool) => p.1 n) :=
      (continuous_apply n).comp continuous_fst
    have right : Continuous (fun p : (ℕ → Bool) × (ℕ → Bool) => p.2 n) :=
      (continuous_apply n).comp continuous_snd
    have op : Continuous (fun x : Bool × Bool => Bool.xor x.1 x.2) :=
      continuous_of_discreteTopology
    exact op.comp (left.prodMk right)
  have a : Continuous (fun w : ℕ → Bool × Bool => fun n => (w n).1) :=
    continuous_pi fun n => continuous_fst.comp (continuous_apply n)
  have b : Continuous (fun w : ℕ → Bool × Bool => fun n => (w n).2) :=
    continuous_pi fun n => continuous_snd.comp (continuous_apply n)
  exact (c.comp (a.prodMk b)).subtype_mk _
#print axioms packCont177

theorem unpackCont177 : Continuous (unpack177 i) := by
  apply continuous_pi
  intro n
  have a : Continuous (fun x : Joint177 i => x.val.1 n) :=
    (continuous_apply n).comp (continuous_fst.comp continuous_subtype_val)
  have b : Continuous (fun x : Joint177 i => x.val.2.1 n) :=
    (continuous_apply n).comp (continuous_fst.comp (continuous_snd.comp continuous_subtype_val))
  exact a.prodMk b
#print axioms unpackCont177

attribute [local instance] PiNat.metricSpace in
theorem repair177 (S : Set (Joint177 i)) (closed : IsClosed S) (live : S.Nonempty) :
    ∃ r : Joint177 i → S, Continuous r ∧ ∀ x : S, r x.val = x := by
  have cl := closed.preimage (packCont177 i)
  have ne : (pack177 i ⁻¹' S).Nonempty := by
    obtain ⟨x,hx⟩ := live
    exact ⟨unpack177 i x,show pack177 i (unpack177 i x) ∈ S by rwa [round177]⟩
  obtain ⟨f,fix,ran,lip⟩ := PiNat.exists_lipschitz_retraction_of_isClosed cl ne
  have ok (x : Joint177 i) : pack177 i (f (unpack177 i x)) ∈ S := by
    change f (unpack177 i x) ∈ pack177 i ⁻¹' S
    rw [← ran]
    exact ⟨_,rfl⟩
  refine ⟨fun x => ⟨_,ok x⟩,((packCont177 i).comp (lip.continuous.comp (unpackCont177 i))).subtype_mk _,?_⟩
  intro x
  apply Subtype.ext
  change pack177 i (f (unpack177 i x.val)) = x.val
  have mem : unpack177 i x.val ∈ pack177 i ⁻¹' S := by
    change pack177 i (unpack177 i x.val) ∈ S
    rw [round177]
    exact x.property
  rw [fix _ mem,round177]
#print axioms repair177

theorem repairIff177 (S : Set (Joint177 i)) :
    (∃ r : Joint177 i → S, Continuous r ∧ ∀ x : S, r x.val = x) ↔
      IsClosed S ∧ S.Nonempty := by
  constructor
  · rintro ⟨r,c,h⟩
    have eq : S = {x | (r x).val = x} := by
      ext x
      constructor
      · intro hx
        exact congrArg Subtype.val (h ⟨x,hx⟩)
      · intro hx
        exact (show (r x).val = x from hx) ▸ (r x).property
    refine ⟨?_,⟨_,(r (pack177 i (fun _ => (false,false)))).property⟩⟩
    rw [eq]
    exact isClosed_eq (continuous_subtype_val.comp c) continuous_id
  · exact fun h => repair177 i S h.1 h.2
#print axioms repairIff177

end Repair

section Edges
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {Y : Tower159 H} (p q : Y ⟶ Y)

variable {U : Type} [TopologicalSpace U] [T2Space U]
  (readout : ∀ n (Z : B n), (Y.obj n ⟶ Z) → U)
  {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)




theorem restored177 (n : ℕ) [MetricSpace (Raw171 H p q n)] [CompactSpace (Raw171 H p q n)]
    [Nonempty (Raw171 H p q n)] [Nonempty (Edge168 H p q n)]
    (sep : ∀ n Z, Function.Injective (readout n Z))
    (ct : Continuous (tests171 H p q readout n)) (ci : Continuous (images171 H p q readout n)) :
    letI : MetricSpace (Edge168 H p q n) :=
      MetricSpace.induced (forget171 H p q n) (inject171 H p q n) inferInstance
    ∃ (f : Joint177 i → Raw171 H p q n) (g : Joint177 i → Edge168 H p q n),
      Continuous f ∧ Function.Surjective f ∧ Continuous g ∧ Function.Surjective g ∧
      ∀ x, tests171 H p q readout n (f x) = images171 H p q readout n (f x) →
        forget171 H p q n (g x) = f x := by
  letI : MetricSpace (Edge168 H p q n) :=
    MetricSpace.induced (forget171 H p q n) (inject171 H p q n) inferInstance
  obtain ⟨f,c,h,g,cg,hg,agree⟩ := joint176 H p q readout i n sep
  let S := {x | tests171 H p q readout n (f x) = images171 H p q readout n (f x)}
  have cl : IsClosed S := isClosed_eq (ct.comp c) (ci.comp c)
  have ne : S.Nonempty := by
    obtain ⟨e⟩ := (inferInstance : Nonempty (Edge168 H p q n))
    obtain ⟨x,_⟩ := hg e
    exact ⟨_,x.property⟩
  obtain ⟨r,cr,fix⟩ := repair177 i S cl ne
  refine ⟨f,g ∘ r,c,h,cg.comp cr,hg.comp (fun x => ⟨_,fix x⟩),?_⟩
  intro x hx
  change forget171 H p q n (g (r x)) = f x
  have e : r x = ⟨x,hx⟩ := fix ⟨x,hx⟩
  rw [e]
  exact agree _
#print axioms restored177

end Edges

section Games

def paid177 (x : ℕ → ℕ) (w : ℕ → ℕ → ℕ) (N : ℕ) :=
  cost176 x N + ∑ t ∈ Finset.range N, w t (x (t+1))
#print axioms paid177

theorem upper177 (B : ℕ) (x y : ℕ → ℕ) (w : ℕ → ℕ → ℕ)
    (cap : ∀ t z, w t z ≤ B) (N : ℕ) :
    2 * paid177 x w N ≤ (3+B) * paid177 y w N := by
  have e : (∑ t ∈ Finset.range N, w t (x (t+1))) ≤ N*B := by
    calc
      _ ≤ ∑ _t ∈ Finset.range N, B := Finset.sum_le_sum (fun t _ => cap t _)
      _ = _ := by simp
  have u := (rates176 x N).2.1
  have l := (rates176 y N).1
  have a : 2*N ≤ paid177 y w N := by unfold paid177; omega
  calc
    _ ≤ 2 * (3*N + N*B) := by unfold paid177; omega
    _ = (3+B) * (2*N) := by ring
    _ ≤ _ := Nat.mul_le_mul_left _ a
#print axioms upper177

def adversary177 (B : ℕ) (x : ℕ → ℕ) (t z : ℕ) := if z = x (t+1) then B else 0
#print axioms adversary177

theorem sharp177 (B N : ℕ) (p : List (Finset ℕ) → Finset ℕ → ℕ)
    (legal : ∀ h (A : Finset ℕ), A.Nonempty → p h A ∈ A) :
    let x := fun n => (path176 p (N+1) n).2
    let w := adversary177 B x
    (∀ t z, w t z ≤ B) ∧ paid177 x w N = (3+B)*N ∧
      ∃ y, (∀ t < N, y ∈ (Finset.range (N+3)).erase (x t)) ∧
        paid177 (fun _ => y) w N = 2*N := by
  intro x w
  obtain ⟨_,y,ok,_⟩ := avoid176 p legal (N+1)
  have move (n : ℕ) : x (n+1) ≠ x n := by
    let A := (Finset.range (N+1+2)).erase (x n)
    have h : A.Nonempty := by
      by_cases e : x n = 0
      · exact ⟨1,Finset.mem_erase.mpr ⟨by omega,Finset.mem_range.mpr (by omega)⟩⟩
      · exact ⟨0,Finset.mem_erase.mpr ⟨Ne.symm e,Finset.mem_range.mpr (by omega)⟩⟩
    have m : x (n+1) ∈ A := by
      unfold x
      rw [path176]
      exact legal _ A h
    exact (Finset.mem_erase.mp m).1
  have a : cost176 x N = 3*N := (rates176 x N).2.2.1 move
  refine ⟨fun t z => ?_,?_,y,fun t ht => ok t (by omega),?_⟩
  · unfold w adversary177
    split <;> omega
  · unfold paid177
    rw [a]
    simp only [w,adversary177,if_true,Finset.sum_const,Finset.card_range,smul_eq_mul]
    ring
  · have zero : ∀ t ∈ Finset.range N, w t y = 0 := by
      intro t ht
      have ne : y ≠ x (t+1) :=
        (Finset.mem_erase.mp (ok (t+1) (Nat.succ_lt_succ (Finset.mem_range.mp ht)))).1
      exact if_neg ne
    unfold paid177
    rw [Finset.sum_eq_zero zero,Nat.add_zero]
    exact (rates176 (fun _ => y) N).2.2.2 (fun _ => rfl)
#print axioms sharp177

variable {Ω : Type} (S : Finset Ω) (weight : Ω → ℕ)

theorem meanUpper177 (B N : ℕ) (x y : Ω → ℕ → ℕ) (w : Ω → ℕ → ℕ → ℕ)
    (cap : ∀ o t z, w o t z ≤ B) :
    2 * (∑ o ∈ S, weight o * paid177 (x o) (w o) N) ≤
    (3+B) * (∑ o ∈ S, weight o * paid177 (y o) (w o) N) := by
  rw [Finset.mul_sum,Finset.mul_sum]
  apply Finset.sum_le_sum
  intro o _
  rw [Nat.mul_left_comm 2,Nat.mul_left_comm (3+B)]
  exact Nat.mul_le_mul_left _ (upper177 B (x o) (y o) (w o) (cap o) N)
#print axioms meanUpper177

theorem meanSharp177 (B N : ℕ) (p : Ω → List (Finset ℕ) → Finset ℕ → ℕ)
    (legal : ∀ o h (A : Finset ℕ), A.Nonempty → p o h A ∈ A) :
    let x := fun o n => (path176 (p o) (N+1) n).2
    let w := fun o => adversary177 B (x o)
    ∃ y : Ω → ℕ, (∀ o t, t < N → y o ∈ (Finset.range (N+3)).erase (x o t)) ∧
      (∑ o ∈ S, weight o * paid177 (x o) (w o) N) = (∑ o ∈ S, weight o) * ((3+B)*N) ∧
      (∑ o ∈ S, weight o * paid177 (fun _ => y o) (w o) N) = (∑ o ∈ S, weight o) * (2*N) := by
  intro x w
  choose y ok pay using fun o => (sharp177 B N (p o) (legal o)).2.2
  refine ⟨y,ok,?_,?_⟩
  · rw [Finset.sum_mul]
    exact Finset.sum_congr rfl (fun o _ => congrArg (weight o * ·) (sharp177 B N (p o) (legal o)).2.1)
  · rw [Finset.sum_mul]
    exact Finset.sum_congr rfl (fun o _ => congrArg (weight o * ·) (pay o))
#print axioms meanSharp177

end Games

section Renewal
variable {I V : Type} [DecidableEq V] (m : ℕ → I → Option V) (v : V)
  {k : ℕ} (q : Fin k → I) (up : ℕ → Fin k → Bool) (epoch : ℕ → ℕ)

def last177 : ℕ → Fin k → ℕ
  | 0, _ => 0
  | n+1, i => if up (n+1) i then n+1 else last177 n i
#print axioms last177

def report177 (t : ℕ) (i : Fin k) := (last177 up t i,m (last177 up t i) (q i))
#print axioms report177

theorem causal177 (t : ℕ) (i : Fin k) : last177 up t i ≤ t := by
  induction t with
  | zero => exact le_rfl
  | succ n ih => rw [last177]; split <;> omega
#print axioms causal177

theorem retry177 {s t : ℕ} (h : s ≤ t) (i : Fin k) (ok : up s i = true) :
    s ≤ last177 up t i := by
  induction h with
  | refl =>
    cases s with
    | zero => exact le_rfl
    | succ n => rw [last177,if_pos ok]
  | step le ih =>
    rw [last177]
    split
    · exact Nat.le.step le
    · exact ih
#print axioms retry177

def window177 (t : ℕ) :=
  ∃ a ≤ t, epoch t ≤ a ∧ (∀ i s, a ≤ s → s ≤ t → m s (q i) = some v) ∧
    ∀ i, ∃ s, a ≤ s ∧ s ≤ t ∧ up s i = true
#print axioms window177

theorem reconnect177 (t : ℕ) (win : window177 m v q up epoch t) :
    barrier174 v (report177 m q up) (epoch t) t = true := by
  obtain ⟨a,_,e,good,contact⟩ := win
  rw [barrier174,decide_eq_true_eq]
  intro i
  obtain ⟨s,lo,hi,hit⟩ := contact i
  have b := le_trans lo (retry177 up hi i hit)
  exact ⟨le_trans e b,good i _ b (causal177 up t i)⟩
#print axioms reconnect177

theorem restart177
    (invalidate : ∀ t i s, s ≤ t → m s (q i) = some v → m t (q i) ≠ some v → s < epoch t)
    (loss : ∀ N, ∃ t ≥ N, ∃ i, m t (q i) ≠ some v)
    (wins : ∀ N, ∃ s ≥ N, window177 m v q up epoch s) :
    ∀ N, ∃ t ≥ N, barrier174 v (report177 m q up) (epoch t) t = false ∧
      ∃ s > t, barrier174 v (report177 m q up) (epoch s) s = true := by
  let r := report177 m q up
  have valid : ∀ n i, (r n i).2 = m (r n i).1 (q i) := fun _ _ => rfl
  apply (restart176 m v q r valid (causal177 up) epoch invalidate loss).mpr
  intro N
  obtain ⟨s,hs,h⟩ := wins N
  exact ⟨s,hs,(report176 m v q r valid epoch s).mp (reconnect177 m v q up epoch s h)⟩
#print axioms restart177

end Renewal
end
end KUOS.Architecture.DependentOriginationEtaV177
