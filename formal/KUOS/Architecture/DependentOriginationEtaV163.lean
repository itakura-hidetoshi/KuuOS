import KUOS.Architecture.DependentOriginationEtaV162

/-! Generator tests for actual coherence, equivalent towers and compact observation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV163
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

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket



def point163 (h : i ≤ j) {x y : Br i j} (p q : path159 hc f x h ≅ path159 hc f y h) :=
  ∀ (A : Extensions (J j) E) (b : Index (K i)),
    ((restrictIso p).hom.as.app A).hom.as.app b =
    ((restrictIso q).hom.as.app A).hom.as.app b
#print axioms point163

theorem detect163 (h : i ≤ j) {x y : Br i j} (p q : path159 hc f x h ≅ path159 hc f y h) :
    point163 hc f h p q ↔ p = q := by
  constructor
  · intro e
    apply (observedEquiv _ _).injective
    change restrictIso p = restrictIso q
    apply Iso.ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro A
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    exact e A
  · rintro rfl A b
    rfl
#print axioms detect163

def test163 (h : i ≤ j) :=
  ∀ {x y z v : Br i j} {m n : ℕ} (a : Spin161 x y) (b : Spin161 x z)
    (u : Short162 y v m) (t : Short162 z v n), m+n ≤ 3 →
    point163 hc f h (spin161 hc f h a ≪≫ shortIso162 hc f h u)
      (spin161 hc f h b ≪≫ shortIso162 hc f h t)
#print axioms test163

def independent163 (h : i ≤ j) :=
  ∀ x y (p q : path159 hc f x h ≅ path159 hc f y h),
    Route160 (move161 hc f h) x y p → Route160 (move161 hc f h) x y q → p = q
#print axioms independent163

theorem exactTest163 (h : i ≤ j) (r : Br i j) :
    independent163 hc f h ↔ test163 hc f h := by
  constructor
  · intro e x y z v m n a b u t _
    have route {s w : Br i j} {d : ℕ} (l : Short162 s w d) :
        Route160 (move161 hc f h) s w (shortIso162 hc f h l) := by
      cases l with
      | nil => exact .idle _
      | one g => exact .atom ⟨g,rfl⟩
      | two g k => exact .cat (.atom ⟨g,rfl⟩) (.atom ⟨k,rfl⟩)
    apply (detect163 hc f h _ _).mpr
    exact e _ _ _ _ (.cat (.atom ⟨a,rfl⟩) (route u)) (.cat (.atom ⟨b,rfl⟩) (route t))
  · intro e
    apply (loops160 _).mpr
    apply coherence162 hc f h r
    intro x y z v m n a b u t d
    exact congrArg restrictIso ((detect163 hc f h _ _).mp (e a b u t d))
#print axioms exactTest163

theorem thin163 (h : i ≤ j)
    (thin : ∀ {A B : E} (a b : A ⟶ B), Subsingleton (a ⟶ b)) :
    independent163 hc f h := by
  intro x y p q _ _
  apply (detect163 hc f h _ _).mp
  intro A b
  exact (thin _ _).elim _ _
#print axioms thin163

theorem universal163 (h : i ≤ j) (r : Br i j) (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (test163 hc f h ↔ ∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) := by
  obtain ⟨a,b,c,d,e⟩ := integrated (J i) E hc F
  refine ⟨a,b,c,d,e,?_⟩
  rw [← exactTest163 hc f h r]
  constructor
  · intro u x y
    obtain ⟨p,hp⟩ := reach161 hc f x y h
    exact ⟨p,hp,fun q hq => u x y q p hq hp⟩
  · intro u x y p q hp hq
    exact (u x y).unique hp hq
#print axioms universal163

end Sites

section Towers
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  [∀ n, (H n).IsEquivalence]

def propagate163 (P Q : Tower159 H) (a : P.obj 0 ⟶ Q.obj 0) :
    ∀ n, P.obj n ⟶ Q.obj n
  | 0 => a
  | n+1 => (H n).preimage ((P.glue n).inv ≫ propagate163 P Q a n ≫ (Q.glue n).hom)
#print axioms propagate163

def liftArrow163 (P Q : Tower159 H) (a : P.obj 0 ⟶ Q.obj 0) : P ⟶ Q :=
  ⟨propagate163 H P Q a,by
    intro n
    rw [propagate163,Functor.map_preimage,Iso.hom_inv_id_assoc]⟩
#print axioms liftArrow163

theorem determined163 (P Q : Tower159 H) (a : P ⟶ Q) :
    liftArrow163 H P Q (a.val 0) = a := by
  apply Subtype.ext
  funext n
  change propagate163 H P Q (a.val 0) n = a.val n
  induction n with
  | zero => rfl
  | succ n ih =>
    apply (H n).map_injective
    rw [propagate163,Functor.map_preimage,ih,a.property,Iso.inv_hom_id_assoc]
#print axioms determined163

def ascend163 (x : B 0) : ∀ n, B n
  | 0 => x
  | n+1 => (H n).objPreimage (ascend163 x n)
#print axioms ascend163

def section163 (x : B 0) : Tower159 H where
  obj := ascend163 H x
  glue n := ((H n).objObjPreimageIso (ascend163 H x n)).symm
#print axioms section163

def limit163 : B 0 ≌ Tower159 H := by
  let F := project159 H 0
  let ff : F.FullyFaithful := {
    preimage := fun {P Q} a => liftArrow163 H P Q a
    map_preimage := fun _ => rfl
    preimage_map := fun {P Q} a => determined163 H P Q a }
  letI := ff.full
  letI := ff.faithful
  letI : F.EssSurj := ⟨fun x => ⟨section163 H x,⟨Iso.refl x⟩⟩⟩
  letI : F.IsEquivalence := {}
  exact F.asEquivalence.symm
#print axioms limit163

def represent163 {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D)
    (d : ∀ n, X (n+1) ⟶ X n) (T : D) [∀ n, (transition161 X d T n).IsEquivalence] :
    (T ⟶ X 0) ≌ Tower159 (B := fun n => T ⟶ X n) (transition161 X d T) :=
  limit163 (B := fun n => T ⟶ X n) (transition161 X d T)
#print axioms represent163

end Towers

section Compact
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {X : Tower159 H} (p q : X ⟶ X)

theorem compact163 {W : Type} [TopologicalSpace W] [CompactSpace W]
    (s : ∀ n, W → Local161 H p q n)
    (closed : ∀ n, IsClosed {w | Nonempty (Extend161 H p q (s n w) (s (n+1) w))})
    (finite : ∀ N : ℕ, ∃ w, ∀ n < N, Nonempty (Extend161 H p q (s n w) (s (n+1) w))) :
    ¬ retainsFork p q := by
  classical
  let U : ℕ → Set W := fun n => {w | Nonempty (Extend161 H p q (s n w) (s (n+1) w))}ᶜ
  have witnessAll : ∃ w : W, ∀ n, w ∉ U n := by
    by_contra bad
    push Not at bad
    have cover : Set.univ ⊆ ⋃ n, U n := fun w _ => Set.mem_iUnion.mpr (bad w)
    obtain ⟨F,hF⟩ := isCompact_univ.elim_finite_subcover U (fun n => (closed n).isOpen_compl) cover
    obtain ⟨w,hw⟩ := finite (F.sup id + 1)
    obtain ⟨n,hn⟩ := Set.mem_iUnion.mp (hF (Set.mem_univ w))
    obtain ⟨e,t⟩ := Set.mem_iUnion.mp hn
    have bound : n ≤ F.sup id := Finset.le_sup (f := id) e
    exact t (hw n (Nat.lt_succ_of_le bound))
  obtain ⟨w,hw⟩ := witnessAll
  apply (survival161 H p q).mpr
  refine ⟨fun n a => a = s n w,⟨_,rfl⟩,?_⟩
  rintro n _ rfl
  exact ⟨_,rfl,Classical.byContradiction (hw n)⟩
#print axioms compact163

end Compact

section Witnesses
variable {I : Type} (live : I → Finset ℕ) (S : Finset I) (N : ℕ)
  {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

theorem simultaneous163 (ok : gaps live S N = ∅) :
    ∃ U ∈ minima live S N, ∀ (D : Type) (p : D → SelectedV7133Fork G)
      (x y : D → List Bool), (∀ d, (x d).length ≤ N) → (∀ d, (y d).length ≤ N) →
      (∀ d, snapshot live U (p d) (x d) = snapshot live U (p d) (y d)) → x = y := by
  obtain ⟨U,hU⟩ := (planExists live S N).mpr ok
  refine ⟨U,hU,?_⟩
  intro D p x y hx hy e
  funext d
  exact localRestore live S N (p d) hU (hx d) (hy d) (e d)
#print axioms simultaneous163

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

theorem genuine163 {r s : Rte} (f : Tri r s) (ok : gaps live S N = ∅) :
    ∃ (A : Space₅ f f) (p : SelectedV7133Fork (fun z : A ⟶ A => selectedV763Genuine f f z)),
      retainsFork p.val.1 p.val.2 ∧
      ∃ U ∈ minima live S N, ∀ x y : List Bool, x.length ≤ N → y.length ≤ N →
        snapshot live U p x = snapshot live U p y → x = y := by
  obtain ⟨A,p,h,_,_⟩ := genuineJoint f
  obtain ⟨U,u⟩ := (planExists live S N).mpr ok
  exact ⟨A,p,h,U,u,fun _ _ hx hy e => localRestore live S N p u hx hy e⟩
#print axioms genuine163

end Native

theorem noFixed163 (budget : I → ℕ) (B : ℕ)
    (cap : ∀ k ∈ S, SelectedV7134Fits i (budget k) (live k : Set ℕ))
    (bound : ∀ k ∈ S, budget k ≤ B) :
    ∃ x y : List Bool, x.length ≤ B+1 ∧ y.length ≤ B+1 ∧
      snapshot live S i x = snapshot live S i y ∧ x ≠ y := by
  by_contra e
  push Not at e
  obtain ⟨k,hk,w⟩ := memoryFloor live S (B+1) i budget cap
    ((windowCriterion live S (B+1) i).mpr e) (by omega)
  exact Nat.not_succ_le_self B (w.trans (bound k hk))
#print axioms noFixed163

end Witnesses

section Vector
variable {C : Type} [Category.{0} C] {X : C} [Fintype C]
  [∀ Y : C, Fintype (X ⟶ Y)] [∀ Y : C, DecidableEq (X ⟶ Y)]
  {D : Type} {n : ℕ} (p q : Fin n → D → (X ⟶ X))

def record163 (x : D) : Fin n → Bool := fun k => bit162 (p k) (q k) x
#print axioms record163

theorem minimal163 {M : Type} (encode : D → M) (readout : M → Fin n → Bool)
    (ok : ∀ x k, readout (encode x) k = true ↔ retainsFork (p k x) (q k x)) :
    ∃ decode : M → Fin n → Bool, ∀ x, decode (encode x) = record163 p q x := by
  refine ⟨readout,fun x => ?_⟩
  funext k
  exact Bool.eq_iff_iff.mpr ((ok x k).trans (exact162 (p k) (q k) x).symm)
#print axioms minimal163

theorem capacity163 {M : Type} [Fintype M] (encode : D → M) (readout : M → Fin n → Bool)
    (ok : ∀ x k, readout (encode x) k = true ↔ retainsFork (p k x) (q k x))
    (rich : Function.Surjective (record163 p q)) : 2^n ≤ Fintype.card M := by
  obtain ⟨decode,h⟩ := minimal163 p q encode readout ok
  have onto : Function.Surjective decode := by
    intro y
    obtain ⟨x,rfl⟩ := rich y
    exact ⟨encode x,h x⟩
  simpa using Fintype.card_le_of_surjective decode onto
#print axioms capacity163

end Vector

section Recovery
variable {I V : Type} [DecidableEq I] (copies : Finset I) (loss : ℕ → Finset I)
  (m : I → Option V) (v : V)

def rounds163 : ℕ → I → Option V
  | 0 => m
  | n+1 => fun i => if i ∈ copies then
      restore162 (crash161 (rounds163 n) (loss n)) copies.toList i i else none
#print axioms rounds163

theorem repeated163 (init : ∀ i ∈ copies, m i = some v)
    (budget : ∀ n, (loss n).card < copies.card) (n : ℕ) :
    ∀ i ∈ copies, rounds163 copies loss m n i = some v := by
  induction n with
  | zero => exact init
  | succ n ih =>
    intro i hi
    simp only [rounds163,if_pos hi]
    exact redundancy162 _ _ _ v ih (budget n) i
#print axioms repeated163

theorem steady163 (init : ∀ i ∈ copies, m i = some v)
    (budget : ∀ n, (loss n).card < copies.card) (n : ℕ) :
    rounds163 copies loss m (n+2) = rounds163 copies loss m (n+1) := by
  funext i
  by_cases h : i ∈ copies
  · exact (repeated163 copies loss m v init budget _ i h).trans
      (repeated163 copies loss m v init budget _ i h).symm
  · simp [rounds163,h]
#print axioms steady163

theorem deadline163 (N D : ℕ) (old relay next : ℕ → I) (send ack : ℕ → ℕ)
    (ordered : ∀ n < N, send n ≤ ack n)
    (delay : ∀ n < N, ack n ≤ send n + D)
    (serial : ∀ n < N, send n ≤ n * D)
    (init : ∀ i ∈ copies, m i = some v)
    (budget : ∀ n, (loss n).card < copies.card)
    (inside : ∀ n < N, next n ∈ copies) (t : ℕ) (ht : N*D ≤ t) :
    active159 N old relay next send ack t = (Finset.range N).image next ∧
    ∀ i ∈ active159 N old relay next send ack t, rounds163 copies loss m N i = some v := by
  have done (n : ℕ) (h : n < N) : ack n ≤ t := by
    have e := Nat.mul_le_mul_right D (show n+1 ≤ N from h)
    rw [Nat.succ_mul] at e
    exact (delay n h).trans ((Nat.add_le_add_right (serial n h) D).trans (e.trans ht))
  rw [delivered159 N old relay next send ack ordered t done]
  refine ⟨rfl,?_⟩
  intro i hi
  obtain ⟨n,hn,rfl⟩ := Finset.mem_image.mp hi
  exact repeated163 copies loss m v init budget N _ (inside n (Finset.mem_range.mp hn))
#print axioms deadline163

end Recovery
end
end KUOS.Architecture.DependentOriginationEtaV163
