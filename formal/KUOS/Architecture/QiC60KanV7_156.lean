import KUOS.Architecture.QiC60KanV7_155

/-! Support observations, affine descent and cancellation along finite strips.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7156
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


theorem selectedV7156Local {Y : Type} [TopologicalSpace Y]
    (q : K _⦋m⦌) (p : K.nonDegenerate n) (u : C(Y,S₂ m)) (y : Y)
    (seen : SelectedV7145Seen q (u y) p.val) :
    ∃ (f : ⦋n⦌ ⟶ ⦋m⦌) (w : C(Y,S₂ m)), K.map f.op q = p.val ∧
      (∀ᶠ z in 𝓝 y, ∀ i, (u z).val (f i) ≠ 0) ∧
      (∀ z, ∃ x : S₂ n, x ∉ R₂ n ∧ M₂ f x = w z) ∧
      ∀ z g, K.map g.op q = p.val → ((∀ i, (w z).val (g i) ≠ 0) ↔ g = f) := by
  obtain ⟨f,a,b⟩ := seen
  obtain ⟨x,h⟩ := selectedV7145Center n
  have c : x ∉ R₂ n := fun ⟨i,e⟩ => h i e
  exact ⟨f,ContinuousMap.const Y (M₂ f x),a,
    ((selectedV7148Open f).preimage u.continuous).mem_nhds b,
    fun _ => ⟨x,c,rfl⟩,fun _ g e => selectedV7154Occurrence p q g f e a x c⟩

theorem selectedV7156Select {Y : Type} [TopologicalSpace Y]
    (p : K.nonDegenerate n) (q : K _⦋m⦌)
    (U : Fin (m+1) → Set Y) (opn : ∀ i, IsOpen (U i))
    (occ : ∀ y, ∃! f : ⦋n⦌ ⟶ ⦋m⦌, K.map f.op q = p.val ∧ ∀ i, y ∈ U (f i))
    (T : Set (S₂ n)) (ht : IsClosed T) (hi : ∀ x ∈ T, x ∉ R₂ n)
    (F : C(Y,SSet.toTop.obj K)) (rep : ∀ y, F y ∈ (R₇ K p.val) '' T) :
    ∃ (w u : C(Y,S₂ m)), (∀ y, R₇ K q (u y) = F y) ∧
      ∀ y g, K.map g.op q = p.val →
        ((∀ i, y ∈ U (g i)) ↔ ∀ i, (w y).val (g i) ≠ 0) ∧
        ((∀ i, y ∈ U (g i)) → u y ∈ M₂ g '' T) := by
  choose f a using fun y => (occ y).exists
  obtain ⟨x,h⟩ := selectedV7145Center n
  have c : x ∉ R₂ n := fun ⟨i,e⟩ => h i e
  let w := fun y => M₂ (f y) x
  have cw : Continuous w := by
    apply continuous_iff_continuousAt.mpr
    intro y
    have b : ∀ᶠ z in 𝓝 y, ∀ i, z ∈ U (f y i) :=
      Filter.eventually_all.mpr fun i => (opn _).mem_nhds ((a y).2 i)
    have ct : Continuous (fun _ : Y => w y) := continuous_const
    apply ct.continuousAt.congr
    filter_upwards [b] with z hz
    exact congrArg (fun g : ⦋n⦌ ⟶ ⦋m⦌ => M₂ g x)
      ((occ z).unique ⟨(a y).1,hz⟩ (a z))
  obtain ⟨r,u,_,d,b⟩ := selectedV7155Select p q ⟨w,cw⟩
    (fun y => ⟨f y,x,(a y).1,c,rfl⟩) T ht hi F rep
  refine ⟨⟨w,cw⟩,u,fun y => (b y).2.2,?_⟩
  intro y g e
  have l := selectedV7154Occurrence p q g (f y) e (a y).1 x c
  have v : (∀ i, y ∈ U (g i)) ↔ g = f y :=
    ⟨fun t => (occ y).unique ⟨e,t⟩ (a y),fun t => t.symm ▸ (a y).2⟩
  refine ⟨v.trans l.symm,fun t => ?_⟩
  have eq := (d y g e).mp (l.mpr (v.mp t))
  rw [eq]
  exact (b y).2.1

theorem selectedV7156Descend {Y : Type} [TopologicalSpace Y] [CompactSpace Y] [T2Space Y]
    (v : ∀ k : ℕ, K _⦋k⦌ → C(S₂ k × Y,S₂ k))
    (nat : ∀ {a b : ℕ} (f : ⦋a⦌ ⟶ ⦋b⦌) (q : K _⦋b⦌) (x : S₂ a) (y : Y),
      M₂ f (v a (K.map f.op q) (x,y)) = v b q (M₂ f x,y)) :
    ∃ H : C(SSet.toTop.obj K,C(I × Y,SSet.toTop.obj K)),
      ∀ k (q : K _⦋k⦌) (x : S₂ k) t y,
        H (R₇ K q x) (t,y) = R₇ K q (L₇ x (v k q (x,y)) t) := by
  let P (k : ℕ) (q : K _⦋k⦌) : C(S₂ k × (I × Y),S₂ k) :=
    ⟨fun z => L₇ z.1 (v k q (z.1,z.2.2)) z.2.1,by
      apply Continuous.subtype_mk
      change Continuous (fun z : S₂ k × (I × Y) =>
        (1-z.2.1.val) • z.1.val + z.2.1.val • (v k q (z.1,z.2.2)).val)
      fun_prop⟩
  let d := fun k (q : K _⦋k⦌) => ((R₇ K q).comp (P k q)).curry
  obtain ⟨h,e⟩ := selectedV7143Descend (K := K) (fun k q x => d k q x) (by
    intro a b f q x
    apply ContinuousMap.ext
    rintro ⟨t,y⟩
    change R₇ K (K.map f.op q) (L₇ x (v a (K.map f.op q) (x,y)) t) =
      R₇ K q (L₇ (M₂ f x) (v b q (M₂ f x,y)) t)
    rw [selectedV7143Unit,selectedV7147Affine,nat])
  have ch : Continuous h := by
    rw [continuous_def]
    intro U hu
    apply selectedV7143Open (K := K)
    intro k q
    have eq : (R₇ K q) ⁻¹' (h ⁻¹' U) = d k q ⁻¹' U := by
      ext x
      change h (R₇ K q x) ∈ U ↔ _
      rw [e]
      rfl
    rw [eq]
    exact hu.preimage (d k q).continuous
  exact ⟨⟨h,ch⟩,fun k q x t y => DFunLike.congr_fun (e k q x) (t,y)⟩

theorem selectedV7156Move {Y : Type} [TopologicalSpace Y] [CompactSpace Y] [T2Space Y]
    (F G : C(Y,SSet.toTop.obj K)) (B : Set Y)
    (v : ∀ k : ℕ, K _⦋k⦌ → C(S₂ k × Y,S₂ k))
    (nat : ∀ {a b : ℕ} (f : ⦋a⦌ ⟶ ⦋b⦌) (q : K _⦋b⦌) (x : S₂ a) (y : Y),
      M₂ f (v a (K.map f.op q) (x,y)) = v b q (M₂ f x,y))
    (rep : ∀ y, ∃ k (q : K _⦋k⦌) (x : S₂ k), R₇ K q x = F y ∧
      R₇ K q (v k q (x,y)) = G y ∧ (y ∈ B → v k q (x,y) = x)) :
    F.HomotopicRel G B := by
  obtain ⟨H,e⟩ := selectedV7156Descend (K := K) v nat
  refine ⟨{ toFun := fun z => H (F z.2) z
            continuous_toFun := continuous_eval.comp
              ((H.continuous.comp (F.continuous.comp continuous_snd)).prodMk continuous_id)
            map_zero_left := ?_
            map_one_left := ?_
            prop' := ?_ }⟩
  · intro y
    obtain ⟨k,q,x,a,_,_⟩ := rep y
    rw [← a,e,(L₇ _ _).source]
  · intro y
    obtain ⟨k,q,x,a,b,_⟩ := rep y
    rw [← a,e,(L₇ _ _).target,b]
  intro t y hy
  obtain ⟨k,q,x,a,_,c⟩ := rep y
  change H (F y) (t,y) = F y
  rw [← a,e,c hy,selectedV7147Fixed]

theorem selectedV7156Approx {J : Type} (γ : Γ₈) (a : J → C(S₂ 2,T₈))
    (p : J → D₂ 2)
    (v : ∀ k : ℕ, D₂ k → C(S₂ k × T₈,S₂ k))
    (nat : ∀ {r s : ℕ} (f : ⦋r⦌ ⟶ ⦋s⦌) (q : D₂ s) (x : S₂ r) (y : T₈),
      M₂ f (v r ((N₂).map f.op q) (x,y)) = v s q (M₂ f x,y))
    (hit : ∀ j x, ∃ k (q : D₂ k) (z : S₂ k),
      R₇ N₂ q z = e₈ γ (a j x) ∧ R₇ N₂ q (v k q (z,a j x)) = R₇ N₂ (p j) x) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧ ∀ j x, G (a j x) = R₇ N₂ (p j) x := by
  obtain ⟨H,e⟩ := selectedV7156Descend (K := N₂) v nat
  let G : C(T₈,X₀) := ⟨fun y => H (e₈ γ y) (1,y),continuous_eval.comp
    ((H.continuous.comp (e₈ γ).continuous).prodMk (continuous_const.prodMk continuous_id))⟩
  have endpt (y : T₈) (k : ℕ) (q : D₂ k) (x : S₂ k) (r : R₇ N₂ q x = e₈ γ y) :
      R₇ N₂ q (v k q (x,y)) = G y := by
    change _ = H (e₈ γ y) (1,y)
    rw [← r,e,(L₇ _ _).target]
  refine ⟨G,selectedV7156Move (K := N₂) _ _ _ v nat ?_,?_⟩
  · intro y
    by_cases b : y ∈ b₉
    · have r : R₇ N₂ (selectedV7124Base 0) (V₅ 0) = e₈ γ y :=
        (selectedV7133Vertex (selectedV7124Base 0) 0).trans (selectedV7146Rim γ y b).symm
      exact ⟨0,_,_,r,endpt y _ _ _ r,fun _ => Subsingleton.elim _ _⟩
    obtain ⟨k,q,x,r⟩ := selectedV7143Present (K := N₂) (e₈ γ y)
    exact ⟨k,q,x,r,endpt y k q x r,fun h => (b h).elim⟩
  intro j x
  obtain ⟨k,q,z,r,s⟩ := hit j x
  exact (endpt _ _ _ _ r).symm.trans s

theorem selectedV7156Lift {J : Type} [Finite J] (F : C(T₈,X₀))
    (a : J → C(S₂ 2,T₈)) (cov : ∀ y, ∃ j x, a j x = y)
    (q : D₂ 3) (g : J → (⦋2⦌ ⟶ ⦋3⦌))
    (rep : ∀ j x, R₇ N₂ ((N₂).map (g j).op q) x = F (a j x))
    (allow : T₈ → ∀ k : ℕ, (⦋k⦌ ⟶ ⦋3⦌) → Prop)
    (uniq : ∀ y, SelectedV7154Unique (K := N₂) q (allow y))
    (mem : ∀ j x, M₂ (g j) x ∈ SelectedV7154Range (K := N₂) q (allow (a j x))) :
    ∃! U : C(T₈,S₂ 3), (∀ j x, U (a j x) = M₂ (g j) x) ∧ ∀ y, R₇ N₂ q (U y) = F y := by
  let u := fun j => (⟨M₂ (g j),_root_.stdSimplex.continuous_map (g j)⟩ : C(S₂ 2,S₂ 3))
  have r (j x) : R₇ N₂ q (u j x) = F (a j x) :=
    (selectedV7143Unit N₂ (g j) q x).symm.trans (rep j x)
  have coh (i j x y) (e : a i x = a j y) : u i x = u j y := by
    have b := mem j y
    rw [← e] at b
    apply selectedV7154Injective (K := N₂) q _ (uniq _) (mem i x) b
    exact (r i x).trans ((congrArg F e).trans (r j y).symm)
  obtain ⟨U,h,k⟩ := selectedV7146Glue a cov u coh
  refine ⟨U,⟨h,?_⟩,fun V v => k V v.1⟩
  intro y
  obtain ⟨j,x,rfl⟩ := cov y
  rw [h,r]

theorem selectedV7156Patch (γ : Γ₈) (q : D₂ 3) (h : SelectedV7155Outer q)
    (U : C(T₈,S₂ 3)) (rep : ∀ y, R₇ N₂ q (U y) = e₈ γ y)
    (rim : ∀ y ∈ b₉, U y = D₈ true y) :
    ∃ n : ℤ, γ.Homotopic (w₀ n) := by
  let H : C(I × T₈,S₂ 3) := ⟨fun z => L₇ (U z.2) (D₈ true z.2) z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × T₈ =>
      (1-z.1.val) • (U z.2).val + z.1.val • (D₈ true z.2).val)
    fun_prop⟩
  have r : (e₈ γ).HomotopicRel ((R₇ N₂ q).comp (D₈ true)) b₉ := by
    refine ⟨{ toFun := (R₇ N₂ q).comp H
              continuous_toFun := ((R₇ N₂ q).comp H).continuous
              map_zero_left := fun y => (congrArg (R₇ N₂ q) (L₇ (U y) (D₈ true y)).source).trans (rep y)
              map_one_left := fun y => congrArg (R₇ N₂ q) (L₇ (U y) (D₈ true y)).target
              prop' := ?_ }⟩
    intro t y b
    change R₇ N₂ q (L₇ (U y) (D₈ true y) t) = e₈ γ y
    rw [← rim y b,selectedV7147Fixed,rep]
  obtain ⟨n,e⟩ := selectedV7155Word q h
  have w := (selectedV7146Square _ _).mpr
    ((r.trans (selectedV7150Smooth (K := N₂) q)).trans e)
  exact ⟨[n].sum,w.trans (selectedV7144Fold [n])⟩

theorem selectedV7156Cancel {x y : L₀} (p : Path z₀ x) (u : Path z₀ x)
    (w : Path x y) (v : Path z₀ y) :
    (((p.trans u.symm).trans ((u.trans w).trans v.symm))).Homotopic
      ((p.trans w).trans v.symm) := by
  apply (Path.Homotopic.trans_assoc _ _ _).symm.trans
  apply Path.Homotopic.hcomp _ (.refl _)
  apply (Path.Homotopic.trans_assoc _ _ _).symm.trans
  apply Path.Homotopic.hcomp _ (.refl _)
  exact (Path.Homotopic.trans_assoc _ _ _).trans
    (((Path.Homotopic.refl p).hcomp (Path.Homotopic.symm_trans u)).trans
      (Path.Homotopic.trans_refl p))

def SelectedV7156Strip : ℕ → ∀ x : L₀, Path z₀ x → Path z₀ x → Prop
  | 0, _, p, u => p.Homotopic u
  | k+1, y, p, v => ∃ (x : L₀) (a u : Path z₀ x) (w : Path x y),
      SelectedV7156Strip k x a u ∧ p.Homotopic (a.trans w) ∧
      ∃ (q : D₂ 3) (U : C(T₈,S₂ 3)), SelectedV7155Outer q ∧
        (∀ t, R₇ N₂ q (U t) = e₈ ((u.trans w).trans v.symm) t) ∧
        ∀ t ∈ b₉, U t = D₈ true t

theorem selectedV7156Reduce (k : ℕ) (x : L₀) (p u : Path z₀ x)
    (h : SelectedV7156Strip k x p u) :
    ∃ n : ℤ, (p.trans u.symm).Homotopic (w₀ n) := by
  induction k generalizing x with
  | zero =>
    change p.Homotopic u at h
    refine ⟨0,((h.hcomp (.refl _)).trans (Path.Homotopic.trans_symm u)).trans ?_⟩
    rw [← selectedV7130Eq,← selectedV7130Read,map_zero,toMul_zero,map_one]
    exact (inv_one : (1 : FundamentalGroup L₀ z₀)⁻¹ = 1)
  | succ k ih =>
    obtain ⟨y,a,b,w,r,s,q,U,c,d,e⟩ := h
    obtain ⟨i,l⟩ := ih y a b r
    obtain ⟨j,t⟩ := selectedV7156Patch ((b.trans w).trans u.symm) q c U d e
    exact ⟨i+j,(s.hcomp (.refl _)).trans ((selectedV7156Cancel a b w u).symm.trans
      ((l.hcomp t).trans (selectedV7130Glue i j)))⟩

theorem selectedV7156Null (γ : Γ₈) (c : SelectedV7139Closed γ)
    (h : ∃ k, SelectedV7156Strip k z₀ γ (Path.refl z₀)) :
    γ.Homotopic (Path.refl z₀) := by
  obtain ⟨k,hk⟩ := h
  obtain ⟨n,r⟩ := selectedV7156Reduce k _ _ _ hk
  have a : γ.Homotopic (w₀ n) := (Path.Homotopic.trans_refl γ).symm.trans r
  exact selectedV7143Zero γ c ([n].map Sph₃) (a.trans (selectedV7144Fold [n]).symm)

theorem selectedV7156Kernel (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ k, SelectedV7156Strip k z₀ γ (Path.refl z₀)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  have b := selectedV7139Projection.mpr (fun γ c => selectedV7156Null γ c (data γ c))
  exact ⟨selectedV7138Complete.mp b,⟨AddEquiv.ofBijective a₀ b⟩⟩

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7156Reflect {x : K _⦋0⦌} {i : Fin (n+1)} {f g : SSet.PtSimplex K n x}
    (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) i)
    (q : K _⦋n+1⦌)
    (rim : ∀ j : Fin (n+2), ∀ t : S₂ n,
      R₇ K q (F₅ j t) = selectedV7128Eval r.map (F₅ j t)) :
    Nonempty (SSet.PtSimplex.RelStruct f g i) := by
  let E := SSet.yonedaEquiv (X := S₆ K) (n := ⦋n+1⦌)
  let F := E.symm ((U₆ K).app _ q)
  have eq : selectedV7128Eval F = R₇ K q :=
    congrArg (TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n+1⦌)) (E.apply_symm_apply _)
  refine selectedV7153Reflect r F ?_ ⟨q,(E.apply_symm_apply _).symm⟩
  intro j
  apply (SSet.yonedaEquiv (X := S₆ K) (n := ⦋n⦌)).injective
  apply (TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌)).injective
  apply ContinuousMap.ext
  intro t
  change selectedV7128Eval (SSet.stdSimplex.δ j ≫ F) t =
    selectedV7128Eval (SSet.stdSimplex.δ j ≫ r.map) t
  rw [← selectedV7128Restrict,← selectedV7128Restrict,eq,rim]

theorem selectedV7156Relative (F : C(S₂ n,SSet.toTop.obj K)) (p : K _⦋n⦌)
    (v : ∀ k : ℕ, K _⦋k⦌ → C(S₂ k × S₂ n,S₂ k))
    (nat : ∀ {a b : ℕ} (f : ⦋a⦌ ⟶ ⦋b⦌) (q : K _⦋b⦌) (x : S₂ a) (y : S₂ n),
      M₂ f (v a (K.map f.op q) (x,y)) = v b q (M₂ f x,y))
    (fixed : ∀ y ∈ R₂ n, F y = R₇ K p y ∧ v n p (y,y) = y)
    (inside : ∀ y ∉ R₂ n, ∃ k (q : K _⦋k⦌) (x : S₂ k),
      R₇ K q x = F y ∧ R₇ K q (v k q (x,y)) = R₇ K p y) :
    F.HomotopicRel (R₇ K p) (R₂ n) := by
  apply selectedV7156Move (K := K) _ _ _ v nat
  intro y
  by_cases h : y ∈ R₂ n
  · obtain ⟨a,b⟩ := fixed y h
    exact ⟨n,p,y,a.symm,congrArg (R₇ K p) b,fun _ => b⟩
  obtain ⟨k,q,x,a,b⟩ := inside y h
  exact ⟨k,q,x,a,b,fun c => (h c).elim⟩

section Frame
variable {A B X Z : SSet.{0}} {J : Type}

def selectedV7156Pieces (i : A ⟶ B) (v : J → (X ⟶ B)) (k : SimplexCategoryᵒᵖ) :
    A.obj k ⊕ (J × X.obj k) → B.obj k :=
  Sum.elim (fun a => i.app k a) (fun p => (v p.1).app k p.2)

theorem selectedV7156Assemble (i : A ⟶ B) (v : J → (X ⟶ B))
    (h : ∀ k, Function.Bijective (selectedV7156Pieces i v k))
    (b : A ⟶ Z) (u : J → (X ⟶ Z)) :
    ∃! a : B ⟶ Z, i ≫ a = b ∧ ∀ j, v j ≫ a = u j := by
  let E := fun k => Equiv.ofBijective _ (h k)
  let d := fun k (y : B.obj k) => selectedV7156Pieces b u k ((E k).symm y)
  have left (k) (x : A.obj k) : d k (i.app k x) = b.app k x :=
    congrArg (selectedV7156Pieces b u k) ((E k).symm_apply_apply (.inl x))
  have right (k) (j) (x : X.obj k) : d k ((v j).app k x) = (u j).app k x :=
    congrArg (selectedV7156Pieces b u k) ((E k).symm_apply_apply (.inr (j,x)))
  let a : B ⟶ Z := {
    app := fun k => TypeCat.ofHom (d k)
    naturality := by
      intro k l r
      apply ConcreteCategory.hom_ext
      intro y
      change d l (B.map r y) = Z.map r (d k y)
      obtain ⟨x,rfl⟩ := (h k).2 y
      rcases x with x|⟨j,x⟩
      · change d l (B.map r (i.app k x)) = Z.map r (d k (i.app k x))
        have e : i.app l (A.map r x) = B.map r (i.app k x) :=
          ConcreteCategory.congr_hom (i.naturality r) x
        rw [← e,left,left]
        exact ConcreteCategory.congr_hom (b.naturality r) x
      change d l (B.map r ((v j).app k x)) = Z.map r (d k ((v j).app k x))
      have e : (v j).app l (X.map r x) = B.map r ((v j).app k x) :=
        ConcreteCategory.congr_hom ((v j).naturality r) x
      rw [← e,right,right]
      exact ConcreteCategory.congr_hom ((u j).naturality r) x }
  refine ⟨a,⟨?_,?_⟩,?_⟩
  · apply NatTrans.ext
    funext k
    apply ConcreteCategory.hom_ext
    exact left k
  · intro j
    apply NatTrans.ext
    funext k
    apply ConcreteCategory.hom_ext
    exact right k j
  intro c e
  apply NatTrans.ext
  funext k
  apply ConcreteCategory.hom_ext
  intro y
  obtain ⟨x,rfl⟩ := (h k).2 y
  rcases x with x|⟨j,x⟩
  · exact (ConcreteCategory.congr_hom (NatTrans.congr_app e.1 k) x).trans (left k x).symm
  exact (ConcreteCategory.congr_hom (NatTrans.congr_app (e.2 j) k) x).trans (right k j x).symm

open scoped SSet.modelCategoryQuillen

theorem selectedV7156Frame (i : A ⟶ B) (v : J → B _⦋0⦌)
    (h : ∀ (k l : SimplexCategoryᵒᵖ), Function.Bijective (selectedV7156Pieces
      (prod.map (𝟙 (SSet.stdSimplex.{0}.obj k.unop)) i)
      (fun j => prod.lift (𝟙 _) (SSet.const (v j))) l)) :
    HomotopicalAlgebra.Fibration (selectedV7125Restrict i) := by
  apply selectedV7155Frame i v
  intro k b u
  exact selectedV7156Assemble _ _ (h k) b u

end Frame

#print axioms selectedV7156Local
#print axioms selectedV7156Select
#print axioms selectedV7156Descend
#print axioms selectedV7156Move
#print axioms selectedV7156Approx
#print axioms selectedV7156Lift
#print axioms selectedV7156Patch
#print axioms selectedV7156Cancel
#print axioms SelectedV7156Strip
#print axioms selectedV7156Reduce
#print axioms selectedV7156Null
#print axioms selectedV7156Kernel
#print axioms selectedV7156Reflect
#print axioms selectedV7156Relative
#print axioms selectedV7156Pieces
#print axioms selectedV7156Assemble
#print axioms selectedV7156Frame
end
end KUOS.Architecture.QiC60KanV7156
