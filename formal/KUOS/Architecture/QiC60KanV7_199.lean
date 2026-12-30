import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_198
import KUOS.Architecture.DependentOriginationEtaV139

/-! Quantitative collision tests, dense repairs and labelled spine rigidity.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7199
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


def gap199 (D : Set T₈) (x : T₈) : Prop :=
  ∃ (i j : Fin P.size) (u : Triple i) (v : Triple j),
    (x,u) ∈ closure (raw181 P D i) ∧ (x,v) ∈ closure (raw181 P D j) ∧
    ∃ b, ∃ t ∈ times, ∃ r : ℝ, 0 < r ∧
      ∀ a : (T₈ × Triple i) × (T₈ × Triple j),
        out195 P i b t a.1.2 = out195 P j b t a.2.2 →
        r ≤ dist a ((x,u),(x,v))

theorem selectedV7199Gap (D : Set T₈) (x : T₈) :
    gap199 P D x ↔ ¬ compatible181 P D x := by
  constructor
  · rintro ⟨i,j,u,v,l,r,b,t,k,s,h,e⟩ c
    have a := e ((x,u),(x,v)) (c i j u v l r b t k)
    rw [dist_self] at a
    exact (not_lt_of_ge a) h
  intro e
  unfold compatible181 at e
  push Not at e
  obtain ⟨i,j,u,v,l,r,b,t,k,n⟩ := e
  obtain ⟨s,h,g⟩ := Metric.isOpen_iff.mp (selectedV7195Open P i j b t) ((x,u),(x,v)) n
  refine ⟨i,j,u,v,l,r,b,t,k,s,h,fun a y => le_of_not_gt ?_⟩
  exact fun d => g (show a ∈ Metric.ball ((x,u),(x,v)) s from d) y

theorem selectedV7199Fork (h : saturated197 P) (x : T₈) (m : x ∉ b₉) :
    fork198 P x ↔ gap199 P Set.univ x := by
  rw [← selectedV7198Fork P h x m,selectedV7197Fixed P h x,
    selectedV7192Limit,selectedV7199Gap]

theorem selectedV7199Wall (h : saturated197 P) (x : T₈) (m : x ∉ b₉)
    (e : gap199 P Set.univ x) :
    ∃ w : Window198 P, x ∈ (regular198 P w)ᶜ ∧
      IsClosed (regular198 P w)ᶜ ∧ Dense (regular198 P w) := by
  have a : x ∉ ⋂ w, regular198 P w := fun k =>
    selectedV7198Generic P x k ((selectedV7199Fork P h x m).mpr e)
  rw [Set.mem_iInter] at a
  obtain ⟨w,t⟩ := not_forall.mp a
  exact ⟨w,t,(isOpen_interior.union isClosed_closure.isOpen_compl).isClosed_compl,
    selectedV7198Dense P w⟩

theorem selectedV7199Realize (D : Set T₈) (d : Dense D) (r : b₉ ⊆ D) :
    (∃ Q, matches181 P D Q ∧ good178 Q) ↔ ∀ x, ¬ gap199 P D x := by
  constructor
  · rintro ⟨Q,h,g⟩ x a
    exact (selectedV7199Gap P D x).mp a
      (selectedV7181Necessary P D h ((selectedV7179Local Q).mp g x))
  intro e
  obtain ⟨Q,h,k⟩ := selectedV7181Generate P D d r
  refine ⟨Q,h,(selectedV7179Local Q).mpr fun x => selectedV7181Sufficient P D k ?_⟩
  exact not_not.mp (fun a => e x ((selectedV7199Gap P D x).mpr a))

theorem selectedV7199Class (D : Set T₈) (d : Dense D) (r : b₉ ⊆ D)
    (e : ∀ x, ¬ gap199 P D x) : C₉ δ = C₉ ε := by
  obtain ⟨Q,_,g⟩ := (selectedV7199Realize P D d r).mpr e
  by_contra a
  exact selectedV7178Conflict Q a g

def resolves199 (v w : Γ₈) : Prop :=
  ∃ (B : Plan178 v w) (D : Set T₈), Dense D ∧ b₉ ⊆ D ∧ ∀ x, ¬ gap199 B D x

theorem selectedV7199Read {v w : Γ₈} (h : resolves199 v w) : C₉ v = C₉ w := by
  obtain ⟨B,D,d,r,e⟩ := h
  exact selectedV7199Class B D d r e

theorem selectedV7199Double {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u)
    (a : resolves199 γ γ.symm) : spherical173 (sq172 u) := by
  apply (selectedV7173Tests k h).1.mpr
  have e := selectedV7199Read a
  rw [selectedV7173Reverse] at e
  exact eq_neg_iff_add_eq_zero.mp e

theorem selectedV7199Triple {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u)
    (a : resolves199 (sq172 γ) γ.symm) : spherical173 (cube172 u) := by
  apply (selectedV7173Tests k h).2.mpr
  have e := selectedV7199Read a
  unfold sq172 at e
  rw [selectedV7159Add,selectedV7173Reverse] at e
  exact eq_neg_iff_add_eq_zero.mp e

theorem selectedV7199Sync (γ : Γ₈) (k : SelectedV7139Closed γ)
    (a : resolves199 γ γ.symm) (b : resolves199 (sq172 γ) γ.symm) :
    commonTrack198 γ := by
  obtain ⟨u,h⟩ := selectedV7172Exists γ
  exact (selectedV7198Powers k h).mpr ⟨selectedV7199Double k h a,selectedV7199Triple k h b⟩

def tests199 : Prop := ∀ γ : Γ₈, SelectedV7139Closed γ →
  resolves199 γ γ.symm ∧ resolves199 (sq172 γ) γ.symm

theorem selectedV7199Tracks (h : tests199) (F : Finset T₈) : tracks197 F :=
  (selectedV7198Reflection F).mpr fun γ k => selectedV7199Sync γ k (h γ k).1 (h γ k).2

theorem selectedV7199Kernel (h : tests199) :
    cover192 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) ∧ Function.Bijective a₀ :=
  selectedV7197Kernel ∅ (selectedV7199Tracks h ∅)

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7199Milnor (h : tests199) (y : G₀) :
    ∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s :=
  (selectedV7198Milnor ∅).mp (selectedV7199Tracks h ∅) y


def sample199 (s : ℕ → T₈) : Set T₈ := b₉ ∪ Set.range s

theorem selectedV7199Repair (v w : Γ₈) (s : ℕ → T₈) :
    ∃ A : ℕ → Plan178 (normalized173 v) (normalized173 w),
      (∀ n, ready197 v w (sites198 s n) (A n)) ∧
      ∀ x ∈ sample199 s, ∃ j, ∀ n : ℕ, j ≤ n →
        ∀ b t, obs181 (A n) b t x = obs181 (A j) b t x := by
  obtain ⟨A,h,e⟩ := selectedV7198Sequence v w s
  refine ⟨A,h,?_⟩
  rintro x (l|⟨j,rfl⟩)
  · exact ⟨0,fun n k => e 0 n k x (Or.inl (Or.inl
      ⟨selectedV7146Rim _ x l,selectedV7146Rim _ x l⟩))⟩
  exact ⟨j+1,fun n k => e _ n k (s j) (Or.inr (Finset.mem_image.mpr
    ⟨j,Finset.mem_range.mpr (Nat.lt_succ_self j),rfl⟩))⟩

def trace199 (D : Set T₈) (A : ℕ → Plan178 δ ε) : Prop :=
  ∀ x ∈ D, ∀ᶠ n in atTop, ∀ b, ∀ t ∈ times, obs181 (A n) b t x = obs181 P b t x

theorem selectedV7199Limit (s : ℕ → T₈) (d : Dense (Set.range s))
    (A : ℕ → Plan178 δ ε) (h : trace199 P (sample199 s) A) :
    (∃ Q : Plan178 δ ε, trace199 Q (sample199 s) A ∧ good178 Q) ↔
      ∀ x, ¬ gap199 P (sample199 s) x := by
  rw [← selectedV7199Realize P (sample199 s)
    (d.mono Set.subset_union_right) Set.subset_union_left]
  constructor
  · rintro ⟨Q,k,g⟩
    refine ⟨Q,?_,g⟩
    intro x l b t a
    obtain ⟨n,p,q⟩ := ((h x l).and (k x l)).exists
    exact (p b t a).symm.trans (q b t a)
  rintro ⟨Q,k,g⟩
  refine ⟨Q,?_,g⟩
  intro x l
  filter_upwards [h x l] with n p
  exact fun b t a => (p b t a).trans (k x l b t a)

theorem selectedV7199Obstruction (D : Set T₈) (d : Dense D) (r : b₉ ⊆ D)
    (e : C₉ δ ≠ C₉ ε) : ∃ x, gap199 P D x := by
  by_contra! h
  exact e (selectedV7199Class P D d r h)

theorem selectedV7199Escape {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (F : Finset T₈) (B : Plan178 (normalized173 v) (normalized173 w)) (h : ready197 v w F B) :
    ∃ x, x ∉ F ∧ x ∉ b₉ ∧ gap199 B Set.univ x := by
  obtain ⟨x,m,_,_,k,a⟩ := selectedV7198Force e l r F B h
  exact ⟨x,m,k,(selectedV7199Fork B h.1 x k).mp a⟩

theorem selectedV7199Labels (q r : D₂ n)
    (e : (N₂).spine n q = (N₂).spine n r) (a : q.val.2 = r.val.2) : q = r := by
  have step (i : Fin n) : q.val.1 i.castSucc i.succ = r.val.1 i.castSucc i.succ :=
    congrArg (fun p : SSet.Path N₂ n => (show D₂ 1 from p.arrow i).val.1 0 1) e
  have base (j : Fin (n+1)) : q.val.1 0 j = r.val.1 0 j := by
    induction j using Fin.induction with
    | zero => exact (q.property.1 _ _ le_rfl).trans (r.property.1 _ _ le_rfl).symm
    | succ i ih =>
      have l := q.property.2.2.1 0 i.castSucc i.succ (Fin.zero_le _) (Fin.castSucc_lt_succ).le
      have t := r.property.2.2.1 0 i.castSucc i.succ (Fin.zero_le _) (Fin.castSucc_lt_succ).le
      unfold SelectedV7120Triangle at l t
      rw [ih,step,a] at l
      omega
  apply Subtype.ext
  refine Prod.ext ?_ a
  funext i j
  rcases le_total j i with h|h
  · exact (q.property.1 _ _ h).trans (r.property.1 _ _ h).symm
  have l := q.property.2.2.1 0 i j (Fin.zero_le _) h
  have t := r.property.2.2.1 0 i j (Fin.zero_le _) h
  unfold SelectedV7120Triangle at l t
  rw [base i,base j,a] at l
  omega

theorem selectedV7199Restriction (q r : D₂ n)
    (e : (N₂).spine n q = (N₂).spine n r) (a : q.val.2 = r.val.2)
    (f : ⦋m⦌ ⟶ ⦋n⦌) : (N₂).map f.op q = (N₂).map f.op r :=
  congrArg _ (selectedV7199Labels q r e a)


theorem selectedV7199Finite {J : Type} [Finite J] (B : J → Plan178 δ ε)
    (s : ℕ → T₈) (d : Dense (Set.range s)) (A : ℕ → Plan178 δ ε)
    (h : ∀ F : Finset T₈, ∃ j, ∀ x ∈ F, ¬ gap199 (B j) (sample199 s) x ∧
      (x ∈ sample199 s → ∀ᶠ n in atTop, ∀ b, ∀ t ∈ times,
        obs181 (A n) b t x = obs181 (B j) b t x)) :
    ∃ Q : Plan178 δ ε, trace199 Q (sample199 s) A ∧ good178 Q := by
  obtain ⟨j,k⟩ := (selectedV7169FiniteTest (fun j x =>
    ¬ gap199 (B j) (sample199 s) x ∧
      (x ∈ sample199 s → ∀ᶠ n in atTop, ∀ b, ∀ t ∈ times,
        obs181 (A n) b t x = obs181 (B j) b t x))).mpr h
  exact (selectedV7199Limit (B j) s d A (fun x l => (k x).2 l)).mpr fun x => (k x).1

theorem selectedV7199Block {J : Type} [Finite J] (B : J → Plan178 δ ε)
    (D : Set T₈) (d : Dense D) (r : b₉ ⊆ D) (e : C₉ δ ≠ C₉ ε) :
    ∃ F : Finset T₈, ∀ j, ∃ x ∈ F, gap199 (B j) D x := by
  choose p a using fun j => selectedV7199Obstruction (B j) D d r e
  letI := Fintype.ofFinite J
  exact ⟨Finset.univ.image p,fun j => ⟨p j,Finset.mem_image_of_mem p (Finset.mem_univ j),a j⟩⟩

#print axioms selectedV7199Gap
#print axioms selectedV7199Fork
#print axioms selectedV7199Wall
#print axioms selectedV7199Realize
#print axioms selectedV7199Class
#print axioms selectedV7199Read
#print axioms selectedV7199Double
#print axioms selectedV7199Triple
#print axioms selectedV7199Sync
#print axioms selectedV7199Tracks
#print axioms selectedV7199Kernel
#print axioms selectedV7199Milnor
#print axioms selectedV7199Repair
#print axioms selectedV7199Limit
#print axioms selectedV7199Obstruction
#print axioms selectedV7199Escape
#print axioms selectedV7199Labels
#print axioms selectedV7199Restriction
#print axioms selectedV7199Finite
#print axioms selectedV7199Block
end
end KUOS.Architecture.QiC60KanV7199
