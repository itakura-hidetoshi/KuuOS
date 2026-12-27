import KUOS.Architecture.DependentOriginationEtaV178

/-! Compatibility across objects, variable towers and adaptive recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV179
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
section Detection
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)


theorem repAnchor179 {L : Type u} [Category.{v} L] {i j : L}
    (x : X)
    (R : (F.obj x ⟶ G.obj x) ⥤ (rep i ⟶ rep j))
    (faith : Function.Injective (fun m : p.app x ⟶ p.app x => R.map m)) :
    reached173 p 0 x := by
  rw [reached173]
  intro z _
  apply faith
  exact DependentOriginationEtaV52.repModExt _ _
#print axioms repAnchor179

theorem represented179 {L : Type u} [Category.{v} L] {i j : L}
    (a : rep i ⟶ rep j) (e : a ≅ a) : e = Iso.refl a := by
  apply Iso.ext
  exact DependentOriginationEtaV52.repModExt _ _
#print axioms represented179

def paired179 (x : X) :=
  ∀ u : p.app x ≅ p.app x, u.hom ≠ 𝟙 _ →
    ∃ y : X, ∀ v : p.app y ≅ p.app y,
      ∃ f : x ⟶ y, F.map f ◁ v.hom ≫ (p.naturality f).hom ≠
        (p.naturality f).hom ≫ u.hom ▷ G.map f
#print axioms paired179

def at179 (w : p ≅ p) (x : X) : p.app x ≅ p.app x where
  hom := w.hom.as.app x
  inv := w.inv.as.app x
  hom_inv_id := congrArg (fun m => m.as.app x) w.hom_inv_id
  inv_hom_id := congrArg (fun m => m.as.app x) w.inv_hom_id
#print axioms at179

theorem fix179 (w : p ≅ p) (x : X) (h : paired179 p x) :
    w.hom.as.app x = 𝟙 _ := by
  by_contra bad
  obtain ⟨y,e⟩ := h (at179 p w x) bad
  obtain ⟨f,n⟩ := e (at179 p w y)
  exact n (w.hom.as.naturality f)
#print axioms fix179


theorem bridge179 {x y : X} (f g : x ⟶ y)
    (erase : ∀ u : p.app x ≅ p.app x, u.hom ▷ G.map f = 𝟙 _)
    (left : Function.Injective (fun m : p.app y ⟶ p.app y => F.map f ◁ m))
    (right : Function.Injective (fun m : p.app x ⟶ p.app x => m ▷ G.map g)) :
    paired179 p x := by
  intro u ne
  refine ⟨y,fun v => ?_⟩
  by_contra! h
  have e : v.hom = 𝟙 _ := by
    apply left
    apply (cancel_mono (p.naturality f).hom).mp
    change F.map f ◁ v.hom ≫ _ = F.map f ◁ 𝟙 _ ≫ _
    rw [h f,erase,Bicategory.whiskerLeft_id,Category.comp_id,Category.id_comp]
  apply ne
  apply right
  apply (cancel_epi (p.naturality g).hom).mp
  change _ ≫ u.hom ▷ G.map g = _ ≫ 𝟙 _ ▷ G.map g
  rw [← h g,e,Bicategory.whiskerLeft_id,Bicategory.id_whiskerRight,
    Category.id_comp,Category.comp_id]
#print axioms bridge179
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










theorem residual179 (h : i ≤ j) (r : Br i j) :
    independent163 hc f h ↔
      ∀ (x y : Br i j) (s : Spin161 x y) (A : Extensions (J j) E),
        A ∈ core176 (observe (path159 hc f r h)) →
        ¬ paired179 (observe (path159 hc f r h)) A →
        ∀ b : Index (K i), b ∈ core176 (((observe (path159 hc f r h)).app A).hom) →
          ¬ paired179 (((observe (path159 hc f r h)).app A).hom) b →
          ((restrictIso (defect165 hc f h r s)).hom.as.app A).hom.as.app b = 𝟙 _ := by
  rw [doubleCore178 hc f h r]
  constructor
  · exact fun d x y s A ha _ b hb _ => d x y s A ha b hb
  · intro d x y s A ha b hb
    let z := restrictIso (defect165 hc f h r s)
    by_cases a : paired179 (observe (path159 hc f r h)) A
    · have eq := fix179 _ z A a
      change (z.hom.as.app A).hom.as.app b = _
      rw [eq]
      rfl
    by_cases c : paired179 (((observe (path159 hc f r h)).app A).hom) b
    · let t := ((observe (path159 hc f r h)).app A).hom
      let w : t ≅ t :=
        { hom := (z.hom.as.app A).hom
          inv := (z.inv.as.app A).hom
          hom_inv_id := congrArg (fun m => (m.as.app A).hom) z.hom_inv_id
          inv_hom_id := congrArg (fun m => (m.as.app A).hom) z.inv_hom_id }
      exact fix179 t w b c
    exact d x y s A ha a b hb c
#print axioms residual179

theorem defect179 (h : i ≤ j) (r : Br i j)
    (cut : ∀ A ∈ core176 (observe (path159 hc f r h)),
      ∀ b ∈ core176 (((observe (path159 hc f r h)).app A).hom),
        paired179 (observe (path159 hc f r h)) A ∨
        paired179 (((observe (path159 hc f r h)).app A).hom) b) :
    ∀ (x y : Br i j) (s : Spin161 x y), defect165 hc f h r s = Iso.refl _ := by
  apply (elementary165 hc f h r).mp
  apply (oneRoot164 hc f h r).mpr
  apply (residual179 hc f h r).mpr
  intro x y s A ha na b hb nb
  exact False.elim ((cut A ha b hb).elim na nb)
#print axioms defect179
end Sites

section Tower
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  [∀ n, (H n).Full] [∀ n, (H n).Faithful]

theorem stage179 (P Q : Tower159 H) (n : ℕ) :
    Function.Bijective (fun a : P ⟶ Q => a.val n) := by
  induction n with
  | zero => exact zeroS H P Q
  | succ n ih =>
    constructor
    · intro a b e
      apply ih.1
      change a.val (n+1) = b.val (n+1) at e
      change a.val n = b.val n
      apply (cancel_mono (Q.glue n).hom).mp
      rw [a.property,b.property,e]
    · intro t
      obtain ⟨a,h⟩ := ih.2 ((P.glue n).hom ≫ (H n).map t ≫ (Q.glue n).inv)
      change a.val n = _ at h
      refine ⟨a,(H n).map_injective ?_⟩
      apply (cancel_epi (P.glue n).hom).mp
      change (P.glue n).hom ≫ (H n).map (a.val (n+1)) = _
      rw [← a.property,h]
      simp
#print axioms stage179

variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  [∀ T n, (transition161 X d T n).Full] [∀ T n, (transition161 X d T n).Faithful]
  {L : D}

theorem test179 (P : View166 X d L) (n : ℕ) :
    (∀ T, (cone167 X d P T).IsEquivalence) ↔
    ∀ T, (∀ Q : View166 X d T, ∃ a : T ⟶ L, Nonempty (a ≫ P.obj n ≅ Q.obj n)) ∧
      ∀ a b : T ⟶ L, Function.Bijective (fun e : a ⟶ b => e ▷ P.obj n) := by
  rw [represent167]
  constructor
  · intro h T
    obtain ⟨obj,arr⟩ := h T
    constructor
    · intro Q
      obtain ⟨a,⟨e⟩⟩ := obj Q
      exact ⟨a,⟨(project159 (B := fun n => T ⟶ X n) (transition161 X d T) n).mapIso e⟩⟩
    · intro a b
      exact (stage179 (B := fun n => T ⟶ X n) (transition161 X d T) ((pull166 X d a).obj P)
        ((pull166 X d b).obj P) n).comp (arr a b)
  · intro h T
    obtain ⟨obj,arr⟩ := h T
    constructor
    · intro Q
      obtain ⟨a,⟨e⟩⟩ := obj Q
      let R := (pull166 X d a).obj P
      have iso : R.obj n ≅ Q.obj n := e
      exact ⟨a,⟨extendIsoS (B := fun n => T ⟶ X n) (transition161 X d T) R Q
        ((comparison169 X d R n).symm ≪≫ (down169 X d T n).mapIso iso ≪≫
          comparison169 X d Q n)⟩⟩
    · intro a b
      have stage := stage179 (B := fun n => T ⟶ X n) (transition161 X d T)
        ((pull166 X d a).obj P) ((pull166 X d b).obj P) n
      constructor
      · intro u v e
        exact (arr a b).1 (congrArg (fun m => m.val n) e)
      · intro m
        obtain ⟨e,h⟩ := (arr a b).2 (m.val n)
        exact ⟨e,stage.1 h⟩
#print axioms test179

theorem apex179 (n : ℕ) (P : View166 X d (X n)) (z : P.obj n ≅ 𝟙 (X n)) :
    ∀ T, (cone167 X d P T).IsEquivalence := by
  apply (test179 X d P n).mpr
  intro T
  let unit (a : T ⟶ X n) : a ≫ P.obj n ≅ a := Bicategory.whiskerLeftIso a z ≪≫ ρ_ a
  constructor
  · intro Q
    exact ⟨Q.obj n,⟨unit _⟩⟩
  · intro a b
    have nat (e : a ⟶ b) : e ▷ P.obj n ≫ (unit b).hom = (unit a).hom ≫ e := by
      change e ▷ P.obj n ≫ b ◁ z.hom ≫ (ρ_ b).hom = (a ◁ z.hom ≫ (ρ_ a).hom) ≫ e
      rw [← Category.assoc,← Bicategory.whisker_exchange,Category.assoc,
        Bicategory.rightUnitor_naturality,Category.assoc]
    constructor
    · intro e f h
      change e ▷ P.obj n = f ▷ P.obj n at h
      apply (cancel_epi (unit a).hom).mp
      rw [← nat,← nat,h]
    · intro g
      refine ⟨(unit a).inv ≫ g ≫ (unit b).hom,?_⟩
      apply (cancel_mono (unit b).hom).mp
      change ((unit a).inv ≫ g ≫ (unit b).hom) ▷ P.obj n ≫ (unit b).hom = _
      rw [nat]
      simp
#print axioms apex179
end Tower

section Repair
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)
attribute [local instance] PiNat.metricSpace

def gap179 (x y : Joint177 i) := dist (unpack177 i x) (unpack177 i y)
#print axioms gap179

def best179 (S : Set (Joint177 i)) (x y : Joint177 i) :=
  y ∈ S ∧ ∀ z ∈ S, gap179 i x y ≤ gap179 i x z
#print axioms best179

theorem ball179 (S : Set (Joint177 i)) (x a : Joint177 i) (h : best179 i S x a)
    (b : Joint177 i) :
    best179 i S x b ↔ b ∈ S ∧ gap179 i a b ≤ gap179 i x a := by
  have tri (z y w : Joint177 i) : gap179 i z w ≤ max (gap179 i z y) (gap179 i y w) :=
    PiNat.dist_triangle_nonarch (unpack177 i z) (unpack177 i y) (unpack177 i w)
  constructor
  · rintro ⟨hb,m⟩
    have sym : gap179 i a x = gap179 i x a := dist_comm _ _
    exact ⟨hb,(tri a x b).trans (max_le sym.le (m a h.1))⟩
  · rintro ⟨hb,m⟩
    exact ⟨hb,fun z hz => (tri x a b).trans ((max_le le_rfl m).trans (h.2 z hz))⟩
#print axioms ball179

theorem classify179 (S : Set (Joint177 i)) (closed : IsClosed S) (live : S.Nonempty) :
    ∃ r : Joint177 i → Joint177 i, Continuous r ∧ (∀ x, best179 i S x (r x)) ∧
      ∀ x, (∃! y, best179 i S x y) ↔
        ∀ b ∈ S, b ≠ r x → gap179 i x (r x) < gap179 i (r x) b := by
  obtain ⟨r,c,into,_,m⟩ := nearest178 i S closed live
  have h (x) : best179 i S x (r x) := ⟨into x,m x⟩
  refine ⟨r,c,h,?_⟩
  intro x
  constructor
  · intro u b hb ne
    exact lt_of_not_ge (fun le => ne (u.unique ((ball179 i S x _ (h x) b).mpr ⟨hb,le⟩) (h x)))
  · intro sep
    refine ⟨r x,h x,?_⟩
    intro b hb
    by_contra ne
    exact (not_lt_of_ge (((ball179 i S x _ (h x) b).mp hb).2)) (sep b hb.1 ne)
#print axioms classify179

theorem patch179 (S : Set (Joint177 i)) (closed : IsClosed S) (x y : Joint177 i)
    (hy : best179 i S x y) :
    ∃ q : Joint177 i → Joint177 i, Continuous q ∧ (∀ z, best179 i S z (q z)) ∧ q x = y := by
  classical
  obtain ⟨r,c,h,_⟩ := classify179 i S closed ⟨y,hy.1⟩
  have tri (z a b : Joint177 i) : gap179 i z b ≤ max (gap179 i z a) (gap179 i a b) :=
    PiNat.dist_triangle_nonarch (unpack177 i z) (unpack177 i a) (unpack177 i b)
  have sym (a b : Joint177 i) : gap179 i a b = gap179 i b a := dist_comm _ _
  have zero (a : Joint177 i) : gap179 i a a = 0 := dist_self _
  by_cases mem : x ∈ S
  · refine ⟨r,c,h,?_⟩
    have unique (a) (ha : best179 i S x a) : x = a := by
      have e : unpack177 i x = unpack177 i a :=
        dist_le_zero.mp ((ha.2 x mem).trans (zero x).le)
      simpa only [round177] using congrArg (pack177 i) e
    exact (unique _ (h x)).symm.trans (unique y hy)
  have pos : 0 < gap179 i x y := by
    apply dist_pos.mpr
    intro e
    have eq : x = y := by simpa only [round177] using congrArg (pack177 i) e
    exact mem (eq.symm ▸ hy.1)
  let U := {z | gap179 i x z < gap179 i x y}
  have op (a : Joint177 i) : IsOpen {z | gap179 i a z < gap179 i x y} :=
    isOpen_lt ((continuous_const (y := unpack177 i a)).dist (unpackCont177 i)) continuous_const
  have cl : IsClosed U := by
    apply isOpen_compl_iff.mp
    apply isOpen_iff_mem_nhds.mpr
    intro z hz
    have zz : gap179 i z z < gap179 i x y := by rwa [zero]
    refine Filter.mem_of_superset ((op z).mem_nhds zz) ?_
    intro b hb
    change gap179 i z b < gap179 i x y at hb
    change ¬ gap179 i x b < gap179 i x y
    intro hu
    apply hz
    exact (tri x b z).trans_lt (max_lt hu (by rw [sym b z]; exact hb))
  refine ⟨fun z => if z ∈ U then y else r z,?_,?_,if_pos (show gap179 i x x < _ by rwa [zero])⟩
  · apply Continuous.if _ continuous_const c
    intro a ha
    have opened : IsOpen U := op x
    have e : frontier U = ∅ := by rw [frontier,cl.closure_eq,opened.interior_eq]; simp
    change a ∈ frontier U at ha
    rw [e] at ha
    exact False.elim ha
  · intro z
    change best179 i S z (if z ∈ U then y else r z)
    split
    · rename_i hz
      change gap179 i x z < gap179 i x y at hz
      refine ⟨hy.1,fun b hb => ?_⟩
      have lb := hy.2 b hb
      have le : gap179 i x y ≤ gap179 i z b := by
        by_contra! bad
        exact (not_lt_of_ge lb) ((tri x z b).trans_lt (max_lt hz bad))
      exact (tri z x y).trans (max_le (by rw [sym z x]; exact hz.le.trans le) le)
    · exact h z
#print axioms patch179

theorem paths179 (S : Set (Joint177 i)) (closed : IsClosed S) (live : S.Nonempty) :
    (∃! q : Joint177 i → Joint177 i, Continuous q ∧ ∀ x, best179 i S x (q x)) ↔
      ∀ x, ∃! y, best179 i S x y := by
  obtain ⟨r,c,h,_⟩ := classify179 i S closed live
  constructor
  · intro u x
    refine ⟨r x,h x,?_⟩
    intro y hy
    obtain ⟨q,d,a,e⟩ := patch179 i S closed x y hy
    have eq : q = r := u.unique ⟨d,a⟩ ⟨c,h⟩
    exact e.symm.trans (congrFun eq x)
  · intro u
    refine ⟨r,⟨c,h⟩,?_⟩
    intro q hq
    funext x
    exact (u x).unique (hq.2 x) (h x)
#print axioms paths179
end Repair

section Game
variable {Ω : Type} {k : ℕ} [NeZero k]
  (μ : Set Ω → ℝ) (play : ℕ → Word169 k → Ω → Fin k)

def bill179 (B : ℝ) (N : ℕ) (y : Word169 k) :=
  ∑ t ∈ Finset.range N, B * (1 - μ {ω | play t y ω = y t})
#print axioms bill179

theorem hidden179 (B : ℝ) (pos : 0 ≤ B) (N : ℕ)
    (law : ∀ t y, ∑ i : Fin k, μ {ω | play t y ω = i} = 1)
    (past : ∀ t x y, (∀ j < t, x j = y j) → play t x = play t y) :
    ∃ y, (N : ℝ) * (B * (1 - 1 / (k : ℝ))) ≤ bill179 μ play B N y := by
  classical
  have build (m : ℕ) : ∃ y, ∀ t < m, μ {ω | play t y ω = y t} ≤ 1 / (k : ℝ) := by
    induction m with
    | zero => exact ⟨fun _ => 0,fun _ h => (Nat.not_lt_zero _ h).elim⟩
    | succ m ih =>
      obtain ⟨y,hy⟩ := ih
      obtain ⟨i,_,h⟩ := Finset.exists_min_image Finset.univ
        (fun i : Fin k => μ {ω | play m y ω = i}) Finset.univ_nonempty
      have a := Finset.sum_le_sum h
      rw [law] at a
      have cheap : μ {ω | play m y ω = i} ≤ 1 / (k : ℝ) := by
        apply (le_div_iff₀ (by exact_mod_cast (NeZero.pos k) : 0 < (k : ℝ))).mpr
        simpa [mul_comm] using a
      let z := Function.update y m i
      have prev (j : ℕ) (hj : j < m) : z j = y j := Function.update_of_ne hj.ne _ _
      refine ⟨z,fun t ht => ?_⟩
      rw [past t z y (fun j hj => prev j (by omega))]
      by_cases e : t = m
      · subst t
        rw [show z m = i from Function.update_self _ _ _]
        exact cheap
      · rw [prev t (by omega)]
        exact hy t (by omega)
  obtain ⟨y,h⟩ := build N
  refine ⟨y,?_⟩
  have l : (∑ _t ∈ Finset.range N, B * (1 - 1 / (k : ℝ))) ≤ bill179 μ play B N y :=
    Finset.sum_le_sum (fun t ht => mul_le_mul_of_nonneg_left
      (sub_le_sub_left (h t (Finset.mem_range.mp ht)) 1) pos)
  simpa using l
#print axioms hidden179

omit [NeZero k] in
theorem equalizer179 (B : ℝ) (N : ℕ)
    (uniform : ∀ t y i, μ {ω | play t y ω = i} = 1 / (k : ℝ)) (y : Word169 k) :
    bill179 μ play B N y = (N : ℝ) * (B * (1 - 1 / (k : ℝ))) := by
  simp [bill179,uniform]
#print axioms equalizer179
end Game

section Recovery
variable {I V : Type} [DecidableEq V] (m : ℕ → I → Option V) (v : V)
  {k : ℕ} (q : Fin k → I)

def ready179 (t : ℕ) := decide (∀ i, m t (q i) = some v)
#print axioms ready179

def epoch179 : ℕ → ℕ
  | 0 => 0
  | t+1 => if ready179 m v q (t+1) then epoch179 t else t+1
#print axioms epoch179

def grants179 (t : ℕ) : Finset (Fin k) :=
  Finset.univ.filter fun i => m t (q i) = some v ∧ (t = 0 ∨ ready179 m v q (t-1) = false)
#print axioms grants179

def up179 (t : ℕ) (i : Fin k) := decide (i ∈ grants179 m v q t)
#print axioms up179

theorem idle179 (t : ℕ) (h : ready179 m v q t = true) :
    (grants179 m v q (t+1)).card = 0 := by
  simp [grants179,h]
#print axioms idle179

theorem epochBound179 (t : ℕ) : epoch179 m v q t ≤ t := by
  induction t with
  | zero => exact le_rfl
  | succ n ih => rw [epoch179]; split <;> omega
#print axioms epochBound179

theorem valid179 (t : ℕ) (i : Fin k) (s : ℕ) (le : s ≤ t)
    (good : m s (q i) = some v) (bad : m t (q i) ≠ some v) : s < epoch179 m v q t := by
  have lt : s < t := lt_of_le_of_ne le (fun e => bad (e ▸ good))
  have no : ready179 m v q t ≠ true := by
    intro h
    simp only [ready179,decide_eq_true_eq] at h
    exact bad (h i)
  cases t with
  | zero => omega
  | succ n => rwa [epoch179,if_neg no]
#print axioms valid179

theorem fresh179 (t : ℕ) (ok : ready179 m v q t = true) (i : Fin k) :
    epoch179 m v q t ≤ last177 (up179 m v q) t i ∧
    m (last177 (up179 m v q) t i) (q i) = some v := by
  induction t with
  | zero =>
    simp only [ready179,decide_eq_true_eq] at ok
    exact ⟨le_rfl,ok i⟩
  | succ t ih =>
    rw [epoch179,if_pos ok,last177]
    simp only [ready179,decide_eq_true_eq] at ok
    split
    · exact ⟨Nat.le.step (epochBound179 m v q t),ok i⟩
    · rename_i no
      apply ih
      by_contra h
      apply no
      have a : m (t+1) (q i) = some v := ok i
      have eq : ready179 m v q t = false := by cases e : ready179 m v q t <;> simp_all
      simp [up179,grants179,a,eq]
#print axioms fresh179

theorem exact179 (t : ℕ) :
    barrier174 v (report177 m q (up179 m v q)) (epoch179 m v q t) t = true ↔
    ∀ i, m t (q i) = some v := by
  constructor
  · exact safeEpoch175 m v q _ (fun _ _ => rfl) (causal177 _) _ (valid179 m v q) t
  · intro h
    rw [barrier174,decide_eq_true_eq]
    exact fresh179 m v q t (by simpa only [ready179,decide_eq_true_eq] using h)
#print axioms exact179

theorem restart179 (loss : ∀ N, ∃ t ≥ N, ∃ i, m t (q i) ≠ some v) :
    (∀ N, ∃ t ≥ N, barrier174 v (report177 m q (up179 m v q)) (epoch179 m v q t) t = false ∧
      ∃ s > t, barrier174 v (report177 m q (up179 m v q)) (epoch179 m v q s) s = true) ↔
    ∀ N, ∃ t ≥ N, ∀ i, m t (q i) = some v := by
  constructor
  · intro a N
    obtain ⟨t,ht,_,s,hs,h⟩ := a N
    exact ⟨s,by omega,(exact179 m v q s).mp h⟩
  · intro a N
    obtain ⟨t,ht,i,h⟩ := loss N
    obtain ⟨s,hs,g⟩ := a (t+1)
    refine ⟨t,ht,?_,s,hs,(exact179 m v q s).mpr g⟩
    cases e : barrier174 v (report177 m q (up179 m v q)) (epoch179 m v q t) t with
    | false => rfl
    | true => exact False.elim (h ((exact179 m v q t).mp e i))
#print axioms restart179
end Recovery
end
end KUOS.Architecture.DependentOriginationEtaV179
