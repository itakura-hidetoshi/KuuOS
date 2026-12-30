import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.QiC60KanV7_201
import KUOS.Architecture.DependentOriginationEtaV139

/-! Closed track differences, adaptive tests and twisted labelled fillings.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7202
open KUOS.Architecture.QiC60KanV7201
open KUOS.Architecture.QiC60KanV7200
open KUOS.Architecture.QiC60KanV7199
open KUOS.Architecture.QiC60KanV7198
open KUOS.Architecture.QiC60KanV7197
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

open TopologicalSpace




theorem selectedV7202Normal {γ v : Γ₈} (l : track172 γ v) :
    C₉ (normalized173 v) = C₉ γ := by
  unfold normalized173
  rw [selectedV7159Add,selectedV7172Class l,selectedV7171Sphere,map_neg,
    add_assoc,add_neg_cancel,add_zero]

theorem selectedV7202Difference {γ v w : Γ₈}
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    C₉ (normalized173 v) - C₉ (normalized173 w) = C₉ γ := by
  rw [selectedV7202Normal l,selectedV7202Normal r,selectedV7173Reverse,selectedV7173Reverse]
  unfold sq172
  rw [selectedV7159Add]
  abel

theorem selectedV7202Closed {γ v w : Γ₈}
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    SelectedV7139Closed γ ↔ d₈ (C₉ (normalized173 v)) = d₈ (C₉ (normalized173 w)) := by
  rw [← selectedV7139Kernel _ γ (selectedV7159Read γ),
    ← selectedV7202Difference l r,map_sub,sub_eq_zero]

theorem selectedV7202Lifts {γ v w : Γ₈} (k : SelectedV7139Closed γ)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w) :
    SelectedV7139Closed (normalized173 v) ∧ SelectedV7139Closed (normalized173 w) :=
  ⟨(selectedV7173Lift (selectedV7173Closed γ k) l).2.1,
   (selectedV7173Lift (selectedV7173Closed (sq172 γ) (selectedV7167Lifts γ k).1) r).2.1⟩

theorem selectedV7202SpherePair {γ v w : Γ₈} (k : SelectedV7139Closed γ)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (i j : ℤ) (a : C₉ v = C₉ (w₀ i)) (b : C₉ w = C₉ (w₀ j)) : i = j := by
  have d := (selectedV7202Closed l r).mp k
  unfold normalized173 at d
  rw [selectedV7159Add,selectedV7159Add,a,b,map_add,map_add] at d
  simp only [selectedV7171Sphere,selectedV7138Retract] at d
  exact add_right_cancel d

def run202 {v w : Γ₈} (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (F : ℕ → Finset T₈) (p : ℕ → T₈) : Prop :=
  ∀ n, F (n+1) = insert (p n) (F n) ∧ p n ∉ pattern201 (B (F n))

theorem selectedV7202Run {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (h : ∀ F, ready197 v w F (B F)) (D : Finset T₈) :
    ∃ F p, F 0 = D ∧ run202 B F p ∧ ∀ n, p n ∉ F n ∧ p n ∉ b₉ ∧
      ∀ E : Set T₈, Dense E → b₉ ⊆ E → gap199 (B (F n)) E (p n) := by
  choose x a using fun G => selectedV7199Escape e l r G (B G) (h G)
  let F := Nat.rec (motive := fun _ => Finset T₈) D (fun _ G => insert (x G) G)
  refine ⟨F,fun n => x (F n),rfl,fun n => ⟨rfl,?_⟩,fun n =>
    ⟨(a _).1,(a _).2.1,fun E d m =>
      (selectedV7200Invariant _ (h _).1 E d m _).mpr (a _).2.2⟩⟩
  exact fun t => (selectedV7200Vanish _ (h (F n)).1 _ dense_univ
    (Set.subset_univ _) _).mpr t (a (F n)).2.2

theorem selectedV7202History {v w : Γ₈}
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (h : ∀ F, ready197 v w F (B F)) (F : ℕ → Finset T₈) (p : ℕ → T₈)
    (a : run202 B F p) {i j : ℕ} (l : i < j) :
    p i ∈ F j ∧ p i ∈ pattern201 (B (F j)) ∧ p i ≠ p j ∧
      pattern201 (B (F i)) ≠ pattern201 (B (F j)) := by
  have m : Monotone F := monotone_nat_of_le_succ fun n => by
    rw [(a n).1]
    exact Finset.subset_insert _ _
  have b : p i ∈ F j := m (show i+1 ≤ j from l) (by rw [(a i).1]; exact Finset.mem_insert_self _ _)
  have c : p i ∈ pattern201 (B (F j)) := (h _).2 _ (Or.inr b)
  refine ⟨b,c,fun t => (a j).2 (t ▸ c),fun t => (a i).2 ?_⟩
  rw [t]
  exact c

def stops202 (γ : Γ₈) : Prop :=
  ∃ (v w : Γ₈) (S : Finset Cell200)
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w)),
    track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
    (∀ F, uses201 (B F) S ∧ ready197 v w F (B F)) ∧
    ¬ ∃ F p, run202 B F p

theorem selectedV7202Finite {v w : Γ₈}
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (h : ∀ F, ready197 v w F (B F))
    (f : (Set.range (fun G => pattern201 (B G))).Finite) : ¬ ∃ F p, run202 B F p := by
  rintro ⟨F,p,a⟩
  let J := Set.range (fun G => pattern201 (B G))
  letI : Fintype J := f.fintype
  let u : ℕ → J := fun i => ⟨pattern201 (B (F i)),F i,rfl⟩
  have g : Function.Injective u := by
    intro i j e
    rcases lt_trichotomy i j with l|l|l
    · exact False.elim ((selectedV7202History B h F p a l).2.2.2 (congrArg Subtype.val e))
    · exact l
    exact False.elim ((selectedV7202History B h F p a l).2.2.2 (congrArg Subtype.val e.symm))
  haveI : Finite ℕ := Finite.of_injective u g
  exact Set.infinite_univ (Set.finite_univ : (Set.univ : Set ℕ).Finite)

theorem selectedV7202Stop (γ : Γ₈) : stops202 γ ↔ finite201 γ := by
  constructor
  · rintro ⟨v,w,S,B,l,r,h,k⟩
    rw [selectedV7201Menu,selectedV7200Menu]
    by_contra e
    obtain ⟨F,p,_,a,_⟩ := selectedV7202Run e l r B (fun G => (h G).2) ∅
    exact k ⟨F,p,a⟩
  rintro ⟨v,w,S,B,l,r,h,f⟩
  exact ⟨v,w,S,B,l,r,h,selectedV7202Finite B (fun G => (h G).2) f⟩


theorem selectedV7202Rank {v w : Γ₈}
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (rank : Finset T₈ → ℕ)
    (d : ∀ G x, x ∉ pattern201 (B G) → rank (insert x G) < rank G) :
    ¬ ∃ F p, run202 B F p := by
  rintro ⟨F,p,a⟩
  have b (n : ℕ) : rank (F n) + n ≤ rank (F 0) := by
    induction n with
    | zero => simp
    | succ n ih =>
      have t := d (F n) (p n) (a n).2
      rw [(a n).1]
      omega
  have t := b (rank (F 0) + 1)
  omega

theorem selectedV7202Test {γ u : Γ₈} (k : SelectedV7139Closed γ) (h : track172 γ u) :
    (spherical173 (sq172 u) ↔ stops202 (sq172 γ)) ∧
    (spherical173 (cube172 u) ↔ stops202 (cube172 γ)) := by
  rw [selectedV7202Stop,selectedV7202Stop]
  exact selectedV7201Powers k h

def both202 := ∀ γ : Γ₈, SelectedV7139Closed γ →
  stops202 (sq172 γ) ∧ stops202 (cube172 γ)

theorem selectedV7202Powers : both202 ↔ powers201 := by
  simp only [both202,powers201,selectedV7202Stop]

theorem selectedV7202Kernel : both202 ↔ ∀ y, d₈ y = 0 → y = 0 :=
  selectedV7202Powers.trans selectedV7201Kernel

theorem selectedV7202Integer (h : both202) : Nonempty (ℤ ≃+ G₀) :=
  selectedV7200Integer (selectedV7201Bounded.mp (selectedV7202Powers.mp h))

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7202Milnor :
    both202 ↔ ∀ y : G₀, ∃! f : P₂, val₂ f = y ∧ ∀ s, test176 N₂ f.map s :=
  selectedV7202Powers.trans selectedV7201Milnor

local notation "act₂" => selectedV7120Act
local notation "bd₂" => selectedV7120D

def labels202 (u : Fin (n+1) → ℤ) (a : ℤ × ℤ) (i j k : Fin (n+1)) :=
  if i < j ∧ j < k then act₂ (-u i) a else 0

theorem selectedV7202Transport (x y : ℤ) (a : ℤ × ℤ) :
    act₂ (y-x+bd₂ a) (act₂ (-y) a) = act₂ (-x) a := by
  rw [← (selectedV7120Action _ _ a a).2.1]
  have t := (selectedV7120Image (bd₂ a)).mp ⟨a,rfl⟩
  have z : (y-x+bd₂ a + -y) % 2 = (-x) % 2 := by omega
  unfold selectedV7120Act
  rw [z]

theorem selectedV7202Fill (p : SSet.Path N₂ n) (a : ℤ × ℤ) :
    ∃ u : Fin (n+1) → ℤ, u 0 = 0 ∧
      ∃! q : D₂ n, (N₂).spine n q = p ∧ q.val.2 = labels202 u a := by
  let b := fun i : Fin n => (show D₂ 1 from p.arrow i).val.1 0 1
  obtain ⟨v,h⟩ := selectedV7198Potential (fun i => b i - bd₂ a)
  let u := fun i => v i - v 0
  let g := fun i j => u j - u i + bd₂ a
  refine ⟨u,sub_self _,selectedV7200Fill p g (labels202 u a) ?_ ?_ ?_ ?_⟩
  · intro i
    change v i.succ - v 0 - (v i.castSucc - v 0) + bd₂ a = b i
    have e : v i.succ - v i.castSucc = b i - bd₂ a := h i
    omega
  · intro i j k e
    exact if_neg (by omega)
  · intro i j k l r
    unfold SelectedV7120Triangle labels202 g
    rw [if_pos ⟨l,r⟩,(selectedV7120Crossed _ a a).1]
    abel
  intro i j k m l r s
  unfold SelectedV7120Tetra labels202
  rw [if_pos ⟨l,r⟩,if_pos ⟨l.trans r,s⟩,if_pos ⟨r,s⟩,if_pos ⟨l,r.trans s⟩]
  unfold g
  rw [selectedV7202Transport]

theorem selectedV7202Free (p : SSet.Path N₂ 2) (a : ℤ × ℤ) :
    ∃ q : D₂ 2, (N₂).spine 2 q = p ∧ q.val.2 0 1 2 = a := by
  obtain ⟨u,e,q,⟨b,c⟩,_⟩ := selectedV7202Fill p a
  refine ⟨q,b,?_⟩
  rw [c,labels202,if_pos (by decide),e,neg_zero]
  exact (selectedV7120Action 0 0 a a).1

theorem selectedV7202Distinct (p : SSet.Path N₂ 2) :
    ∃ q r : D₂ 2, (N₂).spine 2 q = p ∧ (N₂).spine 2 r = p ∧ q ≠ r := by
  obtain ⟨q,h,a⟩ := selectedV7202Free p 0
  obtain ⟨r,k,b⟩ := selectedV7202Free p (1,0)
  refine ⟨q,r,h,k,?_⟩
  rintro rfl
  exact (show (0 : ℤ × ℤ) ≠ (1,0) by decide) (a.symm.trans b)


def distinguishes202 {v w : Γ₈}
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    {J : Type} (c : T₈ → J) : Prop :=
  ∀ G x y, c x = c y → stable179 (B G) x → stable179 (B G) y

theorem selectedV7202Measure {v w : Γ₈}
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (h : ∀ F, ready197 v w F (B F)) {J : Type} [Fintype J] (c : T₈ → J)
    (a : distinguishes202 B c) (G : Finset T₈) (x : T₈) (k : x ∉ pattern201 (B G)) :
    Fintype.card J - ((insert x G : Finset T₈).image c).card <
      Fintype.card J - (G.image c).card := by
  have n : c x ∉ G.image c := by
    intro m
    obtain ⟨y,l,e⟩ := Finset.mem_image.mp m
    exact k (a G y x e ((h G).2 y (Or.inr l)))
  have b := Finset.card_le_univ ((insert x G : Finset T₈).image c)
  rw [Finset.image_insert,Finset.card_insert_of_notMem n] at b ⊢
  omega

theorem selectedV7202Partition {γ v w : Γ₈}
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (S : Finset Cell200) (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    {J : Type} [Fintype J] (c : T₈ → J) (a : distinguishes202 B c) : finite201 γ := by
  apply (selectedV7202Stop γ).mp
  exact ⟨v,w,S,B,l,r,h,selectedV7202Rank B (fun G => Fintype.card J - (G.image c).card)
    (selectedV7202Measure B (fun G => (h G).2) c a)⟩

theorem selectedV7202Blind {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (S : Finset Cell200) (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    {J : Type} [Fintype J] (c : T₈ → J) :
    ∃ G x y, c x = c y ∧ stable179 (B G) x ∧ gap199 (B G) Set.univ y := by
  have n : ¬ distinguishes202 B c := fun a => e ((selectedV7200Menu γ).mp
    ((selectedV7201Menu γ).mp (selectedV7202Partition l r S B h c a)))
  unfold distinguishes202 at n
  push Not at n
  obtain ⟨G,x,y,b,t,k⟩ := n
  exact ⟨G,x,y,b,t,not_not.mp fun u => k ((selectedV7200Vanish _ (h G).2.1 _
    dense_univ (Set.subset_univ _) y).mp u)⟩

theorem selectedV7202Infinite (p : SSet.Path N₂ 2) :
    ∃ f : ℤ × ℤ → D₂ 2, Function.Injective f ∧ ∀ a, (N₂).spine 2 (f a) = p := by
  choose f h k using selectedV7202Free p
  refine ⟨f,?_,h⟩
  intro a b e
  exact (k a).symm.trans ((congrArg (fun q : D₂ 2 => q.val.2 0 1 2) e).trans (k b))

#print axioms selectedV7202Normal
#print axioms selectedV7202Difference
#print axioms selectedV7202Closed
#print axioms selectedV7202Lifts
#print axioms selectedV7202SpherePair
#print axioms selectedV7202Run
#print axioms selectedV7202History
#print axioms selectedV7202Finite
#print axioms selectedV7202Stop
#print axioms selectedV7202Rank
#print axioms selectedV7202Test
#print axioms selectedV7202Powers
#print axioms selectedV7202Kernel
#print axioms selectedV7202Integer
#print axioms selectedV7202Milnor
#print axioms selectedV7202Transport
#print axioms selectedV7202Fill
#print axioms selectedV7202Free
#print axioms selectedV7202Distinct
#print axioms selectedV7202Measure
#print axioms selectedV7202Partition
#print axioms selectedV7202Blind
#print axioms selectedV7202Infinite
end
end KUOS.Architecture.QiC60KanV7202
