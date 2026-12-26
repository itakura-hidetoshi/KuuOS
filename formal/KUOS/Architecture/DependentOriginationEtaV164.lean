import KUOS.Architecture.DependentOriginationEtaV163

/-! Based rotation obstructions, cofinal towers, finite detection and adaptive repair.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV164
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

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket




def based164 (h : i ≤ j) (r : Br i j) :=
  ∀ z : path159 hc f r h ≅ path159 hc f r h, Route160 (move161 hc f h) r r z →
    point163 hc f h z (Iso.refl _)
#print axioms based164

theorem oneRoot164 (h : i ≤ j) (r : Br i j) :
    based164 hc f h r ↔ independent163 hc f h := by
  constructor
  · intro b
    apply (loops160 _).mpr
    intro x z t
    obtain ⟨a,ha⟩ := reach161 hc f r x h
    have e := (detect163 hc f h _ _).mp (b (a ≪≫ z ≪≫ a.symm) (.cat ha (.cat t (.back ha))))
    have u := congrArg (fun v : path159 hc f r h ≅ path159 hc f r h =>
      a.inv ≫ v.hom ≫ a.hom) e
    apply Iso.ext
    simpa using u
  · intro d z t
    exact (detect163 hc f h _ _).mpr (d _ _ z _ t (.idle _))
#print axioms oneRoot164

theorem counter164 (h : i ≤ j) (r : Br i j) :
    ¬ test163 hc f h ↔ ∃ z : path159 hc f r h ≅ path159 hc f r h,
      Route160 (move161 hc f h) r r z ∧ ∃ (A : Extensions (J j) E) (b : Index (K i)),
        ((restrictIso z).hom.as.app A).hom.as.app b ≠
        ((restrictIso (Iso.refl (path159 hc f r h))).hom.as.app A).hom.as.app b := by
  rw [← exactTest163 hc f h r,← oneRoot164 hc f h r]
  unfold based164 point163
  push Not
  rfl
#print axioms counter164

def atGenerator164 (h : i ≤ j) (r : Br i j)
    (z : path159 hc f r h ≅ path159 hc f r h) (A : Extensions (J j) E) (b : Index (K i)) :
    ((observe (path159 hc f r h)).app A).hom.app b ≅
      ((observe (path159 hc f r h)).app A).hom.app b where
  hom := ((restrictIso z).hom.as.app A).hom.as.app b
  inv := ((restrictIso z).inv.as.app A).hom.as.app b
  hom_inv_id := congrArg (fun m => (m.as.app A).hom.as.app b) (restrictIso z).hom_inv_id
  inv_hom_id := congrArg (fun m => (m.as.app A).hom.as.app b) (restrictIso z).inv_hom_id
#print axioms atGenerator164

theorem rigid164 (h : i ≤ j) (r : Br i j)
    (rigid : ∀ (A : Extensions (J j) E) (b : Index (K i)),
      Subsingleton (((observe (path159 hc f r h)).app A).hom.app b ≅
        ((observe (path159 hc f r h)).app A).hom.app b)) :
    test163 hc f h ∧ ∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p := by
  have root : based164 hc f h r := by
    intro z _ A b
    exact congrArg Iso.hom ((rigid A b).elim (atGenerator164 hc f h r z A b)
      (atGenerator164 hc f h r (Iso.refl _) A b))
  have d := (oneRoot164 hc f h r).mp root
  refine ⟨(exactTest163 hc f h r).mp d,fun x y => ?_⟩
  obtain ⟨p,t⟩ := reach161 hc f x y h
  exact ⟨p,t,fun q u => d x y _ _ u t⟩
#print axioms rigid164

theorem site164 (h : i ≤ j) (r : Br i j) (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (based164 hc f h r ↔ ∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) := by
  obtain ⟨a,b,c,d,e,t⟩ := universal163 hc f h r F
  exact ⟨a,b,c,d,e,(oneRoot164 hc f h r).trans ((exactTest163 hc f h r).trans t)⟩
#print axioms site164

end Sites

section TowerTail
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
local notation "Tail" => Tower159 (B := fun n => B (n+1)) (fun n => H (n+1))

def forget164 : Tower159 H ⥤ Tail where
  obj P := ⟨fun n => P.obj (n+1),fun n => P.glue (n+1)⟩
  map a := ⟨fun n => a.val (n+1),fun n => a.property (n+1)⟩
  map_id _ := rfl
  map_comp _ _ := rfl
#print axioms forget164

def put164 (P : Tail) : Tower159 H where
  obj := fun n => match n with
    | 0 => (H 0).obj (P.obj 0)
    | k+1 => P.obj k
  glue := by
    intro n
    cases n with
    | zero => exact Iso.refl _
    | succ k => exact P.glue k
#print axioms put164

def arrow164 (P Q : Tower159 H) (a : (forget164 H).obj P ⟶ (forget164 H).obj Q) :
    ∀ n, P.obj n ⟶ Q.obj n
  | 0 => (P.glue 0).hom ≫ (H 0).map (a.val 0) ≫ (Q.glue 0).inv
  | k+1 => a.val k
#print axioms arrow164

def extend164 (P Q : Tower159 H) (a : (forget164 H).obj P ⟶ (forget164 H).obj Q) :
    P ⟶ Q := by
  refine ⟨arrow164 H P Q a,?_⟩
  intro n
  cases n with
  | zero => simp [arrow164]
  | succ k => exact a.property k
#print axioms extend164

theorem recover164 (P Q : Tower159 H) (a : P ⟶ Q) :
    extend164 H P Q ((forget164 H).map a) = a := by
  apply Subtype.ext
  funext n
  cases n with
  | zero =>
    change (P.glue 0).hom ≫ (H 0).map (a.val 1) ≫ (Q.glue 0).inv = a.val 0
    rw [← Category.assoc,← a.property 0,Category.assoc,Iso.hom_inv_id,Category.comp_id]
  | succ => rfl
#print axioms recover164

def tail164 : Tower159 H ≌ Tail := by
  let F := forget164 H
  let ff : F.FullyFaithful := {
    preimage := fun {P Q} a => extend164 H P Q a
    map_preimage := fun _ => rfl
    preimage_map := fun {P Q} a => recover164 H P Q a }
  letI := ff.full
  letI := ff.faithful
  letI : F.EssSurj := ⟨fun P => ⟨put164 H P,⟨Iso.refl P⟩⟩⟩
  letI : F.IsEquivalence := {}
  exact F.asEquivalence
#print axioms tail164

def cofinal164 (N : ℕ) (eventual : ∀ n, N ≤ n → (H n).IsEquivalence) :
    B N ≌ Tower159 H := by
  induction N generalizing B with
  | zero =>
    letI : ∀ n, (H n).IsEquivalence := fun n => eventual n (Nat.zero_le n)
    exact limit163 H
  | succ N ih =>
    exact (ih (B := fun n => B (n+1)) (fun n => H (n+1))
      (fun n h => eventual (n+1) (Nat.succ_le_succ h))).trans (tail164 H).symm
#print axioms cofinal164

def represent164 {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D)
    (d : ∀ n, X (n+1) ⟶ X n) (T : D) (N : ℕ)
    (eventual : ∀ n, N ≤ n → (transition161 X d T n).IsEquivalence) :
    (T ⟶ X N) ≌ Tower159 (B := fun n => T ⟶ X n) (transition161 X d T) :=
  cofinal164 (B := fun n => T ⟶ X n) (transition161 X d T) N eventual
#print axioms represent164

def testShift164 {A C : Type} [Category.{0} A] [Category.{0} C] (G : C ⥤ A) :
    (Functor.whiskeringRight A (Tower159 H) Tail).obj (forget164 H) ⋙
      (Functor.whiskeringLeft C A Tail).obj G ≅
    (Functor.whiskeringLeft C A (Tower159 H)).obj G ⋙
      (Functor.whiskeringRight C (Tower159 H) Tail).obj (forget164 H) :=
  NatIso.ofComponents (fun F => Functor.associator G F (forget164 H) |>.symm) (by
    intro F F' a
    apply NatTrans.ext
    funext x
    exact (Category.comp_id _).trans (Category.id_comp _).symm)
#print axioms testShift164

end TowerTail

section Filling
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {X : Tower159 H} (p q : X ⟶ X)

def down164 {n : ℕ} (t : Local161 H p q (n+1)) : Local161 H p q n where
  target := (H n).obj t.target
  a := (X.glue n).hom ≫ (H n).map t.a
  b := (X.glue n).hom ≫ (H n).map t.b
  square := by
    rw [← Category.assoc,p.property,Category.assoc,← Functor.map_comp,t.square,
      Functor.map_comp,← Category.assoc,← q.property,Category.assoc]
#print axioms down164

def downEdge164 {n : ℕ} (t : Local161 H p q (n+1)) :
    Extend161 H p q (down164 H p q t) t :=
  ⟨Iso.refl _,Category.comp_id _,Category.comp_id _⟩
#print axioms downEdge164

theorem prefixes164 (n k : ℕ) (t : Local161 H p q n) (d : depth162 H p q k t) :
    ∃ s : Local161 H p q 0, depth162 H p q (k+n) s := by
  induction n generalizing k with
  | zero => exact ⟨t,d⟩
  | succ n ih =>
    have e : depth162 H p q (k+1) (down164 H p q t) :=
      ⟨t,⟨downEdge164 H p q t⟩,d⟩
    rw [show k + (n+1) = k+1+n by omega]
    exact ih (k+1) _ e
#print axioms prefixes164

theorem finiteStage164 (fin : ∀ n, Finite (Local161 H p q n)) :
    retainsFork p q ↔ ∃ n, ¬ SelectedV7133Fill (p.val n) (q.val n) := by
  classical
  constructor
  · intro bad
    by_contra e
    push Not at e
    letI : ∀ n, Fintype (Local161 H p q n) := fun n => @Fintype.ofFinite _ (fin n)
    refine compact162 H p q Finset.univ (fun _ _ => ⟨Finset.univ,fun _ _ => Finset.mem_univ _⟩) ?_ bad
    intro k
    obtain ⟨Y,a,b,h⟩ := e k
    obtain ⟨s,d⟩ := prefixes164 H p q k 0 ⟨Y,a,b,h⟩ (by trivial)
    exact ⟨s,Finset.mem_univ _,by simpa using d⟩
  · rintro ⟨n,h⟩
    exact stage160 H p q n h
#print axioms finiteStage164

theorem compactStage164 [∀ n, TopologicalSpace (Local161 H p q n)]
    [∀ n, CompactSpace (Local161 H p q n)]
    (graph : ∀ n, IsClosed {z : Local161 H p q n × Local161 H p q (n+1) |
      Nonempty (Extend161 H p q z.1 z.2)}) :
    retainsFork p q ↔ ∃ n, ¬ SelectedV7133Fill (p.val n) (q.val n) := by
  classical
  constructor
  · intro bad
    by_contra e
    push Not at e
    let W := ∀ n, Local161 H p q n
    have seed (n : ℕ) : Nonempty (Local161 H p q n) := by
      obtain ⟨Y,a,b,h⟩ := e n
      exact ⟨⟨Y,a,b,h⟩⟩
    have build (n : ℕ) : ∀ w : W, ∃ z : W, (∀ k ≥ n, z k = w k) ∧
        ∀ k < n, Nonempty (Extend161 H p q (z k) (z (k+1))) := by
      induction n with
      | zero => exact fun w => ⟨w,fun _ _ => rfl,fun _ h => (Nat.not_lt_zero _ h).elim⟩
      | succ n ih =>
        intro w
        let v := Function.update w n (down164 H p q (w (n+1)))
        obtain ⟨z,hz,good⟩ := ih v
        have agree (k : ℕ) (hk : k ≥ n+1) : z k = w k := by
          rw [hz k (by omega)]
          exact Function.update_of_ne (by omega : k ≠ n) _ _
        refine ⟨z,agree,?_⟩
        intro k hk
        by_cases h : k = n
        · subst k
          rw [agree _ le_rfl,hz n le_rfl]
          simp only [v,Function.update_self]
          exact ⟨downEdge164 H p q _⟩
        · exact good k (by omega)
    refine compact163 H p q (W := W) (fun n w => w n) ?_ ?_ bad
    · intro n
      exact (graph n).preimage ((continuous_apply n).prodMk (continuous_apply (n+1)))
    · intro N
      obtain ⟨z,_,good⟩ := build N (fun n => Classical.choice (seed n))
      exact ⟨z,good⟩
  · rintro ⟨n,h⟩
    exact stage160 H p q n h
#print axioms compactStage164

theorem localFinite164 [∀ n, Fintype (B n)] [∀ n, ∀ a b : B n, Fintype (a ⟶ b)]
    (n : ℕ) : Finite (Local161 H p q n) := by
  let pack : Local161 H p q n → Tests160 (X.obj n) := fun s => ⟨s.target,s.a,s.b⟩
  apply Finite.of_injective pack
  rintro ⟨Y,a,b,u⟩ ⟨Z,c,d,v⟩ e
  change (Sigma.mk Y (a,b) : Tests160 (X.obj n)) = Sigma.mk Z (c,d) at e
  cases e
  rfl
#print axioms localFinite164

end Filling

section Native

variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Space₅" => SelectedV675Space

open scoped Classical

theorem five164 {r s : Rte} (f : Tri r s) :
    ∃ (X : Space₅ f f) (i : SelectedV7133Fork (fun z : X ⟶ X => selectedV763Genuine f f z)),
      retainsFork i.val.1 i.val.2 ∧
      ∀ (B : ℕ → Type) [∀ n, Category.{0} (B n)] [∀ n, Fintype (B n)]
        [∀ n, ∀ a b : B n, Fintype (a ⟶ b)] (H : ∀ n, B (n+1) ⥤ B n)
        (O : ∀ n, Space₅ f f ⥤ B n) (e : ∀ n, O n ≅ O (n+1) ⋙ H n),
        (retainsFork ((lift159 H O e).map i.val.1) ((lift159 H O e).map i.val.2) ↔
          ∃ n, ¬ SelectedV7133Fill ((O n).map i.val.1) ((O n).map i.val.2)) := by
  obtain ⟨X,i,h,_,_⟩ := genuineJoint f
  refine ⟨X,i,h,?_⟩
  intro B _ _ _ H O e
  exact finiteStage164 H ((lift159 H O e).map i.val.1) ((lift159 H O e).map i.val.2)
    (localFinite164 H _ _)
#print axioms five164

end Native

section Memory
variable {I : Type} (live : I → Finset ℕ) (S old : Finset I)
  (N cap : ℕ) (keepCost dropCost readCost : ℕ)

def plans164 := (feasible live S N).filter (fun U => U.card ≤ cap)
#print axioms plans164

theorem plan164 : (plans164 live S N cap).Nonempty ↔
    ∃ U ∈ minima live S N, U.card ≤ cap := by
  constructor
  · rintro ⟨V,h⟩
    obtain ⟨f,b⟩ := Finset.mem_filter.mp h
    obtain ⟨U,u,t⟩ := Finset.exists_min_image (feasible live S N) Finset.card ⟨V,f⟩
    exact ⟨U,Finset.mem_filter.mpr ⟨u,t⟩,(t V f).trans b⟩
  · rintro ⟨U,h,c⟩
    exact ⟨U,Finset.mem_filter.mpr ⟨(Finset.mem_filter.mp h).1,c⟩⟩
#print axioms plan164

variable [DecidableEq I]

def price164 (U : Finset I) :=
  keepCost * (old ∩ U).card + dropCost * (old \ U).card + readCost * (U \ old).card
#print axioms price164

theorem optimize164 (ok : ∃ U ∈ minima live S N, U.card ≤ cap) :
    ∃ U ∈ plans164 live S N cap,
      (∀ V ∈ plans164 live S N cap, price164 old keepCost dropCost readCost U ≤
        price164 old keepCost dropCost readCost V) ∧
      (old \ (old \ U)) ∪ (U \ old) = U ∧
      ∀ {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
        (i : SelectedV7133Fork G) (x y : List Bool), x.length ≤ N → y.length ≤ N →
          snapshot live U i x = snapshot live U i y → x = y := by
  obtain ⟨U,h,t⟩ := Finset.exists_min_image _ (price164 old keepCost dropCost readCost)
    ((plan164 live S N cap).mpr ok)
  refine ⟨U,h,t,?_,?_⟩
  · ext k
    simp only [Finset.mem_union,Finset.mem_sdiff]
    tauto
  · intro C _ X G i
    have gap : gaps live U N = ∅ := (Finset.mem_filter.mp (Finset.mem_filter.mp h).1).2
    exact (windowCriterion live U N i).mp ((planExists live U N).mpr gap)
#print axioms optimize164

end Memory

section Stop
variable {I : Type} (pending : ℕ → Finset I) (credit : ℕ → ℕ) (D : ℕ)

def rank164 (t : ℕ) := (pending t).card + credit t
#print axioms rank164

theorem stop164 (_pos : 0 < D)
    (drain : ∀ t, pending t ≠ ∅ →
      (pending (t+D)).card + 1 ≤ (pending t).card + (credit t - credit (t+D)))
    (spent : ∀ t, credit (t+D) ≤ credit t)
    (halt : ∀ t, pending t = ∅ → ∀ u ≥ t, pending u = ∅) :
    ∃ t ≤ rank164 pending credit 0 * D, ∀ u ≥ t, pending u = ∅ := by
  have aux (b : ℕ) : ∀ k, rank164 pending credit k ≤ b →
      ∃ t ≤ k + b*D, ∀ u ≥ t, pending u = ∅ := by
    induction b with
    | zero =>
      intro k h
      unfold rank164 at h
      exact ⟨k,by simp,halt k (Finset.card_eq_zero.mp (by omega))⟩
    | succ b ih =>
      intro k h
      by_cases e : pending k = ∅
      · exact ⟨k,by omega,halt k e⟩
      have lower : rank164 pending credit (k+D) ≤ b := by
        have a := drain k e
        have c := spent k
        unfold rank164 at *
        omega
      obtain ⟨t,ht,z⟩ := ih (k+D) lower
      exact ⟨t,by rw [Nat.succ_mul]; omega,z⟩
  simpa using aux (rank164 pending credit 0) 0 le_rfl
#print axioms stop164

theorem bounded164 (pos : 0 < D) (cap faults : ℕ)
    (size : (pending 0).card ≤ cap) (budget : credit 0 ≤ faults)
    (drain : ∀ t, pending t ≠ ∅ →
      (pending (t+D)).card + 1 ≤ (pending t).card + (credit t - credit (t+D)))
    (spent : ∀ t, credit (t+D) ≤ credit t)
    (halt : ∀ t, pending t = ∅ → ∀ u ≥ t, pending u = ∅) :
    ∀ u ≥ (cap + faults)*D, pending u = ∅ := by
  obtain ⟨t,h,z⟩ := stop164 pending credit D pos drain spent halt
  intro u hu
  exact z u (h.trans ((Nat.mul_le_mul_right D (Nat.add_le_add size budget)).trans hu))
#print axioms bounded164

end Stop

section Delivery
variable {I V : Type} [DecidableEq I] (m : I → Option V)
  (events : ℕ → Finset I × I × I) (v : V) (dest : I)

theorem protected164 (init : ∀ i w, m i = some w → w = v) (n : ℕ)
    (present : run161 m events n dest = some v)
    (safe : ∀ t ≥ n, dest ∉ (events t).1) :
    ∀ t ≥ n, run161 m events t dest = some v := by
  intro t ht
  induction t, ht using Nat.le_induction with
  | base => exact present
  | succ t h ih =>
    rw [run161,send161]
    split
    · simp [crash161,safe t h,ih]
    · rename_i w hw
      by_cases e : dest = (events t).2.2
      · rw [e,Function.update_self]
        unfold crash161 at hw
        split at hw
        · contradiction
        · exact congrArg some (integrity161 m events v init t _ _ hw)
      · rw [Function.update_of_ne e]
        simp [crash161,safe t h,ih]
#print axioms protected164

theorem async164 (init : ∀ i w, m i = some w → w = v) (D : ℕ)
    (service : ∀ t, ∃ n ≥ t, n < t + D ∧ run161 m events n (events n).2.1 = some v ∧
      (events n).2.1 ∉ (events n).1 ∧ (events n).2.2 = dest)
    (t : ℕ) (safe : ∀ k ≥ t+D, dest ∉ (events k).1)
    (quiet : ∀ k, t ≤ k → k < t+D → dest ∉ (events k).1) :
    ∀ k ≥ t+D, run161 m events k dest = some v := by
  obtain ⟨n,hn,b,s,l,d⟩ := service t
  have a : run161 m events (n+1) dest = some v := by
    rw [← d]
    simp [run161,send161,crash161,l,s]
  have h : ∀ k ≥ n+1, dest ∉ (events k).1 := by
    intro k hk
    by_cases e : k < t+D
    · exact quiet k (by omega) e
    · exact safe k (by omega)
  intro k hk
  exact protected164 m events v dest init (n+1) a h k (by omega)
#print axioms async164

end Delivery
end
end KUOS.Architecture.DependentOriginationEtaV164
