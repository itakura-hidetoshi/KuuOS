import KUOS.Architecture.QiC60KanV7_165
import KUOS.Architecture.DependentOriginationEtaV139

/-! Finite common simplices and relative interpolation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7166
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
open scoped Classical


local notation "P₇" => selectedV7157Prefix

local notation "C₉" => selectedV7159Class


local notation "W₉" => selectedV7159Piece
local notation "L₉" => selectedV7159Level
local notation "Pair₉" => selectedV7159Pair


local notation "T₀" => selectedV7160Tail

local notation "J₁" => selectedV7161Jump





local notation "P₂" => (ℤ × ℤ)
local notation "bd" => selectedV7120D
local notation "act₂" => selectedV7120Act

theorem selectedV7166Invert (g : ℤ) (x : P₂) : act₂ (-g) (act₂ g x) = x := by
  rw [← (selectedV7120Action (-g) g x 0).2.1,neg_add_cancel,
    (selectedV7120Action 0 0 x 0).1]

theorem selectedV7166Build {A : Type} [LinearOrder A]
    (g : A → ℤ) (b : A → A → P₂) (diag : ∀ i, b i i = 0) :
    ∃ q : SelectedV7120Data A,
      (∀ i j, i ≤ j → q.val.1 i j = g j - g i + bd (b i j)) ∧
      ∀ i j k, i ≤ j → j ≤ k →
        q.val.2 i j k = act₂ (-(g i)) (b i j + b j k - b i k) := by
  let E := fun i j => if i ≤ j then g j - g i + bd (b i j) else 0
  let F := fun i j k => if i ≤ j ∧ j ≤ k then
    act₂ (-(g i)) (b i j + b j k - b i k) else 0
  have z (a : ℤ) : act₂ a 0 = 0 := by
    unfold selectedV7120Act
    split <;> rfl
  have e (i j) (h : j ≤ i) : E i j = 0 := by
    by_cases l : i ≤ j
    · have t := le_antisymm l h
      subst j
      simp [E,diag]
    exact if_neg l
  have f (i j k) (h : j ≤ i ∨ k ≤ j) : F i j k = 0 := by
    by_cases l : i ≤ j ∧ j ≤ k
    · unfold F
      rw [if_pos l]
      rcases h with h|h
      · rw [le_antisymm l.1 h,diag,zero_add,sub_self,z]
      rw [le_antisymm l.2 h,diag,add_zero,sub_self,z]
    exact if_neg l
  have tri (i j k) (h : i ≤ j) (l : j ≤ k) :
      SelectedV7120Triangle (E i j) (E j k) (E i k) (F i j k) := by
    unfold SelectedV7120Triangle E F
    rw [if_pos h,if_pos l,if_pos (h.trans l),if_pos (And.intro h l),
      (selectedV7120Crossed _ _ 0).1,map_sub,map_add]
    abel
  have tet (i j k l) (h : i ≤ j) (r : j ≤ k) (s : k ≤ l) :
      SelectedV7120Tetra (E i j) (F i j k) (F i k l) (F j k l) (F i j l) := by
    unfold SelectedV7120Tetra E F
    rw [if_pos h,if_pos (And.intro h r),if_pos (And.intro (h.trans r) s),
      if_pos (And.intro r s),if_pos (And.intro h (r.trans s))]
    have move (x : P₂) : act₂ (g j - g i + bd (b i j)) (act₂ (-(g j)) x) =
        act₂ (-(g i)) x := by
      rw [← (selectedV7120Action _ _ x 0).2.1,
        show g j - g i + bd (b i j) + -(g j) = -(g i) + bd (b i j) by abel,
        (selectedV7120Action _ _ x 0).2.1,(selectedV7120Crossed 0 (b i j) x).2,
        add_sub_cancel_left]
    rw [move,← (selectedV7120Action _ 0 _ _).2.2,← (selectedV7120Action _ 0 _ _).2.2]
    congr 1
    abel
  exact ⟨⟨(E,F),e,f,tri,tet⟩,fun _ _ h => if_pos h,
    fun _ _ _ h l => if_pos ⟨h,l⟩⟩

theorem selectedV7166Restrict {A : Type} [LinearOrder A]
    (g : A → ℤ) (b : A → A → P₂) (q : SelectedV7120Data A)
    (e : ∀ i j, i ≤ j → q.val.1 i j = g j - g i + bd (b i j))
    (t : ∀ i j k, i ≤ j → j ≤ k →
      q.val.2 i j k = act₂ (-(g i)) (b i j + b j k - b i k))
    (r : D₂ m) (f : Fin (m+1) →o A)
    (u : ∀ i, g (f i) = r.val.1 0 i)
    (v : ∀ i j, b (f i) (f j) = r.val.2 0 i j) :
    selectedV7120Pull f q = r := by
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    change q.val.1 (f i) (f j) = r.val.1 i j
    rcases le_total i j with h|h
    · rw [e _ _ (f.monotone h),u,u,v]
      have z := r.property.2.2.1 0 i j (Fin.zero_le i) h
      unfold SelectedV7120Triangle at z
      omega
    rw [q.property.1 _ _ (f.monotone h),r.property.1 _ _ h]
  funext i j k
  change q.val.2 (f i) (f j) (f k) = r.val.2 i j k
  by_cases h : i ≤ j ∧ j ≤ k
  · rw [t _ _ _ (f.monotone h.1) (f.monotone h.2),u,v,v,v]
    have z := r.property.2.2.2 0 i j k (Fin.zero_le i) h.1 h.2
    unfold SelectedV7120Tetra at z
    rw [z,add_sub_cancel_right,selectedV7166Invert]
  have l : j ≤ i ∨ k ≤ j := by omega
  rw [q.property.2.1 _ _ _ (l.imp (fun a => f.monotone a) (fun a => f.monotone a)),
    r.property.2.1 _ _ _ l]

theorem selectedV7166Join (q : N₂ _⦋m⦌) (r : N₂ _⦋n⦌) :
    ∃ (w : N₂ _⦋m+n+1⦌) (f : ⦋m⦌ ⟶ ⦋m+n+1⦌) (g : ⦋n⦌ ⟶ ⦋m+n+1⦌),
      (N₂).map f.op w = q ∧ (N₂).map g.op w = r ∧
      ∀ i j, (f i).val < (g j).val := by
  let A := Fin (m+n+1+1)
  let l : Fin (m+1) →o A :=
    ⟨fun i => ⟨i.val,by omega⟩,fun _ _ h => h⟩
  let p : Fin (n+1) →o A :=
    ⟨fun i => ⟨m+1+i.val,by omega⟩,fun _ _ h => Nat.add_le_add_left h _⟩
  let L := fun i : A => if h : i.val < m+1 then (⟨i.val,h⟩ : Fin (m+1)) else 0
  let R := fun i : A => (⟨i.val - (m+1),by unfold A at i; omega⟩ : Fin (n+1))
  have ll (i) : L (l i) = i := by
    apply Fin.ext
    change (if h : i.val < m+1 then (⟨i.val,h⟩ : Fin (m+1)) else 0).val = i.val
    rw [dif_pos i.isLt]
  have lr (i) : L (p i) = 0 := by
    unfold L
    exact dif_neg (show ¬ m+1+i.val < m+1 by omega)
  have rl (i) : R (l i) = 0 := by
    apply Fin.ext
    change i.val - (m+1) = 0
    omega
  have rr (i) : R (p i) = i := by
    apply Fin.ext
    change m+1+i.val - (m+1) = i.val
    omega
  let Q : D₂ m := q
  let T : D₂ n := r
  let a := fun i => Q.val.1 0 (L i) + T.val.1 0 (R i)
  let b := fun i j => Q.val.2 0 (L i) (L j) + T.val.2 0 (R i) (R j)
  have diag (i) : b i i = 0 := by
    unfold b
    rw [Q.property.2.1 _ _ _ (.inr le_rfl),T.property.2.1 _ _ _ (.inr le_rfl),add_zero]
  obtain ⟨w,e,t⟩ := selectedV7166Build a b diag
  refine ⟨w,SimplexCategory.Hom.mk l,SimplexCategory.Hom.mk p,?_,?_,?_⟩
  · apply selectedV7166Restrict a b w e t Q l
    · intro i
      simp only [a,ll,rl,T.property.1 0 0 le_rfl,add_zero]
    intro i j
    simp only [b,ll,rl,T.property.2.1 0 0 0 (.inr le_rfl),add_zero]
  · apply selectedV7166Restrict a b w e t T p
    · intro i
      simp only [a,lr,rr,Q.property.1 0 0 le_rfl,zero_add]
    intro i j
    simp only [b,lr,rr,Q.property.2.1 0 0 0 (.inr le_rfl),zero_add]
  intro i j
  change Fin (m+1) at i
  change Fin (n+1) at j
  change i.val < m+1+j.val
  omega


theorem selectedV7166Finite (K : SSet.{0}) (S : Set (SSet.toTop.obj K)) (hK : IsCompact S) :
    ∃ s : Finset (Σ i : ℕ, K _⦋i⦌), ∀ x ∈ S, ∃ (j : ↥s) (u : S₂ j.val.1),
      u ∉ R₂ j.val.1 ∧ R₇ K j.val.2 u = x := by
  classical
  obtain ⟨c,read,closed⟩ := selectedV7143Code K
  let label : (SSet.toTop.obj K) → (Σ i : ℕ, K _⦋i⦌) := fun x => (c x).1
  let H := label '' S
  have witness (i : ↥H) : ∃ x ∈ S, label x = i.val := i.property
  choose f hf e using witness
  let W := fun j : (Σ i : ℕ, K _⦋i⦌) => (c ⁻¹' setOf (fun z : (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1) => z ∈ Set.range (fun i : ↥H => c (f i)) ∧ z.1 ≠ j))ᶜ
  have o (j : (Σ i : ℕ, K _⦋i⦌)) : IsOpen (W j) := by
    refine (closed (setOf (fun z : (Σ j : (Σ i : ℕ, K _⦋i⦌), S₂ j.1) => z ∈ Set.range (fun i : ↥H => c (f i)) ∧ z.1 ≠ j)) ?_).isOpen_compl
    intro x hx y hy h
    change x ∈ Set.range (fun i : ↥H => c (f i)) ∧ x.1 ≠ j at hx
    change y ∈ Set.range (fun i : ↥H => c (f i)) ∧ y.1 ≠ j at hy
    change x.1 = y.1 at h
    obtain ⟨a,rfl⟩ := hx.1
    obtain ⟨b,rfl⟩ := hy.1
    have eq : a = b := Subtype.ext ((e a).symm.trans (h.trans (e b)))
    rw [eq]
  obtain ⟨s,hs⟩ := hK.elim_finite_subcover W o (fun x _ =>
    Set.mem_iUnion.mpr ⟨label x,fun h => h.2 rfl⟩)
  have cover (x : (SSet.toTop.obj K)) (hx : x ∈ S) : label x ∈ s := by
    let i : ↥H := ⟨label x,⟨x,hx,rfl⟩⟩
    obtain ⟨j,hj⟩ := Set.mem_iUnion.mp (hs (hf i))
    obtain ⟨m,a⟩ := Set.mem_iUnion.mp hj
    have l : label (f i) = j := by
      by_contra ne
      exact a ⟨⟨i,rfl⟩,ne⟩
    have u : label x = j := (e i).symm.trans l
    rwa [u]
  refine ⟨s,?_⟩
  intro x hx
  exact ⟨⟨label x,cover x hx⟩,(c x).2,(read x).2,(read x).1⟩

theorem selectedV7166Base (n : ℕ) (t : S₂ n) : R₇ N₂ (selectedV7124Base n) t = o₀ := by
  let f : ⦋n⦌ ⟶ ⦋0⦌ := SimplexCategory.Hom.mk (OrderHom.const _ (0 : Fin 1))
  let x : (N₂) _⦋0⦌ := selectedV7124Base 0
  change R₇ N₂ ((N₂).map f.op x) t = _
  rw [selectedV7143Unit]
  let a := (sSetTopAdj.unit.app N₂).app (op ⦋0⦌) x
  change TopCat.toSSetObjEquiv X₀ (op ⦋0⦌) a (M₂ f t) = TopCat.toSSetObj₀Equiv a
  obtain ⟨y,h⟩ := (TopCat.toSSetObj₀Equiv (X := X₀)).symm.surjective a
  rw [← h]
  rfl

theorem selectedV7166Common (γ : Γ₈) :
    ∃ s : Finset (Σ i : ℕ, (N₂) _⦋i⦌), ∀ x : T₈,
      ∃ (j : ↥s) (u v : S₂ j.val.1),
        R₇ N₂ j.val.2 u = e₈ (γ.trans γ) x ∧
        R₇ N₂ j.val.2 v = e₈ ((γ.trans γ).trans γ) x ∧
        (x ∈ b₉ → u = v ∧ ∀ z, R₇ N₂ j.val.2 z = o₀) := by
  let F := e₈ (γ.trans γ)
  let G := e₈ ((γ.trans γ).trans γ)
  obtain ⟨s,h⟩ := selectedV7166Finite N₂ (Set.range F ∪ Set.range G)
    ((isCompact_range F.continuous).union (isCompact_range G.continuous))
  let J := ↥s × ↥s
  choose w f g hw hg _ using fun i : J => selectedV7166Join i.1.val.2 i.2.val.2
  let W : J → (Σ i : ℕ, (N₂) _⦋i⦌) :=
    fun i => ⟨i.1.val.1+i.2.val.1+1,w i⟩
  let B : (Σ i : ℕ, (N₂) _⦋i⦌) := ⟨1,selectedV7124Base 1⟩
  let S := insert B (Finset.univ.image W)
  refine ⟨S,?_⟩
  intro x
  by_cases b : x ∈ b₉
  · refine ⟨⟨B,Finset.mem_insert_self _ _⟩,V₅ 0,V₅ 0,?_,?_,fun _ => ⟨rfl,selectedV7166Base 1⟩⟩
    · exact (selectedV7166Base 1 _).trans (selectedV7146Rim _ x b).symm
    exact (selectedV7166Base 1 _).trans (selectedV7146Rim _ x b).symm
  obtain ⟨i,u,_,l⟩ := h (F x) (.inl ⟨x,rfl⟩)
  obtain ⟨j,v,_,r⟩ := h (G x) (.inr ⟨x,rfl⟩)
  let p : J := (i,j)
  have mem : W p ∈ S := Finset.mem_insert_of_mem
    (Finset.mem_image.mpr ⟨p,Finset.mem_univ _,rfl⟩)
  refine ⟨⟨W p,mem⟩,M₂ (f p) u,M₂ (g p) v,?_,?_,fun e => (b e).elim⟩
  · exact (selectedV7143Unit N₂ (f p) (w p) u).symm.trans
      ((congrArg (fun q => R₇ N₂ q u) (hw p)).trans l)
  exact (selectedV7143Unit N₂ (g p) (w p) v).symm.trans
    ((congrArg (fun q => R₇ N₂ q v) (hg p)).trans r)

theorem selectedV7166Line (γ : Γ₈) :
    ∃ s : Finset (Σ i : ℕ, (N₂) _⦋i⦌),
      ∃ H : ∀ x : T₈, Path (e₈ (γ.trans γ) x) (e₈ ((γ.trans γ).trans γ) x),
        (∀ x ∈ b₉, ∀ t, H x t = o₀) ∧
        ∀ x, ∃ (j : ↥s) (u v : S₂ j.val.1), ∀ t,
          H x t = R₇ N₂ j.val.2 (L₇ u v t) := by
  obtain ⟨s,h⟩ := selectedV7166Common γ
  choose j u v l r b using h
  let H (x : T₈) : Path (e₈ (γ.trans γ) x) (e₈ ((γ.trans γ).trans γ) x) :=
    { toFun := fun t => R₇ N₂ (j x).val.2 (L₇ (u x) (v x) t)
      continuous_toFun := (R₇ N₂ (j x).val.2).continuous.comp (L₇ (u x) (v x)).continuous
      source' := (congrArg (R₇ N₂ (j x).val.2) (L₇ (u x) (v x)).source).trans (l x)
      target' := (congrArg (R₇ N₂ (j x).val.2) (L₇ (u x) (v x)).target).trans (r x) }
  exact ⟨s,H,fun x hx _ => (b x hx).2 _,fun x => ⟨j x,u x,v x,fun _ => rfl⟩⟩


theorem selectedV7166Continuity {Y : Type} [TopologicalSpace Y] [CompactSpace Y] [T2Space Y]
    {J : Type} [Finite J] (F : Y → X₀) (d : J → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
    (G : ∀ j, Set (Y × S₂ (d j)))
    (cover : ∀ y, ∃ j u, (y,u) ∈ G j)
    (limit : ∀ j y u, (y,u) ∈ closure (G j) → R₇ N₂ (q j) u = F y) :
    Continuous F := by
  rw [continuous_iff_isClosed]
  intro T h
  let C := fun j => closure (G j) ∩
    ((fun p : Y × S₂ (d j) => R₇ N₂ (q j) p.2) ⁻¹' T)
  have cl (j : J) : IsClosed (C j) :=
    isClosed_closure.inter (h.preimage ((R₇ N₂ (q j)).continuous.comp continuous_snd))
  have e : F ⁻¹' T = ⋃ j, Prod.fst '' C j := by
    ext y
    constructor
    · intro hy
      obtain ⟨j,u,t⟩ := cover y
      have l := subset_closure t
      exact Set.mem_iUnion.mpr ⟨j,(y,u),⟨l,show R₇ N₂ (q j) u ∈ T from
        (limit j y u l).symm ▸ (show F y ∈ T from hy)⟩,rfl⟩
    intro hy
    obtain ⟨j,v⟩ := Set.mem_iUnion.mp hy
    obtain ⟨⟨z,u⟩,⟨b,c⟩,rfl⟩ := v
    change F z ∈ T
    rw [← limit j z u b]
    exact c
  rw [e]
  exact isClosed_iUnion_of_finite (fun j => ((cl j).isCompact.image continuous_fst).isClosed)

theorem selectedV7166Repair (γ : Γ₈)
    (H : ∀ x : T₈, Path (e₈ (γ.trans γ) x) (e₈ ((γ.trans γ).trans γ) x))
    (rim : ∀ x ∈ b₉, ∀ t, H x t = o₀)
    {J : Type} [Finite J] (d : J → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
    (G : ∀ j, Set ((I × T₈) × S₂ (d j)))
    (cover : ∀ p, ∃ j u, (p,u) ∈ G j)
    (limit : ∀ j p u, (p,u) ∈ closure (G j) → R₇ N₂ (q j) u = H p.2 p.1) :
    γ.Homotopic (Path.refl z₀) := by
  apply (selectedV7165Powers γ).mp
  apply (selectedV7146Square _ _).mpr
  exact ⟨{ toFun := fun p => H p.2 p.1
           continuous_toFun := selectedV7166Continuity _ d q G cover limit
           map_zero_left := fun x => (H x).source
           map_one_left := fun x => (H x).target
           prop' := fun t x hx => (rim x hx t).trans (selectedV7146Rim _ x hx).symm }⟩

theorem selectedV7166Obstruction (γ : Γ₈) (nz : ¬ γ.Homotopic (Path.refl z₀)) :
    ∃ (s : Finset (Σ i : ℕ, (N₂) _⦋i⦌))
      (H : ∀ x : T₈, Path (e₈ (γ.trans γ) x) (e₈ ((γ.trans γ).trans γ) x)),
      (∀ x ∈ b₉, ∀ t, H x t = o₀) ∧
      (∀ x, ∃ (j : ↥s) (u v : S₂ j.val.1), ∀ t, H x t = R₇ N₂ j.val.2 (L₇ u v t)) ∧
      ∃ (j : ↥s) (p : I × T₈) (u : S₂ j.val.1),
        (p,u) ∈ closure (setOf fun z : (I × T₈) × S₂ j.val.1 =>
          R₇ N₂ j.val.2 z.2 = H z.1.2 z.1.1) ∧ R₇ N₂ j.val.2 u ≠ H p.2 p.1 := by
  obtain ⟨s,H,b,l⟩ := selectedV7166Line γ
  refine ⟨s,H,b,l,?_⟩
  let G := fun j : ↥s => (setOf fun z : (I × T₈) × S₂ j.val.1 =>
    R₇ N₂ j.val.2 z.2 = H z.1.2 z.1.1)
  by_contra h
  apply nz
  refine selectedV7166Repair γ H b (fun j : ↥s => j.val.1) (fun j => j.val.2) G ?_ ?_
  · intro p
    obtain ⟨j,u,v,e⟩ := l p.2
    exact ⟨j,L₇ u v p.1,(e p.1).symm⟩
  intro j p u hu
  by_contra ne
  exact h ⟨j,p,u,hu,ne⟩

theorem selectedV7166Kernel
    (h : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∀ (s : Finset (Σ i : ℕ, (N₂) _⦋i⦌))
        (H : ∀ x : T₈, Path (e₈ (γ.trans γ) x) (e₈ ((γ.trans γ).trans γ) x)),
        (∀ x ∈ b₉, ∀ t, H x t = o₀) →
        (∀ x, ∃ (j : ↥s) (u v : S₂ j.val.1), ∀ t, H x t = R₇ N₂ j.val.2 (L₇ u v t)) →
        ∃ (P : ∀ x : T₈, Path (e₈ (γ.trans γ) x) (e₈ ((γ.trans γ).trans γ) x))
          (G : ∀ j : ↥s, Set ((I × T₈) × S₂ j.val.1)),
          (∀ x ∈ b₉, ∀ t, P x t = o₀) ∧ (∀ p, ∃ j u, (p,u) ∈ G j) ∧
          ∀ j p u, (p,u) ∈ closure (G j) → R₇ N₂ j.val.2 u = P p.2 p.1) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7164Kernel
  intro γ k
  obtain ⟨s,H,b,l⟩ := selectedV7166Line γ
  obtain ⟨P,G,r,c,e⟩ := h γ k s H b l
  have z := selectedV7166Repair γ P r (fun j : ↥s => j.val.1) (fun j => j.val.2) G c e
  exact ⟨fun _ => 0,fun _ => 0,(selectedV7165Audit γ k _ _).mpr ((selectedV7139Null γ).mp z)⟩

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app


theorem selectedV7166Represent {x : K _⦋0⦌} {D : Type} [Finite D]
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D) (sur : Function.Surjective val)
    (q : D → K _⦋n⦌) :
    ∃ (rep : D → SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x)) (s : Finset (S₂ n)),
      (∀ y, val (rep y) = y) ∧ ∀ y,
      (∀ t ∈ s, selectedV7128Eval (rep y).map t = R₇ K (q y) t) →
        ∃! g : SSet.PtSimplex K n x, selectedV7151Unit g = rep y := by
  letI := Fintype.ofFinite D
  choose rep e using fun y => sur y
  obtain ⟨t,h⟩ := selectedV7165Detector rep q
  refine ⟨rep,Finset.univ.image t,e,?_⟩
  intro y l
  exact (selectedV7151Rep (rep y)).mpr ⟨q y,h y (l _ (Finset.mem_image.mpr
    ⟨y,Finset.mem_univ _,rfl⟩))⟩

theorem selectedV7166Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n))
        (q : K _⦋n+1⦌), ∀ j : Fin (n+2), ∀ t : S₂ n,
          R₇ K q (F₅ j t) = selectedV7128Eval r.map (F₅ j t))
    (q : D → K _⦋n⦌)
    (pool : D → Finset (SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x)))
    (repair : ∀ y (s : Finset (S₂ n)), ∃ f ∈ pool y, val f = y ∧
      ∀ t ∈ s, selectedV7128Eval f.map t = R₇ K (q y) t) :
    Function.Bijective cmp := by
  refine ⟨selectedV7158Inject cl onto eq cmp lift,selectedV7151Surject cl val cmp nat ?_⟩
  intro y
  obtain ⟨t,h⟩ := selectedV7165Detector (fun i : ↥(pool y) => i.val) (fun _ => q y)
  obtain ⟨f,hf,v,e⟩ := repair y (Finset.univ.image t)
  let i : ↥(pool y) := ⟨f,hf⟩
  exact ⟨f,v,q y,h i (e _ (Finset.mem_image.mpr ⟨i,Finset.mem_univ _,rfl⟩))⟩

theorem selectedV7166Family {J : Type} {B Z : SSet.{0}} (A : J → SSet.{0})
    (p : ∀ j, A j ⟶ B) (f : ∀ j, A j ⟶ Z)
    (cover : ∀ n (b : B.nonDegenerate n), ∃ j x, (p j).app (op ⦋n⦌) x = b.val)
    (agree : ∀ k i j (x : (A i).obj k) (y : (A j).obj k),
      (p i).app k x = (p j).app k y → (f i).app k x = (f j).app k y) :
    ∃! g : B ⟶ Z, ∀ j, p j ≫ g = f j := by
  refine selectedV7165Family A p f ?_ agree
  intro k b
  change B _⦋k.unop.len⦌ at b
  obtain ⟨n,u,_,v,rfl⟩ := B.exists_nonDegenerate b
  obtain ⟨j,x,e⟩ := cover n v
  refine ⟨j,(A j).map u.op x,?_⟩
  exact (ConcreteCategory.congr_hom ((p j).naturality u.op) x).trans
    (congrArg (B.map u.op) e)

#print axioms selectedV7166Invert
#print axioms selectedV7166Build
#print axioms selectedV7166Restrict
#print axioms selectedV7166Join
#print axioms selectedV7166Finite
#print axioms selectedV7166Base
#print axioms selectedV7166Common
#print axioms selectedV7166Line
#print axioms selectedV7166Continuity
#print axioms selectedV7166Repair
#print axioms selectedV7166Obstruction
#print axioms selectedV7166Kernel
#print axioms selectedV7166Represent
#print axioms selectedV7166Compare
#print axioms selectedV7166Family
end
end KUOS.Architecture.QiC60KanV7166
