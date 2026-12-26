import KUOS.Architecture.DependentOriginationEtaV156
import KUOS.Architecture.QiC60PhaseRecoveryV7_139

/-! Finite products of site comparison diagrams, budgeted observation and repeated recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV157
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
set_option maxHeartbeats 360000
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
section Pasting
universe x₁ x₂ x₃ y₁ y₂ y₃ z₁ z₂ z₃
variable {X : Type x₁} [Bicategory.{x₃,x₂} X] {Y : Type y₁} [Bicategory.{y₃,y₂} Y]
  {Z : Type z₁} [Bicategory.{z₃,z₂} Z]
  {U V : Pseudofunctor X Y} {F G : Pseudofunctor Y Z}
  {p q : U ⟶ V} {l' r' : F ⟶ G}

def leftLiftIso (A : Pseudofunctor X Y) (z : l' ≅ r') : preLeg A l' ≅ preLeg A r' where
  hom := beforeCell A z.hom
  inv := beforeCell A z.inv
  hom_inv_id := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact congrArg (fun m : l' ⟶ l' => m.as.app (A.obj x)) z.hom_inv_id
  inv_hom_id := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact congrArg (fun m : r' ⟶ r' => m.as.app (A.obj x)) z.inv_hom_id
#print axioms leftLiftIso

def rightLiftIso (H : Pseudofunctor Y Z) (z : p ≅ q) : postLeg p H ≅ postLeg q H where
  hom := afterCell H z.hom
  inv := afterCell H z.inv
  hom_inv_id := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact (H.map₂_comp (z.hom.as.app x) (z.inv.as.app x)).symm.trans
      ((congrArg (fun m : p ⟶ p => H.map₂ (m.as.app x)) z.hom_inv_id).trans (H.map₂_id _))
  inv_hom_id := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact (H.map₂_comp (z.inv.as.app x) (z.hom.as.app x)).symm.trans
      ((congrArg (fun m : q ⟶ q => H.map₂ (m.as.app x)) z.inv_hom_id).trans (H.map₂_id _))
#print axioms rightLiftIso

def joinIso157 {W : Pseudofunctor X Z} (d : V.comp G ⟶ W)
    (s : l' ≅ r') (t' : p ≅ q) :
    (preLeg U l' ≫ postLeg p G ≫ d) ≅ (preLeg U r' ≫ postLeg q G ≫ d) :=
  Bicategory.whiskerRightIso (leftLiftIso U s) (postLeg p G ≫ d) ≪≫
    Bicategory.whiskerLeftIso (preLeg U r')
      (Bicategory.whiskerRightIso (rightLiftIso G t') d)
#print axioms joinIso157

structure Family157 (D : Type) (A B : Pseudofunctor X Y) where
  pathAt : D → (A ⟶ B)
  root : A ⟶ B
  reduce : ∀ x, pathAt x ≅ root
#print axioms Family157

def product157 {D D' : Type} {W : Pseudofunctor X Z} (d : V.comp G ⟶ W)
    (a : Family157 D F G) (b : Family157 D' U V) :
    Family157 (D × D') (U.comp F) W where
  pathAt x := preLeg U (a.pathAt x.1) ≫ postLeg (b.pathAt x.2) G ≫ d
  root := preLeg U a.root ≫ postLeg b.root G ≫ d
  reduce x := joinIso157 d (a.reduce x.1) (b.reduce x.2)
#print axioms product157
end Pasting

section Sites
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f f' f'' : Change J T E) (g g' : Change T S E)

variable (h : Change S R E) (i : Change R V E)
  {P : Pseudofunctor (Extensions T E) (Extensions J E)}
  {Q : Pseudofunctor (Extensions S E) (Extensions T E)}

abbrev Diagram157 (D : Type) (P : Pseudofunctor (Extensions T E) (Extensions J E))
    (c : Change J T E) (hc : SmallCocomplete.{u} E) := Family157 D P (trSite hc c)
#print axioms Diagram157

def singleton157 (p : P ⟶ trSite hc f) : Diagram157 Unit P f hc :=
  ⟨fun _ => p,p,fun _ => Iso.refl _⟩
#print axioms singleton157

def empty157 : Diagram157 Unit (Pseudofunctor.id (Extensions J E)) (stay J E) hc :=
  singleton157 hc (stay J E) (unitLeaf hc J)
#print axioms empty157

def atom157 : Diagram157 Unit (trSite hc f) f hc :=
  singleton157 hc f (leaf hc f)
#print axioms atom157

variable {D D' : Type}

def splice157 (a : Diagram157 D P f hc) (b : Diagram157 D' Q g hc) :
    Diagram157 (D × D') (Q.comp P) (joinSites f g) hc :=
  product157 (U := Q) (V := trSite hc g) (F := P) (G := trSite hc f)
    (W := trSite hc (joinSites f g))
    (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g) a b
#print axioms splice157

def package157 (p : P ⟶ trSite hc f) (v : D → Σ q : P ⟶ trSite hc f, q ≅ p) :
    Diagram157 D P f hc := ⟨fun x => (v x).1,p,fun x => (v x).2⟩
#print axioms package157

def triangle157 : Diagram157 (Fin 3) ((trSite hc g).comp (trSite hc f)) (joinSites f g) hc :=
  package157 hc (joinSites f g) (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g) fun
    | 0 => ⟨_,Iso.refl _⟩
    | 1 => ⟨_,actualL hc f g⟩
    | 2 => ⟨_,actualR hc f g⟩
#print axioms triangle157

def pentagon157 : Diagram157 (Fin 5)
    ((trSite hc i).comp ((trSite hc h).comp ((trSite hc g).comp (trSite hc f))))
    (joinSites f (joinSites g (joinSites h i))) hc :=
  package157 hc (joinSites f (joinSites g (joinSites h i))) (path0 hc f g h i) fun
    | 0 => ⟨_,Iso.refl _⟩
    | 1 => ⟨_,transported10 hc f g h i⟩
    | 2 => ⟨_,transported21 hc f g h i ≪≫ transported10 hc f g h i⟩
    | 3 => ⟨_,transported34 hc f g h i ≪≫ transported40 hc f g h i⟩
    | 4 => ⟨_,transported40 hc f g h i⟩
#print axioms pentagon157

def frames157 (a : Diagram157 D P f hc) (x : D) : Frame (a.pathAt x) a.root :=
  (frameEquiv (a.pathAt x) a.root).symm (a.reduce x)
#print axioms frames157

theorem edge157 (a : Diagram157 D P f hc) (x y : D) :
    edge (frames157 hc f a x) (frames157 hc f a y) = a.reduce x ≪≫ (a.reduce y).symm := by
  have e (k : D) : normalizePath (a.pathAt k) a.root (frames157 hc f a k) = a.reduce k :=
    (frameEquiv (a.pathAt k) a.root).apply_symm_apply (a.reduce k)
  unfold edge
  rw [e,e]
#print axioms edge157

theorem routeEdge157 {A : Type v} [Category.{t} A] {x y z : A}
    (a : x ≅ z) (b : y ≅ z) (c : x ≅ y) (e : c.hom ≫ b.hom = a.hom) :
    a ≪≫ b.symm = c := by
  apply Iso.ext
  change a.hom ≫ b.inv = c.hom
  rw [← e,Category.assoc,Iso.hom_inv_id,Category.comp_id]
#print axioms routeEdge157

theorem fifthEdge157 :
    (transported34 hc f g h i ≪≫ transported40 hc f g h i) ≪≫
      (transported21 hc f g h i ≪≫ transported10 hc f g h i).symm = transported32 hc f g h i :=
  routeEdge157 (transported34 hc f g h i ≪≫ transported40 hc f g h i)
    (transported21 hc f g h i ≪≫ transported10 hc f g h i) (transported32 hc f g h i) (actualPentagon hc f g h i)
#print axioms fifthEdge157

theorem universal157 (a : Diagram157 D P f hc) (x y : D) :
    (∃! z : a.pathAt x ≅ a.pathAt y, Framed (frames157 hc f a) x y z) ∧
    (∀ z : Observed (a.pathAt x) (a.pathAt y), ∃! j : a.pathAt x ≅ a.pathAt y, restrictIso j = z) :=
  ⟨framedUnique (frames157 hc f a) x y, fun z => uniqueObserved z⟩
#print axioms universal157
end Sites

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

section Plans
open scoped Classical
variable {I : Type} (live : I → Finset ℕ) (S : Finset I) (N : ℕ)
  (budget : I → ℕ) (cap : ℕ) (cost : Finset I → ℕ)

def affordable157 := (minima live S N).filter (fun U => ∑ k ∈ U, budget k ≤ cap)
#print axioms affordable157

def best157 := (affordable157 live S N budget cap).filter
  (fun U => ∀ V ∈ affordable157 live S N budget cap, cost U ≤ cost V)
#print axioms best157

theorem choose157 (ok : (affordable157 live S N budget cap).Nonempty) :
    (best157 live S N budget cap cost).Nonempty := by
  obtain ⟨U,u,h⟩ := Finset.exists_min_image _ cost ok
  exact ⟨U,Finset.mem_filter.mpr ⟨u,h⟩⟩
#print axioms choose157

variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

theorem budgetRestore157 {U : Finset I} (u : U ∈ best157 live S N budget cap cost) :
    (∑ k ∈ U, budget k) ≤ cap ∧
    (∀ V ∈ affordable157 live S N budget cap, cost U ≤ cost V) ∧
    ∀ x y : List Bool, x.length ≤ N → y.length ≤ N →
      snapshot live U i x = snapshot live U i y → x = y := by
  obtain ⟨h,e⟩ := Finset.mem_filter.mp u
  obtain ⟨m,b⟩ := Finset.mem_filter.mp h
  exact ⟨b,e,fun _ _ hx hy => localRestore live S N i m hx hy⟩
#print axioms budgetRestore157

def select157 (ok : (affordable157 live S N budget cap).Nonempty) (U : Finset I) : Finset I := by
  classical
  exact if U ∈ best157 live S N budget cap cost then U else
    Classical.choose (choose157 live S N budget cap cost ok)
#print axioms select157

theorem selected157 (ok : (affordable157 live S N budget cap).Nonempty) (U : Finset I) :
    select157 live S N budget cap cost ok U ∈ best157 live S N budget cap cost := by
  classical
  unfold select157
  split
  · assumption
  · exact Classical.choose_spec (choose157 live S N budget cap cost ok)
#print axioms selected157

theorem stable157 (ok : (affordable157 live S N budget cap).Nonempty) (U : Finset I) :
    let step := select157 live S N budget cap cost ok
    step (step U) = step U := by
  classical
  dsimp only
  generalize h : select157 live S N budget cap cost ok U = W
  have hw := selected157 live S N budget cap cost ok U
  rw [h] at hw
  unfold select157
  exact if_pos hw
#print axioms stable157

theorem trajectory157 (ok : (affordable157 live S N budget cap).Nonempty)
    (run : ℕ → Finset I) (start : ℕ)
    (step : ∀ n ≥ start, run (n+1) = select157 live S N budget cap cost ok (run n)) :
    ∀ t, run (start+1+t) = run (start+1) ∧ run (start+1+t) ∈ best157 live S N budget cap cost := by
  intro t
  have init := step start le_rfl
  have h : run (start+1+t) = run (start+1) := by
    induction t with
    | zero => rfl
    | succ t ih =>
      rw [← Nat.add_assoc,step _ (by omega),ih,init]
      exact stable157 live S N budget cap cost ok _
  refine ⟨h,?_⟩
  rw [h,init]
  exact selected157 live S N budget cap cost ok _
#print axioms trajectory157

theorem handover157 (U V : Finset I) (u : U ∈ minima live S N)
    (b : (∑ k ∈ U ∪ V, budget k) ≤ cap) :
    ∀ W : Finset I, U ⊆ W → W ⊆ U ∪ V →
      (∑ k ∈ W, budget k) ≤ cap ∧ gaps live W N = ∅ := by
  intro W lo hi
  refine ⟨(Finset.sum_le_sum_of_subset hi).trans b,(covers live W N).mpr ?_⟩
  intro n hn
  obtain ⟨k,hk,h⟩ := (covers live U N).mp
    (Finset.mem_filter.mp (Finset.mem_filter.mp u).1).2 n hn
  exact ⟨k,lo hk,h⟩
#print axioms handover157
end Plans

section Dynamic
open KUOS.Architecture.DependentOriginationEtaV155
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
    (i : SelectedV7133Fork G) {I : Type} (live : ℕ → I → Set ℕ) (keep : ℕ → I → Prop)

variable {A B : Type} [Category.{0} A] [Category.{0} B] (F : A ⥤ B)
    (o : B → A) (e : ∀ Y, Y ≅ o (F.obj Y))
    (code : ∀ {Y Z : B}, (o Y ⟶ o Z) → List Bool)
    (data : ∀ {Y Z : B}, (Y ⟶ Z) → List Bool)

open KUOS.Architecture.QiC60SharedEdgeV7139
local notation "Read₀" => SelectedV7139Read i live keep

theorem recoverOld157
    (cover : ∀ n, ∃ t j, keep t j ∧ n ∈ live t j)
    (faith : ∀ Y Z : B, Function.Injective (@code Y Z))
    (realize : ∀ {Y Z : B} (f : Y ⟶ Z), ∃ g : o Y ⟶ o Z,
      Read₀ (@code Y Z g) = Read₀ (data f))
    (unit : ∀ Y : B, Read₀ (@code Y Y (𝟙 (o Y))) = Read₀ (data (𝟙 Y)))
    (comp : ∀ {Y Z W : B} (f : Y ⟶ Z) (g : Z ⟶ W) (a : o Y ⟶ o Z) (b : o Z ⟶ o W),
      Read₀ (@code Y Z a) = Read₀ (data f) → Read₀ (@code Z W b) = Read₀ (data g) →
      Read₀ (@code Y W (a ≫ b)) = Read₀ (data (f ≫ g)))
    (compare : ∀ {Y Z : A} (f : Y ⟶ Z),
      Read₀ (@code (F.obj Y) (F.obj Z) ((e Y).inv ≫ f ≫ (e Z).hom)) = Read₀ (data (F.map f))) :
    SelectedV7135Local F ∧
    ∃ L : B ⥤ A, Nonempty (𝟭 A ≅ F ⋙ L) ∧
      (∀ Y, L.obj Y = o Y) ∧
      (∀ (Z : Type) [Category.{0} Z] (O : A ⥤ Z), Nonempty (O ≅ F ⋙ (L ⋙ O))) ∧
      (∀ (D Y : Type) [Category.{0} D] [Category.{0} Y] (j : D ⥤ Y) (Q : D ⥤ A),
        ¬ fills j (Q ⋙ F) ↔ ¬ fills j Q) := by
  obtain ⟨L,⟨z⟩,h,loc⟩ := selectedV7139Functor i live keep F o e (@code) (@data)
    cover faith realize unit comp compare
  refine ⟨loc,L,⟨z⟩,h,?_,?_⟩
  · intro Z inst O
    exact ⟨(Functor.leftUnitor O).symm ≪≫ Functor.isoWhiskerRight z O ≪≫ Functor.associator F L O⟩
  · intro D Y c d j Q
    exact not_congr (reflectFill j Q F L z.symm)
#print axioms recoverOld157
end Dynamic

section Streams
variable {A : Type} [Category.{0} A]
  (I : ℕ → Type) [∀ n, Category.{0} (I n)] {Z : Type} [Category.{0} Z]
  (O : ∀ n, A ⥤ (I n ⥤ Z))
  (H : ∀ n, (I (n+1) ⥤ Z) ⥤ (I n ⥤ Z))
  (e : ∀ n, O n ≅ O (n+1) ⋙ H n)

include e in
theorem stream157 (old : SelectedV7135Local (O 0)) (n : ℕ) : SelectedV7135Local (O n) := by
  induction n with
  | zero => exact old
  | succ n ih => exact newDescent (O n) (O (n+1)) (H n) (e n) ih
#print axioms stream157

include e in
theorem obstruction157 (old : SelectedV7135Local (O 0))
    {D Y : Type} [Category.{0} D] [Category.{0} Y] (j : D ⥤ Y) (Q : D ⥤ A) (n : ℕ) :
    ¬ fills j (Q ⋙ O n) ↔ ¬ fills j Q := by
  obtain ⟨L,⟨z⟩⟩ := (selectedV7135Retract (O n)).mp (stream157 I O H e old n)
  exact not_congr (reflectFill j Q (O n) L z.symm)
#print axioms obstruction157
end Streams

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





theorem repeatedFive157 {r s : Rte} (f : Tri r s) :
    ∃ (X : Space₅ f f) (i : SelectedV7133Fork (fun z : X ⟶ X => selectedV763Genuine f f z)),
      retainsFork i.val.1 i.val.2 ∧
      (∀ (I : ℕ → Type) [∀ n, Category.{0} (I n)] (Z : Type) [Category.{0} Z]
        (O : ∀ n, Space₅ f f ⥤ (I n ⥤ Z)) (H : ∀ n, (I (n+1) ⥤ Z) ⥤ (I n ⥤ Z)),
        (∀ n, O n ≅ O (n+1) ⋙ H n) → SelectedV7135Local (O 0) → ∀ n,
          (∃ j, ¬ IsIso (((O n).map i.val.1).app j)) ∧
          (∃ j, ¬ IsIso (((O n).map i.val.2).app j)) ∧
          (∃ j, ((O n).map i.val.1).app j ≫ ((O n).map i.val.2).app j ≠
            ((O n).map i.val.2).app j ≫ ((O n).map i.val.1).app j) ∧
          ¬ SelectedV7133Fill ((O n).map i.val.1) ((O n).map i.val.2)) ∧
      (∀ (I : Type) [Fintype I] (live : I → Set ℕ) (k : ℕ),
        (∀ S : Finset I, S.card ≤ k →
          ∃ dec, Function.LeftInverse dec (jointReads i (fun t : {j // j ∉ S} => live t.val))) ↔
        ∀ n, k < (SelectedV7138Support live n).card) := by
  obtain ⟨X,i,h,w,_⟩ := genuineJoint f
  refine ⟨X,i,h,?_,fun _ _ live k => selectedV7138Loss i live k⟩
  intro I inst Z cat O H e old n
  exact w _ _ (O n) (stream157 I O H e old n)
#print axioms repeatedFive157
end Native
end Incidence
end

end KUOS.Architecture.DependentOriginationEtaV157
