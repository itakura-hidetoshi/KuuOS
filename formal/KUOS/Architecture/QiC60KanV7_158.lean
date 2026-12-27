import KUOS.Architecture.QiC60KanV7_157

/-! Relative seams, actual double and triple loops, and residual obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7158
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

def SelectedV7158Occurrence (q : K _⦋m⦌) (p : K.nonDegenerate n) (x : S₂ m) :=
  { f : ⦋n⦌ ⟶ ⦋m⦌ // K.map f.op q = p.val ∧ ∀ i, x.val (f i) ≠ 0 }

theorem selectedV7158Orbit (q : K _⦋m⦌) (p : K.nonDegenerate n) (x : S₂ m)
    (a b : SelectedV7158Occurrence (K := K) q p x) :
    ∃ perm : Equiv.Perm (SelectedV7158Occurrence (K := K) q p x),
      perm a = b ∧ perm b = a ∧ (∀ c, perm (perm c) = c) ∧ ∀ c, c ≠ a → c ≠ b → perm c = c := by
  exact ⟨Equiv.swap a b,Equiv.swap_apply_left _ _,Equiv.swap_apply_right _ _,
    fun c => Equiv.swap_apply_self _ _ c,fun _ h k => Equiv.swap_apply_of_ne_of_ne h k⟩

theorem selectedV7158Stabilizer (q : K _⦋m⦌) (p : K.nonDegenerate n) (x : S₂ m)
    (a : SelectedV7158Occurrence (K := K) q p x) :
    (∀ perm : Equiv.Perm (SelectedV7158Occurrence (K := K) q p x), perm a = a) ↔
      ∀ b : SelectedV7158Occurrence (K := K) q p x, b = a := by
  constructor
  · intro h b
    obtain ⟨perm,e,_⟩ := selectedV7158Orbit (K := K) q p x a b
    exact e.symm.trans (h perm)
  exact fun h perm => h (perm a)

theorem selectedV7158Toward (f : ⦋m⦌ ⟶ ⦋n⦌) (i : Fin (m+1)) (t : I) :
    ∃ (u : C(S₂ m,S₂ m)) (v : C(S₂ n,S₂ n)),
      (∀ x, u x = L₇ x (V₅ i) t) ∧ (∀ y, v y = L₇ y (V₅ (f i)) t) ∧
      (∀ x, M₂ f (u x) = v (M₂ f x)) ∧ u (V₅ i) = V₅ i ∧
      (t = 1 → ∀ x, u x = V₅ i) := by
  let w (k : ℕ) (j : Fin (k+1)) : C(S₂ k,S₂ k) :=
    ⟨fun x => L₇ x (V₅ j) t,by
      apply Continuous.subtype_mk
      change Continuous (fun x : S₂ k => (1-t.val) • x.val +
        t.val • (V₅ j : S₂ k).val)
      fun_prop⟩
  refine ⟨w m i,w n (f i),fun _ => rfl,fun _ => rfl,?_,selectedV7147Fixed _ _,?_⟩
  · intro x
    change M₂ f (L₇ x (V₅ i) t) = L₇ (M₂ f x) (V₅ (f i)) t
    rw [selectedV7147Affine,_root_.stdSimplex.map_vertex]
  intro h x
  change L₇ x (V₅ i) t = _
  rw [h,(L₇ _ _).target]

def SelectedV7158Seam (q : K _⦋m⦌) (r : K _⦋n⦌)
    (x y : S₂ m) (z w : S₂ n) : Prop :=
  (x = y ∧ z = w) ∨
  ∃ (k : ℕ) (p : K.nonDegenerate k) (f : ⦋k⦌ ⟶ ⦋m⦌) (g : ⦋k⦌ ⟶ ⦋n⦌)
    (b : S₂ k), K.map f.op q = p.val ∧ K.map g.op r = p.val ∧
      x ∈ M₂ f '' (R₂ k)ᶜ ∧ z ∈ M₂ g '' (R₂ k)ᶜ ∧ y = M₂ f b ∧ w = M₂ g b

theorem selectedV7158Seam (q : K _⦋m⦌) (r : K _⦋n⦌)
    (x y : S₂ m) (z w : S₂ n) (start : R₇ K q x = R₇ K r z)
    (h : SelectedV7158Seam (K := K) q r x y z w) (t : I) :
    R₇ K q (L₇ x y t) = R₇ K r (L₇ z w t) := by
  rcases h with ⟨rfl,rfl⟩|⟨k,p,f,g,b,a,c,⟨u,hu,rfl⟩,⟨v,hv,rfl⟩,rfl,rfl⟩
  · rw [selectedV7147Fixed,selectedV7147Fixed,start]
  rw [← selectedV7143Unit,← selectedV7143Unit,a,c] at start
  have e := selectedV7149Injective p hu hv start
  subst v
  exact selectedV7151Common (K := K) q r f g (a.trans c.symm) u b t

theorem selectedV7158Relative {J D Y : Type} [Finite J] [TopologicalSpace D]
    [CompactSpace D] [TopologicalSpace Y] [T2Space Y]
    (a : J → C(D,Y)) (cov : ∀ y, ∃ j x, a j x = y)
    (F : C(Y,SSet.toTop.obj K)) (B : Set Y)
    (d : J → ℕ) (q : ∀ j, K _⦋d j⦌) (u v : ∀ j, C(D,S₂ (d j)))
    (start : ∀ j x, R₇ K (q j) (u j x) = F (a j x))
    (rim : ∀ j x, a j x ∈ B → u j x = v j x)
    (seam : ∀ i j x y, a i x = a j y →
      SelectedV7158Seam (K := K) (q i) (q j) (u i x) (v i x) (u j y) (v j y)) :
    ∃ G : C(Y,SSet.toTop.obj K), F.HomotopicRel G B ∧
      ∀ j x, G (a j x) = R₇ K (q j) (v j x) := by
  let H (j : J) : C(I × D,S₂ (d j)) :=
    ⟨fun z => L₇ (u j z.2) (v j z.2) z.1,by
      apply Continuous.subtype_mk
      change Continuous (fun z : I × D =>
        (1-z.1.val) • (u j z.2).val + z.1.val • (v j z.2).val)
      fun_prop⟩
  let P := fun j => (R₇ K (q j)).comp (H j)
  have coh (i j : J) (t : I) (x y : D) (e : a i x = a j y) :
      P i (t,x) = P j (t,y) :=
    selectedV7158Seam (K := K) _ _ _ _ _ _
      ((start i x).trans ((congrArg F e).trans (start j y).symm)) (seam i j x y e) t
  let E : J → C(D,SSet.toTop.obj K) := fun j => ⟨fun x => P j (1,x),
    (P j).continuous.comp (continuous_const.prodMk continuous_id)⟩
  obtain ⟨G,h,_⟩ := selectedV7146Glue a cov E (fun i j => coh i j 1)
  refine ⟨G,selectedV7146Relative a cov _ _ _ P ?_ ?_ ?_ coh,?_⟩
  · exact fun j x => (congrArg (R₇ K (q j)) (L₇ (u j x) (v j x)).source).trans (start j x)
  · exact fun j x => (h j x).symm
  · intro j t x b
    change R₇ K (q j) (L₇ (u j x) (v j x) t) = _
    rw [← rim j x b,selectedV7147Fixed,start]
  exact fun j x => (h j x).trans (congrArg (R₇ K (q j)) (L₇ (u j x) (v j x)).target)

theorem selectedV7158Cover (s : Finset I) (z : (0 : I) ∈ s) (o : (1 : I) ∈ s) :
    ∀ y, ∃ (j : Tri s) (x : S₂ 2), A₅ s j x = y := by
  intro y
  obtain ⟨a,b,c,d,i,j,t,u,e⟩ := selectedV7144Triangles s z o y
  exact ⟨((⟨(⟨a,i.1⟩,⟨b,i.2.1⟩),i⟩,⟨(⟨c,j.1⟩,⟨d,j.2.1⟩),j⟩),t),u,e⟩

theorem selectedV7158Approx (γ : Γ₈) (s : Finset I) (z : (0 : I) ∈ s) (o : (1 : I) ∈ s)
    (d : Tri s → ℕ) (q : ∀ j, D₂ (d j)) (u : ∀ j, C(S₂ 2,S₂ (d j)))
    (f : ∀ j, ⦋2⦌ ⟶ ⦋d j⦌)
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = e₈ γ (A₅ s j x))
    (rim : ∀ j x, A₅ s j x ∈ b₉ → u j x = M₂ (f j) x)
    (seam : ∀ i j x y, A₅ s i x = A₅ s j y →
      SelectedV7158Seam (K := N₂) (q i) (q j) (u i x) (M₂ (f i) x) (u j y) (M₂ (f j) y)) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (A₅ s j x) = R₇ N₂ ((N₂).map (f j).op (q j)) x := by
  let v := fun j => (⟨M₂ (f j),_root_.stdSimplex.continuous_map (f j)⟩ : C(S₂ 2,S₂ (d j)))
  obtain ⟨G,h,e⟩ := selectedV7158Relative (K := N₂) (A₅ s)
    (selectedV7158Cover s z o) (e₈ γ) b₉ d q u v start rim seam
  exact ⟨G,h,fun j x => (e j x).trans (selectedV7143Unit N₂ (f j) (q j) x).symm⟩


def SelectedV7158Mesh (γ δ : Γ₈) : Prop :=
  ∃ (s : Finset I) (d : Tri s → ℕ) (q : ∀ j, D₂ (d j))
    (u v : ∀ j, C(S₂ 2,S₂ (d j))), (0 : I) ∈ s ∧ (1 : I) ∈ s ∧
    (∀ j x, R₇ N₂ (q j) (u j x) = e₈ γ (A₅ s j x)) ∧
    (∀ j x, R₇ N₂ (q j) (v j x) = e₈ δ (A₅ s j x)) ∧
    (∀ j x, A₅ s j x ∈ b₉ → u j x = v j x) ∧
    ∀ i j x y, A₅ s i x = A₅ s j y →
      SelectedV7158Seam (K := N₂) (q i) (q j) (u i x) (v i x) (u j y) (v j y)

theorem selectedV7158Mesh (γ δ : Γ₈) (h : SelectedV7158Mesh γ δ) :
    γ.Homotopic δ := by
  obtain ⟨s,d,q,u,v,z,o,a,b,r,c⟩ := h
  have cov := selectedV7158Cover s z o
  obtain ⟨G,p,e⟩ := selectedV7158Relative (K := N₂) (A₅ s) cov (e₈ γ) b₉ d q u v a r c
  have w : G = e₈ δ := by
    apply ContinuousMap.ext
    intro y
    obtain ⟨j,x,rfl⟩ := cov y
    exact (e j x).trans (b j x)
  rw [w] at p
  exact (selectedV7146Square γ δ).mpr p

theorem selectedV7158Multiply (y : G₀) (γ : Γ₈) (e : s₀ y.toMul = cl₈ γ) :
    s₀ ((2 : ℤ) • y).toMul = cl₈ (γ.trans γ) ∧
    s₀ ((3 : ℤ) • y).toMul = cl₈ ((γ.trans γ).trans γ) := by
  have a : (2 : ℤ) • y = y + y := by rw [two_smul]
  have b : (3 : ℤ) • y = y + y + y := by
    rw [show (3 : ℤ) = 2 + 1 by decide,add_smul,one_smul,a]
  constructor
  · rw [a,toMul_add,map_mul,e,selectedV7130Product]
  · rw [b,toMul_add,map_mul,toMul_add,map_mul,e,selectedV7130Product,selectedV7130Product]

theorem selectedV7158Member (y : G₀) (γ : Γ₈) (e : s₀ y.toMul = cl₈ γ)
    (i : ℤ) (mesh : SelectedV7158Mesh γ (w₀ i)) : a₀ i = y := by
  have r : (a₀ i).toMul = y.toMul := by
    apply (s₀).injective
    rw [selectedV7130Read,e]
    exact (selectedV7130Eq _ _).mpr (selectedV7158Mesh _ _ mesh).symm
  exact congrArg Additive.ofMul r

theorem selectedV7158Powers (y : G₀) (γ : Γ₈) (e : s₀ y.toMul = cl₈ γ)
    (i j : ℤ) (two : SelectedV7158Mesh (γ.trans γ) (w₀ i))
    (three : SelectedV7158Mesh ((γ.trans γ).trans γ) (w₀ j)) :
    a₀ i = (2 : ℤ) • y ∧ a₀ j = (3 : ℤ) • y ∧ ρ₇ y = 0 ∧ a₀ (j-i) = y := by
  obtain ⟨u,v⟩ := selectedV7158Multiply y γ e
  have a := selectedV7158Member _ _ u i two
  have b := selectedV7158Member _ _ v j three
  have cop : IsCoprime (2 : ℤ) 3 := ⟨-1,1,by decide⟩
  refine ⟨a,b,selectedV7157Bezout y 2 3 cop ⟨i,a⟩ ⟨j,b⟩,?_⟩
  rw [map_sub,b,a,← sub_smul,show (3 : ℤ) - 2 = 1 by decide,one_smul]

theorem selectedV7158Torsion (y : G₀) (h : d₈ y = 0) (m : ℤ) :
    (∃ i, a₀ i = m • y) ↔ m • y = 0 := by
  constructor
  · rintro ⟨i,e⟩
    have a := congrArg d₈ e
    rw [selectedV7138Retract,map_zsmul,h,smul_zero] at a
    rw [← e,a,map_zero]
  intro e
  exact ⟨0,(map_zero a₀).trans e.symm⟩

theorem selectedV7158Obstruction (y : G₀) (h : d₈ y = 0) (ne : y ≠ 0) :
    (¬ ∃ i, a₀ i = (2 : ℤ) • y) ∨ (¬ ∃ i, a₀ i = (3 : ℤ) • y) := by
  by_cases a : ∃ i, a₀ i = (2 : ℤ) • y
  · right
    intro b
    have r := selectedV7157Bezout y 2 3 ⟨-1,1,by decide⟩ a b
    change y - a₀ (d₈ y) = 0 at r
    rw [h,map_zero,sub_zero] at r
    exact ne r
  exact Or.inl a

theorem selectedV7158Kernel (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ i j : ℤ, SelectedV7158Mesh (γ.trans γ) (w₀ i) ∧
      SelectedV7158Mesh ((γ.trans γ).trans γ) (w₀ j)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7157Detection
  intro y hy
  obtain ⟨γ,e,f⟩ := (selectedV7138Spec y 0).mp hy
  obtain ⟨i,j,u,v⟩ := data γ ((selectedV7139ClosedIff γ).mpr f)
  obtain ⟨a,b,_⟩ := selectedV7158Powers y γ e i j u v
  exact ⟨2,3,⟨-1,1,by decide⟩,⟨i,a⟩,⟨j,b⟩⟩

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7158Inject {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (cmp : C → D) (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n))
        (q : K _⦋n+1⦌), ∀ j : Fin (n+2), ∀ t : S₂ n,
          R₇ K q (F₅ j t) = selectedV7128Eval r.map (F₅ j t)) :
    Function.Injective cmp := by
  intro a b h
  obtain ⟨f,rfl⟩ := onto a
  obtain ⟨g,rfl⟩ := onto b
  obtain ⟨r,q,u⟩ := lift f g h
  exact eq f g (selectedV7156Reflect r q u)


theorem selectedV7158Finite {A : Type} [Finite A] (observe : ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂) → A) :
    ∃ a b : ((Δ[2] : SSet.{0}) ⨯ Δ[2] ⟶ N₂), a ≠ b ∧ observe a = observe b ∧
      prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ a =
        prod.map (𝟙 (Δ[2] : SSet.{0})) (SSet.boundary 2).ι ≫ b ∧
      ∀ v : (Δ[2] : SSet.{0}) _⦋0⦌,
        prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ a =
        prod.lift (𝟙 (Δ[2] : SSet.{0})) (SSet.const v) ≫ b := by
  obtain ⟨F,inj,h⟩ := selectedV7157Blind
  have bad : ¬ Function.Injective (observe ∘ F) := by
    intro e
    haveI : Finite ℤ := Finite.of_injective _ e
    exact not_finite ℤ
  by_contra no
  apply bad
  intro i j e
  by_contra n
  exact no ⟨F i,F j,fun k => n (inj k),e,h i j⟩


local notation "Band" => SelectedV7150Band
local notation "Tile" => (fun s : Finset I => Band s × Band s)
local notation "B₅" => selectedV7150Rect

theorem selectedV7158Ring (s : Finset I) (a b c d : Band s)
    (h : a.val.2.val = b.val.1.val) (k : c.val.2.val = d.val.1.val)
    (F : C(T₈,X₀)) (q : Tri s → D₂ 3) (u v : Tri s → C(S₂ 2,S₂ 3))
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = F (A₅ s j x))
    (seam : ∀ i j x y, A₅ s i x = A₅ s j y →
      SelectedV7158Seam (K := N₂) (q i) (q j) (u i x) (v i x) (u j y) (v j y))
    (t : I) :
    let P := fun j x r => R₇ N₂ (q j) (L₇ (u j x) (v j x) r)
    ∃ x y z, selectedV7143Half x = (t,t) ∧ selectedV7143Half y = (1,t) ∧
      selectedV7143Half z = (t,0) ∧ ∀ r : I,
      P ((a,c),false) x r = P ((a,c),true) x r ∧
      P ((a,c),true) y r = P ((a,d),false) z r ∧
      P ((a,d),false) y r = P ((b,d),true) z r ∧
      P ((b,d),true) x r = P ((b,d),false) x r ∧
      P ((b,d),false) z r = P ((b,c),true) y r ∧
      P ((b,c),true) z r = P ((a,c),false) y r := by
  intro P
  have move (i j : Tri s) (x y : S₂ 2) (e : A₅ s i x = A₅ s j y) (r : I) :
      P i x r = P j y r :=
    selectedV7158Seam (K := N₂) _ _ _ _ _ _
      ((start i x).trans ((congrArg F e).trans (start j y).symm)) (seam i j x y e) r
  obtain ⟨u,hu⟩ := selectedV7143Bary t t le_rfl
  obtain ⟨v,hv⟩ := selectedV7143Bary 1 t t.property.2
  obtain ⟨w,hw⟩ := selectedV7143Bary t 0 t.property.1
  have e (i : Band s) := selectedV7143Ends i.val.1.val i.val.2.val
  have x := ((e a).2.trans h).trans (e b).1.symm
  have y := ((e c).2.trans k).trans (e d).1.symm


  refine ⟨u,v,w,hu,hv,hw,?_⟩
  intro r
  refine ⟨move _ _ _ _ ?_ r,move _ _ _ _ ?_ r,move _ _ _ _ ?_ r,
    move _ _ _ _ ?_ r,move _ _ _ _ ?_ r,move _ _ _ _ ?_ r⟩
  · change B₅ s (a,c) (selectedV7143Half u) =
      B₅ s (a,c) (selectedV7143Half u).swap
    exact congrArg (B₅ s (a,c)) (hu.trans (congrArg Prod.swap hu).symm)
  · change B₅ s (a,c) (selectedV7143Half v).swap =
      B₅ s (a,d) (selectedV7143Half w)
    rw [hv,hw]
    exact Prod.ext rfl y
  · change B₅ s (a,d) (selectedV7143Half v) =
      B₅ s (b,d) (selectedV7143Half w).swap
    rw [hv,hw]
    exact Prod.ext x rfl
  · change B₅ s (b,d) (selectedV7143Half u).swap =
      B₅ s (b,d) (selectedV7143Half u)
    exact congrArg (B₅ s (b,d)) ((congrArg Prod.swap hu).trans hu.symm)
  · change B₅ s (b,d) (selectedV7143Half w) =
      B₅ s (b,c) (selectedV7143Half v).swap
    rw [hw,hv]
    exact Prod.ext rfl y.symm
  change B₅ s (b,c) (selectedV7143Half w).swap =
    B₅ s (a,c) (selectedV7143Half v)
  rw [hw,hv]
  exact Prod.ext x.symm rfl


theorem selectedV7158Witness (y : G₀) (γ : Γ₈) (e : s₀ y.toMul = cl₈ γ)
    (h : d₈ y = 0) (ne : y ≠ 0) :
    ∃ (δ : Γ₈) (z : G₀), (δ = γ.trans γ ∨ δ = (γ.trans γ).trans γ) ∧
      s₀ z.toMul = cl₈ δ ∧ d₈ z = 0 ∧ ρ₇ z ≠ 0 ∧
      (∀ i, ¬ SelectedV7158Mesh δ (w₀ i)) ∧
      ∀ (s : Finset I), (0 : I) ∈ s → (1 : I) ∈ s →
      ∀ u : ∀ a : I, Path z₀ (δ a), u 0 = selectedV7157Prefix δ 0 →
        u 1 = (Path.refl z₀).cast rfl δ.target →
        ∃ a b, Gap s a b ∧ ∃ w : G₀,
          s₀ w.toMul = cl₈ (((u a).trans (δ.subpath a b)).trans (u b).symm) ∧ ρ₇ w ≠ 0 := by
  obtain ⟨p,q⟩ := selectedV7158Multiply y γ e
  have pick : ∃ (δ : Γ₈) (m : ℤ), (δ = γ.trans γ ∨ δ = (γ.trans γ).trans γ) ∧
      s₀ (m • y).toMul = cl₈ δ ∧ ¬ ∃ i, a₀ i = m • y := by
    rcases selectedV7158Obstruction y h ne with a|b
    · exact ⟨γ.trans γ,2,Or.inl rfl,p,a⟩
    exact ⟨(γ.trans γ).trans γ,3,Or.inr rfl,q,b⟩
  obtain ⟨δ,m,c,r,bad⟩ := pick
  have nz : ρ₇ (m • y) ≠ 0 := fun k => bad ((selectedV7157Projection _).2.2.mp k)
  refine ⟨δ,m • y,c,r,?_,nz,fun i u => bad ⟨i,selectedV7158Member _ _ r i u⟩,
    selectedV7157Localize δ _ r nz⟩
  rw [map_zsmul,h,smul_zero]

#print axioms SelectedV7158Occurrence
#print axioms selectedV7158Orbit
#print axioms selectedV7158Stabilizer
#print axioms selectedV7158Toward
#print axioms SelectedV7158Seam
#print axioms selectedV7158Seam
#print axioms selectedV7158Relative
#print axioms selectedV7158Cover
#print axioms selectedV7158Approx
#print axioms SelectedV7158Mesh
#print axioms selectedV7158Mesh
#print axioms selectedV7158Multiply
#print axioms selectedV7158Member
#print axioms selectedV7158Powers
#print axioms selectedV7158Torsion
#print axioms selectedV7158Obstruction
#print axioms selectedV7158Kernel
#print axioms selectedV7158Inject
#print axioms selectedV7158Finite
#print axioms selectedV7158Ring
#print axioms selectedV7158Witness
end
end KUOS.Architecture.QiC60KanV7158
