import KUOS.Architecture.DependentOriginationEtaV161

/-! Decreasing peaks for actual site comparisons, finite branching and repair.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV162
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

section Peaks
universe x₀ x₁ x₂
variable {C : Type x₀} [Category.{x₁} C] {I : Type x₂} {P : I → C}
  (step : ∀ i j, (P i ≅ P j) → Prop) (w : I → ℕ)

def below162 (n : ℕ) (i j : I) (p : P i ≅ P j) := step i j p ∧ w i < n
#print axioms below162

def peaks162 := ∀ i j k (p : P i ≅ P j) (q : P i ≅ P k),
  step i j p → step i k q → Route160 (below162 step w (w i)) j k (p.symm ≪≫ q)
#print axioms peaks162

theorem localGlobal162 (dec : ∀ i j p, step i j p → w j < w i)
    (r : I) (conn : ∀ i, Nonempty (P i ≅ P r)) (bound : ℕ) (hb : ∀ i, w i < bound) :
    peaks162 step w → ∀ i (z : P i ≅ P i), Route160 step i i z → z = Iso.refl _ := by
  classical
  intro peak
  · have aux (n : ℕ) : ∃ a : ∀ i, P i ≅ P r, ∀ i j p, below162 step w n i j p →
        p.hom ≫ (a j).hom = (a i).hom := by
      induction n with
      | zero => exact ⟨fun i => Classical.choice (conn i), fun _ _ _ e => (Nat.not_lt_zero _ e.2).elim⟩
      | succ n ih =>
        obtain ⟨a,ha⟩ := ih
        have one (i : I) : ∃ b : P i ≅ P r, (w i < n → b = a i) ∧
            ∀ j p, below162 step w (n+1) i j p → p.hom ≫ (a j).hom = b.hom := by
          by_cases h : w i < n
          · exact ⟨a i,fun _ => rfl,fun j p e => ha i j p ⟨e.1,h⟩⟩
          by_cases u : ∃ j p, below162 step w (n+1) i j p
          · obtain ⟨j,p,hp⟩ := u
            refine ⟨p ≪≫ a j,fun e => (h e).elim,?_⟩
            intro k q hq
            have eq : w i = n := Nat.le_antisymm (Nat.le_of_lt_succ hp.2) (Nat.le_of_not_lt h)
            have t := peak i j k p q hp.1 hq.1
            rw [eq] at t
            have e := potential160 _ a ha t
            have b := congrArg (fun z : P j ≅ P k => p.hom ≫ z.hom ≫ (a k).hom) e
            simpa using b
          · exact ⟨a i,fun _ => rfl,fun j p e => (u ⟨j,p,e⟩).elim⟩
        choose b h using one
        refine ⟨b,fun i j p e => ?_⟩
        rw [(h j).1 (lt_of_lt_of_le (dec i j p e.1) (Nat.le_of_lt_succ e.2))]
        exact (h i).2 j p e
    obtain ⟨a,h⟩ := aux bound
    apply (loops160 step).mp
    intro i j p q hp hq
    have law := fun i j p (e : step i j p) => h i j p ⟨e,hb i⟩
    exact (potential160 step a law hp).trans (potential160 step a law hq).symm
#print axioms localGlobal162

theorem cell162 {i j k l : I} {p : P i ≅ P j} {q : P i ≅ P k}
    {a : P j ≅ P l} {b : P k ≅ P l}
    (left : Route160 (below162 step w (w i)) j l a)
    (right : Route160 (below162 step w (w i)) k l b)
    (comm : p.hom ≫ a.hom = q.hom ≫ b.hom) :
    Route160 (below162 step w (w i)) j k (p.symm ≪≫ q) := by
  have t : p.symm ≪≫ q = a ≪≫ b.symm := by
    apply Iso.ext
    apply (cancel_epi p.hom).mp
    change p.hom ≫ p.inv ≫ q.hom = p.hom ≫ a.hom ≫ b.inv
    rw [← Category.assoc, Iso.hom_inv_id, Category.id_comp, ← Category.assoc, comm,
      Category.assoc, Iso.hom_inv_id, Category.comp_id]
  rw [t]
  exact .cat left (.back right)
#print axioms cell162

end Peaks

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket


def weight162 : ∀ {i j : ℕ}, Br i j → ℕ
  | _, _, .tip _ => 0
  | _, _, @DependentOriginationEtaV158.Bracket.fork a b _ x y =>
    weight162 x + weight162 y + (b-a)
#print axioms weight162

theorem bounded162 (x : Br i j) : weight162 x + j ≤ (j-i)*j := by
  induction x with
  | tip i => simp [weight162]
  | @fork i j k x y hx hy =>
    have a := span158 x
    have b := span158 y
    have e : k-i = (j-i)+(k-j) := by omega
    rw [weight162,e,Nat.add_mul]
    have d := Nat.mul_le_mul_left (j-i) b.le
    omega
#print axioms bounded162

theorem decreases162 {x y : Br i j} (s : Spin161 x y) : weight162 y < weight162 x := by
  induction s with
  | top a b c =>
    have u := span158 a
    have v := span158 b
    simp only [weight162]
    omega
  | left _ _ ih => simp only [weight162]; omega
  | right _ _ ih => simp only [weight162]; omega
#print axioms decreases162

theorem rotations162 (h : i ≤ j) (r : Br i j)
    (cells : peaks162 (move161 hc f h) weight162) :
    ∀ x (z : path159 hc f x h ≅ path159 hc f x h),
      Route160 (move161 hc f h) x x z → z = Iso.refl _ := by
  refine localGlobal162 _ weight162 ?_ r ?_ ((j-i)*j+1) ?_ cells
  · rintro x y p ⟨s,_⟩
    exact decreases162 s
  · intro x
    obtain ⟨p,_⟩ := reach161 hc f x r h
    exact ⟨p⟩
  · intro x
    have e := bounded162 x
    omega
#print axioms rotations162

inductive Short162 : ∀ {i j : ℕ}, Br i j → Br i j → ℕ → Type
  | nil {i j : ℕ} (x : Br i j) : Short162 x x 0
  | one {i j : ℕ} {x y : Br i j} (s : Spin161 x y) : Short162 x y 1
  | two {i j : ℕ} {x y z : Br i j} (s : Spin161 x y) (t : Spin161 y z) : Short162 x z 2
#print axioms Short162

def spanPeak162 (y z : Br i j) :=
  ∃ v : Br i j, ∃ m n : ℕ, m+n ≤ 3 ∧ Nonempty (Short162 y v m) ∧ Nonempty (Short162 z v n)
#print axioms spanPeak162

theorem swap162 {y z : Br i j} (s : spanPeak162 y z) : spanPeak162 z y := by
  obtain ⟨v,m,n,h,a,b⟩ := s
  exact ⟨v,n,m,by omega,b,a⟩
#print axioms swap162

theorem liftPeak162 {y z : Br i j} (s : spanPeak162 y z)
    (F : Br i j → Br k l) (g : ∀ {a b}, Spin161 a b → Spin161 (F a) (F b)) :
    spanPeak162 (F y) (F z) := by
  have liftPath {a b : Br i j} {n : ℕ} (p : Short162 a b n) :
      Short162 (F a) (F b) n := by
    cases p with
    | nil => exact .nil _
    | one u => exact .one (g u)
    | two u v => exact .two (g u) (g v)
  obtain ⟨v,m,n,h,⟨a⟩,⟨b⟩⟩ := s
  exact ⟨F v,m,n,h,⟨liftPath a⟩,⟨liftPath b⟩⟩
#print axioms liftPeak162

theorem square162 {x y z : Br i j} (a : Spin161 x z) (b : Spin161 y z) :
    spanPeak162 x y := ⟨z,1,1,by decide,⟨.one a⟩,⟨.one b⟩⟩
#print axioms square162

theorem overlap162 (a : Br i j) (b : Br j k) (c : Br k l) {z : Br i l}
    (s : Spin161 (.fork (.fork a b) c) z) : spanPeak162 (.fork a (.fork b c)) z := by
  cases s with
  | top => exact ⟨_,0,0,by decide,⟨.nil _⟩,⟨.nil _⟩⟩
  | right _ t => exact square162 (.right a (.right b t)) (.top _ _ _)
  | left t _ =>
    cases t with
    | top d e g =>
      exact ⟨_,1,2,by decide,⟨.one (.top d e (.fork g c))⟩,
        ⟨.two (.top d (.fork e g) c) (.right d (.top e g c))⟩⟩
    | left u _ => exact square162 (.left u _) (.top _ _ _)
    | right _ u => exact square162 (.right _ (.left u _)) (.top _ _ _)
#print axioms overlap162

theorem classify162 {x y z : Br i j} (s : Spin161 x y) (t : Spin161 x z) :
    spanPeak162 y z := by
  induction s generalizing z with
  | top a b c => exact overlap162 a b c t
  | left u c ih =>
    cases t with
    | top a b d => exact swap162 (overlap162 a b d (.left u d))
    | left v _ => exact liftPeak162 (ih v) (fun a => .fork a c) (fun r => .left r c)
    | right _ v => exact square162 (.right _ v) (.left u _)
  | right c u ih =>
    cases t with
    | top a b d => exact swap162 (overlap162 a b d (.right _ u))
    | left v _ => exact square162 (.left v _) (.right _ u)
    | right _ v => exact liftPeak162 (ih v) (fun a => .fork c a) (fun r => .right c r)
#print axioms classify162

def shortIso162 (h : i ≤ j) {x y : Br i j} {n : ℕ} (s : Short162 x y n) :
    path159 hc f x h ≅ path159 hc f y h := by
  cases s with
  | nil => exact Iso.refl _
  | one a => exact spin161 hc f h a
  | two a b => exact spin161 hc f h a ≪≫ spin161 hc f h b
#print axioms shortIso162

theorem lower162 (h : i ≤ j) {x y z : Br i j} {n : ℕ} (t : Spin161 x y)
    (s : Short162 y z n) : Route160 (below162 (move161 hc f h) weight162 (weight162 x))
      y z (shortIso162 hc f h s) := by
  cases s with
  | nil => exact .idle _
  | one a => exact .atom ⟨⟨a,rfl⟩,decreases162 t⟩
  | two a b => exact .cat (.atom ⟨⟨a,rfl⟩,decreases162 t⟩)
      (.atom ⟨⟨b,rfl⟩,lt_trans (decreases162 a) (decreases162 t)⟩)
#print axioms lower162

theorem coherence162 (h : i ≤ j) (r : Br i j)
    (cells : ∀ {x y z v : Br i j} {m n : ℕ} (a : Spin161 x y) (b : Spin161 x z)
      (u : Short162 y v m) (t : Short162 z v n), m+n ≤ 3 →
      restrictIso (spin161 hc f h a ≪≫ shortIso162 hc f h u) =
      restrictIso (spin161 hc f h b ≪≫ shortIso162 hc f h t)) :
    ∀ x (z : path159 hc f x h ≅ path159 hc f x h),
      Route160 (move161 hc f h) x x z → z = Iso.refl _ := by
  apply rotations162 hc f h r
  rintro x y z _ _ ⟨a,rfl⟩ ⟨b,rfl⟩
  obtain ⟨v,m,n,hn,⟨u⟩,⟨t⟩⟩ := classify162 a b
  exact cell162 _ _ (lower162 hc f h a u) (lower162 hc f h b t)
    (congrArg Iso.hom ((observedEquiv _ _).injective (cells a b u t hn)))
#print axioms coherence162

end Sites

section Compact
variable {A : Type}

theorem frequent162 (S : Finset A) (P : A → ℕ → Prop)
    (h : ∀ n : ℕ, ∃ x ∈ S, ∃ m ≥ n, P x m) :
    ∃ x ∈ S, ∀ n : ℕ, ∃ m ≥ n, P x m := by
  classical
  induction S using Finset.induction_on with
  | empty => obtain ⟨x,hx,_⟩ := h 0; simp at hx
  | @insert a S _ ih =>
    by_cases e : ∀ n : ℕ, ∃ m ≥ n, P a m
    · exact ⟨a,Finset.mem_insert_self _ _,e⟩
    push Not at e
    obtain ⟨k,hk⟩ := e
    have t (n : ℕ) : ∃ x ∈ S, ∃ m ≥ n, P x m := by
      obtain ⟨x,hx,m,hm,hp⟩ := h (max n k)
      rcases Finset.mem_insert.mp hx with rfl | hs
      · exact (hk m (le_trans (le_max_right _ _) hm) hp).elim
      · exact ⟨x,hs,m,le_trans (le_max_left _ _) hm,hp⟩
    obtain ⟨x,hx,hp⟩ := ih t
    exact ⟨x,Finset.mem_insert_of_mem hx,hp⟩
#print axioms frequent162

variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {X : Tower159 H} (p q : X ⟶ X)

def depth162 : ℕ → ∀ {n}, Local161 H p q n → Prop
  | 0, _, _ => True
  | k+1, _, s => ∃ t, Nonempty (Extend161 H p q s t) ∧ depth162 k t
#print axioms depth162

theorem compact162 (roots : Finset (Local161 H p q 0))
    (branches : ∀ n (s : Local161 H p q n), ∃ F : Finset (Local161 H p q (n+1)),
      ∀ t, Nonempty (Extend161 H p q s t) → t ∈ F)
    (long : ∀ k, ∃ s ∈ roots, depth162 H p q k s) : ¬ retainsFork p q := by
  apply (survival161 H p q).mpr
  refine ⟨fun _ s => ∀ k : ℕ, ∃ m ≥ k, depth162 H p q m s,?_,?_⟩
  · obtain ⟨s,_,hs⟩ := frequent162 roots (fun s k => depth162 H p q k s) (by
      intro k
      obtain ⟨s,h,e⟩ := long k
      exact ⟨s,h,k,le_rfl,e⟩)
    exact ⟨s,hs⟩
  · intro n s hs
    obtain ⟨F,hF⟩ := branches n s
    obtain ⟨t,_,ht⟩ := frequent162 F
      (fun t k => Nonempty (Extend161 H p q s t) ∧ depth162 H p q k t) (by
        intro k
        obtain ⟨m,hm,e⟩ := hs (k+1)
        cases m with
        | zero => omega
        | succ m =>
          rw [depth162] at e
          obtain ⟨t,u,v⟩ := e
          exact ⟨t,hF t u,m,Nat.le_of_succ_le_succ hm,u,v⟩)
    obtain ⟨_,_,u,_⟩ := ht 0
    refine ⟨t,?_,u⟩
    intro k
    obtain ⟨m,h,_,v⟩ := ht k
    exact ⟨m,h,v⟩
#print axioms compact162

def representing162 (A : Type) [Category.{0} A] :
    (A ⥤ Tower159 H) ≌ Cone160 H A := universal160 H A
#print axioms representing162

def pull162 {A D : Type} [Category.{0} A] [Category.{0} D] (G : D ⥤ A) :
    Cone160 H A ⥤ Cone160 H D where
  obj P := {
    arm := fun n => G ⋙ P.arm n
    glue := fun n => NatIso.ofComponents (fun x => (P.glue n).app (G.obj x))
      (by intro x y f; exact (P.glue n).hom.naturality (G.map f)) }
  map a := ⟨fun n => Functor.whiskerLeft G (a.val n),fun n x => a.property n (G.obj x)⟩
  map_id _ := by apply Subtype.ext; funext n; apply NatTrans.ext; funext x; rfl
  map_comp _ _ := by apply Subtype.ext; funext n; apply NatTrans.ext; funext x; rfl
#print axioms pull162

def changeTest162 {A D : Type} [Category.{0} A] [Category.{0} D] (G : D ⥤ A) :
    (representing162 H A).functor ⋙ pull162 H G ≅
      (Functor.whiskeringLeft D A (Tower159 H)).obj G ⋙ (representing162 H D).functor :=
  NatIso.ofComponents (fun F => Iso.refl (projectCone160 H D (G ⋙ F))) (by
    intro F F' a
    rw [Category.comp_id, Category.id_comp]
    apply Subtype.ext
    funext n
    apply NatTrans.ext
    funext x
    rfl)
#print axioms changeTest162

end Compact

section Memory
variable {C : Type} [Category.{0} C] {X : C} [Fintype C]
  [∀ Y : C, Fintype (X ⟶ Y)] [∀ Y : C, DecidableEq (X ⟶ Y)]
  {I : Type} (p q : I → (X ⟶ X))

def bit162 (i : I) : Bool := decide ((scan160 (p i) (q i)).card = 0)
#print axioms bit162

theorem exact162 (i : I) : bit162 p q i = true ↔ retainsFork (p i) (q i) := by
  rw [bit162,decide_eq_true_eq]
  have e := detection160 (p i) (q i)
  rw [← Finset.card_pos] at e
  constructor
  · intro h
    by_contra u
    have := e.mpr u
    omega
  · intro h
    have t : ¬ 0 < (scan160 (p i) (q i)).card := fun u => e.mp u h
    omega
#print axioms exact162

theorem minimal162 {M : Type} (encode : I → M) (readout : M → Bool)
    (ok : ∀ i, readout (encode i) = true ↔ retainsFork (p i) (q i))
    (i j : I) (same : encode i = encode j) : bit162 p q i = bit162 p q j := by
  apply Bool.eq_iff_iff.mpr
  rw [exact162,exact162,← ok,← ok,same]
#print axioms minimal162

end Memory

section Relay
variable {I V : Type} [DecidableEq I]

def restore162 (m : I → Option V) (pool : List I) (dest : I) : I → Option V :=
  match pool.find? (fun i => (m i).isSome) with
  | none => m
  | some i => send161 m i dest
#print axioms restore162

theorem recover162 (m : I → Option V) (gone : Finset I) (pool : List I) (v : V)
    (ok : ∀ i ∈ pool, m i = some v) (live : ∃ i ∈ pool, i ∉ gone) (dest : I) :
    restore162 (crash161 m gone) pool dest dest = some v := by
  induction pool with
  | nil => simp at live
  | cons a l ih =>
    by_cases h : a ∈ gone
    · have t : ∃ i ∈ l, i ∉ gone := by
        obtain ⟨i,hi,e⟩ := live
        exact ⟨i,(List.mem_cons.mp hi).resolve_left (fun u => e (u.symm ▸ h)),e⟩
      have z : crash161 m gone a = none := by simp [crash161,h]
      simpa [restore162,List.find?,z] using ih (fun i hi => ok i (List.mem_cons_of_mem _ hi)) t
    · have z : crash161 m gone a = some v := by simp [crash161,h,ok a (by simp)]
      simp [restore162,List.find?,z,send161]
#print axioms recover162

theorem redundancy162 (m : I → Option V) (gone copies : Finset I) (v : V)
    (ok : ∀ i ∈ copies, m i = some v) (budget : gone.card < copies.card) (dest : I) :
    restore162 (crash161 m gone) copies.toList dest dest = some v := by
  apply recover162
  · simpa using ok
  · by_contra bad
    push Not at bad
    exact (Nat.not_le_of_gt budget) (Finset.card_le_card (fun i hi => bad i (by simpa using hi)))
#print axioms redundancy162

end Relay
end
end KUOS.Architecture.DependentOriginationEtaV162
