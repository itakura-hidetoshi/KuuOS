import KUOS.Architecture.QiC60KanV7_204
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Prod.Lex

/-!
Cumulative cuts on lifted simplex charts. Positive copies are compared only
after restricting the source to its support. Continuity is proved on the
full fixed grid, before any zero weights are removed.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
namespace KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7204
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7203
open KUOS.Architecture.QiC60KanV7202
open KUOS.Architecture.QiC60KanV7201
open KUOS.Architecture.QiC60KanV7200
open KUOS.Architecture.QiC60KanV7198
open KUOS.Architecture.QiC60KanV7195
open KUOS.Architecture.QiC60KanV7193
open KUOS.Architecture.QiC60KanV7181
open KUOS.Architecture.QiC60KanV7178
open KUOS.Architecture.QiC60KanV7177
open KUOS.Architecture.QiC60KanV7176
open KUOS.Architecture.QiC60KanV7173
open KUOS.Architecture.QiC60KanV7172
open KUOS.Architecture.QiC60KanV7167
open KUOS.Architecture.QiC60KanV7166
open KUOS.Architecture.QiC60KanV7159
open KUOS.Architecture.QiC60KanV7147
open KUOS.Architecture.QiC60KanV7146
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
open scoped Classical Filter
open Filter
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 5000000
noncomputable section

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
local notation "s₇" => selectedV7137Scale
local notation "D₇" => selectedV7137FiberSet
local notation "Y₈" => (ℝ → ℂ)
local notation "T₈" => (I × I)
local notation "Z₉" => {u : B₆ × Y₈ // Prod.snd u ∈ D₇ (Prod.fst u)}
local notation "o₀" => selectedV7128Base
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "Γ₈" => Path z₀ z₀
local notation "e₈" => selectedV7138Eval
local notation "d₈" => selectedV7138Winding
local notation "b₉" => selectedV7139Boundary
local notation "z₉" => selectedV7139Base
local notation "q₉" => selectedV7139Proj
local notation "N₂" => selectedV7120Nerve
local notation "S₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "D₂" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "M₂" => _root_.stdSimplex.map
local notation "L₇" => selectedV7133Line
local notation "R₇" => selectedV7143Simplex
local notation "V₅" => _root_.stdSimplex.vertex
local notation "α₈" => (⟨1/3,by constructor <;> norm_num⟩ : I)
local notation "β₈" => (⟨2/3,by constructor <;> norm_num⟩ : I)
local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "lift₄" => selectedV7136Lift
local notation "vec₄" => selectedV7137Vector
local notation "phase₄" => selectedV7137Phase
local notation "pull₄" => selectedV7120Pull
local notation "color₄" => selectedV7136Color
local notation "pt₄" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₄" => selectedV7128Two (X := X₀) (x := base177)
variable {m n d l : ℕ}
local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "TF" => selectedV7136Phase
local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)
local notation "E₇" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))

/-! Two telescoping identities, for source rows and for integer bins. -/

def pre205 (x : S₂ n) (i : J n) : ℝ := ∑ j ∈ Finset.univ.filter (· < i), x.val j

theorem selectedV7205Pre (x : S₂ n) (i : J n) :
    pre205 x i + x.val i = ∑ j ∈ Finset.univ.filter (· ≤ i), x.val j := by
  have e : Finset.univ.filter (· ≤ i) = insert i (Finset.univ.filter (· < i)) := by
    ext j
    simp only [Finset.mem_filter,Finset.mem_insert,Finset.mem_univ,true_and]
    omega
  rw [e,Finset.sum_insert (by simp),add_comm]
  rfl

theorem selectedV7205Bounds (x : S₂ n) (i : J n) :
    0 ≤ pre205 x i ∧ pre205 x i + x.val i ≤ 1 := by
  constructor
  · exact Finset.sum_nonneg fun j _ => x.property.1 j
  rw [selectedV7205Pre,← x.property.2]
  exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _) fun j _ _ => x.property.1 j

theorem selectedV7205Order (x : S₂ n) (i j : J n) (e : i < j) :
    pre205 x i + x.val i ≤ pre205 x j := by
  rw [selectedV7205Pre]
  exact Finset.sum_le_sum_of_subset_of_nonneg (fun k hk => Finset.mem_filter.mpr
    ⟨Finset.mem_univ _,lt_of_le_of_lt (Finset.mem_filter.mp hk).2 e⟩) fun k _ _ => x.property.1 k

theorem selectedV7205Segment (x : S₂ n) (F : ℝ → ℝ) (s : Finset (J n))
    (down : ∀ i ∈ s, ∀ j, j < i → j ∈ s) :
    (∑ i ∈ s, (F (pre205 x i + x.val i) - F (pre205 x i))) =
      F (∑ i ∈ s, x.val i) - F 0 := by
  induction s using Finset.strongInductionOn with
  | _ s ih =>
    by_cases ne : s.Nonempty
    · let i := s.max' ne
      have hi : i ∈ s := s.max'_mem ne
      have top (j) (e : j ∈ s) : j ≤ i := s.le_max' j e
      have low : s.erase i = Finset.univ.filter (· < i) := by
        ext j
        simp only [Finset.mem_erase,Finset.mem_filter,Finset.mem_univ,true_and]
        exact ⟨fun a => lt_of_le_of_ne (top j a.2) a.1,
          fun a => ⟨a.ne,down i hi j a⟩⟩
      have dwn : ∀ a ∈ s.erase i, ∀ b, b < a → b ∈ s.erase i := by
        rw [low]
        intro a ha b hb
        exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,hb.trans (Finset.mem_filter.mp ha).2⟩
      have g := ih (s.erase i) (Finset.erase_ssubset hi) dwn
      have v : ∑ j ∈ s.erase i, x.val j = pre205 x i := by rw [low]; rfl
      rw [← Finset.sum_erase_add _ _ hi,← Finset.sum_erase_add _ (fun j => x.val j) hi,g,v]
      abel
    rw [Finset.not_nonempty_iff_eq_empty.mp ne]
    simp

theorem selectedV7205Fiber (f : J m →o J n) (x : S₂ m) (j : J n) (F : ℝ → ℝ) :
    (∑ i ∈ Finset.univ.filter (fun i => f i = j),
      (F (pre205 x i + x.val i) - F (pre205 x i))) =
      F (pre205 (M₂ f x) j + (M₂ f x).val j) - F (pre205 (M₂ f x) j) := by
  have push (P : J n → Prop) [DecidablePred P] :
      (∑ i ∈ Finset.univ.filter P, (M₂ f x).val i) =
      ∑ i ∈ Finset.univ.filter (fun i => P (f i)), x.val i := by
    simpa [Finset.sum_filter] using
      selectedV7129Sum f x (fun i => if P i then (1 : ℝ) else 0)
  have lo := selectedV7205Segment x F (Finset.univ.filter (fun i => f i < j))
    (fun i hi k e => Finset.mem_filter.mpr ⟨Finset.mem_univ _,
      lt_of_le_of_lt (f.monotone e.le) (Finset.mem_filter.mp hi).2⟩)
  have up := selectedV7205Segment x F (Finset.univ.filter (fun i => f i ≤ j))
    (fun i hi k e => Finset.mem_filter.mpr ⟨Finset.mem_univ _,
      le_trans (f.monotone e.le) (Finset.mem_filter.mp hi).2⟩)
  rw [selectedV7205Pre,pre205,push,push]
  have d : ∀ a b c : ℝ, (a-c) - (b-c) = a-b := by intros; abel
  rw [← d _ _ (F 0),← up,← lo,Finset.sum_filter,Finset.sum_filter,Finset.sum_filter,
    ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro i _
  rcases lt_trichotomy (f i) j with h|h|h
  · rw [if_neg h.ne,if_pos h.le,if_pos h,sub_self]
  · simp [h]
  rw [if_neg h.ne',if_neg (not_le_of_gt h),if_neg (not_lt_of_ge h.le),sub_zero]

def clip205 (r : ℝ) (k : ℤ) (a : ℝ) : ℝ :=
  max 0 (a+r-k) - max 0 (a+r-((k:ℝ)+1))

def weight205 (x : S₂ n) (i : J n) (r : ℝ) (k : ℤ) : ℝ :=
  clip205 r k (pre205 x i + x.val i) - clip205 r k (pre205 x i)

theorem selectedV7205Positive (x : S₂ n) (i : J n) (r : ℝ) (k : ℤ) :
    0 ≤ weight205 x i r k := by
  have h := x.property.1 i
  simp only [weight205,clip205,max_def]
  split_ifs <;> linarith

theorem selectedV7205Slot (x : S₂ n) (i : J n) (r : ℝ) (k : ℤ)
    (h : weight205 x i r k ≠ 0) :
    Cone.slot (pre205 x i) (pre205 x i + x.val i) (fun l => (l : ℝ) - r) k := by
  have p := x.property.1 i
  have y : 0 < x.val i := lt_of_le_of_ne p (by
    intro e
    apply h
    rw [weight205,← e,add_zero,sub_self])
  have a : (k:ℝ)-r < pre205 x i+x.val i := by
    by_contra! z
    apply h
    simp only [weight205,clip205,max_def]
    split_ifs <;> linarith
  have b : pre205 x i < (k:ℝ)+1-r := by
    by_contra! z
    apply h
    simp only [weight205,clip205,max_def]
    split_ifs <;> linarith
  refine ⟨max (pre205 x i) ((k:ℝ)-r),le_max_left _ _,max_lt (by linarith) a,
    le_max_right _ _,?_⟩
  push_cast
  exact max_lt b (by linarith)

theorem selectedV7205Translate (x : S₂ n) (i : J n) (r : ℝ) (k u : ℤ) :
    weight205 x i (r+u) (k+u) = weight205 x i r k := by
  have e : clip205 (r+u) (k+u) = clip205 r k := by
    funext a
    unfold clip205
    push_cast
    rw [show a + (r + (u:ℝ)) - ((k:ℝ)+u) = a+r-k by ring,
      show a + (r + (u:ℝ)) - ((k:ℝ)+u+1) = a+r-((k:ℝ)+1) by ring]
  rw [weight205,e]
  rfl

def key205 (N : ℕ) (j : Fin (2*N+1)) : ℤ := (j.val:ℤ) - N

theorem selectedV7205Row (x : S₂ n) (i : J n) (r : ℝ) (N : ℕ) (h : |r| ≤ N) :
    (∑ j : Fin (2*N+1), weight205 x i r (key205 N j)) = x.val i := by
  let T := fun j : ℕ => max 0 (pre205 x i + x.val i + r - ((j:ℝ)-N)) -
    max 0 (pre205 x i + r - ((j:ℝ)-N))
  have step (j : Fin (2*N+1)) :
      weight205 x i r (key205 N j) = T j.val - T (j.val+1) := by
    dsimp only [weight205,clip205,key205,T]
    push_cast
    rw [show (j.val:ℝ)+1-N = (j.val:ℝ)-N+1 by ring]
    abel
  have tel (m : ℕ) : ∑ j : Fin m, (T j.val - T (j.val+1)) = T 0 - T m := by
    induction m with
    | zero => simp
    | succ m ih =>
      rw [Fin.sum_univ_castSucc]
      change (∑ j : Fin m, (T j.val - T (j.val+1))) + (T m - T (m+1)) = _
      rw [ih]
      abel
  rw [Finset.sum_congr rfl (fun j _ => step j),tel]
  obtain ⟨p,q⟩ := selectedV7205Bounds x i
  obtain ⟨a,b⟩ := abs_le.mp h
  dsimp only [T]
  push_cast
  have v := x.property.1 i
  simp only [max_def]
  split_ifs <;> linarith

theorem selectedV7205Range (x : S₂ n) (i : J n) (r : ℝ) (N : ℕ) (h : |r| ≤ N)
    (k : ℤ) (w : weight205 x i r k ≠ 0) : ∃ j, key205 N j = k := by
  obtain ⟨s,a,b,c,d⟩ := selectedV7205Slot x i r k w
  obtain ⟨v,u⟩ := selectedV7205Bounds x i
  obtain ⟨p,q⟩ := abs_le.mp h
  push_cast at d
  have lo : -(N:ℤ)-1 < k := by exact_mod_cast (show -(N:ℝ)-1 < (k:ℝ) by linarith)
  have hi : k < (N:ℤ)+1 := by exact_mod_cast (show (k:ℝ) < (N:ℝ)+1 by linarith)
  refine ⟨⟨(k+N).toNat,by omega⟩,?_⟩
  unfold key205
  dsimp only
  omega

/-! Fixed finite grid. The grid never has to vary with the evaluation point. -/

def level205 (q : D₂ n) (b : Bool) (x : S₂ n) (h : I) (i : J n) : ℝ :=
  h.val + TF q b 0 i x

def bound205 (q : D₂ n) (b : Bool) (N : ℕ) : Prop :=
  ∀ x h i, |level205 q b x h i| ≤ N

theorem selectedV7205Bound (q : D₂ n) (b : Bool) : ∃ N, bound205 q b N := by
  let F := fun z : S₂ n × I => ∑ i : J n, |level205 q b z.1 z.2 i|
  have c : Continuous F := by
    apply continuous_finset_sum
    intro i _
    exact ((continuous_subtype_val.comp continuous_snd).add
      ((TF q b 0 i).continuous.comp continuous_fst)).abs
  obtain ⟨M,u⟩ := (isCompact_range c).bddAbove
  obtain ⟨N,p⟩ := exists_nat_gt M
  refine ⟨N,fun x h i => le_trans ?_ (le_trans (u (show F (x,h) ∈ Set.range F from
    ⟨_,rfl⟩)) p.le)⟩
  exact Finset.single_le_sum (f := fun j => |level205 q b x h j|)
    (fun _ _ => abs_nonneg _) (Finset.mem_univ i)

structure Grid205 (n : ℕ) where
  d : ℕ
  row : J d →o J n
  key : J d → ℤ
  ordered : ∀ i j, i ≤ j → row i = row j → key i ≤ key j
  reflect : ∀ i j, row i < row j ∨ (row i = row j ∧ key i ≤ key j) → i ≤ j

def law205 (G : Grid205 n) (x : S₂ n) (r : J n → ℝ) (y : S₂ G.d) : Prop :=
  (M₂ G.row y = x) ∧ (∀ i, y.val i = weight205 x (G.row i) (r (G.row i)) (G.key i)) ∧
    ∀ i k, (∑ j, if G.row j = i ∧ G.key j = k then y.val j else 0) = weight205 x i (r i) k

theorem selectedV7205Grid (N n : ℕ) :
    ∃ G : Grid205 n, ∀ (x : S₂ n) (r : J n → ℝ), (∀ i, |r i| ≤ N) →
      ∃ y, law205 G x r y := by
  let A := J n ×ₗ Fin (2*N+1)
  obtain ⟨d,hd⟩ : ∃ d : ℕ, Fintype.card A = d+1 :=
    ⟨Fintype.card A - 1,Nat.sub_add_cancel (Fintype.card_pos (α := A)) |>.symm⟩
  let e := Fintype.orderIsoFinOfCardEq A hd
  let E : J d ≃ J n × Fin (2*N+1) := e.toEquiv.trans toLex.symm
  have ord (i j : J d) : i ≤ j ↔
      (E i).1 < (E j).1 ∨ ((E i).1 = (E j).1 ∧ (E i).2 ≤ (E j).2) :=
    (e.le_iff_le).symm.trans Prod.Lex.le_iff
  let R : J d →o J n := ⟨fun i => (E i).1,fun i j h =>
    ((ord i j).mp h).elim (fun a => a.le) (fun a => a.1.le)⟩
  let G : Grid205 n :=
    ⟨d,R,fun i => key205 N (E i).2,by
      intro i j h a
      have v := ((ord i j).mp h).resolve_left (not_lt_of_ge (le_of_eq a.symm))
      dsimp only [key205]
      omega,by
      intro i j h
      apply (ord i j).mpr
      rcases h with h|⟨l,k⟩
      · exact Or.inl h
      refine Or.inr ⟨l,?_⟩
      dsimp only [key205] at k
      omega⟩
  refine ⟨G,?_⟩
  intro x r h
  let W := fun i : J n => fun j => weight205 x i (r i) (key205 N j)
  let y := fun i : J d => W (E i).1 (E i).2
  have sum (H : J n → Fin (2*N+1) → ℝ) :
      (∑ j : J d, H (E j).1 (E j).2) = ∑ i, ∑ k, H i k := by
    rw [← Fintype.sum_prod_type' H]
    exact Fintype.sum_equiv E _ _ (fun _ => rfl)
  have row (i) : ∑ j, W i j = x.val i := selectedV7205Row x i _ N (h i)
  have total : ∑ i, y i = 1 :=
    (sum W).trans ((Finset.sum_congr rfl (fun i _ => row i)).trans x.property.2)
  let Y : S₂ d := ⟨y,fun i => selectedV7205Positive x _ _ _,total⟩
  refine ⟨Y,?_,fun _ => rfl,?_⟩
  · apply Subtype.ext
    funext i
    change FunOnFinite.linearMap ℝ ℝ R y i = x.val i
    rw [FunOnFinite.linearMap_apply_apply,Finset.sum_filter]
    have t := sum (fun j k => if j = i then W j k else 0)
    refine t.trans ?_
    rw [Finset.sum_eq_single i]
    · simpa using row i
    · intro j _ a
      simp [a]
    · simp
  intro i k
  have t := sum (fun j l => if j = i ∧ key205 N l = k then W j l else 0)
  refine t.trans ?_
  rw [Finset.sum_eq_single i]
  · simp only [true_and]
    by_cases z : weight205 x i (r i) k = 0
    · rw [z]
      apply Finset.sum_eq_zero
      intro j _
      split
      · rename_i a
        unfold W
        rw [a,z]
      · rfl
    obtain ⟨l,a⟩ := selectedV7205Range x i _ N (h i) k z
    rw [Finset.sum_eq_single l]
    · rw [if_pos a]
      unfold W
      rw [a]
    · intro j _ ne
      apply if_neg
      unfold key205 at a ⊢
      omega
    · simp
  · intro j _ a
    simp [a]
  · simp

def family205 (q : D₂ n) (b : Bool) (G : Grid205 n) (Y : S₂ n → I → S₂ G.d) : Prop :=
  ∀ x h, law205 G x (level205 q b x h) (Y x h)

theorem selectedV7205Family (q : D₂ n) (b : Bool) :
    ∃ (G : Grid205 n) (Y : S₂ n → I → S₂ G.d), family205 q b G Y := by
  obtain ⟨N,u⟩ := selectedV7205Bound q b
  obtain ⟨G,e⟩ := selectedV7205Grid N n
  choose Y h using fun x t => e x (level205 q b x t) (u x t)
  exact ⟨G,Y,h⟩

theorem selectedV7205Continuous {q : D₂ n} {b : Bool} {G : Grid205 n}
    {Y : S₂ n → I → S₂ G.d} (h : family205 q b G Y) :
    Continuous (fun w : S₂ n × I => Y w.1 w.2) := by
  apply Continuous.subtype_mk
  apply continuous_pi
  intro j
  have e : (fun w : S₂ n × I => (Y w.1 w.2).val j) =
      fun w => weight205 w.1 (G.row j) (level205 q b w.1 w.2 (G.row j)) (G.key j) :=
    funext fun w => (h w.1 w.2).2.1 j
  rw [e]
  have cx (i : J n) : Continuous (fun w : S₂ n × I => w.1.val i) :=
    (continuous_apply i).comp (continuous_subtype_val.comp continuous_fst)
  have cp : Continuous (fun w : S₂ n × I => pre205 w.1 (G.row j)) :=
    continuous_finset_sum _ fun i _ => cx i
  have cl : Continuous (fun w : S₂ n × I => level205 q b w.1 w.2 (G.row j)) :=
    (continuous_subtype_val.comp continuous_snd).add
      ((TF q b 0 (G.row j)).continuous.comp continuous_fst)
  have cc (F : S₂ n × I → ℝ) (c : Continuous F) :
      Continuous (fun w => clip205 (level205 q b w.1 w.2 (G.row j)) (G.key j) (F w)) :=
    (continuous_const.max ((c.add cl).sub continuous_const)).sub
      (continuous_const.max ((c.add cl).sub continuous_const))
  exact (cc _ (cp.add (cx (G.row j)))).sub (cc _ cp)


/-! Push all pieces through a monotone map, including collapsed fibers. -/

theorem selectedV7205Aggregate (f : J m →o J n) (G : Grid205 m)
    (x : S₂ m) (r : J n → ℝ) (ν : J m → ℤ) (y : S₂ G.d)
    (h : law205 G x (fun i => r (f i) + (ν i : ℝ)) y) (i : J n) (k : ℤ) :
    (∑ j, if f (G.row j) = i ∧ G.key j - ν (G.row j) = k then y.val j else 0) =
      weight205 (M₂ f x) i (r i) k := by
  refine Eq.trans ?_ (selectedV7205Fiber f x i (clip205 (r i) k))
  rw [← Finset.sum_fiberwise Finset.univ G.row,Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro a _
  rw [Finset.sum_filter]
  by_cases e : f a = i
  · rw [if_pos e]
    refine Eq.trans ?_ ((h.2.2 a (k + ν a)).trans ?_)
    · apply Finset.sum_congr rfl
      intro j _
      by_cases p : G.row j = a <;> simp [p,e,sub_eq_iff_eq_add]
    · rw [e,selectedV7205Translate]
      rfl
  rw [if_neg e]
  apply Finset.sum_eq_zero
  intro j _
  by_cases p : G.row j = a <;> simp [p,e]

theorem selectedV7205Support (y : S₂ n) :
    ∃ u : ⦋n⦌ ⟶ ⦋n⦌, M₂ u y = y ∧ (∀ i, y.val (u i) ≠ 0) ∧
      ∀ i, y.val i ≠ 0 → u i = i := by
  let s := Finset.univ.filter (fun i => y.val i ≠ 0)
  have ne : s.Nonempty := by
    by_contra e
    have z : ∑ i, y.val i = 0 := Finset.sum_eq_zero fun i hi =>
      Classical.byContradiction fun w => e ⟨i,Finset.mem_filter.mpr ⟨hi,w⟩⟩
    exact one_ne_zero (y.property.2.symm.trans z)
  obtain ⟨u,hu,v⟩ := selectedV7134Retract s ne
  have fix (i) (w : y.val i ≠ 0) := v i (Finset.mem_filter.mpr ⟨Finset.mem_univ _,w⟩)
  exact ⟨u,selectedV7134Fix u y fix,fun i => (Finset.mem_filter.mp (hu i)).2,fix⟩

theorem selectedV7205Delete (f : J m →o J n) (G : Grid205 m) (H : Grid205 n)
    (x : S₂ m) (r : J n → ℝ) (ν : J m → ℤ) (y : S₂ G.d) (v : S₂ H.d)
    (h : law205 G x (fun i => r (f i) + (ν i : ℝ)) y) (g : law205 H (M₂ f x) r v) :
    ∃ (u : ⦋G.d⦌ ⟶ ⦋G.d⦌) (p : J G.d →o J H.d), M₂ u y = y ∧ M₂ p y = v ∧
      (∀ i, H.row (p i) = f (G.row (u i))) ∧
      ∀ i, G.key (u i) = H.key (p i) + ν (G.row (u i)) := by
  obtain ⟨u,uy,live,fix⟩ := selectedV7205Support y
  have agg := selectedV7205Aggregate f G x r ν y h
  have ex (i : J G.d) : ∃ j, H.row j = f (G.row (u i)) ∧
      H.key j = G.key (u i) - ν (G.row (u i)) := by
    let a := f (G.row (u i))
    let k := G.key (u i) - ν (G.row (u i))
    by_contra miss
    have z := agg a k
    rw [← g.2.2] at z
    have zero : (∑ j, if H.row j = a ∧ H.key j = k then v.val j else 0) = 0 :=
      Finset.sum_eq_zero fun j _ => if_neg (fun e => miss ⟨j,e⟩)
    have nz := lt_of_le_of_ne (y.property.1 (u i)) (live i).symm
    apply (ne_of_gt (show 0 < (∑ j, if f (G.row j) = a ∧ G.key j - ν (G.row j) = k
        then y.val j else 0) from ?_)) (z.trans zero)
    apply Finset.sum_pos'
    · intro j _
      split
      · exact y.property.1 j
      · exact le_rfl
    exact ⟨u i,Finset.mem_univ _,by rw [if_pos (show f (G.row (u i)) = a ∧
      G.key (u i) - ν (G.row (u i)) = k from ⟨rfl,rfl⟩)]; exact nz⟩
  choose p hp using ex
  have pos (i) := (hp i).1
  have lab (i) : G.key (u i) = H.key (p i) + ν (G.row (u i)) :=
    sub_eq_iff_eq_add.mp (hp i).2.symm
  have slot (i) := selectedV7205Slot x (G.row (u i)) (r (f (G.row (u i)))) (H.key (p i))
    (by
      have w := h.2.1 (u i)
      rw [lab,selectedV7205Translate] at w
      exact fun z => live i (w.trans z))
  have mono : Monotone p := by
    apply Cone.reindex (f := ⇑f) (r := fun i => G.row (u i)) (s := ⇑H.row) (k := H.key)
      (fun _ _ e => f.monotone e) (fun _ _ e => G.row.monotone (u.toOrderHom.monotone e))
      H.reflect p pos (pre205 x) (fun i => pre205 x i + x.val i) (selectedV7205Order x)
      (fun i k => (k:ℝ) - r i) (fun _ _ _ z => sub_le_sub (Int.cast_le.mpr z) le_rfl) slot
    intro i j e a
    have b := G.ordered _ _ (u.toOrderHom.monotone e) a
    rw [lab i,lab j,a] at b
    exact le_of_add_le_add_right b
  refine ⟨u,⟨p,mono⟩,uy,?_,pos,lab⟩
  apply Subtype.ext
  funext j
  change FunOnFinite.linearMap ℝ ℝ p y.val j = v.val j
  rw [FunOnFinite.linearMap_apply_apply,Finset.sum_filter,g.2.1,← agg]
  apply Finset.sum_congr rfl
  intro i _
  by_cases z : y.val i = 0
  · simp [z]
  have w := hp i
  rw [fix i z] at w
  have eq : p i = j ↔ f (G.row i) = H.row j ∧ G.key i - ν (G.row i) = H.key j := by
    constructor
    · rintro rfl
      exact ⟨w.1.symm,w.2.symm⟩
    intro a
    have e := w.1.trans a.1
    have k := w.2.trans a.2
    exact le_antisymm (H.reflect _ _ (.inr ⟨e,k.le⟩)) (H.reflect _ _ (.inr ⟨e.symm,k.ge⟩))
  simp only [eq]

/-! Transport the real chart to the actual nerve. -/

def bit205 (b : Bool) : ℤ := if b then 1 else 0

theorem selectedV7205Bit (q : D₂ n) (b : Bool) (i : J n) :
    bit205 (color₄ q b i) = Cone.color (read204 q) (bit205 b) i := by
  by_cases e : q.val.1 0 i % 2 = 0 <;> cases b <;>
    simp [bit205,selectedV7136Color,selectedV7129Color,selectedV7120Parity,
      Cone.color,read204,e] <;> omega

theorem selectedV7205Face (q : D₂ n) (b : Bool) (i j k : J n) :
    Cone.z (read204 q) (bit205 b) i j k = selectedV7136Face q b i j k := by
  rw [Cone.z,← selectedV7205Bit,selectedV7136Face]
  cases color₄ q b i <;> rfl

theorem selectedV7205Level (f : J m →o J n) (q : D₂ n) (b : Bool)
    (x : S₂ m) (a c : I) (N : ℤ)
    (e : c.val = a.val + TF q b 0 (f 0) (M₂ f x) + N) :
    level205 (pull₄ f q) (color₄ q b (f 0)) x c =
      fun i => level205 q b (M₂ f x) a (f i) + (Cone.shift (read204 q) (bit205 b) f N i : ℝ) := by
  funext i
  rw [level205,level205,selectedV7136Pull,Cone.shift,selectedV7205Face,Int.cast_add,e]
  have h := selectedV7136Defect q b 0 (f 0) (f i) (Fin.zero_le _)
    (f.monotone (Fin.zero_le _)) (M₂ f x)
  linarith

def view205 (q : D₂ n) (b : Bool) (s : J d →o J n) (k : J d → ℤ) (y : S₂ d) (t : I) : X₀ :=
  R₇ N₂ (cone204 q (bit205 b) s k) (L₇ (M₂ (shift193 d) y) (V₅ 0) t)

theorem selectedV7205View (f : J m →o J n) (q : D₂ n) (b : Bool)
    (r : J l →o J m) (s : J d →o J n) (p : J l →o J d) (N : ℤ)
    (k : J d → ℤ) (w : J l → ℤ) (pos : ∀ i, s (p i) = f (r i))
    (lab : ∀ i, w i = k (p i) + Cone.shift (read204 q) (bit205 b) f N (r i))
    (y : S₂ l) (t : I) :
    view205 (pull₄ f q) (color₄ q b (f 0)) r w y t = view205 q b s k (M₂ p y) t := by
  have plus : Monotone (Cone.apexMap p) := by
    intro i j h
    cases i using Fin.cases <;> cases j using Fin.cases
    · exact Fin.zero_le _
    · exact Fin.zero_le _
    · exact False.elim (Nat.not_succ_le_zero _ h)
    · exact Fin.succ_le_succ_iff.mpr (p.monotone (Fin.succ_le_succ_iff.mp h))
  let a : ⦋l+1⦌ ⟶ ⦋d+1⦌ := SimplexCategory.Hom.mk ⟨Cone.apexMap p,plus⟩
  have e : cone204 (pull₄ f q) (bit205 (color₄ q b (f 0))) r w =
      (N₂).map a.op (cone204 q (bit205 b) s k) := by
    rw [selectedV7205Bit]
    have z := Cone.naturality (selectedV7204Read q) (bit205 b) (f := ⇑f) (r := ⇑r)
      (s := ⇑s) (p := ⇑p) (fun _ _ h => f.monotone h) (fun _ _ h => r.monotone h)
      (fun _ _ h => s.monotone h) (fun _ _ h => p.monotone h) N k w pos lab
    exact Subtype.ext (congrArg (fun X : Cone.Data (l+1) => (X.e,X.a)) z)
  unfold view205
  rw [e,selectedV7143Unit,selectedV7147Affine,_root_.stdSimplex.map_vertex,
    _root_.stdSimplex.map_comp_apply,_root_.stdSimplex.map_comp_apply]
  rfl

theorem selectedV7205Origin (q : D₂ n) (b : Bool) : color₄ q b 0 = b := by
  simp [selectedV7136Color,selectedV7129Color,selectedV7120Parity,q.property.1 0 0 le_rfl]

theorem selectedV7205Restrict (q : D₂ n) (b : Bool) (G : Grid205 n)
    (u : ⦋G.d⦌ ⟶ ⦋G.d⦌) (y : S₂ G.d) (t : I) :
    view205 q b (G.row.comp u.toOrderHom) (fun i => G.key (u i)) y t =
      view205 q b G.row G.key (M₂ u y) t := by
  have h := selectedV7205View (OrderHom.id (J n)) q b (G.row.comp u.toOrderHom)
    G.row u.toOrderHom 0 G.key (fun i => G.key (u i)) (fun i => rfl) (by
      intro i
      rw [Cone.shift,selectedV7205Face,selectedV7136Thin _ _ _ _ _ (Or.inl le_rfl),
        add_zero,add_zero]
      rfl) y t
  change view205 q (color₄ q b 0) _ _ y t = _ at h
  rwa [selectedV7205Origin] at h

theorem selectedV7205Compare (f : J m →o J n) (q : D₂ n) (b : Bool)
    (x : S₂ m) (a c : I) (N : ℤ)
    (e : c.val = a.val + TF q b 0 (f 0) (M₂ f x) + N)
    (G : Grid205 m) (H : Grid205 n) (y : S₂ G.d) (v : S₂ H.d)
    (h : law205 G x (level205 (pull₄ f q) (color₄ q b (f 0)) x c) y)
    (g : law205 H (M₂ f x) (level205 q b (M₂ f x) a) v) (t : I) :
    view205 (pull₄ f q) (color₄ q b (f 0)) G.row G.key y t =
      view205 q b H.row H.key v t := by
  rw [selectedV7205Level f q b x a c N e] at h
  obtain ⟨u,p,uy,pv,pos,lab⟩ := selectedV7205Delete f G H x (level205 q b (M₂ f x) a)
    (Cone.shift (read204 q) (bit205 b) f N) y v h g
  have z := selectedV7205View f q b (G.row.comp u.toOrderHom) H.row p N H.key
    (fun i => G.key (u i)) pos lab y t
  rwa [selectedV7205Restrict,uy,pv] at z

#print axioms selectedV7205Pre
#print axioms selectedV7205Bounds
#print axioms selectedV7205Order
#print axioms selectedV7205Segment
#print axioms selectedV7205Fiber
#print axioms selectedV7205Positive
#print axioms selectedV7205Slot
#print axioms selectedV7205Translate
#print axioms selectedV7205Row
#print axioms selectedV7205Range
#print axioms selectedV7205Bound
#print axioms selectedV7205Grid
#print axioms selectedV7205Family
#print axioms selectedV7205Continuous
#print axioms selectedV7205Aggregate
#print axioms selectedV7205Support
#print axioms selectedV7205Delete
#print axioms selectedV7205Bit
#print axioms selectedV7205Face
#print axioms selectedV7205Level
#print axioms selectedV7205View
#print axioms selectedV7205Origin
#print axioms selectedV7205Restrict
#print axioms selectedV7205Compare
end
end KUOS.Architecture.QiC60KanV7205
