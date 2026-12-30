import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_195
import KUOS.Architecture.DependentOriginationEtaV139

/-! Vanishing apex weights, persistent collision windows and the normalized common tail.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7196
open KUOS.Architecture.QiC60KanV7195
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

def weight196 (n : ℕ) : I := ⟨1 / ((n:ℝ) + 2),by
  constructor
  · positivity
  apply (div_le_iff₀ (by positivity : 0 < (n:ℝ) + 2)).mpr
  linarith [Nat.cast_nonneg (α := ℝ) n]⟩

theorem selectedV7196Weight : Tendsto weight196 atTop (𝓝 0) := by
  apply tendsto_subtype_rng.mpr
  have h : Tendsto (fun n : ℕ => (n:ℝ) + 2) atTop atTop :=
    tendsto_atTop_mono (show (fun n : ℕ => (n:ℝ)) ≤ (fun n : ℕ => (n:ℝ)+2) from fun n => le_add_of_nonneg_right (by norm_num)) tendsto_natCast_atTop_atTop
  simpa only [weight196,one_div] using h.inv_tendsto_atTop

theorem selectedV7196Inj : Function.Injective weight196 := by
  intro i j h
  have e := congrArg (fun t : I => t.val) h
  change (1:ℝ) / ((i:ℝ) + 2) = 1 / ((j:ℝ) + 2) at e
  rw [one_div,one_div,inv_inj] at e
  have l : (i:ℝ) = (j:ℝ) := add_right_cancel e
  exact_mod_cast l

def flat196 : Prop := ∀ i y, (P.pivot i y).val 0 = 0

theorem selectedV7196Zero (d : ℕ) (u : S₂ d) :
    (M₂ (shift193 d) u).val 0 = 0 := by
  let g := fun j : Fin (d+2) => if j = 0 then (1 : ℝ) else 0
  have e := selectedV7129Sum (shift193 d) u g
  have a (y : S₂ (d+1)) : ∑ j, y.val j * g j = y.val 0 := by simp [g]
  rw [← a (M₂ (shift193 d) u),e]
  apply Finset.sum_eq_zero
  intro j _
  change u.val j * (if Fin.succ j = 0 then (1 : ℝ) else 0) = 0
  rw [if_neg (Fin.succ_ne_zero _),mul_zero]

theorem selectedV7196Raise :
    ∃ B : Plan178 δ ε, flat196 B ∧ ∀ x, stable179 P x → stable179 B x := by
  choose w h _ using fun i => selectedV7193Lift (P.cell i) 0
  let f : ∀ i : Fin P.size, S₂ (P.dim i) → S₂ (P.dim i+1) := fun i => M₂ (shift193 (P.dim i))
  let B : Plan178 δ ε := ⟨P.size,fun i => P.dim i+1,w,P.idx,fun i y => f i (P.left i y),
    fun i y => f i (P.right i y),fun i y => f i (P.pivot i y),by
      intro i y e
      obtain ⟨l,r⟩ := P.ends i y e
      exact ⟨(selectedV7193Move _ _ _ (h i) (P.left i y)).1.trans l,
        (selectedV7193Move _ _ _ (h i) (P.right i y)).1.trans r⟩,by
      intro i y e m
      obtain ⟨l,r⟩ := P.rim i y e m
      exact ⟨congrArg (f i) l,congrArg (f i) r⟩⟩
  have line (i : Fin P.size) (u v : S₂ (P.dim i)) (t : I) :
      R₇ N₂ (w i) (L₇ (f i u) (f i v) t) = R₇ N₂ (P.cell i) (L₇ u v t) := by
    unfold f
    rw [← selectedV7147Affine]
    exact (selectedV7193Move _ _ _ (h i) _).1
  refine ⟨B,fun i y => selectedV7196Zero _ _,fun x => selectedV7191Germ B P x ?_⟩
  apply Eventually.of_forall
  intro y b t
  cases b <;> exact line (P.idx y) _ _ t

def push196 (i : Fin P.size) (s : I) (u : Triple i) : Triple i :=
  (u.1,u.2.1,L₇ u.2.2 (V₅ 0) s)

theorem selectedV7196Base (i : Fin P.size) (u : Triple i) :
    push196 P i 0 u = u := by
  have e : L₇ u.2.2 (V₅ 0) 0 = u.2.2 := by
    apply Subtype.ext
    change (1-(0 : I).val) • u.2.2.val + (0 : I).val • (V₅ 0 : S₂ (P.dim i)).val = _
    simp
  unfold push196
  rw [e]

def choose196 (n : ℕ) : Space194 P :=
  (P.idx,fun i y => push196 P i (if y ∈ b₉ then 0 else weight196 n) (data181 P i y))

theorem selectedV7196Valid (n : ℕ) : choose196 P n ∈ valid194 P := by
  intro i y e
  refine ⟨P.ends i y e,?_⟩
  intro l
  have a : (choose196 P n).2 i y = data181 P i y := by
    change push196 P i (if y ∈ b₉ then 0 else weight196 n) _ = _
    rw [if_pos l,selectedV7196Base]
  rw [a]
  exact P.rim i y e l

theorem selectedV7196Tag (h : flat196 P) (n : ℕ) (i : Fin P.size) (y : T₈) (e : y ∉ b₉) :
    ((choose196 P n).2 i y).2.2.val 0 = (weight196 n).val := by
  change (push196 P i (if y ∈ b₉ then 0 else weight196 n) (data181 P i y)).2.2.val 0 = _
  rw [if_neg e]
  change (1-(weight196 n).val) * (P.pivot i y).val 0 +
    (weight196 n).val * (V₅ 0 : S₂ (P.dim i)).val 0 = _
  rw [h i y]
  simp

theorem selectedV7196Rim (n : ℕ) (i : Fin P.size) (y : T₈)
    (e : P.idx y = i) (m : y ∈ b₉) (b : Bool) (t : I) :
    out195 P i b t ((choose196 P n).2 i y) = o₀ := by
  have a : (choose196 P n).2 i y = data181 P i y := by
    change push196 P i (if y ∈ b₉ then 0 else weight196 n) _ = _
    rw [if_pos m,selectedV7196Base]
  rw [a]
  obtain ⟨l,r⟩ := P.rim i y e m
  have z := (P.ends i y e).1.trans (selectedV7146Rim δ y m)
  rw [l] at z
  change R₇ N₂ (P.cell i) (L₇ (if b then P.left i y else P.right i y) (P.pivot i y) t) = o₀
  rw [l,r,ite_self,selectedV7147Fixed]
  exact z

variable (k : ℕ)
def label196 (m : ℕ) : ℝ := (weight196 (k+m)).val

theorem selectedV7196Label : Function.Injective (label196 k) := by
  intro i j e
  exact Nat.add_left_cancel (selectedV7196Inj (show weight196 (k+i) = weight196 (k+j) from Subtype.ext e))

def cut196 (i : Fin P.size) (u : Triple i) (b : Bool) (t : I) : Set (T₈ × Triple i) :=
  {p | (out195 P i b t u ≠ o₀ → out195 P i b t p.2 ≠ o₀) ∧
    p.2.2.2.val 0 ∉ ((Finset.range (k+1)).image (label196 k)).erase (u.2.2.val 0)}

theorem selectedV7196Cut (i : Fin P.size) (u : Triple i) (b : Bool) (t : I) :
    IsOpen (cut196 P k i u b t) := by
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
  let S := ((Finset.range (k+1)).image (label196 k)).erase (u.2.2.val 0)
  exact o.inter (S.finite_toSet.isClosed.isOpen_compl.preimage
    (show Continuous (fun p : T₈ × Triple i => p.2.2.2.val 0) from
      (continuous_apply 0).comp (continuous_subtype_val.comp continuous_snd.snd.snd)))

theorem selectedV7196Force (flat : flat196 P) (i : Fin P.size) (u : Triple i) (b : Bool) (t : I)
    (h : out195 P i b t u ≠ o₀) (n : ℕ) (l : n ≤ k) (y : T₈)
    (m : choose196 P (k+n) ∈ hit194 P i (cut196 P k i u b t) y) :
    label196 k n = (u.2.2.val 0) := by
  by_cases e : y ∈ b₉
  · exact False.elim (m.2.1 h (selectedV7196Rim P (k+n) i y m.1 e b t))
  by_contra d
  apply m.2.2
  change ((choose196 P (k+n)).2 i y).2.2.val 0 ∈ _
  rw [selectedV7196Tag P flat _ i y e]
  exact Finset.mem_erase.mpr ⟨d,Finset.mem_image.mpr
    ⟨n,Finset.mem_range.mpr (Nat.lt_succ_of_le l),rfl⟩⟩

def rules196 : Set (Rule194 P) :=
  {r | ∃ n : ℕ, ∀ m ≤ k, m ≠ n → ∀ y z, choose196 P (k+m) ∈ safe194 P r y z}

theorem selectedV7196One (h : flat196 P) (b : Bool) (t : I)
    (i : Fin P.size) (u : Triple i) (e : out195 P i b t u ≠ o₀) :
      ∃ n : ℕ, ∀ m ≤ k, m ≠ n → ∀ y, choose196 P (k+m) ∉ hit194 P i (cut196 P k i u b t) y := by
    by_cases c : ∃ n, label196 k n = (u.2.2.val 0)
    · obtain ⟨n,p⟩ := c
      exact ⟨n,fun m r z y q => z (selectedV7196Label k ((selectedV7196Force P k h i u b t e m r y q).trans p.symm))⟩
    exact ⟨0,fun m r _ y q => c ⟨m,selectedV7196Force P k h i u b t e m r y q⟩⟩

theorem selectedV7196Self (x : T₈) (i : Fin P.size) (u : Triple i) (b : Bool) (t : I) :
    (x,u) ∈ cut196 P k i u b t := by
  refine ⟨fun e => e,?_⟩
  intro bad
  exact (Finset.mem_erase.mp bad).1 rfl

theorem selectedV7196Protect (r : Rule194 P)
    (h : (∃ n : ℕ, ∀ m ≤ k, m ≠ n → ∀ y, choose196 P (k+m) ∉ hit194 P r.i r.U y) ∨
      (∃ n : ℕ, ∀ m ≤ k, m ≠ n → ∀ y, choose196 P (k+m) ∉ hit194 P r.j r.V y)) :
    r ∈ rules196 P k := by
  rcases h with ⟨n,f⟩ | ⟨n,f⟩
  · refine ⟨n,?_⟩
    intro m l d y z bad
    exact f m l d y bad.1
  refine ⟨n,?_⟩
  intro m l d y z bad
  exact f m l d z bad.2

theorem selectedV7196Rules (h : flat196 P) :
    screens194 P (rules196 P k) := by
  intro x i j u v b t _ d
  refine ⟨_,_,selectedV7196Cut P k i u b t,selectedV7196Cut P k j v b t,
    selectedV7196Self P k x i u b t,selectedV7196Self P k x j v b t,?_⟩
  apply selectedV7196Protect
  rcases selectedV7195Either o₀ d with e | e
  · exact Or.inl (selectedV7196One P k h b t i u e)
  exact Or.inr (selectedV7196One P k h b t j v e)

theorem selectedV7196Budget :
    bounded195 P k (rules196 P k) := by
  intro L l
  choose n f using fun r : ↥(rules196 P k) => r.property
  have b : (L.image n).card < (Finset.range (k+1)).card := by
    rw [Finset.card_range]
    exact Nat.lt_succ_of_le (Finset.card_image_le.trans l)
  obtain ⟨m,g,d⟩ := Finset.exists_mem_notMem_of_card_lt_card b
  refine ⟨choose196 P (k+m),selectedV7196Valid P (k+m),?_⟩
  intro r e
  exact f r m (Nat.le_of_lt_succ (Finset.mem_range.mp g))
    (fun t => d (Finset.mem_image.mpr ⟨r,e,t.symm⟩))

theorem selectedV7196Motion (i : Fin P.size) :
    Continuous (fun z : I × (T₈ × Triple i) => (z.1,z.2.1,push196 P i z.1 z.2.2)) := by
  refine continuous_fst.prodMk (continuous_snd.fst.prodMk
    (continuous_snd.snd.fst.prodMk (continuous_snd.snd.snd.fst.prodMk ?_)))
  apply Continuous.subtype_mk
  change Continuous (fun z : I × (T₈ × Triple i) =>
    (1-z.1.val) • z.2.2.2.2.val + z.1.val • (V₅ 0 : S₂ (P.dim i)).val)
  fun_prop

def speed196 (y : T₈) (n : ℕ) : I := if y ∈ b₉ then 0 else weight196 n

theorem selectedV7196Tube (i : Fin P.size) (x : T₈) (u : Triple i)
    (e : (x,u) ∉ closure (raw181 P Set.univ i)) :
    ∃ U : Set (T₈ × Triple i), IsOpen U ∧ (x,u) ∈ U ∧
      ∀ᶠ n in atTop, ∀ y, choose196 P n ∉ hit194 P i U y := by
  let C := closure (raw181 P Set.univ i)
  let f := fun z : I × (T₈ × Triple i) => (z.1,z.2.1,push196 P i z.1 z.2.2)
  have closed : IsClosed (f '' (Set.univ ×ˢ C)) :=
    (isCompact_univ.prod (isClosed_closure.isCompact)).image (selectedV7196Motion P i) |>.isClosed
  have miss : ((0 : I),x,u) ∉ f '' (Set.univ ×ˢ C) := by
    rintro ⟨⟨s,y,v⟩,l,q⟩
    change (s,y,push196 P i s v) = (0,x,u) at q
    obtain ⟨hs,hy⟩ := Prod.mk.inj q
    obtain ⟨hy,h⟩ := Prod.mk.inj hy
    subst s y
    rw [selectedV7196Base] at h
    subst v
    exact e l.2
  obtain ⟨W,U,o,g,l,m,a⟩ := selectedV7195Box closed.isOpen_compl 0 (x,u) miss
  refine ⟨U,g,m,?_⟩
  filter_upwards [selectedV7196Weight.eventually (o.mem_nhds l)] with n h
  intro y q
  have s : speed196 y n ∈ W := by
    unfold speed196
    split
    · exact l
    exact h
  have v : (y,data181 P i y) ∈ C := subset_closure
    (show (y,data181 P i y) ∈ raw181 P Set.univ i from ⟨Set.mem_univ _,q.1,rfl⟩)
  exact a (show (speed196 y n,y,(choose196 P n).2 i y) ∈ W ×ˢ U from ⟨s,q.2⟩)
    ⟨(speed196 y n,y,data181 P i y),⟨Set.mem_univ _,v⟩,rfl⟩

def fixed196 := lasting195 P (rules196 P)

theorem selectedV7196Late (r : Rule194 P)
    (h : ∀ᶠ n in atTop, ∀ y z, choose196 P n ∈ safe194 P r y z) : r ∈ fixed196 P := by
  obtain ⟨N,p⟩ := eventually_atTop.1 h
  show ∀ᶠ n in atTop, r ∈ rules196 P n
  filter_upwards [eventually_ge_atTop N] with n l
  exact ⟨0,fun m _ _ => p (n+m) (l.trans (Nat.le_add_right _ _))⟩

theorem selectedV7196Finite : finite194 P (fixed196 P) :=
  selectedV7195Limit P _ (selectedV7196Budget P)

def screen196 (D : Set (Rule194 P)) (x : T₈) : Prop :=
  ∀ (i j : Fin P.size) (u : Triple i) (v : Triple j) b, ∀ t ∈ times,
    out195 P i b t u ≠ out195 P j b t v →
    ∃ (U : Set (T₈ × Triple i)) (V : Set (T₈ × Triple j)) (o : IsOpen U) (l : IsOpen V),
      (x,u) ∈ U ∧ (x,v) ∈ V ∧ (⟨i,j,U,V,o,l⟩ : Rule194 P) ∈ D

theorem selectedV7196Window (x : T₈) (h : stable179 P x) :
    screen196 P (fixed196 P) x := by
  intro i j u v b t a d
  by_cases l : (x,u) ∈ closure (raw181 P Set.univ i)
  · have e : (x,v) ∉ closure (raw181 P Set.univ j) :=
      fun r => d ((selectedV7192Limit P x).mp h i j u v l r b t a)
    obtain ⟨V,o,m,g⟩ := selectedV7196Tube P j x v e
    refine ⟨Set.univ,V,isOpen_univ,o,Set.mem_univ _,m,selectedV7196Late P _ ?_⟩
    filter_upwards [g] with n f
    intro y z q
    exact f z q.2
  obtain ⟨U,o,m,g⟩ := selectedV7196Tube P i x u l
  refine ⟨U,Set.univ,o,isOpen_univ,m,Set.mem_univ _,selectedV7196Late P _ ?_⟩
  filter_upwards [g] with n f
  intro y z q
  exact f y q.1

theorem selectedV7196Converge : Tendsto (choose196 P) atTop (𝓝 (start194 P)) := by
  apply Tendsto.prodMk_nhds tendsto_const_nhds
  apply tendsto_pi_nhds.mpr
  intro i
  apply tendsto_pi_nhds.mpr
  intro y
  have h : Tendsto (speed196 y) atTop (𝓝 0) := by
    by_cases l : y ∈ b₉
    · unfold speed196
      simp only [l,if_true]
      exact tendsto_const_nhds
    unfold speed196
    simp only [l,if_false]
    exact selectedV7196Weight
  have m := ((selectedV7196Motion P i).tendsto (0,y,data181 P i y)).comp
    (h.prodMk_nhds tendsto_const_nhds)
  have a := (continuous_snd.continuousAt.tendsto).comp ((continuous_snd.continuousAt.tendsto).comp m)
  change Tendsto (fun n => push196 P i (speed196 y n) (data181 P i y)) atTop
    (𝓝 (push196 P i 0 (data181 P i y))) at a
  rw [selectedV7196Base] at a
  exact a

theorem selectedV7196Safe (r : Rule194 P) (m : r ∈ fixed196 P) (y z : T₈) :
    start194 P ∈ safe194 P r y z := by
  by_contra e
  have h := (selectedV7196Converge P).eventually ((selectedV7194Safe P r y z).isOpen_compl.mem_nhds e)
  obtain ⟨N,g⟩ := eventually_atTop.1 h
  change ∀ᶠ n in atTop, r ∈ rules196 P n at m
  obtain ⟨k,⟨n,p⟩,l,b⟩ := (m.and ((eventually_ge_atTop N).and (eventually_ge_atTop 1))).exists
  by_cases a : 0 = n
  · subst n
    exact g (k+1) (l.trans (Nat.le_add_right _ _)) (p 1 b Nat.one_ne_zero y z)
  exact g (k+0) (l.trans (Nat.le_add_right _ _)) (p 0 (Nat.zero_le _) a y z)

theorem selectedV7196Exact (x : T₈) :
    screen196 P (fixed196 P) x ↔ stable179 P x := by
  refine ⟨?_,selectedV7196Window P x⟩
  intro s
  apply (selectedV7192Limit P x).mpr
  intro i j u v a b c t l
  by_contra d
  obtain ⟨U,V,o,w,g,f,r⟩ := s i j u v c t l d
  obtain ⟨⟨y,p⟩,h,_,iy,sy⟩ := mem_closure_iff.mp a U o g
  obtain ⟨⟨z,q⟩,h',_,jz,sz⟩ := mem_closure_iff.mp b V w f
  change p = data181 P i y at sy
  change q = data181 P j z at sz
  subst p q
  exact selectedV7196Safe P _ r y z ⟨⟨iy,h⟩,⟨jz,h'⟩⟩

theorem selectedV7196Orbit (x : T₈) :
    screen196 P (fixed196 P) x ↔
      ∀ u v : fibre182 P Set.univ x, ∃ g ∈ group182 P Set.univ x, g u = v := by
  rw [selectedV7196Exact,selectedV7192Limit]
  constructor
  · intro h u v
    by_contra e
    obtain ⟨b,t,a,d⟩ := (selectedV7195Orbit P x u v).mp e
    exact d (h _ _ _ _ u.2.property v.2.property b t a)
  intro h i j u v l r b t _
  let p : fibre182 P Set.univ x := ⟨i,u,l⟩
  let q : fibre182 P Set.univ x := ⟨j,v,r⟩
  exact (selectedV7182Orbit P Set.univ x p q).mp (h p q) b t

def diagonal196 : Plan178 δ ε :=
  ⟨P.size,P.dim,P.cell,P.idx,P.left,
    fun i y => if e₈ δ y = e₈ ε y then P.left i y else P.right i y,
    fun i y => if e₈ δ y = e₈ ε y then P.left i y else P.pivot i y,by
      intro i y e
      obtain ⟨l,r⟩ := P.ends i y e
      refine ⟨l,?_⟩
      dsimp only
      split
      · exact l.trans ‹_›
      exact r,by
      intro i y e m
      dsimp only
      by_cases a : e₈ δ y = e₈ ε y
      · rw [if_pos a,if_pos a]
        exact ⟨rfl,rfl⟩
      rw [if_neg a,if_neg a]
      exact P.rim i y e m⟩

theorem selectedV7196Diagonal (x : T₈) (e : ∀ᶠ y in 𝓝 x, e₈ δ y = e₈ ε y) :
    stable179 (diagonal196 P) x := by
  apply (selectedV7181Stable _ x).mpr
  intro b t _
  refine (e₈ δ).continuous.continuousAt.congr ?_
  filter_upwards [e] with y l
  change e₈ δ y = R₇ N₂ (P.cell (P.idx y))
    (L₇ (if b then P.left (P.idx y) y else
      (if e₈ δ y = e₈ ε y then P.left (P.idx y) y else P.right (P.idx y) y))
      (if e₈ δ y = e₈ ε y then P.left (P.idx y) y else P.pivot (P.idx y) y) t)
  rw [if_pos l,if_pos l,ite_self,selectedV7147Fixed]
  exact (P.ends _ y rfl).1.symm

theorem selectedV7196Tail (v w : Γ₈) (x : T₈) (h : (1:ℝ)/2 < x.1.val) :
    ∀ᶠ y in 𝓝 x, e₈ (normalized173 v) y = e₈ (normalized173 w) y := by
  have c : Continuous (fun y : T₈ => y.1.val) := continuous_fst.subtype_val
  have o : IsOpen (setOf fun y : T₈ => (1:ℝ)/2 < y.1.val) := isOpen_lt continuous_const c
  filter_upwards [o.mem_nhds h] with y l
  change (1:ℝ)/2 < y.1.val at l
  change (v.trans (w₀ (-2))) y.1 (fun _ => y.2) = (w.trans (w₀ (-2))) y.1 (fun _ => y.2)
  rw [Path.trans_apply,Path.trans_apply]
  split
  · linarith
  rfl

def protected196 (B : Plan178 δ ε) (F : Finset T₈) (c : ℝ) : Prop :=
  flat196 B ∧ ∀ x, x ∈ F ∨ c ≤ x.1.val → screen196 B (fixed196 B) x

theorem selectedV7196Patch (v w : Γ₈) (F : Finset T₈) (c : ℝ) (h : 1/2 < c) :
    ∃ B : Plan178 (normalized173 v) (normalized173 w), protected196 B F c := by
  obtain ⟨A,_⟩ := selectedV7195Expand (normalized173 v) (normalized173 w)
  let W : Set T₈ := {x | x.1.val < c}
  have o : IsOpen W := isOpen_lt (continuous_fst.subtype_val) continuous_const
  obtain ⟨Q,f,g,_⟩ := selectedV7191Generate (diagonal196 A) (F.filter (· ∈ W))
    (fun x _ => by
      obtain ⟨R,b⟩ := selectedV7193Point (normalized173 v) (normalized173 w) x
      exact ⟨R,fun t _ => b t⟩) W o (fun _ m => (Finset.mem_filter.mp m).2)
  obtain ⟨B,l,r⟩ := selectedV7196Raise Q
  refine ⟨B,l,?_⟩
  intro x a
  apply selectedV7196Window
  apply r
  by_cases m : x ∈ W
  · exact f x (Finset.mem_filter.mpr ⟨a.resolve_right (not_le.mpr m),m⟩)
  exact selectedV7191Germ Q _ x (g x m)
    (selectedV7196Diagonal A x (selectedV7196Tail v w x (h.trans_le (le_of_not_gt m))))

theorem selectedV7196Tracks (γ : Γ₈) (F : Finset T₈) (c : ℝ) (h : 1/2 < c) :
    ∃ (v w : Γ₈) (B : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ protected196 B F c ∧
      (∀ k, screens194 B (rules196 B k) ∧ bounded195 B k (rules196 B k)) ∧
      finite194 B (fixed196 B) := by
  obtain ⟨v,l⟩ := selectedV7172Exists γ.symm
  obtain ⟨w,r⟩ := selectedV7172Exists (sq172 γ).symm
  obtain ⟨B,b⟩ := selectedV7196Patch v w F c h
  exact ⟨v,w,B,l,r,b,fun n => ⟨selectedV7196Rules B n b.1,selectedV7196Budget B n⟩,
    selectedV7196Finite B⟩

def rest196 (F : Finset T₈) (c : ℝ) : Prop :=
  ∀ x : T₈, x ∉ F → x.1.val < c → screen196 P (fixed196 P) x

theorem selectedV7196Join (F : Finset T₈) (c : ℝ) (h : protected196 P F c) :
    rest196 P F c ↔ good178 P := by
  rw [selectedV7179Local]
  refine ⟨?_,fun b x _ _ => selectedV7196Window P x (b x)⟩
  intro b x
  apply (selectedV7196Exact P x).mp
  by_cases l : x ∈ F ∨ c ≤ x.1.val
  · exact h.2 x l
  push Not at l
  exact b x l.1 l.2

theorem selectedV7196Residual (F : Finset T₈) (c : ℝ) :
    persist195 δ ε ↔ ∃ B : Plan178 δ ε, protected196 B F c ∧ rest196 B F c := by
  rw [selectedV7195Persist,selectedV7192Exact]
  constructor
  · rintro ⟨A,g⟩
    obtain ⟨B,l,r⟩ := selectedV7196Raise A
    have a (x) := selectedV7196Window B x (r x ((selectedV7179Local A).mp g x))
    exact ⟨B,⟨l,fun x _ => a x⟩,fun x _ _ => a x⟩
  rintro ⟨B,h,e⟩
  exact ⟨B,(selectedV7196Join B F c h).mp e⟩

def tracks196 (F : Finset T₈) (c : ℝ) : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (B : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ protected196 B F c ∧ rest196 B F c

theorem selectedV7196Cover (F : Finset T₈) (c : ℝ) : tracks196 F c ↔ tracks195 := by
  constructor
  · intro h γ k
    obtain ⟨v,w,B,l,r,b,e⟩ := h γ k
    exact ⟨v,w,l,r,(selectedV7196Residual F c).mpr ⟨B,b,e⟩⟩
  intro h γ k
  obtain ⟨v,w,l,r,p⟩ := h γ k
  obtain ⟨B,b,e⟩ := (selectedV7196Residual F c).mp p
  exact ⟨v,w,B,l,r,b,e⟩

theorem selectedV7196Kernel (F : Finset T₈) (c : ℝ) (h : tracks196 F c) :
    cover192 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) ∧ Function.Bijective a₀ := by
  have g := (selectedV7196Cover F c).mp h
  exact ⟨selectedV7194Cover.mp (selectedV7195Cover.mp g),selectedV7195Kernel g⟩

def hole196 (F : Finset T₈) (c : ℝ) : Prop :=
  ∃ x : T₈, x ∉ F ∧ x.1.val < c ∧
    ∃ u v : fibre182 P Set.univ x, ¬ ∃ g ∈ group182 P Set.univ x, g u = v

theorem selectedV7196Hole (F : Finset T₈) (c : ℝ) (h : protected196 P F c)
    (e : ¬ good178 P) : hole196 P F c := by
  have a := mt (selectedV7196Join P F c h).mp e
  unfold rest196 at a
  push Not at a
  obtain ⟨x,m,l,b⟩ := a
  have r := mt (selectedV7196Orbit P x).mpr b
  obtain ⟨u,q⟩ := not_forall.mp r
  obtain ⟨v,p⟩ := not_forall.mp q
  exact ⟨x,m,l,u,v,p⟩

theorem selectedV7196NoGo (F : Finset T₈) (c : ℝ) (h : 1/2 < c) :
    ∃ B : Plan178 (normalized173 (w₀ 0)) (normalized173 (w₀ 1)),
      protected196 B F c ∧ finite194 B (fixed196 B) ∧ hole196 B F c := by
  obtain ⟨B,b⟩ := selectedV7196Patch (w₀ 0) (w₀ 1) F c h
  refine ⟨B,b,selectedV7196Finite B,selectedV7196Hole B F c b (selectedV7178Conflict B ?_)⟩
  intro e
  unfold normalized173 at e
  rw [selectedV7159Add,selectedV7159Add] at e
  have t := add_right_cancel e
  rw [selectedV7171Sphere,selectedV7171Sphere] at t
  have a := congrArg d₈ t
  rw [selectedV7138Retract,selectedV7138Retract] at a
  exact zero_ne_one a

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7196Milnor (y : G₀) :
    (∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s) ∨
    ∃ γ : Γ₈, C₉ γ = defect183 y ∧ SelectedV7139Closed γ ∧
      ∀ v w : Γ₈, track172 γ.symm v → track172 (sq172 γ).symm w →
        ∀ (B : Plan178 (normalized173 v) (normalized173 w)) (F : Finset T₈) (c : ℝ),
          protected196 B F c → hole196 B F c := by
  rcases selectedV7194Milnor y with a|⟨γ,e,k,g⟩
  · exact Or.inl a
  refine Or.inr ⟨γ,e,k,?_⟩
  intro v w l r B F c h
  apply selectedV7196Hole B F c h
  intro b
  exact g v w l r B _ (fun x => selectedV7196Window B x ((selectedV7179Local B).mp b x))
    (selectedV7196Finite B)

theorem selectedV7196Higher (K : SSet.{0}) {J A : Type} [TopologicalSpace A] [CompactSpace A]
    (d : J → ℕ) (f : A → ∀ j, Δ[d j] ⟶ S₆ K)
    (R : ∀ i j, (⦋d i⦌ ⟶ ⦋d j⦌) → Prop)
    (b : ∀ a i j e, R i j e → SSet.stdSimplex.{0}.map e ≫ f a j = f a i)
    (c : ∀ j S, IsClosed (setOf fun a => test176 K (f a j) S))
    (p : ∀ L : Finset (Σ j, Finset (S₂ (d j))), ∃ a, ∀ t ∈ L, test176 K (f a t.1) t.2) :
    ∃ (a : A) (H : ∀ j, Δ[d j] ⟶ K), (∀ j, H j ≫ U₆ K = f a j) ∧
      ∀ i j e, R i j e → SSet.stdSimplex.{0}.map e ≫ H j = H i := by
  let C := fun t : Σ j, Finset (S₂ (d j)) => setOf fun a => test176 K (f a t.1) t.2
  have l (L : Finset (Σ j, Finset (S₂ (d j)))) : (Set.univ ∩ ⋂ t ∈ L, C t).Nonempty := by
    obtain ⟨a,h⟩ := p L
    exact ⟨a,Set.mem_univ _,Set.mem_iInter.mpr fun t => Set.mem_iInter.mpr (h t)⟩
  obtain ⟨a,_,h⟩ := isCompact_univ.inter_iInter_nonempty C (fun t => c t.1 t.2) l
  have g (j) : ∃! H : Δ[d j] ⟶ K, H ≫ U₆ K = f a j :=
    (selectedV7175Strict K _).mpr (fun S => Set.mem_iInter.mp h ⟨j,S⟩)
  choose H m using fun j => (g j).exists
  refine ⟨a,H,m,?_⟩
  intro i j e r
  apply selectedV7145Faithful K
  rw [Category.assoc,m,m]
  exact b a i j e r

#print axioms selectedV7196Weight
#print axioms selectedV7196Inj
#print axioms selectedV7196Zero
#print axioms selectedV7196Raise
#print axioms selectedV7196Base
#print axioms selectedV7196Valid
#print axioms selectedV7196Tag
#print axioms selectedV7196Rim
#print axioms selectedV7196Label
#print axioms selectedV7196Cut
#print axioms selectedV7196Force
#print axioms selectedV7196One
#print axioms selectedV7196Self
#print axioms selectedV7196Protect
#print axioms selectedV7196Rules
#print axioms selectedV7196Budget
#print axioms selectedV7196Motion
#print axioms selectedV7196Tube
#print axioms selectedV7196Late
#print axioms selectedV7196Finite
#print axioms selectedV7196Window
#print axioms selectedV7196Converge
#print axioms selectedV7196Safe
#print axioms selectedV7196Exact
#print axioms selectedV7196Orbit
#print axioms selectedV7196Diagonal
#print axioms selectedV7196Tail
#print axioms selectedV7196Patch
#print axioms selectedV7196Tracks
#print axioms selectedV7196Join
#print axioms selectedV7196Residual
#print axioms selectedV7196Cover
#print axioms selectedV7196Kernel
#print axioms selectedV7196Hole
#print axioms selectedV7196NoGo
#print axioms selectedV7196Milnor
#print axioms selectedV7196Higher
end
end KUOS.Architecture.QiC60KanV7196
