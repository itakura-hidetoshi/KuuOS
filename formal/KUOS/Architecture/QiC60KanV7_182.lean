import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_181
import KUOS.Architecture.DependentOriginationEtaV139

/-! Generic two-sided stability and the residual collision locus.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7182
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


def split182 (S : Set T₈) : Prop :=
  ∀ W : Set T₈, IsOpen W → W.Nonempty →
    ∃ V : Set T₈, IsOpen V ∧ V.Nonempty ∧ V ⊆ W ∧ (V ⊆ S ∨ V ⊆ Sᶜ)

theorem selectedV7182Open {S : Set T₈} (h : IsOpen S) : split182 S := by
  intro W w e
  by_cases a : (W ∩ S).Nonempty
  · exact ⟨_,w.inter h,a,Set.inter_subset_left,Or.inl Set.inter_subset_right⟩
  exact ⟨W,w,e,fun _ b => b,Or.inr (fun x b c => a ⟨x,b,c⟩)⟩

theorem selectedV7182Closed {S : Set T₈} (h : IsClosed S) : split182 S := by
  intro W w e
  obtain ⟨V,o,a,b,c⟩ := selectedV7182Open h.isOpen_compl W w e
  rw [compl_compl] at c
  exact ⟨V,o,a,b,c.symm⟩

theorem selectedV7182Inter {S T : Set T₈} (h : split182 S) (k : split182 T) :
    split182 (S ∩ T) := by
  intro W w e
  obtain ⟨V,o,a,b,c⟩ := h W w e
  obtain ⟨U,u,i,j,l⟩ := k V o a
  refine ⟨U,u,i,fun _ f => b (j f),?_⟩
  rcases c with p|p
  · rcases l with q|q
    · exact Or.inl (fun _ f => ⟨p (j f),q f⟩)
    exact Or.inr (fun _ f g => q f g.2)
  exact Or.inr (fun _ f g => p (j f) g.1)

theorem selectedV7182Finite {J : Type} (S : J → Set T₈) (h : ∀ j, split182 (S j))
    (s : Finset J) (W : Set T₈) (w : IsOpen W) (e : W.Nonempty) :
    ∃ V : Set T₈, IsOpen V ∧ V.Nonempty ∧ V ⊆ W ∧
      ∀ j ∈ s, V ⊆ S j ∨ V ⊆ (S j)ᶜ := by
  induction s using Finset.induction_on with
  | empty => exact ⟨W,w,e,fun _ a => a,fun j b => False.elim (Finset.notMem_empty j b)⟩
  | @insert j s _ ih =>
    obtain ⟨U,u,a,b,c⟩ := ih
    obtain ⟨V,o,i,d,f⟩ := h j U u a
    refine ⟨V,o,i,fun _ l => b (d l),?_⟩
    intro k g
    rcases Finset.mem_insert.mp g with rfl|r
    · exact f
    exact (c k r).imp (fun t _ l => t (d l)) (fun t _ l => t (d l))

theorem selectedV7182Factor (q : N₂ _⦋m⦌) :
    ∃ (k : ℕ) (p : (N₂).nonDegenerate k), ∀ u : S₂ m, u ∉ R₂ m →
      ∃ v : S₂ k, v ∉ R₂ k ∧ R₇ N₂ p.val v = R₇ N₂ q u := by
  obtain ⟨k,f,hf,p,w⟩ := (N₂).exists_nonDegenerate q
  obtain ⟨⟨s,a⟩⟩ := isSplitEpi_of_epi f
  refine ⟨k,p,?_⟩
  intro u l
  refine ⟨M₂ f u,?_,?_⟩
  · apply (selectedV7153Interior p _).mp
    rw [← selectedV7145Pull,← w]
    refine ⟨s,?_,fun i e => l ⟨s i,e⟩⟩
    rw [w,← comp_apply,← (N₂).map_comp,← op_comp,a,op_id,(N₂).map_id]
    rfl
  rw [w,selectedV7143Unit]

theorem selectedV7182Chart (F : C(T₈,X₀)) (p : (N₂).nonDegenerate m) :
    ∃ (S : Set T₈) (u : T₈ → S₂ m), split182 S ∧
      (∀ x v, v ∉ R₂ m → R₇ N₂ p.val v = F x → x ∈ S) ∧
      (∀ x ∈ S, R₇ N₂ p.val (u x) = F x) ∧
      ∀ x, S ∈ 𝓝 x → ContinuousAt u x := by
  obtain ⟨V,o,_,e⟩ := selectedV7145Stars N₂ m
  let S := F ⁻¹' ((R₇ N₂ p.val) '' Set.univ) ∩ F ⁻¹' (V p.val)
  have cl := (selectedV7167Image (K := N₂) p.val Set.univ isClosed_univ).preimage F.continuous
  have pick (x : T₈) : ∃ u : S₂ m, x ∈ S → R₇ N₂ p.val u = F x := by
    by_cases h : x ∈ S
    · obtain ⟨u,_,k⟩ := h.1
      exact ⟨u,fun _ => k⟩
    exact ⟨V₅ 0,fun a => False.elim (h a)⟩
  choose u h using pick
  refine ⟨S,u,selectedV7182Inter (selectedV7182Closed cl)
    (selectedV7182Open ((o _).preimage F.continuous)),?_,h,?_⟩
  · intro x v b k
    refine ⟨⟨v,Set.mem_univ _,k⟩,?_⟩
    change F x ∈ V p.val
    rw [← k]
    exact (e _ _ _ _).mpr ((selectedV7153Interior p v).mpr b)
  intro x a
  have inside (v : S₂ m) (k : R₇ N₂ p.val v = F x) : v ∉ R₂ m := by
    apply (selectedV7153Interior p v).mp
    apply (e m p.val v p.val).mp
    rw [k]
    exact (mem_of_mem_nhds a).2
  unfold ContinuousAt
  rw [Filter.tendsto_def]
  intro W w
  obtain ⟨U,b,c,d⟩ := mem_nhds_iff.mp w
  have closed := (selectedV7167Image (K := N₂) p.val Uᶜ c.isClosed_compl).preimage F.continuous
  have n : x ∈ (F ⁻¹' ((R₇ N₂ p.val) '' Uᶜ))ᶜ := by
    rintro ⟨v,g,k⟩
    have r := h x (mem_of_mem_nhds a)
    exact g ((selectedV7149Injective p (inside _ r) (inside v k) (r.trans k.symm)) ▸ d)
  refine Filter.mem_of_superset (Filter.inter_mem a (closed.isOpen_compl.mem_nhds n)) ?_
  intro y t
  apply b
  by_contra l
  exact t.2 ⟨u y,l,h y t.1⟩

theorem selectedV7182Atlas (F : C(T₈,X₀)) :
    ∃ (n : ℕ) (d : Fin n → ℕ) (q : ∀ j, N₂ _⦋d j⦌) (S : Fin n → Set T₈)
      (u : ∀ j, T₈ → S₂ (d j)), (∀ j, split182 (S j)) ∧ (∀ x, ∃ j, x ∈ S j) ∧
      (∀ j x, x ∈ S j → R₇ N₂ (q j) (u j x) = F x) ∧
      ∀ j x, S j ∈ 𝓝 x → ContinuousAt (u j) x := by
  obtain ⟨s,t⟩ := selectedV7166Finite N₂ (Set.range F) (isCompact_range F.continuous)
  let E := Fintype.equivFin ↥s
  choose d p k using fun j => selectedV7182Factor (E.symm j).val.2
  choose S u h using fun j => selectedV7182Chart F (p j)
  refine ⟨_,d,fun j => (p j).val,S,u,fun j => (h j).1,?_,
    fun j => (h j).2.2.1,fun j => (h j).2.2.2⟩
  intro x
  obtain ⟨i,v,b,a⟩ := t (F x) ⟨x,rfl⟩
  obtain ⟨j,rfl⟩ := E.symm.surjective i
  obtain ⟨z,l,r⟩ := k j v b
  exact ⟨j,(h j).2.1 x z l (r.trans a)⟩

structure Patch182 (δ ε : Γ₈) where
  dim : ℕ
  cell : N₂ _⦋dim⦌
  S : Set T₈
  u : T₈ → S₂ dim
  v : T₈ → S₂ dim
  parts : split182 S
  ends : ∀ x ∈ S, R₇ N₂ cell (u x) = e₈ δ x ∧ R₇ N₂ cell (v x) = e₈ ε x
  rim : ∀ x ∈ S, x ∈ b₉ → u x = v x
  reg : ∀ x, S ∈ 𝓝 x → ContinuousAt u x ∧ ContinuousAt v x

theorem selectedV7182Patches (δ ε : Γ₈) :
    ∃ (n : ℕ) (A : Fin n → Patch182 δ ε), ∀ x, ∃ j, x ∈ (A j).S := by
  obtain ⟨a,d,q,S,u,s,c,h,l⟩ := selectedV7182Atlas (e₈ δ)
  obtain ⟨b,k,r,T,v,t,f,g,m₁⟩ := selectedV7182Atlas (e₈ ε)
  have cl : IsClosed b₉ :=
    ((isClosed_eq continuous_fst continuous_const).union
      (isClosed_eq continuous_fst continuous_const)).union
      ((isClosed_eq continuous_snd continuous_const).union
      (isClosed_eq continuous_snd continuous_const))
  let B : Patch182 δ ε := ⟨1,selectedV7124Base 1,b₉,fun _ => V₅ 0,fun _ => V₅ 0,
    selectedV7182Closed cl,fun x e =>
      ⟨(selectedV7166Base 1 _).trans (selectedV7146Rim _ x e).symm,
       (selectedV7166Base 1 _).trans (selectedV7146Rim _ x e).symm⟩,
    fun _ _ _ => rfl,fun _ _ => ⟨continuousAt_const,continuousAt_const⟩⟩
  have join (i : Fin a) (j : Fin b) :
      ∃ A : Patch182 δ ε, A.S = (S i ∩ T j) ∩ b₉ᶜ := by
    obtain ⟨w,p,z,wp,wz,_⟩ := selectedV7166Join (q i) (r j)
    refine ⟨⟨_,w,_,fun x => M₂ p (u i x),fun x => M₂ z (v j x),
      selectedV7182Inter (selectedV7182Inter (s i) (t j)) (selectedV7182Open cl.isOpen_compl),
      ?_,fun _ e y => False.elim (e.2 y),?_⟩,rfl⟩
    · intro x e
      rw [← selectedV7143Unit,← selectedV7143Unit,wp,wz]
      exact ⟨h i x e.1.1,g j x e.1.2⟩
    intro x e
    exact ⟨(_root_.stdSimplex.continuous_map p).continuousAt.comp
      (l i x (Filter.mem_of_superset e (fun _ y => y.1.1))),
      (_root_.stdSimplex.continuous_map z).continuousAt.comp
      (m₁ j x (Filter.mem_of_superset e (fun _ y => y.1.2)))⟩
  choose A eq using join
  let E := Fintype.equivFin (Option (Fin a × Fin b))
  let L : Option (Fin a × Fin b) → Patch182 δ ε := fun o =>
    match o with
    | none => B
    | some y => A y.1 y.2
  refine ⟨_,fun j => L (E.symm j),?_⟩
  intro x
  by_cases e : x ∈ b₉
  · refine ⟨E none,?_⟩
    change x ∈ (L (E.symm (E none))).S
    rw [E.symm_apply_apply]
    exact e
  obtain ⟨i,p⟩ := c x
  obtain ⟨j,z⟩ := f x
  refine ⟨E (some (i,j)),?_⟩
  change x ∈ (L (E.symm (E (some (i,j))))).S
  rw [E.symm_apply_apply]
  change x ∈ (A i j).S
  rw [eq]
  exact ⟨⟨p,z⟩,e⟩

theorem selectedV7182Selector (S : Fin n → Set T₈) (h : ∀ i, split182 (S i))
    (c : ∀ x, ∃ i, x ∈ S i) :
    ∃ J : T₈ → Fin n, (∀ x, x ∈ S (J x)) ∧
      Dense (interior {x | ∀ᶠ y in 𝓝 x, J y = J x}) := by
  let pick (s : Set (Fin n)) := if e : s.Nonempty then Classical.choose e
    else Classical.choose (c (0,0))
  let J (x : T₈) := pick {i | x ∈ S i}
  refine ⟨J,?_,?_⟩
  · intro x
    have a : {i | x ∈ S i}.Nonempty := c x
    unfold J pick
    rw [dif_pos a]
    exact Classical.choose_spec a
  intro x
  apply mem_closure_iff.mpr
  intro W w e
  obtain ⟨V,o,⟨z,b⟩,l,k⟩ := selectedV7182Finite S h Finset.univ W w ⟨x,e⟩
  refine ⟨z,l b,mem_interior_iff_mem_nhds.mpr ?_⟩
  refine Filter.mem_of_superset (o.mem_nhds b) ?_
  intro y a
  refine Filter.mem_of_superset (o.mem_nhds a) ?_
  intro u r
  apply congrArg pick
  ext i
  change u ∈ S i ↔ y ∈ S i
  rcases k i (Finset.mem_univ i) with p|p
  · exact ⟨fun _ => p a,fun _ => p r⟩
  exact ⟨fun t => False.elim (p r t),fun t => False.elim (p a t)⟩

variable {δ ε : Γ₈}
def bulk182 (P : Plan178 δ ε) := interior {x | stable179 P x}

theorem selectedV7182Bulk (δ ε : Γ₈) :
    ∃ P : Plan178 δ ε, Dense (bulk182 P) := by
  obtain ⟨n,A,c⟩ := selectedV7182Patches δ ε
  obtain ⟨J,e,d⟩ := selectedV7182Selector (fun j => (A j).S) (fun j => (A j).parts) c
  let P : Plan178 δ ε := ⟨n,fun j => (A j).dim,fun j => (A j).cell,J,
    fun j => (A j).u,fun j => (A j).v,fun j => (A j).u,by
      intro j x h
      subst j
      exact (A _).ends x (e x),by
      intro j x h b
      subst j
      exact ⟨rfl,((A _).rim x (e x) b).symm⟩⟩
  refine ⟨P,d.mono (interior_mono ?_)⟩
  intro x k
  change ∀ᶠ y in 𝓝 x, J y = J x at k
  have m : (A (J x)).S ∈ 𝓝 x :=
    Filter.mem_of_superset k (fun y h => (show J y = J x from h) ▸ e y)
  obtain ⟨a,b⟩ := (A (J x)).reg x m
  have l : ContinuousAt (data181 P (J x)) x := by
    unfold ContinuousAt at a b ⊢
    exact a.prodMk_nhds (b.prodMk_nhds a)
  apply (selectedV7181Stable P x).mpr
  intro i t _
  have h : ContinuousAt (fun y => R₇ N₂ (P.cell (J x))
      (value181 P (J x) i t (data181 P (J x) y))) x :=
    (R₇ N₂ (P.cell (J x))).continuous.continuousAt.comp
      ((selectedV7181Value P (J x) i t).continuousAt.comp l)
  apply h.congr
  apply k.mono
  intro y r
  change _ = R₇ N₂ (P.cell (J y)) (value181 P (J y) i t (data181 P (J y) y))
  rw [r]

variable (P : Plan178 δ ε)
def trace182 := bulk182 P ∪ b₉
local notation "times" => ({α₈,β₈} : Set I)

theorem selectedV7182Keep {D : Set T₈} (k : b₉ ⊆ D)
    {Q : Plan178 δ ε} (h : matches181 P D Q) (r : inside181 P D Q) :
    matches181 P (trace182 P) Q := by
  intro x e b t a
  rcases e with l|l
  · have s : stable179 P x := interior_subset l
    have m : matches181 P D P := fun _ _ _ _ _ => rfl
    exact (selectedV7181Unique P D r m s b t a).symm
  exact h x (k l) b t a

theorem selectedV7182Best (x : T₈) {D : Set T₈} (d : Dense D) (k : b₉ ⊆ D)
    (h : compatible181 P D x) : compatible181 P (trace182 P) x := by
  obtain ⟨Q,a,b⟩ := selectedV7181Generate P D d k
  exact selectedV7181Necessary P _ (selectedV7182Keep P k a b)
    (selectedV7181Sufficient P D b h)

theorem selectedV7182Trace (d : Dense (bulk182 P)) :
    Dense (trace182 P) ∧ b₉ ⊆ trace182 P ∧ IsClosed (bulk182 P)ᶜ ∧
      interior (bulk182 P)ᶜ = ∅ := by
  refine ⟨d.mono Set.subset_union_left,Set.subset_union_right,
    isOpen_interior.isClosed_compl,?_⟩
  rw [interior_compl,d.closure_eq,Set.compl_univ]

theorem selectedV7182Simultaneous (d : Dense (bulk182 P)) :
    ∃ Q, matches181 P (trace182 P) Q ∧ inside181 P (trace182 P) Q ∧
      ∀ x, stable179 Q x ↔ ∃ D : Set T₈, Dense D ∧ b₉ ⊆ D ∧ compatible181 P D x := by
  obtain ⟨a,b,_⟩ := selectedV7182Trace P d
  obtain ⟨Q,h,k,l,_⟩ := selectedV7181Optimal P _ a b
  refine ⟨Q,h,k,fun x => ⟨fun t => ⟨_,a,b,(l x).mp t⟩,?_⟩⟩
  rintro ⟨D,r,s,t⟩
  exact (l x).mpr (selectedV7182Best P x r s t)

theorem selectedV7182Localize {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (A : Plan178 (normalized173 v) (normalized173 w)) (d : Dense (bulk182 A)) :
    ∃ x ∉ bulk182 A, ∀ D : Set T₈, Dense D → b₉ ⊆ D → ¬ compatible181 A D x := by
  obtain ⟨a,b,_⟩ := selectedV7182Trace A d
  obtain ⟨x,h,_⟩ := selectedV7181Persistent e l r A _ a b
  refine ⟨x,?_,fun _ f g t => h (selectedV7182Best A x f g t)⟩
  intro k
  exact h (selectedV7181Necessary A _ (Q := A) (fun _ _ _ _ _ => rfl) (interior_subset k))

def fibre182 (D : Set T₈) (x : T₈) :=
  Σ j : Fin P.size, {u // (x,u) ∈ closure (raw181 P D j)}

variable (D : Set T₈) (x : T₈)
def read182 (z : fibre182 P D x) (b : Bool) (t : I) :=
  R₇ N₂ (P.cell z.1) (value181 P z.1 b t z.2.val)

def group182 : Subgroup (Equiv.Perm (fibre182 P D x)) where
  carrier := {s | ∀ z b, ∀ t ∈ times, read182 P D x (s z) b t = read182 P D x z b t}
  one_mem' := fun _ _ _ _ => rfl
  mul_mem' := by
    intro s r h k z b t a
    exact (h (r z) b t a).trans (k z b t a)
  inv_mem' := by
    intro s h z b t a
    have e := (h (s.symm z) b t a).symm
    rw [s.apply_symm_apply] at e
    exact e

theorem selectedV7182Orbit (u v : fibre182 P D x) :
    (∃ s ∈ group182 P D x, s u = v) ↔ ∀ b t, read182 P D x u b t = read182 P D x v b t := by
  constructor
  · rintro ⟨s,h,rfl⟩ b
    have l := (h u b α₈ (by simp)).symm
    have r := (h u b β₈ (by simp)).symm
    unfold read182 value181 at l r ⊢
    exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr ⟨l,r⟩
  intro e
  refine ⟨Equiv.swap u v,?_,Equiv.swap_apply_left _ _⟩
  intro z b t _
  by_cases h : z = u
  · subst z
    rw [Equiv.swap_apply_left]
    exact (e b t).symm
  by_cases k : z = v
  · subst z
    rw [Equiv.swap_apply_right]
    exact e b t
  rw [Equiv.swap_apply_of_ne_of_ne h k]

theorem selectedV7182Transitive :
    compatible181 P D x ↔ ∀ u v : fibre182 P D x, ∃ s ∈ group182 P D x, s u = v := by
  constructor
  · intro h u v
    apply (selectedV7182Orbit P D x u v).mpr
    intro b
    have a := h _ _ _ _ u.2.property v.2.property b
    unfold read182 value181
    exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr
      ⟨a α₈ (by simp),a β₈ (by simp)⟩
  intro h i j u v l r b t _
  exact (selectedV7182Orbit P D x ⟨i,u,l⟩ ⟨j,v,r⟩).mp (h _ _) b t

def residual182 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (A : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ Dense (bulk182 A) ∧
      ∀ y ∉ bulk182 A, ∃ S : Set T₈, Dense S ∧ b₉ ⊆ S ∧ compatible181 A S y

theorem selectedV7182Generic (γ : Γ₈) :
    ∃ (v w : Γ₈) (A : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ Dense (bulk182 A) ∧
      ∀ y ∈ bulk182 A, ∀ S : Set T₈, compatible181 A S y := by
  obtain ⟨v,l⟩ := selectedV7172Exists γ.symm
  obtain ⟨w,r⟩ := selectedV7172Exists (sq172 γ).symm
  obtain ⟨A,d⟩ := selectedV7182Bulk (normalized173 v) (normalized173 w)
  exact ⟨v,w,A,l,r,d,fun y e S => selectedV7181Necessary A S (Q := A)
    (fun _ _ _ _ _ => rfl) (interior_subset e)⟩

theorem selectedV7182Reduction : residual182 ↔ traces181 := by
  constructor
  · intro h γ k
    obtain ⟨v,w,A,l,r,d,a⟩ := h γ k
    obtain ⟨b,c,_⟩ := selectedV7182Trace A d
    refine ⟨v,w,A,trace182 A,l,r,b,c,?_⟩
    intro y
    by_cases f : y ∈ bulk182 A
    · exact selectedV7181Necessary A _ (Q := A) (fun _ _ _ _ _ => rfl) (interior_subset f)
    obtain ⟨S,p,t,u⟩ := a y f
    exact selectedV7182Best A y p t u
  intro h γ k
  obtain ⟨v,w,A,l,r,g⟩ := selectedV7180Tracks (selectedV7181Equivalence.mp h) γ k
  have eq : bulk182 A = Set.univ := by
    have z : {y | stable179 A y} = Set.univ := Set.eq_univ_of_forall ((selectedV7179Local A).mp g)
    rw [bulk182,z,interior_univ]
  refine ⟨v,w,A,l,r,by rw [eq]; exact dense_univ,?_⟩
  intro y e
  exact False.elim (e (eq.symm ▸ Set.mem_univ y))

theorem selectedV7182Kernel (h : residual182) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) :=
  selectedV7181Kernel (selectedV7182Reduction.mp h)

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7182Winding (y : G₀) :
    ∃! f : P₂, d₈ (val₂ f) = d₈ y ∧ ∀ s, test176 N₂ f.map s := by
  refine ⟨rep177 (d₈ y),⟨?_,(selectedV7177Pass _).2⟩,?_⟩
  · rw [(selectedV7177Pass _).1,selectedV7138Retract]
  rintro f ⟨a,b⟩
  exact ((selectedV7177Classify f).mp b).trans (congrArg rep177 a)

theorem selectedV7182Spine {B : Type} (label : P₂ → B) :
    (∀ f g : P₂, (∀ s, test176 N₂ f.map s) → (∀ s, test176 N₂ g.map s) →
      label f = label g → stdSimplex.δ (0 : Fin 3) ≫ f.map = stdSimplex.δ (0 : Fin 3) ≫ g.map →
      stdSimplex.δ (2 : Fin 3) ≫ f.map = stdSimplex.δ (2 : Fin 3) ≫ g.map → f = g) ↔
    Function.Injective (fun z : ℤ => label (rep177 z)) := by
  constructor
  · intro h z w e
    exact selectedV7177Separate (h _ _ (selectedV7177Pass z).2 (selectedV7177Pass w).2
      e (selectedV7177Boundary z w 0) (selectedV7177Boundary z w 2))
  intro h f g a b e _ _
  have l := (selectedV7177Classify f).mp a
  have r := (selectedV7177Classify g).mp b
  exact l.trans ((congrArg rep177 (h ((congrArg label l).symm.trans
    (e.trans (congrArg label r))))).trans r.symm)

theorem selectedV7182Witness {y : G₀} (h : d₈ y = 0) (e : y ≠ 0) :
    ∃ (γ v w : Γ₈) (A : Plan178 (normalized173 v) (normalized173 w)),
      C₉ γ = y ∧ SelectedV7139Closed γ ∧ track172 γ.symm v ∧
      track172 (sq172 γ).symm w ∧ Dense (bulk182 A) ∧
      ∃ z ∉ bulk182 A, ∀ S : Set T₈, Dense S → b₉ ⊆ S →
        ∃ a b : fibre182 A S z, ¬ ∃ s ∈ group182 A S z, s a = b := by
  obtain ⟨γ,t⟩ := selectedV7159Onto y
  have c := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mp (by rw [t,h])
  obtain ⟨v,w,A,l,r,d,_⟩ := selectedV7182Generic γ
  obtain ⟨z,k,f⟩ := selectedV7182Localize (fun a => e (t.symm.trans a)) l r A d
  refine ⟨γ,v,w,A,t,c,l,r,d,z,k,?_⟩
  intro S m₁ b
  obtain ⟨u,j⟩ := not_forall.mp (mt (selectedV7182Transitive A S z).mpr (f S m₁ b))
  exact ⟨u,not_forall.mp j⟩

theorem selectedV7182Standard (h : residual182) :
    (∀ γ : Γ₈, γ.Homotopic (w₀ (d₈ (C₉ γ)))) ∧ Function.Bijective a₀ ∧
      ∀ y : G₀, ∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s :=
  selectedV7181Standard (selectedV7182Reduction.mp h)

#print axioms selectedV7182Open
#print axioms selectedV7182Closed
#print axioms selectedV7182Inter
#print axioms selectedV7182Finite
#print axioms selectedV7182Factor
#print axioms selectedV7182Chart
#print axioms selectedV7182Atlas
#print axioms selectedV7182Patches
#print axioms selectedV7182Selector
#print axioms selectedV7182Bulk
#print axioms selectedV7182Keep
#print axioms selectedV7182Best
#print axioms selectedV7182Trace
#print axioms selectedV7182Simultaneous
#print axioms selectedV7182Localize
#print axioms selectedV7182Orbit
#print axioms selectedV7182Transitive
#print axioms selectedV7182Generic
#print axioms selectedV7182Reduction
#print axioms selectedV7182Kernel
#print axioms selectedV7182Winding
#print axioms selectedV7182Spine
#print axioms selectedV7182Witness
#print axioms selectedV7182Standard
end
end KUOS.Architecture.QiC60KanV7182
