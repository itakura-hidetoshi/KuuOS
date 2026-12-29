import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_182
import KUOS.Architecture.DependentOriginationEtaV139

/-! Simultaneous transport of limiting readings and persistent separation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7183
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

def chart183 (i : Fin P.size) (b : Bool) (t : I) : C(Triple i,X₀) :=
  ⟨fun u => R₇ N₂ (P.cell i) (value181 P i b t u),
    (R₇ N₂ (P.cell i)).continuous.comp (selectedV7181Value P i b t)⟩

variable (D : Set T₈)
def bridge183 (i j : Fin P.size) : Set ((T₈ × Triple i) × Triple j) :=
  {z | (z.1.1,z.2) ∈ closure (raw181 P D j)} ∩
    ⋂ b : Bool, ⋂ t : I, ⋂ _ : t ∈ times,
      {z | chart183 P j b t z.2 = chart183 P i b t z.1.2}

theorem selectedV7183Closed (i j : Fin P.size) : IsClosed (bridge183 P D i j) := by
  apply IsClosed.inter
  · exact isClosed_closure.preimage
      (show Continuous (fun z : (T₈ × Triple i) × Triple j => (z.1.1,z.2)) by fun_prop)
  refine isClosed_iInter fun b => isClosed_iInter fun t => isClosed_iInter fun _ => ?_
  exact (selectedV7167Graph (K := N₂) (chart183 P i b t) (P.cell j)).preimage
    ((continuous_snd.comp continuous_fst).prodMk ((selectedV7181Value P j b t).comp continuous_snd))

theorem selectedV7183Cover (d : Dense D) (k : b₉ ⊆ D) (i : Fin P.size) :
    closure (raw181 P (trace182 P) i) ⊆ ⋃ j, Prod.fst '' bridge183 P D i j := by
  obtain ⟨Q,h,r⟩ := selectedV7181Generate P D d k
  have m := selectedV7182Keep P k h r
  apply closure_minimal _ (isClosed_iUnion_of_finite fun j =>
    ((selectedV7183Closed P D i j).isCompact.image continuous_fst).isClosed)
  rintro ⟨y,u⟩ ⟨a,e,l⟩
  change P.idx y = i at e
  change u = data181 P i y at l
  subst u
  subst i
  obtain ⟨j,v,w,f⟩ := r y
  refine Set.mem_iUnion.mpr ⟨j,((y,data181 P (P.idx y) y),v),⟨w,?_⟩,rfl⟩
  refine Set.mem_iInter.mpr fun b => Set.mem_iInter.mpr fun t => Set.mem_iInter.mpr fun s => ?_
  exact (f b t).symm.trans (m y a b t s).symm

variable (x : T₈)
theorem selectedV7183Transport (d : Dense D) (k : b₉ ⊆ D)
    (u : fibre182 P (trace182 P) x) :
    ∃ v : fibre182 P D x, ∀ b t, read182 P D x v b t = read182 P (trace182 P) x u b t := by
  obtain ⟨i,a,l⟩ := u
  obtain ⟨j,⟨p,v⟩,⟨w,f⟩,e⟩ := Set.mem_iUnion.mp (selectedV7183Cover P D d k i l)
  change p = (x,a) at e
  subst p
  refine ⟨⟨j,v,w⟩,fun b => ?_⟩
  have h := Set.mem_iInter.mp f b
  unfold read182 value181
  exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr
    ⟨Set.mem_iInter.mp (Set.mem_iInter.mp h α₈) (by simp),
     Set.mem_iInter.mp (Set.mem_iInter.mp h β₈) (by simp)⟩

def spectrum183 := Set.range (read182 P D x)

theorem selectedV7183Least (d : Dense D) (k : b₉ ⊆ D) :
    spectrum183 P (trace182 P) x ⊆ spectrum183 P D x := by
  rintro _ ⟨u,rfl⟩
  obtain ⟨v,e⟩ := selectedV7183Transport P D x d k u
  exact ⟨v,funext fun b => funext (e b)⟩

theorem selectedV7183Intersection (d : Dense (bulk182 P)) :
    spectrum183 P (trace182 P) x =
      ⋂ S : Set T₈, ⋂ _ : Dense S, ⋂ _ : b₉ ⊆ S, spectrum183 P S x := by
  obtain ⟨a,b,_⟩ := selectedV7182Trace P d
  exact Set.Subset.antisymm (fun _ h => Set.mem_iInter.mpr fun S => Set.mem_iInter.mpr
    fun l => Set.mem_iInter.mpr fun r => selectedV7183Least P S x l r h)
    (fun _ h => Set.mem_iInter.mp (Set.mem_iInter.mp (Set.mem_iInter.mp h _) a) b)

theorem selectedV7183Generator (u v : fibre182 P D x) :
    Equiv.swap u v ∈ group182 P D x ↔ read182 P D x u = read182 P D x v := by
  constructor
  · intro h
    have f := (selectedV7182Orbit P D x u v).mp ⟨_,h,Equiv.swap_apply_left _ _⟩
    exact funext fun b => funext (f b)
  intro e z b t _
  by_cases h : z = u
  · subst z
    rw [Equiv.swap_apply_left,e]
  by_cases l : z = v
  · subst z
    rw [Equiv.swap_apply_right,e]
  rw [Equiv.swap_apply_of_ne_of_ne h l]

theorem selectedV7183Separate (h : ¬ compatible181 P D x) :
    ∃ f ∈ spectrum183 P D x, ∃ g ∈ spectrum183 P D x,
      ∃ b, ∃ t ∈ times, f b t ≠ g b t := by
  unfold compatible181 at h
  push Not at h
  obtain ⟨i,j,u,v,l,r,b,t,a,e⟩ := h
  exact ⟨_,⟨⟨i,u,l⟩,rfl⟩,_,⟨⟨j,v,r⟩,rfl⟩,b,t,a,e⟩

def fixed183 : Prop :=
  ∃ f g : Bool → I → X₀, (∃ b, ∃ t ∈ times, f b t ≠ g b t) ∧
    ∀ S : Set T₈, Dense S → b₉ ⊆ S → f ∈ spectrum183 P S x ∧ g ∈ spectrum183 P S x

theorem selectedV7183Fixed (d : Dense (bulk182 P)) :
    fixed183 P x ↔ ¬ compatible181 P (trace182 P) x := by
  obtain ⟨a,b,_⟩ := selectedV7182Trace P d
  constructor
  · rintro ⟨f,g,⟨i,t,_,e⟩,h⟩ c
    obtain ⟨⟨u,rfl⟩,⟨v,rfl⟩⟩ := h _ a b
    exact e ((selectedV7182Orbit P _ x u v).mp ((selectedV7182Transitive P _ x).mp c u v) i t)
  intro h
  obtain ⟨f,l,g,r,e⟩ := selectedV7183Separate P _ x h
  exact ⟨f,g,e,fun S m n => ⟨selectedV7183Least P S x m n l,selectedV7183Least P S x m n r⟩⟩


theorem selectedV7183Boundary (d : Dense (bulk182 P)) (h : fixed183 P x)
    (c : ContinuousAt (data181 P (P.idx x)) x) :
    x ∈ frontier {y | P.idx y = P.idx x} := by
  refine ⟨subset_closure (show x ∈ {y | P.idx y = P.idx x} from rfl),?_⟩
  intro e
  have a := mem_interior_iff_mem_nhds.mp e
  apply (selectedV7183Fixed P x d).mp h
  apply selectedV7181Necessary P _ (Q := P) (fun _ _ _ _ _ => rfl)
  apply (selectedV7181Stable P x).mpr
  intro b t _
  have l : ContinuousAt (fun y => R₇ N₂ (P.cell (P.idx x))
      (value181 P (P.idx x) b t (data181 P (P.idx x) y))) x :=
    (R₇ N₂ (P.cell (P.idx x))).continuous.continuousAt.comp
      ((selectedV7181Value P (P.idx x) b t).continuousAt.comp c)
  apply l.congr
  apply Filter.eventually_of_mem a
  intro y r
  change P.idx y = P.idx x at r
  change _ = R₇ N₂ (P.cell (P.idx y)) (value181 P (P.idx y) b t (data181 P (P.idx y) y))
  rw [r]

theorem selectedV7183Bit (h : fixed183 P x) (d : Dense D) (k : b₉ ⊆ D) :
    ∃ q : Bool → fibre182 P D x, Function.Injective (fun i => read182 P D x (q i)) := by
  obtain ⟨f,g,⟨b,t,_,e⟩,a⟩ := h
  obtain ⟨⟨u,rfl⟩,⟨v,rfl⟩⟩ := a D d k
  refine ⟨fun i => if i then u else v,?_⟩
  intro i j l
  cases i <;> cases j
  · rfl
  · exact False.elim (e (congrFun (congrFun l.symm b) t))
  · exact False.elim (e (congrFun (congrFun l b) t))
  · rfl

theorem selectedV7183Persistent {y : G₀} (h : d₈ y = 0) (e : y ≠ 0) :
    ∃ (γ v w : Γ₈) (A : Plan178 (normalized173 v) (normalized173 w)),
      C₉ γ = y ∧ SelectedV7139Closed γ ∧ track172 γ.symm v ∧
      track172 (sq172 γ).symm w ∧ Dense (bulk182 A) ∧
      ∃ z ∉ bulk182 A, fixed183 A z := by
  obtain ⟨γ,v,w,A,r,c,l,m,d,z,n,f⟩ := selectedV7182Witness h e
  refine ⟨γ,v,w,A,r,c,l,m,d,z,n,(selectedV7183Fixed A z d).mpr ?_⟩
  obtain ⟨a,b,_⟩ := selectedV7182Trace A d
  obtain ⟨u,t,g⟩ := f _ a b
  exact fun q => g ((selectedV7182Transitive A _ z).mp q u t)

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

def defect183 (y : G₀) := y - a₀ (d₈ y)

theorem selectedV7183Zero (y : G₀) : d₈ (defect183 y) = 0 := by
  rw [defect183,map_sub,selectedV7138Retract,sub_self]

theorem selectedV7183Milnor (y : G₀) :
    (∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s) ↔ defect183 y = 0 := by
  rw [selectedV7181Milnor,defect183,sub_eq_zero,eq_comm]

theorem selectedV7183Missing (y : G₀)
    (h : ¬ ∃ f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s) :
    ∃ (γ v w : Γ₈) (A : Plan178 (normalized173 v) (normalized173 w)),
      C₉ γ = defect183 y ∧ SelectedV7139Closed γ ∧ track172 γ.symm v ∧
      track172 (sq172 γ).symm w ∧ Dense (bulk182 A) ∧
      ∃ z ∉ bulk182 A, fixed183 A z :=
  selectedV7183Persistent (selectedV7183Zero y)
    (fun e => h ((selectedV7183Milnor y).mpr e).exists)

theorem selectedV7183Kernel
    (h : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (v w : Γ₈) (A : Plan178 (normalized173 v) (normalized173 w)),
        track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ Dense (bulk182 A) ∧
        ∀ z ∉ bulk182 A, ¬ fixed183 A z) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7182Kernel
  intro γ c
  obtain ⟨v,w,A,l,r,d,g⟩ := h γ c
  obtain ⟨a,b,_⟩ := selectedV7182Trace A d
  refine ⟨v,w,A,l,r,d,fun z n => ⟨_,a,b,?_⟩⟩
  exact of_not_not (fun e => g z n ((selectedV7183Fixed A z d).mpr e))

#print axioms selectedV7183Closed
#print axioms selectedV7183Cover
#print axioms selectedV7183Transport
#print axioms selectedV7183Least
#print axioms selectedV7183Intersection
#print axioms selectedV7183Generator
#print axioms selectedV7183Separate
#print axioms selectedV7183Fixed
#print axioms selectedV7183Boundary
#print axioms selectedV7183Bit
#print axioms selectedV7183Persistent
#print axioms selectedV7183Zero
#print axioms selectedV7183Milnor
#print axioms selectedV7183Missing
#print axioms selectedV7183Kernel
end
end KUOS.Architecture.QiC60KanV7183
