import KUOS.Architecture.DependentOriginationEtaV212
import KUOS.Architecture.DependentOriginationEtaMandalaV1

/-! Transport of actual observation kernels and the C60 antichain obstruction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Directional transport bounds independence, mutual transport bounds storage.
No action on witnesses is inferred merely from a permutation of the darts. -/
namespace KUOS.Architecture.DependentOriginationEtaV213
open KUOS.Architecture.DependentOriginationEtaV212
open KUOS.Architecture.DependentOriginationEtaMandalaV1
open KUOS.Architecture.DependentOriginationEtaV211
open KUOS.Architecture.DependentOriginationEtaV210Parity
open KUOS.Architecture.C60PoleExchange
open Kuu.F112.Physical
set_option autoImplicit false
set_option maxHeartbeats 6000000
set_option maxRecDepth 16384

section Incidence
variable {G : Type*} [Group G] (L : Dart → Subgroup G)

def ordered213 : Prop :=
  ∀ e : OrigEdge, L (.first e) ≤ L (.second e) ∨ L (.second e) ≤ L (.first e)
#print axioms ordered213

theorem anti213 {n : ℕ} (u : Fin n → Dart)
    (sep : separate212 (fun i => L (u i))) {i j : Fin n} (ne : i ≠ j) :
    ¬ L (u i) ≤ L (u j) := by
  obtain ⟨z,nz,h⟩ := sep j
  exact fun le => nz (le (h i ne))
#print axioms anti213

theorem bound213 (ord : ordered213 L) {n : ℕ} (u : Fin n → Dart)
    (sep : separate212 (fun i => L (u i))) : n ≤ 30 := by
  have cmp (a b : Dart) (e : a.edge = b.edge) : L a ≤ L b ∨ L b ≤ L a := by
    cases a with
    | first x =>
      cases b with
      | first y =>
        change x = y at e
        subst y
        exact Or.inl le_rfl
      | second y =>
        change x = y at e
        subst y
        exact ord x
    | second x =>
      cases b with
      | first y =>
        change x = y at e
        subst y
        exact (ord x).symm
      | second y =>
        change x = y at e
        subst y
        exact Or.inl le_rfl
  have inj : Function.Injective (fun i => (u i).edge) := by
    intro i j h
    by_contra ne
    exact (cmp (u i) (u j) h).elim (anti213 L u sep ne) (anti213 L u sep (Ne.symm ne))
  have h := Fintype.card_le_of_injective _ inj
  rwa [Fintype.card_fin,show Fintype.card OrigEdge = 30 by decide] at h
#print axioms bound213

theorem split213 (u : Fin 31 → Dart) (sep : separate212 (fun i => L (u i))) :
    ∃ e : OrigEdge, ∀ a b : Bool, ∃ z : G,
      (a = false ↔ z ∈ L (.first e)) ∧ (b = false ↔ z ∈ L (.second e)) := by
  by_contra no
  refine (by decide : ¬ (31 : ℕ) ≤ 30) (bound213 L ?_ u sep)
  intro e
  by_contra neither
  exact no ⟨e,(pair212 L _ _).mpr (not_or.mp neither)⟩
#print axioms split213

def lifts213 (r : Dart → Dart) (p : G →* G) : Prop :=
  ∀ (z : G) (d : Dart), p z ∈ L (r d) ↔ z ∈ L d
#print axioms lifts213

theorem compose213 {r s : Dart → Dart} {p q : G →* G}
    (a : lifts213 L r p) (b : lifts213 L s q) :
    lifts213 L (s ∘ r) (q.comp p) :=
  fun z d => (b (p z) (r d)).trans (a z d)
#print axioms compose213

theorem pole213 {p : G →* G} (h : lifts213 L flipDart p) (z : G) (d : Dart) :
    p (p z) ∈ L d ↔ z ∈ L d := by
  have e := compose213 L h h z d
  simpa only [Function.comp_apply,dartTwice,MonoidHom.comp_apply] using e
#print axioms pole213

theorem orbit213 {n : ℕ} (u : Fin n → Dart) (a : Dart) (z : G) (ne : z ∉ L a)
    (move : ∀ i, ∃ (r : Dart → Dart) (p : G →* G), lifts213 L r p ∧ r a = u i ∧
      ∀ j, j ≠ i → ∃ b, r b = u j ∧ z ∈ L b) :
    separate212 (fun i => L (u i)) := by
  intro i
  obtain ⟨r,p,h,e,rest⟩ := move i
  refine ⟨p z,?_,?_⟩
  · change p z ∉ L (u i)
    rw [← e,h]
    exact ne
  intro j diff
  obtain ⟨b,k,hb⟩ := rest j diff
  change p z ∈ L (u j)
  rw [← k,h]
  exact hb
#print axioms orbit213

theorem fullCost213 (sep : separate212 L) {k : ℕ} (cap : budget212 L k) :
    2 ^ 60 ≤ k := by
  classical
  let e : Dart ≃ Fin 60 := Fintype.equivFinOfCardEq vertex_card
  apply lower212 L (fun i : Fin 60 => e.symm i) _ cap
  intro i
  obtain ⟨z,nz,h⟩ := sep (e.symm i)
  exact ⟨z,nz,fun j ne => h _ (fun eq => ne (e.symm.injective eq))⟩
#print axioms fullCost213

theorem independentModel213 (g : G) (ne : g ≠ 1) :
    ∃ M : Dart → Subgroup (Dart → G), separate212 M ∧ ¬ budget212 M (2 ^ 30) := by
  let ev : Dart → ((Dart → G) →* G) := fun d =>
    { toFun := fun z => z d
      map_one' := rfl
      map_mul' := fun _ _ => rfl }
  let M := fun d => (ev d).ker
  have sep : separate212 M := by
    intro d
    refine ⟨fun j => if j = d then g else 1,?_,?_⟩
    · change (if d = d then g else (1 : G)) ≠ 1
      rwa [if_pos rfl]
    intro j h
    change (if j = d then g else (1 : G)) = 1
    exact if_neg h
  exact ⟨M,sep,fun cap => (by decide : ¬ (2 : ℕ)^60 ≤ 2^30) (fullCost213 M sep cap)⟩
#print axioms independentModel213

theorem inner213 {H : Type*} [Group H] (r : G →* H) (w z : G) :
    r (w * z * w⁻¹) = 1 ↔ r z = 1 := by
  rw [map_mul,map_mul,map_inv]
  constructor
  · intro eq
    have same : r w * r z = r w :=
      mul_right_cancel (eq.trans (mul_inv_cancel (r w)).symm)
    exact mul_left_cancel (same.trans (mul_one (r w)).symm)
  intro eq
  rw [eq,mul_one,mul_inv_cancel]
#print axioms inner213

end Incidence





open KUOS.Architecture.DependentOriginationEtaV210


open KUOS.Architecture.DependentOriginationEtaV209
open KUOS.Architecture.DependentOriginationEtaV208
open KUOS.Architecture.DependentOriginationEtaV207
open KUOS.Architecture.DependentOriginationEtaV206
open KUOS.Architecture.DependentOriginationEtaV205
open KUOS.Architecture.DependentOriginationEtaV204
open KUOS.Architecture.DependentOriginationEtaV203
open KUOS.Architecture.DependentOriginationEtaV202
open KUOS.Architecture.DependentOriginationEtaV201
open KUOS.Architecture.DependentOriginationEtaV200
open KUOS.Architecture.DependentOriginationEtaV199
open KUOS.Architecture.DependentOriginationEtaV198
open KUOS.Architecture.DependentOriginationEtaV197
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
set_option maxHeartbeats 3600000
open KUOS.Architecture.DependentOriginationEtaV194
open KUOS.Architecture.DependentOriginationEtaV116 (Basis stackTest walk)
open KUOS.Architecture.DependentOriginationEtaV115 (point)
open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV195
open KUOS.Architecture.DependentOriginationEtaV196
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
set_option maxHeartbeats 16000000



section Propagation
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)

theorem step213 (w : p ⟶ p) {y x : X} (l : link176 p y x)
    (eq : w.as.app y = 𝟙 _) : w.as.app x = 𝟙 _ := by
  rcases l with ⟨f,h⟩|⟨f,h⟩
  · apply h
    change F.map f ◁ w.as.app x = F.map f ◁ 𝟙 (p.app x)
    rw [Bicategory.whiskerLeft_id]
    apply (cancel_mono (p.naturality f).hom).mp
    rw [w.as.naturality f,eq,Bicategory.id_whiskerRight,Category.comp_id,Category.id_comp]
  apply h
  change w.as.app x ▷ G.map f = 𝟙 (p.app x) ▷ G.map f
  rw [Bicategory.id_whiskerRight]
  apply (cancel_epi (p.naturality f).hom).mp
  rw [← w.as.naturality f,eq,Bicategory.whiskerLeft_id,Category.id_comp,Category.comp_id]
#print axioms step213

theorem path213 (w : p ⟶ p) {y x : X} (l : Relation.ReflTransGen (link176 p) y x)
    (eq : w.as.app y = 𝟙 _) : w.as.app x = 𝟙 _ := by
  induction l with
  | refl => exact eq
  | tail _ e ih => exact step213 p w e ih
#print axioms path213

end Propagation
section Compare




variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

set_option maxHeartbeats 2400000





local notation "Obs" => Sample209 hc f i j




def reach213 (x : Obs) (a b : points212 hc f x) : Prop :=
  Relation.ReflTransGen (link176 (((observe (path159 hc f x.root x.le)).app x.extensionObj).hom))
    a.val b.val
#print axioms reach213

theorem include213 (x : Obs) {a b : points212 hc f x} (h : reach213 hc f x a b) :
    kernel212 hc f x a ≤ kernel212 hc f x b := by
  intro z hz
  let p := ((observe (path159 hc f x.root x.le)).app x.extensionObj).hom
  let w : p ⟶ p := ((restrictIso z.val).hom.as.app x.extensionObj).hom
  have eq : w.as.app a.val = 𝟙 _ :=
    congrArg (fun t : CategoryTheory.Aut (face183 hc f x.le x.extensionObj a.val x.root) =>
      t.hom) ((read212 hc f x a z).mp hz)
  apply (read212 hc f x b z).mpr
  apply Iso.ext
  exact path213 p w h eq
#print axioms include213

theorem period213 (x : Obs) {a b : points212 hc f x} (h : reach213 hc f x a b)
    (z : joint199 hc f x.le x.root) (n : ℕ)
    (e : read208 hc f x.le x.root z x.extensionObj a ^ n = 1) :
    read208 hc f x.le x.root z x.extensionObj b ^ n = 1 := by
  let r := fun t : points212 hc f x =>
    (observeGroup186 hc f x.le x.extensionObj t.val x.root).comp
      (joint199 hc f x.le x.root).subtype
  change (r a z) ^ n = 1 at e
  change (r b z) ^ n = 1
  rw [← map_pow] at e ⊢
  exact include213 hc f x h (show z ^ n ∈ kernel212 hc f x a from e)
#print axioms period213

theorem conjugate213 (x : Obs) (a : points212 hc f x)
    (w z : joint199 hc f x.le x.root) :
    w * z * w⁻¹ ∈ kernel212 hc f x a ↔ z ∈ kernel212 hc f x a := by
  let r := (observeGroup186 hc f x.le x.extensionObj a.val x.root).comp
    (joint199 hc f x.le x.root).subtype
  change r (w * z * w⁻¹) = 1 ↔ r z = 1
  exact inner213 r w z
#print axioms conjugate213

theorem primeMask213 (x : Obs) (a : points212 hc f x)
    (z : joint199 hc f x.le x.root) {p : ℕ} (hp : Nat.Prime p) (kill : z ^ p = 1)
    (n : ℕ) (nd : ¬ p ∣ n) :
    z ^ n ∈ kernel212 hc f x a ↔ z ∈ kernel212 hc f x a := by
  let r := (observeGroup186 hc f x.le x.extensionObj a.val x.root).comp
    (joint199 hc f x.le x.root).subtype
  have e : (r z) ^ p = 1 := by rw [← map_pow,kill,map_one]
  constructor
  · intro h
    change r (z ^ n) = 1 at h
    rw [map_pow] at h
    change r z = 1
    by_contra ne
    exact prime210 (r z) ne hp e n nd h
  exact fun h => (kernel212 hc f x a).pow_mem h n
#print axioms primeMask213

theorem rigid213 (x : Obs) (u : Dart → points212 hc f x)
    (w z : joint199 hc f x.le x.root) {p : ℕ} (hp : Nat.Prime p) (kill : z ^ p = 1)
    (n : ℕ) (nd : ¬ p ∣ n) (a b : Dart)
    (hb : w * z ^ n * w⁻¹ ∉ kernel212 hc f x (u b))
    (only : ∀ d, d ≠ a → z ∈ kernel212 hc f x (u d)) : b = a := by
  by_contra diff
  exact hb ((conjugate213 hc f x (u b) w (z ^ n)).mpr
    ((primeMask213 hc f x (u b) z hp kill n nd).mpr (only b diff)))
#print axioms rigid213

theorem thirty213 (x : Obs) (u : Dart → points212 hc f x)
    (links : ∀ e : OrigEdge, reach213 hc f x (u (.first e)) (u (.second e)) ∨
      reach213 hc f x (u (.second e)) (u (.first e))) {n : ℕ} (v : Fin n → Dart)
    (sep : separate212 (fun i => kernel212 hc f x (u (v i)))) : n ≤ 30 := by
  refine bound213 (fun d => kernel212 hc f x (u d)) ?_ v sep
  intro e
  exact (links e).imp (include213 hc f x) (include213 hc f x)
#print axioms thirty213

theorem code213 (x : Obs) (u : Dart → points212 hc f x)
    (links : ∀ e : OrigEdge, reach213 hc f x (u (.first e)) (u (.second e)) ∧
      reach213 hc f x (u (.second e)) (u (.first e))) :
    budget212 (fun d => kernel212 hc f x (u d)) (2 ^ 30) :=
  cross212 hc f x u (fun e => le_antisymm (include213 hc f x (links e).1)
    (include213 hc f x (links e).2))
#print axioms code213

theorem connected213 (x : Obs) (u : Dart → points212 hc f x)
    (links : ∀ e : Edge, reach213 hc f x (u (edgeEndpoints e).1) (u (edgeEndpoints e).2) ∧
      reach213 hc f x (u (edgeEndpoints e).2) (u (edgeEndpoints e).1)) :
    budget212 (fun d => kernel212 hc f x (u d)) 2 := by
  let v : Fin 1 → Dart := fun _ => incidentDart .north .s0
  apply upper212 (u := v)
  intro z w h d
  have same (t : joint199 hc f x.le x.root) : t ∈ kernel212 hc f x (u d) ↔
      t ∈ kernel212 hc f x (u (v 0)) := by
    refine connectedDarts (fun a => t ∈ kernel212 hc f x (u a)) ?_ d (v 0)
    intro e
    exact ⟨fun m => include213 hc f x (links e).1 m,fun m => include213 hc f x (links e).2 m⟩
  exact (same z).trans ((h 0).trans (same w).symm)
#print axioms connected213

def localPeriods213 (x : Obs) (z : joint199 hc f x.le x.root) (n : ℕ) : Prop :=
  ∃ a : points212 hc f x, reach213 hc f x a (base212 hc f x) ∧
    read208 hc f x.le x.root z x.extensionObj a ^ n = 1
#print axioms localPeriods213

theorem residual213 (bad : ¬ pent188 hc f i j) :
    ∃ (x : Obs) (m : ℕ) (z : joint199 hc f x.le x.root), scan hc f x = x ∧
      0 < m ∧ value209 hc f x ^ m ≠ 1 ∧
      read208 hc f x.le x.root z x.extensionObj (base212 hc f x) = value209 hc f x ^ m ∧
      blocked210 hc f x (value209 hc f x ^ m) ∧
      ((∀ n, spectrum hc f x n ∨ localPeriods213 hc f x z n → n = 0) ∨
        ∃ p : ℕ, Nat.Prime p ∧ (value209 hc f x ^ m) ^ p = 1 ∧
          ∀ n, spectrum hc f x n ∨ localPeriods213 hc f x z n → p ∣ n) := by
  obtain ⟨x,fix,ne⟩ := badFixed hc f bad
  obtain ⟨m,pos,nz,blk,_⟩ := fixedSpectrum hc f x fix ne
  obtain ⟨z,_,eq⟩ := recover209 hc f x m nz
  refine ⟨x,m,z,fix,pos,nz,eq,blk,?_⟩
  have kill (n : ℕ) (h : spectrum hc f x n ∨ localPeriods213 hc f x z n) :
      (value209 hc f x ^ m) ^ n = 1 := by
    rcases h with hs|⟨a,r,ha⟩
    · exact (fixedTests hc f x fix m nz).1 n hs
    rw [← eq]
    exact period213 hc f x r z n ha
  rcases blk with ⟨inf,_⟩|⟨p,hp,e,_⟩
  · left
    intro n h
    by_contra no
    exact inf n (Nat.pos_of_ne_zero no) (kill n h)
  right
  refine ⟨p,hp,e,?_⟩
  intro n h
  by_contra no
  exact prime210 _ nz hp e n no (kill n h)
#print axioms residual213

def escape213 : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ (m : ℕ) (z : joint199 hc f x.le x.root), 0 < m →
    read208 hc f x.le x.root z x.extensionObj (base212 hc f x) = value209 hc f x ^ m →
    blocked210 hc f x (value209 hc f x ^ m) →
    ∀ p : ℕ, Nat.Prime p → ∃ n, (spectrum hc f x n ∨ localPeriods213 hc f x z n) ∧ ¬ p ∣ n
#print axioms escape213

theorem pent213 : pent188 hc f i j ↔ escape213 (i := i) (j := j) hc f := by
  constructor
  · intro ok x _ m z _ eq _ p hp
    refine ⟨1,Or.inr ⟨base212 hc f x,Relation.ReflTransGen.refl,?_⟩,?_⟩
    · rw [pow_one,eq,(observe209 hc f).mp ok x,one_pow]
      rfl
    exact fun h => hp.ne_one (Nat.eq_one_of_dvd_one h)
  intro h
  by_contra bad
  obtain ⟨x,m,z,fix,pos,_,eq,blk,alt⟩ := residual213 hc f bad
  rcases alt with none|⟨p,hp,_,all⟩
  · obtain ⟨n,hn,no⟩ := h x fix m z pos eq blk 2 Nat.prime_two
    apply no
    rw [none n hn]
    exact dvd_zero _
  obtain ⟨n,hn,no⟩ := h x fix m z pos eq blk p hp
  exact no (all n hn)
#print axioms pent213

variable (h : i ≤ j) (r : Br i j)
include r in
theorem all213 (d : escape213 (i := i) (j := j) hc f)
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
  exact all212 hc f h r ((pent212 hc f).mp ((pent213 hc f).mpr d)) F
#print axioms all213

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV213
