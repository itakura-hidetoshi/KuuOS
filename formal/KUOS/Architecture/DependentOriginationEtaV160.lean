import KUOS.Architecture.DependentOriginationEtaV159
import KUOS.Architecture.QiC60PhaseRecoveryV7_139

/-! Tower cones, compatible obstructions, relay lifetime and interval transports.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV160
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
section Incidence



open KUOS.Architecture.QiC60SharedEdgeV7136
open KUOS.Architecture.QiC60SharedEdgeV7135
open KUOS.Architecture.QiC60SharedEdgeV7134
open KUOS.Architecture.QiC60SharedEdgeV7133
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


open KUOS.Architecture.QiC60SharedEdgeV7138



section Towers
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  (A : Type) [Category.{0} A]

structure Cone160 (H : ∀ n, B (n+1) ⥤ B n) (A : Type) [Category.{0} A] where
  arm : ∀ n, A ⥤ B n
  glue : ∀ n, arm n ≅ arm (n+1) ⋙ H n
#print axioms Cone160

abbrev Mods160 (P Q : Cone160 H A) :=
  { a : ∀ n, P.arm n ⟶ Q.arm n // ∀ n x, (a n).app x ≫ (Q.glue n).hom.app x =
    (P.glue n).hom.app x ≫ (H n).map ((a (n+1)).app x) }
#print axioms Mods160

instance coneCat160 : Category.{0} (Cone160 H A) where
  Hom := Mods160 H A
  id P := ⟨fun n => 𝟙 (P.arm n),by intro n x; simp⟩
  comp a b := ⟨fun n => a.val n ≫ b.val n,by
    intro n x
    rw [NatTrans.comp_app,NatTrans.comp_app,Category.assoc,b.property,← Category.assoc,
      a.property,Category.assoc,Functor.map_comp]⟩
  id_comp a := by apply Subtype.ext; funext n; exact Category.id_comp (a.val n)
  comp_id a := by apply Subtype.ext; funext n; exact Category.comp_id (a.val n)
  assoc a b c := by apply Subtype.ext; funext n; exact Category.assoc (a.val n) (b.val n) (c.val n)
#print axioms coneCat160

def projectCone160 (F : A ⥤ Tower159 H) : Cone160 H A where
  arm n := F ⋙ project159 H n
  glue n := NatIso.ofComponents (fun x => (F.obj x).glue n) (by
    intro x y f
    exact (F.map f).property n)
#print axioms projectCone160

def projectAll160 : (A ⥤ Tower159 H) ⥤ Cone160 H A where
  obj := projectCone160 H A
  map a := ⟨fun n => Functor.whiskerRight a (project159 H n),fun n x => (a.app x).property n⟩
  map_id _ := by apply Subtype.ext; funext n; apply NatTrans.ext; funext x; rfl
  map_comp _ _ := by apply Subtype.ext; funext n; apply NatTrans.ext; funext x; rfl
#print axioms projectAll160

def assemble160 : Cone160 H A ⥤ (A ⥤ Tower159 H) where
  obj P := lift159 H P.arm P.glue
  map a := {
    app := fun x => ⟨fun n => (a.val n).app x,fun n => a.property n x⟩
    naturality := by
      intro x y f
      apply Subtype.ext
      funext n
      exact (a.val n).naturality f }
  map_id _ := by apply NatTrans.ext; funext x; apply Subtype.ext; funext n; rfl
  map_comp _ _ := by apply NatTrans.ext; funext x; apply Subtype.ext; funext n; rfl
#print axioms assemble160

def universal160 : (A ⥤ Tower159 H) ≌ Cone160 H A where
  functor := projectAll160 H A
  inverse := assemble160 H A
  unitIso := NatIso.ofComponents (fun F => Iso.refl F) (by
    intro F G a
    exact (Category.comp_id a).trans (Category.id_comp a).symm)
  counitIso := NatIso.ofComponents (fun P => Iso.refl P) (by
    intro P Q a
    exact (Category.comp_id a).trans (Category.id_comp a).symm)
  functor_unitIso_comp F := by
    change (projectAll160 H A).map (𝟙 F) ≫ 𝟙 _ = _
    exact (Category.comp_id _).trans ((projectAll160 H A).map_id F)
#print axioms universal160

theorem towerCriterion160 {X : Tower159 H} (p q : X ⟶ X) :
    retainsFork p q ↔ ¬ ∃ (Y : Tower159 H) (a b : Arrows159 H X Y),
        ∀ n, p.val n ≫ a.val n = q.val n ≫ b.val n := by
  constructor
  · rintro h ⟨Y,a,b,e⟩
    exact h.1 ⟨Y,a,b,Subtype.ext (funext e)⟩
  · intro h
    apply forkEvidence
    apply (apartIff p q).mpr
    rintro ⟨Y,a,b,e⟩
    exact h ⟨Y,a,b,fun n => congrArg (fun u : X ⟶ Y => u.val n) e⟩
#print axioms towerCriterion160

theorem stage160 {X : Tower159 H} (p q : X ⟶ X) (n : ℕ)
    (w : ¬ SelectedV7133Fill (p.val n) (q.val n)) : retainsFork p q := by
  apply (towerCriterion160 H p q).mpr
  rintro ⟨Y,a,b,e⟩
  exact w ⟨Y.obj n,a.val n,b.val n,e n⟩
#print axioms stage160
end Towers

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








theorem five160 {r s : Rte} (f : Tri r s) :
    ∃ (X : Space₅ f f) (i : SelectedV7133Fork (fun z : X ⟶ X => selectedV763Genuine f f z)),
      retainsFork i.val.1 i.val.2 ∧
      ∀ (B : ℕ → Type) [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
        (O : ∀ n, Space₅ f f ⥤ B n) (e : ∀ n, O n ≅ O (n+1) ⋙ H n),
        (retainsFork ((lift159 H O e).map i.val.1) ((lift159 H O e).map i.val.2) ↔
          ¬ ∃ (Y : Tower159 H) (a b : Arrows159 H ((lift159 H O e).obj X) Y),
            ∀ n, (O n).map i.val.1 ≫ a.val n = (O n).map i.val.2 ≫ b.val n) := by
  obtain ⟨X,i,h,_,_⟩ := genuineJoint f
  exact ⟨X,i,h,fun _ _ H O e => towerCriterion160 H ((lift159 H O e).map i.val.1)
    ((lift159 H O e).map i.val.2)⟩
#print axioms five160
end Native

section Detection
variable {C : Type} [Category.{0} C] {X : C} (p q : X ⟶ X)

abbrev Tests160 (X : C) := Σ Y : C, (X ⟶ Y) × (X ⟶ Y)
#print axioms Tests160

variable [Fintype C] [∀ Y : C, Fintype (X ⟶ Y)] [∀ Y : C, DecidableEq (X ⟶ Y)]

def scan160 := Finset.univ.filter (fun a : Tests160 X => p ≫ a.2.1 = q ≫ a.2.2)
#print axioms scan160

theorem detection160 : (scan160 p q).Nonempty ↔ ¬ retainsFork p q := by
  constructor
  · rintro ⟨⟨Y,a,b⟩,h⟩ w
    exact w.1 ⟨Y,a,b,(Finset.mem_filter.mp h).2⟩
  · intro h
    by_contra bad
    apply h
    apply forkEvidence
    apply (apartIff p q).mpr
    rintro ⟨Y,a,b,e⟩
    exact bad ⟨⟨Y,a,b⟩,Finset.mem_filter.mpr ⟨Finset.mem_univ _,e⟩⟩
#print axioms detection160
end Detection

section Repair
variable {A C I : Type} [Category.{0} A] [Category.{0} C] [Fintype C]
  [∀ X Y : C, Fintype (X ⟶ Y)] [∀ X Y : C, DecidableEq (X ⟶ Y)]
  {X : A} (p q : X ⟶ X) (O : I → A ⥤ C) (pool : Finset I)

def safe160 := pool.filter (fun k => (scan160 ((O k).map p) ((O k).map q)).card = 0)
#print axioms safe160

theorem repair160 (cost : I → ℕ) :
    (∃ k ∈ pool, retainsFork ((O k).map p) ((O k).map q)) ↔
    ∃ k ∈ safe160 p q O pool, retainsFork ((O k).map p) ((O k).map q) ∧
      ∀ j ∈ safe160 p q O pool, cost k ≤ cost j := by
  constructor
  · rintro ⟨i,hi,h⟩
    have good : i ∈ safe160 p q O pool := by
      refine Finset.mem_filter.mpr ⟨hi,?_⟩
      by_contra e
      exact (detection160 _ _).mp (Finset.card_pos.mp (Nat.pos_of_ne_zero e)) h
    obtain ⟨k,hk,c⟩ := Finset.exists_min_image _ cost ⟨i,good⟩
    refine ⟨k,hk,?_,c⟩
    by_contra bad
    have pos := Finset.card_pos.mpr ((detection160 _ _).mpr bad)
    exact (Nat.ne_of_gt pos) (Finset.mem_filter.mp hk).2
  · rintro ⟨k,hk,h,_⟩
    exact ⟨k,(Finset.mem_filter.mp hk).1,h⟩
#print axioms repair160
end Repair

section Relays
variable {I : Type} [DecidableEq I] (live : ℕ → I → Finset ℕ) (N : ℕ)
    (old next : ℕ → I) (relay : ℕ → ℕ → I) (send ack : ℕ → ℕ)
    (birth death : I → ℕ)

def online160 (t : ℕ) (i : I) := birth i ≤ t ∧ t < death i
#print axioms online160

def allocated160 (t : ℕ) := active159 N old (relay t) next send ack t
#print axioms allocated160

theorem lifecycle160 (t : ℕ) (w : I → ℕ) (cap : ℕ)
    (left : ∀ n < N, t < send n → online160 birth death t (old n) ∧ n ∈ live t (old n))
    (during : ∀ n < N, send n ≤ t → t < ack n →
      online160 birth death t (relay t n) ∧ n ∈ live t (relay t n))
    (right : ∀ n < N, ack n ≤ t → online160 birth death t (next n) ∧ n ∈ live t (next n))
    (fit : (∑ n ∈ Finset.range N, w (owner159 old (relay t) next send ack t n)) ≤ cap) :
    let U := allocated160 N old next relay send ack t
    (∀ k ∈ U, online160 birth death t k) ∧ gaps (live t) U N = ∅ ∧ (∑ k ∈ U, w k) ≤ cap := by
  have good (n : ℕ) (hn : n < N) :
      let k := owner159 old (relay t) next send ack t n
      online160 birth death t k ∧ n ∈ live t k := by
    dsimp only [owner159]
    split
    · exact left n hn (by assumption)
    · split
      · exact during n hn (by omega) (by assumption)
      · exact right n hn (by omega)
  refine ⟨?_,(covers _ _ _).mpr ?_,(imageBudget158 _ _ w).trans fit⟩
  · intro k hk
    obtain ⟨n,hn,rfl⟩ := Finset.mem_image.mp hk
    exact (good n (Finset.mem_range.mp hn)).1
  · intro n h
    exact ⟨_,Finset.mem_image.mpr ⟨n,Finset.mem_range.mpr h,rfl⟩,(good n h).2⟩
#print axioms lifecycle160

theorem retired160 (t : ℕ) (ordered : ∀ n < N, send n ≤ ack n)
    (done : ∀ n < N, ack n ≤ t) :
    allocated160 N old next relay send ack t = (Finset.range N).image next :=
  delivered159 N old (relay t) next send ack ordered t done
#print axioms retired160
end Relays
end Incidence

section Cells
universe a₀ a₁ a₂ b₀ b₁ b₂ c₀ c₁ c₂ d₀ d₁ d₂
variable {W : Type a₀} [Bicategory.{a₂,a₁} W]
  {X : Type b₀} [Bicategory.{b₂,b₁} X]
  {Y : Type c₀} [Bicategory.{c₂,c₁} Y]
  {Z : Type d₀} [Bicategory.{d₂,d₁} Z]
  {P F : Pseudofunctor Y Z} {Q G : Pseudofunctor X Y}
  {R H : Pseudofunctor W X}
  {U : Pseudofunctor X Z} {V : Pseudofunctor W Y}
  {D D' : Pseudofunctor W Z}

def plain160 (a : P ⟶ F) (b : Q ⟶ G) (d : G.comp F ⟶ U) : Q.comp P ⟶ U :=
  StrongTransPrecomposition.strongTrans Q a ≫ StrongTransPostcomposition.strongTrans F b ≫ d
#print axioms plain160

theorem plainEq160 (a : P ⟶ F) (b : Q ⟶ G) (d : G.comp F ⟶ U) :
    plain160 a b d = combine159 a b d := rfl
#print axioms plainEq160
end Cells

section Bridge
variable {K L M : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
set_option backward.isDefEq.respectTransparency true
set_option maxHeartbeats 260000

theorem family160 :
    (fun (f : Change J T E) (g : Change T S E)
      (P : Pseudofunctor (Extensions T E) (Extensions J E))
      (Q : Pseudofunctor (Extensions S E) (Extensions T E))
      (a : P ⟶ trSite hc f) (b : Q ⟶ trSite hc g) =>
      KUOS.Architecture.DependentOriginationEtaV145.contract hc f g a b) =
    fun (f : Change J T E) (g : Change T S E)
      (P : Pseudofunctor (Extensions T E) (Extensions J E))
      (Q : Pseudofunctor (Extensions S E) (Extensions T E))
      (a : P ⟶ trSite hc f) (b : Q ⟶ trSite hc g) =>
      plain160 (U := trSite hc (joinSites f g)) a b
        (transferComp J T S E hc f.val f.property g.val g.property).hom := rfl
#print axioms family160
end Bridge

section Routes
universe x₀ x₁ x₂
variable {C : Type x₀} [Category.{x₁} C] {I : Type x₂} {P : I → C}
  (step : ∀ i j, (P i ≅ P j) → Prop)

inductive Route160 (step : ∀ i j, (P i ≅ P j) → Prop) : ∀ i j, (P i ≅ P j) → Prop
  | atom {i j} {p : P i ≅ P j} : step i j p → Route160 step i j p
  | idle (i) : Route160 step i i (Iso.refl (P i))
  | back {i j} {p : P i ≅ P j} : Route160 step i j p → Route160 step j i p.symm
  | cat {i j k} {p : P i ≅ P j} {q : P j ≅ P k} :
      Route160 step i j p → Route160 step j k q → Route160 step i k (p ≪≫ q)
#print axioms Route160

theorem loops160 :
    (∀ i j (p q : P i ≅ P j), Route160 step i j p → Route160 step i j q → p = q) ↔
    (∀ i (z : P i ≅ P i), Route160 step i i z → z = Iso.refl _) := by
  constructor
  · exact fun h i z hz => h i i z _ hz (.idle i)
  · intro h i j p q hp hq
    have e := congrArg Iso.hom (h i _ (.cat hp (.back hq)))
    apply Iso.ext
    apply (cancel_mono q.inv).mp
    rw [Iso.hom_inv_id]
    exact e
#print axioms loops160

theorem potential160 {N : C} (a : ∀ i, P i ≅ N)
    (test : ∀ i j (p : P i ≅ P j), step i j p → p.hom ≫ (a j).hom = (a i).hom)
    {i j} {p : P i ≅ P j} (r : Route160 step i j p) :
    p = a i ≪≫ (a j).symm := by
  induction r with
  | atom h => exact (routeEdge157 _ _ _ (test _ _ _ h)).symm
  | idle => apply Iso.ext; simp
  | back _ ih => rw [ih]; rfl
  | cat _ _ ih ik => rw [ih,ik]; apply Iso.ext; simp
#print axioms potential160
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

theorem compareRotations160 (r : Br i j) (h : i ≤ j)
    (step : ∀ x y : Br i j, (path159 hc f x h ≅ path159 hc f y h) → Prop)
    (agree : ∀ x y p, step x y p → restrictIso (p ≪≫ compare159 hc f y r h) =
      restrictIso (compare159 hc f x r h)) (x y : Br i j)
    (p q : path159 hc f x h ≅ path159 hc f y h)
    (a : Route160 step x y p) (b : Route160 step x y q) : p = q := by
  have law (u v : Br i j) (z : path159 hc f u h ≅ path159 hc f v h) (t : step u v z) :
      z.hom ≫ (compare159 hc f v r h).hom = (compare159 hc f u r h).hom :=
    congrArg Iso.hom ((observedEquiv _ _).injective (agree u v z t))
  exact (potential160 step (fun u => compare159 hc f u r h) law a).trans
    (potential160 step (fun u => compare159 hc f u r h) law b).symm
#print axioms compareRotations160

def pack160 (x : Br i j) : Bundle159 hc (J i) (J j) :=
  ⟨fold158 (site158 f) x,fold158 (source158 hc f) x,raw158 hc f x⟩
#print axioms pack160

def via160 (a : Bundle159 hc (J i) (J j)) (b : Bundle159 hc (J j) (J k)) :
    Bundle159 hc (J i) (J k) :=
  ⟨joinSites a.change b.change,b.src.comp a.src,
    KUOS.Architecture.DependentOriginationEtaV145.contract hc a.change b.change a.leg b.leg⟩
#print axioms via160

theorem packFork160 (x : Br i j) (y : Br j k) :
    pack160 hc f (.fork x y) = via160 hc (pack160 hc f x) (pack160 hc f y) := rfl
#print axioms packFork160

theorem viaEq160 (a : Bundle159 hc (J i) (J j)) (b : Bundle159 hc (J j) (J k)) :
    via160 hc a b = fuse159 hc a b := by
  let x := a.change
  let y := b.change
  let W := fun d : (trSite hc y).comp (trSite hc x) ⟶ trSite hc (joinSites x y) =>
    Bundle159.mk (hc := hc) (joinSites x y) (b.src.comp a.src) (plain160 a.leg b.leg d)
  have h := congrArg W (congrFun (congrFun (directFamily (J := J i) (T := J j) (S := J k) hc) x) y)
  have t := congrArg (fun z => Bundle159.mk (hc := hc) (joinSites x y) (b.src.comp a.src) z)
    (plainEq160 a.leg b.leg (δ₁ hc x y))
  have u := congrFun (congrFun (family160 (J := J i) (T := J j) (S := J k) hc) x) y
  have v := congrFun (congrFun (congrFun (congrFun u a.src) b.src) a.leg) b.leg
  have e := congrArg (fun z => Bundle159.mk (hc := hc) (joinSites x y) (b.src.comp a.src) z) v
  exact e.trans (h.symm.trans t)
#print axioms viaEq160

theorem fork160 (x : Br i j) (y : Br j k) :
    pack160 hc f (.fork x y) = fuse159 hc (pack160 hc f x) (pack160 hc f y) :=
  (packFork160 hc f x y).trans (viaEq160 hc _ _)
#print axioms fork160

theorem same160 (x : Br i j) : pack160 hc f x = gather159 hc f x := by
  induction x with
  | tip => rfl
  | fork x y hx hy => rw [fork160,gatherFork159,hx,hy]
#print axioms same160

theorem actual160 (x : Br i j) (h : i ≤ j) : path158 hc f x h = path159 hc f x h := by
  have raw : HEq (raw158 hc f x) (gather159 hc f x).leg :=
    by rw [← same160 hc f x]; rfl
  have left : HEq (raw158 hc f x) (path158 hc f x h) := by
    delta path158
    exact HEq.trans (mpr159 _ _) (mpr159 _ _)
  have right : HEq (gather159 hc f x).leg (path159 hc f x h) := by
    delta path159 movePath
    exact castBack _ _
  exact eq_of_heq (left.symm.trans (raw.trans right))
#print axioms actual160

theorem original160 (r : Br i j) (h : i ≤ j) :
    ∃ a : ∀ x : Br i j, Frame (path158 hc f x h) (path158 hc f r h),
      ∀ x y, ∃! p : path158 hc f x h ≅ path158 hc f y h, Framed a x y p := by
  apply (common158 hc f r h).mp
  intro y
  rw [actual160,actual160]
  exact (observed159 hc f y r h).1
#print axioms original160
end Sites
end
end KUOS.Architecture.DependentOriginationEtaV160
