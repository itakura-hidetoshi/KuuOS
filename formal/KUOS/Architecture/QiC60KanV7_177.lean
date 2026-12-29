import KUOS.Architecture.QiC60KanV7_176
import KUOS.Architecture.DependentOriginationEtaV139

/-! Incidence potentials, minimal failures, two legs and testable spheres.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7177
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







section Incidence
variable {q : K _⦋m⦌} {p : K.nonDegenerate n} {x : S₂ m}
local notation "Occ" => SelectedV7158Occurrence (K := K) q p x

def shared177 (a : Occ) (i : Fin (n+1)) : Prop :=
  ∃ b : Occ, b ≠ a ∧ ∃ j : Fin (n+1), a.val i = b.val j

def weight177 (a : Occ) : G₀ :=
  a₀ ((Finset.univ.filter (shared177 a)).card : ℤ)

theorem selectedV7177Shared (s : Equiv.Perm Occ)
    (h : s ∈ selectedV7159Incidence (K := K) q p x) (a : Occ) (i : Fin (n+1)) :
    shared177 (s a) i ↔ shared177 a i := by
  constructor
  · rintro ⟨b,e,j,k⟩
    obtain ⟨c,rfl⟩ := s.surjective b
    exact ⟨c,fun u => e (congrArg s u),j,(h a c i j).mp k⟩
  rintro ⟨b,e,j,k⟩
  exact ⟨s b,fun u => e (s.injective u),j,(h a b i j).mpr k⟩

theorem selectedV7177Invariant (s : Equiv.Perm Occ)
    (h : s ∈ selectedV7159Incidence (K := K) q p x) (a : Occ) :
    weight177 (s a) = weight177 a := by
  have k : shared177 (s a) = shared177 a :=
    funext fun i => propext (selectedV7177Shared s h a i)
  unfold weight177
  rw [k]

theorem selectedV7177Edges (a : Occ) :
    ∃ F : Occ → Γ₈, C₉ (F a) = 0 ∧
      (∀ i j, C₉ (edge174 F i j) = diff176 weight177 i j) ∧
      ∀ s ∈ selectedV7159Incidence (K := K) q p x, ∀ i j,
        stage171 (edge174 F i j) (edge174 F (s i) (s j)) := by
  obtain ⟨F,z,_,e⟩ := selectedV7176Realize weight177 a
  refine ⟨F,z,e,?_⟩
  intro s h i j
  rw [selectedV7171Stage,e,e]
  unfold diff176
  rw [selectedV7177Invariant s h i,selectedV7177Invariant s h j]

theorem selectedV7177Vertex {v : K.nonDegenerate 0}
    (a : SelectedV7158Occurrence (K := K) q v x) : weight177 a = 0 := by
  have e : shared177 a = fun _ => False := by
    funext i
    apply propext
    constructor
    · rintro ⟨b,h,j,k⟩
      apply h
      apply Subtype.ext
      apply ConcreteCategory.hom_ext
      intro t
      change Fin 1 at t
      change b.val t = a.val t
      rw [Subsingleton.elim t j]
      have uniq : ∀ u v : Fin 1, u = v := fun u v => Subsingleton.elim u v
      have ij : i = j := uniq i j
      rw [ij] at k
      exact k.symm
    exact False.elim
  unfold weight177
  rw [e]
  simp

end Incidence

section Minimal
variable {d : Fin n → ℕ} {q : ∀ j, (N₂) _⦋d j⦌}
  {G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))}

def blocked177 (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
    (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))) (U : Finset T₈) : Prop :=
  ∀ S, safe176 d q G S → ∃ x ∈ U, ¬ hits176 G S x

def minimal177 (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
    (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))) (U : Finset T₈) : Prop :=
  blocked177 d q G U ∧ ∀ V : Finset T₈, V ⊂ U → ¬ blocked177 d q G V

theorem selectedV7177Minimal {U : Finset T₈} (b : blocked177 d q G U) :
    ∃ V ⊆ U, minimal177 d q G V := by
  let A := U.powerset.filter (blocked177 d q G)
  have h : A.Nonempty := ⟨U,Finset.mem_filter.mpr ⟨Finset.mem_powerset.mpr (fun _ e => e),b⟩⟩
  obtain ⟨V,k,l⟩ := Finset.exists_min_image A Finset.card h
  obtain ⟨r,t⟩ := Finset.mem_filter.mp k
  have e := Finset.mem_powerset.mp r
  refine ⟨V,e,t,?_⟩
  intro W u w
  have m₁ : W ∈ A := Finset.mem_filter.mpr
    ⟨Finset.mem_powerset.mpr (fun _ i => e (u.1 i)),w⟩
  exact (not_lt_of_ge (l W m₁)) (Finset.card_lt_card u)

theorem selectedV7177Private (U : Finset T₈) :
    minimal177 d q G U ↔ blocked177 d q G U ∧
      ∀ x ∈ U, ∃ S, safe176 d q G S ∧ ¬ hits176 G S x ∧
        ∀ y ∈ U, y ≠ x → hits176 G S y := by
  constructor
  · rintro ⟨b,h⟩
    refine ⟨b,?_⟩
    intro x hx
    have k := h (U.erase x) (Finset.erase_ssubset hx)
    have ex : ∃ S, safe176 d q G S ∧ ∀ y ∈ U.erase x, hits176 G S y := by
      by_contra z
      apply k
      intro S a
      by_contra t
      exact z ⟨S,a,fun y v => Classical.byContradiction (fun w => t ⟨y,v,w⟩)⟩
    obtain ⟨S,a,l⟩ := ex
    obtain ⟨y,u,e⟩ := b S a
    have f : y = x := Classical.byContradiction (fun j => e (l y (Finset.mem_erase.mpr ⟨j,u⟩)))
    subst y
    exact ⟨S,a,e,fun z v w => l z (Finset.mem_erase.mpr ⟨w,v⟩)⟩
  rintro ⟨b,h⟩
  refine ⟨b,?_⟩
  intro V k l
  obtain ⟨x,a,e⟩ := Finset.not_subset.mp k.2
  obtain ⟨S,w,_,f⟩ := h x a
  obtain ⟨y,u,t⟩ := l S w
  exact t (f y (k.1 u) (fun j => e (j ▸ u)))

theorem selectedV7177Bound {U : Finset T₈} (h : minimal177 d q G U) :
    U.card ≤ 2 ^ n := by
  choose S k using fun x : ↥U => ((selectedV7177Private U).mp h).2 x.val x.property
  have inj : Function.Injective S := by
    intro x y e
    by_contra t
    have l := (k y).2.2 x.val x.property (fun b => t (Subtype.ext b))
    rw [← e] at l
    exact (k x).2.1 l
  simpa only [Fintype.card_coe,Fintype.card_finset,Fintype.card_fin] using
    Fintype.card_le_of_injective S inj

theorem selectedV7177Bounded
    (h : ∀ U : Finset T₈, U.card ≤ 2 ^ n →
      ∃ S, safe176 d q G S ∧ ∀ x ∈ U, hits176 G S x) :
    ∃ S, safe176 d q G S ∧ ∀ x, hits176 G S x := by
  apply selectedV7176Prune
  intro U
  by_contra e
  have b : blocked177 d q G U := by
    intro S a
    by_contra z
    exact e ⟨S,a,fun x k => Classical.byContradiction (fun v => z ⟨x,k,v⟩)⟩
  obtain ⟨V,_,m₁⟩ := selectedV7177Minimal b
  obtain ⟨S,a,f⟩ := h V (selectedV7177Bound m₁)
  obtain ⟨x,k,t⟩ := m₁.1 S a
  exact t (f x k)

theorem selectedV7177Witness {δ ε : Γ₈} (e : C₉ δ ≠ C₉ ε) (b : raw175 δ ε d q G) :
    ∃ U : Finset T₈, minimal177 d q G U ∧ U.card ≤ 2 ^ n := by
  obtain ⟨U,h⟩ := selectedV7176Obstruction e b
  obtain ⟨V,_,k⟩ := selectedV7177Minimal (d := d) (q := q) (G := G) (U := U) h
  exact ⟨V,k,selectedV7177Bound k⟩

def leg177 (δ : Γ₈) (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
    (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))) : Prop :=
  (∀ j x u v, (x,u,v) ∈ G j → R₇ N₂ (q j) u = e₈ δ x ∧ (x ∈ b₉ → u = v)) ∧
  ∀ U : Finset T₈, U.card ≤ 2 ^ n → ∃ S, safe176 d q G S ∧ ∀ x ∈ U, hits176 G S x

theorem selectedV7177Leg {δ : Γ₈} (h : leg177 δ d q G) :
    ∃ p : Γ₈, voted175 δ p ∧ ∀ x, ∃ j u v, (x,u,v) ∈ G j ∧ R₇ N₂ (q j) v = e₈ p x := by
  obtain ⟨S,a,b⟩ := selectedV7177Bounded h.2
  obtain ⟨H,k,_⟩ := selectedV7176Glue a b
  let F : C(T₈,X₀) := ⟨fun x => H (1,x),H.continuous.comp (continuous_const.prodMk continuous_id)⟩
  have endpt (j x u v) (l : (x,u,v) ∈ restrict176 G S j) : R₇ N₂ (q j) v = F x := by
    change R₇ N₂ (q j) v = H (1,x)
    rw [k j x u v (subset_closure l),(L₇ u v).target]
  have rim (x) (e : x ∈ b₉) : F x = o₀ := by
    obtain ⟨j,t,u,v,l⟩ := b x
    rw [← endpt j x u v ⟨t,l⟩,← (h.1 j x u v l).2 e,(h.1 j x u v l).1]
    exact selectedV7146Rim δ x e
  obtain ⟨p,r⟩ := selectedV7139Represent F rim
  refine ⟨p,?_,?_⟩
  · apply selectedV7175Vote.mpr
    have cov : ∀ x, ∃ j u v, (x,u,v) ∈ restrict176 G S j := by
      intro x
      obtain ⟨j,t,u,v,l⟩ := b x
      exact ⟨j,u,v,t,l⟩
    refine ⟨n,d,q,restrict176 G S,cov,?_,(selectedV7167Exact d q _ cov).mp
      ⟨H,fun j x u v l => k j x u v (subset_closure l)⟩⟩
    intro j x u v l
    rw [r]
    exact ⟨(h.1 j x u v l.2).1,endpt j x u v l,(h.1 j x u v l.2).2⟩
  intro x
  obtain ⟨j,t,u,v,l⟩ := b x
  rw [r]
  exact ⟨j,u,v,l,endpt j x u v ⟨t,l⟩⟩

end Minimal

def bridge177 (δ ε : Γ₈) : Prop :=
  ∃ (n m : ℕ) (d : Fin n → ℕ) (e : Fin m → ℕ)
    (q : ∀ j, N₂ _⦋d j⦌) (r : ∀ i, N₂ _⦋e i⦌)
    (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j)))
    (B : ∀ i, Set (T₈ × S₂ (e i) × S₂ (e i))),
    leg177 δ d q G ∧ leg177 ε e r B ∧
    ∀ x j i u v w z, (x,u,v) ∈ G j → (x,w,z) ∈ B i → R₇ N₂ (q j) v = R₇ N₂ (r i) z

theorem selectedV7177Middle {δ ε : Γ₈} (h : bridge177 δ ε) :
    ∃ p : Γ₈, voted175 δ p ∧ voted175 ε p := by
  obtain ⟨n,m,d,e,q,r,G,B,a,b,c⟩ := h
  obtain ⟨p,l,f⟩ := selectedV7177Leg a
  obtain ⟨y,t,g⟩ := selectedV7177Leg b
  have k : e₈ y = e₈ p := by
    apply ContinuousMap.ext
    intro x
    obtain ⟨j,u,v,i₁,i₂⟩ := f x
    obtain ⟨i,w,z,j₁,j₂⟩ := g x
    exact j₂.symm.trans ((c x j i u v w z i₁ j₁).symm.trans i₂)
  refine ⟨p,l,?_⟩
  obtain ⟨N,D,Q,A,⟨cov,rim⟩,obs⟩ := t
  refine ⟨N,D,Q,A,⟨cov,?_⟩,obs⟩
  rw [← k]
  exact rim

theorem selectedV7177Meet {v w : Γ₈} (b : bridge177 (normalized173 v) (normalized173 w)) :
    C₉ v = C₉ w := by
  obtain ⟨p,l,r⟩ := selectedV7177Middle b
  have a := (selectedV7171Stage _ _).mp (selectedV7174Patch (selectedV7175Vote.mp l))
  have t := (selectedV7171Stage _ _).mp (selectedV7174Patch (selectedV7175Vote.mp r))
  have e := a.trans t.symm
  unfold normalized173 at e
  rw [selectedV7159Add,selectedV7159Add] at e
  exact add_right_cancel e

theorem selectedV7177Powers {γ u v w : Γ₈} (k : SelectedV7139Closed γ)
    (h : track172 γ u) (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (b : bridge177 (normalized173 v) (normalized173 w)) :
    spherical173 (sq172 u) ∧ spherical173 (cube172 u) :=
  (selectedV7174Collision k h l r).mp ((selectedV7171Stage _ _).mpr (selectedV7177Meet b))

theorem selectedV7177Kernel (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ v w : Γ₈, track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      bridge177 (normalized173 v) (normalized173 w)) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7173Kernel
  intro γ k
  obtain ⟨v,w,l,r,b⟩ := data γ k
  let q : N₂ _⦋2⦌ := selectedV7124Base 2
  exact ⟨v,w,q,l,r,(selectedV7172Support v w q).mpr (congrArg ρ₇ (selectedV7177Meet b))⟩

abbrev point177 : N₂ _⦋0⦌ := selectedV7124Base 0
abbrev base177 : (S₆ N₂) _⦋0⦌ := (U₆ N₂).app (op ⦋0⦌) point177
local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

def rep177 (z : ℤ) : P₂ := selectedV7151Unit (selectedV7124Sphere z)

theorem selectedV7177Pass (z : ℤ) :
    val₂ (rep177 z) = a₀ z ∧ ∀ s, test176 N₂ (rep177 z).map s := by
  refine ⟨rfl,?_⟩
  exact (selectedV7175Strict N₂ (rep177 z).map).mp
    ⟨(selectedV7124Sphere z).map,rfl,fun y h => selectedV7145Faithful N₂ y (selectedV7124Sphere z).map h⟩

theorem selectedV7177Classify (f : P₂) :
    (∀ s, test176 N₂ f.map s) ↔ f = rep177 (d₈ (val₂ f)) := by
  constructor
  · intro h
    have k := (selectedV7175Strict N₂ f.map).mpr h
    obtain ⟨g,rfl,_⟩ := (selectedV7151Rep (K := N₂) (x := point177) f).mpr ((selectedV7149Top N₂ f.map).mp
      ((selectedV7146Descent N₂ f.map).mp k))
    obtain ⟨z,rfl⟩ := selectedV7124Bijection.2 g
    change rep177 z = rep177 (d₈ (val₂ (rep177 z)))
    rw [(selectedV7177Pass z).1,selectedV7138Retract]
  intro e
  have k := (selectedV7177Pass (d₈ (val₂ f))).2
  exact (congrArg (fun r : P₂ => ∀ s, test176 N₂ r.map s) e).mpr k

theorem selectedV7177Image (y : G₀) :
    (∃ f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s) ↔ a₀ (d₈ y) = y := by
  constructor
  · rintro ⟨f,rfl,h⟩
    exact (selectedV7177Pass (d₈ (val₂ f))).1.symm.trans
      (congrArg (fun r : P₂ => val₂ r) ((selectedV7177Classify f).mp h).symm)
  intro h
  exact ⟨rep177 (d₈ y),(selectedV7177Pass (d₈ y)).1.trans h,(selectedV7177Pass (d₈ y)).2⟩

theorem selectedV7177Comparison :
    (∀ y : G₀, ∃ f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s) ↔
      ∀ y, d₈ y = 0 → y = 0 := by
  constructor
  · intro h y e
    have k := (selectedV7177Image y).mp (h y)
    rw [e,map_zero] at k
    exact k.symm
  intro h y
  obtain ⟨z,rfl⟩ := (selectedV7138Complete.mpr h).2 y
  exact ⟨rep177 z,selectedV7177Pass z⟩

theorem selectedV7177Boundary (z w : ℤ) (i : Fin 3) :
    stdSimplex.δ i ≫ (rep177 z).map = stdSimplex.δ i ≫ (rep177 w).map := by
  rw [SSet.PtSimplex.δ_map,SSet.PtSimplex.δ_map]

theorem selectedV7177Separate : Function.Injective rep177 := by
  intro z w e
  have k := congrArg (fun r : P₂ => d₈ (val₂ r)) e
  simpa only [(selectedV7177Pass z).1,(selectedV7177Pass w).1,selectedV7138Retract] using k

theorem selectedV7177Spine :
    ¬ Function.Injective (fun f : P₂ =>
      (stdSimplex.δ (0 : Fin 3) ≫ f.map, stdSimplex.δ (2 : Fin 3) ≫ f.map)) := by
  intro h
  have e : (0 : ℤ) = 1 := selectedV7177Separate (@h (rep177 0) (rep177 1)
    (Prod.ext (selectedV7177Boundary 0 1 0) (selectedV7177Boundary 0 1 2)))
  exact zero_ne_one e

#print axioms selectedV7177Shared
#print axioms selectedV7177Invariant
#print axioms selectedV7177Edges
#print axioms selectedV7177Vertex
#print axioms selectedV7177Minimal
#print axioms selectedV7177Private
#print axioms selectedV7177Bound
#print axioms selectedV7177Bounded
#print axioms selectedV7177Witness
#print axioms selectedV7177Leg
#print axioms selectedV7177Middle
#print axioms selectedV7177Meet
#print axioms selectedV7177Powers
#print axioms selectedV7177Kernel
#print axioms selectedV7177Pass
#print axioms selectedV7177Classify
#print axioms selectedV7177Image
#print axioms selectedV7177Comparison
#print axioms selectedV7177Boundary
#print axioms selectedV7177Separate
#print axioms selectedV7177Spine
end
end KUOS.Architecture.QiC60KanV7177
