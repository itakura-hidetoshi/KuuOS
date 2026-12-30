import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_192
import KUOS.Architecture.DependentOriginationEtaV139

/-! Nearest lifts and canonical rays on supports.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7193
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
def fiber193 (q : K _⦋m⦌) (z : SSet.toTop.obj K) : Set (S₂ m) :=
  {u | R₇ K q u = z}

theorem selectedV7193Closed (q : K _⦋m⦌) (z : SSet.toTop.obj K) :
    IsClosed (fiber193 (K := K) q z) := by
  obtain ⟨k,p,u,e⟩ := selectedV7143Present (K := K) z
  have c := selectedV7167Image (K := K) p {u} isClosed_singleton
  rw [Set.image_singleton,e] at c
  exact c.preimage (R₇ K q).continuous

theorem selectedV7193Nearest (q : K _⦋m⦌) (z : SSet.toTop.obj K)
    (h : (fiber193 (K := K) q z).Nonempty) (u : S₂ m) :
    ∃ v ∈ fiber193 (K := K) q z, ∀ w ∈ fiber193 (K := K) q z, dist u v ≤ dist u w :=
  (selectedV7193Closed (K := K) q z).isCompact.exists_isMinOn h
    (continuous_const.dist continuous_id).continuousOn

theorem selectedV7193Tube (q : K _⦋m⦌) (z : SSet.toTop.obj K)
    (U : Set (S₂ m)) (o : IsOpen U) (s : fiber193 (K := K) q z ⊆ U) :
    ∀ᶠ y in 𝓝 z, ∀ u : S₂ m, R₇ K q u = y → u ∈ U := by
  have h : z ∉ (R₇ K q) '' Uᶜ := by
    rintro ⟨v,hv,e⟩
    exact hv (s e)
  filter_upwards [(selectedV7167Image (K := K) q _ o.isClosed_compl).isOpen_compl.mem_nhds h]
    with y hy u e
  by_contra a
  exact hy ⟨u,a,e⟩

theorem selectedV7193Distance (q : K _⦋m⦌) (z : SSet.toTop.obj K)
    {A : Type} {l : Filter A} (u v : A → S₂ m)
    (h : Tendsto (fun i => R₇ K q (u i)) l (𝓝 z))
    (p : ∀ i, ∀ w ∈ fiber193 (K := K) q z, dist (u i) (v i) ≤ dist (u i) w) :
    Tendsto (fun i => dist (u i) (v i)) l (𝓝 0) := by
  apply Metric.tendsto_nhds.mpr
  intro r hr
  let U := ⋃ w ∈ fiber193 (K := K) q z, Metric.ball w r
  have o : IsOpen U := isOpen_iUnion fun _ => isOpen_iUnion fun _ => Metric.isOpen_ball
  have s : fiber193 (K := K) q z ⊆ U := fun w hw =>
    Set.mem_iUnion₂.mpr ⟨w,hw,Metric.mem_ball_self hr⟩
  filter_upwards [h.eventually (selectedV7193Tube (K := K) q z U o s)] with i hi
  obtain ⟨w,hw,e⟩ := Set.mem_iUnion₂.mp (hi (u i) rfl)
  rw [Real.dist_eq,sub_zero,abs_of_nonneg dist_nonneg]
  exact lt_of_le_of_lt (p i w hw) (Metric.mem_ball.mp e)

def ray193 (q : K _⦋m⦌) (x : S₂ m) (a : Fin (m+1)) (t : I) :=
  R₇ K q (L₇ x (V₅ a) t)

theorem selectedV7193Support (q : K _⦋m⦌) (x : S₂ m) :
    ∃ (a : Fin (m+1)) (k : ℕ) (p : K.nonDegenerate k) (u : S₂ k),
      x.val a ≠ 0 ∧ (∀ i, x.val i ≠ 0 → a ≤ i) ∧ u ∉ R₂ k ∧
      R₇ K q x = R₇ K p.val u ∧
      ∀ t, ray193 (K := K) q x a t = ray193 (K := K) p.val u 0 t := by
  let S := Finset.univ.filter (fun i => x.val i ≠ 0)
  obtain ⟨b,_,hb⟩ := selectedV7134Support x
  have ne : S.Nonempty := ⟨b 0,Finset.mem_filter.mpr ⟨Finset.mem_univ _,hb 0⟩⟩
  let a := S.min' ne
  have ha : a ∈ S := S.min'_mem ne
  obtain ⟨r,hr,fix⟩ := selectedV7134Retract S ne
  have ex := selectedV7134Fix r x fun i h => fix i (Finset.mem_filter.mpr ⟨Finset.mem_univ _,h⟩)
  obtain ⟨k,f,hf,p,w⟩ := K.exists_nonDegenerate (K.map r.op q)
  obtain ⟨⟨s,bh⟩⟩ := isSplitEpi_of_epi f
  have seen : SelectedV7145Seen q x p.val := by
    refine ⟨s ≫ r,?_,fun i => (Finset.mem_filter.mp (hr (s i))).2⟩
    rw [op_comp,K.map_comp,comp_apply,w,← comp_apply,← K.map_comp,← op_comp,bh,op_id,K.map_id]
    rfl
  have ea : r 0 = a := le_antisymm
    ((r.toOrderHom.monotone (Fin.zero_le a)).trans (le_of_eq (fix a ha)))
    (S.min'_le _ (hr 0))
  have fa : f 0 = 0 := by
    have d : f (s 0) = 0 := congrArg (fun g : ⦋k⦌ ⟶ ⦋k⦌ => g 0) bh
    exact le_antisymm ((f.toOrderHom.monotone (Fin.zero_le (s 0))).trans (le_of_eq d))
      (Fin.zero_le _)
  refine ⟨a,k,p,M₂ f x,(Finset.mem_filter.mp ha).2,
    fun i h => S.min'_le i (Finset.mem_filter.mpr ⟨Finset.mem_univ _,h⟩),?_,?_,?_⟩
  · apply (selectedV7153Interior p _).mp
    rw [← selectedV7145Pull,← w,selectedV7145Pull,ex]
    exact seen
  · rw [← selectedV7143Unit,← w,selectedV7143Unit,ex]
  intro t
  have eq := congrArg (fun c => R₇ K c (L₇ x (V₅ 0) t)) w
  rw [selectedV7143Unit,selectedV7143Unit,selectedV7147Affine,selectedV7147Affine,
    _root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex,ea,fa,ex] at eq
  exact eq

theorem selectedV7193Unique (p : K.nonDegenerate m) (q : K.nonDegenerate n)
    (x : S₂ m) (y : S₂ n) (h : x ∉ R₂ m) (i : y ∉ R₂ n)
    (a : R₇ K p.val x = R₇ K q.val y) :
    ∀ t, ray193 (K := K) p.val x 0 t = ray193 (K := K) q.val y 0 t := by
  obtain ⟨eq,t,z,mono⟩ := selectedV7153Degree p q _ _ h i a
  subst n
  haveI : Mono t := mono
  rw [SimplexCategory.eq_id_of_mono t,op_id,K.map_id] at z
  have hs : q = p := Subtype.ext z
  subst q
  obtain rfl := selectedV7149Injective p h i a
  exact fun _ => rfl

theorem selectedV7193Ray (K : SSet.{0}) (z : SSet.toTop.obj K) :
    ∃ F : I → SSet.toTop.obj K, ∀ n (q : K _⦋n⦌) (x : S₂ n), R₇ K q x = z →
      ∃ a, (∀ i, x.val i ≠ 0 → a ≤ i) ∧ ∀ t, ray193 (K := K) q x a t = F t := by
  obtain ⟨m,r,y,e⟩ := selectedV7143Present (K := K) z
  obtain ⟨_,_,p,u,_,_,h,d,_⟩ := selectedV7193Support (K := K) r y
  refine ⟨ray193 (K := K) p.val u 0,?_⟩
  intro n q x l
  obtain ⟨a,_,s,v,_,b,i,c,f⟩ := selectedV7193Support (K := K) q x
  exact ⟨a,b,fun t => (f t).trans (selectedV7193Unique s p v u i h
    (c.symm.trans (l.trans (e.symm.trans d))) t)⟩

def shift193 (m : ℕ) : ⦋m⦌ ⟶ ⦋m+1⦌ :=
  SimplexCategory.Hom.mk ⟨Fin.succ,fun _ _ h => Fin.succ_le_succ_iff.mpr h⟩

def cone193 (a : Fin (m+1)) : ⦋m+1⦌ ⟶ ⦋m⦌ :=
  SimplexCategory.Hom.mk ⟨Fin.cases a (fun i => max a i),by
    intro i j h
    cases i using Fin.cases <;> cases j using Fin.cases
    · exact le_rfl
    · exact le_max_left _ _
    · exact False.elim ((Fin.not_succ_le_zero _) h)
    · exact max_le_max le_rfl (Fin.succ_le_succ_iff.mp h)⟩

def bump193 (a : Fin (m+1)) : ⦋m+1⦌ ⟶ ⦋m+1⦌ :=
  SimplexCategory.Hom.mk ⟨Fin.cases 0 (fun i => (max a i).succ),by
    intro i j h
    cases i using Fin.cases <;> cases j using Fin.cases
    · exact le_rfl
    · exact Fin.zero_le _
    · exact False.elim ((Fin.not_succ_le_zero _) h)
    · exact Fin.succ_le_succ_iff.mpr (max_le_max le_rfl (Fin.succ_le_succ_iff.mp h))⟩

theorem selectedV7193Cone (q : D₂ m) (a : Fin (m+1)) :
    ∃ w : N₂ _⦋m+1⦌, (N₂).map (shift193 m).op w = q ∧
      (N₂).map (bump193 a).op w = (N₂).map (cone193 a).op q := by
  obtain ⟨w,h,g,b⟩ := selectedV7192Apex q a
  refine ⟨w,?_,?_⟩
  · exact Subtype.ext (Prod.ext (funext fun i => funext fun j => h i j)
      (funext fun i => funext fun j => funext fun k => g i j k))
  let r := bump193 a
  let s := cone193 a
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    change w.val.1 (r i) (r j) = q.val.1 (s i) (s j)
    rcases le_total j i with l|l
    · rw [w.property.1 _ _ (r.toOrderHom.monotone l),q.property.1 _ _ (s.toOrderHom.monotone l)]
    cases i using Fin.cases <;> cases j using Fin.cases
    · exact (w.property.1 0 0 le_rfl).trans (q.property.1 a a le_rfl).symm
    · exact (b _ _ (le_max_left a _) le_rfl).1
    · exact False.elim ((Fin.not_succ_le_zero _) l)
    · exact h _ _
  funext i j k
  change w.val.2 (r i) (r j) (r k) = q.val.2 (s i) (s j) (s k)
  by_cases l : i < j ∧ j < k
  · cases i using Fin.cases <;> cases j using Fin.cases <;> cases k using Fin.cases
    all_goals first | exact False.elim ((not_lt_of_ge (Fin.zero_le _)) l.1) |
      exact False.elim ((not_lt_of_ge (Fin.zero_le _)) l.2) | exact g _ _ _
    exact (b _ _ (le_max_left a _) (max_le_max le_rfl
      (Fin.succ_le_succ_iff.mp l.2.le))).2
  have d : j ≤ i ∨ k ≤ j := by omega
  rw [w.property.2.1 _ _ _ (d.imp (fun e => r.toOrderHom.monotone e)
    (fun e => r.toOrderHom.monotone e)),q.property.2.1 _ _ _ (d.imp
    (fun e => s.toOrderHom.monotone e) (fun e => s.toOrderHom.monotone e))]

theorem selectedV7193Lift (q : N₂ _⦋m⦌) (a : Fin (m+1)) :
    ∃ w : N₂ _⦋m+1⦌, (N₂).map (shift193 m).op w = q ∧
      ∀ x : S₂ m, (∀ i, x.val i ≠ 0 → a ≤ i) →
        ∀ t, ray193 (K := N₂) w (M₂ (shift193 m) x) 0 t = ray193 (K := N₂) q x a t := by
  obtain ⟨w,h,e⟩ := selectedV7193Cone q a
  refine ⟨w,h,?_⟩
  intro x b t
  let f := shift193 m
  let r := bump193 a
  let s := cone193 a
  have hs : M₂ (f ≫ s) x = x := selectedV7134Fix (f ≫ s) x fun i l => max_eq_right (b i l)
  have comp {j k : ℕ} (a₁ : ⦋m⦌ ⟶ ⦋j⦌) (a₂ : ⦋j⦌ ⟶ ⦋k⦌) :
      M₂ a₂ (M₂ a₁ x) = M₂ (a₁ ≫ a₂) x := by
    rw [_root_.stdSimplex.map_comp_apply]
    rfl
  have u : M₂ r (M₂ f x) = M₂ f x := by
    have eq : f ≫ r = (f ≫ s) ≫ f := by rfl
    rw [comp,eq,← comp,hs]
  have v : M₂ s (M₂ f x) = x := (comp f s).trans hs
  change (N₂).map r.op w = (N₂).map s.op q at e
  have z := congrArg (fun c => R₇ N₂ c (L₇ (M₂ f x) (V₅ 0) t)) e
  rw [selectedV7143Unit,selectedV7143Unit,selectedV7147Affine,selectedV7147Affine,
    _root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex,u,v] at z
  exact z

theorem selectedV7193Single (z : X₀) : IsClosed ({z} : Set X₀) := by
  obtain ⟨k,p,u,e⟩ := selectedV7143Present (K := N₂) z
  have c := selectedV7167Image (K := N₂) p {u} isClosed_singleton
  rwa [Set.image_singleton,e] at c

def rays193 (z : X₀) (F : I → X₀) : Prop :=
  ∀ n (q : N₂ _⦋n⦌) (x : S₂ n), R₇ N₂ q x = z →
    ∃ a, (∀ i, x.val i ≠ 0 → a ≤ i) ∧ ∀ t, ray193 (K := N₂) q x a t = F t

theorem selectedV7193Select (q : N₂ _⦋m⦌) (z : X₀) (F : I → X₀)
    (h : rays193 z F) (H : Fin (m+1) → S₂ m → I → X₀)
    (c : ∀ a t, Continuous fun u => H a u t)
    (e : ∀ a (u : S₂ m), (∀ i, u.val i ≠ 0 → a ≤ i) →
      ∀ t, H a u t = ray193 (K := N₂) q u a t) :
    ∃ p : S₂ m → Fin (m+1), ∀ t (U : Set X₀), IsOpen U → F t ∈ U →
      ∀ᶠ y in 𝓝 z, ∀ u, R₇ N₂ q u = y → H (p u) u t ∈ U := by
  let L := fiber193 (K := N₂) q z
  by_cases l : L.Nonempty
  · choose v hv d using selectedV7193Nearest (K := N₂) q z l
    choose p b f using fun u => h m q (v u) (hv u)
    refine ⟨p,?_⟩
    intro t U o r
    let D := fun a => {w : S₂ m × S₂ m | w.2 ∈ L ∧
      (∀ x ∈ L, dist w.1 w.2 ≤ dist w.1 x) ∧ H a w.2 t = F t ∧ H a w.1 t ∉ U}
    have cl (a) : IsClosed (D a) := by
      have k : IsClosed {w : S₂ m × S₂ m | ∀ x ∈ L, dist w.1 w.2 ≤ dist w.1 x} := by
        simp only [Set.setOf_forall]
        exact isClosed_iInter fun _ => isClosed_iInter fun _ =>
          isClosed_le (continuous_fst.dist continuous_snd) (continuous_fst.dist continuous_const)
      exact ((selectedV7193Closed (K := N₂) q z).preimage continuous_snd).inter
        (k.inter (((selectedV7193Single (F t)).preimage ((c a t).comp continuous_snd)).inter
          (o.isClosed_compl.preimage ((c a t).comp continuous_fst))))
    let B := ⋃ a, Prod.fst '' D a
    have k : IsClosed B := isClosed_iUnion_of_finite fun a =>
      ((cl a).isCompact.image continuous_fst).isClosed
    have sub : L ⊆ Bᶜ := by
      intro u hu g
      obtain ⟨a,w,⟨_,j,s,n⟩,eq⟩ := Set.mem_iUnion.mp g
      have y := j w.1 (eq.symm ▸ hu)
      rw [dist_self] at y
      have eq' := dist_le_zero.mp y
      exact n (by rw [eq',s]; exact r)
    filter_upwards [selectedV7193Tube (K := N₂) q z _ k.isOpen_compl sub] with y hy u g
    by_contra bad
    exact hy u g (Set.mem_iUnion.mpr ⟨p u,(u,v u),⟨hv u,d u,
      (e _ _ (b u) t).trans (f u t),bad⟩,rfl⟩)
  refine ⟨fun _ => 0,?_⟩
  intro t U _ _
  have s : L ⊆ ∅ := fun u hu => False.elim (l ⟨u,hu⟩)
  filter_upwards [selectedV7193Tube (K := N₂) q z _ isOpen_empty s] with y hy u g
  exact False.elim (hy u g)

#print axioms selectedV7193Closed
#print axioms selectedV7193Nearest
#print axioms selectedV7193Tube
#print axioms selectedV7193Distance
#print axioms selectedV7193Support
#print axioms selectedV7193Unique
#print axioms selectedV7193Ray
#print axioms selectedV7193Cone
#print axioms selectedV7193Lift
#print axioms selectedV7193Single
#print axioms selectedV7193Select
end
end KUOS.Architecture.QiC60KanV7193
