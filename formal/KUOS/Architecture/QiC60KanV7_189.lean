import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_188
import KUOS.Architecture.DependentOriginationEtaV139

/-! Incidence frontiers, orbit matching and finite adaptive repairs.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7189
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

theorem selectedV7189Frontier (x : T₈) (h : x ∈ closure (bad188 P))
    (k : ∀ y ∈ {z | ∀ᶠ w in 𝓝 z, P.idx w = P.idx z}, stable179 P y) :
    x ∈ frontier {y | P.idx y = P.idx x} ∧
      ∃ j ≠ P.idx x, x ∈ closure {y | P.idx y = j} := by
  have m : x ∉ interior {y | P.idx y = P.idx x} := by
    intro n
    obtain ⟨y,a,b⟩ := mem_closure_iff.mp h _ isOpen_interior n
    have e : P.idx y = P.idx x := interior_subset (s := {z | P.idx z = P.idx x}) a
    have s : stable179 P y := k y (by
      change ∀ᶠ w in 𝓝 y, P.idx w = P.idx y
      rw [e]
      exact mem_interior_iff_mem_nhds.mp a)
    exact selectedV7185Thin P P y b (by intro b t _; simp) s
  refine ⟨⟨subset_closure (show x ∈ {y | P.idx y = P.idx x} from rfl),m⟩,?_⟩
  let J := {j : Fin P.size // j ≠ P.idx x}
  let V := ⋃ j : J, closure {y | P.idx y = j.val}
  have cl : IsClosed V := isClosed_iUnion_of_finite fun _ => isClosed_closure
  by_cases w : x ∈ V
  · obtain ⟨j,r⟩ := Set.mem_iUnion.mp w
    exact ⟨j.val,j.property,r⟩
  apply False.elim
  apply m
  apply mem_interior_iff_mem_nhds.mpr
  apply Filter.mem_of_superset (cl.isOpen_compl.mem_nhds w)
  intro y u
  change P.idx y = P.idx x
  by_contra e
  exact u (Set.mem_iUnion.mpr ⟨⟨P.idx y,e⟩,subset_closure
    (show y ∈ {z | P.idx z = P.idx y} from rfl)⟩)

theorem selectedV7189Carrier {n : ℕ} (A : Fin n → Patch182 δ ε)
    (c : ∀ x, ∃ j, x ∈ (A j).S) (i : Fin n) :
    ∃ Q : Plan178 δ ε, interior (A i).S ⊆ bulk182 Q ∧
      ∀ x ∈ (A i).S, ∃ (k : ℕ) (p : (N₂).nonDegenerate k) (u v : S₂ k),
        (∀ t, obs181 Q false t x = R₇ N₂ p.val (L₇ u v t)) ∧
        L₇ u v α₈ ∉ R₂ k ∧ L₇ u v β₈ ∉ R₂ k := by
  obtain ⟨Q,_,d,l⟩ := selectedV7188Priority A c i
  refine ⟨Q,d,?_⟩
  intro x h
  obtain ⟨k,p,u,v,g,a,b⟩ := selectedV7168Carrier (K := N₂) (A i).cell ((A i).v x) ((A i).u x)
  exact ⟨k,p,u,v,fun t => (l x h t).trans (g t),a,b⟩

theorem selectedV7189Panels (d : Dense (bulk182 P)) (x : T₈) (h : ¬ fixed183 P x)
    (p : Panels (fun _ => fibre182 P (trace182 P) x)) :
    ∃! a : Link → Bool → I → X₀,
      panelsOf (A := fun _ => Bool → I → X₀) a =
        (fun f c k => read182 P (trace182 P) x (p f c k)) := by
  apply (selectedV7188Panels P _ x p).mp
  have z : compatible181 P (trace182 P) x :=
    Classical.byContradiction fun n => h ((selectedV7183Fixed P x d).mpr n)
  exact fun _ _ _ _ _ => (selectedV7182Transitive P _ x).mp z _ _

variable (Q : Plan178 δ ε) (S : Set T₈)

theorem selectedV7189Mismatch (d : Dense (bulk182 P)) (x : T₈)
    (h : ¬ fixed183 P x)
    (n : ¬ ∃ u : fibre182 P (trace182 P) x, ∀ b, ∀ t ∈ times,
      read182 P (trace182 P) x u b t = obs181 Q b t x) :
    ∃ b, ∃ t ∈ times, ∀ u : fibre182 P (trace182 P) x,
      read182 P (trace182 P) x u b t ≠ obs181 Q b t x := by
  have z : compatible181 P (trace182 P) x :=
    Classical.byContradiction fun g => h ((selectedV7183Fixed P x d).mpr g)
  obtain ⟨a,_,_⟩ := selectedV7182Trace P d
  obtain ⟨i,v,k⟩ := selectedV7181Cover P _ a x
  let u : fibre182 P (trace182 P) x := ⟨i,v,k⟩
  have m : ¬ ∀ b, ∀ t ∈ times, read182 P (trace182 P) x u b t = obs181 Q b t x :=
    fun e => n ⟨u,e⟩
  push Not at m
  obtain ⟨b,t,e,g⟩ := m
  refine ⟨b,t,e,?_⟩
  intro w f
  exact g (((selectedV7182Orbit P _ x u w).mp
    ((selectedV7182Transitive P _ x).mp z u w) b t).trans f)

def match189 : Prop :=
  IsOpen S ∧ (∀ x ∈ S, stable179 Q x) ∧
    ∀ x ∈ frontier S, ¬ fixed183 P x → stable179 Q x ∧
      (x ∈ b₉ ∨ ∃ u : fibre182 P (trace182 P) x, ∀ b, ∀ t ∈ times,
        read182 P (trace182 P) x u b t = obs181 Q b t x)

theorem selectedV7189Rim (o : IsOpen S) (r : frontier S ⊆ b₉)
    (a : ∀ x ∈ closure S, stable179 Q x) : match189 P Q S :=
  ⟨o,fun x h => a x (subset_closure h),fun x h _ => ⟨a x h.1,Or.inl (r h)⟩⟩

theorem selectedV7189Match (d : Dense (bulk182 P)) (h : match189 P Q S) :
    ∃ B : Plan178 δ ε, Dense (bulk182 B) ∧ bad188 B ⊆ bad188 P \ S ∧
      S ⊆ bulk182 B ∧ bulk182 P ⊆ bulk182 B ∧
      (∀ y ∈ S, ∀ b t, obs181 B b t y = obs181 Q b t y) ∧
      ∀ y ∈ trace182 P, y ∉ S → ∀ b, ∀ t ∈ times, obs181 B b t y = obs181 P b t y := by
  obtain ⟨R,l,_,k⟩ := selectedV7186Normalize P d
  obtain ⟨o,s,r⟩ := h
  have f (x : T₈) (m : x ∈ frontier S) (p : stable179 R x) :
      stable179 Q x ∧ ∀ b, ∀ t ∈ times, obs181 R b t x = obs181 Q b t x := by
    obtain ⟨a,g⟩ := r x m ((k x).mp p)
    refine ⟨a,?_⟩
    intro b t e
    rcases g with z|⟨⟨j,u,w⟩,v⟩
    · exact (selectedV7185Rim R x z b t).trans (selectedV7185Rim Q x z b t).symm
    exact (selectedV7181Limit P _ l p j u w b t e).symm.trans (v b t e)
  obtain ⟨B,i,out,g⟩ := selectedV7188Splice R Q S o s f
  have z (A : Plan178 δ ε) (x : T₈) (a : stable179 A x) : ¬ fixed183 A x :=
    fun u => selectedV7185Thin A A x u (by intro b t _; simp) a
  have m : bulk182 P ⊆ bulk182 B := interior_mono
    (fun x a => g x (Or.inr ((k x).mpr (z P x a))))
  refine ⟨B,d.mono m,?_,interior_maximal (fun x a => g x (Or.inl a)) o,m,i,
    fun y a n b t e => (out y n b t).trans (l y a b t e).symm⟩
  intro x u
  exact ⟨Classical.byContradiction fun a => z B x (g x (Or.inr ((k x).mpr a))) u,
    fun a => z B x (g x (Or.inl a)) u⟩

def step189 (A B : Plan178 δ ε) : Prop :=
  ∃ (C : Plan178 δ ε) (U : Set T₈), match189 A C U ∧ Dense (bulk182 B) ∧
    bad188 B ⊆ bad188 A \ U ∧ U ⊆ bulk182 B ∧ bulk182 A ⊆ bulk182 B ∧
    (∀ y ∈ U, ∀ b t, obs181 B b t y = obs181 C b t y) ∧
    ∀ y ∈ trace182 A, y ∉ U → ∀ b, ∀ t ∈ times, obs181 B b t y = obs181 A b t y

def ready189 (U : Set T₈) : Prop :=
  ∀ B : Plan178 δ ε, Relation.ReflTransGen step189 P B →
    (bad188 B ∩ U).Nonempty → ∃ C : Plan178 δ ε, match189 B C U

theorem selectedV7189Reach {B : Plan178 δ ε} (d : Dense (bulk182 P))
    (h : Relation.ReflTransGen step189 P B) :
    Dense (bulk182 B) ∧ bad188 B ⊆ bad188 P ∧ bulk182 P ⊆ bulk182 B := by
  induction h with
  | refl => exact ⟨d,Set.Subset.rfl,Set.Subset.rfl⟩
  | tail _ t ih =>
    obtain ⟨_,_,_,a,b,_,c,_⟩ := t
    exact ⟨a,fun _ k => ih.2.1 (b k).1,ih.2.2.trans c⟩

theorem selectedV7189Finite {J : Type} (U : J → Set T₈) (F : Finset J)
    (d : Dense (bulk182 P)) (h : ∀ j, ready189 P (U j)) :
    ∃ B : Plan178 δ ε, Relation.ReflTransGen step189 P B ∧
      ∀ x ∈ bad188 B, ∀ j ∈ F, x ∉ U j := by
  induction F using Finset.induction_on with
  | empty => exact ⟨P,.refl,by simp⟩
  | @insert i F _ ih =>
    obtain ⟨B,l,m⟩ := ih
    by_cases a : (bad188 B ∩ U i).Nonempty
    · obtain ⟨C,k⟩ := h i B l a
      obtain ⟨R,e,b,u,v,f,g⟩ := selectedV7189Match B C _ (selectedV7189Reach P d l).1 k
      refine ⟨R,l.tail (show step189 B R from ⟨C,U i,k,e,b,u,v,f,g⟩),?_⟩
      intro x y j z
      rcases Finset.mem_insert.mp z with rfl|q
      · exact (b y).2
      exact m x (b y).1 j q
    refine ⟨B,l,?_⟩
    intro x y j z
    rcases Finset.mem_insert.mp z with rfl|q
    · exact fun n => a ⟨x,y,n⟩
    exact m x y j q

def local189 : Prop :=
  ∀ x ∈ closure (bad188 P), ∀ W : Set T₈, IsOpen W → x ∈ W →
    ∃ U : Set T₈, IsOpen U ∧ x ∈ U ∧ U ⊆ W ∧ ready189 P U

theorem selectedV7189Finish (d : Dense (bulk182 P)) (h : local189 P) :
    ∃ B : Plan178 δ ε, Relation.ReflTransGen step189 P B ∧
      Dense (bulk182 B) ∧ ∀ x, ¬ fixed183 B x := by
  let J := ↥(closure (bad188 P))
  have a (x : J) := h x.val x.property Set.univ isOpen_univ (Set.mem_univ _)
  choose U o c _sub k using a
  obtain ⟨F,m⟩ := (isClosed_closure (s := bad188 P)).isCompact.elim_finite_subcover U o
    (fun x e => Set.mem_iUnion.mpr ⟨⟨x,e⟩,c ⟨x,e⟩⟩)
  obtain ⟨B,l,g⟩ := selectedV7189Finite P U F d k
  obtain ⟨b,r,_⟩ := selectedV7189Reach P d l
  refine ⟨B,l,b,?_⟩
  intro x f
  obtain ⟨j,p⟩ := Set.mem_iUnion.mp (m (subset_closure (r (show x ∈ bad188 B from f))))
  obtain ⟨q,v⟩ := Set.mem_iUnion.mp p
  exact g x f j q v

theorem selectedV7189Blocked {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (A : Plan178 (normalized173 v) (normalized173 w)) (d : Dense (bulk182 A)) :
    ∃ x ∈ closure (bad188 A), ∃ W : Set T₈, IsOpen W ∧ x ∈ W ∧
      ∀ U : Set T₈, IsOpen U → x ∈ U → U ⊆ W →
        ∃ B, Relation.ReflTransGen step189 A B ∧ (bad188 B ∩ U).Nonempty ∧
          ∀ C, ¬ match189 B C U := by
  have n : ¬ local189 A := by
    intro h
    obtain ⟨B,_,b,k⟩ := selectedV7189Finish A d h
    obtain ⟨x,_,f⟩ := selectedV7182Localize e l r B b
    obtain ⟨u,v₁,_⟩ := selectedV7182Trace B b
    exact k x ((selectedV7183Fixed B x b).mpr (f _ u v₁))
  unfold local189 ready189 at n
  push Not at n
  exact n

theorem selectedV7189Incidence {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    ∃ A : Plan178 (normalized173 v) (normalized173 w), Dense (bulk182 A) ∧
      A.pivot = A.left ∧ ∃ x ∈ closure (bad188 A),
        x ∈ frontier {y | A.idx y = A.idx x} ∧
        (∃ j ≠ A.idx x, x ∈ closure {y | A.idx y = j}) ∧
        ∃ W : Set T₈, IsOpen W ∧ x ∈ W ∧
          ∀ U : Set T₈, IsOpen U → x ∈ U → U ⊆ W → ¬ ready189 A U := by
  obtain ⟨A,d,p,k⟩ := selectedV7184Atlas (normalized173 v) (normalized173 w)
  obtain ⟨x,h,W,o,m,t⟩ := selectedV7189Blocked e l r A d
  obtain ⟨f,g⟩ := selectedV7189Frontier A x h k
  refine ⟨A,d,p,x,h,f,g,W,o,m,?_⟩
  intro U a b c z
  obtain ⟨B,s,u,n⟩ := t U a b c
  obtain ⟨C,q⟩ := z B s u
  exact n C q

def regenerate189 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (A : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ Dense (bulk182 A) ∧ local189 A

theorem selectedV7189Repair (h : regenerate189) : repair188 := by
  intro γ c
  obtain ⟨v,w,A,l,r,d,k⟩ := h γ c
  obtain ⟨B,_,b,g⟩ := selectedV7189Finish A d k
  have m : Antitone (fun _ : ℕ => bad188 B) := fun _ _ _ => le_rfl
  exact ⟨v,w,fun _ => B,l,r,fun _ => b,m,(selectedV7188Escape (fun _ => B) m).mpr ⟨0,g⟩⟩

theorem selectedV7189Kernel (h : regenerate189) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) :=
  selectedV7188Kernel (selectedV7189Repair h)

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7189Winding :
    Nonempty ({f : P₂ // ∀ s, test176 N₂ f.map s} ≃ ℤ) := by
  exact ⟨⟨fun f => d₈ (val₂ f.val),fun z => ⟨rep177 z,(selectedV7177Pass z).2⟩,
    fun f => Subtype.ext ((selectedV7177Classify f.val).mp f.property).symm,
    fun z => by change d₈ (val₂ (rep177 z)) = z; rw [(selectedV7177Pass _).1,selectedV7138Retract]⟩⟩

theorem selectedV7189Milnor (y : G₀) :
    (∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s) ∨
    ∃ γ v w : Γ₈, C₉ γ = defect183 y ∧ SelectedV7139Closed γ ∧
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      ∀ A : Plan178 (normalized173 v) (normalized173 w),
        Dense (bulk182 A) → ¬ local189 A := by
  by_cases z : defect183 y = 0
  · exact Or.inl ((selectedV7183Milnor y).mpr z)
  obtain ⟨γ,t⟩ := selectedV7159Onto (defect183 y)
  have c := (selectedV7139Kernel _ γ (selectedV7159Read γ)).mp
    (by rw [t,selectedV7183Zero])
  obtain ⟨v,l⟩ := selectedV7172Exists γ.symm
  obtain ⟨w,r⟩ := selectedV7172Exists (sq172 γ).symm
  refine Or.inr ⟨γ,v,w,t,c,l,r,?_⟩
  intro A d h
  obtain ⟨B,_,b,k⟩ := selectedV7189Finish A d h
  obtain ⟨x,_,f⟩ := selectedV7182Localize (fun a => z (t.symm.trans a)) l r B b
  obtain ⟨u,q,_⟩ := selectedV7182Trace B b
  exact k x ((selectedV7183Fixed B x b).mpr (f _ u q))

#print axioms selectedV7189Frontier
#print axioms selectedV7189Carrier
#print axioms selectedV7189Panels
#print axioms selectedV7189Mismatch
#print axioms selectedV7189Rim
#print axioms selectedV7189Match
#print axioms selectedV7189Reach
#print axioms selectedV7189Finite
#print axioms selectedV7189Finish
#print axioms selectedV7189Blocked
#print axioms selectedV7189Incidence
#print axioms selectedV7189Repair
#print axioms selectedV7189Kernel
#print axioms selectedV7189Winding
#print axioms selectedV7189Milnor
end
end KUOS.Architecture.QiC60KanV7189
