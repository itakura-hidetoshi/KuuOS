import KUOS.Architecture.QiC60KanV7_141

/-! Compact carriers, relative subdivision and the based comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7142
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
local notation "J₂" => (Σ n : ℕ, D₂ n)
local notation "C₂" => (Σ j : J₂, S₂ (Sigma.fst j))

def selectedV7142Read (c : C₂) : X₀ := A₂ c.1.2 c.2

def SelectedV7142Good (k : ℕ) (q : D₂ k) (v : S₂ k → C₂) : Prop :=
  (∀ x, selectedV7142Read (v x) = A₂ q x ∧ (v x).2 ∉ R₂ (v x).1.1) ∧
  ∀ T : Set C₂, Set.InjOn (fun c : C₂ => c.1) T → IsClosed (v ⁻¹' T)

theorem selectedV7142Attach (n : ℕ) (d : SelectedV7134Data N₂ C₂)
    (h : SelectedV7134Coherent n d)
    (hd : ∀ i q, SelectedV7134Old N₂ n q → SelectedV7142Good i q (d i q))
    (p : (N₂).nonDegenerate n) :
    ∃ v, SelectedV7142Good n p.val v ∧ SelectedV7134Matches n d p v := by
  classical
  obtain ⟨b,hb⟩ := selectedV7134RimValue d h p.val
  let j : J₂ := ⟨n,p.val⟩
  let raw : S₂ n → C₂ := fun x => ⟨j,x⟩
  let v : S₂ n → C₂ := fun x => if hx : x ∈ R₂ n then b ⟨x,hx⟩ else raw x
  have rim (x : S₂ n) (hx : x ∈ R₂ n) : v x = b ⟨x,hx⟩ := dif_pos hx
  have face (i : Fin (n+1)) (x : S₂ n) (hi : x.val i = 0) :
      ∃ r : ⦋n⦌ ⟶ ⦋n⦌, ¬ Epi r ∧ ∀ y : S₂ n, y.val i = 0 →
        v y = d n ((N₂).map r.op p.val) y ∧ M₂ r y = y := by
    obtain ⟨r,a,c⟩ := selectedV7134Omit i x hi
    have hr : ¬ Epi r := fun e => by
      obtain ⟨k,hk⟩ := SimplexCategory.epi_iff_surjective.mp e i
      exact a k hk
    refine ⟨r,hr,?_⟩
    intro y hy
    have fix : ∀ k, y.val k ≠ 0 → r k = k :=
      fun k hk => c k (fun e => hk (e.symm ▸ hy))
    exact ⟨(rim y ⟨i,hy⟩).trans (hb ⟨y,⟨i,hy⟩⟩ r hr fix),selectedV7134Fix r _ fix⟩
  refine ⟨v,⟨?_,?_⟩,?_⟩
  · intro x
    by_cases hx : x ∈ R₂ n
    · obtain ⟨i,hi⟩ := hx
      obtain ⟨r,hr,f⟩ := face i x hi
      obtain ⟨a,e⟩ := (hd n _ (selectedV7134Boundary r hr p.val)).1 x
      rw [(f x hi).1]
      exact ⟨a.trans ((selectedV7133Natural r.toOrderHom p.val x).trans
        (congrArg (A₂ p.val) (f x hi).2)),e⟩
    · rw [show v x = raw x from dif_neg hx]
      exact ⟨rfl,hx⟩
  · intro T inj
    let Z : Set (S₂ n) := {x | x ∉ R₂ n ∧ raw x ∈ T}
    have small : Z.Subsingleton := by
      intro x hx y hy
      have eq : raw x = raw y := inj hx.2 hy.2 rfl
      exact eq_of_heq (Sigma.mk.inj eq).2
    let B := fun i : Fin (n+1) => setOf (fun x : S₂ n => x.val i = 0) ∩ (v ⁻¹' T)
    have closed (i : Fin (n+1)) : IsClosed (B i) := by
      by_cases u : ∃ x : S₂ n, x.val i = 0
      · obtain ⟨x,hx⟩ := u
        obtain ⟨r,hr,f⟩ := face i x hx
        have eq : B i = setOf (fun y : S₂ n => y.val i = 0) ∩ (d n ((N₂).map r.op p.val) ⁻¹' T) := by
          ext y
          exact and_congr_right fun hy => by
            simp only [Set.mem_preimage,(f y hy).1]
        rw [eq]
        exact (isClosed_eq ((continuous_apply i).comp continuous_subtype_val) continuous_const).inter
          ((hd n _ (selectedV7134Boundary r hr p.val)).2 T inj)
      · have e : B i = ∅ := Set.eq_empty_iff_forall_notMem.mpr fun x hx => u ⟨x,hx.1⟩
        rw [e]
        exact isClosed_empty
    have decomp : v ⁻¹' T = Z ∪ ⋃ i, B i := by
      ext x
      constructor
      · intro hx
        by_cases e : x ∈ R₂ n
        · obtain ⟨i,hi⟩ := e
          exact .inr (Set.mem_iUnion.mpr ⟨i,hi,hx⟩)
        · change v x ∈ T at hx
          rw [show v x = raw x from dif_neg e] at hx
          exact .inl ⟨e,hx⟩
      · rintro (hx|hx)
        · change v x ∈ T
          rw [show v x = raw x from dif_neg hx.1]
          exact hx.2
        · obtain ⟨i,hi⟩ := Set.mem_iUnion.mp hx
          exact hi.2
    rw [decomp]
    exact small.finite.isClosed.union (isClosed_iUnion_of_finite closed)
  · intro i f hf x
    exact (selectedV7134RimMap d h p.val b hb f hf x).trans
      (rim _ (selectedV7134Miss f hf x)).symm

theorem selectedV7142Code :
    ∃ c : X₀ → C₂, (∀ x, selectedV7142Read (c x) = x ∧ (c x).2 ∉ R₂ (c x).1.1) ∧
      ∀ T : Set C₂, Set.InjOn (fun a : C₂ => a.1) T → IsClosed (c ⁻¹' T) := by
  let G := fun (_ : ℕ) (i : ℕ) (q : (N₂) _⦋i⦌) (v : S₂ i → C₂) => SelectedV7142Good i q v
  let z : SelectedV7134Data N₂ C₂ := fun i q x => ⟨⟨i,q⟩,x⟩
  have pull : ∀ l {i j : ℕ} (f : ⦋i⦌ ⟶ ⦋j⦌) (q : (N₂) _⦋j⦌) v,
      G l j q v → G l i ((N₂).map f.op q) (fun x => v (M₂ f x)) := by
    intro l i j f q v h
    refine ⟨fun x => ⟨((h.1 _).1.trans (selectedV7133Natural f.toOrderHom q x).symm),
      (h.1 _).2⟩,fun T a => (h.2 T a).preimage (_root_.stdSimplex.continuous_map f)⟩
  obtain ⟨a,h,g⟩ := selectedV7134Tower G z (fun _ _ _ _ u => u) pull selectedV7142Attach
  have nat : ∀ {i j : ℕ} (f : Fin (i+1) →o Fin (j+1)) (q : D₂ j) (x : S₂ i),
      a i (selectedV7120Pull f q) x = a j q (M₂ f x) := by
    intro i j f q x
    exact h (j+1) (SimplexCategory.mkHom f) q ((N₂).mem_skeleton q (by omega)) x
  obtain ⟨c,eq⟩ := selectedV7133Descend a nat
  refine ⟨c,?_,?_⟩
  · intro x
    obtain ⟨i,q,u,rfl⟩ := selectedV7133Present x
    rw [eq]
    exact (g i q).1 u
  · intro T inj
    apply isOpen_compl_iff.mp
    apply selectedV7133Open
    intro k q
    have e : (A₂ q) ⁻¹' (c ⁻¹' T)ᶜ = (a k q ⁻¹' T)ᶜ := by
      ext x
      simp only [Set.mem_preimage,Set.mem_compl_iff,eq]
    rw [e]
    exact ((g k q).2 T inj).isOpen_compl

theorem selectedV7142Compact (K : Set X₀) (hK : IsCompact K) :
    ∃ L : (N₂).Subcomplex, SSet.Finite L ∧ ∀ x ∈ K, ∃ (n : ℕ) (q : D₂ n) (u : S₂ n),
      q ∈ L.obj (op ⦋n⦌) ∧ u ∉ R₂ n ∧ A₂ q u = x := by
  classical
  obtain ⟨c,read,closed⟩ := selectedV7142Code
  let label : X₀ → J₂ := fun x => (c x).1
  let H := label '' K
  have witness (i : ↥H) : ∃ x ∈ K, label x = i.val := i.property
  choose f hf e using witness
  let W := fun j : J₂ => (c ⁻¹' setOf (fun z : C₂ => z ∈ Set.range (fun i : ↥H => c (f i)) ∧ z.1 ≠ j))ᶜ
  have o (j : J₂) : IsOpen (W j) := by
    refine (closed (setOf (fun z : C₂ => z ∈ Set.range (fun i : ↥H => c (f i)) ∧ z.1 ≠ j)) ?_).isOpen_compl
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
  have cover (x : X₀) (hx : x ∈ K) : label x ∈ s := by
    let i : ↥H := ⟨label x,⟨x,hx,rfl⟩⟩
    obtain ⟨j,hj⟩ := Set.mem_iUnion.mp (hs (hf i))
    obtain ⟨m,a⟩ := Set.mem_iUnion.mp hj
    have l : label (f i) = j := by
      by_contra ne
      exact a ⟨⟨i,rfl⟩,ne⟩
    have u : label x = j := (e i).symm.trans l
    rwa [u]
  let B : ↥s → (N₂).Subcomplex := fun i =>
    SSet.Subcomplex.ofSimplex (X := N₂) (n := i.val.1) i.val.2
  refine ⟨⨆ i, B i,(SSet.finite_iSup_iff B).mpr ?_,?_⟩
  · intro i
    unfold B
    infer_instance
  · intro x hx
    let i : ↥s := ⟨label x,cover x hx⟩
    refine ⟨(c x).1.1,(c x).1.2,(c x).2,?_,(read x).2,(read x).1⟩
    exact (SSet.Subcomplex.ofSimplex_le_iff (X := N₂) (n := i.val.1) i.val.2 _).mp
      (le_iSup B i)

def SelectedV7142Inside (L : (N₂).Subcomplex) (x : X₀) : Prop :=
  ∃ (n : ℕ) (q : D₂ n) (u : S₂ n), q ∈ L.obj (op ⦋n⦌) ∧ u ∉ R₂ n ∧ A₂ q u = x

theorem selectedV7142Square (F : C(T₈,X₀)) :
    ∃ L : (N₂).Subcomplex, SSet.Finite L ∧ ∀ x, SelectedV7142Inside L (F x) := by
  obtain ⟨L,h,k⟩ := selectedV7142Compact (Set.range F) (isCompact_range F.continuous)
  exact ⟨L,h,fun x => k _ ⟨x,rfl⟩⟩

theorem selectedV7142Grid {ι : Type} (F : C(T₈,X₀)) (V : ι → Set X₀)
    (o : ∀ i, IsOpen (V i)) (h : ∀ x, ∃ i, F x ∈ V i) :
    ∃ t : ℕ → I, t 0 = 0 ∧ Monotone t ∧ (∃ n, ∀ k ≥ n, t k = 1) ∧
      ∀ k, ∃ r : ℕ → I, r 0 = 0 ∧ Monotone r ∧ (∃ n, ∀ l ≥ n, r l = 1) ∧
        ∀ l, ∃ i, ∀ a ∈ Set.Icc (t k) (t (k+1)), ∀ b ∈ Set.Icc (r l) (r (l+1)),
          F (a,b) ∈ V i := by
  let P (a : I) (U : Set I) := IsOpen U ∧ a ∈ U ∧
    ∃ r : ℕ → I, r 0 = 0 ∧ Monotone r ∧ (∃ n, ∀ l ≥ n, r l = 1) ∧
      ∀ l, ∃ i, ∀ x ∈ U, ∀ y ∈ Set.Icc (r l) (r (l+1)), F (x,y) ∈ V i
  have localP (a : I) : ∃ U, P a U := by
    have rect (b : I) : ∃ (i : ι) (U W : Set I), IsOpen U ∧ a ∈ U ∧ IsOpen W ∧ b ∈ W ∧
        ∀ x ∈ U, ∀ y ∈ W, F (x,y) ∈ V i := by
      obtain ⟨i,hi⟩ := h (a,b)
      have sub : ({a} : Set I) ×ˢ ({b} : Set I) ⊆ F ⁻¹' V i := by
        rintro ⟨x,y⟩ ⟨hx,hy⟩
        change x = a at hx
        change y = b at hy
        subst x
        subst y
        exact hi
      obtain ⟨U,W,u,w,ma,mb,e⟩ := generalized_tube_lemma isCompact_singleton
        isCompact_singleton ((o i).preimage F.continuous) sub
      exact ⟨i,U,W,u,ma rfl,w,mb rfl,fun x hx y hy => e (show (x,y) ∈ U ×ˢ W from ⟨hx,hy⟩)⟩
    choose i U W u m w b f using rect
    obtain ⟨s,hs⟩ := isCompact_univ.elim_finite_subcover W w (fun y _ =>
      Set.mem_iUnion.mpr ⟨y,b y⟩)
    let A := ⋂ j ∈ s, U j
    have ha : IsOpen A := isOpen_biInter_finset (fun j _ => u j)
    have ma : a ∈ A := Set.mem_iInter₂.mpr fun j _ => m j
    obtain ⟨r,z,p,d,e⟩ := exists_monotone_Icc_subset_open_cover_unitInterval
      (fun j : ↥s => w j.val) (by
        intro y hy
        obtain ⟨j,hj⟩ := Set.mem_iUnion.mp (hs hy)
        obtain ⟨m',v⟩ := Set.mem_iUnion.mp hj
        exact Set.mem_iUnion.mpr ⟨⟨j,m'⟩,v⟩)
    refine ⟨A,ha,ma,r,z,p,d,?_⟩
    intro l
    obtain ⟨j,hj⟩ := e l
    exact ⟨i j.val,fun x hx y hy => f j.val x (Set.mem_iInter₂.mp hx j.val j.property) y (hj hy)⟩
  choose U u using localP
  obtain ⟨t,z,m,d,e⟩ := exists_monotone_Icc_subset_open_cover_unitInterval
    (fun a => (u a).1) (fun a _ => Set.mem_iUnion.mpr ⟨a,(u a).2.1⟩)
  refine ⟨t,z,m,d,?_⟩
  intro k
  obtain ⟨a,ha⟩ := e k
  obtain ⟨r,z',m',d',p⟩ := (u a).2.2
  refine ⟨r,z',m',d',?_⟩
  intro l
  obtain ⟨i,hi⟩ := p l
  exact ⟨i,fun x hx => hi x (ha hx)⟩

local notation "x₂" => (selectedV7124Base 0 : (N₂) _⦋0⦌)
local notation "P₂" => SSet.PtSimplex N₂ 2 x₂
local notation "s₀" => selectedV7128Shift (X := X₀) o₀
local notation "p₇" => selectedV7131Proj selectedV7131Real selectedV7129Proj

def selectedV7142Unit (f : P₂) : G₀ :=
  selectedV7128Two (X := X₀) (x := (sSetTopAdj.unit.app N₂).app _ x₂) (selectedV7124Unit f)

theorem selectedV7142ReadUnit (n : ℤ) :
    selectedV7142Unit (selectedV7124Sphere n) = a₀ n := rfl

theorem selectedV7142Reflect (f g : P₂) :
    selectedV7142Unit f = selectedV7142Unit g ↔ Nonempty (SSet.PtSimplex.RelStruct f g 2) := by
  obtain ⟨i,rfl⟩ := selectedV7124Bijection.surjective f
  obtain ⟨j,rfl⟩ := selectedV7124Bijection.surjective g
  rw [selectedV7142ReadUnit,selectedV7142ReadUnit,selectedV7124Rel,selectedV7137Injective.eq_iff]

theorem selectedV7142Reduce (γ : Γ₈) (f : P₂)
    (h : γ.Homotopic (selectedV7128Double (selectedV7124Unit f))) :
    ∃! n : ℤ, γ.Homotopic (w₀ n) := by
  obtain ⟨n,rfl⟩ := selectedV7124Bijection.surjective f
  refine ⟨n,h,?_⟩
  intro m hm
  apply selectedV7137Injective
  change (a₀ m).toMul = (a₀ n).toMul
  apply (s₀).injective
  rw [selectedV7130Read,selectedV7130Read,selectedV7130Eq]
  exact hm.symm.trans h

def SelectedV7142FiniteApprox : Prop :=
  ∀ (γ : Γ₈) (L : (N₂).Subcomplex), SSet.Finite L →
    (∀ x, SelectedV7142Inside L (e₈ γ x)) →
    ∃ f : P₂, γ.Homotopic (selectedV7128Double (selectedV7124Unit f))

theorem selectedV7142FiniteIff :
    SelectedV7142FiniteApprox ↔ Function.Surjective selectedV7142Unit := by
  constructor
  · intro h y
    obtain ⟨γ,e⟩ := selectedV7130Onto (s₀ y.toMul)
    obtain ⟨L,fin,k⟩ := selectedV7142Square (e₈ γ)
    obtain ⟨f,a⟩ := h γ L fin k
    obtain ⟨n,b,_⟩ := selectedV7142Reduce γ f a
    refine ⟨selectedV7124Sphere n,?_⟩
    rw [selectedV7142ReadUnit]
    change (a₀ n).toMul = y.toMul
    apply (s₀).injective
    rw [selectedV7130Read,← e,selectedV7130Eq]
    exact b.symm
  · intro h γ _ _ _
    obtain ⟨f,e⟩ := h (Additive.ofMul ((s₀).symm (selectedV7128Class γ)))
    obtain ⟨n,rfl⟩ := selectedV7124Bijection.surjective f
    rw [selectedV7142ReadUnit] at e
    refine ⟨selectedV7124Sphere n,?_⟩
    change γ.Homotopic (w₀ n)
    rw [← selectedV7130Eq,← selectedV7130Read,e]
    exact ((s₀).apply_symm_apply _).symm

theorem selectedV7142Comparison :
    Function.Surjective selectedV7142Unit ↔ Function.Bijective a₀ := by
  constructor
  · intro h
    refine ⟨selectedV7137Injective,?_⟩
    intro y
    obtain ⟨f,e⟩ := h y
    obtain ⟨n,rfl⟩ := selectedV7124Bijection.surjective f
    exact ⟨n,e⟩
  · intro h y
    obtain ⟨n,e⟩ := h.surjective y
    exact ⟨selectedV7124Sphere n,e⟩

theorem selectedV7142Normal (U G : C(T₈,Z₉)) (bd : ∀ x ∈ b₉, U x = z₉)
    (h : SelectedV7141Form U G) :
    ∃ (γ : Γ₈) (L : (N₂).Subcomplex), e₈ γ = (q₉).comp G ∧ SelectedV7139Closed γ ∧
      SSet.Finite L ∧ (∀ x, SelectedV7142Inside L (e₈ γ x)) ∧
      ((∃ f : P₂, γ.Homotopic (selectedV7128Double (selectedV7124Unit f))) ↔
        U.HomotopicRel (ContinuousMap.const _ z₉) b₉) := by
  obtain ⟨p,_,_⟩ := selectedV7141Walls U G bd h
  have eq : (q₉).comp G = (q₉).comp U := ContinuousMap.ext fun x => congrArg p₇ (p x)
  obtain ⟨γ,e⟩ := selectedV7139Represent ((q₉).comp U)
    (fun x k => (congrArg q₉ (bd x k)).trans selectedV7138Proj)
  obtain ⟨L,fin,k⟩ := selectedV7142Square (e₈ γ)
  have closed : SelectedV7139Closed γ := ⟨U,bd,e.symm⟩
  refine ⟨γ,L,e.trans eq.symm,closed,fin,k,?_⟩
  rw [selectedV7139Reflect U bd,← e,← selectedV7139Null]
  have unit : (Path.refl z₀).Homotopic (w₀ 0) := by
    rw [← selectedV7130Eq,← selectedV7130Read,map_zero,toMul_zero,map_one]
    change (1 : FundamentalGroup L₀ z₀)⁻¹ = 1
    exact inv_one
  constructor
  · rintro ⟨f,a⟩
    obtain ⟨n,r,_⟩ := selectedV7142Reduce γ f a
    have d := (selectedV7139Kernel (a₀ n) γ
      ((selectedV7130Read n).trans ((selectedV7130Eq _ _).mpr r.symm))).mpr closed
    rw [selectedV7138Retract] at d
    subst n
    exact r.trans unit.symm
  · exact fun a => ⟨selectedV7124Sphere 0,a.trans unit⟩

theorem selectedV7142Null : SelectedV7142FiniteApprox ↔ SelectedV7139Null :=
  selectedV7142FiniteIff.trans (selectedV7142Comparison.trans selectedV7139Comparison)

theorem selectedV7142Kernel : SelectedV7142FiniteApprox ↔ ∀ y, d₈ y = 0 → y = 0 :=
  selectedV7142Null.trans selectedV7139Trivial

def selectedV7142Equiv (h : SelectedV7142FiniteApprox) : ℤ ≃+ G₀ :=
  selectedV7139Equiv (selectedV7142Null.mp h)

section Frame
open scoped SSet.modelCategoryQuillen
local notation "Row₂" => selectedV7125Row
local notation "res₂" => selectedV7125Restrict
local notation "const₂" => selectedV7126Const
variable {A B X Y : SSet.{0}}

theorem selectedV7142Natural (i : A ⟶ B) :
    const₂ B ≫ res₂ i = const₂ A := by
  apply NatTrans.ext
  funext j
  apply ConcreteCategory.hom_ext
  intro x
  change prod.map (𝟙 (SSet.stdSimplex.{0}.obj j.unop)) i ≫
    (prod.fst : SSet.stdSimplex.{0}.obj j.unop ⨯ B ⟶ _) ≫
      (SSet.yonedaEquiv (X := N₂) (n := j.unop)).symm x =
    (prod.fst : SSet.stdSimplex.{0}.obj j.unop ⨯ A ⟶ _) ≫
      (SSet.yonedaEquiv (X := N₂) (n := j.unop)).symm x
  rw [← Category.assoc,prod.map_fst,Category.comp_id]

theorem selectedV7142Extension (i : A ⟶ B) (v : A _⦋0⦌) (f : X ⟶ N₂) :
    ∃! g : X ⟶ N₂, (g ≫ const₂ B) ≫ res₂ i = f ≫ const₂ A := by
  refine ⟨f,by change (f ≫ const₂ B) ≫ res₂ i = f ≫ const₂ A; rw [Category.assoc,selectedV7142Natural],?_⟩
  intro g h
  change (g ≫ const₂ B) ≫ res₂ i = f ≫ const₂ A at h
  rw [Category.assoc,selectedV7142Natural] at h
  have e := congrArg (fun k : X ⟶ Row₂ A => k ≫ selectedV7126Eval v) h
  simpa only [Category.assoc,selectedV7126Retract,Category.comp_id] using e

theorem selectedV7142ConstantLift (i : A ⟶ B) (v : A _⦋0⦌)
    (j : X ⟶ Y) (f : X ⟶ N₂) (g : Y ⟶ N₂)
    (sq : CommSq (f ≫ const₂ B) j (res₂ i) (g ≫ const₂ A)) :
    sq.HasLift := by
  have e : j ≫ g = f := by
    apply (selectedV7142Extension i v f).unique
    · rw [Category.assoc,selectedV7142Natural,Category.assoc,← sq.w,
        Category.assoc,selectedV7142Natural]
    · rw [Category.assoc,selectedV7142Natural]
  refine CommSq.HasLift.mk' { l := g ≫ const₂ B, fac_left := ?_, fac_right := ?_ }
  · rw [← Category.assoc,e]
  · rw [Category.assoc,selectedV7142Natural]

theorem selectedV7142Remaining (i : A ⟶ B) (v : A _⦋0⦌) (j : X ⟶ Y)
    (h : ∀ (f : X ⟶ Row₂ B) (g : Y ⟶ Row₂ A) (sq : CommSq f j (res₂ i) g),
      (¬ ∃ (a : X ⟶ N₂) (b : Y ⟶ N₂), f = a ≫ const₂ B ∧ g = b ≫ const₂ A) → sq.HasLift) :
    HasLiftingProperty j (res₂ i) := by
  constructor
  intro f g sq
  by_cases c : ∃ (a : X ⟶ N₂) (b : Y ⟶ N₂), f = a ≫ const₂ B ∧ g = b ≫ const₂ A
  · obtain ⟨a,b,rfl,rfl⟩ := c
    exact selectedV7142ConstantLift i v j a b sq
  · exact h f g sq c

theorem selectedV7142Fibration (i : A ⟶ B) (v : A _⦋0⦌)
    (h : ∀ (n : ℕ) (p : Fin (n+2)) (f : (Λ[n+1,p] : SSet.{0}) ⟶ Row₂ B)
      (g : Δ[n+1] ⟶ Row₂ A) (sq : CommSq f Λ[n+1,p].ι (res₂ i) g),
      (¬ ∃ (a : (Λ[n+1,p] : SSet.{0}) ⟶ N₂) (b : Δ[n+1] ⟶ N₂),
        f = a ≫ const₂ B ∧ g = b ≫ const₂ A) → sq.HasLift) :
    HomotopicalAlgebra.Fibration (res₂ i) := by
  rw [SSet.modelCategoryQuillen.fibration_iff]
  intro X' Y' j hj
  simp only [SSet.modelCategoryQuillen.J,MorphismProperty.iSup_iff] at hj
  obtain ⟨n,⟨p⟩⟩ := hj
  exact selectedV7142Remaining i v _ (h n p)

theorem selectedV7142Horn (A : SSet.{0}) (n : ℕ) (p : Fin (n+2))
    (f : (Λ[n+1,p] : SSet.{0}) ⟶ N₂) :
    ∃ g : Δ[n+1] ⟶ Row₂ A, Λ[n+1,p].ι ≫ g = f ≫ const₂ A := by
  obtain ⟨g,e⟩ := selectedV7123Fill f
  exact ⟨g ≫ const₂ A,by rw [← Category.assoc,e]⟩

end Frame

#print axioms selectedV7142Read
#print axioms SelectedV7142Good
#print axioms selectedV7142Attach
#print axioms selectedV7142Code
#print axioms selectedV7142Compact
#print axioms SelectedV7142Inside
#print axioms selectedV7142Square
#print axioms selectedV7142Grid
#print axioms selectedV7142Unit
#print axioms selectedV7142ReadUnit
#print axioms selectedV7142Reflect
#print axioms selectedV7142Reduce
#print axioms SelectedV7142FiniteApprox
#print axioms selectedV7142FiniteIff
#print axioms selectedV7142Comparison
#print axioms selectedV7142Normal
#print axioms selectedV7142Null
#print axioms selectedV7142Kernel
#print axioms selectedV7142Equiv
#print axioms selectedV7142Natural
#print axioms selectedV7142Extension
#print axioms selectedV7142ConstantLift
#print axioms selectedV7142Remaining
#print axioms selectedV7142Fibration
#print axioms selectedV7142Horn
end
end KUOS.Architecture.QiC60KanV7142
