import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_202
import KUOS.Architecture.DependentOriginationEtaV139

/-! Cofinal collisions at protected centers and labelled tetrahedral comparisons.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7203
open KUOS.Architecture.QiC60KanV7202
open KUOS.Architecture.QiC60KanV7201
open KUOS.Architecture.QiC60KanV7200
open KUOS.Architecture.QiC60KanV7199
open KUOS.Architecture.QiC60KanV7198
open KUOS.Architecture.QiC60KanV7197
open KUOS.Architecture.QiC60KanV7196
open KUOS.Architecture.QiC60KanV7195
open KUOS.Architecture.QiC60KanV7194
open KUOS.Architecture.QiC60KanV7193
open KUOS.Architecture.QiC60KanV7192
open KUOS.Architecture.QiC60KanV7191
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

open Filter

open TopologicalSpace





abbrev Pair203 := Cell200 × Cell200

def clash203 (c : Pair203) (x : T₈) : Prop :=
  ∃ (i j : Fin P.size) (u : Triple i) (v : Triple j),
    (⟨P.dim i,P.cell i⟩,⟨P.dim j,P.cell j⟩) = c ∧
    (x,u) ∈ closure (raw181 P Set.univ i) ∧ (x,v) ∈ closure (raw181 P Set.univ j) ∧
    ∃ b, ∃ t ∈ times, ∃ r : ℝ, 0 < r ∧
      ∀ a : (T₈ × Triple i) × (T₈ × Triple j),
        out195 P i b t a.1.2 = out195 P j b t a.2.2 →
        r ≤ dist a ((x,u),(x,v))

theorem selectedV7203Pair (S : Finset Cell200) (u : uses201 P S) (x : T₈) :
    gap199 P Set.univ x ↔ ∃ c ∈ S ×ˢ S, clash203 P c x := by
  constructor
  · rintro ⟨i,j,a,b,l,r,k⟩
    exact ⟨_,Finset.mem_product.mpr ⟨u i,u j⟩,i,j,a,b,rfl,l,r,k⟩
  rintro ⟨_,_,i,j,a,b,_,l,r,k⟩
  exact ⟨i,j,a,b,l,r,k⟩

variable {v w : Γ₈}
local notation "Plans" => (Finset T₈ → Plan178 (normalized173 v) (normalized173 w))

def recurs203 (B : Plans) (x : T₈) (c : Pair203) : Prop :=
  ∀ D : Finset T₈, ∀ U ∈ 𝓝 x, ∃ G : Finset T₈, D ⊆ G ∧ ∃ y ∈ U, clash203 (B G) c y

theorem selectedV7203Avoid (B : Plans) (x : T₈) (C : Finset Pair203)
    (h : ∀ c ∈ C, ¬ recurs203 B x c) :
    ∃ D : Finset T₈, ∃ U ∈ 𝓝 x, ∀ G : Finset T₈, D ⊆ G →
      ∀ y ∈ U, ∀ c ∈ C, ¬ clash203 (B G) c y := by
  induction C using Finset.induction_on with
  | empty => exact ⟨∅,Set.univ,univ_mem,by simp⟩
  | @insert c C _ ih =>
    obtain ⟨D,U,o,k⟩ := ih (fun i a => h i (Finset.mem_insert_of_mem a))
    have n := h c (Finset.mem_insert_self _ _)
    unfold recurs203 at n
    push Not at n
    obtain ⟨E,V,p,t⟩ := n
    refine ⟨D ∪ E,U ∩ V,inter_mem o p,?_⟩
    intro G m y a i b
    rcases Finset.mem_insert.mp b with rfl|l
    · exact t G (Finset.Subset.trans Finset.subset_union_right m) y a.2
    exact k G (Finset.Subset.trans Finset.subset_union_left m) y a.1 i l

theorem selectedV7203Compact (B : Plans) (S : Finset Cell200)
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    (n : ∀ x, ∀ c ∈ S ×ˢ S, ¬ recurs203 B x c) :
    ∃ D : Finset T₈, ∀ G : Finset T₈, D ⊆ G → good178 (B G) := by
  choose D U o k using fun x => selectedV7203Avoid B x (S ×ˢ S) (n x)
  have cov : (Set.univ : Set T₈) ⊆ ⋃ x, interior (U x) :=
    fun x _ => Set.mem_iUnion.mpr ⟨x,mem_interior_iff_mem_nhds.mpr (o x)⟩
  obtain ⟨F,f⟩ := isCompact_univ.elim_finite_subcover (fun x => interior (U x))
    (fun _ => isOpen_interior) cov
  refine ⟨F.biUnion D,fun G a => (selectedV7179Local _).mpr ?_⟩
  intro y
  obtain ⟨x,m,l⟩ := Set.mem_iUnion₂.mp (f (Set.mem_univ y))
  apply (selectedV7200Vanish _ (h G).2.1 _ dense_univ (Set.subset_univ _) y).mp
  intro b
  obtain ⟨c,r,t⟩ := (selectedV7203Pair _ S (h G).1 y).mp b
  exact k x G (fun _ j => a (Finset.mem_biUnion.mpr ⟨x,m,j⟩)) y
    (interior_subset l) c r t

theorem selectedV7203Center (B : Plans) (S : Finset Cell200)
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    (e : C₉ (normalized173 v) ≠ C₉ (normalized173 w)) :
    ∃ x, ∃ c ∈ S ×ˢ S, recurs203 B x c := by
  by_contra! n
  obtain ⟨D,t⟩ := selectedV7203Compact B S h n
  exact selectedV7178Conflict (B D) e (t D (Finset.Subset.refl _))

theorem selectedV7203Protected (B : Plans) (S : Finset Cell200)
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    (x : T₈) (c : Pair203) (n : recurs203 B x c)
    (D : Finset T₈) (U : Set T₈) (o : U ∈ 𝓝 x) :
    ∃ G : Finset T₈, insert x D ⊆ G ∧ stable179 (B G) x ∧
      ∃ y ∈ U, y ∉ G ∧ y ≠ x ∧ y ∉ zone197 v w ∧ clash203 (B G) c y ∧ fork198 (B G) y := by
  obtain ⟨G,m,y,l,t⟩ := n (insert x D) U o
  have j : x ∈ G := m (Finset.mem_insert_self _ _)
  have b : gap199 (B G) Set.univ y := by
    obtain ⟨i,k,a,d,_,p,q,r⟩ := t
    exact ⟨i,k,a,d,p,q,r⟩
  have z (a : y ∈ zone197 v w ∨ y ∈ G) : False :=
    (selectedV7200Vanish _ (h G).2.1 _ dense_univ (Set.subset_univ _) y).mpr
      ((h G).2.2 y a) b
  have u : y ∉ b₉ := fun r => z (Or.inl (Or.inl
    ⟨selectedV7146Rim _ y r,selectedV7146Rim _ y r⟩))
  exact ⟨G,m,(h G).2.2 _ (Or.inr j),y,l,fun a => z (.inr a),
    fun a => z (.inr (a.symm ▸ j)),fun a => z (.inl a),t,
    (selectedV7199Fork _ (h G).2.1 y u).mpr b⟩


theorem selectedV7203Sequence (B : Plans) (S : Finset Cell200)
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    (x : T₈) (c : Pair203) (n : recurs203 B x c) :
    ∃ (F : ℕ → Finset T₈) (p : ℕ → T₈), Tendsto p atTop (𝓝 x) ∧
      (∀ i, x ∈ F i ∧ stable179 (B (F i)) x ∧ p i ≠ x ∧
        clash203 (B (F i)) c (p i) ∧ fork198 (B (F i)) (p i)) ∧
      ∀ i j, i < j → p i ∈ F j ∧ p i ≠ p j := by
  let r := fun i : ℕ => 1 / ((i : ℝ) + 1)
  have o (i) : Metric.ball x (r i) ∈ 𝓝 x :=
    Metric.ball_mem_nhds x (by unfold r; positivity)
  have a (i : ℕ) (D : Finset T₈) : ∃ G : Finset T₈, ∃ y : T₈,
      insert x D ⊆ G ∧ stable179 (B G) x ∧ y ∈ Metric.ball x (r i) ∧
      y ∉ G ∧ y ≠ x ∧ clash203 (B G) c y ∧ fork198 (B G) y := by
    obtain ⟨G,m,k,y,l,b,d,_,u,t⟩ := selectedV7203Protected B S h x c n D _ (o i)
    exact ⟨G,y,m,k,l,b,d,u,t⟩
  choose G y e using a
  let D := Nat.rec (motive := fun _ => Finset T₈) ∅
    (fun i A => insert (y i A) (G i A))
  let F := fun i => G i (D i)
  let p := fun i => y i (D i)
  have m (i : ℕ) : D i ⊆ F i := fun _ t => (e i (D i)).1 (Finset.mem_insert_of_mem t)
  have k : Monotone D := monotone_nat_of_le_succ fun i _ t =>
    Finset.mem_insert_of_mem (m i t)
  refine ⟨F,p,?_,?_,?_⟩
  · apply Metric.tendsto_nhds.mpr
    intro ε hε
    have t : Tendsto r atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
    filter_upwards [t.eventually (gt_mem_nhds hε)] with i l
    exact lt_trans (Metric.mem_ball.mp (e i (D i)).2.2.1) l
  · intro i
    obtain ⟨b,d,_,_,u,j⟩ := e i (D i)
    exact ⟨b (Finset.mem_insert_self _ _),d,u,j⟩
  intro i j l
  have b : p i ∈ D (i+1) := Finset.mem_insert_self _ _
  have t := m j (k (show i+1 ≤ j from l) b)
  have u : p j ∉ F j := (e j (D j)).2.2.2.1
  exact ⟨t,fun q => u (q ▸ t)⟩

def clear203 (γ : Γ₈) : Prop :=
  ∃ (v w : Γ₈) (S : Finset Cell200)
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w)),
    track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
    (∀ G, uses201 (B G) S ∧ ready197 v w G (B G)) ∧
    ∀ x, ∀ c ∈ S ×ˢ S, ¬ recurs203 B x c

theorem selectedV7203Clear (γ : Γ₈) : clear203 γ ↔ C₉ γ = 0 := by
  constructor
  · rintro ⟨v,w,S,B,l,r,h,n⟩
    obtain ⟨D,t⟩ := selectedV7203Compact B S h n
    rw [← selectedV7202Difference l r,sub_eq_zero]
    by_contra e
    exact selectedV7178Conflict (B D) e (t D (Finset.Subset.refl _))
  intro e
  obtain ⟨v,l,r⟩ := (selectedV7198Cancel γ).mpr e
  obtain ⟨B,h,g⟩ := selectedV7198Diagonal v ∅
  let S := Finset.univ.image (fun i : Fin B.size => (⟨B.dim i,B.cell i⟩ : Cell200))
  have a : uses201 B S := fun i => Finset.mem_image_of_mem _ (Finset.mem_univ i)
  have b (x) : stable179 B x :=
    not_not.mp (fun n => g x ((selectedV7197Fixed B h.1 x).mpr n))
  refine ⟨v,v,S,fun _ => B,l,r,fun _ => ⟨a,h.1,fun x _ => b x⟩,?_⟩
  intro x c m n
  obtain ⟨G,_,y,_,u⟩ := n ∅ Set.univ univ_mem
  exact (selectedV7200Vanish B h.1 _ dense_univ (Set.subset_univ _) y).mpr (b y)
    ((selectedV7203Pair B S a y).mpr ⟨c,m,u⟩)

theorem selectedV7203Stop (γ : Γ₈) : clear203 γ ↔ stops202 γ := by
  rw [selectedV7202Stop,selectedV7201Menu,selectedV7200Menu,selectedV7203Clear]

theorem selectedV7203Powers {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u) :
    (spherical173 (sq172 u) ↔ clear203 (sq172 γ)) ∧
    (spherical173 (cube172 u) ↔ clear203 (cube172 γ)) := by
  rw [selectedV7203Stop,selectedV7203Stop]
  exact selectedV7202Test k h

def both203 := ∀ γ : Γ₈, SelectedV7139Closed γ →
  clear203 (sq172 γ) ∧ clear203 (cube172 γ)

theorem selectedV7203Both : both203 ↔ both202 := by
  simp only [both203,both202,selectedV7203Stop]

theorem selectedV7203Kernel : both203 ↔ ∀ y, d₈ y = 0 → y = 0 :=
  selectedV7203Both.trans selectedV7202Kernel

theorem selectedV7203Integer (h : both203) : Nonempty (ℤ ≃+ G₀) :=
  selectedV7202Integer (selectedV7203Both.mp h)

def next203 (B : Plans) (H G : Finset T₈) : Prop :=
  ∃ x, x ∉ pattern201 (B G) ∧ H = insert x G

theorem selectedV7203Acc (B : Plans) (D : Finset T₈) (a : Acc (next203 B) D) :
    ∃ G : Finset T₈, D ⊆ G ∧ good178 (B G) := by
  induction a with
  | intro D _ ih =>
    by_cases g : good178 (B D)
    · exact ⟨D,Finset.Subset.refl _,g⟩
    rw [selectedV7179Local] at g
    obtain ⟨x,k⟩ := not_forall.mp g
    obtain ⟨G,m,t⟩ := ih (insert x D) ⟨x,k,rfl⟩
    exact ⟨G,Finset.Subset.trans (Finset.subset_insert _ _) m,t⟩


theorem selectedV7203ClosedWitness {γ : Γ₈} (k : SelectedV7139Closed γ) (e : C₉ γ ≠ 0) :
    ∃ (v w : Γ₈) (S : Finset Cell200)
      (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w)),
      SelectedV7139Closed (normalized173 v) ∧ SelectedV7139Closed (normalized173 w) ∧
      (∀ G, uses201 (B G) S ∧ ready197 v w G (B G)) ∧
      ∃ x, ∃ c ∈ S ×ˢ S, recurs203 B x c := by
  obtain ⟨v,w,S,B,l,r,h⟩ := selectedV7201Supported γ
  obtain ⟨a,b⟩ := selectedV7202Lifts k l r
  refine ⟨v,w,S,B,a,b,h,selectedV7203Center B S h ?_⟩
  intro f
  exact e ((selectedV7202Difference l r).symm.trans (sub_eq_zero.mpr f))

theorem selectedV7203Counter :
    ∃ (S : Finset Cell200) (B : Finset T₈ →
      Plan178 (normalized173 (w₀ 0)) (normalized173 (w₀ 1))),
      (∀ G, uses201 (B G) S ∧ ready197 (w₀ 0) (w₀ 1) G (B G)) ∧
      ∃ x, ∃ c ∈ S ×ˢ S, recurs203 B x c := by
  obtain ⟨S,B,h⟩ := selectedV7201Family (w₀ 0) (w₀ 1)
  refine ⟨S,B,h,selectedV7203Center B S h ?_⟩
  intro a
  unfold normalized173 at a
  rw [selectedV7159Add,selectedV7159Add] at a
  have t := add_right_cancel a
  rw [selectedV7171Sphere,selectedV7171Sphere] at t
  have q := congrArg d₈ t
  rw [selectedV7138Retract,selectedV7138Retract] at q
  exact zero_ne_one q

local notation "bd₂" => selectedV7120D
local notation "act₂" => selectedV7120Act

theorem selectedV7203Tetra (g h : ℤ) (a b : ℤ × ℤ) :
    ∃ q : D₂ 3, q.val.1 0 1 = g ∧ q.val.1 1 2 = h ∧ q.val.1 1 3 = h ∧
      q.val.1 2 3 = 0 ∧ q.val.2 0 1 2 = a ∧ q.val.2 0 1 3 = b ∧
      q.val.2 1 2 3 = 0 ∧ q.val.2 0 2 3 = b-a := by
  let E := fun i j : Fin 4 => if i = 0 then
    (if j = 1 then g else if j = 2 then g+h-bd₂ a else g+h-bd₂ b)
    else if i = 1 then h else 0
  let Z := fun i j k : Fin 4 => if i = 0 then
    (if j = 1 then (if k = 2 then a else b) else b-a) else 0
  have t (i j k : Fin 4) (u : i < j) (v₁ : j < k) :
      SelectedV7120Triangle (E i j) (E j k) (E i k) (Z i j k) := by
    have d : (i = 0 ∧ j = 1 ∧ k = 2) ∨ (i = 0 ∧ j = 1 ∧ k = 3) ∨
        (i = 0 ∧ j = 2 ∧ k = 3) ∨ (i = 1 ∧ j = 2 ∧ k = 3) := by omega
    rcases d with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩ <;>
      simp [E,Z,SelectedV7120Triangle]
  have r (i j k l : Fin 4) (u : i < j) (v₁ : j < k) (w₁ : k < l) :
      SelectedV7120Tetra (E i j) (Z i j k) (Z i k l) (Z j k l) (Z i j l) := by
    have d : i = 0 ∧ j = 1 ∧ k = 2 ∧ l = 3 := by omega
    obtain ⟨rfl,rfl,rfl,rfl⟩ := d
    change a + (b-a) = act₂ g 0 + b
    have e : act₂ g 0 = 0 := by unfold selectedV7120Act; split <;> rfl
    rw [e]
    abel
  obtain ⟨q,e,f⟩ := selectedV7123Normalize (n := 3) E Z t r
  exact ⟨q,e 0 1 (by decide),e 1 2 (by decide),e 1 3 (by decide),e 2 3 (by decide),
    f 0 1 2 (by decide) (by decide),f 0 1 3 (by decide) (by decide),
    f 1 2 3 (by decide) (by decide),f 0 2 3 (by decide) (by decide)⟩

theorem selectedV7203Rigid (q : D₂ 3) (u : q.val.2 0 2 3 = 0) (v₁ : q.val.2 1 2 3 = 0) :
    q.val.2 0 1 2 = q.val.2 0 1 3 := by
  have t := q.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
  unfold SelectedV7120Tetra at t
  have z : act₂ (q.val.1 0 1) 0 = 0 := by unfold selectedV7120Act; split <;> rfl
  rwa [u,v₁,z,add_zero,zero_add] at t


theorem selectedV7203Budget (B : Plans) (S : Finset Cell200)
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    (n : ∀ x, ∀ c ∈ S ×ˢ S, ¬ recurs203 B x c) :
    ∃ D : Finset T₈, ∀ G : Finset T₈, ¬ good178 (B G) →
      ∃ x ∈ D, x ∉ G ∧ (D \ insert x G).card < (D \ G).card := by
  obtain ⟨D,t⟩ := selectedV7203Compact B S h n
  refine ⟨D,fun G b => ?_⟩
  have u : ¬ D ⊆ G := fun j => b (t G j)
  obtain ⟨x,a,l⟩ := Finset.not_subset.mp u
  refine ⟨x,a,l,Finset.card_lt_card ?_⟩
  constructor
  · intro y m
    obtain ⟨i,j⟩ := Finset.mem_sdiff.mp m
    exact Finset.mem_sdiff.mpr ⟨i,fun k => j (Finset.mem_insert_of_mem k)⟩
  intro z
  exact (Finset.mem_sdiff.mp (z (Finset.mem_sdiff.mpr ⟨a,l⟩))).2 (Finset.mem_insert_self _ _)

theorem selectedV7203Alternative {γ : Γ₈} (k : SelectedV7139Closed γ) (e : C₉ γ ≠ 0) :
    ∃ δ : Γ₈, (δ = sq172 γ ∨ δ = cube172 γ) ∧ SelectedV7139Closed δ ∧
      ∀ (v w : Γ₈), track172 δ.symm v → track172 (sq172 δ).symm w →
      ∀ (S : Finset Cell200) (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w)),
      (∀ G, uses201 (B G) S ∧ ready197 v w G (B G)) →
      ∃ x, ∃ c ∈ S ×ˢ S, recurs203 B x c := by
  have a : ¬ (menu200 (sq172 γ) ∧ menu200 (cube172 γ)) :=
    fun m => e ((selectedV7200Menu γ).mp ((selectedV7200Joint γ).mpr m))
  have b : ∃ δ : Γ₈, (δ = sq172 γ ∨ δ = cube172 γ) ∧ SelectedV7139Closed δ ∧ ¬ menu200 δ := by
    by_cases t : menu200 (sq172 γ)
    · exact ⟨cube172 γ,Or.inr rfl,(selectedV7167Lifts γ k).2,fun j => a ⟨t,j⟩⟩
    exact ⟨sq172 γ,Or.inl rfl,(selectedV7167Lifts γ k).1,t⟩
  obtain ⟨δ,m,d,l⟩ := b
  refine ⟨δ,m,d,?_⟩
  intro u z p q S B h
  apply selectedV7203Center B S h
  intro eq
  exact l ((selectedV7200Menu δ).mpr
    ((selectedV7202Difference p q).symm.trans (sub_eq_zero.mpr eq)))

theorem selectedV7203Cost (q : D₂ 3) (h : q.val.2 1 2 3 = 0) :
    q.val.2 0 2 3 = q.val.2 0 1 3 - q.val.2 0 1 2 := by
  have t := q.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
  unfold SelectedV7120Tetra at t
  have z : act₂ (q.val.1 0 1) 0 = 0 := by unfold selectedV7120Act; split <;> rfl
  rw [h,z,zero_add] at t
  rw [← t]
  abel

#print axioms selectedV7203Pair
#print axioms selectedV7203Avoid
#print axioms selectedV7203Compact
#print axioms selectedV7203Center
#print axioms selectedV7203Protected
#print axioms selectedV7203Sequence
#print axioms selectedV7203Clear
#print axioms selectedV7203Stop
#print axioms selectedV7203Powers
#print axioms selectedV7203Both
#print axioms selectedV7203Kernel
#print axioms selectedV7203Integer
#print axioms selectedV7203Acc
#print axioms selectedV7203ClosedWitness
#print axioms selectedV7203Counter
#print axioms selectedV7203Tetra
#print axioms selectedV7203Rigid
#print axioms selectedV7203Budget
#print axioms selectedV7203Alternative
#print axioms selectedV7203Cost
end
end KUOS.Architecture.QiC60KanV7203
