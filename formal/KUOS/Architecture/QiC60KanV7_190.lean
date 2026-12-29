import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_189
import KUOS.Architecture.DependentOriginationEtaV139

/-! Finite selectors, common carriers and the exact spectrum of active branches.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7190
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

theorem selectedV7190Join (q : N₂ _⦋m⦌) (r : N₂ _⦋n⦌) :
    ∃ (w : N₂ _⦋m+n+1⦌) (f : ⦋m⦌ ⟶ ⦋m+n+1⦌) (g : ⦋n⦌ ⟶ ⦋m+n+1⦌),
      (∀ i j, (f i).val < (g j).val) ∧
      (∀ (a b : S₂ m) t, R₇ N₂ w (L₇ (M₂ f a) (M₂ f b) t) = R₇ N₂ q (L₇ a b t)) ∧
      (∀ (a b : S₂ n) t, R₇ N₂ w (L₇ (M₂ g a) (M₂ g b) t) = R₇ N₂ r (L₇ a b t)) := by
  obtain ⟨w,f,g,l,h,k⟩ := selectedV7166Join q r
  refine ⟨w,f,g,k,?_,?_⟩
  · intro a b t
    rw [← selectedV7147Affine,← selectedV7143Unit,l]
  intro a b t
  rw [← selectedV7147Affine,← selectedV7143Unit,h]

def carrier190 (F G : I → X₀) : Prop :=
  ∃ (k : ℕ) (p : (N₂).nonDegenerate k) (a b : S₂ k),
    L₇ a b α₈ ∉ R₂ k ∧ L₇ a b β₈ ∉ R₂ k ∧
    ∀ t, F t = R₇ N₂ p.val (L₇ a b t) ∧ G t = R₇ N₂ p.val (L₇ a b t)

theorem selectedV7190Carrier (A B : Plan178 δ ε) (x : T₈) (b : Bool) :
    carrier190 (fun t => obs181 A b t x) (fun t => obs181 B b t x) ↔
      ∀ t ∈ times, obs181 A b t x = obs181 B b t x := by
  constructor
  · rintro ⟨_,_,_,_,_,_,k⟩ t _
    exact (k t).1.trans (k t).2.symm
  intro h
  have l : ∀ t, obs181 A b t x = obs181 B b t x := by
    unfold obs181 value181
    exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr ⟨h α₈ (by simp),h β₈ (by simp)⟩
  let u := data181 A (A.idx x) x
  obtain ⟨k,p,a,c,f,g,j⟩ := selectedV7168Carrier (K := N₂) (A.cell (A.idx x))
    (if b then u.1 else u.2.1) u.2.2
  exact ⟨k,p,a,c,g,j,fun t => ⟨f t,(l t).symm.trans (f t)⟩⟩

theorem selectedV7190Counter :
    ∃ A B : Plan178 (Path.refl z₀) (Path.refl z₀), good178 B ∧
      ∃ V : Set T₈, IsOpen V ∧ V.Nonempty ∧ ∀ x ∈ V, stable179 A x ∧ stable179 B x ∧
        ¬ carrier190 (fun t => obs181 A false t x) (fun t => obs181 B false t x) := by
  obtain ⟨A,B,g,t,a,V,o,n,h⟩ := selectedV7187Conflict
  refine ⟨A,B,g,V,o,n,?_⟩
  intro x m
  obtain ⟨l,r,k⟩ := h x m
  exact ⟨l,r,fun e => k ((selectedV7190Carrier A B x false).mp e t a)⟩

variable {J : Type} (A : J → Plan178 δ ε) (s : T₈ → J) (D : Set T₈) (x : T₈)

def active190 (i : J) := x ∈ closure {y | y ∈ D ∧ s y = i}
def regular190 : Prop := ∀ i, active190 s D x i → stable179 (A i) x
def aligned190 : Prop :=
  ∀ i j, active190 s D x i → active190 s D x j → ∀ b,
    carrier190 (fun t => obs181 (A i) b t x) (fun t => obs181 (A j) b t x)

def chosen190 : Prop := ∀ y b t, obs181 P b t y = obs181 (A (s y)) b t y

theorem selectedV7190Read (e : chosen190 P A s) (i : J)
    (a : stable179 (A i) x) (j : Fin P.size) (u : Triple j)
    (h : (x,u) ∈ closure (raw181 P {y | y ∈ D ∧ s y = i} j)) :
    ∀ b t, R₇ N₂ (P.cell j) (value181 P j b t u) = obs181 (A i) b t x := by
  intro b
  have g (t : I) (l : t ∈ times) :
      R₇ N₂ (P.cell j) (value181 P j b t u) = obs181 (A i) b t x := by
    apply selectedV7185Limit P _ a j u h b t l
    exact Filter.Eventually.of_forall fun y m => by rw [e y b t,m.2]
  unfold obs181 value181
  exact (selectedV7168Seam (K := N₂) _ _ _ _ _ _).mpr
    ⟨g α₈ (by simp),g β₈ (by simp)⟩

theorem selectedV7190Spectrum [Finite J] (e : chosen190 P A s) (r : regular190 A s D x)
    (F : Bool → I → X₀) :
    F ∈ spectrum183 P D x ↔ ∃ i, active190 s D x i ∧ (∀ b t, F b t = obs181 (A i) b t x) := by
  let E (i : J) := {y | y ∈ D ∧ s y = i}
  constructor
  · rintro ⟨⟨j,u,h⟩,rfl⟩
    have sub : raw181 P D j ⊆ ⋃ i, closure (raw181 P (E i) j) := by
      rintro ⟨y,v⟩ ⟨m,l,k⟩
      exact Set.mem_iUnion.mpr ⟨s y,subset_closure ⟨⟨m,rfl⟩,l,k⟩⟩
    obtain ⟨i,m⟩ := Set.mem_iUnion.mp (closure_minimal sub
      (isClosed_iUnion_of_finite fun _ => isClosed_closure) h)
    have a : active190 s D x i := by
      have w : Prod.fst '' raw181 P (E i) j ⊆ E i := by
        rintro _ ⟨z,k,rfl⟩
        exact k.1
      exact closure_mono w (image_closure_subset_closure_image continuous_fst ⟨(x,u),m,rfl⟩)
    exact ⟨i,a,selectedV7190Read P A s D x e i (r i a) j u m⟩
  rintro ⟨i,a,k⟩
  let V := ⋃ j, Prod.fst '' closure (raw181 P (E i) j)
  have cl : IsClosed V := isClosed_iUnion_of_finite fun j =>
    ((isClosed_closure (s := raw181 P (E i) j)).isCompact.image continuous_fst).isClosed
  have sub : E i ⊆ V := fun y m => Set.mem_iUnion.mpr
    ⟨P.idx y,⟨y,data181 P (P.idx y) y⟩,subset_closure ⟨m,rfl,rfl⟩,rfl⟩
  obtain ⟨j,⟨y,u⟩,m,z⟩ := Set.mem_iUnion.mp (closure_minimal sub cl a)
  change y = x at z
  subst y
  have h : raw181 P (E i) j ⊆ raw181 P D j := fun _ l => ⟨l.1.1,l.2⟩
  refine ⟨⟨j,u,closure_mono h m⟩,?_⟩
  exact funext fun b => funext fun t =>
    (selectedV7190Read P A s D x e i (r i a) j u m b t).trans (k b t).symm

theorem selectedV7190Orbit [Finite J] (e : chosen190 P A s) (r : regular190 A s D x) :
    compatible181 P D x ↔ aligned190 A s D x := by
  have f := selectedV7190Spectrum P A s D x e r
  constructor
  · intro h i j l k b
    obtain ⟨u,p⟩ := (f (fun c t => obs181 (A i) c t x)).mpr ⟨i,l,fun _ _ => rfl⟩
    obtain ⟨v,q⟩ := (f (fun c t => obs181 (A j) c t x)).mpr ⟨j,k,fun _ _ => rfl⟩
    apply (selectedV7190Carrier _ _ _ _).mpr
    intro t _
    have w := (selectedV7182Orbit P D x u v).mp ((selectedV7182Transitive P D x).mp h u v)
    rw [p,q] at w
    exact w b t
  intro h
  apply (selectedV7182Transitive P D x).mpr
  intro u v
  obtain ⟨i,l,p⟩ := (f (read182 P D x u)).mp ⟨u,rfl⟩
  obtain ⟨j,k,q⟩ := (f (read182 P D x v)).mp ⟨v,rfl⟩
  apply (selectedV7182Orbit P D x u v).mpr
  intro b t
  obtain ⟨_,_,_,_,_,_,w⟩ := h i j l k b
  exact (p b t).trans (((w t).1.trans (w t).2.symm).trans (q b t).symm)

theorem selectedV7190Stable [Finite J] (e : chosen190 P A s)
    (r : regular190 A s Set.univ x) :
    stable179 P x ↔ aligned190 A s Set.univ x := by
  rw [← selectedV7190Orbit P A s _ x e r]
  refine ⟨selectedV7181Necessary P _ (Q := P) (fun _ _ _ _ _ => rfl),?_⟩
  apply selectedV7181Sufficient P _ (Q := P)
  exact fun y => ⟨P.idx y,data181 P (P.idx y) y,
    subset_closure ⟨Set.mem_univ _,rfl,rfl⟩,fun _ _ => rfl⟩

theorem selectedV7190Fixed [Finite J] (e : chosen190 P A s) (d : Dense (bulk182 P))
    (r : regular190 A s (trace182 P) x) :
    fixed183 P x ↔ ¬ aligned190 A s (trace182 P) x := by
  rw [selectedV7183Fixed P x d,selectedV7190Orbit P A s _ x e r]

theorem selectedV7190Panels [Finite J] (e : chosen190 P A s) (r : regular190 A s D x)
    (h : aligned190 A s D x) (p : Panels (fun _ => fibre182 P D x)) :
    ∃! a : Link → Bool → I → X₀,
      panelsOf (A := fun _ => Bool → I → X₀) a =
        (fun f c k => read182 P D x (p f c k)) := by
  apply (selectedV7188Panels P _ x p).mp
  exact fun _ _ _ _ _ => (selectedV7182Transitive P _ x).mp
    ((selectedV7190Orbit P A s D x e r).mpr h) _ _

theorem selectedV7190Refine {L : Type} [Finite L] (q : T₈ → L) (i : J) :
    active190 s D x i ↔ ∃ j, active190 (fun y => (s y,q y)) D x (i,j) := by
  let V (j : L) := {y | y ∈ D ∧ (s y,q y) = (i,j)}
  constructor
  · intro h
    have p : {y | y ∈ D ∧ s y = i} ⊆ ⋃ j, closure (V j) := by
      rintro y ⟨m,k⟩
      exact Set.mem_iUnion.mpr ⟨q y,subset_closure ⟨m,Prod.ext k rfl⟩⟩
    exact Set.mem_iUnion.mp (closure_minimal p
      (isClosed_iUnion_of_finite fun _ => isClosed_closure) h)
  rintro ⟨j,m⟩
  exact closure_mono (show V j ⊆ {y | y ∈ D ∧ s y = i} from
    fun _ k => ⟨k.1,congrArg Prod.fst k.2⟩) m

theorem selectedV7190Invariant {L : Type} [Finite L] (q : T₈ → L) :
    aligned190 (fun z : J × L => A z.1) (fun y => (s y,q y)) D x ↔
      aligned190 A s D x := by
  constructor
  · intro h i j a b
    obtain ⟨k,u⟩ := (selectedV7190Refine s D x q i).mp a
    obtain ⟨l,v⟩ := (selectedV7190Refine s D x q j).mp b
    exact h (i,k) (j,l) u v
  rintro h ⟨i,k⟩ ⟨j,l⟩ a b
  exact h i j ((selectedV7190Refine s D x q i).mpr ⟨k,a⟩)
    ((selectedV7190Refine s D x q j).mpr ⟨l,b⟩)

def route190 (U : Set T₈) : Prop :=
  ∃ (n : ℕ) (B : Fin n → Plan178 δ ε) (p : T₈ → Fin n),
    (∀ y ∈ U, regular190 B p Set.univ y ∧ aligned190 B p Set.univ y) ∧
    ∀ y ∈ frontier U, ¬ fixed183 P y →
      regular190 B p Set.univ y ∧ aligned190 B p Set.univ y ∧
      (y ∈ b₉ ∨ ∃ u : fibre182 P (trace182 P) y, ∀ b, ∀ t ∈ times,
        read182 P (trace182 P) y u b t = obs181 (B (p y)) b t y)

theorem selectedV7190Route (U : Set T₈) (o : IsOpen U) (h : route190 P U) :
    ∃ Q : Plan178 δ ε, match189 P Q U := by
  obtain ⟨n,B,p,k,l⟩ := h
  obtain ⟨Q,e⟩ := selectedV7185Select B p
  refine ⟨Q,o,fun y m => (selectedV7190Stable Q B p y e (k y m).1).mpr (k y m).2,?_⟩
  intro y m a
  obtain ⟨r,f,h⟩ := l y m a
  refine ⟨(selectedV7190Stable Q B p y e r).mpr f,?_⟩
  rcases h with z|⟨u,w⟩
  · exact Or.inl z
  exact Or.inr ⟨u,fun b t c => (w b t c).trans (e y b t).symm⟩

def atlas190 (δ ε : Γ₈) : Prop :=
  ∃ (n : ℕ) (B : Fin n → Plan178 δ ε) (p : T₈ → Fin n),
    ∀ y, regular190 B p Set.univ y ∧ aligned190 B p Set.univ y

theorem selectedV7190Global (h : atlas190 δ ε) :
    ∃ B : Plan178 δ ε, good178 B ∧ Dense (bulk182 B) ∧ local189 B := by
  obtain ⟨n,B,p,k⟩ := h
  obtain ⟨Q,e⟩ := selectedV7185Select B p
  have g (y : T₈) : stable179 Q y :=
    (selectedV7190Stable Q B p y e (k y).1).mpr (k y).2
  have a (x : T₈) : x ∈ bulk182 Q :=
    interior_maximal (fun y _ => g y) isOpen_univ (Set.mem_univ x)
  have z : bad188 Q = ∅ := Set.Subset.antisymm
    (fun y f => (selectedV7185Thin Q Q y f (by intro b t _; simp) (g y)).elim) (Set.empty_subset _)
  refine ⟨Q,(selectedV7179Local Q).mpr g,fun x => subset_closure (a x),?_⟩
  intro x m
  rw [z,closure_empty] at m
  exact False.elim m

theorem selectedV7190Frozen :
    ∃ B C : Plan178 (Path.refl z₀) (Path.refl z₀), good178 C ∧
      ∃ z ∈ b₉, ∀ Q : Plan178 (Path.refl z₀) (Path.refl z₀),
        matches181 B (trace182 B) Q → ¬ stable179 Q z := by
  obtain ⟨B,C,_,_,d,g,z,r,_,f⟩ := selectedV7184Counterexample
  exact ⟨B,C,g,z,r,fun Q h a => (selectedV7183Fixed B z d).mp f
    (selectedV7181Necessary B _ (Q := Q) h a)⟩

def chart190 (U : Set T₈) : Prop :=
  ∃ (n : ℕ) (C : Fin n → Patch182 δ ε) (p : T₈ → Fin n),
    (∀ x, ∃ i, x ∈ (C i).S) ∧
    (∀ x ∈ closure U, ∀ i, active190 p Set.univ x i → x ∈ interior (C i).S) ∧
    (∀ x ∈ closure U, ∀ i j, active190 p Set.univ x i → active190 p Set.univ x j →
      ∀ t ∈ times, R₇ N₂ (C i).cell (L₇ ((C i).v x) ((C i).u x) t) =
        R₇ N₂ (C j).cell (L₇ ((C j).v x) ((C j).u x) t)) ∧
    ∀ x ∈ frontier U, ¬ fixed183 P x → x ∈ b₉ ∨
      ∃ u : fibre182 P (trace182 P) x, ∀ t ∈ times,
        read182 P (trace182 P) x u true t = e₈ δ x ∧
        read182 P (trace182 P) x u false t =
          R₇ N₂ (C (p x)).cell (L₇ ((C (p x)).v x) ((C (p x)).u x) t)

theorem selectedV7190Charts (U : Set T₈) (h : chart190 P U) : route190 P U := by
  obtain ⟨n,C,p,c,m,k,g⟩ := h
  choose B l r w using fun i => selectedV7188Priority C c i
  have left (i : Fin n) (y : T₈) (t : I) : obs181 (B i) true t y = e₈ δ y := by
    let j := (B i).idx y
    change R₇ N₂ ((B i).cell j) (L₇ ((B i).left j y) ((B i).pivot j y) t) = _
    rw [l i,selectedV7147Fixed]
    exact ((B i).ends j y rfl).1
  have a (y : T₈) (z : y ∈ closure U) :
      regular190 B p Set.univ y ∧ aligned190 B p Set.univ y := by
    refine ⟨fun i e => interior_subset (s := {x | stable179 (B i) x}) (r i (m y z i e)),?_⟩
    intro i j b d u
    apply (selectedV7190Carrier _ _ _ _).mpr
    intro t e
    cases u
    · rw [w i y (interior_subset (m y z i b)),w j y (interior_subset (m y z j d))]
      exact k y z i j b d t e
    rw [left,left]
  refine ⟨n,B,p,fun y b => a y (subset_closure b),?_⟩
  intro y v f
  refine ⟨(a y v.1).1,(a y v.1).2,?_⟩
  rcases g y v f with b|⟨u,z⟩
  · exact Or.inl b
  have b : active190 p Set.univ y (p y) := subset_closure ⟨Set.mem_univ _,rfl⟩
  refine Or.inr ⟨u,?_⟩
  intro j t e
  cases j
  · exact (z t e).2.trans (w (p y) y (interior_subset (m y v.1 _ b)) t).symm
  exact (z t e).1.trans (left _ y t).symm

def renew190 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (B : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ Dense (bulk182 B) ∧
      ∀ y ∈ closure (bad188 B), ∀ W : Set T₈, IsOpen W → y ∈ W →
        ∃ U : Set T₈, IsOpen U ∧ y ∈ U ∧ U ⊆ W ∧
          ∀ C, Relation.ReflTransGen step189 B C → (bad188 C ∩ U).Nonempty → chart190 C U

theorem selectedV7190Regenerate (h : renew190) : regenerate189 := by
  intro γ a
  obtain ⟨v,w,B,l,r,d,g⟩ := h γ a
  refine ⟨v,w,B,l,r,d,?_⟩
  intro y b W o k
  obtain ⟨U,u,m,i,e⟩ := g y b W o k
  exact ⟨U,u,m,i,fun C t n => selectedV7190Route C U u (selectedV7190Charts C U (e C t n))⟩

theorem selectedV7190Kernel (h : renew190) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) :=
  selectedV7189Kernel (selectedV7190Regenerate h)

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7190Milnor (y : G₀) :
    (∃! f : P₂, val₂ f = y ∧ ∀ t, test176 N₂ f.map t) ∨
    ∃ γ v w : Γ₈, C₉ γ = defect183 y ∧ SelectedV7139Closed γ ∧
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      ∀ (n : ℕ) (B : Fin n → Plan178 (normalized173 v) (normalized173 w))
        (p : T₈ → Fin n), (∀ x, regular190 B p Set.univ x) →
        ∃ x ∉ b₉, ∃ i j, i ≠ j ∧ active190 p Set.univ x i ∧ active190 p Set.univ x j ∧
          ∃ b, ∃ t ∈ times, obs181 (B i) b t x ≠ obs181 (B j) b t x := by
  rcases selectedV7189Milnor y with h|⟨γ,v,w,e,c,l,r,h⟩
  · exact Or.inl h
  refine Or.inr ⟨γ,v,w,e,c,l,r,?_⟩
  intro n B p a
  have z : ¬ ∀ x, aligned190 B p Set.univ x := by
    intro f
    obtain ⟨Q,_,d,k⟩ := selectedV7190Global (δ := normalized173 v) (ε := normalized173 w)
      ⟨n,B,p,fun x => ⟨a x,f x⟩⟩
    exact h Q d k
  obtain ⟨x,g⟩ := not_forall.mp z
  unfold aligned190 at g
  push Not at g
  obtain ⟨i,j,u,q,b,f⟩ := g
  have w₁ := mt (selectedV7190Carrier (B i) (B j) x b).mpr f
  push Not at w₁
  obtain ⟨t,m,k⟩ := w₁
  refine ⟨x,fun z => k ((selectedV7185Rim (B i) x z b t).trans
    (selectedV7185Rim (B j) x z b t).symm),i,j,?_,u,q,b,t,m,k⟩
  intro eq
  subst j
  exact k rfl

theorem selectedV7190Bound {k : ℕ} (p : Fin k → T₈ → J) :
    (∃ i, ∀ y, aligned190 A (p i) Set.univ y) ↔
      ∀ F : Finset T₈, F.card ≤ k → (∀ y ∈ F, y ∉ b₉) →
        ∃ i, ∀ y ∈ F, aligned190 A (p i) Set.univ y := by
  constructor
  · rintro ⟨i,h⟩ F _ _
    exact ⟨i,fun y _ => h y⟩
  intro h
  by_contra z
  push Not at z
  choose u g using z
  let F := Finset.univ.image u
  have b : F.card ≤ k := Finset.card_image_le.trans (by simp)
  have r (y : T₈) (m : y ∈ F) : y ∉ b₉ := by
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp m
    intro t
    apply g i
    intro j l _ _ c
    exact (selectedV7190Carrier _ _ _ _).mpr fun v _ =>
      (selectedV7185Rim (A j) _ t c v).trans (selectedV7185Rim (A l) _ t c v).symm
  obtain ⟨i,w⟩ := h F b r
  exact g i (w (u i) (Finset.mem_image.mpr ⟨i,Finset.mem_univ _,rfl⟩))

theorem selectedV7190Window (K : SSet.{0}) (L : Finset (Δ[n] ⟶ S₆ K)) :
    ∃ S : Finset (S₂ n), ∀ F ∈ L, test176 K F S ↔ ∀ T, test176 K F T := by
  choose U a using fun F : Δ[n] ⟶ S₆ K => selectedV7176Point K F
  refine ⟨L.biUnion U,?_⟩
  intro F h
  constructor
  · rintro ⟨q,l⟩
    exact a F ⟨q,fun t m => l t (Finset.mem_biUnion.mpr ⟨F,h,m⟩)⟩
  exact fun g => g _

theorem selectedV7190Higher (K : SSet.{0}) {Z : SSet.{0}} (i : Z ⟶ Δ[n]) (g : Z ⟶ K)
    (L : Finset (Δ[n] ⟶ S₆ K))
    (cover : ∀ f : Δ[n] ⟶ K, i ≫ f = g → f ≫ U₆ K ∈ L) :
    ∃ S : Finset (S₂ n), (∃! f : Δ[n] ⟶ K, i ≫ f = g) ↔
      ∃! F : Δ[n] ⟶ S₆ K, F ∈ L ∧ i ≫ F = g ≫ U₆ K ∧ test176 K F S := by
  obtain ⟨S,k⟩ := selectedV7190Window K L
  refine ⟨S,?_⟩
  rw [selectedV7176Restriction i g]
  have inside (F : Δ[n] ⟶ S₆ K) (e : i ≫ F = g ≫ U₆ K) (h : ∀ s, test176 K F s) :
      F ∈ L := by
    obtain ⟨f,rfl,_⟩ := (selectedV7175Strict K F).mpr h
    exact cover f (selectedV7145Faithful K _ _ ((Category.assoc i f (U₆ K)).trans e))
  constructor
  · rintro ⟨F,⟨e,h⟩,u⟩
    refine ⟨F,⟨inside F e h,e,h S⟩,?_⟩
    rintro G ⟨m,l,r⟩
    exact u G ⟨l,(k G m).mp r⟩
  rintro ⟨F,⟨m,e,h⟩,u⟩
  refine ⟨F,⟨e,(k F m).mp h⟩,?_⟩
  rintro G ⟨l,r⟩
  exact u G ⟨inside G l r,l,r S⟩

theorem selectedV7190Block (y : G₀) (z : defect183 y ≠ 0) :
    ∃ γ v w : Γ₈, C₉ γ = defect183 y ∧ SelectedV7139Closed γ ∧
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      ∀ (n k : ℕ) (B : Fin n → Plan178 (normalized173 v) (normalized173 w))
        (p : Fin k → T₈ → Fin n), (∀ i x, regular190 B (p i) Set.univ x) →
        ∃ F : Finset T₈, F.card ≤ k ∧ (∀ x ∈ F, x ∉ b₉) ∧
          ∀ i, ∃ x ∈ F, ¬ aligned190 B (p i) Set.univ x := by
  rcases selectedV7189Milnor y with h|⟨γ,v,w,e,c,l,r,h⟩
  · exact (z ((selectedV7183Milnor y).mp h)).elim
  refine ⟨γ,v,w,e,c,l,r,?_⟩
  intro n k B p a
  have t : ¬ ∃ i, ∀ x, aligned190 B (p i) Set.univ x := by
    rintro ⟨i,b⟩
    obtain ⟨Q,_,d,g⟩ := selectedV7190Global (δ := normalized173 v) (ε := normalized173 w)
      ⟨n,B,p i,fun x => ⟨a i x,b x⟩⟩
    exact h Q d g
  have u := mt (selectedV7190Bound B p).mpr t
  push Not at u
  exact u

#print axioms selectedV7190Join
#print axioms selectedV7190Carrier
#print axioms selectedV7190Counter
#print axioms selectedV7190Read
#print axioms selectedV7190Spectrum
#print axioms selectedV7190Orbit
#print axioms selectedV7190Stable
#print axioms selectedV7190Fixed
#print axioms selectedV7190Panels
#print axioms selectedV7190Refine
#print axioms selectedV7190Invariant
#print axioms selectedV7190Route
#print axioms selectedV7190Global
#print axioms selectedV7190Frozen
#print axioms selectedV7190Charts
#print axioms selectedV7190Regenerate
#print axioms selectedV7190Kernel
#print axioms selectedV7190Milnor
#print axioms selectedV7190Bound
#print axioms selectedV7190Window
#print axioms selectedV7190Higher
#print axioms selectedV7190Block
end
end KUOS.Architecture.QiC60KanV7190
