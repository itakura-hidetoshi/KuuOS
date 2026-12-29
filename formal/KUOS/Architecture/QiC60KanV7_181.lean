import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_180
import KUOS.Architecture.DependentOriginationEtaV139

/-! Dense traces and simultaneous repair of both interpolation legs.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7181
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
open scoped Classical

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

section Orbits
variable {q : N₂ _⦋m⦌} {p : (N₂).nonDegenerate n} {x : S₂ m}
local notation "Occ" => SelectedV7158Occurrence (K := N₂) q p x

theorem selectedV7181Mass :
    ∃ T : Finset ℝ, ∀ s : Equiv.Perm Occ,
      sym179 s ↔ s ∈ selectedV7159Incidence (K := N₂) q p x ∧
        ∀ a i, ∀ t ∈ T, potential178 (s a) i t = potential178 a i t := by
  letI : Finite Occ := by
    apply Finite.of_injective (fun a : Occ => fun i : Fin (n+1) => (a.val i : Fin (m+1)))
    intro a b e
    apply Subtype.ext
    apply ConcreteCategory.hom_ext
    exact congrFun e
  obtain ⟨T,h⟩ := selectedV7173Sample (fun z : (Occ × Occ) × Fin (n+1) =>
    fun t : ℝ => potential178 z.1.1 z.2 t = potential178 z.1.2 z.2 t)
  refine ⟨T,fun s => ?_⟩
  rw [selectedV7179Threshold]
  exact ⟨fun b => ⟨b.1,fun a i t _ => b.2 a i t⟩,
    fun b => ⟨b.1,fun a i => h ((s a,a),i) (b.2 a i)⟩⟩

theorem selectedV7181Shared (s : Equiv.Perm Occ) (h : sym179 s) (a : Occ) :
    (∀ i, shared177 (s a) i ↔ shared177 a i) ∧
    (∀ i, mass178 (s a) i = mass178 a i) ∧
    ∀ b, diff176 weight177 a b = diff176 weight177 (s a) (s b) := by
  refine ⟨selectedV7177Shared s h.1 a,h.2 a,?_⟩
  intro b
  unfold diff176
  rw [selectedV7177Invariant s h.1 a,selectedV7177Invariant s h.1 b]
end Orbits

section Repair
variable {δ ε : Γ₈} (P : Plan178 δ ε) (D : Set T₈)
local notation "Triple" => (fun j => S₂ (P.dim j) × S₂ (P.dim j) × S₂ (P.dim j))
local notation "times" => ({α₈,β₈} : Set I)

def data181 (j : Fin P.size) (x : T₈) : Triple j :=
  (P.left j x,P.right j x,P.pivot j x)

def raw181 (j : Fin P.size) : Set (T₈ × Triple j) :=
  {z | z.1 ∈ D ∧ P.idx z.1 = j ∧ z.2 = data181 P j z.1}

def value181 (j : Fin P.size) (b : Bool) (t : I) (u : Triple j) :=
  L₇ (if b then u.1 else u.2.1) u.2.2 t

def obs181 (b : Bool) (t : I) (x : T₈) :=
  R₇ N₂ (P.cell (P.idx x)) (value181 P (P.idx x) b t (data181 P (P.idx x) x))

theorem selectedV7181Stable (x : T₈) :
    stable179 P x ↔ ∀ b, ∀ t ∈ times, ContinuousAt (obs181 P b t) x := by
  constructor
  · intro h b t e
    cases b
    · exact (h t e).2
    exact (h t e).1
  exact fun h t e => ⟨h true t e,h false t e⟩

theorem selectedV7181Value (j : Fin P.size) (b : Bool) (t : I) :
    Continuous (value181 P j b t) := by
  cases b <;> apply Continuous.subtype_mk
  · change Continuous (fun u : Triple j => (1-t.val) • u.2.1.val + t.val • u.2.2.val)
    fun_prop
  change Continuous (fun u : Triple j => (1-t.val) • u.1.val + t.val • u.2.2.val)
  fun_prop

theorem selectedV7181Cover (d : Dense D) (x : T₈) :
    ∃ j u, (x,u) ∈ closure (raw181 P D j) := by
  let S := ⋃ j, Prod.fst '' closure (raw181 P D j)
  have c : IsClosed S := isClosed_iUnion_of_finite fun j =>
    ((isClosed_closure (s := raw181 P D j)).isCompact.image continuous_fst).isClosed
  have l : D ⊆ S := fun y e => Set.mem_iUnion.mpr
    ⟨P.idx y,⟨y,data181 P (P.idx y) y⟩,subset_closure ⟨e,rfl,rfl⟩,rfl⟩
  obtain ⟨j,⟨y,u⟩,h,e⟩ := Set.mem_iUnion.mp (closure_minimal l c (d x))
  change y = x at e
  subst y
  exact ⟨j,u,h⟩

theorem selectedV7181Ends (j : Fin P.size) (x : T₈) (u : Triple j)
    (h : (x,u) ∈ closure (raw181 P D j)) :
    R₇ N₂ (P.cell j) u.1 = e₈ δ x ∧ R₇ N₂ (P.cell j) u.2.1 = e₈ ε x := by
  have l := (selectedV7167Graph (K := N₂) (e₈ δ) (P.cell j)).preimage
    (show Continuous (fun z : T₈ × Triple j => (z.1,z.2.1)) by fun_prop)
  have r := (selectedV7167Graph (K := N₂) (e₈ ε) (P.cell j)).preimage
    (show Continuous (fun z : T₈ × Triple j => (z.1,z.2.2.1)) by fun_prop)
  refine closure_minimal ?_ (l.inter r) h
  rintro ⟨y,v⟩ ⟨_,e,hv⟩
  change v = data181 P j y at hv
  subst v
  exact P.ends j y e

def matches181 (Q : Plan178 δ ε) : Prop :=
  ∀ y ∈ D, ∀ b, ∀ t ∈ times, obs181 P b t y = obs181 Q b t y

def inside181 (Q : Plan178 δ ε) : Prop :=
  ∀ x, ∃ j u, (x,u) ∈ closure (raw181 P D j) ∧
    ∀ b t, obs181 Q b t x = R₇ N₂ (P.cell j) (value181 P j b t u)

theorem selectedV7181Generate (d : Dense D) (r : b₉ ⊆ D) :
    ∃ Q, matches181 P D Q ∧ inside181 P D Q := by
  have pick (x : T₈) : ∃ j u, (x,u) ∈ closure (raw181 P D j) ∧
      (x ∈ D → P.idx x = j ∧ u = data181 P j x) := by
    by_cases h : x ∈ D
    · exact ⟨P.idx x,data181 P _ x,subset_closure ⟨h,rfl,rfl⟩,fun _ => ⟨rfl,rfl⟩⟩
    obtain ⟨j,u,e⟩ := selectedV7181Cover P D d x
    exact ⟨j,u,e,fun z => False.elim (h z)⟩
  choose J U H using pick
  let V (j : Fin P.size) (x : T₈) : Triple j :=
    if e : J x = j then e ▸ U x else data181 P j x
  have same (x : T₈) : V (J x) x = U x := by
    unfold V
    rw [dif_pos rfl]
  let Q : Plan178 δ ε := ⟨P.size,P.dim,P.cell,J,fun j x => (V j x).1,
    fun j x => (V j x).2.1,fun j x => (V j x).2.2,by
      intro j x e
      subst j
      change R₇ N₂ (P.cell (J x)) (V (J x) x).1 = e₈ δ x ∧
        R₇ N₂ (P.cell (J x)) (V (J x) x).2.1 = e₈ ε x
      rw [same]
      exact selectedV7181Ends P D _ _ _ (H x).1,by
      intro j x e h
      subst j
      obtain ⟨a,b⟩ := (H x).2 (r h)
      change (V (J x) x).1 = (V (J x) x).2.2 ∧ (V (J x) x).2.1 = (V (J x) x).2.2
      rw [same,b]
      exact P.rim _ x a h⟩
  have k (x : T₈) (b : Bool) (t : I) :
      obs181 Q b t x = R₇ N₂ (P.cell (J x)) (value181 P (J x) b t (U x)) := by
    change R₇ N₂ (P.cell (J x)) (value181 P (J x) b t (V (J x) x)) = _
    rw [same]
  refine ⟨Q,?_,fun x => ⟨J x,U x,(H x).1,k x⟩⟩
  intro x h b t _
  obtain ⟨e,f⟩ := (H x).2 h
  rw [k,f,← e]
  rfl

theorem selectedV7181Limit {Q : Plan178 δ ε} (h : matches181 P D Q)
    {x : T₈} (s : stable179 Q x) (j : Fin P.size) (u : Triple j)
    (l : (x,u) ∈ closure (raw181 P D j)) (b : Bool) (t : I) (a : t ∈ times) :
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
  have p : (f ⁻¹' ((R₇ N₂ (P.cell j)) '' S)ᶜ) ×ˢ S ∈ 𝓝 (x,g u) := by
    rw [nhds_prod_eq]
    exact Filter.prod_mem_prod y k
  obtain ⟨_,⟨hy,hs⟩,⟨v,r⟩,⟨d,e,hr⟩,rfl⟩ := mem_closure_iff_nhds.mp m _ p
  change r = data181 P j v at hr
  subst r
  apply hy
  refine ⟨_,hs,?_⟩
  change R₇ N₂ (P.cell j) (value181 P j b t (data181 P j v)) = obs181 Q b t v
  change P.idx v = j at e
  subst j
  exact h v d b t a

def compatible181 (x : T₈) : Prop :=
  ∀ i j u v, (x,u) ∈ closure (raw181 P D i) → (x,v) ∈ closure (raw181 P D j) →
    ∀ b, ∀ t ∈ times,
      R₇ N₂ (P.cell i) (value181 P i b t u) = R₇ N₂ (P.cell j) (value181 P j b t v)

theorem selectedV7181Necessary {Q : Plan178 δ ε} (h : matches181 P D Q)
    {x : T₈} (s : stable179 Q x) : compatible181 P D x := by
  intro i j u v l r b t a
  exact (selectedV7181Limit P D h s i u l b t a).trans
    (selectedV7181Limit P D h s j v r b t a).symm

theorem selectedV7181Sufficient {Q : Plan178 δ ε} (h : inside181 P D Q)
    {x : T₈} (s : compatible181 P D x) : stable179 Q x := by
  apply (selectedV7181Stable Q x).mpr
  intro b t a
  unfold ContinuousAt
  rw [Filter.tendsto_def]
  intro W hw
  obtain ⟨O,l,o,m⟩ := mem_nhds_iff.mp hw
  let F (j : Fin P.size) (z : T₈ × Triple j) :=
    R₇ N₂ (P.cell j) (value181 P j b t z.2)
  let B (j : Fin P.size) := closure (raw181 P D j) ∩ (F j ⁻¹' Oᶜ)
  have cl (j : Fin P.size) : IsClosed (B j) :=
    isClosed_closure.inter (o.isClosed_compl.preimage
      ((R₇ N₂ (P.cell j)).continuous.comp ((selectedV7181Value P j b t).comp continuous_snd)))
  have k : IsClosed (⋃ j, Prod.fst '' B j) :=
    isClosed_iUnion_of_finite fun j => ((cl j).isCompact.image continuous_fst).isClosed
  have n : x ∈ (⋃ j, Prod.fst '' B j)ᶜ := by
    intro r
    obtain ⟨j,⟨y,v⟩,⟨e,f⟩,g⟩ := Set.mem_iUnion.mp r
    change y = x at g
    subst y
    obtain ⟨i,u,d,p⟩ := h x
    apply f
    change R₇ N₂ (P.cell j) (value181 P j b t v) ∈ O
    rw [← s i j u v d e b t a,← p b t]
    exact m
  refine Filter.mem_of_superset (k.isOpen_compl.mem_nhds n) ?_
  intro y hy
  apply l
  by_contra r
  obtain ⟨j,v,e,f⟩ := h y
  apply hy
  refine Set.mem_iUnion.mpr ⟨j,⟨y,v⟩,⟨e,?_⟩,rfl⟩
  change R₇ N₂ (P.cell j) (value181 P j b t v) ∉ O
  rw [← f b t]
  exact r

theorem selectedV7181Optimal (d : Dense D) (r : b₉ ⊆ D) :
    ∃ Q, matches181 P D Q ∧ inside181 P D Q ∧
      (∀ x, stable179 Q x ↔ compatible181 P D x) ∧
      ∀ R, matches181 P D R → ∀ x, stable179 R x → stable179 Q x := by
  obtain ⟨Q,h,k⟩ := selectedV7181Generate P D d r
  exact ⟨Q,h,k,fun _ => ⟨selectedV7181Necessary P D h,selectedV7181Sufficient P D k⟩,
    fun _ a _ e => selectedV7181Sufficient P D k (selectedV7181Necessary P D a e)⟩

theorem selectedV7181Unique {Q R : Plan178 δ ε}
    (h : inside181 P D Q) (k : matches181 P D R) {x : T₈} (s : stable179 R x) :
    ∀ b, ∀ t ∈ times, obs181 Q b t x = obs181 R b t x := by
  obtain ⟨j,u,e,f⟩ := h x
  exact fun b t a => (f b t).trans (selectedV7181Limit P D k s j u e b t a)

def expand181 (Q : Plan178 δ ε) (w : Fin 1 → Bool) := if w 0 then Q else P

theorem selectedV7181Move {Q : Plan178 δ ε} (h : ∀ x, stable179 P x → stable179 Q x)
    {x : T₈} (bad : ¬ stable179 P x) (ok : stable179 Q x) :
    moves180 (expand181 P Q) (fun _ => false) := by
  refine ⟨x,fun _ => true,bad,ok,?_⟩
  intro y a i _ e
  have l : need179 (expand181 P Q) y ⊆ ∅ := by
    apply (selectedV7179Least _ _ _).mp
    have all (w : Fin 1 → Bool) : stable179 (expand181 P Q w) y := by
      unfold expand181
      split
      · exact h y a
      exact a
    exact fun u v _ => ⟨fun _ => all v,fun _ => all u⟩
  exact False.elim (Finset.notMem_empty i (l e))

theorem selectedV7181Progress {Q : Plan178 δ ε} (g : good178 Q) :
    ∀ u, ¬ good178 (expand181 P Q u) → moves180 (expand181 P Q) u := by
  intro u e
  have z : u 0 = false := by
    cases k : u 0
    · rfl
    exact False.elim (e (by simpa only [expand181,k,if_true] using g))
  have f : u = fun _ => false := funext fun i => by rw [Subsingleton.elim i 0,z]
  rw [f] at e ⊢
  have b : ¬ good178 P := e
  obtain ⟨x,bad⟩ := not_forall.mp (mt (selectedV7179Local P).mpr b)
  exact selectedV7181Move P (fun y _ => (selectedV7179Local Q).mp g y) bad
    ((selectedV7179Local Q).mp g x)

end Repair

theorem selectedV7181Puncture (x : T₈) (e : x ∉ b₉) : Dense ({x}ᶜ : Set T₈) := by
  have l : ((0,0) : T₈) ≠ x := by
    intro h
    apply e
    rw [← h]
    exact Or.inl (Or.inl rfl)
  have c : ∀ y : T₈, y ∈ ({x} : Set T₈) ∨ y ∈ closure ({x}ᶜ : Set T₈) := by
    intro y
    by_cases h : y = x
    · exact Or.inl h
    exact Or.inr (subset_closure h)
  obtain ⟨y,_,b,h⟩ := isPreconnected_closed_iff.mp
    (isPreconnected_univ : _root_.IsPreconnected (Set.univ : Set T₈))
    {x} (closure ({x}ᶜ : Set T₈)) isClosed_singleton isClosed_closure
    (fun i _ => c i) ⟨x,Set.mem_univ _,rfl⟩ ⟨(0,0),Set.mem_univ _,subset_closure l⟩
  change y = x at b
  subst y
  intro z
  exact (c z).elim (fun k => (show z = x from k).symm ▸ h) id

theorem selectedV7181Spike :
    ∃ (δ : Γ₈) (P Q : Plan178 δ δ) (x : T₈),
      ¬ pairs178 P.dim P.cell (graph178 P P.left) ∧
      ¬ pairs178 P.dim P.cell (graph178 P P.right) ∧
      matches181 P {x}ᶜ Q ∧ inside181 P {x}ᶜ Q ∧ good178 Q ∧
      moves180 (expand181 P Q) (fun _ => false) := by
  obtain ⟨δ,P,R,x,e,l,r,g,h,_⟩ := selectedV7179Spike
  obtain ⟨Q,a,b,_,m⟩ := selectedV7181Optimal P {x}ᶜ (selectedV7181Puncture x e)
    (fun y k z => e ((show y = x from z) ▸ k))
  have matchR : matches181 P {x}ᶜ R := by
    intro y k i t _
    cases i
    · exact (h y k t).2
    exact (h y k t).1
  have ok := (selectedV7179Local Q).mpr (fun y => m R matchR y ((selectedV7179Local R).mp g y))
  exact ⟨δ,P,Q,x,l,r,a,b,ok,selectedV7181Progress P ok _ (fun k => l k.1)⟩

def traces181 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (P : Plan178 (normalized173 v) (normalized173 w)) (D : Set T₈),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      Dense D ∧ b₉ ⊆ D ∧ ∀ x, compatible181 P D x

theorem selectedV7181Raw (γ : Γ₈) :
    ∃ (v w : Γ₈) (P : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      ∀ D : Set T₈, Dense D → b₉ ⊆ D →
        ∃ Q, matches181 P D Q ∧ inside181 P D Q ∧
          (∀ x, stable179 Q x ↔ compatible181 P D x) ∧
          (good178 Q ∨ ∃ x, ¬ compatible181 P D x) := by
  obtain ⟨v,l⟩ := selectedV7172Exists γ.symm
  obtain ⟨w,r⟩ := selectedV7172Exists (sq172 γ).symm
  obtain ⟨P,_⟩ := selectedV7178Plan (normalized173 v) (normalized173 w) (fun _ => α₈)
  refine ⟨v,w,P,l,r,?_⟩
  intro D d e
  obtain ⟨Q,h,k,a,_⟩ := selectedV7181Optimal P D d e
  refine ⟨Q,h,k,a,?_⟩
  by_cases g : good178 Q
  · exact Or.inl g
  obtain ⟨x,t⟩ := not_forall.mp (mt (selectedV7179Local Q).mpr g)
  exact Or.inr ⟨x,mt (a x).mpr t⟩

theorem selectedV7181Equivalence : traces181 ↔ progress180 := by
  constructor
  · intro h γ c
    obtain ⟨v,w,P,D,l,r,d,e,b⟩ := h γ c
    obtain ⟨Q,_,_,a,_⟩ := selectedV7181Optimal P D d e
    exact ⟨v,w,1,expand181 P Q,l,r,selectedV7181Progress P
      ((selectedV7179Local Q).mpr (fun x => (a x).mpr (b x)))⟩
  intro h γ c
  obtain ⟨v,w,P,l,r,b⟩ := selectedV7180Tracks h γ c
  exact ⟨v,w,P,Set.univ,l,r,dense_univ,Set.subset_univ _,fun x =>
    selectedV7181Necessary P _ (Q := P) (fun _ _ _ _ _ => rfl) ((selectedV7179Local P).mp b x)⟩

theorem selectedV7181Kernel (h : traces181) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) :=
  selectedV7180Kernel (selectedV7181Equivalence.mp h)

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7181Milnor (y : G₀) :
    (∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s) ↔ a₀ (d₈ y) = y := by
  constructor
  · intro h
    exact (selectedV7177Image y).mp h.exists
  intro h
  refine ⟨rep177 (d₈ y),⟨(selectedV7177Pass _).1.trans h,(selectedV7177Pass _).2⟩,?_⟩
  rintro f ⟨e,k⟩
  rw [← e]
  exact (selectedV7177Classify f).mp k

theorem selectedV7181Standard (h : traces181) :
    (∀ γ : Γ₈, γ.Homotopic (w₀ (d₈ (C₉ γ)))) ∧ Function.Bijective a₀ ∧
      ∀ y : G₀, ∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s := by
  obtain ⟨a,b⟩ := selectedV7180Standard (selectedV7181Equivalence.mp h)
  refine ⟨a,b,fun y => (selectedV7181Milnor y).mpr ?_⟩
  obtain ⟨z,rfl⟩ := b.2 y
  rw [selectedV7138Retract]

theorem selectedV7181Spine {D : Type} [Finite D] (label : P₂ → D) :
    ¬ Function.Injective (fun f : P₂ =>
      (label f,stdSimplex.δ (0 : Fin 3) ≫ f.map,stdSimplex.δ (2 : Fin 3) ≫ f.map)) := by
  intro h
  have inj : Function.Injective (fun z : ℤ => label (rep177 z)) := by
    intro z w e
    apply selectedV7177Separate
    exact h (Prod.ext e (Prod.ext (selectedV7177Boundary z w 0) (selectedV7177Boundary z w 2)))
  letI : Fintype D := Fintype.ofFinite D
  have l := Fintype.card_le_of_injective
    (fun i : Fin (Fintype.card D + 1) => label (rep177 (i.val : ℤ)))
    (fun i j e => Fin.ext (Int.ofNat_inj.mp (inj e)))
  rw [Fintype.card_fin] at l
  omega

theorem selectedV7181Persistent {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (P : Plan178 (normalized173 v) (normalized173 w)) (D : Set T₈)
    (d : Dense D) (k : b₉ ⊆ D) :
    ∃ x, ¬ compatible181 P D x ∧
      ∀ Q, matches181 P D Q → ¬ stable179 Q x := by
  obtain ⟨Q,_,_,a,_⟩ := selectedV7181Optimal P D d k
  have bad : ¬ good178 Q := by
    intro h
    have c := selectedV7177Meet (selectedV7178Bridge Q h)
    rw [selectedV7172Class l,selectedV7172Class r,selectedV7173Reverse,selectedV7173Reverse] at c
    have f := neg_injective (add_right_cancel c)
    unfold sq172 at f
    rw [selectedV7159Add] at f
    apply e
    exact add_left_cancel (show C₉ γ + C₉ γ = C₉ γ + 0 from f.symm.trans (add_zero _).symm)
  obtain ⟨x,t⟩ := not_forall.mp (mt (selectedV7179Local Q).mpr bad)
  have b := mt (a x).mpr t
  exact ⟨x,b,fun _ j s => b (selectedV7181Necessary P D j s)⟩

#print axioms selectedV7181Mass
#print axioms selectedV7181Shared
#print axioms selectedV7181Stable
#print axioms selectedV7181Value
#print axioms selectedV7181Cover
#print axioms selectedV7181Ends
#print axioms selectedV7181Generate
#print axioms selectedV7181Limit
#print axioms selectedV7181Necessary
#print axioms selectedV7181Sufficient
#print axioms selectedV7181Optimal
#print axioms selectedV7181Unique
#print axioms selectedV7181Move
#print axioms selectedV7181Progress
#print axioms selectedV7181Puncture
#print axioms selectedV7181Spike
#print axioms selectedV7181Raw
#print axioms selectedV7181Equivalence
#print axioms selectedV7181Kernel
#print axioms selectedV7181Milnor
#print axioms selectedV7181Standard
#print axioms selectedV7181Spine
#print axioms selectedV7181Persistent
end
end KUOS.Architecture.QiC60KanV7181
