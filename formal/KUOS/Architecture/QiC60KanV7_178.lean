import Mathlib.Combinatorics.SetFamily.LYM
import KUOS.Architecture.QiC60KanV7_177
import KUOS.Architecture.DependentOriginationEtaV139

/-! Weighted orbits, antichains, and pointwise choices of a pivot.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7178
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








section Geometry
variable {q : N₂ _⦋m⦌} {p : (N₂).nonDegenerate n} {x : S₂ m}
local notation "Occ" => SelectedV7158Occurrence (K := N₂) q p x

def mass178 (a : Occ) (i : Fin (n+1)) : ℝ := x.val (a.val i)

def potential178 (a : Occ) (i : Fin (n+1)) (t : ℝ) :=
  weight177 a + if t < mass178 a i then a₀ 1 else 0

theorem selectedV7178Potential (s : Equiv.Perm Occ)
    (h : s ∈ selectedV7159Incidence (K := N₂) q p x) (a : Occ) (i : Fin (n+1)) :
    (∀ t, potential178 (s a) i t = potential178 a i t) ↔
    mass178 (s a) i = mass178 a i := by
  have nz : a₀ 1 ≠ 0 := by
    intro e
    have k := congrArg d₈ e
    rw [selectedV7138Retract,map_zero] at k
    exact one_ne_zero k
  simp only [potential178,selectedV7177Invariant s h a,add_right_inj]
  constructor
  · intro e
    apply le_antisymm
    · by_contra! b
      have k := e (mass178 a i)
      rw [if_pos b,if_neg (lt_irrefl _)] at k
      exact nz k
    by_contra! b
    have k := e (mass178 (s a) i)
    rw [if_neg (lt_irrefl _),if_pos b] at k
    exact nz k.symm
  intro e t
  rw [e]

end Geometry

section Vertices
variable {q : N₂ _⦋m⦌} {p : (N₂).nonDegenerate 0} {x : S₂ m}
local notation "Occ" => SelectedV7158Occurrence (K := N₂) q p x

theorem selectedV7178Orbit (a b : Occ) :
    (∃ s ∈ selectedV7159Incidence (K := N₂) q p x,
      s a = b ∧ ∀ c, mass178 (s c) 0 = mass178 c 0) ↔ mass178 a 0 = mass178 b 0 := by
  constructor
  · rintro ⟨s,_,rfl,h⟩
    exact (h a).symm
  intro e
  obtain ⟨s,l,r,_,k⟩ := selectedV7158Orbit (K := N₂) q p x a b
  refine ⟨s,selectedV7163Vertex q p x s,l,?_⟩
  intro c
  by_cases u : c = a
  · rw [u,l,e]
  by_cases v : c = b
  · rw [v,r,e]
  rw [k c u v]

theorem selectedV7178Blind {D : Type} (F : Occ → D)
    (h : ∀ s ∈ selectedV7159Incidence (K := N₂) q p x, ∀ a, F (s a) = F a)
    (a b : Occ) : F a = F b := by
  obtain ⟨s,l,_⟩ := selectedV7158Orbit (K := N₂) q p x a b
  exact (h s (selectedV7163Vertex q p x s) a).symm.trans (congrArg F l)

end Vertices

theorem selectedV7178Nonconstant (q : N₂ _⦋1⦌) :
    ∃ (p : (N₂).nonDegenerate 0) (x : S₂ 1)
      (a b : SelectedV7158Occurrence (K := N₂) q p x),
      potential178 a 0 (1/2) ≠ potential178 b 0 (1/2) := by
  obtain ⟨p,_⟩ := selectedV7169Triple (selectedV7124Base 2)
  let x : S₂ 1 := ⟨fun i => if i = 0 then 1/3 else 2/3,
    fun i => by
      change (0:ℝ) ≤ (if i = 0 then 1/3 else 2/3)
      split <;> norm_num,by norm_num [Fin.sum_univ_succ]⟩
  let u (i : Fin 2) : ⦋0⦌ ⟶ ⦋1⦌ := SimplexCategory.mkHom (OrderHom.const (Fin 1) i)
  let a (i : Fin 2) : SelectedV7158Occurrence (K := N₂) q p x :=
    ⟨u i,(selectedV7133Point ((N₂).map (u i).op q)).trans (selectedV7133Point p.val).symm,
      fun _ => by
        change (if i = 0 then (1:ℝ)/3 else 2/3) ≠ 0
        split <;> norm_num⟩
  have l : ¬ (1:ℝ)/2 < mass178 (a 0) 0 := by
    change ¬ (1:ℝ)/2 < 1/3
    norm_num
  have r : (1:ℝ)/2 < mass178 (a 1) 0 := by
    change (1:ℝ)/2 < 2/3
    norm_num
  refine ⟨p,x,a 0,a 1,?_⟩
  unfold potential178
  rw [selectedV7177Vertex,selectedV7177Vertex,if_neg l,if_pos r,zero_add,zero_add]
  intro e
  have k := congrArg d₈ e
  rw [map_zero,selectedV7138Retract] at k
  exact zero_ne_one k

section Obstructions
variable {d : Fin n → ℕ} {q : ∀ j, (N₂) _⦋d j⦌}
  {G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))}

theorem selectedV7178Antichain {U : Finset T₈} (h : minimal177 d q G U) :
    ∃ S : ↥U → Finset (Fin n), (∀ x, safe176 d q G (S x)) ∧
      ∀ x y, S x ⊆ S y → x = y := by
  choose S k using fun x : ↥U => ((selectedV7177Private U).mp h).2 x.val x.property
  refine ⟨S,fun x => (k x).1,?_⟩
  intro x y e
  by_contra z
  obtain ⟨j,t,u,v,b⟩ := (k x).2.2 y.val y.property (fun l => z (Subtype.ext l.symm))
  exact (k y).2.1 ⟨j,e t,u,v,b⟩

theorem selectedV7178Sperner {U : Finset T₈} (h : minimal177 d q G U) :
    U.card ≤ n.choose (n / 2) := by
  obtain ⟨S,_,a⟩ := selectedV7178Antichain h
  have inj : Function.Injective S := by
    intro x y e
    exact a x y (fun _ b => e ▸ b)
  let A := Finset.univ.image S
  have ant : IsAntichain (· ⊆ ·) (A : Set (Finset (Fin n))) := by
    intro i hi j hj ne sub
    obtain ⟨x,_,rfl⟩ := Finset.mem_image.mp hi
    obtain ⟨y,_,rfl⟩ := Finset.mem_image.mp hj
    exact ne (congrArg S (a x y sub))
  have l : A.card ≤ (Fintype.card (Fin n)).choose (Fintype.card (Fin n) / 2) :=
    ant.sperner
  unfold A at l
  simpa only [Finset.card_image_of_injective _ inj,Finset.card_univ,Fintype.card_coe,
    Fintype.card_fin] using l

theorem selectedV7178Bounded
    (h : ∀ U : Finset T₈, U.card ≤ n.choose (n / 2) →
      ∃ S, safe176 d q G S ∧ ∀ x ∈ U, hits176 G S x) :
    ∃ S, safe176 d q G S ∧ ∀ x, hits176 G S x := by
  apply selectedV7176Prune
  intro U
  by_contra e
  have b : blocked177 d q G U := by
    intro S a
    by_contra z
    exact e ⟨S,a,fun x k => Classical.byContradiction (fun v => z ⟨x,k,v⟩)⟩
  obtain ⟨V,_,k⟩ := selectedV7177Minimal b
  obtain ⟨S,a,f⟩ := h V (selectedV7178Sperner k)
  obtain ⟨x,l,t⟩ := k.1 S a
  exact t (f x l)

def pairs178 (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
    (G : ∀ j, Set (T₈ × S₂ (d j) × S₂ (d j))) : Prop :=
  ∀ x y, ∃ S, safe176 d q G S ∧ hits176 G S x ∧ hits176 G S y

theorem selectedV7178Pairs (J : T₈ → Fin n)
    (one : ∀ x S, hits176 G S x ↔ J x ∈ S) :
    pairs178 d q G ↔ ∃ S, safe176 d q G S ∧ ∀ x, hits176 G S x := by
  constructor
  · intro h
    let S := Finset.univ.filter (fun i => ∃ x, J x = i)
    refine ⟨S,?_,fun x => (one x S).mpr (Finset.mem_filter.mpr ⟨Finset.mem_univ _,x,rfl⟩)⟩
    intro i hi j hj
    obtain ⟨x,e⟩ := (Finset.mem_filter.mp hi).2
    obtain ⟨y,f⟩ := (Finset.mem_filter.mp hj).2
    obtain ⟨B,a,b,c⟩ := h x y
    exact a i (e ▸ (one x B).mp b) j (f ▸ (one y B).mp c)
  rintro ⟨S,a,b⟩ x y
  exact ⟨S,a,b x,b y⟩

theorem selectedV7178Two (J : T₈ → Fin n)
    (one : ∀ x S, hits176 G S x ↔ J x ∈ S)
    {U : Finset T₈} (h : minimal177 d q G U) : U.card ≤ 2 := by
  by_contra! k
  let S := Finset.univ.filter (fun i => ∃ x ∈ U, J x = i)
  have safe : safe176 d q G S := by
    intro i hi j hj
    obtain ⟨x,b,e⟩ := (Finset.mem_filter.mp hi).2
    obtain ⟨y,c,f⟩ := (Finset.mem_filter.mp hj).2
    have sub : ({x,y} : Finset T₈) ⊂ U := by
      refine ⟨?_,?_⟩
      · intro z hz
        rcases Finset.mem_insert.mp hz with rfl | w
        · exact b
        exact (Finset.mem_singleton.mp w).symm ▸ c
      intro l
      have u := Finset.card_le_card l
      have t : ({x,y} : Finset T₈).card ≤ 2 := by
        by_cases z : x = y
        · subst y
          simp
        rw [Finset.card_insert_of_notMem (by simpa using z),Finset.card_singleton]
      omega
    have w := h.2 _ sub
    by_contra bad
    apply w
    intro B a
    by_cases l : hits176 G B x
    · by_cases r : hits176 G B y
      · exact False.elim (bad (a i (e ▸ (one x B).mp l) j (f ▸ (one y B).mp r)))
      exact ⟨y,by simp,r⟩
    exact ⟨x,by simp,l⟩
  obtain ⟨x,b,e⟩ := h.1 S safe
  exact e ((one x S).mpr (Finset.mem_filter.mpr ⟨Finset.mem_univ _,x,b,rfl⟩))

end Obstructions

structure Plan178 (δ ε : Γ₈) where
  size : ℕ
  dim : Fin size → ℕ
  cell : ∀ j, N₂ _⦋dim j⦌
  idx : T₈ → Fin size
  left : ∀ j, T₈ → S₂ (dim j)
  right : ∀ j, T₈ → S₂ (dim j)
  pivot : ∀ j, T₈ → S₂ (dim j)
  ends : ∀ j x, idx x = j → R₇ N₂ (cell j) (left j x) = e₈ δ x ∧
    R₇ N₂ (cell j) (right j x) = e₈ ε x
  rim : ∀ j x, idx x = j → x ∈ b₉ → left j x = pivot j x ∧ right j x = pivot j x

theorem selectedV7178Plan (δ ε : Γ₈) (t : T₈ → I) :
    ∃ P : Plan178 δ ε, ∀ j x, P.pivot j x = L₇ (P.left j x) (P.right j x) (t x) := by
  obtain ⟨n,d,q,G,⟨cov,b⟩⟩ := selectedV7175Raw δ ε
  choose J u v l using cov
  have aux (j : Fin n) (x : T₈) : ∃ a c : S₂ (d j), J x = j → (x,a,c) ∈ G j := by
    by_cases e : J x = j
    · subst j
      exact ⟨u x,v x,fun _ => l x⟩
    exact ⟨V₅ 0,V₅ 0,fun h => False.elim (e h)⟩
  choose A B k using aux
  refine ⟨⟨n,d,q,J,A,B,fun j x => L₇ (A j x) (B j x) (t x),?_,?_⟩,fun _ _ => rfl⟩
  · intro j x e
    have r := b j x _ _ (k j x e)
    exact ⟨r.1,r.2.1⟩
  intro j x e r
  have z := (b j x _ _ (k j x e)).2.2 r
  have t₁ : A j x = L₇ (A j x) (B j x) (t x) := by
    rw [z,selectedV7147Fixed]
  exact ⟨t₁,z.symm.trans t₁⟩

section Bridge
variable {δ ε : Γ₈} (P : Plan178 δ ε)

def graph178 (F : ∀ j, T₈ → S₂ (P.dim j)) (j : Fin P.size) :
    Set (T₈ × S₂ (P.dim j) × S₂ (P.dim j)) :=
  {z | P.idx z.1 = j ∧ z.2.1 = F j z.1 ∧ z.2.2 = P.pivot j z.1}

theorem selectedV7178Hit (F : ∀ j, T₈ → S₂ (P.dim j)) (x : T₈) (S : Finset (Fin P.size)) :
    hits176 (graph178 P F) S x ↔ P.idx x ∈ S := by
  constructor
  · rintro ⟨j,k,u,v,e⟩
    have z : P.idx x = j := e.1
    exact z.symm ▸ k
  intro k
  exact ⟨P.idx x,k,F _ x,P.pivot _ x,rfl,rfl,rfl⟩

def good178 : Prop :=
  pairs178 P.dim P.cell (graph178 P P.left) ∧ pairs178 P.dim P.cell (graph178 P P.right)

theorem selectedV7178Bridge (h : good178 P) : bridge177 δ ε := by
  obtain ⟨S,l,a⟩ := (selectedV7178Pairs P.idx (selectedV7178Hit P P.left)
    (q := P.cell)).mp h.1
  obtain ⟨B,r,b⟩ := (selectedV7178Pairs P.idx (selectedV7178Hit P P.right)
    (q := P.cell)).mp h.2
  refine ⟨P.size,P.size,P.dim,P.dim,P.cell,P.cell,graph178 P P.left,graph178 P P.right,
    ⟨?_,fun _ _ => ⟨S,l,fun x _ => a x⟩⟩,⟨?_,fun _ _ => ⟨B,r,fun x _ => b x⟩⟩,?_⟩
  · intro j x u v e
    change P.idx x = j ∧ u = P.left j x ∧ v = P.pivot j x at e
    rw [e.2.1,e.2.2]
    exact ⟨(P.ends j x e.1).1,fun t => (P.rim j x e.1 t).1⟩
  · intro j x u v e
    change P.idx x = j ∧ u = P.right j x ∧ v = P.pivot j x at e
    rw [e.2.1,e.2.2]
    exact ⟨(P.ends j x e.1).2,fun t => (P.rim j x e.1 t).2⟩
  intro x j i u v w z e f
  change P.idx x = j ∧ u = P.left j x ∧ v = P.pivot j x at e
  change P.idx x = i ∧ w = P.right i x ∧ z = P.pivot i x at f
  rw [e.2.2,f.2.2,← e.1,← f.1]

theorem selectedV7178Middle (h : good178 P) : ∃ y : Γ₈, voted175 δ y ∧ voted175 ε y :=
  selectedV7177Middle (selectedV7178Bridge P h)

theorem selectedV7178Conflict (e : C₉ δ ≠ C₉ ε) : ¬ good178 P := by
  intro h
  obtain ⟨y,a,b⟩ := selectedV7178Middle P h
  have l := (selectedV7171Stage _ _).mp (selectedV7174Patch (selectedV7175Vote.mp a))
  have r := (selectedV7171Stage _ _).mp (selectedV7174Patch (selectedV7175Vote.mp b))
  exact e (l.trans r.symm)

end Bridge

def local178 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (P : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ good178 P

theorem selectedV7178Kernel (h : local178) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7177Kernel
  intro γ k
  obtain ⟨v,w,P,l,r,b⟩ := h γ k
  exact ⟨v,w,l,r,selectedV7178Bridge P b⟩

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7178Homotopy (γ : Γ₈) :
    γ.Homotopic (w₀ (d₈ (C₉ γ))) ↔
      ∃ f : P₂, val₂ f = C₉ γ ∧ ∀ s, test176 N₂ f.map s := by
  rw [← selectedV7159Equal,selectedV7171Sphere,selectedV7177Image]
  exact eq_comm

theorem selectedV7178Standard (h : local178) (γ : Γ₈) :
    γ.Homotopic (w₀ (d₈ (C₉ γ))) :=
  (selectedV7178Homotopy γ).mpr (selectedV7177Comparison.mpr
    (selectedV7178Kernel h).2.1 (C₉ γ))

theorem selectedV7178Weak :
    (∀ γ : Γ₈, γ.Homotopic (w₀ (d₈ (C₉ γ)))) ↔ Function.Bijective a₀ := by
  rw [selectedV7138Complete,← selectedV7177Comparison]
  constructor
  · intro h y
    obtain ⟨γ,rfl⟩ := selectedV7159Onto y
    exact (selectedV7178Homotopy γ).mp (h γ)
  exact fun h γ => (selectedV7178Homotopy γ).mpr (h (C₉ γ))

theorem selectedV7178Boundary (z w : ℤ) :
    (∀ i : Fin 3, stdSimplex.δ i ≫ (rep177 z).map = stdSimplex.δ i ≫ (rep177 w).map) ∧
    (val₂ (rep177 z) = val₂ (rep177 w) ↔ z = w) := by
  refine ⟨selectedV7177Boundary z w,?_,fun e => congrArg (fun t => val₂ (rep177 t)) e⟩
  intro e
  have k := congrArg d₈ e
  simpa only [(selectedV7177Pass z).1,(selectedV7177Pass w).1,selectedV7138Retract] using k

theorem selectedV7178NoRead :
    ¬ ∃ F : (Fin 3 → (Δ[1] ⟶ S₆ N₂)) → G₀,
      ∀ f : P₂, (∀ s, test176 N₂ f.map s) →
        F (fun i => stdSimplex.δ i ≫ f.map) = val₂ f := by
  rintro ⟨F,h⟩
  obtain ⟨b,k⟩ := selectedV7178Boundary 0 1
  apply (zero_ne_one : (0 : ℤ) ≠ 1)
  apply k.mp
  exact (h (rep177 0) (selectedV7177Pass 0).2).symm.trans
    ((congrArg F (funext b)).trans (h (rep177 1) (selectedV7177Pass 1).2))

#print axioms selectedV7178Potential
#print axioms selectedV7178Orbit
#print axioms selectedV7178Blind
#print axioms selectedV7178Nonconstant
#print axioms selectedV7178Antichain
#print axioms selectedV7178Sperner
#print axioms selectedV7178Bounded
#print axioms selectedV7178Pairs
#print axioms selectedV7178Two
#print axioms selectedV7178Plan
#print axioms selectedV7178Hit
#print axioms selectedV7178Bridge
#print axioms selectedV7178Middle
#print axioms selectedV7178Conflict
#print axioms selectedV7178Kernel
#print axioms selectedV7178Homotopy
#print axioms selectedV7178Standard
#print axioms selectedV7178Weak
#print axioms selectedV7178Boundary
#print axioms selectedV7178NoRead
end
end KUOS.Architecture.QiC60KanV7178
