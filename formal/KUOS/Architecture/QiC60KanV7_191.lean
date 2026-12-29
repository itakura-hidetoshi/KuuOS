import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_190
import KUOS.Architecture.DependentOriginationEtaV139

/-! Independent finite repairs, adaptive extension and compact selector constraints.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7191
open KUOS.Architecture.QiC60KanV7190
open KUOS.Architecture.QiC60KanV7189
open KUOS.Architecture.QiC60KanV7188
open KUOS.Architecture.QiC60KanV7187
open KUOS.Architecture.QiC60KanV7186
open KUOS.Architecture.QiC60KanV7185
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



open KUOS.Architecture.MandalaInclusionV1

def germ191 (Q : Plan178 δ ε) (x : T₈) : Prop :=
  ∀ᶠ y in 𝓝 x, ∀ b t, obs181 P b t y = obs181 Q b t y

theorem selectedV7191Germ (Q : Plan178 δ ε) (x : T₈)
    (g : germ191 P Q x) (h : stable179 Q x) : stable179 P x := by
  apply (selectedV7181Stable P x).mpr
  intro b t e
  unfold germ191 at g
  exact ((selectedV7181Stable Q x).mp h b t e).congr
    (g.mono fun y m => (m b t).symm)

theorem selectedV7191Independent (F : Finset T₈) (A : T₈ → Plan178 δ ε)
    (W : Set T₈) (o : IsOpen W) (c : ∀ x ∈ F, x ∈ W) :
    ∃ B : Plan178 δ ε, (∀ x ∈ F, germ191 B (A x) x) ∧ ∀ x ∉ W, germ191 B P x := by
  induction F using Finset.induction_on with
  | empty =>
    refine ⟨P,by simp,fun _ _ => Filter.Eventually.of_forall ?_⟩
    exact fun _ _ _ => rfl
  | @insert x F n ih =>
    obtain ⟨R,l,r⟩ := ih (fun y m => c y (Finset.mem_insert_of_mem m))
    have w : W ∩ (F : Set T₈)ᶜ ∈ 𝓝 x :=
      Filter.inter_mem (o.mem_nhds (c x (Finset.mem_insert_self _ _)))
        (F.finite_toSet.isClosed.isOpen_compl.mem_nhds n)
    obtain ⟨V,k,z,u⟩ := exists_mem_nhds_isClosed_subset w
    obtain ⟨B,e⟩ := selectedV7185Select (fun i : Bool => if i then A x else R)
      (fun y => if y ∈ V then true else false)
    have out (y : T₈) (a : y ∉ V) : germ191 B R y := by
      apply Filter.eventually_of_mem (z.isOpen_compl.mem_nhds a)
      intro b m i t
      have f : b ∉ V := m
      simpa [f] using e b i t
    refine ⟨B,?_,?_⟩
    · intro y m
      rcases Finset.mem_insert.mp m with h|h
      · subst y
        apply Filter.eventually_of_mem k
        intro b j i t
        simpa [j] using e b i t
      exact ((out y (fun a => (u a).2 h)).and (l y h)).mono
        fun _ b i t => (b.1 i t).trans (b.2 i t)
    intro y m
    exact ((out y (fun a => m (u a).1)).and (r y m)).mono
      fun _ b i t => (b.1 i t).trans (b.2 i t)

theorem selectedV7191Generate (F : Finset T₈)
    (h : ∀ x ∈ F, ∃ Q : Plan178 δ ε, stable179 Q x)
    (W : Set T₈) (o : IsOpen W) (c : ∀ x ∈ F, x ∈ W) :
    ∃ B : Plan178 δ ε, (∀ x ∈ F, stable179 B x) ∧ (∀ x ∉ W, germ191 B P x) ∧
      ∀ x ∈ F, fixed183 P x → ∃ b, ∃ t ∈ times, x ∈ closure (change185 P B b t) := by
  have p (x : T₈) : ∃ Q : Plan178 δ ε, x ∈ F → stable179 Q x := by
    by_cases a : x ∈ F
    · obtain ⟨Q,l⟩ := h x a
      exact ⟨Q,fun _ => l⟩
    exact ⟨P,fun m => (a m).elim⟩
  choose A k using p
  obtain ⟨B,l,r⟩ := selectedV7191Independent P F A W o c
  have s (x : T₈) (m : x ∈ F) := selectedV7191Germ B (A x) x (l x m) (k x m)
  exact ⟨B,s,r,fun x m f => selectedV7185Open P B x f (s x m)⟩

theorem selectedV7191Incidence (δ ε : Γ₈) :
    ∃ D : Set T₈, IsOpen D ∧ Dense D ∧
      ∀ (P : Plan178 δ ε) (F : Finset T₈), (∀ x ∈ F, x ∈ D) →
        ∃ B : Plan178 δ ε, (∀ x ∈ F, stable179 B x) ∧
          (∀ x ∉ D, germ191 B P x) ∧
          ∀ x ∈ F, fixed183 P x → ∃ b, ∃ t ∈ times, x ∈ closure (change185 P B b t) := by
  obtain ⟨n,C,c,d⟩ := selectedV7188Charts δ ε
  refine ⟨⋃ i, interior (C i).S,isOpen_iUnion (fun _ => isOpen_interior),d,?_⟩
  intro P F m
  refine selectedV7191Generate P F ?_ _ (isOpen_iUnion fun _ => isOpen_interior) m
  intro x a
  obtain ⟨i,k⟩ := Set.mem_iUnion.mp (m x a)
  obtain ⟨Q,_,b,_⟩ := selectedV7188Priority C c i
  exact ⟨Q,interior_subset (s := {y | stable179 Q y}) (b k)⟩

theorem selectedV7191Expand {k : ℕ} (A : (Fin k → Bool) → Plan178 δ ε)
    (e : ∀ x, ∃ w, stable179 (A w) x) (h : ¬ ∃ w, good178 (A w))
    (L : Finset T₈) :
    ∃ (F : Finset T₈) (B : Plan178 δ ε), core180 A F ∧ F.card ≤ 2 ^ k ∧
      (∀ x ∈ F ∪ L, stable179 B x) ∧ ∀ w, ∃ x ∈ F, ¬ stable179 (A w) x ∧ B ≠ A w := by
  obtain ⟨F,b⟩ := selectedV7180Core A h
  have m (x : T₈) (_ : x ∈ F ∪ L) : ∃ Q : Plan178 δ ε, stable179 Q x := by
    obtain ⟨w,a⟩ := e x
    exact ⟨A w,a⟩
  obtain ⟨B,g,_⟩ := selectedV7191Generate (A (fun _ => false)) (F ∪ L) m
    Set.univ isOpen_univ (fun _ _ => Set.mem_univ _)
  refine ⟨F,B,b,selectedV7180Bound A b,g,?_⟩
  intro w
  have t : ¬ ∀ x ∈ F, stable179 (A w) x := fun a => b.1 ⟨w,a⟩
  push Not at t
  obtain ⟨x,f,n⟩ := t
  exact ⟨x,f,n,fun a => n (a ▸ g x (Finset.mem_union_left _ f))⟩

local notation "zΓ" => (Path.refl z₀ : Γ₈)

theorem selectedV7191Escape :
    ∃ A : ℕ → Plan178 zΓ zΓ, (∀ F : Finset T₈, ∃ i, ∀ x ∈ F, stable179 (A i) x) ∧
      (∀ i, ¬ good178 (A i)) ∧ (∃ Q : Plan178 zΓ zΓ, good178 Q) := by
  obtain ⟨f,j,b⟩ := selectedV7180Interior
  choose A h using fun i => selectedV7180Spike (f i) (b i)
  refine ⟨A,?_,fun i g => (h i (f i)).mp ((selectedV7179Local _).mp g _) rfl,
    selectedV7179Diagonal _⟩
  intro F
  by_contra n
  push Not at n
  have sub : Set.range f ⊆ (F : Set T₈) := by
    rintro _ ⟨i,rfl⟩
    obtain ⟨y,m,l⟩ := n i
    have q : y = f i := Classical.byContradiction fun a => l ((h i y).mpr a)
    exact q ▸ m
  exact (Set.infinite_range_of_injective j) (F.finite_toSet.subset sub)

theorem selectedV7191Compact {X : Type} (R : X → X → Fin n → Fin n → Prop)
    (h : ∀ F : Finset X, ∃ p : X → Fin n, ∀ x ∈ F, ∀ y ∈ F, R x y (p x) (p y)) :
    ∃ p : X → Fin n, ∀ x y, R x y (p x) (p y) := by
  let C (z : X × X) : Set (X → Fin n) := {p | R z.1 z.2 (p z.1) (p z.2)}
  have cl (z : X × X) : IsClosed (C z) := by
    let E : Set (Fin n × Fin n) := {u | R z.1 z.2 u.1 u.2}
    have a : IsClosed E := (Set.toFinite E).isClosed
    have l : Continuous (fun p : X → Fin n => p z.1) := continuous_apply _
    have r : Continuous (fun p : X → Fin n => p z.2) := continuous_apply _
    have t : Continuous (fun p : X → Fin n => (p z.1,p z.2)) := l.prodMk r
    exact a.preimage t
  have f (L : Finset (X × X)) : (Set.univ ∩ ⋂ z ∈ L, C z).Nonempty := by
    obtain ⟨p,k⟩ := h (L.image Prod.fst ∪ L.image Prod.snd)
    refine ⟨p,Set.mem_univ _,Set.mem_iInter.mpr fun z => Set.mem_iInter.mpr fun m => ?_⟩
    exact k z.1 (Finset.mem_union_left _ (Finset.mem_image.mpr ⟨z,m,rfl⟩))
      z.2 (Finset.mem_union_right _ (Finset.mem_image.mpr ⟨z,m,rfl⟩))
  obtain ⟨p,_,a⟩ := isCompact_univ.inter_iInter_nonempty C cl f
  exact ⟨p,fun x y => Set.mem_iInter.mp a (x,y)⟩

variable (A : Fin n → Plan178 δ ε) (W : T₈ → Set T₈)

def pair191 (x y : T₈) (i j : Fin n) : Prop :=
  y ∈ W x → stable179 (A j) x ∧ ∀ b, ∀ t ∈ times, obs181 (A j) b t x = obs181 (A i) b t x

def finite191 : Prop :=
  ∀ F : Finset T₈, ∃ p : T₈ → Fin n, ∀ x ∈ F, ∀ y ∈ F, pair191 A W x y (p x) (p y)

theorem selectedV7191Active (p : T₈ → Fin n) (x : T₈) (w : W x ∈ 𝓝 x)
    (h : ∀ y, pair191 A W x y (p x) (p y)) :
    regular190 A p Set.univ x ∧ aligned190 A p Set.univ x := by
  have m (i : Fin n) (a : active190 p Set.univ x i) :
      stable179 (A i) x ∧ ∀ b, ∀ t ∈ times, obs181 (A i) b t x = obs181 (A (p x)) b t x := by
    obtain ⟨y,k,_,e⟩ := mem_closure_iff_nhds.mp a _ w
    exact e ▸ h y k
  refine ⟨fun i a => (m i a).1,?_⟩
  intro i j a c b
  exact (selectedV7190Carrier _ _ _ _).mpr fun t l =>
    ((m i a).2 b t l).trans ((m j c).2 b t l).symm

theorem selectedV7191Exact (p : T₈ → Fin n) :
    (∀ x, regular190 A p Set.univ x ∧ aligned190 A p Set.univ x) ↔
      ∃ V : T₈ → Set T₈, (∀ x, V x ∈ 𝓝 x) ∧ ∀ x y, pair191 A V x y (p x) (p y) := by
  constructor
  · intro h
    let V (x : T₈) := {y | active190 p Set.univ x (p y)}
    have w (x : T₈) : V x ∈ 𝓝 x := by
      have a (i : Fin n) : ∀ᶠ y in 𝓝 x, p y = i → active190 p Set.univ x i := by
        by_cases e : active190 p Set.univ x i
        · exact Filter.Eventually.of_forall fun _ _ => e
        exact Filter.eventually_of_mem (isClosed_closure.isOpen_compl.mem_nhds
          (show x ∉ closure {y | y ∈ (Set.univ : Set T₈) ∧ p y = i} from e))
          fun y m l => (m (subset_closure ⟨Set.mem_univ _,l⟩)).elim
      exact Filter.mem_of_superset (Filter.eventually_all.mpr a)
        (fun y m => m (p y) rfl)
    refine ⟨V,w,?_⟩
    intro x y a
    have b : active190 p Set.univ x (p x) := subset_closure ⟨Set.mem_univ _,rfl⟩
    exact ⟨(h x).1 _ a,fun i => (selectedV7190Carrier _ _ _ _).mp ((h x).2 _ _ a b i)⟩
  rintro ⟨V,w,h⟩ x
  exact selectedV7191Active A V p x (w x) (h x)

theorem selectedV7191Select (w : ∀ x, W x ∈ 𝓝 x) (h : finite191 A W) :
    ∃ p : T₈ → Fin n, ∀ x, regular190 A p Set.univ x ∧ aligned190 A p Set.univ x := by
  obtain ⟨p,e⟩ := selectedV7191Compact (pair191 A W) h
  exact ⟨p,fun x => selectedV7191Active A W p x (w x) (e x)⟩

theorem selectedV7191Descent (w : ∀ x, W x ∈ 𝓝 x) (h : finite191 A W) :
    ∃ B : Plan178 δ ε, good178 B ∧ ∀ x : T₈,
      (∀ u v : fibre182 B Set.univ x, ∃ g ∈ group182 B Set.univ x, g u = v) ∧
      ∀ p : Panels (fun _ => fibre182 B Set.univ x),
        ∃! a : Link → Bool → I → X₀, panelsOf (A := fun _ => Bool → I → X₀) a =
          (fun f c k => read182 B Set.univ x (p f c k)) := by
  obtain ⟨p,k⟩ := selectedV7191Select A W w h
  obtain ⟨B,e⟩ := selectedV7185Select A p
  refine ⟨B,(selectedV7179Local B).mpr (fun x =>
    (selectedV7190Stable B A p x e (k x).1).mpr (k x).2),?_⟩
  intro x
  exact ⟨(selectedV7182Transitive B _ x).mp
    ((selectedV7190Orbit B A p _ x e (k x).1).mpr (k x).2),
    selectedV7190Panels B A p _ x e (k x).1 (k x).2⟩

def uniform191 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (k : ℕ) (B : Fin k → Plan178 (normalized173 v) (normalized173 w))
      (V : T₈ → Set T₈), track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
        (∀ x, V x ∈ 𝓝 x) ∧ finite191 B V

theorem selectedV7191Renew (h : uniform191) : renew190 := by
  intro γ c
  obtain ⟨v,w,k,B,V,l,r,a,f⟩ := h γ c
  obtain ⟨p,g⟩ := selectedV7191Select B V a f
  obtain ⟨Q,u,d,_⟩ := selectedV7190Global (δ := normalized173 v) (ε := normalized173 w) ⟨k,B,p,g⟩
  have z : bad188 Q = ∅ := Set.Subset.antisymm
    (fun x m => (selectedV7185Thin Q Q x m (by intro b t _; simp)
      ((selectedV7179Local Q).mp u x)).elim) (Set.empty_subset _)
  refine ⟨v,w,Q,l,r,d,?_⟩
  intro x m
  rw [z,closure_empty] at m
  exact False.elim m

theorem selectedV7191Kernel (h : uniform191) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) :=
  selectedV7190Kernel (selectedV7191Renew h)

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7191Milnor (y : G₀) (z : defect183 y ≠ 0) :
    ∃ γ v w : Γ₈, C₉ γ = defect183 y ∧ SelectedV7139Closed γ ∧
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      ∀ (k : ℕ) (B : Fin k → Plan178 (normalized173 v) (normalized173 w))
        (V : T₈ → Set T₈), (∀ x, V x ∈ 𝓝 x) →
        ∃ F : Finset T₈, ∀ p : T₈ → Fin k, ∃ x ∈ F, ∃ u ∈ F, u ∈ V x ∧
          ¬ (stable179 (B (p u)) x ∧ ∀ b, ∀ t ∈ times, obs181 (B (p u)) b t x =
            obs181 (B (p x)) b t x) := by
  rcases selectedV7189Milnor y with h|⟨γ,v,w,e,c,l,r,h⟩
  · exact (z ((selectedV7183Milnor y).mp h)).elim
  refine ⟨γ,v,w,e,c,l,r,?_⟩
  intro k B V a
  have t : ¬ finite191 B V := by
    intro f
    obtain ⟨p,g⟩ := selectedV7191Select B V a f
    obtain ⟨Q,_,d,m⟩ := selectedV7190Global (δ := normalized173 v) (ε := normalized173 w) ⟨k,B,p,g⟩
    exact h Q d m
  unfold finite191 pair191 at t
  push Not at t ⊢
  exact t

def missed191 (F : Finset T₈) (Q : Plan178 δ ε) := F.filter (fun x => ¬ stable179 Q x)

theorem selectedV7191Step (F : Finset T₈) (h : ∀ x ∈ F, ∃ Q : Plan178 δ ε, stable179 Q x)
    (n : (missed191 F P).Nonempty) :
    ∃ B : Plan178 δ ε, missed191 F B ⊂ missed191 F P ∧
      ∃ x ∈ missed191 F P, stable179 B x := by
  obtain ⟨x,m⟩ := n
  let L := insert x (F.filter (stable179 P))
  have a (y : T₈) (l : y ∈ L) : ∃ Q : Plan178 δ ε, stable179 Q y := by
    rcases Finset.mem_insert.mp l with rfl|k
    · exact h _ (Finset.mem_filter.mp m).1
    exact ⟨P,(Finset.mem_filter.mp k).2⟩
  obtain ⟨B,b,_⟩ := selectedV7191Generate P L a Set.univ isOpen_univ (fun _ _ => Set.mem_univ _)
  have z := b x (Finset.mem_insert_self _ _)
  refine ⟨B,⟨?_,fun e => (Finset.mem_filter.mp (e m)).2 z⟩,x,m,z⟩
  intro y l
  obtain ⟨u,v⟩ := Finset.mem_filter.mp l
  exact Finset.mem_filter.mpr ⟨u,fun s => v (b y
    (Finset.mem_insert_of_mem (Finset.mem_filter.mpr ⟨u,s⟩)))⟩

theorem selectedV7191Stop (F : Finset T₈) (h : ∀ x ∈ F, ∃ Q : Plan178 δ ε, stable179 Q x) :
    ∃ T : Plan178 δ ε → Plan178 δ ε,
      (∀ Q, (missed191 F Q).Nonempty → missed191 F (T Q) ⊂ missed191 F Q) ∧
      NoTrap T {Q | missed191 F Q = ∅} ∧
      ∀ Q, ∃ k ≤ (missed191 F Q).card, missed191 F (T^[k] Q) = ∅ := by
  have a (Q : Plan178 δ ε) :
      ∃ B : Plan178 δ ε, (missed191 F Q).Nonempty → missed191 F B ⊂ missed191 F Q := by
    by_cases n : (missed191 F Q).Nonempty
    · obtain ⟨B,k,_⟩ := selectedV7191Step Q F h n
      exact ⟨B,fun _ => k⟩
    exact ⟨Q,fun m => (n m).elim⟩
  choose T d using a
  let C : Set (Plan178 δ ε) := fun Q => missed191 F Q = ∅
  let r (Q : Plan178 δ ε) := (missed191 F Q).card
  have g (Q : Plan178 δ ε) (m : Q ∉ C) : r (T Q) < r Q :=
    Finset.card_lt_card (d Q (Finset.nonempty_iff_ne_empty.mpr m))
  exact ⟨T,d,(noTrapIff T C).mpr ((rankIff T C).mp ⟨r,g⟩),
    fun Q => boundedHit T C r g (r Q) Q le_rfl⟩

theorem selectedV7191Higher (K : SSet.{0}) {Z : SSet.{0}} (i : Z ⟶ Δ[n]) (g : Z ⟶ K) :
    (∃! f : Δ[n] ⟶ K, i ≫ f = g) ↔
      ∃ baseList : Finset (Δ[n] ⟶ S₆ K), ∀ L : Finset (Δ[n] ⟶ S₆ K), baseList ⊆ L →
        ∃ S : Finset (S₂ n), (∀ F ∈ L, test176 K F S ↔ ∀ T, test176 K F T) ∧
          ∃! F : Δ[n] ⟶ S₆ K, F ∈ L ∧ i ≫ F = g ≫ U₆ K ∧ test176 K F S := by
  rw [selectedV7176Restriction i g]
  constructor
  · rintro ⟨F,⟨e,h⟩,u⟩
    refine ⟨{F},?_⟩
    intro L a
    obtain ⟨S,k⟩ := selectedV7190Window K L
    refine ⟨S,k,F,⟨a (Finset.mem_singleton_self _),e,h S⟩,?_⟩
    rintro G ⟨m,l,r⟩
    exact u G ⟨l,(k G m).mp r⟩
  rintro ⟨L,h⟩
  obtain ⟨S,k,F,⟨m,e,p⟩,_⟩ := h L (Finset.Subset.refl _)
  have q := (k F m).mp p
  refine ⟨F,⟨e,q⟩,?_⟩
  rintro G ⟨l,r⟩
  obtain ⟨T,_,H,_,u⟩ := h (insert G L) (Finset.subset_insert _ _)
  exact (u G ⟨Finset.mem_insert_self _ _,l,r T⟩).trans
    (u F ⟨Finset.mem_insert_of_mem m,e,q T⟩).symm


theorem selectedV7191Two {k : ℕ} (C : (Fin k → Bool) → Plan178 δ ε)
    (F : Finset T₈) (h : core180 C F) (x y : T₈) (a : x ∈ F) (b : y ∈ F) (e : x ≠ y) :
    ∃ u v : Fin k → Bool, ∃ B : Plan178 δ ε, germ191 B (C v) x ∧
      (∀ z ∈ F, z ≠ x → germ191 B (C u) z) ∧ (∀ z ∈ F, stable179 B z) ∧
      ∀ w, B ≠ C w := by
  obtain ⟨u,l⟩ := h.2 _ (Finset.erase_ssubset a)
  obtain ⟨v,r⟩ := h.2 _ (Finset.erase_ssubset b)
  let S := ((F.erase x : Finset T₈) : Set T₈)ᶜ
  have o : IsOpen S := (F.erase x).finite_toSet.isClosed.isOpen_compl
  have m (z : T₈) (p : z ∈ ({x} : Finset T₈)) : z ∈ S := by
    rw [Finset.mem_singleton.mp p]
    exact Finset.notMem_erase _ _
  obtain ⟨B,i,j⟩ := selectedV7191Independent (C u) {x} (fun _ => C v) S o m
  have f := i x (Finset.mem_singleton_self _)
  have g (z : T₈) (p : z ∈ F) (q : z ≠ x) : germ191 B (C u) z :=
    j z (fun t => t (Finset.mem_erase.mpr ⟨q,p⟩))
  have s (z : T₈) (p : z ∈ F) : stable179 B z := by
    by_cases q : z = x
    · subst z
      exact selectedV7191Germ B _ _ f (r x (Finset.mem_erase.mpr ⟨e,a⟩))
    exact selectedV7191Germ B _ _ (g z p q) (l z (Finset.mem_erase.mpr ⟨q,p⟩))
  exact ⟨u,v,B,f,g,s,fun w n => h.1 ⟨w,by rw [← n]; exact s⟩⟩

theorem selectedV7191Extend {k : ℕ} (C : (Fin k → Bool) → Plan178 δ ε)
    (F : Finset T₈) (h : core180 C F) (B : Plan178 δ ε) (g : ∀ x ∈ F, stable179 B x) :
    ∃ D : (Fin (k+1) → Bool) → Plan178 δ ε,
      (∀ w : Fin k → Bool, D (Fin.cons false w) = C w) ∧ (∀ w : Fin k → Bool, D (Fin.cons true w) = B) ∧
      (∀ w, B ≠ C w) ∧ ∀ L, core180 D L → ∃ x ∈ L, x ∉ F := by
  let D (w : Fin (k+1) → Bool) := if w 0 then B else C (fun i => w i.succ)
  have a (w : Fin k → Bool) : D (Fin.cons true w) = B := by simp [D]
  refine ⟨D,fun w => by simp [D],a,fun w n => h.1 ⟨w,by rw [← n]; exact g⟩,?_⟩
  intro L l
  by_contra t
  apply l.1
  refine ⟨Fin.cons true (fun _ : Fin k => false),?_⟩
  rw [a]
  intro x m
  exact g x (Classical.byContradiction fun n => t ⟨x,m,n⟩)

theorem selectedV7191Boundary (δ ε : Γ₈) :
    ∃ D : Set T₈, IsOpen D ∧ Dense D ∧
      ∀ (k : ℕ) (C : (Fin k → Bool) → Plan178 δ ε) (F : Finset T₈), core180 C F →
        (∃ B : Plan178 δ ε, (∀ x ∈ F, stable179 B x) ∧ ∀ w, B ≠ C w) ∨
        ∃ x ∉ D, F = {x} ∧ ∀ Q : Plan178 δ ε, ¬ stable179 Q x := by
  obtain ⟨D,o,d,p⟩ := selectedV7191Incidence δ ε
  refine ⟨D,o,d,?_⟩
  intro k C F h
  let R := C (fun _ => false)
  by_cases e : ∀ x ∈ F, ∃ Q : Plan178 δ ε, stable179 Q x
  · obtain ⟨B,b,_⟩ := selectedV7191Generate R F e Set.univ isOpen_univ (fun _ _ => Set.mem_univ _)
    exact Or.inl ⟨B,b,fun w n => h.1 ⟨w,by rw [← n]; exact b⟩⟩
  push Not at e
  obtain ⟨x,a,b⟩ := e
  have z : x ∉ D := by
    intro l
    obtain ⟨B,u,_⟩ := p R {x} (by simpa using l)
    exact b B (u x (Finset.mem_singleton_self _))
  refine Or.inr ⟨x,z,?_,b⟩
  have j : ({x} : Finset T₈) ⊆ F := Finset.singleton_subset_iff.mpr a
  by_contra t
  have u : ¬ F ⊆ ({x} : Finset T₈) := fun r => t (le_antisymm r j)
  obtain ⟨w,f⟩ := h.2 _ ⟨j,u⟩
  exact b (C w) (f x (Finset.mem_singleton_self _))

#print axioms selectedV7191Germ
#print axioms selectedV7191Independent
#print axioms selectedV7191Generate
#print axioms selectedV7191Incidence
#print axioms selectedV7191Expand
#print axioms selectedV7191Escape
#print axioms selectedV7191Compact
#print axioms selectedV7191Active
#print axioms selectedV7191Exact
#print axioms selectedV7191Select
#print axioms selectedV7191Descent
#print axioms selectedV7191Renew
#print axioms selectedV7191Kernel
#print axioms selectedV7191Milnor
#print axioms selectedV7191Step
#print axioms selectedV7191Stop
#print axioms selectedV7191Higher
#print axioms selectedV7191Two
#print axioms selectedV7191Extend
#print axioms selectedV7191Boundary
end
end KUOS.Architecture.QiC60KanV7191
