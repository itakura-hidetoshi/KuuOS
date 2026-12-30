import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_196
import KUOS.Architecture.DependentOriginationEtaV139

/-! Coherent orbit transport, maximal compatible rule families and the closed seam.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7197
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

section Transport
variable (D : Set T₈) (x : T₈)

def code197 (u : fibre182 P D x) : Bool → ↥times → X₀ :=
  fun b t => read182 P D x u b t.val

theorem selectedV7197Code (u v : fibre182 P D x) :
    code197 P D x u = code197 P D x v ↔ ∃ g ∈ group182 P D x, g u = v := by
  constructor
  · intro h
    refine ⟨Equiv.swap u v,(selectedV7183Generator P D x u v).mpr ?_,Equiv.swap_apply_left _ _⟩
    funext b
    apply funext
    have e (t : I) (a : t ∈ times) := congrFun (congrFun h b) (⟨t,a⟩ : ↥times)
    unfold code197 read182 value181 at e
    unfold read182 value181
    exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr
      ⟨e α₈ (by simp),e β₈ (by simp)⟩
  intro h
  exact funext fun b => funext fun t => (selectedV7182Orbit P D x u v).mp h b t.val

def class197 (s : Bool → ↥times → X₀) :=
  {u : fibre182 P D x // code197 P D x u = s}

theorem selectedV7197Transport (s : Bool → ↥times → X₀) (a : class197 P D x s) :
    ∃ T : class197 P D x s → class197 P D x s → ↥(group182 P D x),
      (∀ u v, (T u v).val u.val = v.val) ∧
      (∀ u, T u u = 1) ∧ (∀ u v, (T u v)⁻¹ = T v u) ∧
      ∀ u v w, T v w * T u v = T u w := by
  have h (u : class197 P D x s) : ∃ g : ↥(group182 P D x), g.val a.val = u.val := by
    obtain ⟨g,l,r⟩ := (selectedV7197Code P D x a.val u.val).mp (a.property.trans u.property.symm)
    exact ⟨⟨g,l⟩,r⟩
  choose f e using h
  refine ⟨fun u v => f v * (f u)⁻¹,?_,fun u => mul_inv_cancel _,?_,?_⟩
  · intro u v
    change (f v).val ((f u).val.symm u.val) = v.val
    rw [← e u,Equiv.symm_apply_apply,e v]
  · intro u v
    rw [mul_inv_rev,inv_inv]
  intro u v w
  rw [mul_assoc,inv_mul_cancel_left]

theorem selectedV7197Separate (u v : fibre182 P D x) (e : code197 P D x u ≠ code197 P D x v)
    (g h : ↥(group182 P D x)) : g.val u ≠ h.val v := by
  intro a
  exact e (((selectedV7197Code P D x u (h.val v)).mpr ⟨g.val,g.property,a⟩).trans
    ((selectedV7197Code P D x v (h.val v)).mpr ⟨h.val,h.property,rfl⟩).symm)

end Transport

def saturated197 : Prop :=
  ∀ D : Set T₈, Dense D → b₉ ⊆ D → ∀ i,
    closure (raw181 P D i) = closure (raw181 P Set.univ i)

theorem selectedV7197Chain (C : Set (Set (Rule194 P))) (l : IsChain (· ≤ ·) C)
    (A : Set (Rule194 P)) (a : A ∈ C) (L : Finset (↥(⋃₀ C))) :
    ∃ B ∈ C, ∀ r ∈ L, r.val ∈ B := by
  induction L using Finset.induction_on with
  | empty => exact ⟨A,a,fun _ h => (Finset.notMem_empty _ h).elim⟩
  | @insert r L _ ih =>
    obtain ⟨B,b,h⟩ := ih
    obtain ⟨E,f,e⟩ := Set.mem_sUnion.mp r.property
    have k : B ≤ E ∨ E ≤ B := by
      by_cases d : B = E
      · exact Or.inl d.le
      exact l b f d
    rcases k with p|p
    · refine ⟨E,f,?_⟩
      intro t m
      rcases Finset.mem_insert.mp m with rfl|q
      · exact e
      exact p (h t q)
    refine ⟨B,b,?_⟩
    intro t m
    rcases Finset.mem_insert.mp m with rfl|q
    · exact p e
    exact h t q

theorem selectedV7197Max (A : Set (Rule194 P)) (h : finite194 P A) :
    ∃ M, A ⊆ M ∧ Maximal (finite194 P) M := by
  apply zorn_le_nonempty₀ (setOf (finite194 P)) _ A h
  intro C m l B b
  refine ⟨⋃₀ C,?_,fun _ r => Set.subset_sUnion_of_mem r⟩
  intro L F
  obtain ⟨E,e,a⟩ := selectedV7197Chain P C l B b L
  obtain ⟨p,v,g⟩ := selectedV7194Limit P E (m e)
  exact ⟨p,v,fun r k y _ z _ => g r.val (a r k) y z⟩

def obey197 (M : Set (Rule194 P)) (p : Space194 P) :=
  ∀ r ∈ M, ∀ y z, p ∈ safe194 P r y z

theorem selectedV7197Maximal (M : Set (Rule194 P)) (h : Maximal (finite194 P) M)
    (p : Space194 P) (v : p ∈ valid194 P) (g : obey197 P M p) :
    ∀ r : Rule194 P, r ∈ M ↔ ∀ y z, p ∈ safe194 P r y z := by
  intro r
  refine ⟨g r,?_⟩
  intro t
  have b : finite194 P (insert r M) := by
    intro L F
    refine ⟨p,v,?_⟩
    intro i _ y _ z _
    rcases i.property with e|e
    · rw [e]
      exact t y z
    exact g i.val e y z
  exact h.2 b (Set.subset_insert _ _) (Set.mem_insert _ _)

theorem selectedV7197Inside (M : Set (Rule194 P)) (h : Maximal (finite194 P) M)
    (p : Space194 P) (g : obey197 P M p)
    (q : Space194 P) (w : q ∈ valid194 P) (f : obey197 P M q)
    (i : Fin P.size) (y : T₈) (e : p.1 y = i) :
    (y,p.2 i y) ∈ closure (raw181 (build194 P q w) Set.univ i) := by
  let U := (closure (raw181 (build194 P q w) Set.univ i))ᶜ
  let r : Rule194 P := ⟨i,i,U,U,isClosed_closure.isOpen_compl,isClosed_closure.isOpen_compl⟩
  have a : r ∈ M := by
    apply (selectedV7197Maximal P M h q w f r).mpr
    intro z _ bad
    exact bad.1.2 (subset_closure (show (z,q.2 i z) ∈ raw181 (build194 P q w) Set.univ i from
      ⟨Set.mem_univ _,bad.1.1,rfl⟩))
  by_contra k
  exact g r a y y ⟨⟨e,k⟩,⟨e,k⟩⟩

theorem selectedV7197Restrict (M : Set (Rule194 P)) (p : Space194 P) (v : p ∈ valid194 P)
    (g : obey197 P M p) (D : Set T₈) (d : Dense D) (k : b₉ ⊆ D) :
    ∃ q : Space194 P, ∃ w : q ∈ valid194 P, obey197 P M q ∧ ∀ i,
      raw181 (build194 P q w) Set.univ i ⊆ closure (raw181 (build194 P p v) D i) := by
  let B := build194 P p v
  have pick (y : T₈) : ∃ j u, (y,u) ∈ closure (raw181 B D j) ∧
      (y ∈ D → B.idx y = j ∧ u = data181 B j y) := by
    by_cases h : y ∈ D
    · exact ⟨B.idx y,data181 B _ y,subset_closure ⟨h,rfl,rfl⟩,fun _ => ⟨rfl,rfl⟩⟩
    obtain ⟨j,u,e⟩ := selectedV7181Cover B D d y
    exact ⟨j,u,e,fun z => False.elim (h z)⟩
  choose J U H using pick
  let V (j : Fin B.size) (y : T₈) : Triple j :=
    if e : J y = j then e ▸ U y else data181 B j y
  have same (y : T₈) : V (J y) y = U y := by
    unfold V
    rw [dif_pos rfl]
  let q : Space194 P := (J,V)
  have w : q ∈ valid194 P := by
    intro j y e
    change J y = j at e
    subst j
    change (R₇ N₂ (B.cell (J y)) (V (J y) y).1 = e₈ δ y ∧
      R₇ N₂ (B.cell (J y)) (V (J y) y).2.1 = e₈ ε y) ∧
      (y ∈ b₉ → (V (J y) y).1 = (V (J y) y).2.2 ∧ (V (J y) y).2.1 = (V (J y) y).2.2)
    rw [same]
    refine ⟨selectedV7181Ends B D _ _ _ (H y).1,?_⟩
    intro m
    obtain ⟨a,b⟩ := (H y).2 (k m)
    rw [b]
    exact B.rim _ y a m
  have inC (i : Fin P.size) (y : T₈) (e : q.1 y = i) :
      (y,q.2 i y) ∈ closure (raw181 B D i) := by
    change J y = i at e
    subst i
    change (y,V (J y) y) ∈ _
    rw [same]
    exact (H y).1
  refine ⟨q,w,?_,?_⟩
  · intro r l y z bad
    obtain ⟨⟨a,u⟩,m,_,b,h⟩ := mem_closure_iff.mp (inC _ y bad.1.1) _ r.leftOpen bad.1.2
    obtain ⟨⟨c,t⟩,n,_,e,f⟩ := mem_closure_iff.mp (inC _ z bad.2.1) _ r.rightOpen bad.2.2
    change u = data181 B r.i a at h
    change t = data181 B r.j c at f
    subst u t
    exact g r l a c ⟨⟨b,m⟩,⟨e,n⟩⟩
  rintro i ⟨y,u⟩ ⟨_,e,f⟩
  change u = data181 (build194 P q w) i y at f
  subst u
  exact inC i y e

theorem selectedV7197Saturated (M : Set (Rule194 P)) (h : Maximal (finite194 P) M)
    (p : Space194 P) (v : p ∈ valid194 P) (g : obey197 P M p) :
    saturated197 (build194 P p v) := by
  intro D d k i
  obtain ⟨q,w,f,s⟩ := selectedV7197Restrict P M p v g D d k
  apply Set.Subset.antisymm
  · exact closure_mono (fun _ m => ⟨Set.mem_univ _,m.2⟩)
  apply closure_minimal _ isClosed_closure
  rintro ⟨y,u⟩ ⟨_,e,l⟩
  change u = data181 (build194 P p v) i y at l
  subst u
  exact closure_minimal (s i) isClosed_closure (selectedV7197Inside P M h p g q w f i y e)

theorem selectedV7197Repair :
    ∃ Q : Plan178 δ ε, saturated197 Q ∧ inside181 P Set.univ Q ∧
      ∀ x, stable179 P x → stable179 Q x ∧ ∀ b t, obs181 Q b t x = obs181 P b t x := by
  let A := setOf fun r : Rule194 P => ∀ y z, start194 P ∈ safe194 P r y z
  have a : finite194 P A :=
    fun _ _ => ⟨_,selectedV7194Start P,fun r _ y _ z _ => r.property y z⟩
  obtain ⟨M,l,h⟩ := selectedV7197Max P A a
  obtain ⟨p,v,g⟩ := selectedV7194Limit P M h.1
  let Q := build194 P p v
  have u : inside181 P Set.univ Q := by
    intro y
    let i := p.1 y
    let U := (closure (raw181 P Set.univ i))ᶜ
    let r : Rule194 P := ⟨i,i,U,U,isClosed_closure.isOpen_compl,isClosed_closure.isOpen_compl⟩
    have e : r ∈ A := by
      intro z _ b
      exact b.1.2 (subset_closure (show (z,data181 P i z) ∈ raw181 P Set.univ i from
        ⟨Set.mem_univ _,b.1.1,rfl⟩))
    refine ⟨i,p.2 i y,?_,fun _ _ => rfl⟩
    by_contra m
    exact g r (l e) y y ⟨⟨rfl,m⟩,⟨rfl,m⟩⟩
  refine ⟨Q,selectedV7197Saturated P M h p v g,u,?_⟩
  intro x s
  refine ⟨selectedV7181Sufficient P Set.univ u ((selectedV7192Limit P x).mp s),?_⟩
  have k : matches181 P Set.univ P := fun _ _ _ _ _ => rfl
  have e := selectedV7181Unique P Set.univ u k s
  intro b
  have a := e b α₈ (by simp)
  have f := e b β₈ (by simp)
  unfold obs181 value181 at a f ⊢
  exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr ⟨a,f⟩

theorem selectedV7197Spectrum (h : saturated197 P) (D : Set T₈) (d : Dense D) (k : b₉ ⊆ D)
    (x : T₈) : spectrum183 P D x = spectrum183 P Set.univ x := by
  apply Set.Subset.antisymm
  · rintro _ ⟨⟨i,u,l⟩,rfl⟩
    rw [h D d k i] at l
    exact ⟨⟨i,u,l⟩,rfl⟩
  rintro _ ⟨⟨i,u,l⟩,rfl⟩
  rw [← h D d k i] at l
  exact ⟨⟨i,u,l⟩,rfl⟩

theorem selectedV7197Fixed (h : saturated197 P) (x : T₈) :
    fixed183 P x ↔ ¬ stable179 P x := by
  rw [selectedV7192Limit]
  constructor
  · rintro ⟨f,g,⟨b,t,l,e⟩,r⟩ c
    obtain ⟨⟨u,rfl⟩,⟨v,rfl⟩⟩ := r _ dense_univ (Set.subset_univ _)
    exact e (c _ _ _ _ u.2.property v.2.property b t l)
  intro b
  obtain ⟨f,l,g,r,e⟩ := selectedV7183Separate P Set.univ x b
  refine ⟨f,g,e,?_⟩
  intro D d k
  rw [selectedV7197Spectrum P h D d k x]
  exact ⟨l,r⟩

theorem selectedV7197Rigid (h : saturated197 P) (D : Set T₈) (d : Dense D) (k : b₉ ⊆ D)
    (Q : Plan178 δ ε) (l : matches181 P D Q) (x : T₈) (s : stable179 Q x) :
    stable179 P x := by
  apply (selectedV7192Limit P x).mpr
  intro i j u v a b
  rw [← h D d k i] at a
  rw [← h D d k j] at b
  exact selectedV7181Necessary P D l s i j u v a b

theorem selectedV7197Orbit (h : saturated197 P) (x : T₈) :
    ¬ fixed183 P x ↔ ∀ u v : fibre182 P Set.univ x, code197 P Set.univ x u = code197 P Set.univ x v := by
  rw [selectedV7197Fixed P h x,not_not,selectedV7192Limit,selectedV7182Transitive]
  simp only [selectedV7197Code]

theorem selectedV7197Side (δ : Γ₈) :
    ∃ (s : Finset Cell₃) (G : T₈ → I → X₀),
      (∀ x, e₈ δ x = o₀ → ∀ t, ContinuousAt (fun y => G y t) x ∧ G x t = o₀) ∧
      (∀ y ∈ b₉, ∀ t, G y t = o₀) ∧
      ∀ y ∉ b₉, ∃ (j : ↥s) (u : S₂ j.val.1),
        R₇ N₂ j.val.2 u = e₈ δ y ∧ ∀ t, ray193 (K := N₂) j.val.2 u 0 t = G y t := by
  let E := e₈ δ
  obtain ⟨F,h⟩ := selectedV7193Ray N₂ o₀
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
  choose p r using fun i => selectedV7193Select (q i) o₀ F h (H i) (cont i) (z i)
  let J := Σ i : ↥s, Fin (d i+1)
  let W : J → Cell₃ := fun i => ⟨d i.1+1,w i.1 i.2⟩
  let G := fun y t => if y ∈ b₉ then o₀ else H (j y) (p (j y) (u y)) (u y) t
  refine ⟨Finset.univ.image W,G,?_,fun y hy t => if_pos hy,?_⟩
  · intro x base t
    have rim : o₀ = F t := by
      obtain ⟨a,_,k⟩ := h 1 (selectedV7124Base 1) (V₅ 0) (selectedV7166Base 1 _)
      exact (selectedV7166Base 1 _).symm.trans (k t)
    have lim : ∀ U : Set X₀, IsOpen U → F t ∈ U → ∀ᶠ y in 𝓝 x, G y t ∈ U := by
      intro U o m
      have tend : Tendsto E (𝓝 x) (𝓝 o₀) := by
        change E x = o₀ at base
        rw [← base]
        exact E.continuous.tendsto x
      have all := eventually_all.mpr (fun i => tend.eventually (r i t U o m))
      filter_upwards [all] with y a
      unfold G
      split
      · rwa [rim]
      exact a (j y) (u y) (eu y)
    have eq : G x t = F t := by
      by_contra l
      exact (lim _ (selectedV7193Single (G x t)).isOpen_compl
        (show F t ∉ ({G x t} : Set X₀) from Ne.symm l)).self_of_nhds rfl
    refine ⟨?_,eq.trans rim.symm⟩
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

theorem selectedV7197Base (δ ε : Γ₈) :
    ∃ Q : Plan178 δ ε, ∀ x, e₈ δ x = o₀ → e₈ ε x = o₀ →
      stable179 Q x ∧ ∀ b t, obs181 Q b t x = o₀ := by
  obtain ⟨s,F,c,b,h⟩ := selectedV7197Side δ
  obtain ⟨r,G,d,a,k⟩ := selectedV7197Side ε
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
  intro x l₁ l₂
  have L (t) : slice179 Q Q.left t = fun y => F y t :=
    funext fun y => ((s₁ (I₁ y) y rfl).2.2 t).1
  have R (t) : slice179 Q Q.right t = fun y => G y t :=
    funext fun y => ((s₁ (I₁ y) y rfl).2.2 t).2
  constructor
  · intro t _
    rw [L,R]
    exact ⟨(c x l₁ t).1,(d x l₂ t).1⟩
  intro b t
  cases b
  · change slice179 Q Q.right t x = _
    rw [R]
    exact (d x l₂ t).2
  change slice179 Q Q.left t x = _
  rw [L]
  exact (c x l₁ t).2

def common197 (δ ε : Γ₈) : Set T₈ :=
  {x | e₈ δ x = o₀ ∧ e₈ ε x = o₀}

theorem selectedV7197Closed (δ ε : Γ₈) : IsClosed (common197 δ ε) :=
  ((selectedV7193Single o₀).preimage (e₈ δ).continuous).inter
    ((selectedV7193Single o₀).preimage (e₈ ε).continuous)

theorem selectedV7197Diagonal (y : T₈) (b : Bool) (t : I) :
    obs181 (diagonal196 P) b t y =
      if e₈ δ y = e₈ ε y then e₈ δ y else obs181 P b t y := by
  change R₇ N₂ (P.cell (P.idx y))
    (L₇ (if b then P.left (P.idx y) y else
      (if e₈ δ y = e₈ ε y then P.left (P.idx y) y else P.right (P.idx y) y))
      (if e₈ δ y = e₈ ε y then P.left (P.idx y) y else P.pivot (P.idx y) y) t) = _
  by_cases l : e₈ δ y = e₈ ε y
  · rw [if_pos l,if_pos l,if_pos l,ite_self,selectedV7147Fixed]
    exact (P.ends _ y rfl).1
  rw [if_neg l,if_neg l,if_neg l]
  rfl

theorem selectedV7197Switch (x : T₈) (l : x ∈ common197 δ ε) (h : stable179 P x)
    (a : ∀ b t, obs181 P b t x = o₀) : stable179 (diagonal196 P) x := by
  apply (selectedV7181Stable _ x).mpr
  intro b t m
  change Tendsto _ (𝓝 x) (𝓝 (obs181 (diagonal196 P) b t x))
  rw [selectedV7197Diagonal,if_pos (l.1.trans l.2.symm)]
  have d : Tendsto (obs181 P b t) (𝓝 x) (𝓝 (e₈ δ x)) := by
    rw [l.1,← a b t]
    exact (selectedV7181Stable P x).mp h b t m
  apply tendsto_nhds.mpr
  intro U o u
  filter_upwards [(e₈ δ).continuous.continuousAt.eventually (o.mem_nhds u),
    d.eventually (o.mem_nhds u)] with y r s
  change obs181 (diagonal196 P) b t y ∈ U
  rw [selectedV7197Diagonal]
  split
  · exact r
  exact s

theorem selectedV7197Half (v : Γ₈) (x : T₈) (h : x.1.val = 1/2) :
    e₈ (normalized173 v) x = o₀ := by
  have e : (v.trans (w₀ (-2))) x.1 = z₀ := by
    rw [Path.trans_apply]
    split
    · exact (congrArg v (show (⟨2*x.1.val,by constructor <;> linarith⟩ : I) = 1 from
        Subtype.ext (by change 2*x.1.val = 1; linarith))).trans v.target
    · linarith
  change (v.trans (w₀ (-2))) x.1 (fun _ => x.2) = o₀
  rw [e]
  rfl

def zone197 (v w : Γ₈) : Set T₈ :=
  common197 (normalized173 v) (normalized173 w) ∪ {x | (1:ℝ)/2 ≤ x.1.val}

theorem selectedV7197Zone (v w : Γ₈) : IsClosed (zone197 v w) :=
  (selectedV7197Closed _ _).union (isClosed_le continuous_const continuous_fst.subtype_val)

theorem selectedV7197Seam (v w : Γ₈) :
    ∃ B : Plan178 (normalized173 v) (normalized173 w), ∀ x ∈ zone197 v w, stable179 B x := by
  obtain ⟨Q,f⟩ := selectedV7197Base (normalized173 v) (normalized173 w)
  refine ⟨diagonal196 Q,?_⟩
  intro x l
  by_cases e : (1:ℝ)/2 < x.1.val
  · exact selectedV7196Diagonal Q x (selectedV7196Tail v w x e)
  have m : x ∈ common197 (normalized173 v) (normalized173 w) := by
    rcases l with a|a
    · exact a
    have s := le_antisymm (le_of_not_gt e) a
    exact ⟨selectedV7197Half v x s,selectedV7197Half w x s⟩
  exact selectedV7197Switch Q x m (f x m.1 m.2).1 (f x m.1 m.2).2

theorem selectedV7197Keep (S : Set T₈) (h : IsClosed S) (F : Finset T₈)
    (a : ∀ x ∈ S, stable179 P x) :
    ∃ Q : Plan178 δ ε, saturated197 Q ∧ (∀ x ∈ S, ∀ b t, obs181 Q b t x = obs181 P b t x) ∧
      ∀ x, x ∈ S ∨ x ∈ F → stable179 Q x := by
  obtain ⟨B,l,g,_⟩ := selectedV7191Generate P (F.filter (· ∉ S))
    (fun x _ => by
      obtain ⟨R,b⟩ := selectedV7193Point δ ε x
      exact ⟨R,fun t _ => b t⟩) Sᶜ h.isOpen_compl (fun _ m => (Finset.mem_filter.mp m).2)
  obtain ⟨Q,z,_,r⟩ := selectedV7197Repair B
  have p (x) (m : x ∈ S) := g x (show x ∉ Sᶜ from fun e => e m)
  have j (x) (m : x ∈ S) := selectedV7191Germ B P x (p x m) (a x m)
  refine ⟨Q,z,fun x m b t => ((r x (j x m)).2 b t).trans ((p x m).self_of_nhds b t),?_⟩
  intro x u
  by_cases k : x ∈ S
  · exact (r x (j x k)).1
  exact (r x (l x (Finset.mem_filter.mpr ⟨u.resolve_left k,k⟩))).1

def ready197 (v w : Γ₈) (F : Finset T₈)
    (B : Plan178 (normalized173 v) (normalized173 w)) : Prop :=
  saturated197 B ∧ ∀ x, x ∈ zone197 v w ∨ x ∈ F → stable179 B x

theorem selectedV7197Ready (v w : Γ₈) (F : Finset T₈) :
    ∃ B, ready197 v w F B := by
  obtain ⟨P,a⟩ := selectedV7197Seam v w
  obtain ⟨B,h,_,l⟩ := selectedV7197Keep P _ (selectedV7197Zone v w) F a
  exact ⟨B,h,l⟩

theorem selectedV7197Tracks (γ : Γ₈) (F : Finset T₈) :
    ∃ (v w : Γ₈) (B : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ ready197 v w F B ∧
      finite194 B (fixed196 B) ∧ ∀ x, x ∈ zone197 v w ∨ x ∈ F → screen196 B (fixed196 B) x := by
  obtain ⟨v,l⟩ := selectedV7172Exists γ.symm
  obtain ⟨w,r⟩ := selectedV7172Exists (sq172 γ).symm
  obtain ⟨B,b⟩ := selectedV7197Ready v w F
  exact ⟨v,w,B,l,r,b,selectedV7196Finite B,fun x m => selectedV7196Window B x (b.2 x m)⟩

def escape197 (F : Finset T₈) : Prop :=
  ∃ x : T₈, x ∉ F ∧ x.1.val < 1/2 ∧ x ∉ common197 δ ε ∧ x ∉ b₉ ∧ fixed183 P x

theorem selectedV7197Escape {v w : Γ₈} {F : Finset T₈}
    (B : Plan178 (normalized173 v) (normalized173 w)) (h : ready197 v w F B) :
    ¬ good178 B ↔ escape197 B F := by
  rw [selectedV7179Local]
  constructor
  · intro e
    obtain ⟨x,b⟩ := not_forall.mp e
    have m : x ∉ zone197 v w := fun t => b (h.2 x (Or.inl t))
    have l : x ∉ common197 (normalized173 v) (normalized173 w) := fun t => m (Or.inl t)
    refine ⟨x,fun t => b (h.2 x (Or.inr t)),lt_of_not_ge (fun t => m (Or.inr t)),l,?_,
      (selectedV7197Fixed B h.1 x).mpr b⟩
    exact fun t => l ⟨selectedV7146Rim _ x t,selectedV7146Rim _ x t⟩
  rintro ⟨x,_,_,_,_,e⟩ k
  exact (selectedV7197Fixed B h.1 x).mp e (k x)

def tracks197 (F : Finset T₈) : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (B : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ ready197 v w F B ∧ ¬ escape197 B F

theorem selectedV7197Cover (F : Finset T₈) (c : ℝ) : tracks197 F ↔ tracks196 F c := by
  rw [selectedV7196Cover]
  constructor
  · intro h γ k
    obtain ⟨v,w,B,l,r,b,e⟩ := h γ k
    have g := not_not.mp (mt (selectedV7197Escape B b).mp e)
    exact ⟨v,w,l,r,selectedV7195Persist.mpr (selectedV7192Exact.mpr ⟨B,g⟩)⟩
  intro h γ k
  obtain ⟨v,w,l,r,p⟩ := h γ k
  obtain ⟨A,g⟩ := selectedV7192Exact.mp (selectedV7195Persist.mp p)
  obtain ⟨B,z,_,s⟩ := selectedV7197Repair A
  have u (x) := (s x ((selectedV7179Local A).mp g x)).1
  have b : ready197 v w F B := ⟨z,fun x _ => u x⟩
  exact ⟨v,w,B,l,r,b,fun t => (selectedV7197Escape B b).mpr t ((selectedV7179Local B).mpr u)⟩

theorem selectedV7197Kernel (F : Finset T₈) (h : tracks197 F) :
    cover192 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) ∧ Function.Bijective a₀ :=
  selectedV7196Kernel F 0 ((selectedV7197Cover F 0).mp h)

theorem selectedV7197NoGo (F : Finset T₈) :
    ∃ B, ready197 (w₀ 0) (w₀ 1) F B ∧ escape197 B F := by
  obtain ⟨B,b⟩ := selectedV7197Ready (w₀ 0) (w₀ 1) F
  refine ⟨B,b,(selectedV7197Escape B b).mp (selectedV7178Conflict B ?_)⟩
  intro e
  unfold normalized173 at e
  rw [selectedV7159Add,selectedV7159Add] at e
  have t := add_right_cancel e
  rw [selectedV7171Sphere,selectedV7171Sphere] at t
  have a := congrArg d₈ t
  rw [selectedV7138Retract,selectedV7138Retract] at a
  exact zero_ne_one a

theorem selectedV7197Cost (h : saturated197 P) (Q : Plan178 δ ε) (x : T₈)
    (e : ¬ stable179 P x) (s : stable179 Q x) :
    ∃ b, ∃ t ∈ times, x ∈ closure (change185 P Q b t) :=
  selectedV7185Open P Q x ((selectedV7197Fixed P h x).mpr e) s

theorem selectedV7197Stop (S : Set T₈) (o : IsClosed S) (F : Finset T₈) :
    ∃ T : Plan178 δ ε → Plan178 δ ε,
      (∀ Q, (∀ x ∈ S, stable179 Q x) → saturated197 (T Q) ∧
        ∀ x ∈ S, stable179 (T Q) x ∧ ∀ b t, obs181 (T Q) b t x = obs181 Q b t x) ∧
      (∀ Q, missed191 F (T Q) = ∅) ∧ NoTrap T {Q | missed191 F Q = ∅} := by
  have step (Q : Plan178 δ ε) : ∃ B : Plan178 δ ε, missed191 F B = ∅ ∧
      ((∀ x ∈ S, stable179 Q x) → saturated197 B ∧
        ∀ x ∈ S, stable179 B x ∧ ∀ b t, obs181 B b t x = obs181 Q b t x) := by
    by_cases h : ∀ x ∈ S, stable179 Q x
    · obtain ⟨B,z,r,b⟩ := selectedV7197Keep Q S o F h
      refine ⟨B,?_,fun _ => ⟨z,fun x m => ⟨b x (Or.inl m),r x m⟩⟩⟩
      exact Finset.filter_eq_empty_iff.mpr fun x m k => k (b x (Or.inr m))
    obtain ⟨B,k⟩ := selectedV7193Finite δ ε F
    exact ⟨B,Finset.filter_eq_empty_iff.mpr (fun x m l => l (k x m)),fun a => (h a).elim⟩
  choose T a b using step
  refine ⟨T,b,a,(noTrapIff _ _).mpr ((rankIff _ _).mp ⟨fun Q => (missed191 F Q).card,?_⟩)⟩
  intro Q l
  change (missed191 F (T Q)).card < (missed191 F Q).card
  rw [a,Finset.card_empty]
  exact Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr l)

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7197Milnor (y : G₀) :
    (∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s) ∨
    ∃ γ : Γ₈, C₉ γ = defect183 y ∧ SelectedV7139Closed γ ∧
      ∀ v w : Γ₈, track172 γ.symm v → track172 (sq172 γ).symm w →
        ∀ B F, ready197 v w F B → escape197 B F := by
  rcases selectedV7194Milnor y with a|⟨γ,e,k,g⟩
  · exact Or.inl a
  refine Or.inr ⟨γ,e,k,?_⟩
  intro v w l r B F h
  apply (selectedV7197Escape B h).mp
  intro b
  exact g v w l r B _ (fun x => selectedV7196Window B x ((selectedV7179Local B).mp b x))
    (selectedV7196Finite B)

theorem selectedV7197Panels (h : saturated197 P) (x : T₈) (l : ¬ fixed183 P x)
    (p : Panels (fun _ => fibre182 P Set.univ x)) :
    ∃! a : Link → Bool → I → X₀, panelsOf (A := fun _ => Bool → I → X₀) a =
        (fun f c k => read182 P Set.univ x (p f c k)) := by
  apply (selectedV7188Panels P _ x p).mp
  exact fun _ _ _ _ _ => (selectedV7197Code P Set.univ x _ _).mp
    ((selectedV7197Orbit P h x).mp l _ _)

theorem selectedV7197Higher (K : SSet.{0}) {J A : Type} [TopologicalSpace A] [CompactSpace A]
    (d : J → ℕ) (f : A → ∀ j, Δ[d j] ⟶ S₆ K)
    (R : ∀ i j, (⦋d i⦌ ⟶ ⦋d j⦌) → Prop)
    {L : Type} (C : L → Set A) (cl : ∀ l, IsClosed (C l))
    (b : ∀ a, (∀ l, a ∈ C l) → ∀ i j e, R i j e → SSet.stdSimplex.{0}.map e ≫ f a j = f a i)
    (c : ∀ j S, IsClosed (setOf fun a => test176 K (f a j) S))
    (p : ∀ (E : Finset L) (M : Finset (Σ j, Finset (S₂ (d j)))), ∃ a,
      (∀ l ∈ E, a ∈ C l) ∧ ∀ t ∈ M, test176 K (f a t.1) t.2) :
    ∃ (a : A) (H : ∀ j, Δ[d j] ⟶ K), (∀ l, a ∈ C l) ∧ (∀ j, H j ≫ U₆ K = f a j) ∧
      ∀ i j e, R i j e → SSet.stdSimplex.{0}.map e ≫ H j = H i := by
  let Z := ⋂ l, C l
  letI : CompactSpace (↥Z) := isCompact_iff_compactSpace.mp (isClosed_iInter cl).isCompact
  have q (M : Finset (Σ j, Finset (S₂ (d j)))) :
      ∃ a : ↥Z, ∀ t ∈ M, test176 K (f a.val t.1) t.2 := by
    let D := ⋂ t ∈ M, setOf fun a => test176 K (f a t.1) t.2
    have h : IsClosed D := isClosed_iInter fun t => isClosed_iInter fun _ => c t.1 t.2
    have r (E : Finset L) : (D ∩ ⋂ l ∈ E, C l).Nonempty := by
      obtain ⟨a,m,k⟩ := p E M
      exact ⟨a,Set.mem_iInter.mpr fun t => Set.mem_iInter.mpr (k t),
        Set.mem_iInter.mpr fun l => Set.mem_iInter.mpr (m l)⟩
    obtain ⟨a,m,k⟩ := h.isCompact.inter_iInter_nonempty C cl r
    exact ⟨⟨a,k⟩,fun t e => Set.mem_iInter.mp (Set.mem_iInter.mp m t) e⟩
  obtain ⟨a,H,h,g⟩ := selectedV7196Higher K d (fun a : ↥Z => f a.val) R
    (fun a => b a.val (Set.mem_iInter.mp a.property))
    (fun j S => (c j S).preimage continuous_subtype_val) q
  exact ⟨a.val,H,Set.mem_iInter.mp a.property,h,g⟩

#print axioms selectedV7197Code
#print axioms selectedV7197Transport
#print axioms selectedV7197Separate
#print axioms selectedV7197Chain
#print axioms selectedV7197Max
#print axioms selectedV7197Maximal
#print axioms selectedV7197Inside
#print axioms selectedV7197Restrict
#print axioms selectedV7197Saturated
#print axioms selectedV7197Repair
#print axioms selectedV7197Spectrum
#print axioms selectedV7197Fixed
#print axioms selectedV7197Rigid
#print axioms selectedV7197Orbit
#print axioms selectedV7197Side
#print axioms selectedV7197Base
#print axioms selectedV7197Closed
#print axioms selectedV7197Diagonal
#print axioms selectedV7197Switch
#print axioms selectedV7197Half
#print axioms selectedV7197Zone
#print axioms selectedV7197Seam
#print axioms selectedV7197Keep
#print axioms selectedV7197Ready
#print axioms selectedV7197Tracks
#print axioms selectedV7197Escape
#print axioms selectedV7197Cover
#print axioms selectedV7197Kernel
#print axioms selectedV7197NoGo
#print axioms selectedV7197Cost
#print axioms selectedV7197Stop
#print axioms selectedV7197Milnor
#print axioms selectedV7197Panels
#print axioms selectedV7197Higher
end
end KUOS.Architecture.QiC60KanV7197
