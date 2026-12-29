import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_185
import KUOS.Architecture.DependentOriginationEtaV139

/-! Dense coordinate tests, open witnesses, and diagonal repair.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7186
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


variable (D : Set T₈)


variable (Q : Plan178 δ ε) (x : T₈)

theorem selectedV7186Limit (l : stable179 P x) (r : stable179 Q x)
    (b : Bool) (t : I) (a : t ∈ times)
    (h : x ∈ closure {y | obs181 P b t y = obs181 Q b t y}) :
    obs181 P b t x = obs181 Q b t x := by
  let S := {y | obs181 P b t y = obs181 Q b t y}
  let F := ⋃ j, Prod.fst '' closure (raw181 P S j)
  have c : IsClosed F := isClosed_iUnion_of_finite fun j =>
    ((isClosed_closure (s := raw181 P S j)).isCompact.image continuous_fst).isClosed
  have m : S ⊆ F := fun y e => Set.mem_iUnion.mpr
    ⟨P.idx y,⟨y,data181 P (P.idx y) y⟩,subset_closure ⟨e,rfl,rfl⟩,rfl⟩
  obtain ⟨j,⟨y,u⟩,k,e⟩ := Set.mem_iUnion.mp (closure_minimal m c h)
  change y = x at e
  subst y
  exact (selectedV7185Limit P S l j u k b t a
    (Filter.Eventually.of_forall fun _ _ => rfl)).symm.trans
    (selectedV7185Limit P S r j u k b t a (Filter.Eventually.of_forall fun _ p => p))

theorem selectedV7186Open (l : stable179 P x) (r : stable179 Q x)
    (b : Bool) (t : I) (a : t ∈ times) :
    obs181 P b t x ≠ obs181 Q b t x ↔ x ∈ change185 P Q b t := by
  refine ⟨fun n => ?_,fun m => interior_subset m⟩
  have k := mt (selectedV7186Limit P Q x l r b t a) n
  exact mem_interior_iff_mem_nhds.mpr (Filter.mem_of_superset
    (isClosed_closure.isOpen_compl.mem_nhds k) (fun _ h e => h (subset_closure e)))

theorem selectedV7186Dense (d : Dense D) (l : stable179 P x) (r : stable179 Q x)
    (b : Bool) (t : I) (a : t ∈ times)
    (h : ∀ᶠ y in 𝓝 x, y ∈ D → obs181 P b t y = obs181 Q b t y) :
    obs181 P b t x = obs181 Q b t x := by
  obtain ⟨j,u,k⟩ := selectedV7181Cover P D d x
  exact (selectedV7185Limit P D l j u k b t a
    (Filter.Eventually.of_forall fun _ _ => rfl)).symm.trans
    (selectedV7185Limit P D r j u k b t a h)

theorem selectedV7186Regular
    (h : x ∈ bulk182 P ∩ bulk182 Q) :
    ∀ b, ∀ t ∈ times, obs181 P b t x ≠ obs181 Q b t x →
      (bulk182 P ∩ bulk182 Q ∩ change185 P Q b t) ∈ 𝓝 x := by
  intro b t a e
  have k := (selectedV7186Open P Q x (interior_subset h.1) (interior_subset h.2) b t a).mp e
  exact Filter.inter_mem ((isOpen_interior.inter isOpen_interior).mem_nhds h)
    (isOpen_interior.mem_nhds k)

section Family
variable {J : Type} (A : J → Plan178 δ ε) (U : J → Set T₈)

def tests186 : Prop :=
  ∀ i j b, ∀ t ∈ times, ∃ S : Set T₈, Dense S ∧
    ∀ y ∈ U i ∩ U j, y ∈ S → obs181 (A i) b t y = obs181 (A j) b t y

theorem selectedV7186Overlap (o : ∀ i, IsOpen (U i))
    (s : ∀ i y, y ∈ U i → stable179 (A i) y) :
    tests186 A U ↔ agrees185 A U := by
  constructor
  · intro h i j y l r b t a
    obtain ⟨S,d,k⟩ := h i j b t a
    exact selectedV7186Dense _ S _ y d (s i y l) (s j y r) b t a
      (Filter.eventually_of_mem (((o i).inter (o j)).mem_nhds ⟨l,r⟩) (fun z m => k z m))
  intro h i j b t a
  exact ⟨Set.univ,dense_univ,fun y m _ => h i j y m.1 m.2 b t a⟩

theorem selectedV7186Conflict (o : ∀ i, IsOpen (U i))
    (s : ∀ i y, y ∈ U i → stable179 (A i) y) (n : ¬ tests186 A U) :
    ∃ i j b, ∃ t ∈ times, ∃ V : Set T₈, IsOpen V ∧ V.Nonempty ∧ V ⊆ U i ∩ U j ∧
      ∀ y ∈ V, obs181 (A i) b t y ≠ obs181 (A j) b t y := by
  have h := mt (selectedV7186Overlap A U o s).mpr n
  unfold agrees185 at h
  push Not at h
  obtain ⟨i,j,y,l,r,b,t,a,e⟩ := h
  have k := (selectedV7186Open _ _ y (s i y l) (s j y r) b t a).mp e
  refine ⟨i,j,b,t,a,(U i ∩ U j) ∩ change185 (A i) (A j) b t,
    ((o i).inter (o j)).inter isOpen_interior,⟨y,⟨l,r⟩,k⟩,Set.inter_subset_left,?_⟩
  exact fun _ m => interior_subset m.2

theorem selectedV7186Descent (o : ∀ i, IsOpen (U i)) (c : ∀ y, ∃ i, y ∈ U i)
    (s : ∀ i y, y ∈ U i → stable179 (A i) y) (h : tests186 A U) :
    ∃ B : Plan178 δ ε, good178 B ∧
      ∀ i y, y ∈ U i → ∀ b t, obs181 B b t y = obs181 (A i) b t y :=
  selectedV7185Descent A U o c ((selectedV7186Overlap A U o s).mp h) s

end Family


def boundary186 (S : Set T₈) : Prop :=
  ∀ y ∈ frontier S, ∀ u : fibre182 P (trace182 P) y, ∀ b, ∀ t ∈ times,
    read182 P (trace182 P) y u b t = e₈ δ y

theorem selectedV7186Normalize (d : Dense (bulk182 P)) :
    ∃ R : Plan178 δ ε, matches181 P (trace182 P) R ∧ inside181 P (trace182 P) R ∧
      ∀ y, stable179 R y ↔ ¬ fixed183 P y := by
  obtain ⟨a,b,_⟩ := selectedV7182Trace P d
  obtain ⟨R,l,r,h,_⟩ := selectedV7181Optimal P _ a b
  refine ⟨R,l,r,fun y => ?_⟩
  rw [h,selectedV7183Fixed P y d,not_not]

theorem selectedV7186Repair (d : Dense (bulk182 P)) (S : Set T₈) (o : IsOpen S)
    (a : ∀ y ∈ S, e₈ δ y = e₈ ε y) (h : boundary186 P S) :
    ∃ B : Plan178 δ ε, (∀ y ∈ S, ∀ b t, obs181 B b t y = e₈ δ y) ∧
      (∀ y ∈ trace182 P, y ∉ S → ∀ b, ∀ t ∈ times, obs181 B b t y = obs181 P b t y) ∧
      ∀ y, ¬ stable179 B y → fixed183 P y ∧ y ∉ S := by
  obtain ⟨R,l,r,k⟩ := selectedV7186Normalize P d
  obtain ⟨B,i,j,g,m⟩ := selectedV7185Collapse R S o a
  refine ⟨B,i,fun y z n b t e => (j y n b t).trans (l y z b t e).symm,?_⟩
  intro y bad
  refine ⟨?_,fun n => bad (g y n)⟩
  by_contra n
  apply bad
  apply m y ((k y).mpr n)
  intro z b t e
  obtain ⟨q,u,v,w⟩ := r y
  exact (w b t).trans (h y z ⟨q,u,v⟩ b t e)

theorem selectedV7186Union {J : Type} (d : Dense (bulk182 P))
    (U : J → Set T₈) (o : ∀ i, IsOpen (U i))
    (a : ∀ i y, y ∈ U i → e₈ δ y = e₈ ε y)
    (c : ∀ y, fixed183 P y → ∃ i, y ∈ U i) (h : boundary186 P (⋃ i, U i)) :
    ∃ B : Plan178 δ ε, good178 B ∧ ∀ i y, y ∈ U i → ∀ b t, obs181 B b t y = e₈ δ y := by
  have e (y : T₈) (m : y ∈ ⋃ i, U i) : e₈ δ y = e₈ ε y := by
    obtain ⟨i,l⟩ := Set.mem_iUnion.mp m
    exact a i y l
  obtain ⟨B,f,_,g⟩ := selectedV7186Repair P d _ (isOpen_iUnion o) e h
  refine ⟨B,(selectedV7179Local B).mpr ?_,fun i y l => f y (Set.mem_iUnion.mpr ⟨i,l⟩)⟩
  intro y
  by_contra n
  obtain ⟨m,k⟩ := g y n
  exact k (Set.mem_iUnion.mpr (c y m))

def patches186 (δ ε : Γ₈) : Prop :=
  ∃ (A : T₈ → Plan178 δ ε) (U : T₈ → Set T₈), (∀ i, IsOpen (U i)) ∧
    (∀ i, i ∈ U i) ∧ tests186 A U ∧ ∀ i y, y ∈ U i → stable179 (A i) y

theorem selectedV7186Exact (δ ε : Γ₈) : patches186 δ ε ↔ local185 δ ε := by
  constructor
  · rintro ⟨A,U,o,c,h,s⟩
    exact ⟨A,U,o,c,(selectedV7186Overlap A U o s).mp h,s⟩
  rintro ⟨A,U,o,c,h,s⟩
  exact ⟨A,U,o,c,(selectedV7186Overlap A U o s).mpr h,s⟩

theorem selectedV7186Kernel
    (h : ∀ γ : Γ₈, SelectedV7139Closed γ → ∃ v w : Γ₈,
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      patches186 (normalized173 v) (normalized173 w)) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7185Kernel
  intro γ c
  obtain ⟨v,w,l,r,a⟩ := h γ c
  exact ⟨v,w,l,r,(selectedV7186Exact _ _).mp a⟩

#print axioms selectedV7186Limit
#print axioms selectedV7186Open
#print axioms selectedV7186Dense
#print axioms selectedV7186Regular
#print axioms selectedV7186Overlap
#print axioms selectedV7186Conflict
#print axioms selectedV7186Descent
#print axioms selectedV7186Normalize
#print axioms selectedV7186Repair
#print axioms selectedV7186Union
#print axioms selectedV7186Exact
#print axioms selectedV7186Kernel
end
end KUOS.Architecture.QiC60KanV7186
