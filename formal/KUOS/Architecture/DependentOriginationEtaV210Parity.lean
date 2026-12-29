import KUOS.Architecture.DependentOriginationEtaV210Cross
import KUOS.Architecture.TwoTruthsReobservationV1
import Kuu.F112.PolygonBoundary

/-!
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Physical product fibers, local reobservation, and a site-level construction.
The D5 example concerns the observation map only. No global phase is chosen.
-/
namespace KUOS.Architecture.DependentOriginationEtaV210Parity
open KUOS.Architecture.DependentOriginationEtaV210Cross
open KUOS.Architecture.DependentOriginationEtaV209Binary
open KUOS.Architecture.C60PoleExchange
open Kuu.F112.Physical
set_option autoImplicit false
set_option warningAsError true
set_option maxHeartbeats 12000000
set_option maxRecDepth 16384

theorem connectedDarts (P : Dart → Prop)
    (step : ∀ e : Edge, P (edgeEndpoints e).1 ↔ P (edgeEndpoints e).2) :
    ∀ d a : Dart, P d ↔ P a := by
  let Q := fun v => P (incidentDart v .s0)
  have slots (v : Vertex) (s : Slot) : P (incidentDart v s) ↔ Q v := by
    have nxt (t : Slot) : P (incidentDart v t) ↔ P (incidentDart v (slotNext t)) :=
      step (.around ⟨v,t⟩)
    cases s
    · exact Iff.rfl
    · exact (nxt .s0).symm
    · exact ((nxt .s0).trans (nxt .s1)).symm
    · exact (nxt .s3).trans (nxt .s4)
    · exact nxt .s4
  have covers : ∀ d : Dart, ∃ s : Slot, incidentDart d.endpoint s = d := by decide
  have near (d : Dart) : P d ↔ Q d.endpoint := by
    obtain ⟨s,hs⟩ := covers d
    have h := slots d.endpoint s
    rw [hs] at h
    exact h
  have link (e : OrigEdge) : Q (endpoints e).1 ↔ Q (endpoints e).2 :=
    (near (.first e)).symm.trans ((step (.cross e)).trans (near (.second e)))
  have north (v : Vertex) : Q v ↔ Q .north := by
    cases v with
    | north => exact Iff.rfl
    | upper i => exact (link (.northSpoke i)).symm
    | lower i => exact (link (.crossAligned i)).symm.trans (link (.northSpoke i)).symm
    | south => exact (link (.southSpoke 0)).trans ((link (.crossAligned 0)).symm.trans (link (.northSpoke 0)).symm)
  intro d a
  exact ((near d).trans (north d.endpoint)).trans ((near a).trans (north a.endpoint)).symm
#print axioms connectedDarts

theorem oddFive (b : Dart → Bool) (v : Vertex) :
    ∃ s : Slot, b (incidentDart v s) = b (incidentDart v (slotNext s)) := by
  have h : ∀ a c d e f : Bool, a = c ∨ c = d ∨ d = e ∨ e = f ∨ f = a := by decide
  let u := fun s => b (incidentDart v s)
  rcases h (u .s0) (u .s1) (u .s2) (u .s3) (u .s4) with p|p|p|p|p
  · exact ⟨.s0,p⟩
  · exact ⟨.s1,p⟩
  · exact ⟨.s2,p⟩
  · exact ⟨.s3,p⟩
  · exact ⟨.s4,p⟩
#print axioms oddFive

def evenPaint (t : Triangle) (d : Dart) : Bool :=
  match polygonBoundaryDarts (.hexagon t) with
  | [a,_,c,_,e,_] => decide (d = a ∨ d = c ∨ d = e)
  | _ => false
#print axioms evenPaint

theorem evenSix (t : Triangle) :
    polygonBoundaryValid (.hexagon t) ∧
    (polygonCyclicDarts (.hexagon t)).all
      (fun p => evenPaint t p.1 != evenPaint t p.2) = true := by
  refine ⟨polygonBoundary_valid _,?_⟩
  have h : ∀ q : Triangle, (polygonCyclicDarts (.hexagon q)).all
      (fun p => evenPaint q p.1 != evenPaint q p.2) = true := by decide
  exact h t
#print axioms evenSix

section Groups
variable {G : Type*} [Group G]

theorem anchored {u v : Dart → G} (h : products u = products v)
    (a : Dart) (ha : u a = v a) : u = v := by
  have step (e : Edge) : u (edgeEndpoints e).1 = v (edgeEndpoints e).1 ↔
      u (edgeEndpoints e).2 = v (edgeEndpoints e).2 := by
    have eq := congrFun h e
    unfold products at eq
    constructor
    · intro k
      rw [k] at eq
      exact mul_left_cancel eq
    intro k
    rw [k] at eq
    exact mul_right_cancel eq
  funext d
  exact (connectedDarts (fun i => u i = v i) step d a).mpr ha
#print axioms anchored

theorem hexAmbiguity (z : G) (t : Triangle) :
    ∀ p ∈ polygonCyclicDarts (.hexagon t),
      dartWord z (evenPaint t) p.1 * dartWord z (evenPaint t) p.2 = z ∧
      dartWord z (fun d => !(evenPaint t d)) p.1 *
        dartWord z (fun d => !(evenPaint t d)) p.2 = z := by
  intro p hp
  have k : (evenPaint t p.1 != evenPaint t p.2) = true :=
    (List.all_eq_true.mp (evenSix t).2) p hp
  unfold dartWord
  cases h : evenPaint t p.1 <;> cases g : evenPaint t p.2 <;>
    simp [h,g,letter] at k ⊢
#print axioms hexAmbiguity

theorem productClass (z : G) (b c : Dart → Bool) :
    products (dartWord z b) = products (dartWord z c) ↔
      dartWord z b = dartWord z c ∨
      (z ^ 2 = 1 ∧ c = fun d => !(b d)) := by
  constructor
  · intro h
    by_cases eq : dartWord z b = dartWord z c
    · exact Or.inl eq
    have inv : c = fun d => !(b d) := by
      funext d
      have ne : b d ≠ c d := by
        intro e
        exact eq (anchored h d (congrArg (letter z) e))
      cases l : b d <;> cases r : c d <;> simp [l,r] at ne ⊢
    right
    refine ⟨?_,inv⟩
    obtain ⟨s,same⟩ := oddFive b .north
    have e := congrFun h (.around ⟨.north,s⟩)
    change letter z (b (incidentDart .north s)) * letter z (b (incidentDart .north (slotNext s))) =
      letter z (c (incidentDart .north s)) * letter z (c (incidentDart .north (slotNext s))) at e
    rw [inv] at e
    simp only [same] at e
    have flip (q : Bool) (t : letter z q * letter z q = letter z (!q) * letter z (!q)) :
        z ^ 2 = 1 := by
      cases q
      · exact (pow_two z).trans (t.symm.trans (one_mul (1 : G)))
      · exact (pow_two z).trans (t.trans (one_mul (1 : G)))
    exact flip _ e
  rintro (eq|⟨sq,rfl⟩)
  · exact congrArg products eq
  funext e
  have both (a q : Bool) :
      letter z a * letter z q = letter z (!a) * letter z (!q) := by
    cases a <;> cases q <;> simp [letter,← pow_two,sq]
  exact both (b (edgeEndpoints e).1) (b (edgeEndpoints e).2)
#print axioms productClass

theorem poleComplement (b : Dart → Bool) :
    (fun d => !(!(b (flipDart (flipDart d))))) = b := by
  funext d
  simp only [dartTwice,Bool.not_not]
#print axioms poleComplement

theorem yinLoss :
    products (dartWord Y (fun _ => true)) = products (dartWord Y (fun _ => false)) ∧
    dartWord Y (fun _ => true) ≠ dartWord Y (fun _ => false) :=
  allEdgeLoss Y dihedral.2.2.2.1 dihedral.2.2.1
#print axioms yinLoss

theorem rotationExact (b c : Dart → Bool)
    (h : products (dartWord S b) = products (dartWord S c)) : dartWord S b = dartWord S c := by
  rcases (productClass S b c).mp h with eq|⟨sq,_⟩
  · exact eq
  exact False.elim ((by decide : S ^ 2 ≠ 1) sq)
#print axioms rotationExact

theorem poleProducts (z : G) (b c : Dart → Bool)
    (h : products (dartWord z b) = products (dartWord z c)) :
    products (dartWord z (b ∘ flipDart)) = products (dartWord z (c ∘ flipDart)) := by
  apply (productClass _ _ _).mpr
  rcases (productClass _ _ _).mp h with eq|⟨sq,rfl⟩
  · left
    funext d
    exact congrFun eq (flipDart d)
  exact Or.inr ⟨sq,rfl⟩
#print axioms poleProducts

open KUOS.Architecture.TwoTruthsReobservationV1

def tagBit (b : Bool) : String := if b then "1" else "0"
#print axioms tagBit

/-- A previously retained test may be replaced by any fresh common anchor. -/
theorem reobserve (z : G) (b c : Dart → Bool) (a : Dart)
    (p : products (dartWord z b) = products (dartWord z c))
    (old fresh : Fin (0+2) → Option String) (label : String)
    (hb : fresh 0 = some (tagBit (b a))) (hc : fresh 1 = some (tagBit (c a)))
    (ok : gate (n := 0) old fresh label id label = true) :
    dartWord z b = dartWord z c := by
  have same := ((gateIff (n := 0) old fresh label id label).mp ok).2.1
  have eq := Option.some.inj (hb.symm.trans ((same 0).trans ((same 1).symm.trans hc)))
  have inj : ∀ x y : Bool, tagBit x = tagBit y → x = y := by decide
  exact anchored p a (congrArg (letter z) (inj _ _ eq))
#print axioms reobserve

theorem missingAnchor (old fresh : Fin (0+2) → Option String) (label : String)
    (missing : ∃ i, fresh i = none) : gate (n := 0) old fresh label id label ≠ true :=
  noPromotion (n := 0) old fresh label id label (Or.inl missing)
#print axioms missingAnchor

/-- Simultaneous transport of pair and pentagon powers into a subgroup. -/
theorem twoFive (H : Subgroup G) (z : G) (a : z ^ 2 ∈ H) (b : z ^ 5 ∈ H) : z ∈ H := by
  have h : z ^ (2 * 2 : ℕ) ∈ H := by
    rw [pow_mul]
    exact H.pow_mem a 2
  exact KUOS.Architecture.DependentOriginationEtaV209.adjacent209 H z 4 h b
#print axioms twoFive
end Groups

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



def PowerDescent : Prop :=
  ∀ x : Obs,
    let H := Subgroup.closure (images209 (value209 hc f) (edge210 hc f) Set.univ x)
    value209 hc f x ^ 2 ∈ H ∧ value209 hc f x ^ 5 ∈ H
#print axioms PowerDescent

theorem returnByPowers (d : PowerDescent (i := i) (j := j) hc f) :
    LocalReturn (i := i) (j := j) hc f := by
  intro x low m _ _
  apply (feedbackUnit _).mpr
  let H := Subgroup.closure (images209 (value209 hc f) (edge210 hc f) Set.univ x)
  have zero : H ≤ ⊥ := by
    unfold H
    rw [Subgroup.closure_le]
    rintro _ ⟨y,_,r,p,rfl⟩
    change p (value209 hc f y) = 1
    rw [low y r,map_one]
  have e : value209 hc f x = 1 := zero (twoFive H _ (d x).1 (d x).2)
  rw [e,one_pow]
#print axioms returnByPowers

theorem badParity (bad : ¬ pent188 hc f i j) :
    ∃ (x : Obs) (m : ℕ), 0 < m ∧ value209 hc f x ^ m ≠ 1 ∧
      blocked210 hc f x (value209 hc f x ^ m) ∧
      (∀ y, edge210 hc f x y → value209 hc f y = 1) ∧
      ¬ CrossReads (value209 hc f x ^ m) ∧
      ∀ b c : Dart → Bool,
        products (dartWord (value209 hc f x ^ m) b) =
          products (dartWord (value209 hc f x ^ m) c) →
        b = c ∨ ((value209 hc f x ^ m) ^ 2 = 1 ∧ c = fun d => !(b d)) := by
  obtain ⟨x,m,pos,ne,blk,lo,_,_,_,no,_⟩ := minimalLoss hc f bad
  refine ⟨x,m,pos,ne,blk,lo,no,?_⟩
  intro b c h
  rcases (productClass _ b c).mp h with eq|inv
  · left
    funext d
    have sep : Function.Injective (letter (value209 hc f x ^ m)) := by
      intro a q e
      cases a <;> cases q
      · rfl
      · exact (ne e.symm).elim
      · exact (ne e).elim
      · rfl
    exact sep (congrFun eq d)
  exact Or.inr inv
#print axioms badParity

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allParity (d : PowerDescent (i := i) (j := j) hc f)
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
  exact allCross hc f h r (returnByPowers hc f d) F
#print axioms allParity
end Compare

section Dense
variable {S₀ : ℕ → Type u} [∀ n, SmallCategory (S₀ n)] [∀ n, IsCofiltered (S₀ n)]
  (g : ∀ n, Change (dense197 (S₀ n)) (dense197 (S₀ (n+1))) Cat.{u,u})

/-- No feedback, separation, or power hypothesis for these sites and this target. -/
theorem catReturn (i j : ℕ) :
    LocalReturn (i := i) (j := j) catComplete g := by
  apply (pentCross catComplete g).mp
  apply densePent208 g catComplete
  intro s t _ _ _ e
  exact catAtlas208 _
#print axioms catReturn
end Dense
end
end KUOS.Architecture.DependentOriginationEtaV210Parity
