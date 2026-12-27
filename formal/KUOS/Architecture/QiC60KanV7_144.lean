import KUOS.Architecture.QiC60KanV7_143

/-! Common subdivisions, vertex stars, finite comparison and frame lifts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7144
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


def SelectedV7144Gap (s : Finset I) (a b : I) : Prop :=
  a ∈ s ∧ b ∈ s ∧ a < b ∧ ∀ z ∈ s, z ≤ a ∨ b ≤ z

theorem selectedV7144Cover (s : Finset I) (h : (0 : I) ∈ s) (k : (1 : I) ∈ s) (x : I) :
    ∃ a b, SelectedV7144Gap s a b ∧ x ∈ Set.Icc a b := by
  classical
  have aux (y : I) (hy : y < 1) :
      ∃ a b, SelectedV7144Gap s a b ∧ y ∈ Set.Icc a b := by
    let l := s.filter (· ≤ y)
    let r := s.filter (y < ·)
    have hl : l.Nonempty := ⟨0,Finset.mem_filter.mpr ⟨h,bot_le⟩⟩
    have hr : r.Nonempty := ⟨1,Finset.mem_filter.mpr ⟨k,hy⟩⟩
    obtain ⟨ma,ay⟩ := Finset.mem_filter.mp (l.max'_mem hl)
    obtain ⟨mb,yb⟩ := Finset.mem_filter.mp (r.min'_mem hr)
    refine ⟨_,_,⟨ma,mb,ay.trans_lt yb,?_⟩,ay,yb.le⟩
    intro z hz
    rcases le_or_gt z y with e|e
    · exact Or.inl (l.le_max' z (Finset.mem_filter.mpr ⟨hz,e⟩))
    · exact Or.inr (r.min'_le z (Finset.mem_filter.mpr ⟨hz,e⟩))
  rcases lt_or_eq_of_le (show x ≤ 1 from le_top) with e|e
  · exact aux x e
  subst x
  let t := s.filter (· < (1 : I))
  have ht : t.Nonempty := ⟨0,Finset.mem_filter.mpr ⟨h,zero_lt_one⟩⟩
  obtain ⟨ma,a⟩ := Finset.mem_filter.mp (t.max'_mem ht)
  refine ⟨_,1,⟨ma,k,a,?_⟩,a.le,le_rfl⟩
  intro z hz
  rcases lt_or_ge z 1 with e|e
  · exact Or.inl (t.le_max' z (Finset.mem_filter.mpr ⟨hz,e⟩))
  · exact Or.inr e

theorem selectedV7144Refine (s : Finset I) (a b : I) (gap : SelectedV7144Gap s a b)
    (t : ℕ → I) (h : t 0 = 0) (k : t n = 1) (mem : ∀ j ≤ n, t j ∈ s) :
    ∃ i < n, t i ≤ a ∧ b ≤ t (i+1) := by
  classical
  have ex : ∃ j, a < t j := ⟨n,by rw [k]; exact gap.2.2.1.trans_le le_top⟩
  have e := Nat.find_spec ex
  have f := Nat.find_min' ex (show a < t n by rw [k]; exact gap.2.2.1.trans_le le_top)
  cases eq : Nat.find ex with
  | zero =>
    rw [eq,h] at e
    exact (not_lt_of_ge (show (0 : I) ≤ a from bot_le) e).elim
  | succ i =>
    rw [eq] at e f
    exact ⟨i,f,le_of_not_gt (Nat.find_min ex (show i < Nat.find ex by rw [eq]; exact Nat.lt_succ_self _)),
      (gap.2.2.2 _ (mem _ f)).resolve_left (not_le.mpr e)⟩

theorem selectedV7144Grid {ι : Type} (F : C(T₈,X₀)) (V : ι → Set X₀)
    (o : ∀ i, IsOpen (V i)) (h : ∀ x, ∃ i, F x ∈ V i) :
    ∃ s : Finset I, (0 : I) ∈ s ∧ (1 : I) ∈ s ∧
      ∀ a b c d, SelectedV7144Gap s a b → SelectedV7144Gap s c d →
        ∃ i, ∀ side u, F (selectedV7143Tri a b c d side u) ∈ V i := by
  classical
  obtain ⟨t,z,_,⟨N,last⟩,bands⟩ := selectedV7142Grid F V o h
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

theorem selectedV7144Triangles (s : Finset I) (h : (0 : I) ∈ s) (k : (1 : I) ∈ s) (x : T₈) :
    ∃ a b c d, SelectedV7144Gap s a b ∧ SelectedV7144Gap s c d ∧
      ∃ side u, selectedV7143Tri a b c d side u = x := by
  obtain ⟨a,b,p,l⟩ := selectedV7144Cover s h k x.1
  obtain ⟨c,d,q,r⟩ := selectedV7144Cover s h k x.2
  exact ⟨a,b,c,d,p,q,(selectedV7143Cover _ _ _ _ p.2.2.1.le q.2.2.1.le x).mp ⟨l,r⟩⟩


section Stars
variable {K : SSet.{0}}

def selectedV7144Vertex (q : K _⦋n⦌) (j : Fin (n+1)) : K _⦋0⦌ :=
  K.map (SimplexCategory.mkHom (OrderHom.const (Fin 1) j)).op q

theorem selectedV7144VertexMap (q : K _⦋n⦌) (f : ⦋m⦌ ⟶ ⦋n⦌) (j : Fin (m+1)) :
    selectedV7144Vertex (K.map f.op q) j = selectedV7144Vertex q (f j) := by
  let g : ⦋0⦌ ⟶ ⦋m⦌ := SimplexCategory.mkHom (OrderHom.const (Fin 1) j)
  change (K.map f.op ≫ K.map g.op) q = _
  rw [← K.map_comp]
  rfl

theorem selectedV7144Support (f : ⦋m⦌ ⟶ ⦋n⦌) (x : S₂ m) (j : Fin (n+1)) :
    (M₂ f x).val j ≠ 0 ↔ ∃ i, f i = j ∧ x.val i ≠ 0 := by
  change FunOnFinite.linearMap ℝ ℝ f x.val j ≠ 0 ↔ _
  rw [FunOnFinite.linearMap_apply_apply]
  constructor
  · intro h
    by_contra d
    apply h
    refine Finset.sum_eq_zero fun i hi => ?_
    by_contra e
    exact d ⟨i,(Finset.mem_filter.mp hi).2,e⟩
  · rintro ⟨i,e,h⟩
    exact ne_of_gt (Finset.sum_pos' (fun k _ => x.property.1 k)
      ⟨i,Finset.mem_filter.mpr ⟨Finset.mem_univ _,e⟩,lt_of_le_of_ne (x.property.1 i) (Ne.symm h)⟩)

theorem selectedV7144Stars (K : SSet.{0}) :
    ∃ V : K _⦋0⦌ → Set (SSet.toTop.obj K), (∀ v, IsOpen (V v)) ∧
      (∀ x, ∃ v, x ∈ V v) ∧
      ∀ (k : ℕ) (q : K _⦋k⦌) (u : S₂ k) v, selectedV7143Simplex K q u ∈ V v ↔
        ∃ j, u.val j ≠ 0 ∧ selectedV7144Vertex q j = v := by
  let d := fun (k : ℕ) (q : K _⦋k⦌) (u : S₂ k) =>
    {v : K _⦋0⦌ | ∃ j, u.val j ≠ 0 ∧ selectedV7144Vertex q j = v}
  have coh {a b : ℕ} (f : ⦋a⦌ ⟶ ⦋b⦌) (q : K _⦋b⦌) (x : S₂ a) :
      d a (K.map f.op q) x = d b q (M₂ f x) := by
    ext v
    constructor
    · rintro ⟨i,h,rfl⟩
      exact ⟨f i,(selectedV7144Support f x _).mpr ⟨i,rfl,h⟩,(selectedV7144VertexMap q f i).symm⟩
    · rintro ⟨j,h,rfl⟩
      obtain ⟨i,rfl,e⟩ := (selectedV7144Support f x j).mp h
      exact ⟨i,e,selectedV7144VertexMap q f i⟩
  obtain ⟨D,e⟩ := selectedV7143Descend d coh
  refine ⟨fun v => {x | v ∈ D x},?_,?_,?_⟩
  · intro v
    apply selectedV7143Open
    intro k q
    apply isOpen_iff_mem_nhds.mpr
    intro u hu
    change v ∈ D (selectedV7143Simplex K q u) at hu
    rw [e] at hu
    obtain ⟨j,hj,eq⟩ := hu
    have c : Continuous (fun y : S₂ k => y.val j) := (continuous_apply j).comp continuous_subtype_val
    filter_upwards [((isOpen_ne_fun c continuous_const).mem_nhds hj)] with y hy
    change v ∈ D (selectedV7143Simplex K q y)
    rw [e]
    exact ⟨j,hy,eq⟩
  · intro x
    obtain ⟨k,q,u,rfl⟩ := selectedV7143Present x
    obtain ⟨r,_,h⟩ := selectedV7134Support u
    refine ⟨selectedV7144Vertex q (r 0),?_⟩
    change _ ∈ D (selectedV7143Simplex K q u)
    rw [e]
    exact ⟨r 0,h 0,rfl⟩
  · intro k q u v
    change v ∈ D (selectedV7143Simplex K q u) ↔ _
    rw [e]
    rfl

theorem selectedV7144Joint (K : SSet.{0}) :
    ∃ V : K _⦋0⦌ → Set (SSet.toTop.obj K), (∀ v, IsOpen (V v)) ∧
      (∀ x, ∃ v, x ∈ V v) ∧ ∀ x, ∃ (k : ℕ) (q : K _⦋k⦌), ∀ v, x ∈ V v →
        ∃ j, selectedV7144Vertex q j = v := by
  obtain ⟨V,o,h,p⟩ := selectedV7144Stars K
  refine ⟨V,o,h,?_⟩
  intro x
  obtain ⟨k,q,u,rfl⟩ := selectedV7143Present x
  refine ⟨k,q,?_⟩
  intro v hv
  obtain ⟨j,_,e⟩ := (p k q u v).mp hv
  exact ⟨j,e⟩

end Stars

local notation "x₂" => (selectedV7124Base 0 : (N₂) _⦋0⦌)
local notation "P₂" => SSet.PtSimplex N₂ 2 x₂
local notation "Sph₃" => selectedV7124Sphere
local notation "dbl₃" => (fun f : P₂ => selectedV7128Double (selectedV7124Unit f))


local notation "s₀" => selectedV7128Shift (X := X₀) o₀
theorem selectedV7144Blind (V : (N₂) _⦋0⦌ → Set X₀) (h : ∀ x, ∃ v, x ∈ V v) :
    V x₂ = Set.univ ∧ ¬ (w₀ 1).Homotopic (w₀ 0) := by
  constructor
  · apply Set.eq_univ_of_forall
    intro x
    obtain ⟨v,hv⟩ := h x
    exact (selectedV7133Point v) ▸ hv
  · intro e
    have k : a₀ 1 = a₀ 0 := by
      have u : (a₀ 1).toMul = (a₀ 0).toMul := by
        apply (s₀).injective
        rw [selectedV7130Read,selectedV7130Read,selectedV7130Eq]
        exact e
      exact congrArg Additive.ofMul u
    have d := congrArg d₈ k
    rw [selectedV7138Retract,selectedV7138Retract] at d
    exact one_ne_zero d

theorem selectedV7144Represent {K : SSet.{0}} {J : Type}
    (F : J → (TopCat.toSSet.obj (SSet.toTop.obj K)) _⦋2⦌)
    (edge : J → (⦋1⦌ ⟶ ⦋2⦌) → K _⦋1⦌)
    (compat : ∀ i j (a b : ⦋1⦌ ⟶ ⦋2⦌), (TopCat.toSSet.obj (SSet.toTop.obj K)).map a.op (F i) =
      (TopCat.toSSet.obj (SSet.toTop.obj K)).map b.op (F j) → edge i a = edge j b)
    (localRep : ∀ j, ∃ q : K _⦋2⦌, (sSetTopAdj.unit.app K).app (op ⦋2⦌) q = F j ∧
      ∀ a : ⦋1⦌ ⟶ ⦋2⦌, K.map a.op q = edge j a) :
    ∃ Q : J → K _⦋2⦌, (∀ j, (sSetTopAdj.unit.app K).app (op ⦋2⦌) (Q j) = F j) ∧
      ∀ i j (a b : ⦋1⦌ ⟶ ⦋2⦌), (TopCat.toSSet.obj (SSet.toTop.obj K)).map a.op (F i) =
        (TopCat.toSSet.obj (SSet.toTop.obj K)).map b.op (F j) → K.map a.op (Q i) = K.map b.op (Q j) := by
  choose Q u p using localRep
  exact ⟨Q,u,fun i j a b h => (p i a).trans ((compat i j a b h).trans (p j b).symm)⟩

theorem selectedV7144Cancel {J : Type} [Fintype J] (p : Equiv.Perm J)
    (l r : J → ℤ) :
    (∑ j, (l j + r j - r (p j))) = ∑ j, l j := by
  rw [Finset.sum_sub_distrib,Finset.sum_add_distrib,Equiv.sum_comp p r,add_sub_cancel_right]

theorem selectedV7144Diagram {J : Type} [Fintype J] (p : Equiv.Perm J)
    (l r : J → ℤ) (k : J → P₂)
    (h : ∀ j, Nonempty (SSet.PtSimplex.MulStruct (Sph₃ (l j + r j)) (Sph₃ (-r (p j))) (k j) 1)) :
    (∀ j, k j = Sph₃ (l j + r j - r (p j))) ∧
      (∑ j, selectedV7142Unit (k j)) = a₀ (∑ j, l j) := by
  have e (j : J) : k j = Sph₃ (l j + r j - r (p j)) := by
    obtain ⟨_,_,u⟩ := selectedV7143Product (Sph₃ (l j + r j)) (Sph₃ (-r (p j)))
    exact (u _ (h j)).trans (u _ ((selectedV7124MulTwo _ _ _).mpr (sub_eq_add_neg _ _).symm)).symm
  refine ⟨e,?_⟩
  simp only [e,selectedV7142ReadUnit]
  rw [← map_sum,selectedV7144Cancel]

theorem selectedV7144Fold (l : List ℤ) :
    (selectedV7143Fold (l.map Sph₃)).Homotopic (w₀ l.sum) := by
  induction l with
  | nil => exact Path.Homotopic.refl (w₀ 0)
  | cons i l ih =>
    rw [List.sum_cons]
    exact ((Path.Homotopic.refl (w₀ i)).hcomp ih).trans (selectedV7130Glue i l.sum)

theorem selectedV7144Erase (γ : Γ₈) (l : List ℤ)
    (h : γ.Homotopic (selectedV7143Fold (l.map Sph₃))) :
    SelectedV7139Closed γ ↔ l.sum = 0 := by
  have e := h.trans (selectedV7144Fold l)
  have t := selectedV7139Kernel (a₀ l.sum) γ
    ((selectedV7130Read _).trans ((selectedV7130Eq _ _).mpr e.symm))
  rw [selectedV7138Retract] at t
  exact t.symm

theorem selectedV7144Approx :
    (∀ γ : Γ₈, ∃ l : List ℤ, γ.Homotopic (selectedV7143Fold (l.map Sph₃))) ↔
      ∀ y, d₈ y = 0 → y = 0 := by
  rw [← selectedV7143Kernel]
  constructor
  · intro h γ _ _ _ _ _
    obtain ⟨l,e⟩ := h γ
    exact ⟨_,e⟩
  · intro h γ
    let y : G₀ := Additive.ofMul ((s₀).symm (selectedV7128Class γ))
    have p : s₀ y.toMul = selectedV7128Class γ := (s₀).apply_symm_apply (selectedV7128Class γ)
    obtain ⟨n,e⟩ := (selectedV7143Compare.mp h).surjective y
    refine ⟨[n],?_⟩
    apply Path.Homotopic.trans _ (selectedV7144Fold [n]).symm
    rw [List.sum_singleton,← selectedV7130Eq,← selectedV7130Read,e,p]


theorem selectedV7144Relative (K : SSet.{0}) {Y : Type} [TopologicalSpace Y] [CompactSpace Y]
    (F G : C(Y,SSet.toTop.obj K)) (B : Set Y) :
    F.HomotopicRel G B ↔
      ∃ L : K.Subcomplex, SSet.Finite L ∧ ∃ f g : C(Y,SSet.toTop.obj L.toSSet),
        (∀ y, SSet.toTop.map L.ι (f y) = F y) ∧ (∀ y, SSet.toTop.map L.ι (g y) = G y) ∧
          f.HomotopicRel g B := by
  constructor
  · rintro ⟨H⟩
    let P : C(I × Y,SSet.toTop.obj K) := ⟨H,H.continuous⟩
    have rel (t : I) (y : Y) (hy : y ∈ B) : P (t,y) = P (0,y) :=
      (H.eq_fst t hy).trans (H.apply_zero y).symm
    obtain ⟨L,fin,R,p,r⟩ := selectedV7143Relative K P B rel
    let f := fun t : I => (⟨fun y => R (t,y),
      R.continuous.comp (continuous_const.prodMk continuous_id)⟩ : C(Y,SSet.toTop.obj L.toSSet))
    exact ⟨L,fin,f 0,f 1,fun y => (p (0,y)).trans (H.apply_zero y),
      fun y => (p (1,y)).trans (H.apply_one y),
      ⟨{ toFun := R
         continuous_toFun := R.continuous
         map_zero_left := fun _ => rfl
         map_one_left := fun _ => rfl
         prop' := r }⟩⟩
  · rintro ⟨L,_,f,g,p,q,⟨H⟩⟩
    let z := SSet.toTop.map L.ι
    exact ⟨{ toFun := fun x => z (H x)
             continuous_toFun := z.hom.continuous.comp H.continuous
             map_zero_left := fun y => (congrArg z (H.apply_zero y)).trans (p y)
             map_one_left := fun y => (congrArg z (H.apply_one y)).trans (q y)
             prop' := fun t y hy => (congrArg z (H.eq_fst t hy)).trans (p y) }⟩

theorem selectedV7144Horns {J : Type} (d : J → ℕ) (p : ∀ j, Fin (d j + 2))
    (u : ∀ j, (Λ[d j+1,p j] : SSet.{0}) ⟶ N₂) :
    ∃ v : ∀ j, Δ[d j+1] ⟶ N₂, (∀ j, Λ[d j+1,p j].ι ≫ v j = u j) ∧
      ∀ (i j : J) (E : SSet.{0}) (a : E ⟶ (Λ[d i+1,p i] : SSet.{0}))
        (b : E ⟶ (Λ[d j+1,p j] : SSet.{0})), a ≫ u i = b ≫ u j →
        (a ≫ Λ[d i+1,p i].ι) ≫ v i = (b ≫ Λ[d j+1,p j].ι) ≫ v j := by
  choose v e using fun j => selectedV7123Fill (u j)
  refine ⟨v,e,?_⟩
  intro i j E a b h
  rw [Category.assoc,Category.assoc,e,e,h]

section Frame
open scoped SSet.modelCategoryQuillen
variable {A B X Y : SSet.{0}}
local notation "Row₃" => selectedV7125Row
local notation "res₃" => selectedV7125Restrict
local notation "const₂" => selectedV7126Const

theorem selectedV7144Lift (i : A ⟶ B) (j : X ⟶ Y) (f : X ⟶ Row₃ B) (g : Y ⟶ Row₃ A)
    (sq : CommSq f j (res₃ i) g) (r : B ⟶ A)
    (top : f ≫ res₃ i ≫ res₃ r = f) (bottom : g ≫ res₃ r ≫ res₃ i = g) :
    sq.HasLift := by
  refine CommSq.HasLift.mk' { l := g ≫ res₃ r, fac_left := ?_, fac_right := ?_ }
  · rw [← Category.assoc,← sq.w,Category.assoc,top]
  · rw [Category.assoc,bottom]

theorem selectedV7144Fibration (i : A ⟶ B) (v : A _⦋0⦌)
    (h : ∀ (n : ℕ) (p : Fin (n+2)) (f : (Λ[n+1,p] : SSet.{0}) ⟶ Row₃ B)
      (g : Δ[n+1] ⟶ Row₃ A), CommSq f Λ[n+1,p].ι (res₃ i) g →
      (¬ ∃ (a : (Λ[n+1,p] : SSet.{0}) ⟶ N₂) (b : Δ[n+1] ⟶ N₂),
        f = a ≫ const₂ B ∧ g = b ≫ const₂ A) →
      ∃ r : B ⟶ A, f ≫ res₃ i ≫ res₃ r = f ∧ g ≫ res₃ r ≫ res₃ i = g) :
    HomotopicalAlgebra.Fibration (res₃ i) := by
  apply selectedV7142Fibration i v
  intro n p f g sq nc
  obtain ⟨r,a,b⟩ := h n p f g sq nc
  exact selectedV7144Lift i _ f g sq r a b

end Frame

#print axioms SelectedV7144Gap
#print axioms selectedV7144Cover
#print axioms selectedV7144Refine
#print axioms selectedV7144Grid
#print axioms selectedV7144Triangles
#print axioms selectedV7144Vertex
#print axioms selectedV7144VertexMap
#print axioms selectedV7144Support
#print axioms selectedV7144Stars
#print axioms selectedV7144Joint
#print axioms selectedV7144Blind
#print axioms selectedV7144Represent
#print axioms selectedV7144Cancel
#print axioms selectedV7144Diagram
#print axioms selectedV7144Fold
#print axioms selectedV7144Erase
#print axioms selectedV7144Approx
#print axioms selectedV7144Relative
#print axioms selectedV7144Horns
#print axioms selectedV7144Lift
#print axioms selectedV7144Fibration
end
end KUOS.Architecture.QiC60KanV7144
