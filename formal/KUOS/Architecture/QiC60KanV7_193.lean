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
  dsimp only at eq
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
    · exact False.elim ((not_le_of_gt (Fin.succ_pos _)) h)
    · exact max_le_max le_rfl (Fin.succ_le_succ_iff.mp h)⟩

def bump193 (a : Fin (m+1)) : ⦋m+1⦌ ⟶ ⦋m+1⦌ :=
  SimplexCategory.Hom.mk ⟨Fin.cases 0 (fun i => (max a i).succ),by
    intro i j h
    cases i using Fin.cases <;> cases j using Fin.cases
    · exact le_rfl
    · exact Fin.zero_le _
    · exact False.elim ((not_le_of_gt (Fin.succ_pos _)) h)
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
    · exact (w.property.1 _ _ (r.toOrderHom.monotone l)).trans (q.property.1 _ _ (s.toOrderHom.monotone l)).symm
    cases i using Fin.cases <;> cases j using Fin.cases
    · exact (w.property.1 0 0 le_rfl).trans (q.property.1 a a le_rfl).symm
    · rename_i j
      exact (b (max a j) _ (le_max_left a j) le_rfl).1
    · exact False.elim ((not_le_of_gt (Fin.succ_pos _)) l)
    · rename_i i j
      exact h (max a i) (max a j)
  funext i j k
  change w.val.2 (r i) (r j) (r k) = q.val.2 (s i) (s j) (s k)
  by_cases l : i < j ∧ j < k
  · cases i using Fin.cases <;> cases j using Fin.cases <;> cases k using Fin.cases
    all_goals try exact False.elim ((not_lt_of_ge (Fin.zero_le _)) l.1)
    all_goals try exact False.elim ((not_lt_of_ge (Fin.zero_le _)) l.2)
    · rename_i j k
      exact (b (max a j) (max a k) (le_max_left a j) (max_le_max le_rfl
        (Fin.succ_le_succ_iff.mp l.2.le))).2
    · rename_i i j k
      exact g (max a i) (max a j) (max a k)
  have d : j ≤ i ∨ k ≤ j := by omega
  exact (w.property.2.1 _ _ _ (d.imp (fun e => r.toOrderHom.monotone e)
    (fun e => r.toOrderHom.monotone e))).trans (q.property.2.1 _ _ _ (d.imp
    (fun e => s.toOrderHom.monotone e) (fun e => s.toOrderHom.monotone e))).symm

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
  dsimp only at z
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
    let D := fun a => setOf fun w : S₂ m × S₂ m => w.2 ∈ L ∧
      (∀ x ∈ L, dist w.1 w.2 ≤ dist w.1 x) ∧ H a w.2 t = F t ∧ H a w.1 t ∉ U
    have cl (a) : IsClosed (D a) := by
      have k : IsClosed (setOf fun w : S₂ m × S₂ m => ∀ x ∈ L, dist w.1 w.2 ≤ dist w.1 x) := by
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
      have y := j w.1 (show w.1 ∈ L by rw [eq]; exact hu)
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

abbrev Cell₃ := (Σ i : ℕ, (N₂) _⦋i⦌)

theorem selectedV7193Side (δ : Γ₈) (x : T₈) :
    ∃ (s : Finset Cell₃) (G : T₈ → I → X₀),
      (∀ t, ContinuousAt (fun y => G y t) x) ∧
      (∀ y ∈ b₉, ∀ t, G y t = o₀) ∧
      ∀ y ∉ b₉, ∃ (j : ↥s) (u : S₂ j.val.1),
        R₇ N₂ j.val.2 u = e₈ δ y ∧ ∀ t, ray193 (K := N₂) j.val.2 u 0 t = G y t := by
  let E := e₈ δ
  obtain ⟨F,h⟩ := selectedV7193Ray N₂ (E x)
  obtain ⟨s,cov⟩ := selectedV7166Finite N₂ (Set.range E) (isCompact_range E.continuous)
  choose j u _ eu using fun y => cov (E y) ⟨y,rfl⟩
  let d := fun i : ↥s => i.val.1
  let q := fun i : ↥s => i.val.2
  choose w hw z using fun (i : ↥s) (a : Fin (d i+1)) => selectedV7193Lift (q i) a
  let H := fun (i : ↥s) (a : Fin (d i+1)) (v : S₂ (d i)) =>
    ray193 (K := N₂) (w i a) (M₂ (shift193 (d i)) v) 0
  have cont (i : ↥s) (a : Fin (d i+1)) (t : I) : Continuous (fun v => H i a v t) := by
    have l : Continuous (fun v : S₂ (d i+1) => L₇ v (V₅ 0) t) := by
      apply Continuous.subtype_mk
      change Continuous (fun v : S₂ (d i+1) => (1-t.val) • v.val + t.val • (V₅ (0 : Fin (d i+1+1)) : S₂ (d i+1)).val)
      fun_prop
    exact (R₇ N₂ (w i a)).continuous.comp (l.comp (_root_.stdSimplex.continuous_map _))
  choose p r using fun i => selectedV7193Select (q i) (E x) F h (H i) (cont i) (z i)
  let J := Σ i : ↥s, Fin (d i+1)
  let W : J → Cell₃ := fun i => ⟨d i.1+1,w i.1 i.2⟩
  let G := fun y t => if y ∈ b₉ then o₀ else H (j y) (p (j y) (u y)) (u y) t
  refine ⟨Finset.univ.image W,G,?_,fun y hy t => if_pos hy,?_⟩
  · intro t
    have rim (l : x ∈ b₉) : o₀ = F t := by
      obtain ⟨a,_,k⟩ := h 1 (selectedV7124Base 1) (V₅ 0)
        ((selectedV7166Base 1 _).trans (selectedV7146Rim δ x l).symm)
      exact (selectedV7166Base 1 _).symm.trans (k t)
    have near : ∀ᶠ y in 𝓝 x, y ∈ b₉ → o₀ = F t := by
      by_cases l : x ∈ b₉
      · exact Eventually.of_forall fun _ _ => rim l
      have c : IsClosed b₉ :=
        ((isClosed_eq continuous_fst continuous_const).union
          (isClosed_eq continuous_fst continuous_const)).union
        ((isClosed_eq continuous_snd continuous_const).union
          (isClosed_eq continuous_snd continuous_const))
      exact eventually_of_mem (c.isOpen_compl.mem_nhds l) fun _ a b => (a b).elim
    have lim : ∀ U : Set X₀, IsOpen U → F t ∈ U → ∀ᶠ y in 𝓝 x, G y t ∈ U := by
      intro U o m
      have all := eventually_all.mpr (fun i => (E.continuous.tendsto x).eventually (r i t U o m))
      filter_upwards [all,near] with y a b
      unfold G
      split
      · rename_i hy
        rwa [b hy]
      exact a (j y) (u y) (eu y)
    have eq : G x t = F t := by
      by_contra l
      exact (lim _ (selectedV7193Single (G x t)).isOpen_compl
        (show F t ∉ ({G x t} : Set X₀) from Ne.symm l)).self_of_nhds rfl
    change Tendsto (fun y => G y t) (𝓝 x) (𝓝 (G x t))
    rw [eq]
    exact tendsto_nhds.mpr lim
  intro y hy
  let a := p (j y) (u y)
  let i : J := ⟨j y,a⟩
  refine ⟨⟨W i,Finset.mem_image.mpr ⟨i,Finset.mem_univ _,rfl⟩⟩,
    M₂ (shift193 (d (j y))) (u y),?_,fun t => (if_neg hy).symm⟩
  exact (selectedV7143Unit N₂ _ (w (j y) a) (u y)).symm.trans
    ((congrArg (fun k => R₇ N₂ k (u y)) (hw (j y) a)).trans (eu y))

theorem selectedV7193Move (q : N₂ _⦋m⦌) (w : N₂ _⦋n⦌) (f : ⦋m⦌ ⟶ ⦋n⦌)
    (h : (N₂).map f.op w = q) (u : S₂ m) :
    R₇ N₂ w (M₂ f u) = R₇ N₂ q u ∧
    ∀ t, R₇ N₂ w (L₇ (M₂ f u) (V₅ (f 0)) t) = ray193 (K := N₂) q u 0 t := by
  subst q
  refine ⟨(selectedV7143Unit N₂ f w u).symm,?_⟩
  intro t
  unfold ray193
  rw [selectedV7143Unit,selectedV7147Affine,_root_.stdSimplex.map_vertex]

theorem selectedV7193Point (δ ε : Γ₈) (x : T₈) :
    ∃ Q : Plan178 δ ε, ∀ t, ContinuousAt (slice179 Q Q.left t) x ∧
      ContinuousAt (slice179 Q Q.right t) x := by
  obtain ⟨s,F,c,b,h⟩ := selectedV7193Side δ x
  obtain ⟨r,G,d,a,k⟩ := selectedV7193Side ε x
  let J := ↥s × ↥r
  choose w f g hw hg e using fun i : J => selectedV7192Wedge i.1.val.2 i.2.val.2
  let W : J → Cell₃ := fun i => ⟨i.1.val.1+i.2.val.1+1,w i⟩
  let B : Cell₃ := ⟨1,selectedV7124Base 1⟩
  let S := insert B (Finset.univ.image W)
  let E := Fintype.equivFin ↥S
  let D := fun i => (E.symm i).val.1
  let q : ∀ i, N₂ _⦋D i⦌ := fun i => (E.symm i).val.2
  let A := fun (y : T₈) (j : Cell₃) (u v p : S₂ j.1) =>
    (R₇ N₂ j.2 u = e₈ δ y ∧ R₇ N₂ j.2 v = e₈ ε y) ∧
    (y ∈ b₉ → u = p ∧ v = p) ∧
    ∀ t, R₇ N₂ j.2 (L₇ u p t) = F y t ∧ R₇ N₂ j.2 (L₇ v p t) = G y t
  have cov (y : T₈) : ∃ (j : ↥S) (u v p : S₂ j.val.1), A y j.val u v p := by
    by_cases m : y ∈ b₉
    · refine ⟨⟨B,Finset.mem_insert_self _ _⟩,V₅ 0,V₅ 0,V₅ 0,⟨?_,?_⟩,fun _ => ⟨rfl,rfl⟩,?_⟩
      · exact (selectedV7166Base 1 _).trans (selectedV7146Rim δ y m).symm
      · exact (selectedV7166Base 1 _).trans (selectedV7146Rim ε y m).symm
      exact fun t => ⟨(selectedV7166Base 1 _).trans (b y m t).symm,
        (selectedV7166Base 1 _).trans (a y m t).symm⟩
    obtain ⟨i,u,l,z⟩ := h y m
    obtain ⟨j,v,o,t⟩ := k y m
    let p : J := (i,j)
    have mem : W p ∈ S := Finset.mem_insert_of_mem
      (Finset.mem_image.mpr ⟨p,Finset.mem_univ _,rfl⟩)
    obtain ⟨u₁,u₂⟩ := selectedV7193Move _ _ _ (hw p) u
    obtain ⟨v₁,v₂⟩ := selectedV7193Move _ _ _ (hg p) v
    rw [← e p] at v₂
    exact ⟨⟨W p,mem⟩,M₂ (f p) u,M₂ (g p) v,V₅ (f p 0),
      ⟨u₁.trans l,v₁.trans o⟩,fun n => (m n).elim,
      fun τ => ⟨(u₂ τ).trans (z τ),(v₂ τ).trans (t τ)⟩⟩
  have pick (y : T₈) : ∃ i, ∃ u v p : S₂ (D i), A y (E.symm i).val u v p := by
    obtain ⟨j,u,v,p,l⟩ := cov y
    obtain ⟨i,rfl⟩ := E.symm.surjective j
    exact ⟨i,u,v,p,l⟩
  choose I₁ u v p l using pick
  have aux (i) (y : T₈) : ∃ U V P : S₂ (D i), I₁ y = i → A y (E.symm i).val U V P := by
    by_cases z : I₁ y = i
    · subst i
      exact ⟨u y,v y,p y,fun _ => l y⟩
    exact ⟨V₅ 0,V₅ 0,V₅ 0,fun f₁ => (z f₁).elim⟩
  choose U V P₁ s₁ using aux
  let Q : Plan178 δ ε := ⟨_,D,q,I₁,U,V,P₁,fun i y z => (s₁ i y z).1,
    fun i y z => (s₁ i y z).2.1⟩
  refine ⟨Q,?_⟩
  intro t
  have L : slice179 Q Q.left t = fun y => F y t :=
    funext fun y => ((s₁ (I₁ y) y rfl).2.2 t).1
  have R : slice179 Q Q.right t = fun y => G y t :=
    funext fun y => ((s₁ (I₁ y) y rfl).2.2 t).2
  rw [L,R]
  exact ⟨c t,d t⟩

theorem selectedV7193Unblocked (δ ε : Γ₈) (x : T₈) : ¬ blocked192 δ ε x := by
  obtain ⟨Q,h⟩ := selectedV7193Point δ ε x
  exact fun b => b Q (fun t _ => h t)

def bad193 (Q : Plan178 δ ε) : Set T₈ := {y | ¬ compatible181 Q Set.univ y}

theorem selectedV7193Near (x : T₈) :
    x ∉ closure (bad193 P) ↔ ∀ᶠ y in 𝓝 x, stable179 P y := by
  rw [← Set.mem_compl_iff,← interior_compl,mem_interior_iff_mem_nhds]
  have h : (bad193 P)ᶜ = {y | stable179 P y} := by
    ext y
    exact not_not.trans (selectedV7192Limit P y).symm
  change (bad193 P)ᶜ ∈ 𝓝 x ↔ {y | stable179 P y} ∈ 𝓝 x
  rw [h]

theorem selectedV7193Conflict :
    ∃ A B : Plan178 (Path.refl z₀) (Path.refl z₀), ∃ x : T₈,
      x ∉ closure (bad193 A) ∧ x ∉ closure (bad193 B) ∧
      ∃ t ∈ times, obs181 A false t x ≠ obs181 B false t x := by
  obtain ⟨A,B,_,t,a,V,o,⟨x,h⟩,s⟩ := selectedV7187Conflict
  exact ⟨A,B,x,(selectedV7193Near A x).mpr
    (eventually_of_mem (o.mem_nhds h) fun y l => (s y l).1),
    (selectedV7193Near B x).mpr (eventually_of_mem (o.mem_nhds h) fun y l => (s y l).2.1),
    t,a,(s x h).2.2⟩

def regions193 (A : T₈ → Plan178 δ ε) (i : T₈) := (closure (bad193 (A i)))ᶜ

def agree193 (δ ε : Γ₈) : Prop :=
  ∃ A : T₈ → Plan178 δ ε, (∀ i, i ∈ regions193 A i) ∧
    ∀ i j x, x ∈ regions193 A i → x ∈ regions193 A j →
      ∀ b t, obs181 (A i) b t x = obs181 (A j) b t x

theorem selectedV7193Descent : agree193 δ ε ↔ local192 δ ε := by
  constructor
  · rintro ⟨A,h,e⟩
    refine ⟨A,regions193 A,fun _ => isClosed_closure.isOpen_compl,h,?_,?_⟩
    · exact fun i y l => (selectedV7192Limit _ _).mp
        (((selectedV7193Near (A i) y).mp l).self_of_nhds)
    exact fun i j b t _ => ⟨Set.univ,dense_univ,fun y _ u v _ => e i j y u v b t⟩
  intro h
  obtain ⟨Q,g⟩ := selectedV7192Exact.mp h
  exact ⟨fun _ => Q,fun i => (selectedV7193Near Q i).mpr
    (Eventually.of_forall ((selectedV7179Local Q).mp g)),fun _ _ _ _ _ _ _ => rfl⟩

def tracks193 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ → ∃ v w : Γ₈, track172 γ.symm v ∧
    track172 (sq172 γ).symm w ∧ agree193 (normalized173 v) (normalized173 w)

theorem selectedV7193Cover : tracks193 ↔ cover192 := by
  unfold tracks193 cover192
  simp only [selectedV7193Descent]

theorem selectedV7193Kernel (h : tracks193) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) ∧ Function.Bijective a₀ := by
  have k := selectedV7193Cover.mp h
  exact ⟨(selectedV7192Kernel k).2.1,(selectedV7192Kernel k).2.2,(selectedV7192Milnor k).2.1⟩

theorem selectedV7193Higher (K : SSet.{0}) {Z : SSet.{0}} (i : Z ⟶ Δ[n]) (g : Z ⟶ K)
    (F : Δ[n] ⟶ S₆ K) (e : i ≫ F = g ≫ U₆ K) (p : ∀ T, test176 K F T)
    (l : ∀ H : Δ[n] ⟶ S₆ K, i ≫ H = g ≫ U₆ K → H ≠ F → ∃ S, ¬ test176 K H S) :
    ∃! f : Δ[n] ⟶ K, i ≫ f = g :=
  (selectedV7192Higher K i g).mpr ⟨F,e,p,l⟩

theorem selectedV7193FiniteTests (K : SSet.{0}) {Z : SSet.{0}} (i : Z ⟶ Δ[n]) (g : Z ⟶ K)
    (F : Δ[n] ⟶ S₆ K) (e : i ≫ F = g ≫ U₆ K) (p : ∀ T, test176 K F T)
    (l : ∀ H : Δ[n] ⟶ S₆ K, i ≫ H = g ≫ U₆ K → H ≠ F → ∃ S, ¬ test176 K H S)
    (B : Finset (Δ[n] ⟶ S₆ K)) :
    (∃! f : Δ[n] ⟶ K, i ≫ f = g) ∧
      ∃ S, test176 K F S ∧ ∀ H ∈ B, i ≫ H = g ≫ U₆ K → test176 K H S → H = F := by
  refine ⟨selectedV7193Higher K i g F e p l,?_⟩
  have aux (H : Δ[n] ⟶ S₆ K) :
      ∃ S, i ≫ H = g ≫ U₆ K → H ≠ F → ¬ test176 K H S := by
    by_cases h : i ≫ H = g ≫ U₆ K ∧ H ≠ F
    · obtain ⟨S,s⟩ := l H h.1 h.2
      exact ⟨S,fun _ _ => s⟩
    exact ⟨∅,fun a b => (h ⟨a,b⟩).elim⟩
  choose S r using aux
  refine ⟨B.biUnion S,p _,?_⟩
  rintro H h a ⟨q,b⟩
  by_contra d
  exact r H a d ⟨q,fun t m => b t (Finset.mem_biUnion.mpr ⟨H,h,m⟩)⟩

theorem selectedV7193Finite (δ ε : Γ₈) (F : Finset T₈) :
    ∃ Q : Plan178 δ ε, ∀ x ∈ F, stable179 Q x := by
  obtain ⟨R,_⟩ := selectedV7178Plan δ ε (fun _ => 0)
  obtain ⟨Q,h,_,_⟩ := selectedV7191Generate R F (fun x _ => by
    obtain ⟨B,b⟩ := selectedV7193Point δ ε x
    exact ⟨B,fun t _ => b t⟩) Set.univ isOpen_univ (fun _ _ => Set.mem_univ _)
  exact ⟨Q,h⟩

theorem selectedV7193Stop (δ ε : Γ₈) (F : Finset T₈) :
    ∃ T : Plan178 δ ε → Plan178 δ ε,
      (∀ Q, (missed191 F Q).Nonempty → missed191 F (T Q) ⊂ missed191 F Q) ∧
      NoTrap T {Q | missed191 F Q = ∅} ∧
      ∀ Q, ∃ k ≤ (missed191 F Q).card, missed191 F (T^[k] Q) = ∅ :=
  selectedV7192Stop F (fun x _ => selectedV7193Unblocked δ ε x)

theorem selectedV7193NoGo :
    (∀ F : Finset T₈, ∃ Q : Plan178 (w₀ 0) (w₀ 1), ∀ x ∈ F, stable179 Q x) ∧
      ¬ local192 (w₀ 0) (w₀ 1) := by
  refine ⟨selectedV7193Finite _ _,?_⟩
  intro h
  obtain ⟨Q,g⟩ := selectedV7192Exact.mp h
  apply selectedV7178Conflict Q _ g
  intro e
  rw [selectedV7171Sphere,selectedV7171Sphere] at e
  have k := congrArg d₈ e
  rw [selectedV7138Retract,selectedV7138Retract] at k
  exact zero_ne_one k

theorem selectedV7193Compact (δ ε : Γ₈) [TopologicalSpace (Plan178 δ ε)]
    [CompactSpace (Plan178 δ ε)] (c : ∀ x, IsClosed (setOf fun Q : Plan178 δ ε => stable179 Q x)) :
    local192 δ ε := by
  by_contra h
  let U := fun x => (setOf fun Q : Plan178 δ ε => stable179 Q x)ᶜ
  have cover : (Set.univ : Set (Plan178 δ ε)) ⊆ ⋃ x, U x := by
    intro Q _
    obtain ⟨x,t⟩ := not_forall.mp (fun p => h (selectedV7192Exact.mpr
      ⟨Q,(selectedV7179Local Q).mpr p⟩))
    exact Set.mem_iUnion.mpr ⟨x,t⟩
  obtain ⟨s,t⟩ := isCompact_univ.elim_finite_subcover U (fun i => (c i).isOpen_compl) cover
  obtain ⟨Q,l⟩ := selectedV7193Finite δ ε s
  obtain ⟨i,k⟩ := Set.mem_iUnion.mp (t (Set.mem_univ Q))
  obtain ⟨hi,w⟩ := Set.mem_iUnion.mp k
  exact w (l i hi)

theorem selectedV7193Germs (A : T₈ → Plan178 δ ε)
    (s : ∀ x, stable179 (A x) x)
    (h : ∀ x, ∀ᶠ y in 𝓝 x, ∀ b t, obs181 (A x) b t y = obs181 (A y) b t y) :
    local192 δ ε := by
  let D := fun x => {y | ∀ b t, obs181 (A x) b t y = obs181 (A y) b t y}
  let U := fun x => interior (D x)
  have m (x) : x ∈ U x := mem_interior_iff_mem_nhds.mpr (h x)
  have eq (i y) (p : y ∈ U i) : ∀ b t, obs181 (A i) b t y = obs181 (A y) b t y :=
    interior_subset (s := D i) p
  refine ⟨A,U,fun _ => isOpen_interior,m,?_,?_⟩
  · intro i y p
    apply (selectedV7192Limit _ _).mp
    refine selectedV7191Germ (A i) (A y) y ?_ (s y)
    filter_upwards [isOpen_interior.mem_nhds p,h y] with z r l b t
    exact (eq i z r b t).trans (l b t).symm
  exact fun i j b t _ => ⟨Set.univ,dense_univ,fun y _ u v _ =>
    (eq i y u b t).trans (eq j y v b t).symm⟩

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7193Milnor (y : G₀) :
    (∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s) ∨
    ∃ γ v w : Γ₈, C₉ γ = defect183 y ∧ SelectedV7139Closed γ ∧
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      ∀ F : Finset T₈, ∀ D : Set T₈, Dense D → b₉ ⊆ D →
        ∃ (Q B : Plan178 (normalized173 v) (normalized173 w)) (x : T₈),
          x ∉ F ∧ (∀ z ∈ F, stable179 Q z) ∧ ¬ stable179 Q x ∧
          (∀ z ∈ insert x F, stable179 B z) ∧
          ∀ R : Plan178 (normalized173 v) (normalized173 w), stable179 R x → ¬ matches181 Q D R := by
  by_cases e : defect183 y = 0
  · exact Or.inl ((selectedV7183Milnor y).mpr e)
  obtain ⟨γ,t⟩ := selectedV7159Onto (defect183 y)
  have c := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mp
    (by rw [t,selectedV7183Zero])
  obtain ⟨v,l⟩ := selectedV7172Exists γ.symm
  obtain ⟨w,r⟩ := selectedV7172Exists (sq172 γ).symm
  refine Or.inr ⟨γ,v,w,t,c,l,r,?_⟩
  intro F D d k
  obtain ⟨Q,h⟩ := selectedV7193Finite (normalized173 v) (normalized173 w) F
  obtain ⟨x,_,b⟩ := selectedV7181Persistent (fun a => e (t.symm.trans a)) l r Q D d k
  have n := b Q (fun _ _ _ _ _ => rfl)
  obtain ⟨B,g⟩ := selectedV7193Finite (normalized173 v) (normalized173 w) (insert x F)
  exact ⟨Q,B,x,fun m => n (h x m),h,n,g,fun R s a => b R a s⟩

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
#print axioms selectedV7193Side
#print axioms selectedV7193Move
#print axioms selectedV7193Point
#print axioms selectedV7193Unblocked
#print axioms selectedV7193Near
#print axioms selectedV7193Conflict
#print axioms selectedV7193Descent
#print axioms selectedV7193Cover
#print axioms selectedV7193Kernel
#print axioms selectedV7193Higher
#print axioms selectedV7193FiniteTests
#print axioms selectedV7193Finite
#print axioms selectedV7193Stop
#print axioms selectedV7193NoGo
#print axioms selectedV7193Compact
#print axioms selectedV7193Germs
#print axioms selectedV7193Milnor
end
end KUOS.Architecture.QiC60KanV7193
