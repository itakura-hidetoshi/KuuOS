import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_194
import KUOS.Architecture.DependentOriginationEtaV139

/-! Intrinsic collision windows, finite pivot budgets and persistent exclusions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7195
open KUOS.Architecture.QiC60KanV7194
open KUOS.Architecture.QiC60KanV7193
open KUOS.Architecture.QiC60KanV7192
open KUOS.Architecture.QiC60KanV7191
open KUOS.Architecture.QiC60KanV7190
open KUOS.Architecture.QiC60KanV7189
open KUOS.Architecture.QiC60KanV7188
open KUOS.Architecture.QiC60KanV7187
open KUOS.Architecture.QiC60KanV7186
open KUOS.Architecture.QiC60KanV7185
open KUOS.Architecture.QiC60KanV7184
open KUOS.Architecture.QiC60KanV7183
open KUOS.Architecture.QiC60KanV7182
open KUOS.Architecture.QiC60KanV7181
open KUOS.Architecture.QiC60KanV7180
open KUOS.Architecture.QiC60KanV7179
open KUOS.Architecture.MandalaInclusionV1
open KUOS.Architecture.QiC60KanV7178
open KUOS.Architecture.QiC60KanV7177
open KUOS.Architecture.QiC60KanV7176
open KUOS.Architecture.QiC60KanV7175
open KUOS.Architecture.QiC60KanV7174
open KUOS.Architecture.QiC60KanV7173
open KUOS.Architecture.QiC60KanV7172
open KUOS.Architecture.QiC60KanV7171
open KUOS.Architecture.QiC60KanV7170
open KUOS.Architecture.QiC60KanV7169
open KUOS.Architecture.QiC60KanV7168
open KUOS.Architecture.QiC60KanV7167
open KUOS.Architecture.QiC60KanV7166
open KUOS.Architecture.QiC60KanV7165
open KUOS.Architecture.QiC60KanV7164
open KUOS.Architecture.QiC60KanV7163
open KUOS.Architecture.QiC60KanV7162
open KUOS.Architecture.QiC60KanV7161
open KUOS.Architecture.QiC60KanV7160
open KUOS.Architecture.QiC60KanV7159
open KUOS.Architecture.QiC60KanV7158
open KUOS.Architecture.QiC60KanV7157
open KUOS.Architecture.QiC60KanV7156
open KUOS.Architecture.QiC60KanV7155
open KUOS.Architecture.QiC60KanV7154
open KUOS.Architecture.QiC60KanV7153
open KUOS.Architecture.QiC60KanV7152
open KUOS.Architecture.QiC60KanV7151
open KUOS.Architecture.QiC60KanV7150
open KUOS.Architecture.QiC60KanV7149
open KUOS.Architecture.QiC60KanV7148
open KUOS.Architecture.QiC60KanV7147
open KUOS.Architecture.QiC60KanV7146
open KUOS.Architecture.QiC60KanV7145
open KUOS.Architecture.QiC60KanV7144
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7142
open KUOS.Architecture.QiC60KanV7141
open KUOS.Architecture.QiC60KanV7125
open KUOS.Architecture.QiC60KanV7140
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7135
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7121
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve

local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)

local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}

local notation "s₇" => selectedV7137Scale
local notation "D₇" => selectedV7137FiberSet
local notation "E₇" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))
local notation "Y₈" => (ℝ → ℂ)
local notation "T₈" => (I × I)

local notation "Z₉" => {u : B₆ × Y₈ // Prod.snd u ∈ D₇ (Prod.fst u)}

local notation "o₀" => selectedV7128Base
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "w₀" => selectedV7130Sphere
local notation "Γ₈" => Path z₀ z₀
local notation "e₈" => selectedV7138Eval
local notation "d₈" => selectedV7138Winding
local notation "b₉" => selectedV7139Boundary
local notation "z₉" => selectedV7139Base
local notation "q₉" => selectedV7139Proj

open CategoryTheory.Limits
local notation "N₂" => selectedV7120Nerve
local notation "S₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "D₂" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "A₂" => selectedV7133Cell
local notation "M₂" => _root_.stdSimplex.map
local notation "R₂" => SelectedV7134Rim

local notation "j₇" => { j : Fin 2 // j ≠ i₀ }
local notation "Sph₃" => selectedV7124Sphere

local notation "L₇" => selectedV7133Line
local notation "R₇" => selectedV7143Simplex

variable {K : SSet.{0}}

local notation "P₅" => selectedV7150Product
local notation "D₈" => selectedV7148Disk
local notation "V₅" => _root_.stdSimplex.vertex
local notation "δ₅" => SimplexCategory.δ
local notation "Q₅" => selectedV7137Square
local notation "F₅" => selectedV7128Face
local notation "J₅" => stdSimplexHomeomorphUnitInterval

local notation "Gap" => SelectedV7144Gap
local notation "Tri" => (fun s : Finset I => (SelectedV7150Band s × SelectedV7150Band s) × Bool)
local notation "A₅" => selectedV7150Map

local notation "s₀" => selectedV7128Shift (X := X₀) o₀
local notation "cl₈" => selectedV7128Class
local notation "ρ₇" => selectedV7157Residual
open scoped Classical Filter

local notation "P₇" => selectedV7157Prefix

local notation "C₉" => selectedV7159Class

local notation "W₉" => selectedV7159Piece
local notation "L₉" => selectedV7159Level
local notation "Pair₉" => selectedV7159Pair

local notation "T₀" => selectedV7160Tail

local notation "J₁" => selectedV7161Jump

local notation "α₈" => (⟨1/3,by constructor <;> norm_num⟩ : I)
local notation "β₈" => (⟨2/3,by constructor <;> norm_num⟩ : I)


open KUOS.Architecture.DependentOriginationEtaV139

open KUOS.Architecture.DependentOriginationEtaV135 (Link)
local notation "R₁" => selectedV7161Panel
local notation "Sides₁" => selectedV7161Sides

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app



variable {δ ε : Γ₈} (P : Plan178 δ ε)
local notation "Triple" => (fun j => S₂ (P.dim j) × S₂ (P.dim j) × S₂ (P.dim j))
local notation "times" => ({α₈,β₈} : Set I)



open KUOS.Architecture.MandalaInclusionV1

open Filter

theorem selectedV7195Orbit (x : T₈) (u v : fibre182 P Set.univ x) :
    (¬ ∃ g ∈ group182 P Set.univ x, g u = v) ↔
      ∃ b, ∃ t ∈ times, read182 P Set.univ x u b t ≠ read182 P Set.univ x v b t := by
  rw [selectedV7182Orbit]
  constructor
  · intro n
    by_contra h
    push Not at h
    apply n
    intro b
    have l := h b α₈ (by simp)
    have r := h b β₈ (by simp)
    unfold read182 value181 at l r ⊢
    exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr ⟨l,r⟩
  rintro ⟨b,t,_,e⟩ g
  exact e (g b t)

def out195 (i : Fin P.size) (b : Bool) (t : I) (u : Triple i) :=
  R₇ N₂ (P.cell i) (value181 P i b t u)

theorem selectedV7195Open (i j : Fin P.size) (b : Bool) (t : I) :
    IsOpen (setOf fun w : (T₈ × Triple i) × (T₈ × Triple j) =>
      out195 P i b t w.1.2 ≠ out195 P j b t w.2.2) := by
  let F : C(Triple j,X₀) :=
    ⟨out195 P j b t,(R₇ N₂ (P.cell j)).continuous.comp (selectedV7181Value P j b t)⟩
  have c := selectedV7167Graph (K := N₂) F (P.cell i)
  have a : Continuous (fun w : (T₈ × Triple i) × (T₈ × Triple j) =>
      (w.2.2,value181 P i b t w.1.2)) :=
    continuous_snd.snd.prodMk ((selectedV7181Value P i b t).comp continuous_fst.snd)
  exact (c.preimage a).isOpen_compl

theorem selectedV7195Expand (δ ε : Γ₈) :
    ∃ B : Plan178 δ ε, ∀ j, 0 < B.dim j := by
  obtain ⟨A,_⟩ := selectedV7178Plan δ ε (fun _ => 0)
  choose w h _ using fun i => selectedV7193Lift (A.cell i) 0
  let f : ∀ i : Fin A.size, S₂ (A.dim i) → S₂ (A.dim i+1) := fun i => M₂ (shift193 (A.dim i))
  refine ⟨⟨A.size,fun i => A.dim i+1,w,A.idx,fun i y => f i (A.left i y),
    fun i y => f i (A.right i y),fun i y => f i (A.pivot i y),?_,?_⟩,
    fun _ => Nat.zero_lt_succ _⟩
  · intro i y e
    obtain ⟨l,r⟩ := A.ends i y e
    exact ⟨(selectedV7193Move _ _ _ (h i) (A.left i y)).1.trans l,
      (selectedV7193Move _ _ _ (h i) (A.right i y)).1.trans r⟩
  intro i y e m
  obtain ⟨l,r⟩ := A.rim i y e m
  exact ⟨congrArg (f i) l,congrArg (f i) r⟩

theorem selectedV7195Segment (d : ℕ) (h : 0 < d) :
    ∃ p : ℕ → S₂ d, Function.Injective p := by
  let r (i : ℕ) : I := ⟨1 / ((i:ℝ) + 2),by
    constructor
    · positivity
    apply (div_le_iff₀ (by positivity : 0 < (i:ℝ) + 2)).mpr
    linarith [Nat.cast_nonneg (α := ℝ) i]⟩
  let a : Fin (d+1) := ⟨1,Nat.succ_lt_succ h⟩
  have n : a ≠ 0 := fun e => Nat.one_ne_zero (congrArg Fin.val e)
  let p := fun i => L₇ (V₅ (0 : Fin (d+1))) (V₅ a) (r i)
  have read (i : ℕ) : (p i).val a = (r i).val := by
    change (1-(r i).val) * (V₅ 0 : S₂ d).val a + (r i).val * (V₅ a : S₂ d).val a = _
    simp [n]
  refine ⟨p,?_⟩
  intro i j e
  have k := (read i).symm.trans ((congrArg (fun z : S₂ d => z.val a) e).trans (read j))
  change (1:ℝ) / ((i:ℝ) + 2) = 1 / ((j:ℝ) + 2) at k
  rw [one_div,one_div,inv_inj] at k
  have l : (i:ℝ) = (j:ℝ) := add_right_cancel k
  exact_mod_cast l

abbrev Pivots195 := ∀ j : Fin P.size, ℕ → S₂ (P.dim j)

def pick195 (a : Pivots195 P) (n : ℕ) : Space194 P :=
  (P.idx,fun j y => (P.left j y,P.right j y,if y ∈ b₉ then P.pivot j y else a j n))

theorem selectedV7195Valid (a : Pivots195 P) (n : ℕ) : pick195 P a n ∈ valid194 P := by
  intro j y e
  refine ⟨P.ends j y e,?_⟩
  intro m
  change P.left j y = (if y ∈ b₉ then P.pivot j y else a j n) ∧
    P.right j y = (if y ∈ b₉ then P.pivot j y else a j n)
  rw [if_pos m]
  exact P.rim j y e m

theorem selectedV7195Rim (a : Pivots195 P) (n : ℕ) (i : Fin P.size) (y : T₈)
    (e : P.idx y = i) (m : y ∈ b₉) (b : Bool) (t : I) :
    out195 P i b t ((pick195 P a n).2 i y) = o₀ := by
  obtain ⟨l,r⟩ := P.rim i y e m
  have z := (P.ends i y e).1.trans (selectedV7146Rim δ y m)
  rw [l] at z
  change R₇ N₂ (P.cell i) (L₇ (if b then P.left i y else P.right i y)
    (if y ∈ b₉ then P.pivot i y else a i n) t) = o₀
  rw [if_pos m,l,r,ite_self,selectedV7147Fixed]
  exact z

variable (a : Pivots195 P) (k : ℕ)

def cut195 (i : Fin P.size) (u : Triple i) (b : Bool) (t : I) : Set (T₈ × Triple i) :=
  {p | (out195 P i b t u ≠ o₀ → out195 P i b t p.2 ≠ o₀) ∧
    p.2.2.2 ∉ ((Finset.range (k+1)).image (a i)).erase u.2.2}

theorem selectedV7195Cut (i : Fin P.size) (u : Triple i) (b : Bool) (t : I) :
    IsOpen (cut195 P a k i u b t) := by
  have c : Continuous (fun p : T₈ × Triple i => out195 P i b t p.2) :=
    ((R₇ N₂ (P.cell i)).continuous.comp (selectedV7181Value P i b t)).comp continuous_snd
  have o : IsOpen (setOf fun p : T₈ × Triple i =>
      out195 P i b t u ≠ o₀ → out195 P i b t p.2 ≠ o₀) := by
    by_cases h : out195 P i b t u ≠ o₀
    · have eq : (setOf fun p : T₈ × Triple i =>
          out195 P i b t u ≠ o₀ → out195 P i b t p.2 ≠ o₀) =
          (fun p : T₈ × Triple i => out195 P i b t p.2) ⁻¹' ({o₀} : Set X₀)ᶜ := by
        ext p
        exact ⟨fun e => e h,fun e _ => e⟩
      rw [eq]
      exact (selectedV7193Single o₀).isOpen_compl.preimage c
    simp [h]
  let S := ((Finset.range (k+1)).image (a i)).erase u.2.2
  exact o.inter (S.finite_toSet.isClosed.isOpen_compl.preimage
    (show Continuous (fun p : T₈ × Triple i => p.2.2.2) from continuous_snd.snd.snd))

theorem selectedV7195Force (i : Fin P.size) (u : Triple i) (b : Bool) (t : I)
    (h : out195 P i b t u ≠ o₀) (n : ℕ) (l : n ≤ k) (y : T₈)
    (m : pick195 P a n ∈ hit194 P i (cut195 P a k i u b t) y) :
    a i n = u.2.2 := by
  by_cases e : y ∈ b₉
  · exact False.elim (m.2.1 h (selectedV7195Rim P a n i y m.1 e b t))
  by_contra d
  apply m.2.2
  change (if y ∈ b₉ then P.pivot i y else a i n) ∈ _
  rw [if_neg e]
  exact Finset.mem_erase.mpr ⟨d,Finset.mem_image.mpr
    ⟨n,Finset.mem_range.mpr (Nat.lt_succ_of_le l),rfl⟩⟩

def rules195 : Set (Rule194 P) :=
  {r | ∃ n : ℕ, ∀ m ≤ k, m ≠ n → ∀ y z, pick195 P a m ∈ safe194 P r y z}

theorem selectedV7195Box {X Y : Type} [TopologicalSpace X] [TopologicalSpace Y]
    {S : Set (X × Y)} (o : IsOpen S) (x : X) (y : Y) (h : (x,y) ∈ S) :
    ∃ U V, IsOpen U ∧ IsOpen V ∧ x ∈ U ∧ y ∈ V ∧ U ×ˢ V ⊆ S := by
  exact isOpen_prod_iff.mp o x y h

theorem selectedV7195One (h : ∀ i, Function.Injective (a i)) (b : Bool) (t : I)
    (i : Fin P.size) (u : Triple i) (e : out195 P i b t u ≠ o₀) :
      ∃ n : ℕ, ∀ m ≤ k, m ≠ n → ∀ y, pick195 P a m ∉ hit194 P i (cut195 P a k i u b t) y := by
    by_cases c : ∃ n, a i n = u.2.2
    · obtain ⟨n,p⟩ := c
      exact ⟨n,fun m r z y q => z (h _ ((selectedV7195Force P a k i u b t e m r y q).trans p.symm))⟩
    exact ⟨0,fun m r _ y q => c ⟨m,selectedV7195Force P a k i u b t e m r y q⟩⟩

theorem selectedV7195Self (x : T₈) (i : Fin P.size) (u : Triple i) (b : Bool) (t : I) :
    (x,u) ∈ cut195 P a k i u b t := by
  refine ⟨fun e => e,?_⟩
  intro bad
  exact (Finset.mem_erase.mp bad).1 rfl

theorem selectedV7195Protect (r : Rule194 P)
    (h : (∃ n : ℕ, ∀ m ≤ k, m ≠ n → ∀ y, pick195 P a m ∉ hit194 P r.i r.U y) ∨
      (∃ n : ℕ, ∀ m ≤ k, m ≠ n → ∀ y, pick195 P a m ∉ hit194 P r.j r.V y)) :
    r ∈ rules195 P a k := by
  rcases h with ⟨n,f⟩ | ⟨n,f⟩
  · refine ⟨n,?_⟩
    intro m l d y z bad
    exact f m l d y bad.1
  refine ⟨n,?_⟩
  intro m l d y z bad
  exact f m l d z bad.2

theorem selectedV7195Either {X : Type} {u v : X} (o : X) (h : u ≠ v) :
    u ≠ o ∨ v ≠ o := by
  by_cases q : u = o
  · exact Or.inr (fun e => h (q.trans e.symm))
  exact Or.inl q

theorem selectedV7195Rules (h : ∀ i, Function.Injective (a i)) :
    screens194 P (rules195 P a k) := by
  intro x i j u v b t _ d
  refine ⟨_,_,selectedV7195Cut P a k i u b t,selectedV7195Cut P a k j v b t,
    selectedV7195Self P a k x i u b t,selectedV7195Self P a k x j v b t,?_⟩
  apply selectedV7195Protect
  rcases selectedV7195Either o₀ d with e | e
  · exact Or.inl (selectedV7195One P a k h b t i u e)
  exact Or.inr (selectedV7195One P a k h b t j v e)

def bounded195 (D : Set (Rule194 P)) : Prop :=
  ∀ L : Finset (↥D), L.card ≤ k →
    ∃ p ∈ valid194 P, ∀ r ∈ L, ∀ y z, p ∈ safe194 P r.val y z

theorem selectedV7195Budget :
    bounded195 P k (rules195 P a k) := by
  intro L l
  choose n f using fun r : ↥(rules195 P a k) => r.property
  have b : (L.image n).card < (Finset.range (k+1)).card := by
    rw [Finset.card_range]
    exact Nat.lt_succ_of_le (Finset.card_image_le.trans l)
  obtain ⟨m,g,d⟩ := Finset.exists_mem_notMem_of_card_lt_card b
  refine ⟨pick195 P a m,selectedV7195Valid P a m,?_⟩
  intro r e
  exact f r m (Nat.le_of_lt_succ (Finset.mem_range.mp g))
    (fun t => d (Finset.mem_image.mpr ⟨r,e,t.symm⟩))

def tower195 (P : Plan178 δ ε) : Prop :=
  ∃ D : ℕ → Set (Rule194 P), ∀ k, screens194 P (D k) ∧ bounded195 P k (D k)

theorem selectedV7195Tower (δ ε : Γ₈) :
    ∃ B : Plan178 δ ε, tower195 B := by
  obtain ⟨B,h⟩ := selectedV7195Expand δ ε
  choose p j using fun i => selectedV7195Segment (B.dim i) (h i)
  exact ⟨B,fun k => rules195 B p k,fun k =>
    ⟨selectedV7195Rules B p k j,selectedV7195Budget B p k⟩⟩

theorem selectedV7195Tracks (γ : Γ₈) :
    ∃ (v w : Γ₈) (B : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ tower195 B := by
  obtain ⟨v,h⟩ := selectedV7172Exists γ.symm
  obtain ⟨w,l⟩ := selectedV7172Exists (sq172 γ).symm
  obtain ⟨B,b⟩ := selectedV7195Tower (normalized173 v) (normalized173 w)
  exact ⟨v,w,B,h,l,b⟩

def lasting195 (D : ℕ → Set (Rule194 P)) : Set (Rule194 P) :=
  {r | ∀ᶠ n in atTop, r ∈ D n}

theorem selectedV7195Limit (D : ℕ → Set (Rule194 P))
    (b : ∀ n, bounded195 P n (D n)) : finite194 P (lasting195 P D) := by
  intro L F
  have h : ∀ᶠ n in atTop, ∀ r : ↥L, r.val.val ∈ D n :=
    eventually_all.mpr fun r => r.val.property
  obtain ⟨n,g,l⟩ := (h.and (eventually_ge_atTop L.card)).exists
  let f : ↥L → ↥(D n) := fun r => ⟨r.val.val,g r⟩
  have m : (Finset.univ.image f).card ≤ n := by
    refine Finset.card_image_le.trans ?_
    simpa using l
  obtain ⟨p,v,t⟩ := b n _ m
  refine ⟨p,v,?_⟩
  intro r e y _ z _
  exact t (f ⟨r,e⟩) (Finset.mem_image.mpr ⟨⟨r,e⟩,Finset.mem_univ _,rfl⟩) y z

def persist195 (δ ε : Γ₈) : Prop :=
  ∃ (B : Plan178 δ ε) (D : ℕ → Set (Rule194 B)),
    (∀ n, bounded195 B n (D n)) ∧ screens194 B (lasting195 B D)

theorem selectedV7195Persist : persist195 δ ε ↔ local192 δ ε := by
  constructor
  · rintro ⟨B,D,h,c⟩
    exact selectedV7194Descent.mp ⟨B,_,c,selectedV7195Limit B D h⟩
  intro h
  obtain ⟨B,D,c,f⟩ := selectedV7194Descent.mpr h
  obtain ⟨p,v,l⟩ := selectedV7194Limit B D f
  refine ⟨B,fun _ => D,fun _ _ _ => ⟨p,v,fun r _ => l r.val r.property⟩,?_⟩
  have e : lasting195 B (fun _ => D) = D := by
    ext r
    exact ⟨fun a => a.exists.choose_spec,fun a => Eventually.of_forall fun _ => a⟩
  rw [e]
  exact c

theorem selectedV7195Panels (h : persist195 δ ε) :
    ∃ B : Plan178 δ ε, good178 B ∧ ∀ x : T₈,
      (∀ u v : fibre182 B Set.univ x, ∃ g ∈ group182 B Set.univ x, g u = v) ∧
      ∀ p : Panels (fun _ => fibre182 B Set.univ x),
        ∃! w : Link → Bool → I → X₀, panelsOf (A := fun _ => Bool → I → X₀) w =
          (fun f c k => read182 B Set.univ x (p f c k)) :=
  selectedV7192Descent (selectedV7195Persist.mp h)

def tracks195 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ → ∃ v w : Γ₈, track172 γ.symm v ∧
    track172 (sq172 γ).symm w ∧ persist195 (normalized173 v) (normalized173 w)

theorem selectedV7195Cover : tracks195 ↔ tracks194 := by
  unfold tracks195 tracks194
  simp only [selectedV7195Persist,selectedV7194Descent]

theorem selectedV7195Kernel (h : tracks195) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) ∧ Function.Bijective a₀ :=
  selectedV7194Kernel (selectedV7195Cover.mp h)

def obstruction195 (δ ε : Γ₈) : Prop :=
  ∃ (B : Plan178 δ ε) (D : ℕ → Set (Rule194 B)),
    ¬ screens194 B (lasting195 B D) ∧ ∀ n, screens194 B (D n) ∧ bounded195 B n (D n) ∧
      ∃ (L : Finset (↥(D n))) (F : Finset T₈), n < L.card ∧
        ∀ p ∈ valid194 B, ∃ r ∈ L, ∃ y ∈ F, ∃ z ∈ F, p ∉ safe194 B r.val y z

theorem selectedV7195Escape (e : ¬ local192 δ ε) : obstruction195 δ ε := by
  obtain ⟨B,D,h⟩ := selectedV7195Tower δ ε
  refine ⟨B,D,fun c => e (selectedV7195Persist.mp ⟨B,D,fun n => (h n).2,c⟩),?_⟩
  intro n
  obtain ⟨L,F,r⟩ := selectedV7194Refute B e (D n) (h n).1
  refine ⟨(h n).1,(h n).2,L,F,?_,r⟩
  by_contra! l
  obtain ⟨p,v,a⟩ := (h n).2 L l
  obtain ⟨i,m,y,_,z,_,k⟩ := r p v
  exact k (a i m y z)

theorem selectedV7195NoGo : obstruction195 (w₀ 0) (w₀ 1) :=
  selectedV7195Escape selectedV7193NoGo.2

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7195Milnor (y : G₀) :
    (∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s) ∨
    ∃ γ : Γ₈, C₉ γ = defect183 y ∧ SelectedV7139Closed γ ∧
      ∀ v w : Γ₈, track172 γ.symm v → track172 (sq172 γ).symm w →
        obstruction195 (normalized173 v) (normalized173 w) := by
  rcases selectedV7194Milnor y with g|⟨γ,e,c,h⟩
  · exact Or.inl g
  refine Or.inr ⟨γ,e,c,?_⟩
  intro v w l r
  apply selectedV7195Escape
  intro a
  obtain ⟨B,D,s,f⟩ := selectedV7194Descent.mpr a
  exact h v w l r B D s f

section Orient
variable {J : Type} (R : J → Rule194 P)

def avoid195 (r : Rule194 P) (b : Bool) (y : T₈) (p : Space194 P) : Prop :=
  if b then p ∉ hit194 P r.i r.U y else p ∉ hit194 P r.j r.V y

def live195 (s : J → Bool) (y : T₈) : Prop :=
  ∃ p ∈ valid194 P, ∀ j, avoid195 P (R j) (s j) y p

theorem selectedV7195Split (F : Set T₈) :
    (∃ p ∈ valid194 P, ∀ j, ∀ y ∈ F, ∀ z ∈ F, p ∈ safe194 P (R j) y z) ↔
      ∃ s : J → Bool, ∀ y ∈ F, live195 P R s y := by
  constructor
  · rintro ⟨p,v,h⟩
    let s := fun j => decide (∀ y ∈ F, p ∉ hit194 P (R j).i (R j).U y)
    refine ⟨s,fun y l => ⟨p,v,?_⟩⟩
    intro j
    unfold avoid195 s
    split
    · rename_i e
      exact of_decide_eq_true e y l
    rename_i e
    intro b
    exact e (decide_eq_true (fun z m a => h j z m y l ⟨a,b⟩))
  rintro ⟨s,h⟩
  have a (y : T₈) : ∃ p ∈ valid194 P, y ∈ F → ∀ j, avoid195 P (R j) (s j) y p := by
    by_cases l : y ∈ F
    · obtain ⟨p,v,b⟩ := h y l
      exact ⟨p,v,fun _ => b⟩
    exact ⟨_,selectedV7194Start P,fun e => (l e).elim⟩
  choose p v b using a
  let u : Space194 P := (fun y => (p y).1 y,fun i y => (p y).2 i y)
  refine ⟨u,fun i y e => v y i y e,?_⟩
  intro j y l z m k
  by_cases d : s j = true
  · have c := b y l j
    rw [avoid195,if_pos d] at c
    exact c k.1
  have c := b z m j
  rw [avoid195,if_neg d] at c
  exact c k.2

theorem selectedV7195Witness [Fintype J] :
    (∃ p ∈ valid194 P, ∀ j y z, p ∈ safe194 P (R j) y z) ∨
      ∃ F : Finset T₈, F.card ≤ 2 ^ Fintype.card J ∧
        ∀ p ∈ valid194 P, ∃ j, ∃ y ∈ F, ∃ z ∈ F, p ∉ safe194 P (R j) y z := by
  by_cases e : ∃ s, ∀ y : T₈, live195 P R s y
  · obtain ⟨s,b⟩ := e
    obtain ⟨p,v,h⟩ := (selectedV7195Split P R Set.univ).mpr ⟨s,fun y _ => b y⟩
    exact Or.inl ⟨p,v,fun j y z => h j y (Set.mem_univ _) z (Set.mem_univ _)⟩
  push Not at e
  choose x a using e
  let F := Finset.univ.image x
  refine Or.inr ⟨F,Finset.card_image_le.trans ?_,?_⟩
  · simp
  intro p v
  by_contra k
  push Not at k
  obtain ⟨s,h⟩ := (selectedV7195Split P R (↑F : Set T₈)).mp ⟨p,v,k⟩
  exact a s (h (x s) (Finset.mem_image.mpr ⟨s,Finset.mem_univ _,rfl⟩))

def pending195 (S : Finset (J → Bool)) : Prop :=
  ∃ s ∈ S, ∃ y, ¬ live195 P R s y

theorem selectedV7195Stop :
    ∃ T : Finset (J → Bool) → Finset (J → Bool),
      (∀ S, pending195 P R S → T S ⊂ S) ∧
      (∀ S s, s ∈ S → (∀ y, live195 P R s y) → s ∈ T S) ∧
      NoTrap T {S | ¬ pending195 P R S} ∧
      ∀ S, ∃ n ≤ S.card, ¬ pending195 P R (T^[n] S) := by
  have step (S : Finset (J → Bool)) : ∃ U : Finset (J → Bool),
      (pending195 P R S → U ⊂ S) ∧ (∀ s ∈ S, (∀ y, live195 P R s y) → s ∈ U) := by
    by_cases h : pending195 P R S
    · obtain ⟨s,l,y,n⟩ := h
      refine ⟨S.erase s,fun _ => Finset.erase_ssubset l,?_⟩
      intro t a c
      exact Finset.mem_erase.mpr ⟨fun e => n (e ▸ c y),a⟩
    exact ⟨S,fun e => (h e).elim,fun _ a _ => a⟩
  choose T d e using step
  let C := {S | ¬ pending195 P R S}
  let r := fun S : Finset (J → Bool) => S.card
  have g (S) (m : S ∉ C) : r (T S) < r S := Finset.card_lt_card (d S (not_not.mp m))
  exact ⟨T,d,e,(noTrapIff T C).mpr ((rankIff T C).mp ⟨r,g⟩),
    fun S => boundedHit T C r g (r S) S le_rfl⟩

end Orient

def small195 (D : Set (Rule194 P)) : Prop :=
  ∀ (L : Finset (↥D)) (F : Finset T₈), F.card ≤ 2 ^ L.card →
    ∃ p ∈ valid194 P, ∀ r ∈ L, ∀ y ∈ F, ∀ z ∈ F, p ∈ safe194 P r.val y z

theorem selectedV7195Small (D : Set (Rule194 P)) :
    small195 P D ↔ finite194 P D := by
  refine ⟨?_,fun h L F _ => h L F⟩
  intro h L F
  let R := fun r : ↥L => r.val.val
  rcases selectedV7195Witness P R with ⟨p,v,e⟩|⟨G,l,k⟩
  · exact ⟨p,v,fun r a y _ z _ => e ⟨r,a⟩ y z⟩
  obtain ⟨p,v,e⟩ := h L G (by simpa using l)
  obtain ⟨r,y,m,z,n,b⟩ := k p v
  exact (b (e r.val r.property y m z n)).elim

theorem selectedV7195BudgetRepair (L : Finset (↥(rules195 P a k))) (l : L.card ≤ k)
    (n : ℕ) :
    ∃ g : Equiv.Perm ℕ, g n ≤ k ∧ g (g n) = n ∧
      (∀ m, m ≠ n → m ≠ g n → g m = m) ∧
      ∀ r ∈ L, ∀ y z, pick195 P a (g n) ∈ safe194 P r.val y z := by
  choose w f using fun r : ↥(rules195 P a k) => r.property
  have b : (L.image w).card < (Finset.range (k+1)).card := by
    rw [Finset.card_range]
    exact Nat.lt_succ_of_le (Finset.card_image_le.trans l)
  obtain ⟨m,g,d⟩ := Finset.exists_mem_notMem_of_card_lt_card b
  have e := Nat.le_of_lt_succ (Finset.mem_range.mp g)
  refine ⟨Equiv.swap n m,?_⟩
  rw [Equiv.swap_apply_left,Equiv.swap_apply_right]
  refine ⟨e,rfl,fun _ u v => Equiv.swap_apply_of_ne_of_ne u v,?_⟩
  intro r h
  exact f r m e (fun t => d (Finset.mem_image.mpr ⟨r,h,t.symm⟩))

def weaker195 (D : Set (Rule194 P)) : Set (Rule194 P) :=
  {r | ∃ q ∈ D, ∀ y z, safe194 P q y z ⊆ safe194 P r y z}

theorem selectedV7195Weaker (D : Set (Rule194 P)) (b : bounded195 P k D) :
    bounded195 P k (weaker195 P D) := by
  intro L l
  choose q m h using fun r : ↥(weaker195 P D) => r.property
  let f : ↥(weaker195 P D) → ↥D := fun r => ⟨q r,m r⟩
  obtain ⟨p,v,c⟩ := b (L.image f) (Finset.card_image_le.trans l)
  exact ⟨p,v,fun r e y z => h r y z
    (c (f r) (Finset.mem_image.mpr ⟨r,e,rfl⟩) y z)⟩

theorem selectedV7195Uniform (D : ℕ → Set (Rule194 P))
    (b : ∀ n, bounded195 P n (D n))
    (c : screens194 P (lasting195 P (fun n => weaker195 P (D n)))) :
    ∃ Q : Plan178 δ ε, good178 Q :=
  selectedV7192Exact.mp (selectedV7195Persist.mp ⟨P,_,fun n =>
    selectedV7195Weaker P n (D n) (b n),c⟩)

theorem selectedV7195Higher (d : ℕ) :
    ∃ f : ℤ → (Δ[d+2] ⟶ N₂), Function.Injective f ∧
      (∀ z w : ℤ, ∀ e : ⦋1⦌ ⟶ ⦋d+2⦌,
        SSet.stdSimplex.{0}.map e ≫ f z = SSet.stdSimplex.{0}.map e ≫ f w) ∧
      (∀ (m : Fin (d+2+1)) (hornMap : (Λ[d+2,m] : SSet.{0}) ⟶ N₂),
        ∃ τ : Δ[d+2] ⟶ N₂, Λ[d+2,m].ι ≫ τ = hornMap) := by
  let i : ⦋2⦌ ⟶ ⦋d+2⦌ := SimplexCategory.Hom.mk
    ⟨fun x => ⟨x.val,by change x.val < d + 2 + 1; have h : x.val < 3 := x.isLt; omega⟩,fun _ _ h => h⟩
  let r : ⦋d+2⦌ ⟶ ⦋2⦌ := SimplexCategory.Hom.mk
    ⟨fun x => ⟨min x.val 2,Nat.lt_succ_of_le (min_le_right _ 2)⟩,fun x y h =>
      show min x.val 2 ≤ min y.val 2 from min_le_min (show x.val ≤ y.val from h) (le_refl (2 : ℕ))⟩
  have ir : i ≫ r = 𝟙 _ := by
    ext x
    change min x.val 2 = x.val
    exact min_eq_left (Nat.le_of_lt_succ x.isLt)
  let a := fun z => (N₂).map r.op (selectedV7120Sphere z)
  let f := fun z => (SSet.yonedaEquiv (X := N₂) (n := ⦋d+2⦌)).symm (a z)
  have read (z) : SSet.yonedaEquiv (f z) = a z := Equiv.apply_symm_apply _ _
  have ret (z) : (N₂).map i.op (a z) = selectedV7120Sphere z := by
    unfold a
    rw [← comp_apply,← Functor.map_comp,← op_comp,ir,op_id,(N₂).map_id]
    rfl
  refine ⟨f,?_,?_,fun _ hornMap => selectedV7123Fill hornMap⟩
  · intro z w h
    apply selectedV7120SphereInj
    rw [← ret z,← ret w,← read,← read,h]
  intro z w e
  apply SSet.yonedaEquiv.injective
  have natural (u : Δ[d+2] ⟶ N₂) :
      SSet.yonedaEquiv (SSet.stdSimplex.{0}.map e ≫ u) =
        (N₂).map e.op (SSet.yonedaEquiv u) := selectedV7126Yoneda e.op u
  rw [natural,natural,read,read]
  apply selectedV7124EdgeExt
  rfl

#print axioms selectedV7195Orbit
#print axioms selectedV7195Open
#print axioms selectedV7195Expand
#print axioms selectedV7195Segment
#print axioms selectedV7195Valid
#print axioms selectedV7195Rim
#print axioms selectedV7195Cut
#print axioms selectedV7195Force
#print axioms selectedV7195Box
#print axioms selectedV7195One
#print axioms selectedV7195Self
#print axioms selectedV7195Protect
#print axioms selectedV7195Either
#print axioms selectedV7195Rules
#print axioms selectedV7195Budget
#print axioms selectedV7195Tower
#print axioms selectedV7195Tracks
#print axioms selectedV7195Limit
#print axioms selectedV7195Persist
#print axioms selectedV7195Panels
#print axioms selectedV7195Cover
#print axioms selectedV7195Kernel
#print axioms selectedV7195Escape
#print axioms selectedV7195NoGo
#print axioms selectedV7195Milnor
#print axioms selectedV7195Split
#print axioms selectedV7195Witness
#print axioms selectedV7195Stop
#print axioms selectedV7195Small
#print axioms selectedV7195BudgetRepair
#print axioms selectedV7195Weaker
#print axioms selectedV7195Uniform
#print axioms selectedV7195Higher
end
end KUOS.Architecture.QiC60KanV7195
