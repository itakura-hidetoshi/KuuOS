import KUOS.Architecture.QiC60PhasePathsV7_135

/-! Global transport inequalities and local cyclic order. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7136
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
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

local notation "P₅" => ZMod 5
local notation "H₆" => ZMod 6

local notation "M₈" => Option P₅







local notation "D₆₀" => Fin 60
local notation "B₁₂" => SelectedV7132BranchIndex
local notation "W₀" => SelectedV7134Optimal
local notation "Pnt" => selectedV7123Pent

-- Two bits per dart, indexed by the other face. Each source face pays six.
def SelectedV7136Fee (x : Dart) (v : Vertex) : ℕ :=
  let a : ℕ := match v with
    | .north => 0
    | .upper i => 1+i.val
    | .lower i => 6+i.val
    | .south => 11
  let table : ℕ := match a with
    | 0 => 444375341699356039709706639271956822
    | 1 => 464151006737629909011418901646760356
    | 2 => 526477268127893992002247458118321809
    | 3 => 775384270072519505620466584136341062
    | 4 => 444379070665197614491144599144600858
    | 5 => 448193802721128982531216013836526697
    | 6 => 546024518387933632985787949916952981
    | 7 => 853348599579373627023185673626146389
    | 8 => 755931874579031769137420441786603862
    | 9 => 366190456009965562502934555431101785
    | 10 => 136732142858459640064287446979078501
    | _ => 444474315099885295779013178822056278
  (table >>> (2*SelectedV7135Index x))%4

local notation "Fee" => SelectedV7136Fee

set_option maxHeartbeats 400000000 in
theorem selectedV7136Local (x y : Dart) (hne : x.endpoint ≠ y.endpoint)
    (l : List Edge) (run : SelectedV7135Walk l x = some y) :
    Fee x y.endpoint + Fee y x.endpoint + 1 ≤ l.length := by
  have h : ∀ a : Dart, ∀ j : D₆₀, a.endpoint ≠ (W₀ (j+1)).endpoint →
      Fee a (W₀ (j+1)).endpoint + Fee (W₀ (j+1)) a.endpoint + 1 ≤
      SelectedV7135Potential j a := by decide +kernel
  obtain ⟨u,rfl⟩ := selectedV7134Sharp.1.2 y
  let j := u-1
  have e : j + 1 = u := sub_add_cancel u 1
  rw [← e] at run hne ⊢
  have b := selectedV7135Lower j l _ _ run
  rw [(selectedV7135Roads j).2.1,zero_add] at b
  exact (h x j hne).trans b

theorem selectedV7136Ports :
    (∀ v : Vertex, ∀ k : P₅, (Pnt v k).endpoint = v) ∧
    (∀ v : Vertex, ∀ k l : P₅, Pnt v k = Pnt v l → k = l) ∧
    ∀ u v : Vertex, u ≠ v → (∑ k : P₅, Fee (Pnt u k) v) = 6 := by
  decide +kernel

theorem selectedV7136Sum (d : D₆₀ → Dart) (p : Fin 12 ↪ Vertex)
    (bij : Function.Bijective d) (loc : ∀ i, (d i).endpoint = p (B₁₂ i))
    (f : Fin 12 → Fin 12) (move : ∀ i, i ≠ f i) :
    (∑ i, Fee (d i) (p (f (B₁₂ i)))) = 72 := by
  let a : Fin 12 × P₅ → Dart := fun z => Pnt (p z.1) z.2
  have inj : Function.Injective a := by
    rintro ⟨i,k⟩ ⟨j,l⟩ h
    change Pnt (p i) k = Pnt (p j) l at h
    have e := congrArg Dart.endpoint h
    rw [selectedV7136Ports.1,selectedV7136Ports.1] at e
    obtain rfl := p.injective e
    exact Prod.ext rfl (selectedV7136Ports.2.1 _ _ _ h)
  let e := Equiv.ofBijective a ((Fintype.bijective_iff_injective_and_card _).mpr
    ⟨inj,by decide⟩)
  let t := e.trans (Equiv.ofBijective d bij).symm
  have eq (z : Fin 12 × P₅) : d (t z) = Pnt (p z.1) z.2 :=
    (Equiv.ofBijective d bij).apply_symm_apply (e z)
  rw [← Equiv.sum_comp t (fun i => Fee (d i) (p (f (B₁₂ i)))),Fintype.sum_prod_type]
  have row (i : Fin 12) :
      (∑ k : P₅, Fee (d (t (i,k))) (p (f (B₁₂ (t (i,k)))))) = 6 := by
    refine Eq.trans ?_ (selectedV7136Ports.2.2 (p i) (p (f i)) (p.injective.ne (move i)))
    apply Finset.sum_congr rfl
    intro k _
    have b : B₁₂ (t (i,k)) = i := by
      apply p.injective
      rw [← loc,eq,selectedV7136Ports.1]
    rw [b,eq]
  simp_rw [row]
  simp

theorem selectedV7136Universal (d : D₆₀ → Dart) (p : Fin 12 ↪ Vertex)
    (bij : Function.Bijective d) (loc : ∀ i, (d i).endpoint = p (B₁₂ i))
    (r : D₆₀ → List Edge) (run : ∀ i, SelectedV7135Walk (r i) (d i) = some (d (i+1))) :
    204 ≤ ∑ i, (r i).length ∧ (∃ i, 4 ≤ (r i).length) ∧ (SelectedV7134Hits d).card ≤ 12 := by
  have a := selectedV7136Sum d p bij loc (fun i => i+1) (by decide)
  have b := selectedV7136Sum d p bij loc (fun i => i-1) (by decide)
  let shift : Equiv.Perm D₆₀ := {
    toFun := fun i => i+1
    invFun := fun i => i-1
    left_inv := fun i => add_sub_cancel_right i 1
    right_inv := fun i => sub_add_cancel i 1 }
  let back := fun i => Fee (d i) (p (B₁₂ i - 1))
  have step (i : D₆₀) : Fee (d i) (p (B₁₂ i + 1)) + back (shift i) + 1 ≤ (r i).length := by
    have ne : (d i).endpoint ≠ (d (i+1)).endpoint := by
      rw [loc,loc,(selectedV7132Tick i).2]
      exact p.injective.ne ((show ∀ j : Fin 12, j ≠ j+1 by decide) _)
    have h := selectedV7136Local _ _ ne _ (run i)
    rw [loc,loc,(selectedV7132Tick i).2] at h
    change Fee (d i) (p (B₁₂ i + 1)) + Fee (d (i+1)) (p (B₁₂ (i+1) - 1)) + 1 ≤ _
    rw [(selectedV7132Tick i).2,add_sub_cancel_right]
    exact h
  have h := Finset.sum_le_sum (s := Finset.univ) (fun i _ => step i)
  change (∑ i, back i) = 72 at b
  rw [Finset.sum_add_distrib,Finset.sum_add_distrib,a,Equiv.sum_comp shift back,b,
    Finset.sum_const,Finset.card_univ,Fintype.card_fin,smul_eq_mul] at h
  refine ⟨h,?_,selectedV7134Bound d p bij.1 loc⟩
  by_contra! bad
  have t := Finset.sum_le_sum (s := Finset.univ)
    (fun i => fun _ => (show (r i).length ≤ 3 from Nat.le_of_lt_succ (bad i)))
  rw [Finset.sum_const,Finset.card_univ,Fintype.card_fin,smul_eq_mul] at t
  omega

-- Local permutations may reorder the five ports. No choice of frame is imposed globally.
def SelectedV7136Joint (i : D₆₀) : Dart :=
  W₀ ⟨((1297271981771445401999579724498260272894435597350872528835841591023463297113027301970487484992123571812543600 : ℕ) >>> (6*i.val))%64%60,Nat.mod_lt _ (by decide)⟩

def SelectedV7136Road (i : D₆₀) : List Edge :=
  match i.val with
  | 0 => [(.cross (SelectedV7132Spine 0))]
  | 1 => [(.around ⟨.upper 0,.s0⟩),(.around ⟨.upper 0,.s1⟩),(.cross (SelectedV7132Spine 1)),(.around ⟨.lower 0,.s3⟩)]
  | 2 => [(.around ⟨.lower 0,.s4⟩),(.around ⟨.lower 0,.s0⟩),(.cross (SelectedV7132Spine 2)),(.around ⟨.lower 1,.s3⟩)]
  | 3 => [(.around ⟨.lower 1,.s2⟩),(.around ⟨.lower 1,.s1⟩),(.cross (SelectedV7132Spine 3)),(.around ⟨.lower 2,.s4⟩)]
  | 4 => [(.around ⟨.lower 2,.s0⟩),(.cross (SelectedV7132Spine 4)),(.around ⟨.lower 3,.s3⟩),(.around ⟨.lower 3,.s2⟩)]
  | 5 => [(.around ⟨.lower 3,.s1⟩),(.around ⟨.lower 3,.s0⟩),(.cross (SelectedV7132Spine 5)),(.around ⟨.south,.s3⟩)]
  | 6 => [(.cross (SelectedV7132Spine 6))]
  | 7 => [(.around ⟨.lower 4,.s4⟩),(.around ⟨.lower 4,.s3⟩),(.cross (SelectedV7132Spine 7)),(.around ⟨.upper 4,.s2⟩)]
  | 8 => [(.around ⟨.upper 4,.s3⟩),(.cross (SelectedV7132Spine 8)),(.around ⟨.upper 3,.s0⟩),(.around ⟨.upper 3,.s4⟩)]
  | 9 => [(.cross (SelectedV7132Spine 9))]
  | 10 => [(.around ⟨.upper 2,.s0⟩),(.around ⟨.upper 2,.s4⟩),(.cross (SelectedV7132Spine 10)),(.around ⟨.upper 1,.s0⟩)]
  | 11 => [(.cross (SelectedV7132Spine 11))]
  | 12 => [(.around ⟨.north,.s0⟩),(.cross (SelectedV7132Spine 0)),(.around ⟨.upper 0,.s4⟩),(.around ⟨.upper 0,.s3⟩)]
  | 13 => [(.around ⟨.upper 0,.s2⟩),(.cross (SelectedV7132Spine 1)),(.around ⟨.lower 0,.s3⟩),(.around ⟨.lower 0,.s4⟩)]
  | 14 => [(.around ⟨.lower 0,.s0⟩),(.cross (SelectedV7132Spine 2)),(.around ⟨.lower 1,.s3⟩),(.around ⟨.lower 1,.s2⟩)]
  | 15 => [(.around ⟨.lower 1,.s1⟩),(.cross (SelectedV7132Spine 3)),(.around ⟨.lower 2,.s3⟩),(.around ⟨.lower 2,.s2⟩)]
  | 16 => [(.around ⟨.lower 2,.s1⟩),(.cross (SelectedV7132Spine 4)),(.around ⟨.lower 3,.s4⟩),(.around ⟨.lower 3,.s0⟩)]
  | 17 => [(.around ⟨.lower 3,.s0⟩),(.cross (SelectedV7132Spine 5)),(.around ⟨.south,.s2⟩),(.around ⟨.south,.s1⟩)]
  | 18 => [(.around ⟨.south,.s0⟩),(.around ⟨.south,.s4⟩),(.cross (SelectedV7132Spine 6)),(.around ⟨.lower 4,.s4⟩)]
  | 19 => [(.around ⟨.lower 4,.s3⟩),(.cross (SelectedV7132Spine 7)),(.around ⟨.upper 4,.s2⟩),(.around ⟨.upper 4,.s3⟩)]
  | 20 => [(.cross (SelectedV7132Spine 8))]
  | 21 => [(.around ⟨.upper 3,.s0⟩),(.around ⟨.upper 3,.s4⟩),(.cross (SelectedV7132Spine 9)),(.around ⟨.upper 2,.s1⟩)]
  | 22 => [(.around ⟨.upper 2,.s2⟩),(.around ⟨.upper 2,.s3⟩),(.cross (SelectedV7132Spine 10)),(.around ⟨.upper 1,.s1⟩)]
  | 23 => [(.around ⟨.upper 1,.s1⟩),(.around ⟨.upper 1,.s0⟩),(.cross (SelectedV7132Spine 11)),(.around ⟨.north,.s1⟩)]
  | 24 => [(.around ⟨.north,.s1⟩),(.around ⟨.north,.s0⟩),(.cross (SelectedV7132Spine 0)),(.around ⟨.upper 0,.s0⟩)]
  | 25 => [(.around ⟨.upper 0,.s1⟩),(.cross (SelectedV7132Spine 1)),(.around ⟨.lower 0,.s2⟩),(.around ⟨.lower 0,.s1⟩)]
  | 26 => [(.cross (SelectedV7132Spine 2))]
  | 27 => [(.around ⟨.lower 1,.s4⟩),(.around ⟨.lower 1,.s0⟩),(.cross (SelectedV7132Spine 3)),(.around ⟨.lower 2,.s3⟩)]
  | 28 => [(.around ⟨.lower 2,.s2⟩),(.around ⟨.lower 2,.s1⟩),(.cross (SelectedV7132Spine 4)),(.around ⟨.lower 3,.s3⟩)]
  | 29 => [(.around ⟨.lower 3,.s3⟩),(.around ⟨.lower 3,.s4⟩),(.cross (SelectedV7132Spine 5)),(.around ⟨.south,.s2⟩)]
  | 30 => [(.around ⟨.south,.s2⟩),(.around ⟨.south,.s3⟩),(.cross (SelectedV7132Spine 6)),(.around ⟨.lower 4,.s0⟩)]
  | 31 => [(.around ⟨.lower 4,.s1⟩),(.around ⟨.lower 4,.s2⟩),(.cross (SelectedV7132Spine 7)),(.around ⟨.upper 4,.s1⟩)]
  | 32 => [(.around ⟨.upper 4,.s0⟩),(.around ⟨.upper 4,.s4⟩),(.cross (SelectedV7132Spine 8)),(.around ⟨.upper 3,.s0⟩)]
  | 33 => [(.around ⟨.upper 3,.s4⟩),(.cross (SelectedV7132Spine 9)),(.around ⟨.upper 2,.s0⟩),(.around ⟨.upper 2,.s4⟩)]
  | 34 => [(.cross (SelectedV7132Spine 10))]
  | 35 => [(.around ⟨.upper 1,.s0⟩),(.cross (SelectedV7132Spine 11)),(.around ⟨.north,.s1⟩),(.around ⟨.north,.s2⟩)]
  | 36 => [(.around ⟨.north,.s3⟩),(.around ⟨.north,.s4⟩),(.cross (SelectedV7132Spine 0)),(.around ⟨.upper 0,.s4⟩)]
  | 37 => [(.around ⟨.upper 0,.s3⟩),(.around ⟨.upper 0,.s2⟩),(.cross (SelectedV7132Spine 1)),(.around ⟨.lower 0,.s2⟩)]
  | 38 => [(.around ⟨.lower 0,.s1⟩),(.cross (SelectedV7132Spine 2)),(.around ⟨.lower 1,.s4⟩),(.around ⟨.lower 1,.s0⟩)]
  | 39 => [(.cross (SelectedV7132Spine 3))]
  | 40 => [(.around ⟨.lower 2,.s4⟩),(.around ⟨.lower 2,.s0⟩),(.cross (SelectedV7132Spine 4)),(.around ⟨.lower 3,.s4⟩)]
  | 41 => [(.cross (SelectedV7132Spine 5))]
  | 42 => [(.around ⟨.south,.s3⟩),(.cross (SelectedV7132Spine 6)),(.around ⟨.lower 4,.s4⟩),(.around ⟨.lower 4,.s3⟩)]
  | 43 => [(.cross (SelectedV7132Spine 7))]
  | 44 => [(.around ⟨.upper 4,.s2⟩),(.around ⟨.upper 4,.s3⟩),(.cross (SelectedV7132Spine 8)),(.around ⟨.upper 3,.s1⟩)]
  | 45 => [(.around ⟨.upper 3,.s2⟩),(.around ⟨.upper 3,.s3⟩),(.cross (SelectedV7132Spine 9)),(.around ⟨.upper 2,.s0⟩)]
  | 46 => [(.around ⟨.upper 2,.s4⟩),(.cross (SelectedV7132Spine 10)),(.around ⟨.upper 1,.s0⟩),(.around ⟨.upper 1,.s4⟩)]
  | 47 => [(.around ⟨.upper 1,.s4⟩),(.cross (SelectedV7132Spine 11)),(.around ⟨.north,.s0⟩),(.around ⟨.north,.s4⟩)]
  | 48 => [(.around ⟨.north,.s4⟩),(.cross (SelectedV7132Spine 0)),(.around ⟨.upper 0,.s0⟩),(.around ⟨.upper 0,.s1⟩)]
  | 49 => [(.cross (SelectedV7132Spine 1))]
  | 50 => [(.around ⟨.lower 0,.s2⟩),(.around ⟨.lower 0,.s1⟩),(.cross (SelectedV7132Spine 2)),(.around ⟨.lower 1,.s4⟩)]
  | 51 => [(.around ⟨.lower 1,.s0⟩),(.cross (SelectedV7132Spine 3)),(.around ⟨.lower 2,.s4⟩),(.around ⟨.lower 2,.s0⟩)]
  | 52 => [(.cross (SelectedV7132Spine 4))]
  | 53 => [(.around ⟨.lower 3,.s4⟩),(.cross (SelectedV7132Spine 5)),(.around ⟨.south,.s3⟩),(.around ⟨.south,.s4⟩)]
  | 54 => [(.around ⟨.south,.s4⟩),(.cross (SelectedV7132Spine 6)),(.around ⟨.lower 4,.s0⟩),(.around ⟨.lower 4,.s1⟩)]
  | 55 => [(.around ⟨.lower 4,.s2⟩),(.cross (SelectedV7132Spine 7)),(.around ⟨.upper 4,.s1⟩),(.around ⟨.upper 4,.s0⟩)]
  | 56 => [(.around ⟨.upper 4,.s4⟩),(.cross (SelectedV7132Spine 8)),(.around ⟨.upper 3,.s1⟩),(.around ⟨.upper 3,.s2⟩)]
  | 57 => [(.around ⟨.upper 3,.s3⟩),(.cross (SelectedV7132Spine 9)),(.around ⟨.upper 2,.s1⟩),(.around ⟨.upper 2,.s2⟩)]
  | 58 => [(.around ⟨.upper 2,.s3⟩),(.cross (SelectedV7132Spine 10)),(.around ⟨.upper 1,.s1⟩),(.around ⟨.upper 1,.s2⟩)]
  | _ => [(.around ⟨.upper 1,.s3⟩),(.around ⟨.upper 1,.s4⟩),(.cross (SelectedV7132Spine 11)),(.around ⟨.north,.s0⟩)]

local notation "J₀" => SelectedV7136Joint
local notation "R₀" => SelectedV7136Road

set_option maxHeartbeats 400000000 in
theorem selectedV7136Sharp :
    Function.Bijective J₀ ∧
    (∀ i, (J₀ i).endpoint = SelectedV7132Branch (B₁₂ i)) ∧
    (∀ i, SelectedV7135Walk (R₀ i) (J₀ i) = some (J₀ (i+1))) ∧
    (∀ i, (R₀ i).length = 1 ∨ (R₀ i).length = 4) ∧
    (∑ i, (R₀ i).length) = 204 ∧ (SelectedV7134Hits J₀).card = 12 := by
  have h : ∀ i j, J₀ i = J₀ j → i = j := by decide +kernel
  refine ⟨(Fintype.bijective_iff_injective_and_card _).mpr ⟨fun i j => h i j,by decide⟩,
    by decide +kernel,by decide +kernel,by decide +kernel,by decide +kernel,?_⟩
  let s : Finset D₆₀ := {0, 6, 9, 11, 20, 26, 34, 39, 41, 43, 49, 52}
  have k : ∀ i, SelectedV7133Adj (J₀ i) (J₀ (i+1)) ↔ i ∈ s := by unfold s; decide +kernel
  have e : SelectedV7134Hits J₀ = s := by
    ext i
    simp only [SelectedV7134Hits,Finset.mem_filter,Finset.mem_univ,true_and,k]
  rw [e]
  unfold s
  decide

-- A double step in the local five-cycle must remain a double step.
def SelectedV7136Cyclic (d : D₆₀ → Dart) :=
  ∀ i, ∃ v k, d i = Pnt v k ∧
    (d (i+24) = Pnt v (k+2) ∨ d (i+24) = Pnt v (k-2))

theorem selectedV7136Opposite (x y : Dart) (e : x.endpoint ≠ y.endpoint)
    (adj : SelectedV7133Adj x y) (v : Vertex) (k : P₅) (a : x = Pnt v k)
    (z : Dart) (hz : z = Pnt v (k+2) ∨ z = Pnt v (k-2)) :
    Fee z y.endpoint = 2 := by
  have q : ∀ u : Vertex, ∀ t : P₅,
      Fee (Pnt u (t+2)) (SelectedV7134Other (Pnt u t)) = 2 ∧
      Fee (Pnt u (t-2)) (SelectedV7134Other (Pnt u t)) = 2 := by decide +kernel
  rw [← ((selectedV7134Cross x y e).mp adj).1,a]
  rcases hz with rfl|rfl
  · exact (q v k).1
  · exact (q v k).2

theorem selectedV7136Trade (d : D₆₀ → Dart) (p : Fin 12 ↪ Vertex)
    (loc : ∀ i, (d i).endpoint = p (B₁₂ i)) (cyc : SelectedV7136Cyclic d)
    (r : D₆₀ → List Edge) (run : ∀ i, SelectedV7135Walk (r i) (d i) = some (d (i+1)))
    (i : D₆₀) (hit : i ∈ SelectedV7134Hits d) : 5 ≤ (r (i+24)).length := by
  have ne (j : D₆₀) : (d j).endpoint ≠ (d (j+1)).endpoint := by
    rw [loc,loc,(selectedV7132Tick j).2]
    exact p.injective.ne ((show ∀ a : Fin 12, a ≠ a+1 by decide) _)
  have same (j : D₆₀) : (d (j+24)).endpoint = (d j).endpoint := by
    rw [loc,loc,(show ∀ a : D₆₀, B₁₂ (a+24) = B₁₂ a by decide)]
  have f := (Finset.mem_filter.mp hit).2
  have g : SelectedV7133Adj (d (i+1)) (d i) := by
    obtain ⟨t,h⟩ := f
    exact ⟨t,h.symm⟩
  obtain ⟨v,k,a,z⟩ := cyc i
  obtain ⟨w,l,b,t⟩ := cyc (i+1)
  have h := selectedV7136Local _ _ (ne (i+24)) _ (run (i+24))
  rw [show i+24+1 = i+1+24 by ac_rfl,same (i+1),same i,
    selectedV7136Opposite _ _ (ne i) f v k a _ z,
    selectedV7136Opposite _ _ (Ne.symm (ne i)) g w l b _ t] at h
  exact h

theorem selectedV7136Frames :
    SelectedV7136Cyclic W₀ ∧
    SelectedV7136Cyclic (fun i => W₀ (SelectedV7135Balance i)) := by
  have h : ∀ i, ∃ k : P₅, W₀ i = Pnt (SelectedV7132Branch (B₁₂ i)) k ∧
      (W₀ (i+24) = Pnt (SelectedV7132Branch (B₁₂ i)) (k+2) ∨
       W₀ (i+24) = Pnt (SelectedV7132Branch (B₁₂ i)) (k-2)) := by decide +kernel
  have g : ∀ i : D₆₀, ∃ k : P₅, W₀ (SelectedV7135Balance i) = Pnt (SelectedV7132Branch (B₁₂ i)) k ∧
      W₀ (SelectedV7135Balance (i+24)) = Pnt (SelectedV7132Branch (B₁₂ i)) (k+2) := by decide +kernel
  constructor
  · intro i
    exact ⟨_,h i⟩
  · intro i
    obtain ⟨k,a,b⟩ := g i
    exact ⟨_,k,a,Or.inl b⟩

-- Selection is indexed by a concrete distinction, not by a global choice of phase.
section Tests
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

theorem selectedV7136Select (b : Bool) :
    ∃ S, Maximal (SelectedV7134Fits i 4) S ∧
      (if b then 1 else 0) ∈ S ∧
      (0 ∈ S ↔ b = false) := by
  obtain ⟨m,⟨T,n,t,u⟩,_⟩ := selectedV7135Choice i
  cases b
  · exact ⟨{0},m,rfl,iff_of_true rfl rfl⟩
  · exact ⟨T,n,t,iff_of_false u (by decide)⟩
end Tests

section Repair
local notation "Q₀" => SelectedV7132State
variable {n f : ℕ} (c : Q₀ → Fin n → H₆)

-- Read a physical snapshot in its own current coordinates.
theorem selectedV7136Relabel (x : Q₀) (σ : Equiv.Perm (Fin n)) (r : Fin n → H₆)
    (fault : SelectedV7134Close f (c x ∘ σ.symm) r) :
    SelectedV7134Close f (c x) (r ∘ σ) := by
  obtain ⟨S,h,g⟩ := fault
  refine ⟨S.image σ.symm,Finset.card_image_le.trans h,?_⟩
  intro i hi
  have a : σ i ∉ S := fun b => hi (Finset.mem_image.mpr ⟨σ i,b,σ.symm_apply_apply i⟩)
  simpa only [Function.comp_apply,Equiv.symm_apply_apply] using g (σ i) a

theorem selectedV7136Repair (safe : SelectedV7134Safe f c)
    (r : ℕ → Fin n → H₆) (σ : ℕ → Equiv.Perm (Fin n)) (x : Q₀) (N T : ℕ)
    (fault : ∀ m ≥ N, SelectedV7134Close f (c x ∘ (σ m).symm) (r m))
    (s : ℕ → Fin n → H₆) (grant : ℕ → Fin n → Prop) [∀ m i, Decidable (grant m i)]
    (fair : ∀ i, ∃ m, N ≤ m ∧ m < N+T ∧ grant m (σ m i))
    (run : ∀ m ≥ N, ∀ i, s (m+1) (σ (m+1) i) =
      if grant m (σ m i) then SelectedV7135Write f c (r m ∘ σ m) i (s m (σ m i))
      else s m (σ m i)) :
    ∀ m ≥ N+T, s m = c x ∘ (σ m).symm := by
  have good (m : ℕ) (hm : N ≤ m) (i : Fin n) (g : grant m (σ m i)) :
      s (m+1) (σ (m+1) i) = c x i := by
    rw [run m hm i,if_pos g]
    have e := selectedV7135Decode f c safe _ x (selectedV7136Relabel c x _ _ (fault m hm))
    simp [SelectedV7135Write,e]
  intro m hm
  funext j
  let i := (σ m).symm j
  obtain ⟨t,ht,l,g⟩ := fair i
  have aux (k : ℕ) (hk : t+1 ≤ k) : s k (σ k i) = c x i := by
    induction k, hk using Nat.le_induction with
    | base => exact good t ht i g
    | succ k h ih =>
      by_cases a : grant k (σ k i)
      · exact good k (by omega) i a
      · rw [run k (by omega) i,if_neg a,ih]
  simpa only [i,Equiv.apply_symm_apply,Function.comp_apply] using aux m (by omega)

theorem selectedV7136Sync (k : ℕ) :
    SelectedV7135Time (60*k) = 204*k ∧
    (∀ T : ℕ, T ≤ 204*k → T ≤ SelectedV7135Time (60*k)) := by
  have e : SelectedV7135Time (60*k) = 204*k := by
    obtain ⟨j,h,t⟩ := (selectedV7135Resync (60*k)).mp (by omega)
    rw [show j = k by omega] at t
    exact t
  exact ⟨e,fun _ h => h.trans_eq e.symm⟩
end Repair

section Descent
universe u₁ u₂ u₃ u₄
variable {A : Type u₁} [Category.{u₂} A] {B : Type u₃} [Category.{u₄} B] (F : A ⥤ B)

-- Local compatibility only on generators; the lift is already functorial.
theorem selectedV7136Generators (L : B ⥤ A) (e : ∀ X, X ≅ L.obj (F.obj X))
    (G : ∀ {X Y : A}, (X ⟶ Y) → Prop)
    (gen : ∀ (P : ∀ {X Y : A}, (X ⟶ Y) → Prop),
      (∀ X, P (𝟙 X)) → (∀ {X Y : A} (f : X ⟶ Y), G f → P f) →
      (∀ {X Y Z : A} (f : X ⟶ Y) (g : Y ⟶ Z), P f → P g → P (f ≫ g)) →
      ∀ {X Y : A} (f : X ⟶ Y), P f)
    (r : ∀ {X Y : A}, (X ⟶ Y) → Dart → (L.obj (F.obj X) ⟶ L.obj (F.obj Y)))
    (glue : ∀ {X Y : A} (f : X ⟶ Y), G f → SelectedV7135Glue (r f))
    (read : ∀ {X Y : A} (f : X ⟶ Y), G f → ∃ a, r f a = L.map (F.map f))
    (test : ∀ {X Y : A} (f : X ⟶ Y), G f → ∃ b, f ≫ (e Y).hom = (e X).hom ≫ r f b) :
    SelectedV7135Local F := by
  apply (selectedV7135Retract F).2
  refine ⟨L,⟨NatIso.ofComponents e ?_⟩⟩
  have nat : ∀ {X Y : A} (f : X ⟶ Y), f ≫ (e Y).hom = (e X).hom ≫ L.map (F.map f) := by
    apply gen (fun {X Y} f => f ≫ (e Y).hom = (e X).hom ≫ L.map (F.map f))
    · intro X
      rw [F.map_id,L.map_id,Category.id_comp,Category.comp_id]
    · intro X Y f h
      obtain ⟨a,p⟩ := read f h
      obtain ⟨b,q⟩ := test f h
      rw [q,selectedV7135Global (glue f h) b a,p]
    · intro X Y Z f g h k
      rw [Category.assoc,k,← Category.assoc,h,Category.assoc,F.map_comp,L.map_comp]
  intro X Y f
  exact nat f
end Descent

#print axioms SelectedV7136Fee
#print axioms selectedV7136Local
#print axioms selectedV7136Ports
#print axioms selectedV7136Sum
#print axioms selectedV7136Universal
#print axioms SelectedV7136Joint
#print axioms SelectedV7136Road
#print axioms selectedV7136Sharp
#print axioms SelectedV7136Cyclic
#print axioms selectedV7136Opposite
#print axioms selectedV7136Trade
#print axioms selectedV7136Frames
#print axioms selectedV7136Select
#print axioms selectedV7136Relabel
#print axioms selectedV7136Repair
#print axioms selectedV7136Sync
#print axioms selectedV7136Generators

end
end KUOS.Architecture.QiC60SharedEdgeV7136
