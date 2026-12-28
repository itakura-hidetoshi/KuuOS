import KUOS.Architecture.QiC60KanV7_159

/-! Continuous choices, transition classes and finite families of common faces.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7160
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

def selectedV7160Tail (γ : Γ₈) (a : I) : Path z₀ (γ a) :=
  (γ.subpath a 1).symm.cast γ.target.symm rfl

local notation "T₀" => selectedV7160Tail

theorem selectedV7160Prefix (γ : Γ₈) :
    Continuous (fun p : I × I => P₇ γ p.1 p.2) := by
  exact γ.subpath_continuous_family.comp
    (continuous_const.prodMk (continuous_fst.prodMk continuous_snd))

theorem selectedV7160Suffix (γ : Γ₈) :
    Continuous (fun p : I × I => T₀ γ p.1 p.2) ∧
    T₀ γ 1 = (Path.refl z₀).cast rfl γ.target := by
  constructor
  · have h : Continuous (fun p : I × I => γ.subpath p.1 1 p.2) :=
      γ.subpath_continuous_family.comp
        (continuous_fst.prodMk (continuous_const.prodMk continuous_snd))
    exact Path.symm_continuous_family (fun a => γ.subpath a 1) h
  unfold selectedV7160Tail
  rw [Path.subpath_self]
  apply Path.ext
  funext t
  exact γ.target

theorem selectedV7160Family (γ : Γ₈) (a : I) (p : Path z₀ (γ a)) :
    ∃ u : ∀ b : I, Path z₀ (γ b), Continuous (fun x : I × I => u x.1 x.2) ∧
      (u a).Homotopic p ∧ ∀ b, (u b).Homotopic (p.trans (γ.subpath a b)) := by
  refine ⟨fun b => p.trans (γ.subpath a b),?_,?_,fun _ => .refl _⟩
  · refine Path.trans_continuous_family (fun _ : I => p)
      (p.continuous.comp continuous_snd) (fun b => γ.subpath a b) ?_
    exact γ.subpath_continuous_family.comp
      (continuous_const.prodMk (continuous_fst.prodMk continuous_snd))
  change (p.trans (γ.subpath a a)).Homotopic p
  rw [Path.subpath_self]
  exact Path.Homotopic.trans_refl p

theorem selectedV7160Level (γ : Γ₈) (u : ∀ a : I, Path z₀ (γ a)) (a b : I)
    (p : Path a b) (h : Continuous (fun x : I × I => u (p x.1) x.2)) :
    L₉ γ u a = L₉ γ u b := by
  let F := fun t : I => (P₇ γ t).trans (u t).symm
  have c : Continuous (fun x : I × I => F (p x.1) x.2) := by
    have cp := (selectedV7160Prefix γ).comp
      ((p.continuous.comp (continuous_fst : Continuous (Prod.fst : I × I → I))).prodMk continuous_snd)
    exact Path.trans_continuous_family (fun t => P₇ γ (p t)) cp
      (fun t => (u (p t)).symm) (Path.symm_continuous_family (fun t => u (p t)) h)
  apply (selectedV7159Equal (F a) (F b)).mpr
  refine ⟨{ toFun := fun x => F (p x.1) x.2
            continuous_toFun := c
            map_zero_left := ?_
            map_one_left := ?_
            prop' := ?_ }⟩
  · intro t
    change F (p 0) t = F a t
    rw [p.source]
  · intro t
    change F (p 1) t = F b t
    rw [p.target]
  intro t x hx
  change F (p t) x = F a x
  rcases hx with rfl|rfl
  · exact (F _).source.trans (F _).source.symm
  exact (F _).target.trans (F _).target.symm

theorem selectedV7160Local (γ : Γ₈) (u : ∀ a : I, Path z₀ (γ a))
    (h : Continuous (fun x : I × I => u x.1 x.2)) (a b : I) :
    (W₉ γ u a b).Homotopic (Path.refl z₀) := by
  let q : Path (0 : I) 1 :=
    { toFun := id
      continuous_toFun := continuous_id
      source' := rfl
      target' := rfl }
  let p : Path a b := q.subpath a b
  have e := selectedV7160Level γ u a b p
    (h.comp ((p.continuous.comp continuous_fst).prodMk continuous_snd))
  rw [← selectedV7159Equal,selectedV7159Difference,e,sub_self,selectedV7159Zero]

theorem selectedV7160Transition (γ : Γ₈) (a : I) :
    ((P₇ γ a).trans (T₀ γ a).symm).Homotopic γ := by
  have h := selectedV7160Local γ (T₀ γ) (selectedV7160Suffix γ).1 a 1
  rw [← selectedV7159Equal,selectedV7159Difference,selectedV7159Zero,sub_eq_zero] at h
  have e : L₉ γ (T₀ γ) 1 = C₉ γ :=
    (selectedV7159Equal _ _).mpr (selectedV7157End γ _ (selectedV7160Suffix γ).2)
  exact (selectedV7159Equal _ _).mp (h.symm.trans e)

def SelectedV7160Section (γ : Γ₈) : Prop :=
  ∃ u : ∀ a : I, Path z₀ (γ a), Continuous (fun x : I × I => u x.1 x.2) ∧
    u 0 = P₇ γ 0 ∧ u 1 = (Path.refl z₀).cast rfl γ.target

theorem selectedV7160Section (γ : Γ₈) :
    SelectedV7160Section γ ↔ γ.Homotopic (Path.refl z₀) := by
  constructor
  · rintro ⟨u,h,l,r⟩
    have e := selectedV7160Local γ u h 0 1
    rw [← selectedV7159Equal,selectedV7159Difference,selectedV7159Zero,sub_eq_zero] at e
    have a : L₉ γ u 0 = 0 := by
      unfold selectedV7159Level
      rw [l,(selectedV7159Equal _ _).mpr (Path.Homotopic.trans_symm _),selectedV7159Zero]
    have b : L₉ γ u 1 = C₉ γ := (selectedV7159Equal _ _).mpr (selectedV7157End γ u r)
    rw [← selectedV7159Equal,selectedV7159Zero,← b,e,a]
  intro e
  obtain ⟨H⟩ := e.symm
  let u (a : I) : Path z₀ (γ a) :=
    { toFun := fun t => H (t,a)
      continuous_toFun := H.continuous.comp (continuous_id.prodMk continuous_const)
      source' := H.apply_zero a
      target' := H.apply_one a }
  refine ⟨u,H.continuous.comp (continuous_snd.prodMk continuous_fst),?_,?_⟩
  · unfold selectedV7157Prefix
    rw [Path.subpath_self]
    apply Path.ext
    funext t
    change H (t,0) = γ 0
    exact (H.source t).trans γ.source.symm
  apply Path.ext
  funext t
  change H (t,1) = z₀
  exact H.target t

theorem selectedV7160Powers (γ : Γ₈) :
    (SelectedV7160Section (γ.trans γ) ∧ SelectedV7160Section ((γ.trans γ).trans γ)) ↔
      SelectedV7160Section γ := by
  simp only [selectedV7160Section,← selectedV7159Equal,selectedV7159Add,selectedV7159Zero]
  constructor
  · rintro ⟨a,b⟩
    rwa [a,zero_add] at b
  intro h
  simp only [h,zero_add,and_self]

theorem selectedV7160Persistent (γ : Γ₈) (y : G₀) (e : s₀ y.toMul = cl₈ γ)
    (h : d₈ y = 0) (ne : y ≠ 0) :
    ∃ δ : Γ₈, (δ = γ.trans γ ∨ δ = (γ.trans γ).trans γ) ∧
      (∀ a b, (W₉ δ (P₇ δ) a b).Homotopic (Path.refl z₀)) ∧
      (∀ a b, (W₉ δ (T₀ δ) a b).Homotopic (Path.refl z₀)) ∧
      ∀ a, ¬ SelectedV7157Word ((P₇ δ a).trans (T₀ δ a).symm) := by
  obtain ⟨δ,z,c,r,_,nz,_⟩ := selectedV7158Witness y γ e h ne
  refine ⟨δ,c,selectedV7160Local δ _ (selectedV7160Prefix δ),
    selectedV7160Local δ _ (selectedV7160Suffix δ).1,?_⟩
  rintro a ⟨i,k⟩
  exact nz ((selectedV7157Read δ z r).mp ⟨i,(selectedV7160Transition δ a).symm.trans k⟩)


theorem selectedV7160Kernel (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∀ δ : Γ₈, (δ = γ.trans γ ∨ δ = (γ.trans γ).trans γ) →
      ∃ a, SelectedV7157Word ((P₇ δ a).trans (T₀ δ a).symm)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  have h : ∀ y, d₈ y = 0 → y = 0 := by
    intro y hy
    obtain ⟨γ,e,f⟩ := (selectedV7138Spec y 0).mp hy
    by_contra ne
    obtain ⟨δ,c,_,_,bad⟩ := selectedV7160Persistent γ y e hy ne
    obtain ⟨a,p⟩ := data γ ((selectedV7139ClosedIff γ).mpr f) δ c
    exact bad a p
  exact ⟨h,⟨AddEquiv.ofBijective a₀ (selectedV7138Complete.mpr h)⟩⟩

theorem selectedV7160Orbit (q : K _⦋m⦌) (p : K.nonDegenerate n) (x : S₂ m)
    (a b : SelectedV7158Occurrence (K := K) q p x) :
    let G := selectedV7159Incidence (K := K) q p x
    (∃ e ∈ G, e a = b) ↔
      ∀ P : SelectedV7158Occurrence (K := K) q p x → Prop,
        (∀ e ∈ G, ∀ c, P c → P (e c)) → P a → P b := by
  intro G
  constructor
  · rintro ⟨e,h,rfl⟩ P hP ha
    exact hP e h a ha
  intro h
  apply h (fun c => ∃ e ∈ G, e a = c)
  · rintro e he c ⟨f,hf,rfl⟩
    exact ⟨e*f,G.mul_mem he hf,rfl⟩
  exact ⟨1,G.one_mem,rfl⟩

theorem selectedV7160Finite {J Y : Type} [Finite J] [TopologicalSpace Y]
    (U V : J → Set Y) (a : Y) (h : a ∈ closure (⋃ j, U j ∩ V j)) :
    ∃ j, a ∈ closure (U j) ∧ a ∈ closure (V j) := by
  rw [closure_iUnion_of_finite] at h
  obtain ⟨j,e⟩ := Set.mem_iUnion.mp h
  exact ⟨j,closure_mono Set.inter_subset_left e,closure_mono Set.inter_subset_right e⟩

theorem selectedV7160Edge {J : Type} [Finite J] (q : K _⦋m⦌) (r : K _⦋n⦌)
    (d : J → ℕ) (f : ∀ j, ⦋d j⦌ ⟶ ⦋m⦌) (g : ∀ j, ⦋d j⦌ ⟶ ⦋n⦌)
    (e : ∀ j, K.map (f j).op q = K.map (g j).op r)
    (u v : C(I,S₂ m)) (w z : C(I,S₂ n))
    (h : Dense (⋃ j, {a | (u a,w a) ∈ Pair₉ (f j) (g j)} ∩
      {a | (v a,z a) ∈ Pair₉ (f j) (g j)})) (a t : I) :
    R₇ K q (L₇ (u a) (v a) t) = R₇ K r (L₇ (w a) (z a) t) := by
  obtain ⟨j,b,c⟩ := selectedV7160Finite
    (fun j => {a | (u a,w a) ∈ Pair₉ (f j) (g j)})
    (fun j => {a | (v a,z a) ∈ Pair₉ (f j) (g j)}) a (h a)
  obtain ⟨x,l,k⟩ := selectedV7159Limit _ _ u w a b
  obtain ⟨y,i,o⟩ := selectedV7159Limit _ _ v z a c
  rw [← l,← k,← i,← o]
  exact selectedV7151Common (K := K) q r _ _ (e j) x y t

theorem selectedV7160Approx {J : Type} [Finite J] (γ : Γ₈) (s : Finset I)
    (z : (0 : I) ∈ s) (o : (1 : I) ∈ s)
    (d : Tri s → ℕ) (q : ∀ j, D₂ (d j)) (u : ∀ j, C(S₂ 2,S₂ (d j)))
    (f : ∀ j, ⦋2⦌ ⟶ ⦋d j⦌)
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = e₈ γ (A₅ s j x))
    (rim : ∀ j x, A₅ s j x ∈ b₉ → u j x = M₂ (f j) x)
    (seam : ∀ i j x y, A₅ s i x = A₅ s j y →
      ∃ (k : J → ℕ) (g : ∀ l, ⦋k l⦌ ⟶ ⦋d i⦌) (h : ∀ l, ⦋k l⦌ ⟶ ⦋d j⦌),
        (∀ l, (N₂).map (g l).op (q i) = (N₂).map (h l).op (q j)) ∧
        (x,y) ∈ closure (⋃ l,
          (setOf fun p : S₂ 2 × S₂ 2 => (u i p.1,u j p.2) ∈ Pair₉ (g l) (h l)) ∩
          (setOf fun p : S₂ 2 × S₂ 2 => (M₂ (f i) p.1,M₂ (f j) p.2) ∈ Pair₉ (g l) (h l)))) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (A₅ s j x) = R₇ N₂ ((N₂).map (f j).op (q j)) x := by
  apply selectedV7159Approx γ s z o d q u f start rim
  intro i j x y e
  obtain ⟨k,g,h,r,b⟩ := seam i j x y e
  obtain ⟨l,c,t⟩ := selectedV7160Finite
    (fun l => setOf fun p : S₂ 2 × S₂ 2 => (u i p.1,u j p.2) ∈ Pair₉ (g l) (h l))
    (fun l => setOf fun p : S₂ 2 × S₂ 2 => (M₂ (f i) p.1,M₂ (f j) p.2) ∈ Pair₉ (g l) (h l))
    (x,y) b
  exact ⟨k l,g l,h l,r l,c,t⟩

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7160Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n))
        (q : K _⦋n+1⦌), ∀ j : Fin (n+2), ∀ t : S₂ n,
          R₇ K q (F₅ j t) = selectedV7128Eval r.map (F₅ j t))
    (sur : Function.Surjective val)
    (rank : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → ℕ)
    (step : ∀ f : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x), (∃ q : K _⦋n⦌, (U₆ K).app (op ⦋n⦌) q = SSet.yonedaEquiv f.map) ∨
      ∃ g, rank g < rank f ∧ val g = val f) :
    Function.Bijective cmp := by
  apply selectedV7159Compare cl onto eq val cmp nat lift
  intro y
  have ex : ∃ k : ℕ, ∃ f, val f = y ∧ rank f = k := by
    obtain ⟨f,h⟩ := sur y
    exact ⟨rank f,f,h,rfl⟩
  obtain ⟨f,h,k⟩ := Nat.find_spec ex
  rcases step f with a|⟨g,r,l⟩
  · exact ⟨f,h,a⟩
  exact False.elim ((Nat.find_min ex (r.trans_eq k)) ⟨g,l.trans h,rfl⟩)

theorem selectedV7160Windows {A : Type} [Finite A]
    (observe : ℕ → ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂) → A) (k : ℕ) :
    ∃ F : ℤ → ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂), Function.Injective F ∧
      (∃ a : Fin k → A, Infinite {i : ℤ // ∀ j : Fin k, observe j.val (F i) = a j}) ∧
      ∀ i j,
      prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ F i =
        prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ F j ∧
      ∀ v : (Δ[2] : SSet.{0}) _⦋0⦌,
        prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ F i =
        prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ F j := by
  obtain ⟨F,h,⟨a,b⟩,r⟩ := selectedV7159Infinite (fun f (j : Fin k) => observe j.val f)
  refine ⟨F,h,⟨a,?_⟩,r⟩
  have e : (fun i : ℤ => (fun j : Fin k => observe j.val (F i)) = a) =
      (fun i : ℤ => ∀ j : Fin k, observe j.val (F i) = a j) :=
    funext fun _ => propext funext_iff
  exact (congrArg (fun P : ℤ → Prop => Infinite (Subtype P)) e).mp b


theorem selectedV7160Change (γ : Γ₈) (u v : ∀ a : I, Path z₀ (γ a)) (a : I) :
    C₉ ((u a).trans (v a).symm) = L₉ γ v a - L₉ γ u a := by
  have h : L₉ γ u a + C₉ ((u a).trans (v a).symm) = L₉ γ v a := by
    unfold selectedV7159Level
    rw [← selectedV7159Add,selectedV7159Equal]
    apply (Path.Homotopic.trans_assoc _ _ _).symm.trans
    apply Path.Homotopic.hcomp _ (.refl _)
    exact (Path.Homotopic.trans_assoc _ _ _).trans
      (((Path.Homotopic.refl _).hcomp (Path.Homotopic.symm_trans (u a))).trans
        (Path.Homotopic.trans_refl _))
  exact eq_sub_iff_add_eq.mpr ((add_comm _ _).trans h)

theorem selectedV7160Overlap (γ : Γ₈) (u v : ∀ a : I, Path z₀ (γ a)) (a : I)
    (l : u 0 = P₇ γ 0) (r : v 1 = (Path.refl z₀).cast rfl γ.target)
    (p : Path 0 a) (q : Path a 1)
    (left : Continuous (fun x : I × I => u (p x.1) x.2))
    (right : Continuous (fun x : I × I => v (q x.1) x.2)) :
    ((u a).trans (v a).symm).Homotopic γ := by
  have i : L₉ γ u 0 = 0 := by
    unfold selectedV7159Level
    rw [l,(selectedV7159Equal _ _).mpr (Path.Homotopic.trans_symm _),selectedV7159Zero]
  have j : L₉ γ v 1 = C₉ γ := (selectedV7159Equal _ _).mpr (selectedV7157End γ v r)
  rw [← selectedV7159Equal,selectedV7160Change γ u v a,
    ← selectedV7160Level γ u 0 a p left,selectedV7160Level γ v a 1 q right,i,j,sub_zero]

#print axioms selectedV7160Tail
#print axioms selectedV7160Prefix
#print axioms selectedV7160Suffix
#print axioms selectedV7160Family
#print axioms selectedV7160Level
#print axioms selectedV7160Local
#print axioms selectedV7160Transition
#print axioms SelectedV7160Section
#print axioms selectedV7160Section
#print axioms selectedV7160Powers
#print axioms selectedV7160Persistent
#print axioms selectedV7160Kernel
#print axioms selectedV7160Orbit
#print axioms selectedV7160Finite
#print axioms selectedV7160Edge
#print axioms selectedV7160Approx
#print axioms selectedV7160Compare
#print axioms selectedV7160Windows
#print axioms selectedV7160Change
#print axioms selectedV7160Overlap
end
end KUOS.Architecture.QiC60KanV7160
