import KUOS.Architecture.QiC60KanV7_147

/-! Occurrence charts, relative diagonal moves and image lifting.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7148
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

theorem selectedV7148Open (g : ⦋m⦌ ⟶ ⦋n⦌) :
    IsOpen (setOf (fun x : S₂ n => ∀ i, x.val (g i) ≠ 0)) := by
  apply isOpen_iff_mem_nhds.mpr
  intro x hx
  change ∀ i, x.val (g i) ≠ 0 at hx
  change ∀ᶠ y : S₂ n in 𝓝 x, ∀ i, y.val (g i) ≠ 0
  apply Filter.eventually_all.mpr
  intro i
  have c : Continuous (fun y : S₂ n => y.val (g i)) :=
    (continuous_apply _).comp continuous_subtype_val
  exact (isOpen_ne_fun c continuous_const).mem_nhds (hx i)

theorem selectedV7148Section (q : K _⦋n⦌) (g : ⦋m⦌ ⟶ ⦋n⦌)
    (U : Set (SSet.toTop.obj K)) [T2Space U]
    {D : Type} [TopologicalSpace D] [CompactSpace D]
    (u : C(D,S₂ n)) (a : C(D,U))
    (rep : ∀ x, R₇ K q (u x) = (a x).val)
    (cov : Function.Surjective a) (inj : Function.Injective a)
    (pos : ∀ x i, (u x).val (g i) ≠ 0) :
    ∃ s : C(U,S₂ n), (∀ x : U, R₇ K q (s x) = x.val) ∧
      (∀ (x : U) i, (s x).val (g i) ≠ 0) ∧
      ∃ H : C(I × U,SSet.toTop.obj K), (∀ x : U, H (0,x) = x.val) ∧
        ∃ z, (∀ x, H (1,x) = z) ∧ ∀ t x, ∃ y : S₂ n, H (t,x) = R₇ K q y ∧
          SelectedV7145Seen q y (K.map g.op q) := by
  obtain ⟨s,h,_⟩ := selectedV7146Glue (fun _ : Unit => a)
    (fun y => ⟨(),cov y⟩) (fun _ => u) (fun _ _ _ _ e => congrArg u (inj e))
  have r (x : U) : R₇ K q (s x) = x.val := by
    obtain ⟨y,rfl⟩ := cov x
    exact (congrArg (R₇ K q) (h () y)).trans (rep y)
  have p (x : U) (i) : (s x).val (g i) ≠ 0 := by
    obtain ⟨y,rfl⟩ := cov x
    have d : s (a y) = u y := h () y
    rw [d]
    exact pos y i
  obtain ⟨c,b⟩ := selectedV7145Center m
  obtain ⟨H,l,e,f⟩ := selectedV7147Chart q g c b U s r p
  exact ⟨s,r,p,H,l,R₇ K (K.map g.op q) c,e,f⟩

theorem selectedV7148Coface {l : ℕ} (q : K _⦋l⦌) (f : ⦋m⦌ ⟶ ⦋l⦌) (g : ⦋n⦌ ⟶ ⦋l⦌)
    (x y : S₂ m) (a b : S₂ n) (u : M₂ f x = M₂ g a) (v : M₂ f y = M₂ g b) (t : I) :
    R₇ K (K.map f.op q) (L₇ x y t) = R₇ K (K.map g.op q) (L₇ a b t) := by
  rw [selectedV7143Unit,selectedV7143Unit,selectedV7147Affine,selectedV7147Affine,u,v]

theorem selectedV7148Chain {Y : Type} (F : Y → I → SSet.toTop.obj K)
    (R : Y → Y → Prop) (step : ∀ a b, R a b → ∀ t, F a t = F b t)
    {x y : Y} (e : Relation.EqvGen R x y) (t : I) : F x t = F y t := by
  induction e with
  | rel a b h => exact step a b h t
  | refl => rfl
  | symm _ _ _ ih => exact ih.symm
  | trans _ _ _ _ _ h k => exact h.trans k

theorem selectedV7148Bands {ι Y : Type} [TopologicalSpace Y] (F : C(T₈,Y)) (V : ι → Set Y)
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

theorem selectedV7148Mesh {ι Y : Type} [TopologicalSpace Y] (F : C(T₈,Y)) (V : ι → Set Y)
    (o : ∀ i, IsOpen (V i)) (h : ∀ x, ∃ i, F x ∈ V i) :
    ∃ s : Finset I, (0 : I) ∈ s ∧ (1 : I) ∈ s ∧
      ∀ a b c d, SelectedV7144Gap s a b → SelectedV7144Gap s c d →
        ∃ i, ∀ side u, F (selectedV7143Tri a b c d side u) ∈ V i := by
  classical
  obtain ⟨t,z,_,⟨N,last⟩,bands⟩ := selectedV7148Bands F V o h
  choose r rz _rm rend rect using bands
  choose M stop using rend
  let s := ((Finset.range (N+1)).image t) ∪
    ((Finset.range N).biUnion fun i => (Finset.range (M i+1)).image (r i))
  have mem (j : ℕ) (hj : j ≤ N) : t j ∈ s :=
    Finset.mem_union.mpr (Or.inl (Finset.mem_image.mpr ⟨j,Finset.mem_range.mpr (Nat.lt_succ_of_le hj),rfl⟩))
  refine ⟨s,z ▸ mem 0 (Nat.zero_le _),last N le_rfl ▸ mem N le_rfl,?_⟩
  intro a b c d p q
  obtain ⟨i,hi,ai,bi⟩ := selectedV7144Refine s a b p t z (last N le_rfl) mem
  have mr (j : ℕ) (hj : j ≤ M i) : r i j ∈ s :=
    Finset.mem_union.mpr (Or.inr (Finset.mem_biUnion.mpr ⟨i,Finset.mem_range.mpr hi,
      Finset.mem_image.mpr ⟨j,Finset.mem_range.mpr (Nat.lt_succ_of_le hj),rfl⟩⟩))
  obtain ⟨j,_,cj,dj⟩ := selectedV7144Refine s c d q (r i) (rz i) (stop i (M i) le_rfl) mr
  obtain ⟨v,hv⟩ := rect i j
  refine ⟨v,?_⟩
  intro side u
  let x := selectedV7143Tri a b c d side u
  obtain ⟨⟨l,r'⟩,⟨y,w⟩⟩ := (selectedV7143Cover a b c d p.2.2.1.le q.2.2.1.le x).mpr ⟨side,u,rfl⟩
  exact hv x.1 ⟨ai.trans l,r'.trans bi⟩ x.2 ⟨cj.trans y,w.trans dj⟩

theorem selectedV7148Grid (γ : Γ₈) (l : ℕ) :
    ∃ (L : (N₂).Subcomplex) (_ : SSet.Finite L) (G : C(T₈,SSet.toTop.obj L.toSSet))
      (z : SSet.toTop.obj L.toSSet) (s : Finset I),
      (∀ x, SSet.toTop.map L.ι (G x) = e₈ γ x) ∧ (∀ x ∈ b₉, G x = z) ∧
      (∀ x : T₈, ∃ a b c d, SelectedV7144Gap s a b ∧ SelectedV7144Gap s c d ∧
        ∃ side u, selectedV7143Tri a b c d side u = x) ∧
      ∀ a b c d, SelectedV7144Gap s a b → SelectedV7144Gap s c d →
        ∃ p : L.toSSet _⦋l⦌, ∀ side u, ∃ (k : ℕ) (q : L.toSSet _⦋k⦌) (x : S₂ k),
          R₇ L.toSSet q x = G (selectedV7143Tri a b c d side u) ∧
          SelectedV7145Seen q x p := by
  obtain ⟨L,fin,G,h,_⟩ := selectedV7143Factor N₂ (e₈ γ)
  obtain ⟨V,o,cov,det⟩ := selectedV7145Stars L.toSSet l
  obtain ⟨s,h₀,h₁,bands⟩ := selectedV7148Mesh G V o (fun x => cov (G x))
  refine ⟨L,fin,G,G (0,0),s,h,?_,selectedV7144Triangles s h₀ h₁,?_⟩
  · intro x hx
    apply selectedV7143Injective L
    exact ((h x).trans (selectedV7146Rim γ x hx)).trans
      ((h (0,0)).trans (selectedV7146Rim γ (0,0) (Or.inl (Or.inl rfl)))).symm
  intro a b c d i j
  obtain ⟨p,v⟩ := bands a b c d i j
  refine ⟨p,?_⟩
  intro side u
  obtain ⟨k,q,x,e⟩ := selectedV7143Present (K := L.toSSet) (G (selectedV7143Tri a b c d side u))
  refine ⟨k,q,x,e,(det k q x p).mp ?_⟩
  rw [e]
  exact v side u

def selectedV7148Weight (side : Bool) (x : T₈) : ℝ :=
  if side then min x.1.val x.2.val else max 0 (x.1.val + x.2.val - 1)

theorem selectedV7148Bounds (side : Bool) (x : T₈) :
    0 ≤ selectedV7148Weight side x ∧ x.1.val + x.2.val - 1 ≤ selectedV7148Weight side x ∧
    selectedV7148Weight side x ≤ x.1.val ∧ selectedV7148Weight side x ≤ x.2.val := by
  have a := x.1.property.1
  have b := x.1.property.2
  have c := x.2.property.1
  have d := x.2.property.2
  cases side
  · exact ⟨le_max_left _ _,le_max_right _ _,max_le a (by linarith),max_le c (by linarith)⟩
  exact ⟨le_min a c,le_min (by linarith) (by linarith),min_le_left _ _,min_le_right _ _⟩

def selectedV7148Coords (x : T₈) (w : ℝ) : Fin 4 → ℝ :=
  ![1 - x.1.val - x.2.val + w,x.1.val - w,w,x.2.val - w]

def selectedV7148Disk (side : Bool) : C(T₈,S₂ 3) := by
  have mem (x : T₈) : selectedV7148Coords x (selectedV7148Weight side x) ∈
      _root_.stdSimplex ℝ (Fin 4) := by
    obtain ⟨a,b,c,d⟩ := selectedV7148Bounds side x
    constructor
    · intro i
      fin_cases i
      · change 0 ≤ 1 - x.1.val - x.2.val + selectedV7148Weight side x
        linarith
      · exact sub_nonneg.mpr c
      · exact a
      · exact sub_nonneg.mpr d
    · rw [Fin.sum_univ_succ,Fin.sum_univ_three]
      change 1 - x.1.val - x.2.val + selectedV7148Weight side x +
        (x.1.val - selectedV7148Weight side x + selectedV7148Weight side x +
        (x.2.val - selectedV7148Weight side x)) = 1
      ring
  refine ⟨fun x => ⟨selectedV7148Coords x (selectedV7148Weight side x),mem x⟩,?_⟩
  apply Continuous.subtype_mk
  have c : Continuous (selectedV7148Weight side) := by
    cases side
    · change Continuous (fun x : T₈ => max (0 : ℝ) (x.1.val + x.2.val - 1))
      fun_prop
    change Continuous (fun x : T₈ => min x.1.val x.2.val)
    fun_prop
  apply continuous_pi
  intro i
  fin_cases i
  · change Continuous (fun x : T₈ => 1 - x.1.val - x.2.val + selectedV7148Weight side x)
    fun_prop
  · change Continuous (fun x : T₈ => x.1.val - selectedV7148Weight side x)
    fun_prop
  · exact c
  · change Continuous (fun x : T₈ => x.2.val - selectedV7148Weight side x)
    fun_prop

local notation "D₈" => selectedV7148Disk

theorem selectedV7148Faces (x : T₈) :
    ((D₈ true x).val 1 = 0 ∨ (D₈ true x).val 3 = 0) ∧
    ((D₈ false x).val 0 = 0 ∨ (D₈ false x).val 2 = 0) := by
  change (x.1.val - min x.1.val x.2.val = 0 ∨ x.2.val - min x.1.val x.2.val = 0) ∧
    (1 - x.1.val - x.2.val + max 0 (x.1.val + x.2.val - 1) = 0 ∨
      max 0 (x.1.val + x.2.val - 1) = 0)
  constructor
  · rcases le_total x.1.val x.2.val with h|h
    · exact Or.inl (sub_eq_zero.mpr (min_eq_left h).symm)
    exact Or.inr (sub_eq_zero.mpr (min_eq_right h).symm)
  rcases le_total 0 (x.1.val + x.2.val - 1) with h|h
  · left
    rw [max_eq_right h]
    ring
  exact Or.inr (max_eq_left h)

theorem selectedV7148Rim (x : T₈) (h : x ∈ b₉) : D₈ true x = D₈ false x := by
  apply Subtype.ext
  change selectedV7148Coords x (selectedV7148Weight true x) = selectedV7148Coords x (selectedV7148Weight false x)
  apply congrArg (selectedV7148Coords x)
  obtain ⟨a,b,c,d⟩ := selectedV7148Bounds true x
  obtain ⟨e,f,g,k⟩ := selectedV7148Bounds false x
  rcases h with (h|h)|(h|h)
  · have z : x.1.val = 0 := congrArg Subtype.val h
    linarith
  · have z : x.1.val = 1 := congrArg Subtype.val h
    linarith
  · have z : x.2.val = 0 := congrArg Subtype.val h
    linarith
  · have z : x.2.val = 1 := congrArg Subtype.val h
    linarith

theorem selectedV7148Flip (q : K _⦋3⦌) :
    ((R₇ K q).comp (D₈ true)).HomotopicRel ((R₇ K q).comp (D₈ false)) b₉ := by
  let H : C(I × T₈,S₂ 3) := ⟨fun z => L₇ (D₈ true z.2) (D₈ false z.2) z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × T₈ =>
      (1-z.1.val) • (D₈ true z.2).val + z.1.val • (D₈ false z.2).val)
    fun_prop⟩
  refine ⟨{ toFun := (R₇ K q).comp H
            continuous_toFun := ((R₇ K q).comp H).continuous
            map_zero_left := fun x => congrArg (R₇ K q) (L₇ (D₈ true x) (D₈ false x)).source
            map_one_left := fun x => congrArg (R₇ K q) (L₇ (D₈ true x) (D₈ false x)).target
            prop' := ?_ }⟩
  intro t x hx
  change R₇ K q (L₇ (D₈ true x) (D₈ false x) t) = R₇ K q (D₈ true x)
  rw [← selectedV7148Rim x hx,selectedV7147Fixed]


theorem selectedV7148Labelled (b : Fin 4 → Fin 4 → ℤ) (x y z : ℤ × ℤ)
    (u : SelectedV7120Triangle (b 0 1) (b 1 2) (b 0 2) x)
    (v : SelectedV7120Triangle (b 0 2) (b 2 3) (b 0 3) y)
    (w : SelectedV7120Triangle (b 1 2) (b 2 3) (b 1 3) z) :
    ∃! d, ∃ q : D₂ 3, (∀ i j, i < j → q.val.1 i j = b i j) ∧
      q.val.2 0 1 2 = x ∧ q.val.2 0 2 3 = y ∧ q.val.2 1 2 3 = z ∧ q.val.2 0 1 3 = d ∧
      ((R₇ N₂ q).comp (D₈ true)).HomotopicRel ((R₇ N₂ q).comp (D₈ false)) b₉ := by
  obtain ⟨d,⟨q,h,a,c,e,f⟩,uniq⟩ := selectedV7147Flip b x y z u v w
  refine ⟨d,⟨q,h,a,c,e,f,selectedV7148Flip (K := N₂) q⟩,?_⟩
  rintro d' ⟨r,i,j,k,l,m,_⟩
  exact uniq d' ⟨r,i,j,k,l,m⟩

theorem selectedV7148Moves {F G : C(T₈,X₀)}
    (h : Relation.EqvGen (fun a b : C(T₈,X₀) =>
      ∃ q : D₂ 3, a = (R₇ N₂ q).comp (D₈ true) ∧ b = (R₇ N₂ q).comp (D₈ false)) F G) :
    F.HomotopicRel G b₉ := by
  induction h with
  | rel a b h =>
    obtain ⟨q,rfl,rfl⟩ := h
    exact selectedV7148Flip (K := N₂) q
  | refl => exact ContinuousMap.HomotopicRel.refl _
  | symm _ _ _ ih => exact ih.symm
  | trans _ _ _ _ _ h k => exact h.trans k

theorem selectedV7148Reduce (γ : Γ₈) (l : List ℤ) (F G : C(T₈,X₀))
    (start : (e₈ γ).HomotopicRel F b₉)
    (moves : Relation.EqvGen (fun a b : C(T₈,X₀) =>
      ∃ q : D₂ 3, a = (R₇ N₂ q).comp (D₈ true) ∧ b = (R₇ N₂ q).comp (D₈ false)) F G)
    (stop : G.HomotopicRel (e₈ (selectedV7146Word l)) b₉) :
    (SelectedV7139Closed γ ↔ l.sum = 0) ∧
      (SelectedV7139Closed γ → γ.Homotopic (Path.refl z₀)) := by
  have h := (selectedV7146Square γ (selectedV7146Word l)).mpr
    ((start.trans (selectedV7148Moves moves)).trans stop)
  exact ⟨selectedV7144Erase γ l h,fun c => selectedV7143Zero γ c (l.map Sph₃) h⟩

section Comparison
variable {A B X Y : SSet.{0}}

theorem selectedV7148Mono (K : SSet.{0}) : Mono (sSetTopAdj.unit.app K) where
  right_cancellation := fun f g e => selectedV7145Faithful K f g e

theorem selectedV7148Cylinder (i j : A ⟶ B) (f g : A ⟶ K) :
    (∃ H : B ⟶ K, i ≫ H = f ∧ j ≫ H = g) ↔
      ∃ F : B ⟶ TopCat.toSSet.obj (SSet.toTop.obj K),
        i ≫ F = f ≫ sSetTopAdj.unit.app K ∧ j ≫ F = g ≫ sSetTopAdj.unit.app K ∧
        ∀ n (x : B.nonDegenerate n), (¬ ∃ a, i.app (op ⦋n⦌) a = x.val) →
          (¬ ∃ a, j.app (op ⦋n⦌) a = x.val) →
          ∃ q : K _⦋n⦌, (sSetTopAdj.unit.app K).app (op ⦋n⦌) q = F.app (op ⦋n⦌) x.val := by
  constructor
  · rintro ⟨H,rfl,rfl⟩
    refine ⟨H ≫ sSetTopAdj.unit.app K,(Category.assoc _ _ _).symm,(Category.assoc _ _ _).symm,?_⟩
    exact fun n x _ _ => ⟨H.app (op ⦋n⦌) x.val,rfl⟩
  rintro ⟨F,a,b,h⟩
  have im : SelectedV7146Image K F := by
    apply selectedV7146New K i f F a
    intro n x hx
    by_cases e : ∃ y, j.app (op ⦋n⦌) y = x.val
    · obtain ⟨y,hy⟩ := e
      rw [← hy]
      exact ⟨g.app _ y,(ConcreteCategory.congr_hom (NatTrans.congr_app b _) y).symm⟩
    exact h n x hx e
  obtain ⟨H,d,_⟩ := (selectedV7146Descent K F).mpr im
  refine ⟨H,selectedV7145Faithful K _ _ ?_,selectedV7145Faithful K _ _ ?_⟩
  · rw [Category.assoc,d]
    exact a
  rw [Category.assoc,d]
  exact b

local notation "Row₈" => selectedV7125Row
local notation "res₈" => selectedV7125Restrict

theorem selectedV7148Lift (i : A ⟶ B) (r : B ⟶ A) (e : r ≫ i = 𝟙 B)
    (j : X ⟶ Y) (f : X ⟶ Row₈ B) (g : Y ⟶ Row₈ A)
    (sq : CommSq f j (res₈ i) g) :
    sq.HasLift ↔ g ≫ res₈ r ≫ res₈ i = g := by
  have d := selectedV7143Split r i e
  constructor
  · intro h
    have k : g ≫ res₈ r = sq.lift := by
      refine (congrArg (fun u : Y ⟶ Row₈ A => u ≫ res₈ r) sq.fac_right.symm).trans ?_
      rw [Category.assoc,d,Category.comp_id]
    exact (Category.assoc g (res₈ r) (res₈ i)).symm.trans
      ((congrArg (fun u : Y ⟶ Row₈ B => u ≫ res₈ i) k).trans sq.fac_right)
  intro h
  exact selectedV7144Lift i j f g sq r (by rw [d,Category.comp_id]) h

theorem selectedV7148Singular (i : A ⟶ B) (r : B ⟶ A) (e : r ≫ i = 𝟙 B)
    (j : X ⟶ Y) (f : X ⟶ Row₈ B) (g : Y ⟶ Row₈ A)
    (sq : CommSq f j (res₈ i) g) (h : g ≫ res₈ r ≫ res₈ i = g) :
    ∃ F : Y ⟶ TopCat.toSSet.obj (SSet.toTop.obj (Row₈ B)),
      j ≫ F = f ≫ sSetTopAdj.unit.app (Row₈ B) ∧
      F ≫ TopCat.toSSet.map (SSet.toTop.map (res₈ i)) = g ≫ sSetTopAdj.unit.app (Row₈ A) ∧
      SelectedV7146Image (Row₈ B) F :=
  (selectedV7147Square j (res₈ i) f g sq).mp ((selectedV7148Lift i r e j f g sq).mpr h)

end Comparison

#print axioms selectedV7148Open
#print axioms selectedV7148Section
#print axioms selectedV7148Coface
#print axioms selectedV7148Chain
#print axioms selectedV7148Bands
#print axioms selectedV7148Mesh
#print axioms selectedV7148Grid
#print axioms selectedV7148Weight
#print axioms selectedV7148Bounds
#print axioms selectedV7148Coords
#print axioms selectedV7148Disk
#print axioms selectedV7148Faces
#print axioms selectedV7148Rim
#print axioms selectedV7148Flip
#print axioms selectedV7148Labelled
#print axioms selectedV7148Moves
#print axioms selectedV7148Reduce
#print axioms selectedV7148Mono
#print axioms selectedV7148Cylinder
#print axioms selectedV7148Lift
#print axioms selectedV7148Singular
end
end KUOS.Architecture.QiC60KanV7148
