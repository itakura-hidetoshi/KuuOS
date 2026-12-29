import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_184
import KUOS.Architecture.DependentOriginationEtaV139

/-! Open changes forced by collisions and descent of local repairs.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7185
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


variable (D : Set T₈)

theorem selectedV7185Limit {Q : Plan178 δ ε}
    {x : T₈} (s : stable179 Q x) (j : Fin P.size) (u : Triple j)
    (l : (x,u) ∈ closure (raw181 P D j)) (b : Bool) (t : I) (a : t ∈ times)
    (h : ∀ᶠ y in 𝓝 x, y ∈ D → obs181 P b t y = obs181 Q b t y) :
    R₇ N₂ (P.cell j) (value181 P j b t u) = obs181 Q b t x := by
  let f := obs181 Q b t
  let g := value181 P j b t
  have c : ContinuousAt f x := (selectedV7181Stable Q x).mp s b t a
  have m : (x,g u) ∈ closure ((fun z : T₈ × Triple j => (z.1,g z.2)) '' raw181 P D j) :=
    image_closure_subset_closure_image
      (continuous_fst.prodMk ((selectedV7181Value P j b t).comp continuous_snd)) ⟨(x,u),l,rfl⟩
  by_contra bad
  have o : IsOpen ((R₇ N₂ (P.cell j)) ⁻¹' ({f x} : Set X₀)ᶜ) := by
    obtain ⟨i,q,v,e⟩ := selectedV7143Present (K := N₂) (f x)
    have z := selectedV7167Image (K := N₂) q {v} isClosed_singleton
    rw [Set.image_singleton,e] at z
    exact z.isOpen_compl.preimage (R₇ N₂ (P.cell j)).continuous
  obtain ⟨S,k,w,z⟩ := local_compact_nhds (o.mem_nhds (show g u ∈ _ from bad))
  have a₁ := selectedV7167Image (K := N₂) (P.cell j) S z.isClosed
  have n : f x ∈ ((R₇ N₂ (P.cell j)) '' S)ᶜ := by
    rintro ⟨v,hv,e⟩
    exact w hv e
  have y := c.preimage_mem_nhds (a₁.isOpen_compl.mem_nhds n)
  have p : ((f ⁻¹' ((R₇ N₂ (P.cell j)) '' S)ᶜ) ∩
      {v | v ∈ D → obs181 P b t v = obs181 Q b t v}) ×ˢ S ∈ 𝓝 (x,g u) := by
    rw [nhds_prod_eq]
    exact Filter.prod_mem_prod (Filter.inter_mem y h) k
  obtain ⟨_,⟨⟨hy,eq⟩,hs⟩,⟨v,r⟩,⟨d,e,hr⟩,rfl⟩ := mem_closure_iff_nhds.mp m _ p
  change r = data181 P j v at hr
  subst r
  apply hy
  refine ⟨_,hs,?_⟩
  change R₇ N₂ (P.cell j) (value181 P j b t (data181 P j v)) = obs181 Q b t v
  change P.idx v = j at e
  subst j
  exact eq d


theorem selectedV7185Rim (y : T₈) (k : y ∈ b₉) (b : Bool) (t : I) :
    obs181 P b t y = e₈ δ y := by
  obtain ⟨l,r⟩ := P.rim (P.idx y) y rfl k
  change R₇ N₂ (P.cell (P.idx y)) (L₇ (if b then P.left (P.idx y) y else P.right (P.idx y) y) (P.pivot (P.idx y) y) t) = _
  rw [l,r,ite_self,selectedV7147Fixed,← l]
  exact (P.ends _ y rfl).1

theorem selectedV7185Dense (S : Set T₈) : Dense (S ∪ interior Sᶜ) := by
  intro x
  apply mem_closure_iff.mpr
  intro W o a
  by_cases h : (W ∩ S).Nonempty
  · obtain ⟨y,p,q⟩ := h
    exact ⟨y,p,Or.inl q⟩
  exact ⟨x,a,Or.inr (interior_maximal (fun y e f => h ⟨y,e,f⟩) o a)⟩

variable (Q : Plan178 δ ε) (x : T₈)

def change185 (b : Bool) (t : I) :=
  interior {y | obs181 P b t y ≠ obs181 Q b t y}

theorem selectedV7185Cost (s : stable179 Q x)
    (f g : Bool → I → X₀) (b : Bool) (t : I) (a : t ∈ times) (e : f b t ≠ g b t)
    (h : ∀ S : Set T₈, Dense S → b₉ ⊆ S → f ∈ spectrum183 P S x ∧ g ∈ spectrum183 P S x) :
    x ∈ closure (change185 P Q b t) := by
  let E := {y | obs181 P b t y = obs181 Q b t y}
  let S := E ∪ interior Eᶜ
  have k : b₉ ⊆ S := fun y l => Or.inl ((selectedV7185Rim P y l b t).trans
    (selectedV7185Rim Q y l b t).symm)
  obtain ⟨⟨u,rfl⟩,⟨v,rfl⟩⟩ := h S (selectedV7185Dense E) k
  by_contra n
  have m : ∀ᶠ y in 𝓝 x, y ∈ S → obs181 P b t y = obs181 Q b t y := by
    apply Filter.eventually_of_mem (isClosed_closure.isOpen_compl.mem_nhds
      (show x ∈ (closure (interior Eᶜ))ᶜ from n))
    intro y l w
    exact w.elim id (fun j => False.elim (l (subset_closure j)))
  exact e ((selectedV7185Limit P S s _ _ u.2.property b t a m).trans
    (selectedV7185Limit P S s _ _ v.2.property b t a m).symm)

theorem selectedV7185Open (h : fixed183 P x) (s : stable179 Q x) :
    ∃ b, ∃ t ∈ times, x ∈ closure (change185 P Q b t) := by
  obtain ⟨f,g,⟨b,t,a,e⟩,r⟩ := h
  exact ⟨b,t,a,selectedV7185Cost P Q x s f g b t a e r⟩

theorem selectedV7185Right (p : P.pivot = P.left) (h : fixed183 P x) (s : stable179 Q x) :
    ∃ t ∈ times, x ∈ closure (change185 P Q false t) := by
  obtain ⟨f,g,⟨t,a,e⟩,r⟩ := selectedV7184Right P x p h
  exact ⟨t,a,selectedV7185Cost P Q x s f g false t a e r⟩

theorem selectedV7185Thin (h : fixed183 P x)
    (m : ∀ b, ∀ t ∈ times, interior {y | obs181 P b t y ≠ obs181 Q b t y} = ∅) :
    ¬ stable179 Q x := by
  intro s
  obtain ⟨b,t,a,e⟩ := selectedV7185Open P Q x h s
  rw [change185,m b t a,closure_empty] at e
  exact Set.notMem_empty _ e

theorem selectedV7185Diagonal (A : Plan178 δ δ) (p : A.pivot = A.left)
    (h : fixed183 A x) :
    ∃ B : Plan178 δ δ, good178 B ∧ moves180 (expand181 A B) (fun _ => false) ∧
      ∃ t ∈ times, x ∈ closure (change185 A B false t) := by
  obtain ⟨B,g⟩ := selectedV7179Diagonal δ
  have s := (selectedV7179Local B).mp g
  have n : ¬ stable179 A x := selectedV7185Thin A A x h (by
    intro b t _
    simp)
  exact ⟨B,g,selectedV7181Move A (fun y _ => s y) n (s x),
    selectedV7185Right A B x p h (s x)⟩


section Descent
variable {J : Type} (A : J → Plan178 δ ε) (U : J → Set T₈)

theorem selectedV7185Select [Fintype J] (s : T₈ → J) :
    ∃ B : Plan178 δ ε, ∀ y b t, obs181 B b t y = obs181 (A (s y)) b t y := by
  let K := Σ i : J, Fin (A i).size
  obtain ⟨n,⟨E⟩⟩ : ∃ n : ℕ, Nonempty (K ≃ Fin n) := ⟨_,⟨Fintype.equivFin K⟩⟩
  let p (y : T₈) : K := ⟨s y,(A (s y)).idx y⟩
  let d (k : K) := (A k.1).dim k.2
  let q (k : K) : N₂ _⦋d k⦌ := (A k.1).cell k.2
  let l (k : K) := (A k.1).left k.2
  let r (k : K) := (A k.1).right k.2
  let m (k : K) := (A k.1).pivot k.2
  let B : Plan178 δ ε := ⟨_,fun j => d (E.symm j),fun j => q (E.symm j),
    fun y => E (p y),fun j => l (E.symm j),fun j => r (E.symm j),fun j => m (E.symm j),by
      intro j y a
      subst j
      let H (k : K) := R₇ N₂ (q k) (l k y) = e₈ δ y ∧ R₇ N₂ (q k) (r k y) = e₈ ε y
      change H (E.symm (E (p y)))
      rw [E.symm_apply_apply]
      exact (A (s y)).ends _ y rfl,by
      intro j y a h
      subst j
      let H (k : K) := l k y = m k y ∧ r k y = m k y
      change H (E.symm (E (p y)))
      rw [E.symm_apply_apply]
      exact (A (s y)).rim _ y rfl h⟩
  refine ⟨B,fun y b t => ?_⟩
  let f (k : K) := R₇ N₂ (q k) (L₇ (if b then l k y else r k y) (m k y) t)
  change f (E.symm (E (p y))) = f (p y)
  rw [E.symm_apply_apply]

def agrees185 : Prop :=
  ∀ i j y, y ∈ U i → y ∈ U j → ∀ b, ∀ t ∈ times,
    obs181 (A i) b t y = obs181 (A j) b t y

theorem selectedV7185All (h : agrees185 A U) (i j : J) (y : T₈)
    (l : y ∈ U i) (r : y ∈ U j) (b : Bool) :
    ∀ t, obs181 (A i) b t y = obs181 (A j) b t y := by
  have a := h i j y l r b α₈ (by simp)
  have c := h i j y l r b β₈ (by simp)
  unfold obs181 value181 at a c ⊢
  exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr ⟨a,c⟩

theorem selectedV7185Glue (o : ∀ i, IsOpen (U i)) (c : ∀ y, ∃ i, y ∈ U i)
    (h : agrees185 A U) :
    ∃ B : Plan178 δ ε, (∀ i y, y ∈ U i → ∀ b t, obs181 B b t y = obs181 (A i) b t y) ∧
      ∀ i y, y ∈ U i → (stable179 B y ↔ stable179 (A i) y) := by
  obtain ⟨F,k⟩ := isCompact_univ.elim_finite_subcover U o
    (fun y _ => Set.mem_iUnion.mpr (c y))
  have pick (y : T₈) : ∃ i : ↥F, y ∈ U i.val := by
    obtain ⟨i,a⟩ := Set.mem_iUnion.mp (k (Set.mem_univ y))
    obtain ⟨l,r⟩ := Set.mem_iUnion.mp a
    exact ⟨⟨i,l⟩,r⟩
  choose s m using pick
  obtain ⟨B,f⟩ := selectedV7185Select (fun i : ↥F => A i.val) s
  have e (i : J) (y : T₈) (a : y ∈ U i) (b : Bool) (t : I) :
      obs181 B b t y = obs181 (A i) b t y :=
    (f y b t).trans (selectedV7185All A U h _ i y (m y) a b t)
  refine ⟨B,e,?_⟩
  intro i y a
  rw [selectedV7181Stable,selectedV7181Stable]
  have w (b : Bool) (t : I) : obs181 B b t =ᶠ[𝓝 y] obs181 (A i) b t :=
    Filter.eventually_of_mem ((o i).mem_nhds a) fun z l => e i z l b t
  exact ⟨fun p b t l => (p b t l).congr (w b t),
    fun p b t l => (p b t l).congr (w b t).symm⟩

theorem selectedV7185Descent (o : ∀ i, IsOpen (U i)) (c : ∀ y, ∃ i, y ∈ U i)
    (h : agrees185 A U) (s : ∀ i y, y ∈ U i → stable179 (A i) y) :
    ∃ B : Plan178 δ ε, good178 B ∧
      ∀ i y, y ∈ U i → ∀ b t, obs181 B b t y = obs181 (A i) b t y := by
  obtain ⟨B,e,m⟩ := selectedV7185Glue A U o c h
  refine ⟨B,(selectedV7179Local B).mpr ?_,e⟩
  intro y
  obtain ⟨i,l⟩ := c y
  exact (m i y l).mpr (s i y l)

theorem selectedV7185Unique (c : ∀ y, ∃ i, y ∈ U i)
    (l : ∀ i y, y ∈ U i → ∀ b t, obs181 P b t y = obs181 (A i) b t y)
    (r : ∀ i y, y ∈ U i → ∀ b t, obs181 Q b t y = obs181 (A i) b t y) :
    ∀ y b t, obs181 P b t y = obs181 Q b t y := by
  intro y b t
  obtain ⟨i,a⟩ := c y
  exact (l i y a b t).trans (r i y a b t).symm

end Descent

def local185 (δ ε : Γ₈) : Prop :=
  ∃ (A : T₈ → Plan178 δ ε) (U : T₈ → Set T₈), (∀ i, IsOpen (U i)) ∧
    (∀ i, i ∈ U i) ∧ agrees185 A U ∧ ∀ i y, y ∈ U i → stable179 (A i) y

theorem selectedV7185Exact (δ ε : Γ₈) :
    local185 δ ε ↔ ∃ B : Plan178 δ ε, good178 B := by
  constructor
  · rintro ⟨A,U,o,c,h,s⟩
    obtain ⟨B,g,_⟩ := selectedV7185Descent A U o (fun y => ⟨y,c y⟩) h s
    exact ⟨B,g⟩
  rintro ⟨B,g⟩
  exact ⟨fun _ => B,fun _ => Set.univ,fun _ => isOpen_univ,fun _ => Set.mem_univ _,
    fun _ _ _ _ _ _ _ _ => rfl,fun _ y _ => (selectedV7179Local B).mp g y⟩

theorem selectedV7185Kernel
    (h : ∀ γ : Γ₈, SelectedV7139Closed γ → ∃ v w : Γ₈,
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      local185 (normalized173 v) (normalized173 w)) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7178Kernel
  intro γ c
  obtain ⟨v,w,l,r,a⟩ := h γ c
  obtain ⟨B,g⟩ := (selectedV7185Exact _ _).mp a
  exact ⟨v,w,B,l,r,g⟩

theorem selectedV7185Collapse (S : Set T₈) (o : IsOpen S)
    (a : ∀ y ∈ S, e₈ δ y = e₈ ε y) :
    ∃ R : Plan178 δ ε,
      (∀ y ∈ S, ∀ b t, obs181 R b t y = e₈ δ y) ∧
      (∀ y ∉ S, ∀ b t, obs181 R b t y = obs181 P b t y) ∧
      (∀ y ∈ S, stable179 R y) ∧
      (∀ y, stable179 P y →
        (y ∈ frontier S → ∀ b, ∀ t ∈ times, obs181 P b t y = e₈ δ y) → stable179 R y) := by
  let F (j : Fin P.size) (y : T₈) := if y ∈ S then P.left j y else P.right j y
  let G (j : Fin P.size) (y : T₈) := if y ∈ S then P.left j y else P.pivot j y
  let R : Plan178 δ ε := ⟨P.size,P.dim,P.cell,P.idx,P.left,F,G,by
    intro j y h
    obtain ⟨l,r⟩ := P.ends j y h
    refine ⟨l,?_⟩
    unfold F
    split
    · exact l.trans (a y ‹y ∈ S›)
    exact r,by
    intro j y h k
    by_cases m : y ∈ S
    · simp [F,G,m]
    simpa only [F,G,if_neg m] using P.rim j y h k⟩
  have inside (y : T₈) (m : y ∈ S) (b : Bool) (t : I) :
      obs181 R b t y = e₈ δ y := by
    change R₇ N₂ (P.cell (P.idx y)) (L₇ (if b then P.left (P.idx y) y else F (P.idx y) y)
      (G (P.idx y) y) t) = _
    unfold F G
    rw [if_pos m,if_pos m,ite_self,selectedV7147Fixed]
    exact (P.ends _ y rfl).1
  have outside (y : T₈) (m : y ∉ S) (b : Bool) (t : I) :
      obs181 R b t y = obs181 P b t y := by
    change R₇ N₂ (P.cell (P.idx y)) (L₇ (if b then P.left (P.idx y) y else F (P.idx y) y)
      (G (P.idx y) y) t) = _
    unfold F G
    rw [if_neg m,if_neg m]
    rfl
  have reg (y : T₈) (m : y ∈ S) : stable179 R y := by
    apply (selectedV7181Stable R y).mpr
    intro b t _
    exact (e₈ δ).continuous.continuousAt.congr
      (Filter.eventually_of_mem (o.mem_nhds m) fun z k => (inside z k b t).symm)
  refine ⟨R,inside,outside,reg,?_⟩
  intro y s h
  by_cases m : y ∈ S
  · exact reg y m
  apply (selectedV7181Stable R y).mpr
  intro b t l
  have c := (selectedV7181Stable P y).mp s b t l
  by_cases w : y ∈ closure S
  · have k := h ⟨w,by rw [o.interior_eq]; exact m⟩ b t l
    unfold ContinuousAt
    rw [outside y m b t,Filter.tendsto_def]
    intro V v
    have n := c.preimage_mem_nhds v
    rw [k] at v
    have p := (e₈ δ).continuous.continuousAt.preimage_mem_nhds v
    apply Filter.mem_of_superset (Filter.inter_mem n p)
    intro z j
    change obs181 R b t z ∈ V
    by_cases q : z ∈ S
    · rw [inside z q]
      exact j.2
    rw [outside z q]
    exact j.1
  apply c.congr
  exact Filter.eventually_of_mem (isClosed_closure.isOpen_compl.mem_nhds w)
    fun z k => (outside z (fun u => k (subset_closure u)) b t).symm

theorem selectedV7185Move (S : Set T₈) (o : IsOpen S)
    (a : ∀ y ∈ S, e₈ δ y = e₈ ε y) (m : x ∈ S) (f : fixed183 P x)
    (h : ∀ y ∈ frontier S, stable179 P y → ∀ b, ∀ t ∈ times, obs181 P b t y = e₈ δ y) :
    ∃ R : Plan178 δ ε, moves180 (expand181 P R) (fun _ => false) ∧
      (∀ y ∈ S, stable179 R y) ∧ (∀ y, stable179 P y → stable179 R y) ∧
      ∀ y ∉ S, ∀ b t, obs181 R b t y = obs181 P b t y := by
  obtain ⟨R,_,out,g,k⟩ := selectedV7185Collapse P S o a
  have p (y : T₈) (s : stable179 P y) := k y s (fun l => h y l s)
  have n : ¬ stable179 P x := selectedV7185Thin P P x f (by intro b t _; simp)
  exact ⟨R,selectedV7181Move P p n (g x m),g,p,out⟩

#print axioms selectedV7185Limit
#print axioms selectedV7185Rim
#print axioms selectedV7185Dense
#print axioms selectedV7185Cost
#print axioms selectedV7185Open
#print axioms selectedV7185Right
#print axioms selectedV7185Thin
#print axioms selectedV7185Diagonal
#print axioms selectedV7185Select
#print axioms selectedV7185All
#print axioms selectedV7185Glue
#print axioms selectedV7185Descent
#print axioms selectedV7185Unique
#print axioms selectedV7185Exact
#print axioms selectedV7185Kernel
#print axioms selectedV7185Collapse
#print axioms selectedV7185Move
end
end KUOS.Architecture.QiC60KanV7185
