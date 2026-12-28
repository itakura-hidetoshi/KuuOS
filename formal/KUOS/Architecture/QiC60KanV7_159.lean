import KUOS.Architecture.QiC60KanV7_158

/-! Endpoint differences, movable residuals and relative gluing across changes of support.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7159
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
open scoped Classical


local notation "P₇" => selectedV7157Prefix

def selectedV7159Class (γ : Γ₈) : G₀ := Additive.ofMul ((s₀).symm (cl₈ γ))
local notation "C₉" => selectedV7159Class

theorem selectedV7159Read (γ : Γ₈) : s₀ (C₉ γ).toMul = cl₈ γ :=
  (s₀).apply_symm_apply (cl₈ γ)

theorem selectedV7159Onto (y : G₀) : ∃ γ : Γ₈, C₉ γ = y := by
  obtain ⟨γ,e⟩ := selectedV7130Onto (s₀ y.toMul)
  refine ⟨γ,?_⟩
  have h : (C₉ γ).toMul = y.toMul := (s₀).injective ((selectedV7159Read γ).trans e)
  exact congrArg Additive.ofMul h

theorem selectedV7159Equal (γ δ : Γ₈) : C₉ γ = C₉ δ ↔ γ.Homotopic δ := by
  rw [← selectedV7130Eq,← selectedV7159Read,← selectedV7159Read]
  constructor
  · intro e
    rw [e]
  intro e
  exact congrArg Additive.ofMul ((s₀).injective e)

theorem selectedV7159Add (γ δ : Γ₈) : C₉ (γ.trans δ) = C₉ γ + C₉ δ := by
  have e : (C₉ (γ.trans δ)).toMul = (C₉ γ + C₉ δ).toMul := by
    apply (s₀).injective
    rw [selectedV7159Read,toMul_add,map_mul,selectedV7159Read,selectedV7159Read,
      selectedV7130Product]
  exact congrArg Additive.ofMul e

theorem selectedV7159Zero : C₉ (Path.refl z₀) = 0 := by
  have e := (selectedV7159Equal _ _).mpr (Path.Homotopic.trans_refl (Path.refl z₀))
  rw [selectedV7159Add] at e
  exact add_left_cancel (e.trans (add_zero _).symm)

def selectedV7159Piece (γ : Γ₈) (u : ∀ a : I, Path z₀ (γ a)) (a b : I) : Γ₈ :=
  ((u a).trans (γ.subpath a b)).trans (u b).symm

local notation "W₉" => selectedV7159Piece

def selectedV7159Level (γ : Γ₈) (u : ∀ a : I, Path z₀ (γ a)) (a : I) : G₀ :=
  C₉ ((P₇ γ a).trans (u a).symm)

local notation "L₉" => selectedV7159Level

theorem selectedV7159Difference (γ : Γ₈) (u : ∀ a : I, Path z₀ (γ a)) (a b : I) :
    C₉ (W₉ γ u a b) = L₉ γ u b - L₉ γ u a := by
  have h : L₉ γ u a + C₉ (W₉ γ u a b) = L₉ γ u b := by
    unfold selectedV7159Level selectedV7159Piece
    rw [← selectedV7159Add,selectedV7159Equal]
    exact (selectedV7156Cancel _ _ _ _).trans
      ((selectedV7157Cut γ a b).symm.hcomp (.refl _))
  exact eq_sub_iff_add_eq.mpr ((add_comm _ _).trans h)

theorem selectedV7159Cancel (γ : Γ₈) (u : ∀ a : I, Path z₀ (γ a)) (a b c : I) :
    ((W₉ γ u a b).trans (W₉ γ u b c)).Homotopic (W₉ γ u a c) := by
  rw [← selectedV7159Equal,selectedV7159Add,selectedV7159Difference,
    selectedV7159Difference,selectedV7159Difference,add_comm,sub_add_sub_cancel]

theorem selectedV7159Residual (γ : Γ₈) (u : ∀ a : I, Path z₀ (γ a)) (a b : I) :
    SelectedV7157Word (W₉ γ u a b) ↔ ρ₇ (L₉ γ u b) = ρ₇ (L₉ γ u a) := by
  rw [selectedV7157Read _ _ (selectedV7159Read _),selectedV7159Difference,map_sub,sub_eq_zero]

theorem selectedV7159Realize (γ : Γ₈) (F : I → G₀) (l : F 0 = 0) (r : F 1 = C₉ γ) :
    ∃ u : ∀ a : I, Path z₀ (γ a), u 0 = P₇ γ 0 ∧
      u 1 = (Path.refl z₀).cast rfl γ.target ∧ ∀ a, L₉ γ u a = F a := by
  have point (a : I) : ∃ p : Path z₀ (γ a),
      (a = 0 → p = P₇ γ a) ∧
      (∀ h : γ a = z₀, a = 1 → p = (Path.refl z₀).cast rfl h) ∧
      C₉ ((P₇ γ a).trans p.symm) = F a := by
    by_cases b : a = 0
    · subst a
      refine ⟨P₇ γ 0,fun _ => rfl,fun _ e => (zero_ne_one e).elim,?_⟩
      rw [l,← selectedV7159Zero,selectedV7159Equal]
      exact Path.Homotopic.trans_symm _
    by_cases c : a = 1
    · subst a
      refine ⟨(Path.refl z₀).cast rfl γ.target,fun e => (b e).elim,fun _ _ => rfl,?_⟩
      rw [r,selectedV7159Equal]
      unfold selectedV7157Prefix
      rw [Path.subpath_zero_one]
      exact Path.Homotopic.trans_refl γ
    obtain ⟨δ,e⟩ := selectedV7159Onto (F a)
    refine ⟨((P₇ γ a).symm.trans δ).symm,fun h => (b h).elim,fun _ h => (c h).elim,?_⟩
    rw [← e,selectedV7159Equal]
    rw [Path.symm_symm]
    exact (Path.Homotopic.trans_assoc _ _ _).symm.trans
      (((Path.Homotopic.trans_symm _).hcomp (.refl δ)).trans (Path.Homotopic.refl_trans δ))
  choose u h k e using point
  exact ⟨u,h 0 rfl,k 1 γ.target rfl,e⟩


theorem selectedV7159Concentrate (γ : Γ₈) (c : I) (hc : 0 < c) :
    ∃ u : ∀ a : I, Path z₀ (γ a), u 0 = P₇ γ 0 ∧
      u 1 = (Path.refl z₀).cast rfl γ.target ∧
      ∀ a b : I, a ≤ b → (W₉ γ u a b).Homotopic
        (if a < c ∧ c ≤ b then γ else Path.refl z₀) := by
  let F : I → G₀ := fun x => if x < c then 0 else C₉ γ
  obtain ⟨u,h,k,r⟩ := selectedV7159Realize γ F (if_pos hc) (if_neg (not_lt.mpr c.property.2))
  refine ⟨u,h,k,?_⟩
  intro a b ab
  rw [← selectedV7159Equal,selectedV7159Difference,r,r]
  by_cases l : a < c
  · by_cases t : c ≤ b
    · rw [if_pos ⟨l,t⟩]
      simp only [F,if_neg (not_lt.mpr t),if_pos l,sub_zero]
    rw [if_neg (fun h => t h.2),selectedV7159Zero]
    simp only [F,if_pos (lt_of_not_ge t),if_pos l,sub_self]
  rw [if_neg (fun h => l h.1),selectedV7159Zero]
  simp only [F,if_neg l,if_neg (not_lt.mpr ((le_of_not_gt l).trans ab)),sub_self]

theorem selectedV7159OneGap (γ : Γ₈) (s : Finset I) (a b : I) (gap : Gap s a b) :
    ∃ u : ∀ t : I, Path z₀ (γ t), u 0 = P₇ γ 0 ∧
      u 1 = (Path.refl z₀).cast rfl γ.target ∧ (W₉ γ u a b).Homotopic γ ∧
      ∀ x y, Gap s x y → (x ≠ a ∨ y ≠ b) → (W₉ γ u x y).Homotopic (Path.refl z₀) := by
  obtain ⟨u,h,k,r⟩ := selectedV7159Concentrate γ b (lt_of_le_of_lt bot_le gap.2.2.1)
  refine ⟨u,h,k,?_,?_⟩
  · simpa only [if_pos (And.intro gap.2.2.1 (le_refl b))] using r a b gap.2.2.1.le
  intro x y g ne
  have outside : ¬ (x < b ∧ b ≤ y) := by
    rintro ⟨l,t⟩
    have by' := (g.2.2.2 b gap.2.1).resolve_left (not_le.mpr l)
    have xa := (gap.2.2.2 x g.1).resolve_right (not_le.mpr l)
    have ax := (g.2.2.2 a gap.1).resolve_right (not_le.mpr (gap.2.2.1.trans_le t))
    exact ne.elim (fun n => n (le_antisymm xa ax)) (fun n => n (le_antisymm by' t))
  simpa only [if_neg outside] using r x y g.2.2.1.le

theorem selectedV7159Local (γ : Γ₈) (u : ∀ a : I, Path z₀ (γ a))
    (h : u 0 = P₇ γ 0) (k : u 1 = (Path.refl z₀).cast rfl γ.target)
    (near : ∀ a : I, ∀ᶠ b in 𝓝 a, SelectedV7157Word (W₉ γ u a b)) :
    SelectedV7157Word γ := by
  let S : Set I := {a | ρ₇ (L₉ γ u a) = 0}
  have same (a : I) : ∀ᶠ b in 𝓝 a, b ∈ S ↔ a ∈ S := by
    filter_upwards [near a] with b e
    change ρ₇ (L₉ γ u b) = 0 ↔ ρ₇ (L₉ γ u a) = 0
    rw [(selectedV7159Residual γ u a b).mp e]
  have op : IsOpen S := isOpen_iff_mem_nhds.mpr fun a ha =>
    (same a).mono fun _ e => e.mpr ha
  have oc : IsOpen Sᶜ := isOpen_iff_mem_nhds.mpr fun a ha =>
    (same a).mono fun _ e h' => ha (e.mp h')
  have z : (0 : I) ∈ S := by
    change ρ₇ (C₉ ((P₇ γ 0).trans (u 0).symm)) = 0
    rw [h,(selectedV7159Equal _ _).mpr (Path.Homotopic.trans_symm _),
      selectedV7159Zero,map_zero]
  have full := IsClopen.eq_univ (show IsClopen S from ⟨isOpen_compl_iff.mp oc,op⟩) ⟨0,z⟩
  have last : (1 : I) ∈ S := by rw [full]; exact Set.mem_univ _
  change ρ₇ (C₉ ((P₇ γ 1).trans (u 1).symm)) = 0 at last
  rw [(selectedV7159Equal _ _).mpr (selectedV7157End γ u k)] at last
  exact (selectedV7157Read _ _ (selectedV7159Read γ)).mpr last

def SelectedV7159Regular (γ : Γ₈) : Prop :=
  ∃ u : ∀ a : I, Path z₀ (γ a), u 0 = P₇ γ 0 ∧
    u 1 = (Path.refl z₀).cast rfl γ.target ∧
    ∀ a : I, ∀ᶠ b in 𝓝 a, SelectedV7157Word (W₉ γ u a b)

theorem selectedV7159Kernel (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
    SelectedV7159Regular (γ.trans γ) ∧ SelectedV7159Regular ((γ.trans γ).trans γ)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  have test (δ : Γ₈) (z : G₀) (r : s₀ z.toMul = cl₈ δ) (v : SelectedV7159Regular δ) :
      ∃ i, a₀ i = z := by
    obtain ⟨u,h,k,l⟩ := v
    exact (selectedV7157Projection z).2.2.mp
      ((selectedV7157Read δ z r).mp (selectedV7159Local δ u h k l))
  apply selectedV7157Detection
  intro y hy
  obtain ⟨γ,e,f⟩ := (selectedV7138Spec y 0).mp hy
  obtain ⟨p,q⟩ := selectedV7158Multiply y γ e
  obtain ⟨a,b⟩ := data γ ((selectedV7139ClosedIff γ).mpr f)
  exact ⟨2,3,⟨-1,1,by decide⟩,test _ _ p a,test _ _ q b⟩

theorem selectedV7159Persistent (y : G₀) (γ : Γ₈) (e : s₀ y.toMul = cl₈ γ)
    (h : d₈ y = 0) (ne : y ≠ 0) :
    ∃ δ : Γ₈, (δ = γ.trans γ ∨ δ = (γ.trans γ).trans γ) ∧
      ∀ u : ∀ a : I, Path z₀ (δ a), u 0 = P₇ δ 0 →
        u 1 = (Path.refl z₀).cast rfl δ.target →
        ∃ a : I, ∀ U ∈ 𝓝 a, ∃ b ∈ U, ¬ SelectedV7157Word (W₉ δ u a b) := by
  obtain ⟨δ,z,c,r,_,nz,_⟩ := selectedV7158Witness y γ e h ne
  refine ⟨δ,c,?_⟩
  intro u l t
  by_contra bad
  apply nz
  apply (selectedV7157Read δ z r).mp
  apply selectedV7159Local δ u l t
  intro a
  by_contra fail
  apply bad
  refine ⟨a,?_⟩
  intro U hu
  by_contra none
  apply fail
  filter_upwards [hu] with b hb
  by_contra no
  exact none ⟨b,hb,no⟩




def selectedV7159Incidence (q : K _⦋m⦌) (p : K.nonDegenerate n) (x : S₂ m) :
    Subgroup (Equiv.Perm (SelectedV7158Occurrence (K := K) q p x)) where
  carrier := {e | ∀ a b i j, (e a).val i = (e b).val j ↔ a.val i = b.val j}
  one_mem' := fun _ _ _ _ => Iff.rfl
  mul_mem' := by
    intro e f h k a b i j
    exact (h (f a) (f b) i j).trans (k a b i j)
  inv_mem' := by
    intro e h a b i j
    have t := (h (e.symm a) (e.symm b) i j).symm
    rw [e.apply_symm_apply,e.apply_symm_apply] at t
    exact t

theorem selectedV7159Fixed (q : K _⦋m⦌) (p : K.nonDegenerate n) (x : S₂ m)
    (e : Equiv.Perm (SelectedV7158Occurrence (K := K) q p x))
    (h : e ∈ selectedV7159Incidence (K := K) q p x)
    (a : SelectedV7158Occurrence (K := K) q p x)
    (anchors : ∀ i, ∃ (b : SelectedV7158Occurrence (K := K) q p x) (j : Fin (n+1)), e b = b ∧ a.val i = b.val j) :
    e a = a := by
  apply Subtype.ext
  apply ConcreteCategory.hom_ext
  intro i
  obtain ⟨b,j,r,t⟩ := anchors i
  have z := (h a b i j).mpr t
  rw [r] at z
  exact z.trans t.symm

theorem selectedV7159Anchors {k : ℕ} (q : K _⦋m⦌) (r : K _⦋n⦌)
    (f : ⦋k⦌ ⟶ ⦋m⦌) (g : ⦋k⦌ ⟶ ⦋n⦌) (e : K.map f.op q = K.map g.op r)
    (a : S₂ k) (i : Fin (k+1)) (t : I) :
    R₇ K q (L₇ (M₂ f a) (V₅ (f i)) t) = R₇ K r (L₇ (M₂ g a) (V₅ (g i)) t) := by
  have h := selectedV7151Common (K := K) q r f g e a (V₅ i) t
  rw [_root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex] at h
  exact h

def selectedV7159Pair {k : ℕ} (f : ⦋k⦌ ⟶ ⦋m⦌) (g : ⦋k⦌ ⟶ ⦋n⦌) :
    Set (S₂ m × S₂ n) := Set.range (fun a : S₂ k => (M₂ f a,M₂ g a))

local notation "Pair₉" => selectedV7159Pair

theorem selectedV7159Closed {k : ℕ} (f : ⦋k⦌ ⟶ ⦋m⦌) (g : ⦋k⦌ ⟶ ⦋n⦌) :
    IsClosed (Pair₉ f g) := by
  exact (isCompact_range ((_root_.stdSimplex.continuous_map f).prodMk
    (_root_.stdSimplex.continuous_map g))).isClosed

theorem selectedV7159Limit {k : ℕ} {Y : Type} [TopologicalSpace Y]
    (f : ⦋k⦌ ⟶ ⦋m⦌) (g : ⦋k⦌ ⟶ ⦋n⦌) (u : C(Y,S₂ m)) (v : C(Y,S₂ n))
    (a : Y) (h : a ∈ closure {b | (u b,v b) ∈ Pair₉ f g}) :
    ∃ z : S₂ k, M₂ f z = u a ∧ M₂ g z = v a := by
  have closed : IsClosed {b | (u b,v b) ∈ Pair₉ f g} :=
    (selectedV7159Closed f g).preimage (u.continuous.prodMk v.continuous)
  rw [closed.closure_eq] at h
  obtain ⟨z,e⟩ := h
  exact ⟨z,congrArg Prod.fst e,congrArg Prod.snd e⟩

theorem selectedV7159Edge {k : ℕ} (q : K _⦋m⦌) (r : K _⦋n⦌)
    (f : ⦋k⦌ ⟶ ⦋m⦌) (g : ⦋k⦌ ⟶ ⦋n⦌) (e : K.map f.op q = K.map g.op r)
    (u v : C(I,S₂ m)) (w z : C(I,S₂ n))
    (start : Dense {a | (u a,w a) ∈ Pair₉ f g})
    (stop : Dense {a | (v a,z a) ∈ Pair₉ f g}) (a t : I) :
    R₇ K q (L₇ (u a) (v a) t) = R₇ K r (L₇ (w a) (z a) t) := by
  obtain ⟨x,b,c⟩ := selectedV7159Limit f g u w a (start a)
  obtain ⟨y,d,l⟩ := selectedV7159Limit f g v z a (stop a)
  rw [← b,← c,← d,← l]
  exact selectedV7151Common (K := K) q r f g e x y t

theorem selectedV7159Approx (γ : Γ₈) (s : Finset I) (z : (0 : I) ∈ s) (o : (1 : I) ∈ s)
    (d : Tri s → ℕ) (q : ∀ j, D₂ (d j)) (u : ∀ j, C(S₂ 2,S₂ (d j)))
    (f : ∀ j, ⦋2⦌ ⟶ ⦋d j⦌)
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = e₈ γ (A₅ s j x))
    (rim : ∀ j x, A₅ s j x ∈ b₉ → u j x = M₂ (f j) x)
    (seam : ∀ i j x y, A₅ s i x = A₅ s j y →
      ∃ (k : ℕ) (g : ⦋k⦌ ⟶ ⦋d i⦌) (h : ⦋k⦌ ⟶ ⦋d j⦌),
        (N₂).map g.op (q i) = (N₂).map h.op (q j) ∧
        (x,y) ∈ closure (setOf fun p : S₂ 2 × S₂ 2 => (u i p.1,u j p.2) ∈ Pair₉ g h) ∧
        (x,y) ∈ closure (setOf fun p : S₂ 2 × S₂ 2 => (M₂ (f i) p.1,M₂ (f j) p.2) ∈ Pair₉ g h)) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (A₅ s j x) = R₇ N₂ ((N₂).map (f j).op (q j)) x := by
  apply selectedV7151Approx γ (A₅ s) (selectedV7158Cover s z o) d q u f start rim
  intro i j x y e
  obtain ⟨k,g,h,r,a,b⟩ := seam i j x y e
  obtain ⟨l,c,t⟩ := selectedV7159Limit g h
    ⟨fun p : S₂ 2 × S₂ 2 => u i p.1,(u i).continuous.comp continuous_fst⟩
    ⟨fun p => u j p.2,(u j).continuous.comp continuous_snd⟩ (x,y) a
  obtain ⟨w,p,v⟩ := selectedV7159Limit g h
    ⟨fun p : S₂ 2 × S₂ 2 => M₂ (f i) p.1,(_root_.stdSimplex.continuous_map _).comp continuous_fst⟩
    ⟨fun p => M₂ (f j) p.2,(_root_.stdSimplex.continuous_map _).comp continuous_snd⟩ (x,y) b
  apply Relation.EqvGen.rel
  exact Or.inl ⟨k,g,h,l,w,r,c.symm,p.symm,t.symm,v.symm⟩

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7159Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n))
        (q : K _⦋n+1⦌), ∀ j : Fin (n+2), ∀ t : S₂ n,
          R₇ K q (F₅ j t) = selectedV7128Eval r.map (F₅ j t))
    (hit : ∀ y, ∃ f, val f = y ∧
      ∃ q : K _⦋n⦌, (U₆ K).app (op ⦋n⦌) q = SSet.yonedaEquiv f.map) :
    Function.Bijective cmp :=
  ⟨selectedV7158Inject cl onto eq cmp lift,selectedV7151Surject cl val cmp nat hit⟩

theorem selectedV7159Infinite {A : Type} [Finite A]
    (observe : ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂) → A) :
    ∃ F : ℤ → ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂), Function.Injective F ∧
      (∃ a, Infinite {i : ℤ // observe (F i) = a}) ∧
      ∀ i j,
      prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ F i =
        prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ F j ∧
      ∀ v : (Δ[2] : SSet.{0}) _⦋0⦌,
        prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ F i =
        prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ F j := by
  obtain ⟨F,inj,h⟩ := selectedV7157Blind
  refine ⟨F,inj,?_,h⟩
  by_contra bad
  let f : ℤ → A := fun i => observe (F i)
  haveI : ∀ a, Finite {i : ℤ // f i = a} :=
    fun a => Finite.of_not_infinite (fun l => bad ⟨a,l⟩)
  haveI : Finite ℤ := Finite.of_injective _ (Equiv.sigmaFiberEquiv f).symm.injective
  exact not_finite ℤ


theorem selectedV7159Criterion (γ : Γ₈) :
    SelectedV7159Regular γ ↔ ρ₇ (C₉ γ) = 0 := by
  constructor
  · rintro ⟨u,h,k,l⟩
    exact (selectedV7157Read _ _ (selectedV7159Read γ)).mp (selectedV7159Local γ u h k l)
  intro e
  let F : I → G₀ := fun a => if a = 1 then C₉ γ else 0
  obtain ⟨u,h,k,r⟩ := selectedV7159Realize γ F (if_neg zero_ne_one) (if_pos rfl)
  have zero (a : I) : ρ₇ (L₉ γ u a) = 0 := by
    rw [r]
    unfold F
    split
    · exact e
    exact map_zero _
  refine ⟨u,h,k,fun a => Filter.Eventually.of_forall fun b => ?_⟩
  exact (selectedV7159Residual γ u a b).mpr ((zero b).trans (zero a).symm)

theorem selectedV7159TwiceThrice (γ : Γ₈) (s : Finset I) (a b : I) (gap : Gap s a b) :
    ∀ δ : Γ₈, (δ = γ.trans γ ∨ δ = (γ.trans γ).trans γ) →
      ∃ u : ∀ t : I, Path z₀ (δ t), u 0 = P₇ δ 0 ∧
        u 1 = (Path.refl z₀).cast rfl δ.target ∧
        (C₉ (W₉ δ u a b) = (2 : ℤ) • C₉ γ ∨ C₉ (W₉ δ u a b) = (3 : ℤ) • C₉ γ) ∧
        ∀ x y, Gap s x y → (x ≠ a ∨ y ≠ b) → C₉ (W₉ δ u x y) = 0 := by
  intro δ pick
  obtain ⟨u,l,t,h,k⟩ := selectedV7159OneGap δ s a b gap
  refine ⟨u,l,t,?_,fun x y v n => ((selectedV7159Equal _ _).mpr (k x y v n)).trans
    selectedV7159Zero⟩
  rw [(selectedV7159Equal _ _).mpr h]
  obtain ⟨r,w⟩ := selectedV7158Multiply _ _ (selectedV7159Read γ)
  rcases pick with rfl|rfl
  · exact Or.inl (congrArg Additive.ofMul ((s₀).injective ((selectedV7159Read _).trans r.symm)))
  exact Or.inr (congrArg Additive.ofMul ((s₀).injective ((selectedV7159Read _).trans w.symm)))

#print axioms selectedV7159Class
#print axioms selectedV7159Read
#print axioms selectedV7159Onto
#print axioms selectedV7159Equal
#print axioms selectedV7159Add
#print axioms selectedV7159Zero
#print axioms selectedV7159Piece
#print axioms selectedV7159Level
#print axioms selectedV7159Difference
#print axioms selectedV7159Cancel
#print axioms selectedV7159Residual
#print axioms selectedV7159Realize
#print axioms selectedV7159Concentrate
#print axioms selectedV7159OneGap
#print axioms selectedV7159Local
#print axioms SelectedV7159Regular
#print axioms selectedV7159Kernel
#print axioms selectedV7159Persistent
#print axioms selectedV7159Incidence
#print axioms selectedV7159Fixed
#print axioms selectedV7159Anchors
#print axioms selectedV7159Pair
#print axioms selectedV7159Closed
#print axioms selectedV7159Limit
#print axioms selectedV7159Edge
#print axioms selectedV7159Approx
#print axioms selectedV7159Compare
#print axioms selectedV7159Infinite
#print axioms selectedV7159Criterion
#print axioms selectedV7159TwiceThrice
end
end KUOS.Architecture.QiC60KanV7159
