import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_186
import KUOS.Architecture.DependentOriginationEtaV139

/-! Maximal diagonal patches, boundary contacts and exterior obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7187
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



def diag187 (δ ε : Γ₈) := interior {y | e₈ δ y = e₈ ε y}

theorem selectedV7187Maximal (x : T₈) :
    x ∈ diag187 δ ε ↔ ∃ U : Set T₈, IsOpen U ∧ x ∈ U ∧ ∀ y ∈ U, e₈ δ y = e₈ ε y := by
  constructor
  · exact fun h => ⟨diag187 δ ε,isOpen_interior,h,fun _ k => interior_subset (s := {y | e₈ δ y = e₈ ε y}) k⟩
  rintro ⟨U,o,m,h⟩
  exact interior_maximal (fun y k => h y k) o m

theorem selectedV7187Generate (δ ε : Γ₈) :
    ∃ R : Plan178 δ ε, Dense (bulk182 R) ∧ diag187 δ ε ⊆ bulk182 R ∧
      ∀ y ∈ diag187 δ ε, ∀ b t, obs181 R b t y = e₈ δ y := by
  obtain ⟨A,d⟩ := selectedV7182Bulk δ ε
  let S := diag187 δ ε
  have o : IsOpen S := isOpen_interior
  obtain ⟨R,l,_,s,k⟩ := selectedV7185Collapse A S o (fun _ h => interior_subset (s := {y | e₈ δ y = e₈ ε y}) h)
  have a : S ⊆ bulk182 R := interior_maximal (fun y m => s y m) o
  refine ⟨R,?_,a,l⟩
  have i : bulk182 A ∩ interior Sᶜ ⊆ bulk182 R := by
    apply interior_maximal _ (isOpen_interior.inter isOpen_interior)
    intro y h
    apply k y (interior_subset h.1)
    intro f
    exact False.elim ((show y ∈ (closure S)ᶜ by rw [← interior_compl]; exact h.2) f.1)
  intro x
  apply mem_closure_iff.mpr
  intro W w m
  obtain ⟨y,b,c⟩ := mem_closure_iff.mp (selectedV7185Dense S x) W w m
  rcases c with r|r
  · exact ⟨y,b,a r⟩
  obtain ⟨z,⟨p,q⟩,u⟩ := mem_closure_iff.mp (d y) _ (w.inter isOpen_interior) ⟨b,r⟩
  exact ⟨z,p,i ⟨u,q⟩⟩

theorem selectedV7187Overlap (Q : Plan178 δ ε) (x : T₈)
    (p : ∀ y ∈ diag187 δ ε, ∀ b t, obs181 P b t y = e₈ δ y)
    (q : ∀ y ∈ diag187 δ ε, ∀ b t, obs181 Q b t y = e₈ δ y)
    (m : x ∈ closure (diag187 δ ε)) (l : stable179 P x) (r : stable179 Q x) :
    ∀ b, ∀ t ∈ times, obs181 P b t x = obs181 Q b t x := by
  intro b t a
  exact selectedV7186Limit P Q x l r b t a
    (closure_mono (fun y h => (p y h b t).trans (q y h b t).symm) m)

theorem selectedV7187Conflict :
    ∃ A B : Plan178 (Path.refl z₀) (Path.refl z₀), good178 B ∧
      ∃ t ∈ times, ∃ V : Set T₈, IsOpen V ∧ V.Nonempty ∧
        ∀ y ∈ V, stable179 A y ∧ stable179 B y ∧ obs181 A false t y ≠ obs181 B false t y := by
  obtain ⟨A,B,p,_,d,g,z,_,_,h⟩ := selectedV7184Counterexample
  have s := (selectedV7179Local B).mp g
  obtain ⟨t,a,u⟩ := selectedV7185Right A B z p h (s z)
  obtain ⟨x,_,m⟩ := mem_closure_iff.mp u Set.univ isOpen_univ (Set.mem_univ z)
  have o : IsOpen (change185 A B false t) := isOpen_interior
  obtain ⟨y,b,c⟩ := mem_closure_iff.mp (d x) _ o m
  exact ⟨A,B,g,t,a,change185 A B false t ∩ bulk182 A,o.inter isOpen_interior,
    ⟨y,b,c⟩,fun w k => ⟨interior_subset k.2,s w,interior_subset k.1⟩⟩

def contact187 (S : Set T₈) : Prop :=
  ∀ x ∈ frontier S, ∀ b, ∀ t ∈ times,
    x ∈ closure {y | y ∈ trace182 P ∧ obs181 P b t y = e₈ δ y}

theorem selectedV7187Rim (S : Set T₈) (h : frontier S ⊆ b₉) : contact187 P S := by
  intro x m b t _
  exact subset_closure ⟨Or.inr (h m),selectedV7185Rim P x (h m) b t⟩

theorem selectedV7187Boundary (d : Dense (bulk182 P)) (S : Set T₈)
    (o : IsOpen S) (c : ∀ x, fixed183 P x → x ∈ S) (h : contact187 P S) :
    boundary186 P S := by
  obtain ⟨R,l,_,k⟩ := selectedV7186Normalize P d
  intro x m u b t a
  have s := (k x).mpr (fun f => m.2 (by rw [o.interior_eq]; exact c x f))
  obtain ⟨j,v,p⟩ := u
  change R₇ N₂ (P.cell j) (value181 P j b t v) = _
  rw [selectedV7181Limit P _ l s j v p b t a]
  let D := {y | y ∈ trace182 P ∧ obs181 P b t y = e₈ δ y}
  let F := ⋃ i, Prod.fst '' closure (raw181 P D i)
  have cl : IsClosed F := isClosed_iUnion_of_finite fun i =>
    ((isClosed_closure (s := raw181 P D i)).isCompact.image continuous_fst).isClosed
  have sub : D ⊆ F := fun y e => Set.mem_iUnion.mpr
    ⟨P.idx y,⟨y,data181 P (P.idx y) y⟩,subset_closure ⟨e,rfl,rfl⟩,rfl⟩
  obtain ⟨j,⟨y,u⟩,hl,he⟩ := Set.mem_iUnion.mp (closure_minimal sub cl (h x m b t a))
  change y = x at he
  subst y
  refine (selectedV7185Limit P D s j u hl b t a
    (Filter.Eventually.of_forall fun y hy => l y hy.1 b t a)).symm.trans ?_
  let f := e₈ δ
  let g := value181 P j b t
  have c : ContinuousAt f x := (e₈ δ).continuous.continuousAt
  have m : (x,g u) ∈ closure ((fun z : T₈ × Triple j => (z.1,g z.2)) '' raw181 P D j) :=
    image_closure_subset_closure_image
      (continuous_fst.prodMk ((selectedV7181Value P j b t).comp continuous_snd)) ⟨(x,u),hl,rfl⟩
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
  have hd : ∀ᶠ y in 𝓝 x, y ∈ D → obs181 P b t y = e₈ δ y :=
    Filter.Eventually.of_forall fun _ h₁ => h₁.2
  have p : ((f ⁻¹' ((R₇ N₂ (P.cell j)) '' S)ᶜ) ∩
      {v | v ∈ D → obs181 P b t v = e₈ δ v}) ×ˢ S ∈ 𝓝 (x,g u) := by
    rw [nhds_prod_eq]
    exact Filter.prod_mem_prod (Filter.inter_mem y hd) k
  obtain ⟨_,⟨⟨hy,eq⟩,hs⟩,⟨v,r⟩,⟨d,e,hr⟩,rfl⟩ := mem_closure_iff_nhds.mp m _ p
  change r = data181 P j v at hr
  subst r
  apply hy
  refine ⟨_,hs,?_⟩
  change R₇ N₂ (P.cell j) (value181 P j b t (data181 P j v)) = e₈ δ v
  change P.idx v = j at e
  subst j
  exact eq d


theorem selectedV7187Repair (d : Dense (bulk182 P)) (S : Set T₈)
    (o : IsOpen S) (a : S ⊆ diag187 δ ε)
    (c : ∀ x, fixed183 P x → x ∈ S) (h : contact187 P S) :
    ∃ R : Plan178 δ ε, good178 R ∧ ∀ y ∈ S, ∀ b t, obs181 R b t y = e₈ δ y := by
  obtain ⟨R,l,_,k⟩ := selectedV7186Repair P d S o (fun _ m => interior_subset (s := {y | e₈ δ y = e₈ ε y}) (a m))
    (selectedV7187Boundary P d S o c h)
  refine ⟨R,(selectedV7179Local R).mpr ?_,l⟩
  intro y
  by_contra e
  exact (k y e).2 (c y (k y e).1)

theorem selectedV7187Exterior {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    ∃ A : Plan178 (normalized173 v) (normalized173 w), Dense (bulk182 A) ∧
      ∃ x ∉ diag187 (normalized173 v) (normalized173 w), fixed183 A x ∧
        ∀ S : Set T₈, Dense S → b₉ ⊆ S →
          ∃ a b : fibre182 A S x, ¬ ∃ s ∈ group182 A S x, s a = b := by
  obtain ⟨A,d,i,_⟩ := selectedV7187Generate (normalized173 v) (normalized173 w)
  obtain ⟨x,n,f⟩ := selectedV7182Localize e l r A d
  obtain ⟨m,k,_⟩ := selectedV7182Trace A d
  refine ⟨A,d,x,fun h => n (i h),(selectedV7183Fixed A x d).mpr (f _ m k),?_⟩
  intro S u b
  obtain ⟨a,j⟩ := not_forall.mp (mt (selectedV7182Transitive A S x).mpr (f S u b))
  exact ⟨a,not_forall.mp j⟩

def seams187 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (A : Plan178 (normalized173 v) (normalized173 w)) (S : Set T₈),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ Dense (bulk182 A) ∧
      IsOpen S ∧ S ⊆ diag187 (normalized173 v) (normalized173 w) ∧
      (∀ x, fixed183 A x → x ∈ S) ∧ contact187 A S

theorem selectedV7187Reduction (h : seams187) : residual182 := by
  intro γ c
  obtain ⟨v,w,A,S,l,r,d,o,a,f,k⟩ := h γ c
  obtain ⟨R,g,_⟩ := selectedV7187Repair A d S o a f k
  have all : ∀ x, x ∈ bulk182 R := by
    intro x
    exact interior_maximal (fun y _ => (selectedV7179Local R).mp g y) isOpen_univ (Set.mem_univ x)
  exact ⟨v,w,R,l,r,fun x => subset_closure (all x),fun x n => False.elim (n (all x))⟩

theorem selectedV7187Kernel (h : seams187) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) :=
  selectedV7182Kernel (selectedV7187Reduction h)

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7187Comparison (h : seams187) :
    (∀ γ : Γ₈, γ.Homotopic (w₀ (d₈ (C₉ γ)))) ∧ Function.Bijective a₀ ∧
      ∀ y : G₀, ∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s :=
  selectedV7182Standard (selectedV7187Reduction h)

theorem selectedV7187Finite {B : Type} [Finite B] (label : P₂ → B) :
    ∃ f g : P₂, (∀ s, test176 N₂ f.map s) ∧ (∀ s, test176 N₂ g.map s) ∧
      label f = label g ∧ stdSimplex.δ (0 : Fin 3) ≫ f.map = stdSimplex.δ (0 : Fin 3) ≫ g.map ∧
      stdSimplex.δ (2 : Fin 3) ≫ f.map = stdSimplex.δ (2 : Fin 3) ≫ g.map ∧ f ≠ g := by
  by_contra n
  have i := (selectedV7182Spine label).mp (fun f g a b e l r => by
    by_contra q
    exact n ⟨f,g,a,b,e,l,r,q⟩)
  haveI : Finite ℤ := Finite.of_injective _ i
  exact not_finite ℤ

#print axioms selectedV7187Maximal
#print axioms selectedV7187Generate
#print axioms selectedV7187Overlap
#print axioms selectedV7187Conflict
#print axioms selectedV7187Rim
#print axioms selectedV7187Boundary
#print axioms selectedV7187Repair
#print axioms selectedV7187Exterior
#print axioms selectedV7187Reduction
#print axioms selectedV7187Kernel
#print axioms selectedV7187Comparison
#print axioms selectedV7187Finite
end
end KUOS.Architecture.QiC60KanV7187
