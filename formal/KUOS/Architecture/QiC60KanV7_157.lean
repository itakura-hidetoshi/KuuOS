import KUOS.Architecture.QiC60KanV7_156
import Mathlib.Topology.Subpath

/-! Finite mesh induction, relative carriers and the winding complement.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7157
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

theorem selectedV7157Grid (s : Finset I) (hs : (0 : I) ∈ s) (P : I → Prop)
    (start : P 0) (step : ∀ a b, Gap s a b → P a → P b) : ∀ b ∈ s, P b := by
  classical
  intro t ht
  by_contra bad
  let v := s.filter fun x => ¬ P x
  have hv : v.Nonempty := ⟨t,Finset.mem_filter.mpr ⟨ht,bad⟩⟩
  let b := v.min' hv
  obtain ⟨mb,nb⟩ := Finset.mem_filter.mp (v.min'_mem hv)
  have pos : (0 : I) < b := lt_of_le_of_ne bot_le (fun e => nb ((congrArg P e).mp start))
  let u := s.filter fun x => x < b
  have hu : u.Nonempty := ⟨0,Finset.mem_filter.mpr ⟨hs,pos⟩⟩
  let a := u.max' hu
  obtain ⟨ma,ab⟩ := Finset.mem_filter.mp (u.max'_mem hu)
  apply nb
  refine step a b ⟨ma,mb,ab,?_⟩ ?_
  · intro z hz
    rcases lt_or_ge z b with h|h
    · exact Or.inl (u.le_max' z (Finset.mem_filter.mpr ⟨hz,h⟩))
    exact Or.inr h
  by_contra na
  exact (not_le.mpr ab) (v.min'_le a (Finset.mem_filter.mpr ⟨ma,na⟩))

def selectedV7157Prefix (γ : Γ₈) (a : I) : Path z₀ (γ a) :=
  (γ.subpath 0 a).cast γ.source.symm rfl

local notation "P₇" => selectedV7157Prefix

theorem selectedV7157Cut (γ : Γ₈) (a b : I) :
    (P₇ γ b).Homotopic ((P₇ γ a).trans (γ.subpath a b)) := by
  have h : ((γ.subpath 0 a).trans (γ.subpath a b)).Homotopic (γ.subpath 0 b) :=
    ⟨Path.Homotopy.subpathTransSubpath γ 0 a b⟩
  exact h.symm.pathCast γ.source.symm rfl

theorem selectedV7157End (γ : Γ₈) (u : ∀ a : I, Path z₀ (γ a))
    (last : u 1 = (Path.refl z₀).cast rfl γ.target) :
    ((P₇ γ 1).trans (u 1).symm).Homotopic γ := by
  unfold selectedV7157Prefix
  rw [Path.subpath_zero_one,last]
  exact Path.Homotopic.trans_refl γ

def SelectedV7157Cell (p : Γ₈) : Prop :=
  ∃ (q : D₂ 3) (U : C(T₈,S₂ 3)), SelectedV7155Outer q ∧
    (∀ t, R₇ N₂ q (U t) = e₈ p t) ∧ ∀ t ∈ b₉, U t = D₈ true t

theorem selectedV7157Strip (γ : Γ₈) (s : Finset I) (hs : (0 : I) ∈ s)
    (u : ∀ a : I, Path z₀ (γ a)) (first : u 0 = P₇ γ 0)
    (cell : ∀ a b, Gap s a b → SelectedV7157Cell
      (((u a).trans (γ.subpath a b)).trans (u b).symm)) :
    ∀ b ∈ s, ∃ k, SelectedV7156Strip k (γ b) (P₇ γ b) (u b) := by
  apply selectedV7157Grid s hs
  · rw [first]
    exact ⟨0,Path.Homotopic.refl _⟩
  rintro a b gap ⟨k,h⟩
  exact ⟨k+1,γ a,P₇ γ a,u a,γ.subpath a b,h,selectedV7157Cut γ a b,cell a b gap⟩

def SelectedV7157Word (p : Γ₈) : Prop := ∃ i : ℤ, p.Homotopic (w₀ i)

theorem selectedV7157Product (γ : Γ₈) (s : Finset I) (hs : (0 : I) ∈ s)
    (ht : (1 : I) ∈ s) (u : ∀ a : I, Path z₀ (γ a)) (first : u 0 = P₇ γ 0)
    (last : u 1 = (Path.refl z₀).cast rfl γ.target)
    (word : ∀ a b, Gap s a b → SelectedV7157Word
      (((u a).trans (γ.subpath a b)).trans (u b).symm)) :
    SelectedV7157Word γ := by
  have h : ∀ b ∈ s, SelectedV7157Word ((P₇ γ b).trans (u b).symm) := by
    apply selectedV7157Grid s hs
    · rw [first]
      exact selectedV7156Reduce 0 _ _ _ (Path.Homotopic.refl _)
    rintro a b gap ⟨i,r⟩
    obtain ⟨j,t⟩ := word a b gap
    exact ⟨i+j,((selectedV7157Cut γ a b).hcomp (.refl _)).trans
      ((selectedV7156Cancel _ _ _ _).symm.trans ((r.hcomp t).trans (selectedV7130Glue i j)))⟩
  obtain ⟨i,r⟩ := h 1 ht
  exact ⟨i,(selectedV7157End γ u last).symm.trans r⟩

theorem selectedV7157Kernel (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (s : Finset I) (u : ∀ a : I, Path z₀ (γ a)), (0 : I) ∈ s ∧ (1 : I) ∈ s ∧
      u 0 = P₇ γ 0 ∧ u 1 = (Path.refl z₀).cast rfl γ.target ∧
      ∀ a b, Gap s a b → SelectedV7157Word
        (((u a).trans (γ.subpath a b)).trans (u b).symm)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  suffices h : Function.Bijective a₀ from
    ⟨selectedV7138Complete.mp h,⟨AddEquiv.ofBijective a₀ h⟩⟩
  apply selectedV7139Projection.mpr
  intro γ c
  obtain ⟨s,u,h,k,f,l,w⟩ := data γ c
  obtain ⟨i,r⟩ := selectedV7157Product γ s h k u f l w
  have e := selectedV7144Fold [i]
  rw [List.sum_singleton] at e
  exact selectedV7143Zero γ c ([i].map Sph₃) (r.trans e.symm)

def selectedV7157Residual : G₀ →+ G₀ := AddMonoidHom.id G₀ - (a₀).comp d₈

local notation "ρ₇" => selectedV7157Residual

theorem selectedV7157Projection (y : G₀) :
    d₈ (ρ₇ y) = 0 ∧ ρ₇ (ρ₇ y) = ρ₇ y ∧ (ρ₇ y = 0 ↔ ∃ i, a₀ i = y) := by
  have e (x : G₀) : ρ₇ x = x - a₀ (d₈ x) := rfl
  have h : d₈ (ρ₇ y) = 0 := by rw [e,map_sub,selectedV7138Retract,sub_self]
  refine ⟨h,?_,?_⟩
  · rw [e (ρ₇ y),h,map_zero,sub_zero]
  rw [e,sub_eq_zero]
  constructor
  · exact fun r => ⟨_,r.symm⟩
  rintro ⟨i,rfl⟩
  rw [selectedV7138Retract]

theorem selectedV7157Bezout (y : G₀) (m n : ℤ) (cop : IsCoprime m n)
    (a : ∃ i, a₀ i = m • y) (b : ∃ j, a₀ j = n • y) : ρ₇ y = 0 := by
  obtain ⟨r,s,h⟩ := cop
  have u := (selectedV7157Projection _).2.2.mpr a
  have v := (selectedV7157Projection _).2.2.mpr b
  rw [map_zsmul] at u v
  calc
    ρ₇ y = (r*m+s*n) • ρ₇ y := by rw [h,one_smul]
    _ = 0 := by rw [add_smul,mul_smul,mul_smul,u,v,smul_zero,smul_zero,add_zero]


theorem selectedV7157Detection (test : ∀ y, d₈ y = 0 →
    ∃ m n : ℤ, IsCoprime m n ∧ (∃ i, a₀ i = m • y) ∧ (∃ j, a₀ j = n • y)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  have h : ∀ y, d₈ y = 0 → y = 0 := by
    intro y e
    obtain ⟨m,n,c,a,b⟩ := test y e
    have r := selectedV7157Bezout y m n c a b
    change y - a₀ (d₈ y) = 0 at r
    rwa [e,map_zero,sub_zero] at r
  exact ⟨h,⟨AddEquiv.ofBijective a₀ (selectedV7138Complete.mpr h)⟩⟩

theorem selectedV7157Overlap {Y : Type} [TopologicalSpace Y] (q : K _⦋m⦌)
    (p : K.nonDegenerate n) (u : C(Y,S₂ m)) (y : Y)
    (f g : ⦋n⦌ ⟶ ⦋m⦌) (ne : f ≠ g) (a : K.map f.op q = p.val)
    (b : K.map g.op q = p.val) (h : ∀ i, (u y).val (f i) ≠ 0)
    (k : ∀ i, (u y).val (g i) ≠ 0) :
    ∀ᶠ z in 𝓝 y, ¬ ∃! r : ⦋n⦌ ⟶ ⦋m⦌, K.map r.op q = p.val ∧
      ∀ i, (u z).val (r i) ≠ 0 := by
  filter_upwards [((selectedV7148Open f).preimage u.continuous).mem_nhds h,
    ((selectedV7148Open g).preimage u.continuous).mem_nhds k] with z hf hg
  intro e
  exact ne (e.unique ⟨a,hf⟩ ⟨b,hg⟩)

theorem selectedV7157Blend {Y : Type} [TopologicalSpace Y]
    (v : ∀ k : ℕ, K _⦋k⦌ → C(S₂ k × Y,S₂ k))
    (nat : ∀ {a b : ℕ} (f : ⦋a⦌ ⟶ ⦋b⦌) (q : K _⦋b⦌) (x : S₂ a) (y : Y),
      M₂ f (v a (K.map f.op q) (x,y)) = v b q (M₂ f x,y)) (t : C(Y,I)) :
    ∃ w : ∀ k : ℕ, K _⦋k⦌ → C(S₂ k × Y,S₂ k),
      (∀ k q x y, w k q (x,y) = L₇ x (v k q (x,y)) (t y)) ∧
      ∀ {a b : ℕ} (f : ⦋a⦌ ⟶ ⦋b⦌) (q : K _⦋b⦌) (x : S₂ a) (y : Y),
        M₂ f (w a (K.map f.op q) (x,y)) = w b q (M₂ f x,y) := by
  let w (k : ℕ) (q : K _⦋k⦌) : C(S₂ k × Y,S₂ k) :=
    ⟨fun z => L₇ z.1 (v k q z) (t z.2),by
      apply Continuous.subtype_mk
      change Continuous (fun z : S₂ k × Y =>
        (1-(t z.2).val) • z.1.val + (t z.2).val • (v k q z).val)
      fun_prop⟩
  refine ⟨w,fun _ _ _ _ => rfl,?_⟩
  intro a b f q x y
  change M₂ f (L₇ x (v a (K.map f.op q) (x,y)) (t y)) =
    L₇ (M₂ f x) (v b q (M₂ f x,y)) (t y)
  rw [selectedV7147Affine,nat]

open scoped Classical

theorem selectedV7157Approx (γ : Γ₈) (s : Finset I)
    (cov : ∀ y, ∃ (j : Tri s) (x : S₂ 2), A₅ s j x = y)
    (q : D₂ 3) (u : Tri s → C(S₂ 2,S₂ 3)) (g : Tri s → (⦋2⦌ ⟶ ⦋3⦌))
    (start : ∀ j x, R₇ N₂ q (u j x) = e₈ γ (A₅ s j x))
    (rim : ∀ j x, A₅ s j x ∈ b₉ → u j x = M₂ (g j) x)
    (allow : T₈ → ∀ k : ℕ, (⦋k⦌ ⟶ ⦋3⦌) → Prop)
    (uniq : ∀ y, SelectedV7154Unique (K := N₂) q (allow y))
    (mem : ∀ j x, u j x ∈ SelectedV7154Range (K := N₂) q (allow (A₅ s j x)))
    (endpt : ∀ i j x y, A₅ s i x = A₅ s j y → M₂ (g i) x = M₂ (g j) y) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (A₅ s j x) = R₇ N₂ ((N₂).map (g j).op q) x := by
  apply selectedV7151Approx γ (A₅ s) cov (fun _ => 3) (fun _ => q) u g start rim
  intro i j x y e
  have b := mem j y
  rw [← e] at b
  have a : u i x = u j y := selectedV7154Injective (K := N₂) q _ (uniq _) (mem i x) b
    ((start i x).trans ((congrArg (e₈ γ) e).trans (start j y).symm))
  have hid : (N₂).map (𝟙 ⦋3⦌).op q = q := by
    simp
  apply Relation.EqvGen.rel
  exact Or.inr ⟨3,q,𝟙 _,𝟙 _,hid,hid,congrArg (M₂ (𝟙 ⦋3⦌)) a,
    congrArg (M₂ (𝟙 ⦋3⦌)) (endpt i j x y e)⟩

theorem selectedV7157Double (p : Fin 6 → D₂ 2) (inj : Function.Injective p)
    (q r : D₂ 3) (cover : ∀ i, (∃ j : Fin 4, (N₂).δ j q = p i) ∨
      (∃ j : Fin 4, (N₂).δ j r = p i)) :
    (∃ i, (¬ ∃ j : Fin 4, (N₂).δ j q = p i) ∧ ∃ j : Fin 4, (N₂).δ j r = p i) ∧
    (∃ i, (¬ ∃ j : Fin 4, (N₂).δ j r = p i) ∧ ∃ j : Fin 4, (N₂).δ j q = p i) := by
  have h (t : D₂ 3) : ∃ i, ¬ ∃ j : Fin 4, (N₂).δ j t = p i := by
    by_contra! k
    exact selectedV7156Obstruction p inj ⟨t,k⟩
  obtain ⟨i,a⟩ := h q
  obtain ⟨j,b⟩ := h r
  exact ⟨⟨i,a,(cover i).resolve_left a⟩,⟨j,b,(cover j).resolve_right b⟩⟩

theorem selectedV7157Relative (q : K _⦋m⦌) (f : ⦋n⦌ ⟶ ⦋m⦌)
    (u v : C(S₂ n,S₂ m)) (rim : ∀ x ∈ R₂ n, u x = v x)
    (face : ∀ x ∈ R₂ n, v x = M₂ f x) :
    ((R₇ K q).comp u).HomotopicRel ((R₇ K q).comp v) (R₂ n) := by
  exact (selectedV7154Relative (K := K) q f u
    (fun x h => (rim x h).trans (face x h))).trans
      (selectedV7154Relative (K := K) q f v face).symm

theorem selectedV7157Blind :
    ∃ F : ℤ → ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂), Function.Injective F ∧
      ∀ i j,
      prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ F i = prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ F j ∧
      ∀ v : (Δ[2] : SSet.{0}) _⦋0⦌,
        prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ F i = prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ F j := by
  let P : (Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ Δ[2] := prod.snd
  refine ⟨fun i => P ≫ (Sph₃ i).map,?_,?_⟩
  · intro i j e
    let f := Sph₃ i
    let g := Sph₃ j
    have u := congrArg (fun a : (Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂ =>
      prod.lift (𝟙 _) (𝟙 _) ≫ a) e
    simp only [P,← Category.assoc,prod.lift_snd,Category.id_comp] at u
    have z : f = g := by
      apply SSet.RelativeMorphism.ext
      exact u
    exact selectedV7124Bijection.1 z
  intro i j
  let f := Sph₃ i
  let g := Sph₃ j
  constructor
  · have e : (SSet.boundary 2).ι ≫ f.map = (SSet.boundary 2).ι ≫ g.map :=
      f.comm.trans g.comm.symm
    change prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ (P ≫ f.map) = prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ (P ≫ g.map)
    rw [show P = prod.snd from rfl,← Category.assoc,← Category.assoc,prod.map_snd,Category.assoc,Category.assoc,e]
  intro v
  change prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ (P ≫ f.map) = prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ (P ≫ g.map)
  have e : f.map.app (op ⦋0⦌) v = g.map.app (op ⦋0⦌) v :=
    (selectedV7133Point _).trans (selectedV7133Point _).symm
  simp only [P,← Category.assoc,prod.lift_snd,SSet.const_comp,e]


local notation "s₀" => selectedV7128Shift (X := X₀) o₀
local notation "cl₈" => selectedV7128Class

theorem selectedV7157Read (γ : Γ₈) (y : G₀) (h : s₀ y.toMul = cl₈ γ) :
    SelectedV7157Word γ ↔ ρ₇ y = 0 := by
  rw [(selectedV7157Projection y).2.2]
  constructor
  · rintro ⟨i,e⟩
    refine ⟨i,?_⟩
    have r : (a₀ i).toMul = y.toMul := by
      apply (s₀).injective
      rw [selectedV7130Read,h]
      exact (selectedV7130Eq _ _).mpr e.symm
    exact congrArg Additive.ofMul r
  rintro ⟨i,rfl⟩
  refine ⟨i,(selectedV7130Eq _ _).mp ?_⟩
  exact h.symm.trans (selectedV7130Read i)

theorem selectedV7157Localize (γ : Γ₈) (y : G₀) (h : s₀ y.toMul = cl₈ γ)
    (ne : ρ₇ y ≠ 0) (s : Finset I) (hs : (0 : I) ∈ s) (ht : (1 : I) ∈ s)
    (u : ∀ a : I, Path z₀ (γ a)) (first : u 0 = P₇ γ 0)
    (last : u 1 = (Path.refl z₀).cast rfl γ.target) :
    ∃ a b, Gap s a b ∧ ∃ z : G₀,
      s₀ z.toMul = cl₈ (((u a).trans (γ.subpath a b)).trans (u b).symm) ∧ ρ₇ z ≠ 0 := by
  by_contra bad
  apply ne
  apply (selectedV7157Read γ y h).mp
  apply selectedV7157Product γ s hs ht u first last
  intro a b gap
  let p := ((u a).trans (γ.subpath a b)).trans (u b).symm
  let z : G₀ := Additive.ofMul ((s₀).symm (cl₈ p))
  have e : s₀ z.toMul = cl₈ p := (s₀).apply_symm_apply (cl₈ p)
  apply (selectedV7157Read p z e).mpr
  by_contra nz
  exact bad ⟨a,b,gap,z,e,nz⟩

#print axioms selectedV7157Grid
#print axioms selectedV7157Prefix
#print axioms selectedV7157Cut
#print axioms selectedV7157End
#print axioms SelectedV7157Cell
#print axioms selectedV7157Strip
#print axioms SelectedV7157Word
#print axioms selectedV7157Product
#print axioms selectedV7157Kernel
#print axioms selectedV7157Residual
#print axioms selectedV7157Projection
#print axioms selectedV7157Bezout
#print axioms selectedV7157Detection
#print axioms selectedV7157Overlap
#print axioms selectedV7157Blend
#print axioms selectedV7157Approx
#print axioms selectedV7157Double
#print axioms selectedV7157Relative
#print axioms selectedV7157Blind
#print axioms selectedV7157Read
#print axioms selectedV7157Localize
end
end KUOS.Architecture.QiC60KanV7157
