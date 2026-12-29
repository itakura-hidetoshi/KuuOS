import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_187
import KUOS.Architecture.DependentOriginationEtaV139

/-! Chart selection, monotone repairs and common accumulation points.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7188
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

theorem selectedV7188Charts (δ ε : Γ₈) :
    ∃ (n : ℕ) (A : Fin n → Patch182 δ ε), (∀ x, ∃ j, x ∈ (A j).S) ∧
      Dense (⋃ j, interior (A j).S) := by
  obtain ⟨n,A,c⟩ := selectedV7182Patches δ ε
  obtain ⟨J,e,d⟩ := selectedV7182Selector (fun j => (A j).S) (fun j => (A j).parts) c
  refine ⟨n,A,c,d.mono ?_⟩
  intro x a
  have k : ∀ᶠ y in 𝓝 x, J y = J x :=
    interior_subset (s := {x | ∀ᶠ y in 𝓝 x, J y = J x}) a
  exact Set.mem_iUnion.mpr ⟨J x,mem_interior_iff_mem_nhds.mpr
    (Filter.mem_of_superset k (fun y h => (show J y = J x from h) ▸ e y))⟩

theorem selectedV7188Priority {n : ℕ} (A : Fin n → Patch182 δ ε)
    (c : ∀ x, ∃ j, x ∈ (A j).S) (i : Fin n) :
    ∃ Q : Plan178 δ ε, Q.pivot = Q.left ∧ interior (A i).S ⊆ bulk182 Q ∧
      ∀ x ∈ (A i).S, ∀ t, obs181 Q false t x =
        R₇ N₂ (A i).cell (L₇ ((A i).v x) ((A i).u x) t) := by
  choose j a using c
  let J (x : T₈) := if x ∈ (A i).S then i else j x
  have e (x : T₈) : x ∈ (A (J x)).S := by
    unfold J
    split
    · assumption
    exact a x
  let Q : Plan178 δ ε := ⟨n,fun k => (A k).dim,fun k => (A k).cell,J,
    fun k => (A k).u,fun k => (A k).v,fun k => (A k).u,by
      intro k x h
      subst k
      exact (A _).ends x (e x),by
      intro k x h b
      subst k
      exact ⟨rfl,((A _).rim x (e x) b).symm⟩⟩
  have pick (x : T₈) (m : x ∈ (A i).S) : J x = i := if_pos m
  refine ⟨Q,rfl,interior_maximal ?_ isOpen_interior,?_⟩
  · intro x m
    have k := mem_interior_iff_mem_nhds.mp m
    obtain ⟨l,r⟩ := (A i).reg x k
    have z : ContinuousAt (data181 Q i) x := by
      unfold ContinuousAt at l r ⊢
      exact l.prodMk_nhds (r.prodMk_nhds l)
    apply (selectedV7181Stable Q x).mpr
    intro b t _
    have w : ContinuousAt (fun y => R₇ N₂ (Q.cell i)
        (value181 Q i b t (data181 Q i y))) x :=
      (R₇ N₂ (Q.cell i)).continuous.continuousAt.comp
        ((selectedV7181Value Q i b t).continuousAt.comp z)
    apply w.congr
    apply Filter.eventually_of_mem k
    intro y p
    change _ = R₇ N₂ (Q.cell (J y)) (value181 Q (J y) b t (data181 Q (J y) y))
    rw [pick y p]
  intro x m t
  change R₇ N₂ (A (J x)).cell (L₇ ((A (J x)).v x) ((A (J x)).u x) t) = _
  rw [pick x m]

variable (Q : Plan178 δ ε) (S : Set T₈)

def fit188 : Prop :=
  IsOpen S ∧ (∀ x ∈ S, stable179 Q x) ∧
    ∀ x ∈ frontier S, ¬ fixed183 P x → stable179 Q x ∧
      ∀ b, ∀ t ∈ times, x ∈ closure {y | y ∈ trace182 P ∧ obs181 P b t y = obs181 Q b t y}

theorem selectedV7188Splice (o : IsOpen S) (s : ∀ x ∈ S, stable179 Q x)
    (h : ∀ x ∈ frontier S, stable179 P x → stable179 Q x ∧
      ∀ b, ∀ t ∈ times, obs181 P b t x = obs181 Q b t x) :
    ∃ B : Plan178 δ ε, (∀ x ∈ S, ∀ b t, obs181 B b t x = obs181 Q b t x) ∧
      (∀ x ∉ S, ∀ b t, obs181 B b t x = obs181 P b t x) ∧
      ∀ x, x ∈ S ∨ stable179 P x → stable179 B x := by
  obtain ⟨B,f⟩ := selectedV7185Select (fun i : Bool => if i then Q else P)
    (fun x => if x ∈ S then true else false)
  have inside (x : T₈) (m : x ∈ S) (b : Bool) (t : I) :
      obs181 B b t x = obs181 Q b t x := by simpa [m] using f x b t
  have outside (x : T₈) (m : x ∉ S) (b : Bool) (t : I) :
      obs181 B b t x = obs181 P b t x := by simpa [m] using f x b t
  refine ⟨B,inside,outside,?_⟩
  intro x r
  apply (selectedV7181Stable B x).mpr
  intro b t a
  by_cases m : x ∈ S
  · exact ((selectedV7181Stable Q x).mp (s x m) b t a).congr
      (Filter.eventually_of_mem (o.mem_nhds m) fun y k => (inside y k b t).symm)
  have p := r.resolve_left m
  have c := (selectedV7181Stable P x).mp p b t a
  by_cases w : x ∈ closure S
  · obtain ⟨g,l⟩ := h x ⟨w,by rw [o.interior_eq]; exact m⟩ p
    unfold ContinuousAt
    rw [outside x m b t,Filter.tendsto_def]
    intro V v
    have n := c.preimage_mem_nhds v
    rw [l b t a] at v
    have u := ((selectedV7181Stable Q x).mp g b t a).preimage_mem_nhds v
    apply Filter.mem_of_superset (Filter.inter_mem n u)
    intro y j
    change obs181 B b t y ∈ V
    by_cases q : y ∈ S
    · rw [inside y q]
      exact j.2
    rw [outside y q]
    exact j.1
  apply c.congr
  exact Filter.eventually_of_mem (isClosed_closure.isOpen_compl.mem_nhds w)
    fun y k => (outside y (fun u => k (subset_closure u)) b t).symm

def bad188 (A : Plan178 δ ε) := {x | fixed183 A x}

theorem selectedV7188Shrink (d : Dense (bulk182 P)) (h : fit188 P Q S) :
    ∃ B : Plan178 δ ε, Dense (bulk182 B) ∧ bad188 B ⊆ bad188 P \ S ∧
      S ⊆ bulk182 B ∧ bulk182 P ⊆ bulk182 B ∧
      ∀ x ∈ S, ∀ b t, obs181 B b t x = obs181 Q b t x := by
  obtain ⟨R,l,_,k⟩ := selectedV7186Normalize P d
  obtain ⟨o,s,r⟩ := h
  have f (x : T₈) (m : x ∈ frontier S) (p : stable179 R x) :
      stable179 Q x ∧ ∀ b, ∀ t ∈ times, obs181 R b t x = obs181 Q b t x := by
    obtain ⟨a,g⟩ := r x m ((k x).mp p)
    refine ⟨a,fun b t e => selectedV7186Limit R Q x p a b t e ?_⟩
    refine closure_mono ?_ (g b t e)
    intro y u
    exact (l y u.1 b t e).symm.trans u.2
  obtain ⟨B,i,_,g⟩ := selectedV7188Splice R Q S o s f
  have z (A : Plan178 δ ε) (x : T₈) (a : stable179 A x) : ¬ fixed183 A x :=
    fun u => selectedV7185Thin A A x u (by intro b t _; simp) a
  have m : bulk182 P ⊆ bulk182 B := interior_mono
    (fun x a => g x (Or.inr ((k x).mpr (z P x a))))
  refine ⟨B,d.mono m,?_,interior_maximal (fun x a => g x (Or.inl a)) o,m,i⟩
  intro x u
  exact ⟨Classical.byContradiction fun a => z B x (g x (Or.inr ((k x).mpr a))) u,
    fun a => z B x (g x (Or.inl a)) u⟩

theorem selectedV7188Strict (d : Dense (bulk182 P)) (h : fit188 P Q S)
    (x : T₈) (f : fixed183 P x) (m : x ∈ S) :
    ∃ B : Plan178 δ ε, Dense (bulk182 B) ∧ bad188 B ⊂ bad188 P ∧
      S ⊆ bulk182 B ∧ bulk182 P ⊆ bulk182 B := by
  obtain ⟨B,a,b,c,e,_⟩ := selectedV7188Shrink P Q S d h
  exact ⟨B,a,⟨fun _ y => (b y).1,fun k => (b (k (show x ∈ bad188 P from f))).2 m⟩,c,e⟩

theorem selectedV7188Orbit (d : Dense (bulk182 P)) (x : T₈) :
    x ∈ bad188 P ↔ ∀ D : Set T₈, Dense D → b₉ ⊆ D →
      ∃ a b : fibre182 P D x, ¬ ∃ s ∈ group182 P D x, s a = b := by
  rw [show x ∈ bad188 P ↔ fixed183 P x from Iff.rfl,selectedV7183Fixed P x d]
  constructor
  · intro h D m k
    have u := mt (selectedV7182Best P x m k) h
    obtain ⟨a,j⟩ := not_forall.mp (mt (selectedV7182Transitive P D x).mpr u)
    exact ⟨a,not_forall.mp j⟩
  intro h e
  obtain ⟨m,k,_⟩ := selectedV7182Trace P d
  obtain ⟨a,b,u⟩ := h _ m k
  exact u ((selectedV7182Transitive P _ x).mp e a b)

theorem selectedV7188Compact (A : ℕ → Plan178 δ ε)
    (m : Antitone (fun n => bad188 (A n)))
    (h : ∀ x : T₈, ∃ n, x ∉ closure (bad188 (A n))) :
    ∃ n, ∀ x, ¬ fixed183 (A n) x := by
  let U (n : ℕ) := (closure (bad188 (A n)))ᶜ
  obtain ⟨F,k⟩ := isCompact_univ.elim_finite_subcover U
    (fun _ => isClosed_closure.isOpen_compl) (fun x _ => Set.mem_iUnion.mpr (h x))
  refine ⟨F.sup id,?_⟩
  intro x f
  obtain ⟨n,u⟩ := Set.mem_iUnion.mp (k (Set.mem_univ x))
  obtain ⟨b,l⟩ := Set.mem_iUnion.mp u
  have z : n ≤ F.sup id := Finset.le_sup (f := id) b
  exact l (subset_closure (m z (show x ∈ bad188 (A (F.sup id)) from f)))

theorem selectedV7188Persistent {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (A : ℕ → Plan178 (normalized173 v) (normalized173 w))
    (d : ∀ n, Dense (bulk182 (A n))) (m : Antitone (fun n => bad188 (A n))) :
    ∃ x : T₈, ∀ n, x ∈ closure (bad188 (A n)) := by
  by_contra h
  push Not at h
  obtain ⟨n,k⟩ := selectedV7188Compact A m h
  obtain ⟨x,_,f⟩ := selectedV7182Localize e l r (A n) (d n)
  obtain ⟨a,b,_⟩ := selectedV7182Trace (A n) (d n)
  exact k x ((selectedV7183Fixed (A n) x (d n)).mpr (f _ a b))

def escapes188 (A : ℕ → Plan178 δ ε) : Prop :=
  ∀ x : T₈, NoTrap Nat.succ {n | x ∉ closure (bad188 (A n))}

theorem selectedV7188Escape (A : ℕ → Plan178 δ ε)
    (m : Antitone (fun n => bad188 (A n))) :
    escapes188 A ↔ ∃ n, ∀ x, ¬ fixed183 (A n) x := by
  constructor
  · intro h
    apply selectedV7188Compact A m
    intro x
    obtain ⟨k,l⟩ := (noTrapIff _ _).mp (h x) 0
    exact ⟨Nat.succ^[k] 0,l⟩
  rintro ⟨n,g⟩ x
  apply (noTrapIff _ _).mpr
  intro j
  refine ⟨n,?_⟩
  have b : n ≤ Nat.succ^[n] j := by
    suffices z : ∀ k : ℕ, k ≤ Nat.succ^[k] j from z n
    intro k
    induction k with
    | zero => exact Nat.zero_le _
    | succ k ih =>
      rw [Function.iterate_succ_apply']
      exact Nat.succ_le_succ ih
  have z : bad188 (A (Nat.succ^[n] j)) = ∅ :=
    Set.Subset.antisymm (fun y a => (g y (m b a)).elim) (Set.empty_subset _)
  change x ∉ closure (bad188 (A (Nat.succ^[n] j)))
  rw [z,closure_empty]
  exact fun h => h

def repair188 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (A : ℕ → Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      (∀ n, Dense (bulk182 (A n))) ∧ Antitone (fun n => bad188 (A n)) ∧ escapes188 A

theorem selectedV7188Seams (h : repair188) : seams187 := by
  intro γ c
  obtain ⟨v,w,A,l,r,d,m,f⟩ := h γ c
  obtain ⟨n,k⟩ := (selectedV7188Escape A m).mp f
  refine ⟨v,w,A n,∅,l,r,d n,isOpen_empty,Set.empty_subset _,fun x a => (k x a).elim,?_⟩
  exact selectedV7187Rim _ _ (by simp)

theorem selectedV7188Kernel (h : repair188) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) :=
  selectedV7187Kernel (selectedV7188Seams h)

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7188Comparison (h : repair188) :
    (∀ γ : Γ₈, γ.Homotopic (w₀ (d₈ (C₉ γ)))) ∧ Function.Bijective a₀ ∧
      ∀ y : G₀, ∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s :=
  selectedV7187Comparison (selectedV7188Seams h)

theorem selectedV7188Label (f g : P₂) (a : ∀ s, test176 N₂ f.map s)
    (b : ∀ s, test176 N₂ g.map s) :
    f = g ↔ d₈ (val₂ f) = d₈ (val₂ g) := by
  constructor
  · rintro rfl
    rfl
  intro e
  exact ((selectedV7177Classify f).mp a).trans
    ((congrArg rep177 e).trans ((selectedV7177Classify g).mp b).symm)

theorem selectedV7188Example :
    ∃ A B : Plan178 (Path.refl z₀) (Path.refl z₀),
      Dense (bulk182 A) ∧ Dense (bulk182 B) ∧ bad188 B ⊂ bad188 A ∧ good178 B := by
  obtain ⟨A,Q,_,_,d,g,x,_,_,f⟩ := selectedV7184Counterexample
  have h : fit188 A Q Set.univ := by
    refine ⟨isOpen_univ,fun y _ => (selectedV7179Local Q).mp g y,?_⟩
    intro y m
    simp at m
  obtain ⟨B,b,k,u,_⟩ := selectedV7188Strict A Q _ d h x f (Set.mem_univ x)
  refine ⟨A,B,d,b,k,(selectedV7179Local B).mpr ?_⟩
  intro y
  exact interior_subset (s := {z | stable179 B z}) (u (Set.mem_univ y))

theorem selectedV7188Panels (D : Set T₈) (x : T₈)
    (p : Panels (fun _ => fibre182 P D x)) :
    (∀ f g c h k, ∃ s ∈ group182 P D x, s (p f c h) = p g c k) ↔
      ∃! a : Link → Bool → I → X₀,
        panelsOf (A := fun _ => Bool → I → X₀) a =
          (fun f c h => read182 P D x (p f c h)) := by
  rw [← starDescent]
  constructor
  · intro l f g c h k
    exact funext fun b => funext fun t =>
      (selectedV7182Orbit P D x _ _).mp (l f g c h k) b t
  intro l f g c h k
  exact (selectedV7182Orbit P D x _ _).mpr fun b t =>
    congrFun (congrFun (l f g c h k) b) t

#print axioms selectedV7188Charts
#print axioms selectedV7188Priority
#print axioms selectedV7188Splice
#print axioms selectedV7188Shrink
#print axioms selectedV7188Strict
#print axioms selectedV7188Orbit
#print axioms selectedV7188Compact
#print axioms selectedV7188Persistent
#print axioms selectedV7188Escape
#print axioms selectedV7188Seams
#print axioms selectedV7188Kernel
#print axioms selectedV7188Comparison
#print axioms selectedV7188Label
#print axioms selectedV7188Example
#print axioms selectedV7188Panels
end
end KUOS.Architecture.QiC60KanV7188
