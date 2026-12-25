import KUOS.Architecture.QiC60PhaseDynamicsV7_126
import KUOS.Architecture.DependentOriginationEtaV139

/-! Minimal state and signed local updates on physical links. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7127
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
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section



local notation "P₅" => ZMod 5
local notation "H₆" => ZMod 6





section Minimal
variable {T : Type} (p : T → P₅) (step : T → Bool → T)
    (z : T) (hz : p z = 0)
    (law : ∀ x i, p (step x i) = p x + SelectedV7126Delta 1 2 i)
include hz law

theorem selectedV7127Onto : Function.Surjective p := by
  have c : SelectedV7125Complete (1 : P₅) 2 :=
    selectedV7125Generator _ _ (by decide)
  apply c (fun d => ∃ x, p x = d) ⟨z,hz⟩
  rintro _ ⟨x,rfl⟩
  exact ⟨⟨step x false,law x false⟩,⟨step x true,law x true⟩⟩

theorem selectedV7127Minimum [Fintype T] :
    5 ≤ Fintype.card T ∧ (Fintype.card T = 5 ↔ Function.Injective p) := by
  have h := selectedV7127Onto p step z hz law
  have card : Fintype.card P₅ = 5 := by decide
  refine ⟨card ▸ Fintype.card_le_of_surjective p h,?_,?_⟩
  · intro e
    by_contra bad
    have k := Fintype.card_lt_of_surjective_not_injective p h bad
    omega
  · intro i
    exact (Fintype.card_congr (Equiv.ofBijective p ⟨i,h⟩)).trans card

theorem selectedV7127OrderCost [Fintype T]
    (ne : step (step z false) true ≠ step (step z true) false) :
    6 ≤ Fintype.card T := by
  obtain ⟨lo,eq⟩ := selectedV7127Minimum p step z hz law
  have bad : Fintype.card T ≠ 5 := by
    intro e
    apply ne
    apply eq.mp e
    rw [law,law,law,law,add_right_comm]
  omega
end Minimal

theorem selectedV7127Five :
    ∃ (p : P₅ → P₅) (s : P₅ → Bool → P₅), p 0 = 0 ∧
      ∀ x i, p (s x i) = p x + SelectedV7126Delta 1 2 i :=
  ⟨id,fun x i => x + SelectedV7126Delta 1 2 i,rfl,fun _ _ => rfl⟩

def SelectedV7127Phase (x : Option P₅) : P₅ := x.getD 3

def SelectedV7127Split (x : Option P₅) (i : Bool) : Option P₅ :=
  if i = true ∧ SelectedV7127Phase x = 1 then none
  else some (SelectedV7127Phase x + SelectedV7126Delta 1 2 i)

theorem selectedV7127Sharp :
    Fintype.card P₅ = 5 ∧ Fintype.card (Option P₅) = 6 ∧
    SelectedV7127Phase (some 0) = 0 ∧
    (∀ x i, SelectedV7127Phase (SelectedV7127Split x i) =
      SelectedV7127Phase x + SelectedV7126Delta 1 2 i) ∧
    SelectedV7127Split (SelectedV7127Split (some 0) false) true ≠
      SelectedV7127Split (SelectedV7127Split (some 0) true) false := by decide

def SelectedV7127Offset : Triangle → H₆
  | .top _ | .bottom _ => 5
  | .beltUpper _ | .beltLower _ => 3

theorem selectedV7127Polar :
    (∀ i : H₆, i+3 ≠ i) ∧ yin 4 = 4 ∧
    (∀ k i : H₆, k-(i+3) = (k-i)+3) ∧
    (∀ (t : Triangle) (i : H₆), flipDart (selectedV7123Hex t i) =
      selectedV7123Hex (flipFace t) (SelectedV7127Offset t-i)) := by decide

theorem selectedV7127Commute (t : Triangle) (i : H₆) :
    flipDart (selectedV7123Hex t (i+3)) = selectedV7123Hex (flipFace t) ((SelectedV7127Offset t-i)+3) ∧
    selectedV7123Hex t (i+3) ≠ selectedV7123Hex t i := by
  rw [selectedV7127Polar.2.2.2,selectedV7127Polar.2.2.1]
  exact ⟨rfl,(selectedV7126Opposite t i).1⟩

theorem selectedV7127NoIntertwiner (f : P₅ → H₆) :
    ¬ ∀ i, f (yin i) = f i + 3 := by
  intro h
  have k := h 4
  rw [selectedV7127Polar.2.1] at k
  exact selectedV7127Polar.1 _ k.symm

-- A chosen simultaneous update, not an identification of polygon coordinates.
def SelectedV7127Tick (x : P₅ × H₆) : P₅ × H₆ := (x.1+1,x.2+3)

theorem selectedV7127Clock (x : P₅ × H₆) (n : ℕ) :
    (SelectedV7127Tick^[n]) x = (x.1+n,x.2+3*(n : H₆)) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Function.iterate_succ_apply',ih]
    simp only [SelectedV7127Tick,Nat.cast_succ,mul_add,mul_one,add_assoc]

theorem selectedV7127Period (x : P₅ × H₆) (n : ℕ) :
    (SelectedV7127Tick^[n]) x = x ↔ 10 ∣ n := by
  rw [selectedV7127Clock]
  have a : x.1+n = x.1 ↔ 5 ∣ n := by
    rw [← ZMod.natCast_eq_zero_iff]
    exact ⟨fun e => add_left_cancel (e.trans (add_zero x.1).symm),fun e => by rw [e,add_zero]⟩
  have b : x.2+3*(n : H₆) = x.2 ↔ 6 ∣ 3*n := by
    rw [← ZMod.natCast_eq_zero_iff,Nat.cast_mul,Nat.cast_ofNat]
    exact ⟨fun e => add_left_cancel (e.trans (add_zero x.2).symm),fun e => by rw [e,add_zero]⟩
  rw [_root_.Prod.ext_iff]
  change (x.1+n = x.1 ∧ x.2+3*(n : H₆) = x.2) ↔ _
  rw [a,b]
  simp only [Nat.dvd_iff_mod_eq_zero]
  omega

def SelectedV7127Port : Edge → Type
  | .around _ => P₅ × H₆
  | .cross _ => H₆ × H₆

def SelectedV7127Move : (e : Edge) → Bool → SelectedV7127Port e → SelectedV7127Port e
  | .around _, false, x => SelectedV7127Tick x
  | .around _, true, x => (x.1-1,x.2+3)
  | .cross _, _, x => (x.1+3,x.2+3)

theorem selectedV7127Reverse (e : Edge) (i : Bool) (x : SelectedV7127Port e) :
    SelectedV7127Move e (!i) (SelectedV7127Move e i x) = x := by
  cases e with
  | around a =>
    cases i
    · exact (show ∀ z : P₅ × H₆, (z.1+1-1,z.2+3+3) = z by decide) x
    · exact (show ∀ z : P₅ × H₆, (z.1-1+1,z.2+3+3) = z by decide) x
  | cross o =>
    cases i <;> exact (show ∀ z : H₆ × H₆, (z.1+3+3,z.2+3+3) = z by decide) x

abbrev SelectedV7127Action (c : Link) := SelectedV7127Port c.1 → SelectedV7127Port c.1

def SelectedV7127Atlas : Panels SelectedV7127Action :=
  fun _ c _ => SelectedV7127Move c.1 c.2

theorem selectedV7127Glue (p : Panels SelectedV7127Action) :
    compatiblePanels p ↔ ∃! a : ∀ c, SelectedV7127Action c, panelsOf a = p :=
  starDescent p

theorem selectedV7127Network :
    Fintype.card Edge = 90 ∧ Fintype.card Link = 180 ∧
    (∃! a : ∀ c, SelectedV7127Action c, panelsOf a = SelectedV7127Atlas) ∧
    ∀ c : Link, edgeOnFace c.1 (tailFace c) ∧ edgeOnFace c.1 (headFace c) ∧
      ∀ x : SelectedV7127Port c.1,
        assemblePanels SelectedV7127Atlas (oppositeLink c)
          (assemblePanels SelectedV7127Atlas c x) = x :=
  ⟨allEdgesCount.1,allEdgesCount.2.1,
    (selectedV7127Glue _).mp (fun _ _ _ _ _ => rfl),
    fun c => ⟨(actual c).1,(actual c).2,selectedV7127Reverse c.1 c.2⟩⟩

section History
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
    (F : C ⥤ SingleObj (Multiplicative P₅)) (a b : P₅)
    (hu : F.map u = Multiplicative.ofAdd a) (hv : F.map v = Multiplicative.ofAdd b)

include hu hv in
theorem selectedV7127Criterion :
    ((∀ d, SelectedV7125Seen a b d →
      ∀ w, SelectedV7125Seen a b (d + selectedV7126Read u v F w)) ∧
      Function.Surjective (selectedV7126Read u v F) ∧ b-a = a) ↔
      a ≠ 0 ∧ b = 2*a := by
  have e : Function.Surjective (selectedV7126Read u v F) ↔ SelectedV7125Complete a b :=
    (selectedV7125Histories u v a b F hu hv).symm
  rw [← selectedV7126Closure u v F a b hu hv,e,← selectedV7126FiveIff,
    selectedV7126Autonomous]

theorem selectedV7127Refine {O : Type} (q : List Bool → O) (onto : Function.Surjective q) :
    (∃! f : O → (X ⟶ X), ∀ w, f (q w) = selectedV7114History u v w) ↔
      ∀ i j, q i = q j → selectedV7114History u v i = selectedV7114History u v j :=
  selectedV7126Factor q onto (selectedV7114History u v)

theorem selectedV7127Exact {O : Type} (q : List Bool → O) (onto : Function.Surjective q)
    (inj : Function.Injective (selectedV7114History u v))
    (f : O → (X ⟶ X)) (recov : ∀ w, f (q w) = selectedV7114History u v w) :
    ∃! e : O ≃ List Bool, ∀ w, e (q w) = w := by
  apply selectedV7126Equiv q onto (fun w => w) Function.surjective_id
  intro i j
  exact ⟨fun h => inj ((recov i).symm.trans ((congrArg f h).trans (recov j))),
    fun h => congrArg q h⟩

theorem selectedV7127Infinite {O : Type} [Fintype O] (q : List Bool → O)
    (inj : Function.Injective (selectedV7114History u v)) :
    ¬ ∃ f : O → (X ⟶ X), ∀ w, f (q w) = selectedV7114History u v w := by
  rintro ⟨f,h⟩
  have k : Function.Injective q := fun i j e =>
    inj ((h i).symm.trans ((congrArg f e).trans (h j)))
  exact Infinite.not_finite (Finite.of_injective q k)
end History

section Eta
open Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV126 (observe localAgreement observedKernel orderVisible)
variable {K : Type} [Category.{0} K] (J : GrothendieckTopology K)
  (B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{0,0}) (i : K)
  {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
  (L : C ⥤ B.obj ⟨op i⟩)

theorem selectedV7127EtaOrder :
    (observe J B i).map (L.map u) ≫ (observe J B i).map (L.map v) ≠
      (observe J B i).map (L.map v) ≫ (observe J B i).map (L.map u) ↔
    ¬ localAgreement J B i (L.map (u ≫ v)) (L.map (v ≫ u)) := by
  rw [L.map_comp,L.map_comp]
  exact orderVisible J B i _ _

theorem selectedV7127EtaHistory :
    Function.Injective (fun w => (observe J B i).map (L.map (selectedV7114History u v w))) ↔
      ∀ x y, localAgreement J B i (L.map (selectedV7114History u v x))
        (L.map (selectedV7114History u v y)) → x = y := by
  constructor
  · intro h x y e
    exact h ((observedKernel J B i _ _).mpr e)
  · intro h x y e
    exact h x y ((observedKernel J B i _ _).mp e)
end Eta

section Native

variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "S" => SelectedV675Space

open scoped Classical






theorem selectedV7127Native {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X), selectedV763Genuine f f u ∧
      selectedV763Genuine f f v ∧ SelectedV7125Apart u v ∧
      Function.Injective (selectedV7114History u v) ∧
      ∀ i j : P₅, ∃ F : S f f ⥤ SingleObj (Multiplicative P₅),
        F.map u = Multiplicative.ofAdd i ∧ F.map v = Multiplicative.ofAdd j ∧
        ((∀ d, SelectedV7125Seen i j d →
          ∀ w, SelectedV7125Seen i j (d + selectedV7126Read u v F w)) ∧
          Function.Surjective (selectedV7126Read u v F) ∧ j-i = i ↔
          i ≠ 0 ∧ j = 2*i) := by
  obtain ⟨X,u,v,hu,hv,bad,h⟩ := selectedV7114Universal f
  refine ⟨X,u,v,hu,hv,bad,?_,?_⟩
  · let L := selectedV7114Letter
    let H := selectedV7114System (L false) (L true) f f
    obtain ⟨i,j⟩ := h _ (L false) (L true)
    intro w z e
    exact selectedV7114Recover u v H i j (congrArg H.map e)
  · intro i j
    obtain ⟨hi,hj⟩ := h (Multiplicative P₅) (Multiplicative.ofAdd i) (Multiplicative.ofAdd j)
    let F := selectedV7114System (Multiplicative.ofAdd i) (Multiplicative.ofAdd j) f f
    exact ⟨F,hi,hj,selectedV7127Criterion u v F i j hi hj⟩
end Native

#print axioms selectedV7127Onto
#print axioms selectedV7127Minimum
#print axioms selectedV7127OrderCost
#print axioms selectedV7127Five
#print axioms SelectedV7127Phase
#print axioms SelectedV7127Split
#print axioms selectedV7127Sharp
#print axioms SelectedV7127Offset
#print axioms selectedV7127Polar
#print axioms selectedV7127Commute
#print axioms selectedV7127NoIntertwiner
#print axioms SelectedV7127Tick
#print axioms selectedV7127Clock
#print axioms selectedV7127Period
#print axioms SelectedV7127Port
#print axioms SelectedV7127Move
#print axioms selectedV7127Reverse
#print axioms SelectedV7127Action
#print axioms SelectedV7127Atlas
#print axioms selectedV7127Glue
#print axioms selectedV7127Network
#print axioms selectedV7127Criterion
#print axioms selectedV7127Refine
#print axioms selectedV7127Exact
#print axioms selectedV7127Infinite
#print axioms selectedV7127EtaOrder
#print axioms selectedV7127EtaHistory
#print axioms selectedV7127Native

end
end KUOS.Architecture.QiC60SharedEdgeV7127
