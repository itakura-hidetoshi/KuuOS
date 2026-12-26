import KUOS.Architecture.QiC60ConcordanceV7_145

/-! Shared search certificates, polar choices and changing observations.
Copyright Hidetoshi Itakura. No exhaustive external enumeration is assumed. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7146
open KUOS.Architecture.QiC60SharedEdgeV7145
open KUOS.Architecture.QiC60SharedEdgeV7144
open KUOS.Architecture.QiC60SharedEdgeV7143
open KUOS.Architecture.QiC60SharedEdgeV7142
open KUOS.Architecture.QiC60SharedEdgeV7141
open KUOS.Architecture.QiC60SharedEdgeV7140
open KUOS.Architecture.DependentOriginationEtaV137 (spread)
open KUOS.Architecture.QiC60SharedEdgeV7139
open KUOS.Architecture.DependentOriginationEtaV155
open KUOS.Architecture.C60StrictPolarReal
open KUOS.Architecture.QiC60SharedEdgeV7138
open KUOS.Architecture.QiC60SharedEdgeV7137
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
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 180000000
noncomputable section



local notation "L₆" => Fin 6 → Bool
local notation "P₂" => Polygon × Bool
local notation "B₅" => Bool × Bool × Bool × Bool × Bool


local notation "Ex₂" => SelectedV7141Exchange
local notation "Bk₂" => SelectedV7141Back
local notation "Ch₂" => SelectedV7140Change
local notation "Op₂" => SelectedV7140Opp
local notation "W₂" => SelectedV7134Optimal


local notation "Y₆" => (Bool × Bool × Bool) × (Bool × Bool × Bool)
local notation "Port₃" => Fin 3 × Bool
local notation "Tick₃" => Fin 60
local notation "One₃" => SelectedV7142One
local notation "Score₃" => SelectedV7142Score
local notation "Ext₃" => SelectedV7142Extend
local notation "Wire₃" => SelectedV7142Wire


local notation "Par₄" => SelectedV7143Parity
local notation "Sig₄" => SelectedV7142Signed
local notation "Key₄" => SelectedV7143Key
local notation "Plan₄" => Fin 60 → (Port₃)
local notation "Line₄" => SelectedV7143Line
local notation "Best₄" => SelectedV7143Best
local notation "Pole₄" => SelectedV7141Pole


local notation "Q₄" => SelectedV7144Layout
local notation "N₄" => SelectedV7144Near
local notation "Dist₄" => SelectedV7144Dist
local notation "State₄" => (Fin 6 → Bool) × ZMod 5 × Fin 60
local notation "Act₄" => SelectedV7144Act
local notation "Eta₄" => SelectedV7140Eta
local notation "Face₅" => SelectedV7144Face

local notation "A₅" => SelectedV7145Auto
local notation "Row₅" => SelectedV7145Row
local notation "Low₅" => SelectedV7145Low
local notation "Param₅" => Fin 120 × Equiv.Perm (Fin 6) × (L₆)
local notation "Order₅" => SelectedV7144Order
local notation "Im₅" => SelectedV7145Image
local notation "Orb₅" => SelectedV7145Orbit
-- An earlier node may cover a smaller domain. No tree expansion is required.
local notation "Dom₆" => Polygon → Finset (L₆)
def SelectedV7146Node (U : Dom₆) : Prop :=
  ∀ q : Polygon → (L₆), Function.Bijective (Ext₃ q) → (∀ f, q f ∈ U f) →
    Score₃ q ≤ 56 ∧ (Score₃ q = 56 → ∃ r x, q = Im₅ r x)

theorem selectedV7146Budget (U : Dom₆) (B : Finset Edge)
    (bound : B.card < 56) (ok : ∀ e, SelectedV7145Possible U e → e ∈ B) :
    SelectedV7146Node U := by
  intro q bij mem
  refine ⟨selectedV7145Leaf U B bound.le ok q bij mem,fun eq => ?_⟩
  exfalso
  apply (not_le_of_gt bound)
  rw [← eq]
  unfold SelectedV7142Score SelectedV7142One
  rw [Finset.sum_boole,Nat.cast_id]
  apply Finset.card_le_card
  intro e he
  obtain ⟨i,t⟩ := (Finset.mem_filter.mp he).2
  apply ok e
  refine ⟨_,mem (faceAt e false),i,?_⟩
  rw [funext t]
  exact mem _

theorem selectedV7146Collision (U : Dom₆) (a b : Polygon) (ne : a ≠ b)
    (h : ∀ x ∈ U a, ∀ y ∈ U b, x = y ∨ x = Op₂ y) : SelectedV7146Node U := by
  intro q bij mem
  obtain ⟨inj,opp⟩ := (selectedV7142Complete q).mp bij
  rcases h _ (mem a) _ (mem b) with e|e
  · exact (ne (inj e)).elim
  · exact (opp a b e).elim

theorem selectedV7146Terminal (U : Dom₆) (r : Fin 9) (x : Param₅)
    (h : ∀ f, ∀ y ∈ U f, y = Im₅ r x f) : SelectedV7146Node U := by
  intro q _ m
  have e : q = Im₅ r x := funext fun f => h f _ (m f)
  exact ⟨le_of_eq ((congrArg Score₃ e).trans (selectedV7145Valid r x).2),fun _ => ⟨r,x,e⟩⟩

theorem selectedV7146DAG (D : ℕ → (Dom₆)) (root : ℕ)
    (step : ∀ n ≤ root, SelectedV7146Node (D n) ∨
      ∃ f i, ∀ b, ∃ j < n, ∀ z, SelectedV7145Split (D n) f i b z ⊆ D j z) :
    SelectedV7146Node (D root) := by
  suffices ∀ n ≤ root, SelectedV7146Node (D n) from this root le_rfl
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    rcases step n hn with h|⟨f,i,h⟩
    · exact h
    intro q bij mem
    obtain ⟨j,hj,sub⟩ := h (q f i)
    apply ih j hj (le_trans hj.le hn) q bij
    intro z
    exact sub z (Finset.mem_filter.mpr ⟨mem z,fun e => by rw [e]⟩)

open scoped Classical
set_option maxRecDepth 2048 in
theorem selectedV7146Exact (all : Finset (Polygon → (L₆))) (full : ∀ z, z ∈ all)
    (P : Finset (Param₅)) (hp : ∀ x, x ∈ P) (size : P.card = 120 * 46080)
    (root : SelectedV7146Node (fun _ => Finset.univ)) :
    (all.filter (fun q => Function.Bijective (Ext₃ q) ∧ Score₃ q = 56)).card = 23500800 := by
  apply le_antisymm _ (selectedV7145LowerCount all full)
  rw [← selectedV7145Union P hp size]
  apply Finset.card_le_card
  intro q h
  obtain ⟨_,bij,e⟩ := Finset.mem_filter.mp h
  obtain ⟨r,x,rfl⟩ := (root q bij (fun _ => Finset.mem_univ _)).2 e
  exact Finset.mem_biUnion.mpr ⟨r,Finset.mem_univ _,Finset.mem_image.mpr ⟨x,hp x,rfl⟩⟩

-- A fixed-face generator preserves each parity. An orbit partition certificate
-- need only propagate arbitrary invariant binary functions to the block sums.
def SelectedV7146Fixed (S : Finset (Fin 120)) (c : Polygon → Bool) :=
  ∀ i ∈ S, (∃ f, A₅ i f = f) → ∀ z, c (A₅ i z) = c z

theorem selectedV7146Obstruction (q : Polygon → (L₆)) (bij : Function.Bijective (Ext₃ q))
    (S : Finset (Fin 120))
    (sym : ∀ i ∈ S, ∃ (σ : Equiv.Perm (Fin 6)) (b : L₆), ∀ f, q (A₅ i f) = Sig₄ σ b (q f))
    (blocks : 20 < S.card → ∀ c, SelectedV7146Fixed S c →
      ∃ a b d : Bool, (∑ f, (c f).toNat) = 8*a.toNat + 12*b.toNat + 12*d.toNat ∨
        (∑ f, (c f).toNat) = 12*a.toNat + 20*b.toNat) :
    S.card ≤ 20 := by
  by_contra! h
  have t : SelectedV7146Fixed S (fun f => Par₄ (q f)) := by
    intro i hi fixed
    obtain ⟨σ,b,k⟩ := sym i hi
    exact selectedV7145Fixed q _ σ b k fixed
  obtain ⟨a,b,d,e⟩ := blocks h _ t
  rw [selectedV7143Balanced q bij] at e
  exact (show ∀ x y z : Bool, ¬ (16 = 8*x.toNat + 12*y.toNat + 12*z.toNat ∨
    16 = 12*x.toNat + 20*y.toNat) by decide) a b d e

theorem selectedV7146Front (r : Fin 4) (n : ℕ) (h : SelectedV7145Admissible r n) :
    58 ≤ n ∧ (n = 58 → r = 0 ∨ r = 1) ∧
    Score₃ (Q₄ (Row₅ r)) = 56 ∧ Order₅ (Row₅ r) = 4 := by
  have k : Low₅ r ≤ n := (selectedV7145Joint r).1.2 h
  have a := (show ∀ i, 58 ≤ Low₅ i ∧ (Low₅ i ≤ 58 → i = 0 ∨ i = 1) ∧
    Order₅ (Row₅ i) = 4 by decide) r
  exact ⟨le_trans a.1 k,fun e => a.2.1 (e ▸ k : Low₅ r ≤ 58),
    (selectedV7144Layouts _).2,a.2.2⟩

def SelectedV7146Ties (q : Polygon → (L₆)) : ℕ :=
  ∑ d : Dart, if SelectedV7145Radius q d 1 = SelectedV7145Radius q d 2 then 1 else 0

theorem selectedV7146Compare :
    SelectedV7145Admissible 0 58 ∧ SelectedV7145Admissible 1 58 ∧
    SelectedV7146Ties (Q₄ 2) = 32 ∧ SelectedV7146Ties (Q₄ 4) = 28 := by
  exact ⟨(selectedV7145Joint 0).1.1,(selectedV7145Joint 1).1.1,by decide +kernel,by decide +kernel⟩

theorem selectedV7146Refine (q w : Polygon → (L₆)) (d : Dart) :
    (SelectedV7145Frame q d <|> SelectedV7145Frame w d) = none ↔
      SelectedV7145Radius q d 1 = SelectedV7145Radius q d 2 ∧
      SelectedV7145Radius w d 1 = SelectedV7145Radius w d 2 := by
  rw [← selectedV7145Tie,← selectedV7145Tie]
  cases SelectedV7145Frame q d <;> simp

-- Propagate a root frame along available edges only.
theorem selectedV7146Loop {I : Type} (R : I → I → Prop) (r : I)
    (s : I → I → Equiv.Perm (Fin 6)) (p : I → Equiv.Perm (Fin 6))
    (start : p r = Equiv.refl _)
    (reach : ∀ P : I → Prop, P r → (∀ a b, R a b → p b = (p a).trans (s a b) → P a → P b) →
      ∀ a, P a) :
    (∃ f : I → Equiv.Perm (Fin 6), ∀ a b, R a b → ∀ j, s a b (f a j) = f b j) ↔
      ∀ a b, R a b → ∀ j, s a b (p a j) = p b j := by
  constructor
  · rintro ⟨f,h⟩
    have u : ∀ a, ∀ j, p a (f r j) = f a j := by
      apply reach (fun a => ∀ j, p a (f r j) = f a j)
      · intro j
        rw [start]
        rfl
      · intro a b hab e ih j
        rw [e,Equiv.trans_apply,ih,h a b hab]
    intro a b hab j
    obtain ⟨k,rfl⟩ := (f r).surjective j
    rw [u,u,h a b hab]
  · exact fun h => ⟨p,h⟩

-- Cumulative delivered progress can stall or jump. Saturation prevents overshoot.
theorem selectedV7146Service (n m : ℕ) (u v : ℕ → ℕ) (D : ℕ)
    (au : ∀ t, u t + 1 ≤ u (t+D)) (av : ∀ t, v t + 1 ≤ v (t+D)) :
    let k := SelectedV7145Epoch n m
    let t := max (960*k-n) (3264*k-m) * D
    n + min (u t) (960*k-n) = 960*k ∧ m + min (v t) (3264*k-m) = 3264*k ∧
    SelectedV7135Time (960*k) = 3264*k := by
  have g (j : ℕ) : j ≤ u (j*D) ∧ j ≤ v (j*D) := by
    induction j with
    | zero => exact ⟨Nat.zero_le _,Nat.zero_le _⟩
    | succ j ih =>
      rw [Nat.succ_mul]
      exact ⟨le_trans (Nat.succ_le_succ ih.1) (au _),le_trans (Nat.succ_le_succ ih.2) (av _)⟩
  let k := SelectedV7145Epoch n m
  obtain ⟨a,b⟩ := (selectedV7145Epoch n m).1.1
  change n ≤ 960*k at a
  change m ≤ 3264*k at b
  obtain ⟨c,d⟩ := g (max (960*k-n) (3264*k-m))
  refine ⟨?_,?_,(selectedV7145Epoch n m).2⟩ <;> omega

-- Learn a local phase origin and relative penalties from a reference observation.
def SelectedV7146Fit (r : Fin 9) (y x : State₄) : ℕ :=
  let t := x.2.2
  let ref := SelectedV7144Read r y.2.2 (SelectedV7144Plan r y.2.2)
  let z := SelectedV7144Read r t (SelectedV7144Plan r t)
  let offset := y.2.1 - (y.2.2.val : ZMod 5)
  (1 + Dist₄ y.1 ref) * Dist₄ x.1 z +
    (if x.2.1 = offset + (t.val : ZMod 5) then 0 else 1 + (SelectedV7135Road y.2.2).length) +
    (SelectedV7135Road t).length

theorem selectedV7146Settle (r : Fin 9) (x y : ℕ → (State₄)) (T : ℕ)
    (stable : ∀ n ≥ T, y n = y T)
    (step : ∀ n, x (n+1) = SelectedV7144Next (SelectedV7146Fit r (y n)) (x n)) :
    ∃ n ≤ T + SelectedV7146Fit r (y T) (x T),
      T ≤ n ∧ (∀ a, SelectedV7146Fit r (y T) (x n) ≤ SelectedV7146Fit r (y T) (Act₄ (x n) a)) ∧
      ∀ m ≥ n, x m = x n := by
  obtain ⟨j,h,l,k⟩ := selectedV7144Converge (SelectedV7146Fit r (y T)) (fun i => x (T+i))
    (fun i => by rw [← Nat.add_assoc,step,stable (T+i) (by omega)])
  refine ⟨T+j,by omega,by omega,l,?_⟩
  intro m hm
  have e := k (m-T) (by omega)
  rw [show T+(m-T) = m by omega] at e
  exact e

-- Transport a non-discrete category via the observed image. Hom types retain
-- actual witnesses. No quotient of parallel arrows is taken.
theorem selectedV7146Live {I A B : Type} (live : I → Prop)
    (U : I → Set A) (s : I → Equiv.Perm A) (p : I → A → Bool)
    (read : (A → Bool) → B)
    (spec : ∀ x y, read x = read y ↔ ∀ i : {i // live i},
      Eta₄ (U i.val) (fun a => p i.val a != x (s i.val a)) =
      Eta₄ (U i.val) (fun a => p i.val a != y (s i.val a)))
    (cover : ∀ b, ∃ i, live i ∧ (s i).symm b ∈ U i) :
    Function.Injective read := by
  intro x y e
  apply (selectedV7144Dynamic (fun i : {i // live i} => U i.val)
    (fun i => s i.val) (fun i => p i.val)).mpr _ x y ((spec x y).mp e)
  intro b
  obtain ⟨i,a,t⟩ := cover b
  exact ⟨⟨i,a⟩,t⟩

def SelectedV7146Lift {C B : Type} [Category C] (read : C → B) (h : Function.Injective read) :
    InducedCategory C (Equiv.ofInjective read h).symm ⥤ C :=
  inducedFunctor (Equiv.ofInjective read h).symm

theorem selectedV7146Reflect {C B : Type} [Category C] (read : C → B) (h : Function.Injective read)
    {x y : InducedCategory C (Equiv.ofInjective read h).symm} (f g : x ⟶ y) :
    ((SelectedV7146Lift read h).map f = (SelectedV7146Lift read h).map g ↔ f = g) ∧
    (IsIso ((SelectedV7146Lift read h).map f) ↔ IsIso f) := by
  unfold SelectedV7146Lift
  constructor
  · exact ⟨fun e => (inducedFunctor (Equiv.ofInjective read h).symm).map_injective e,
      fun e => by rw [e]⟩
  · constructor
    · intro hf
      exact isIso_of_reflects_iso f (inducedFunctor (Equiv.ofInjective read h).symm)
    · intro hf
      infer_instance

#print axioms SelectedV7146Node
#print axioms selectedV7146Budget
#print axioms selectedV7146Collision
#print axioms selectedV7146Terminal
#print axioms selectedV7146DAG
#print axioms selectedV7146Exact
#print axioms SelectedV7146Fixed
#print axioms selectedV7146Obstruction
#print axioms selectedV7146Front
#print axioms SelectedV7146Ties
#print axioms selectedV7146Compare
#print axioms selectedV7146Refine
#print axioms selectedV7146Loop
#print axioms selectedV7146Service
#print axioms SelectedV7146Fit
#print axioms selectedV7146Settle
#print axioms selectedV7146Live
#print axioms SelectedV7146Lift
#print axioms selectedV7146Reflect

end
end KUOS.Architecture.QiC60SharedEdgeV7146
