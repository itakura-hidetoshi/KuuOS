import KUOS.Architecture.DependentOriginationEtaV182

/-! Invariant local cells for actual site rotations and history-dependent policies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV183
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
section Center
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {U V W : D}



def small183 (U : D) (g : U ⟶ U) := Subsingleton (g ⟶ 𝟙 U)
#print axioms small183

theorem probes183 (sep : separates182 U (small183 U)) :
    probe181 U ∧ Subsingleton (𝟙 U ≅ 𝟙 U) := by
  have rigid : Subsingleton (𝟙 U ≅ 𝟙 U) := by
    constructor
    intro z w
    apply Iso.ext
    exact sep _ _ (fun _ p _ => p.elim _ _)
  exact ⟨split182 (𝟙 U) (𝟙 _) (fun _ _ => rigid.elim _ _),rigid⟩
#print axioms probes183

theorem cover183 (g : U ⟶ U) (m : g ⟶ 𝟙 U) [Epi m]
    (unique : Subsingleton (g ⟶ 𝟙 U)) : separates182 U (small183 U) := by
  intro a b h
  exact (cancel_epi m).mp (h g unique m)
#print axioms cover183

end Center


section Frames
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A B C E F G M N : D}
  {p : A ⟶ B} {q : C ⟶ E} {r : F ⟶ G} {x y z : M ⟶ N}

def frame183 (u : Link p x) (v : Link q y) (l : Link p q) : x ≅ y :=
  realizeLink (linkChain (unshift u) (linkChain l v))
#print axioms frame183

theorem chain183 (u : Link p x) (v : Link q y) (w : Link r z)
    (l : Link p q) (t : Link q r) :
    frame183 u v l ≪≫ frame183 v w t = frame183 u w (linkChain l t) := by
  obtain ⟨⟨a⟩,⟨b⟩,i⟩ := u
  obtain ⟨⟨c⟩,⟨d⟩,j⟩ := v
  obtain ⟨⟨e⟩,⟨f⟩,k⟩ := w
  cases a
  cases b
  cases c
  cases d
  cases e
  cases f
  obtain ⟨⟨_⟩,⟨_⟩,s⟩ := l
  obtain ⟨⟨_⟩,⟨_⟩,t⟩ := t
  apply Iso.ext
  change (i.inv ≫ s.hom ≫ j.hom) ≫ j.inv ≫ t.hom ≫ k.hom =
    i.inv ≫ (s.hom ≫ t.hom) ≫ k.hom
  simp only [Category.assoc,Iso.hom_inv_id_assoc]
#print axioms chain183


theorem reverse183 (u : Link p x) (v : Link q y) (l : Link p q) :
    frame183 v u (unshift l) = (frame183 u v l).symm := by
  obtain ⟨⟨a⟩,⟨b⟩,i⟩ := u
  obtain ⟨⟨c⟩,⟨d⟩,j⟩ := v
  cases a
  cases b
  cases c
  cases d
  obtain ⟨⟨_⟩,⟨_⟩,s⟩ := l
  apply Iso.ext
  change j.inv ≫ s.inv ≫ i.hom = (j.inv ≫ s.inv) ≫ i.hom
  exact (Category.assoc _ _ _).symm
#print axioms reverse183

theorem idle183 (u : Link p x) : frame183 u u (keep p) = Iso.refl _ := by
  obtain ⟨⟨a⟩,⟨b⟩,i⟩ := u
  cases a
  cases b
  apply Iso.ext
  change i.inv ≫ 𝟙 _ ≫ i.hom = 𝟙 _
  rw [Category.id_comp,Iso.inv_hom_id]
#print axioms idle183

end Frames

section Routes
universe a b c
variable {C : Type a} [Category.{b} C] {I : Type c} {P : I → C}

theorem close183 (step : ∀ i j, (P i ≅ P j) → Prop)
    (R : ∀ i j, (P i ≅ P j) → Prop)
    (atom : ∀ i j p, step i j p → R i j p)
    (idle : ∀ i, R i i (Iso.refl _))
    (back : ∀ i j p, R i j p → R j i p.symm)
    (cat : ∀ i j k p q, R i j p → R j k q → R i k (p ≪≫ q))
    {i j} {p : P i ≅ P j} (r : Route160 step i j p) : R i j p := by
  induction r with
  | atom h => exact atom _ _ _ h
  | idle => exact idle _
  | back _ ih => exact back _ _ _ ih
  | cat _ _ ih jh => exact cat _ _ _ _ _ ih jh
#print axioms close183

end Routes

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket



variable (h : i ≤ j) (A : Extensions (J j) E) (b : Index (K i))

def face183 (x : Br i j) :=
  ((observe (path159 hc f x h)).app A).hom.app b
#print axioms face183

def cell183 {x y : Br i j} (p : path159 hc f x h ≅ path159 hc f y h) :
    face183 hc f h A b x ≅ face183 hc f h A b y where
  hom := ((restrictIso p).hom.as.app A).hom.as.app b
  inv := ((restrictIso p).inv.as.app A).hom.as.app b
  hom_inv_id := congrArg (fun m => (m.as.app A).hom.as.app b) (restrictIso p).hom_inv_id
  inv_hom_id := congrArg (fun m => (m.as.app A).hom.as.app b) (restrictIso p).inv_hom_id
#print axioms cell183

def edge183 {x y : Br i j} (s : Spin161 x y) :
    face183 hc f h A b x ≅ face183 hc f h A b y :=
  cell183 hc f h A b (x := x) (y := y)
    (realizeLink (linkChain (unshift (shift159 hc f x h))
      (linkChain (spinLink161 hc f s) (shift159 hc f y h))))
#print axioms edge183

variable (r : Br i j)

def stable183 (q : ∀ x, face183 hc f h A b x ⟶ face183 hc f h A b r) :=
  ∀ (x y : Br i j) (s : Spin161 x y), (edge183 hc f h A b s).hom ≫ q y = q x
#print axioms stable183

theorem transport183 (q : ∀ x, face183 hc f h A b x ⟶ face183 hc f h A b r)
    (fixedQ : stable183 hc f h A b r q) {x y : Br i j}
    {p : path159 hc f x h ≅ path159 hc f y h} (d : Route160 (move161 hc f h) x y p) :
    (cell183 hc f h A b (x := x) (y := y) p).hom ≫ q y = q x := by
  refine close183 (move161 hc f h)
    (fun x y p => (cell183 hc f h A b (x := x) (y := y) p).hom ≫ q y = q x)
    ?_ ?_ ?_ ?_ d
  · intro x y p a
    obtain ⟨s,rfl⟩ := a
    exact fixedQ _ _ s
  · intro x
    change 𝟙 _ ≫ q x = q x
    exact Category.id_comp _
  · intro x y p ih
    change (cell183 hc f h A b (x := x) (y := y) p).inv ≫ q x = q y
    rw [← ih,Iso.inv_hom_id_assoc]
  · intro x y z p t ih jh
    change ((cell183 hc f h A b (x := x) (y := y) p).hom ≫
      (cell183 hc f h A b (x := y) (y := z) t).hom) ≫ q z = q x
    rw [Category.assoc,jh,ih]
#print axioms transport183

def separates183 :=
  ∀ u v : face183 hc f h A b r ⟶ face183 hc f h A b r,
    (∀ q, stable183 hc f h A b r q → u ≫ q r = v ≫ q r) → u = v
#print axioms separates183

theorem local183 (sep : separates183 hc f h A b r)
    {p t : path159 hc f r h ≅ path159 hc f r h}
    (a : Route160 (move161 hc f h) r r p) (c : Route160 (move161 hc f h) r r t) :
    (cell183 hc f h A b (x := r) (y := r) p).hom =
      (cell183 hc f h A b (x := r) (y := r) t).hom := by
  apply sep
  intro q hq
  exact (transport183 hc f h A b r q hq a).trans (transport183 hc f h A b r q hq c).symm
#print axioms local183

def residual183 :=
  ∀ (a : Extensions (J j) E) (u : Index (K i)),
    u ∈ core176 (((observe (path159 hc f r h)).app a).hom) → separates183 hc f h a u r
#print axioms residual183


def raw183 (x : Br i j) (p : Link (gather159 hc f x).leg (gather159 hc f r).leg) :=
  cell183 hc f h A b (x := x) (y := r)
    (frame183 (shift159 hc f x h) (shift159 hc f r h) p)
#print axioms raw183

theorem rawStep183 {x y : Br i j} (s : Spin161 x y)
    (p : Link (gather159 hc f y).leg (gather159 hc f r).leg) :
    (edge183 hc f h A b s).hom ≫ (raw183 hc f h A b r y p).hom =
    (raw183 hc f h A b r x (linkChain (spinLink161 hc f s) p)).hom := by
  exact congrArg (fun z => (cell183 hc f h A b (x := x) (y := r) z).hom)
    (chain183 (shift159 hc f x h) (shift159 hc f y h) (shift159 hc f r h)
      (spinLink161 hc f s) p)
#print axioms rawStep183

theorem rawDetect183 (p : ∀ x : Br i j,
      Link (gather159 hc f x).leg (gather159 hc f r).leg)
    (compat : ∀ (x y : Br i j) (s : Spin161 x y),
      (raw183 hc f h A b r x (linkChain (spinLink161 hc f s) (p y))).hom =
      (raw183 hc f h A b r x (p x)).hom) :
    separates183 hc f h A b r := by
  intro u v tests
  apply (cancel_mono (raw183 hc f h A b r r (p r)).hom).mp
  apply tests (fun x => (raw183 hc f h A b r x (p x)).hom)
  intro x y s
  exact (rawStep183 hc f h A b r s (p y)).trans (compat x y s)
#print axioms rawDetect183

theorem unfold183 {x y : Br i j} {p : path159 hc f x h ≅ path159 hc f y h}
    (d : Route160 (move161 hc f h) x y p) :
    ∃ a : Link (gather159 hc f x).leg (gather159 hc f y).leg,
      frame183 (shift159 hc f x h) (shift159 hc f y h) a = p := by
  refine close183 (move161 hc f h)
    (fun x y p => ∃ a : Link (gather159 hc f x).leg (gather159 hc f y).leg,
      frame183 (shift159 hc f x h) (shift159 hc f y h) a = p)
    ?_ ?_ ?_ ?_ d
  · intro x y p a
    obtain ⟨s,rfl⟩ := a
    exact ⟨spinLink161 hc f s,rfl⟩
  · intro x
    exact ⟨_,idle183 (shift159 hc f x h)⟩
  · intro x y p ih
    obtain ⟨a,rfl⟩ := ih
    exact ⟨unshift a,reverse183 _ _ a⟩
  · intro x y z p t ih jh
    obtain ⟨a,rfl⟩ := ih
    obtain ⟨b,rfl⟩ := jh
    exact ⟨linkChain a b,(chain183 _ _ _ a b).symm⟩
#print axioms unfold183


theorem intrinsic183 : balance181 hc f h r ↔ residual183 hc f h r := by
  constructor
  · intro bal a u _ v w tests
    have root := (elementary165 hc f h r).mpr ((individual181 hc f h r).mp bal)
    obtain ⟨unit,comp,edge⟩ := composition165 hc f h r root
    let q := fun x => (cell183 hc f h a u (x := x) (y := r) (route165 hc f h x r)).hom
    have fixedQ : stable183 hc f h a u r q := by
      intro x y s
      have eq := comp x y r
      rw [edge x y s] at eq
      exact congrArg (fun p => (cell183 hc f h a u (x := x) (y := r) p).hom) eq
    have e := tests q fixedQ
    have qr : q r = 𝟙 _ := by
      dsimp only [q]
      rw [unit r]
      rfl
    rwa [qr,Category.comp_id,Category.comp_id] at e
  · intro sep
    rw [individual181,← elementary165 hc f h r,oneRoot164 hc f h r,coreTest177 hc f h r]
    intro x y s a u hu
    have d : Route160 (move161 hc f h) r r (defect165 hc f h r s) :=
      .cat (.back (actual165 hc f h x r)) (.cat (.atom ⟨s,rfl⟩) (actual165 hc f h y r))
    exact local183 hc f h a u r (sep a u hu) d (.idle r)
#print axioms intrinsic183

theorem compare183 (sep : residual183 hc f h r) (x y : Br i j) (s : Spin161 x y)
    (hb : b ∈ core176 (((observe (path159 hc f r h)).app A).hom)) :
    (edge183 hc f h A b s).hom ≫
      (cell183 hc f h A b (x := y) (y := r) (route165 hc f h y r)).hom =
      (cell183 hc f h A b (x := x) (y := r) (route165 hc f h x r)).hom :=
  (coreRoutes182 hc f h r).mp ((intrinsic183 hc f h r).mpr sep) x y s A b hb
#print axioms compare183


theorem rawCriterion183 : balance181 hc f h r ↔
    ∀ (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      ∃ p : ∀ x : Br i j, Link (gather159 hc f x).leg (gather159 hc f r).leg,
      ∀ (x y : Br i j) (s : Spin161 x y),
        (raw183 hc f h a u r x (linkChain (spinLink161 hc f s) (p y))).hom =
        (raw183 hc f h a u r x (p x)).hom := by
  constructor
  · intro bal a u hu
    have ex (x : Br i j) := unfold183 hc f h (actual165 hc f h x r)
    choose p hp using ex
    refine ⟨p,?_⟩
    intro x y s
    rw [← rawStep183 hc f h a u r s (p y)]
    unfold raw183
    rw [hp y,hp x]
    exact (coreRoutes182 hc f h r).mp bal x y s a u hu
  · intro test
    apply (intrinsic183 hc f h r).mpr
    intro a u hu
    obtain ⟨p,eq⟩ := test a u hu
    exact rawDetect183 hc f h a u r p eq
#print axioms rawCriterion183

theorem universal183 (sep : residual183 hc f h r)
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
  exact universal182 hc f h r ((rotation182 hc f h r).mp
    ((intrinsic183 hc f h r).mpr sep)) F
#print axioms universal183

end Sites

section Towers
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)


theorem apex183 (P : View166 X d (X 0)) (unit : P.obj 0 ≅ 𝟙 (X 0))
    (live : ∀ T (Q S : View166 X d T),
      live180 (B := fun n => T ⟶ X n) (transition161 X d T) Q S) :
    ∀ T, (cone167 X d P T).IsEquivalence := by
  apply (limit180 X d P live).mpr
  intro T
  let e (a : T ⟶ X 0) := Bicategory.whiskerLeftIso a unit ≪≫ ρ_ a
  have nat {a b : T ⟶ X 0} (m : a ⟶ b) :
      (m ▷ P.obj 0) ≫ (e b).hom = (e a).hom ≫ m := by
    change (m ▷ P.obj 0) ≫ b ◁ unit.hom ≫ (ρ_ b).hom =
      (a ◁ unit.hom ≫ (ρ_ a).hom) ≫ m
    rw [← Category.assoc,← Bicategory.whisker_exchange,Category.assoc,
      Bicategory.rightUnitor_naturality,Category.assoc]
  constructor
  · intro Q
    exact ⟨Q.obj 0,⟨e _⟩⟩
  · intro a b
    constructor
    · intro m n h
      change m ▷ P.obj 0 = n ▷ P.obj 0 at h
      apply (cancel_epi (e a).hom).mp
      rw [← nat,← nat,h]
    · intro z
      refine ⟨(e a).inv ≫ z ≫ (e b).hom,?_⟩
      apply (cancel_mono (e b).hom).mp
      exact (nat _).trans (Iso.hom_inv_id_assoc _ _)
#print axioms apex183

variable {I B : Type} [Category I] [Category B] (o : I) (r : ∀ j, o ⟶ j)
  (base : r o = 𝟙 o) (fan : ∀ {j k} (a : j ⟶ k), r j ≫ a = r k)
  (F G : I ⥤ B)

include base fan in
theorem diagram183 (epi : ∀ j, Epi (F.map (r j)))
    (m : F.obj o ⟶ G.obj o)
    (extend : ∀ j, ∃ z : F.obj j ⟶ G.obj j, F.map (r j) ≫ z = m ≫ G.map (r j)) :
    ∃! t : F ⟶ G, t.app o = m := by
  choose z hz using extend
  letI := epi
  have natural (j k : I) (a : j ⟶ k) : F.map a ≫ z k = z j ≫ G.map a := by
    apply (cancel_epi (F.map (r j))).mp
    rw [← Category.assoc,← Functor.map_comp,fan a,hz,← Category.assoc,hz,
      Category.assoc,← Functor.map_comp,fan a]
  refine ⟨⟨z,natural⟩,?_,?_⟩
  · change z o = m
    simpa [base] using hz o
  · intro t ht
    apply NatTrans.ext
    funext j
    apply (cancel_epi (F.map (r j))).mp
    change F.map (r j) ≫ t.app j = F.map (r j) ≫ z j
    rw [t.naturality,ht,hz]
#print axioms diagram183

end Towers

section Repair
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)


variable {L : Type} (S : Set (Joint177 i)) (x : List L → Joint177 i)
  (old : Joint177 i) (menu : List L → Joint177 i → ℕ → Joint177 i)

theorem policy183 (closed : IsClosed S)
    (best : ∀ h a j, best179 i S (x h) (menu h a j))
    (keep : ∀ h a, best179 i S (x h) a → ∀ j, menu h a j = a) :
    ∃ r : Joint177 i → List L → ℕ → Joint177 i → Joint177 i, ∀ a h j,
      r a h j ∈ rules180 i S (x h) a ∧ r a h j (x h) = menu h a j := by
  have ex (a : Joint177 i) := history182 i S closed (fun h _ => x h)
    (fun _ _ => a) (fun h j => menu h a j) (fun h j => best h a j)
    (fun h j ha => keep h a ha j)
  choose r hr using ex
  exact ⟨r,hr⟩
#print axioms policy183

variable (price : List L → Joint177 i → Joint177 i → ℝ)
  (V : List L → Joint177 i → ℝ)

def loss183 (h : List L) (l : L) (j : ℕ) :=
  price h old (menu h old j) + V (l :: h) (menu h old j)
#print axioms loss183

theorem mix183 (h : List L) (l : L) (p : ℕ → ℝ) (pos : ∀ j, 0 ≤ p j)
    (law : HasSum p 1) (z : ℝ)
    (sum : HasSum (fun j => p j * loss183 i old menu price V h l j) z)
    (lower : ∀ j, V h old ≤ loss183 i old menu price V h l j) :
    V h old ≤ z := by
  have eq : HasSum (fun j => p j * V h old) (V h old) := by
    simpa using law.mul_right (V h old)
  exact hasSum_le (fun j => mul_le_mul_of_nonneg_left (lower j) (pos j)) eq sum
#print axioms mix183

def total183 (h : List L) (a : Joint177 i) : List (L × ℕ) → ℝ
  | [] => V h a
  | (l,j) :: t => price h a (menu h a j) + total183 (l :: h) (menu h a j) t
#print axioms total183

theorem bound183 (lower : ∀ h a l j, V h a ≤ loss183 i a menu price V h l j)
    (h : List L) (t : List (L × ℕ)) :
    V h old ≤ total183 i menu price V h old t := by
  induction t generalizing h old with
  | nil => exact le_rfl
  | cons p t ih =>
    obtain ⟨l,j⟩ := p
    apply (lower h old l j).trans
    unfold loss183
    rw [total183]
    exact add_le_add le_rfl (ih (menu h old j) (l :: h))
#print axioms bound183

end Repair

section Resources
variable (income spend : ℕ → ℕ)
variable {I V : Type} [DecidableEq V] {k : ℕ} (m : ℕ → I → Option V) (v : V)
  (q : Fin k → I) (lag : ℕ → Fin k → ℕ)

theorem suffix183 (t s : ℕ) (lo : epoch179 m v q t < s) (hi : s ≤ t) :
    ∀ i, m s (q i) = some v := by
  induction t with
  | zero => omega
  | succ t ih =>
    rw [epoch179] at lo
    split at lo
    · rename_i ok
      by_cases e : s = t+1
      · subst s
        exact (decide_eq_true_eq.mp ok)
      · exact ih lo (by omega)
    · omega
#print axioms suffix183

def enough183 (t : ℕ) :=
  let a := epoch179 m v q t + 1
  a ≤ t ∧ ∀ i, a ≤ t-lag t i ∧ 2*k+1 ≤
    ∑ s ∈ Finset.Ico a (t-lag t i), if spend (s+1) < income (s+1) then 1 else 0
#print axioms enough183

theorem revive183 (t : ℕ) (h : enough183 income spend m v q lag t) :
    barrier174 v (arrival181 (budget182 income spend) m q lag) (epoch179 m v q t) t = true := by
  apply window181
  apply block182
  exact ⟨_,h.1,fun i s lo hi => suffix183 m v q t s lo hi i,h.2⟩
#print axioms revive183

theorem outage183 (N : ℕ) (dry : ∀ s > N, income s ≤ spend s) (t : ℕ) (ht : N ≤ t) :
    ticks181 (budget182 income spend) t = ticks181 (budget182 income spend) N := by
  induction ht with
  | refl => rfl
  | @step t le ih =>
    rw [ticks181,ih]
    simp [budget182]
    exact dry (t+1) (Nat.lt_succ_of_le le)
#print axioms outage183

def batch183 (t n : ℕ) : Fin (min n (budget182 income spend t)) ↪ Fin n :=
  ⟨fun j => ⟨j.val,lt_of_lt_of_le j.isLt (min_le_left _ _)⟩,
    fun _ _ h => Fin.ext (congrArg (fun z : Fin n => z.val) h)⟩
#print axioms batch183

theorem simultaneous183 (t n : ℕ) :
    Fintype.card (Fin (min n (budget182 income spend t))) ≤ budget182 income spend t ∧
    (n ≤ budget182 income spend t → Fintype.card (Fin (min n (budget182 income spend t))) = n) := by
  rw [Fintype.card_fin]
  exact ⟨min_le_right _ _,fun h => min_eq_left h⟩
#print axioms simultaneous183

end Resources
end
end KUOS.Architecture.DependentOriginationEtaV183
