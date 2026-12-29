import KUOS.Architecture.TwoTruthsReobservationV12
import KUOS.Architecture.QiC60KanV7_178
import KUOS.Architecture.DependentOriginationEtaV139

/-! Closed seams, local pivot repair, and minimal reobservation support.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7179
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

def sym179 (s : Equiv.Perm Occ) : Prop :=
  s ∈ selectedV7159Incidence (K := N₂) q p x ∧ ∀ a i, mass178 (s a) i = mass178 a i

theorem selectedV7179Threshold (s : Equiv.Perm Occ) :
    sym179 s ↔ s ∈ selectedV7159Incidence (K := N₂) q p x ∧
      ∀ a i t, potential178 (s a) i t = potential178 a i t := by
  constructor
  · rintro ⟨h,f⟩
    exact ⟨h,fun a i => (selectedV7178Potential s h a i).mpr (f a i)⟩
  rintro ⟨h,f⟩
  exact ⟨h,fun a i => (selectedV7178Potential s h a i).mp (f a i)⟩

theorem selectedV7179Orbit (a b : Occ) :
    (∃ s : Equiv.Perm Occ, sym179 s ∧ s a = b) ↔
      ∀ F : Occ → Prop, (∀ s : Equiv.Perm Occ, sym179 s → ∀ c, F (s c) ↔ F c) →
        (F b ↔ F a) := by
  constructor
  · rintro ⟨s,h,rfl⟩ F k
    exact k s h a
  intro test
  let F := fun y : Occ => ∃ s : Equiv.Perm Occ, sym179 s ∧ s a = y
  have step (s : Equiv.Perm Occ) (h : sym179 s) (c : Occ) (k : F c) : F (s c) := by
    obtain ⟨t,l,rfl⟩ := k
    refine ⟨s * t,⟨(selectedV7159Incidence (K := N₂) q p x).mul_mem h.1 l.1,?_⟩,rfl⟩
    intro u i
    exact (h.2 (t u) i).trans (l.2 u i)
  have inv (s : Equiv.Perm Occ) (h : sym179 s) : sym179 s.symm := by
    refine ⟨(selectedV7159Incidence (K := N₂) q p x).inv_mem h.1,?_⟩
    intro u i
    have e := (h.2 (s.symm u) i).symm
    rw [s.apply_symm_apply] at e
    exact e
  have fixed (s : Equiv.Perm Occ) (h : sym179 s) (c : Occ) : F (s c) ↔ F c := by
    refine ⟨fun k => ?_,step s h c⟩
    have z := step s.symm (inv s h) (s c) k
    rw [s.symm_apply_apply] at z
    exact z
  exact (test F fixed).mpr ⟨1,⟨(selectedV7159Incidence (K := N₂) q p x).one_mem,fun _ _ => rfl⟩,rfl⟩

end Orbits

section Local
variable {δ ε : Γ₈} (P : Plan178 δ ε)
  (F : ∀ j, T₈ → S₂ (P.dim j))

def slice179 (t : I) (x : T₈) : X₀ :=
  R₇ N₂ (P.cell (P.idx x)) (L₇ (F (P.idx x) x) (P.pivot (P.idx x) x) t)

theorem selectedV7179Slice (h : pairs178 P.dim P.cell (graph178 P F)) (t : I) :
    Continuous (slice179 P F t) := by
  obtain ⟨S,a,b⟩ := (selectedV7178Pairs P.idx (selectedV7178Hit P F) (q := P.cell)).mp h
  obtain ⟨H,e,_⟩ := selectedV7176Glue a b
  have k : slice179 P F t = fun x => H (t,x) := by
    funext x
    have i := (selectedV7178Hit P F x S).mp (b x)
    exact (e (P.idx x) x (F (P.idx x) x) (P.pivot (P.idx x) x)
      (subset_closure ⟨i,rfl,rfl,rfl⟩) t).symm
  rw [k]
  exact H.continuous.comp (continuous_const.prodMk continuous_id)

theorem selectedV7179Exact :
    pairs178 P.dim P.cell (graph178 P F) ↔
      ∀ t ∈ ({α₈,β₈} : Set I), Continuous (slice179 P F t) := by
  refine ⟨fun h t _ => selectedV7179Slice P F h t,?_⟩
  intro h
  apply (selectedV7178Pairs P.idx (selectedV7178Hit P F) (q := P.cell)).mpr
  refine ⟨Finset.univ,?_,fun x => (selectedV7178Hit P F x _).mpr (Finset.mem_univ _)⟩
  intro i _ j _ x u v w z l r t ht
  let V : C(T₈,X₀) := ⟨slice179 P F t,h t ht⟩
  have read (k y a b) (e : (y,a,b) ∈ graph178 P F k) :
      R₇ N₂ (P.cell k) (L₇ a b t) = V y := by
    change P.idx y = k ∧ a = F k y ∧ b = P.pivot k y at e
    rw [e.2.1,e.2.2,← e.1]
    rfl
  exact (selectedV7168Limit (P.cell i) V t _ (read i) x u v l).trans
    (selectedV7168Limit (P.cell j) V t _ (read j) x w z r).symm

def stable179 (x : T₈) : Prop :=
  ∀ t ∈ ({α₈,β₈} : Set I), ContinuousAt (slice179 P P.left t) x ∧
    ContinuousAt (slice179 P P.right t) x

theorem selectedV7179Local : good178 P ↔ ∀ x, stable179 P x := by
  unfold good178
  rw [selectedV7179Exact,selectedV7179Exact]
  constructor
  · exact fun h x t e => ⟨(h.1 t e).continuousAt,(h.2 t e).continuousAt⟩
  intro k
  exact ⟨fun t e => continuous_iff_continuousAt.mpr (fun x => (k x t e).1),
    fun t e => continuous_iff_continuousAt.mpr (fun x => (k x t e).2)⟩

theorem selectedV7179Self (h : pairs178 P.dim P.cell (graph178 P F))
    (i : Fin P.size) (x : T₈) (u v w z : S₂ (P.dim i))
    (l : (x,u,v) ∈ closure (graph178 P F i)) (r : (x,w,z) ∈ closure (graph178 P F i)) :
    ∀ t, R₇ N₂ (P.cell i) (L₇ u v t) = R₇ N₂ (P.cell i) (L₇ w z t) := by
  intro t
  let V : C(T₈,X₀) := ⟨slice179 P F t,selectedV7179Slice P F h t⟩
  have read (y a b) (e : (y,a,b) ∈ graph178 P F i) :
      R₇ N₂ (P.cell i) (L₇ a b t) = V y := by
    change P.idx y = i ∧ a = F i y ∧ b = P.pivot i y at e
    rw [e.2.1,e.2.2,← e.1]
    rfl
  exact (selectedV7168Limit (P.cell i) V t _ read x u v l).trans
    (selectedV7168Limit (P.cell i) V t _ read x w z r).symm
end Local

section Repair
open KUOS.Architecture.TwoTruthsReobservationV12 (required determinesIff)
variable {k : ℕ} {δ ε : Γ₈} (A : (Fin k → Bool) → Plan178 δ ε)

def read179 (x : T₈) (w : Fin k → Bool) : List Bool :=
  [decide (stable179 (A w) x)]

def need179 (x : T₈) := required (read179 A x)

theorem selectedV7179Least (x : T₈) (D : Finset (Fin k)) :
    (∀ u v : Fin k → Bool, (∀ i ∈ D, u i = v i) →
      (stable179 (A u) x ↔ stable179 (A v) x)) ↔ need179 A x ⊆ D := by
  rw [need179,← determinesIff]
  constructor
  · intro h u v e
    by_cases b : stable179 (A u) x
    · simp [read179,b,(h u v e).mp b]
    have c : ¬ stable179 (A v) x := fun z => b ((h u v e).mpr z)
    simp [read179,b,c]
  intro h u v e
  have b := h u v e
  unfold read179 at b
  have z := (List.cons.inj b).1
  constructor
  · intro t
    exact of_decide_eq_true (z.symm.trans (decide_eq_true t))
  intro t
  exact of_decide_eq_true (z.trans (decide_eq_true t))

theorem selectedV7179NoGo (x : T₈) (D : Finset (Fin k)) (i : Fin k)
    (r : i ∈ need179 A x) (miss : i ∉ D) :
    ¬ ∃ f : (↥D → Bool) → Prop, ∀ w : Fin k → Bool,
      f (fun j => w j.val) ↔ stable179 (A w) x := by
  rintro ⟨f,h⟩
  apply miss
  refine (selectedV7179Least A x D).mp ?_ r
  intro u v e
  have z : (fun j : ↥D => u j.val) = (fun j : ↥D => v j.val) :=
    funext fun j => e j.val j.property
  rw [← h u,← h v,z]

def patch179 (x : T₈) (u v : Fin k → Bool) (i : Fin k) :=
  if i ∈ need179 A x then v i else u i

theorem selectedV7179Repair (x : T₈) (u v : Fin k → Bool)
    (ok : stable179 (A v) x) :
    stable179 (A (patch179 A x u v)) x ∧
    ∀ y, Disjoint (need179 A x) (need179 A y) →
      (stable179 (A (patch179 A x u v)) y ↔ stable179 (A u) y) := by
  have keep (y : T₈) := (selectedV7179Least A y (need179 A y)).mpr (fun _ h => h)
  refine ⟨(keep x _ v (fun i h => if_pos h)).mpr ok,?_⟩
  intro y d
  exact keep y _ u (fun i h => if_neg (fun t => Finset.disjoint_left.mp d t h))

def matching179 (W : T₈ → Fin k → Bool) : Prop :=
  ∀ x y i, i ∈ need179 A x → i ∈ need179 A y → W x i = W y i

theorem selectedV7179Assemble (W : T₈ → Fin k → Bool)
    (ok : ∀ x, stable179 (A (W x)) x) (matchW : matching179 A W) :
    ∃ w : Fin k → Bool, good178 (A w) ∧ ∀ x i, i ∈ need179 A x → w i = W x i := by
  have one (i : Fin k) : ∃ b : Bool, ∀ x, i ∈ need179 A x → b = W x i := by
    by_cases h : ∃ x, i ∈ need179 A x
    · obtain ⟨x,e⟩ := h
      exact ⟨W x i,fun y t => matchW x y i e t⟩
    exact ⟨false,fun y t => False.elim (h ⟨y,t⟩)⟩
  choose w h using one
  refine ⟨w,(selectedV7179Local _).mpr ?_,fun x i => h i x⟩
  intro x
  have b := (selectedV7179Least A x (need179 A x)).mpr (fun _ e => e)
  exact (b w (W x) (fun i => h i x)).mpr (ok x)

theorem selectedV7179Finite :
    (∃ w, good178 (A w)) ↔
      ∀ U : Finset T₈, ∃ w, ∀ x ∈ U, stable179 (A w) x := by
  simp only [selectedV7179Local]
  exact selectedV7169FiniteTest (fun w x => stable179 (A w) x)

theorem selectedV7179Overlap (each : ∀ x, ∃ w, stable179 (A w) x)
    (bad : ¬ ∃ w, good178 (A w)) :
    ∃ x y : T₈, x ≠ y ∧ ∃ i, i ∈ need179 A x ∧ i ∈ need179 A y := by
  choose W h using each
  by_contra e
  apply bad
  have m : matching179 A W := by
    intro x y i a b
    have z : x = y := Classical.byContradiction (fun n => e ⟨x,y,n,i,a,b⟩)
    rw [z]
  obtain ⟨w,k₁,_⟩ := selectedV7179Assemble A W h m
  exact ⟨w,k₁⟩

end Repair

theorem selectedV7179Diagonal (δ : Γ₈) : ∃ P : Plan178 δ δ, good178 P := by
  obtain ⟨P,_⟩ := selectedV7178Plan δ δ (fun _ => 0)
  let Q : Plan178 δ δ :=
    ⟨P.size,P.dim,P.cell,P.idx,P.left,P.left,P.left,
      fun j x e => ⟨(P.ends j x e).1,(P.ends j x e).1⟩,fun _ _ _ _ => ⟨rfl,rfl⟩⟩
  have a : pairs178 Q.dim Q.cell (graph178 Q Q.left) := by
    apply (selectedV7179Exact Q Q.left).mpr
    intro t _
    have e : slice179 Q Q.left t = ⇑(e₈ δ) := by
      funext x
      change R₇ N₂ (P.cell (P.idx x)) (L₇ (P.left (P.idx x) x) (P.left (P.idx x) x) t) = _
      rw [selectedV7147Fixed]
      exact (P.ends _ x rfl).1
    rw [e]
    exact (e₈ δ).continuous
  exact ⟨Q,a,a⟩

theorem selectedV7179TwoValues (q : N₂ _⦋1⦌) (u v : S₂ 1)
    (F : T₈ → X₀) (c : Continuous F)
    (a : ∀ x, F x = R₇ N₂ q u ∨ F x = R₇ N₂ q v)
    (x y : T₈) (l : F x = R₇ N₂ q u) (r : F y = R₇ N₂ q v) :
    R₇ N₂ q u = R₇ N₂ q v := by
  have cl (w : S₂ 1) : IsClosed (F ⁻¹' {R₇ N₂ q w}) := by
    have k := selectedV7167Image (K := N₂) q {w} isClosed_singleton
    rw [Set.image_singleton] at k
    exact k.preimage c
  obtain ⟨z,_,b,e⟩ := isPreconnected_closed_iff.mp
    (isPreconnected_univ : _root_.IsPreconnected (Set.univ : Set T₈)) _ _ (cl u) (cl v)
    (fun i _ => a i) ⟨x,Set.mem_univ _,l⟩ ⟨y,Set.mem_univ _,r⟩
  exact (show F z = R₇ N₂ q u from b).symm.trans e

theorem selectedV7179Spike :
    ∃ (δ : Γ₈) (P Q : Plan178 δ δ) (x : T₈), x ∉ b₉ ∧
      ¬ pairs178 P.dim P.cell (graph178 P P.left) ∧
      ¬ pairs178 P.dim P.cell (graph178 P P.right) ∧ good178 Q ∧
      (∀ y, y ≠ x → ∀ t, slice179 P P.left t y = slice179 Q Q.left t y ∧
        slice179 P P.right t y = slice179 Q Q.right t y) ∧
      slice179 P P.left α₈ x ≠ slice179 Q Q.left α₈ x := by
  obtain ⟨q,l,_,edge⟩ := selectedV7168Edge
  let δ : Γ₈ := Path.refl z₀
  let x : T₈ := (α₈,α₈)
  have nx : x ∉ b₉ := by
    have h : α₈ ≠ 0 := fun e => by
      have a := congrArg Subtype.val e
      change (1:ℝ)/3 = 0 at a
      norm_num at a
    have k : α₈ ≠ 1 := fun e => by
      have a := congrArg Subtype.val e
      change (1:ℝ)/3 = 1 at a
      norm_num at a
    change ¬ ((α₈ = 0 ∨ α₈ = 1) ∨ (α₈ = 0 ∨ α₈ = 1))
    exact fun e => e.elim (fun z => z.elim h k) (fun z => z.elim h k)
  let u : S₂ 1 := V₅ 0
  let v : S₂ 1 := V₅ 1
  let P : Plan178 δ δ :=
    ⟨1,fun _ => 1,fun _ => q,fun _ => 0,fun _ _ => u,fun _ _ => u,
     fun _ y => if y = x then v else u,fun _ _ _ => ⟨l,l⟩,by
       intro j y _ b
       have n : y ≠ x := fun e => nx (e ▸ b)
       exact ⟨(if_neg n).symm,(if_neg n).symm⟩⟩
  let Q : Plan178 δ δ :=
    ⟨1,fun _ => 1,fun _ => q,fun _ => 0,fun _ _ => u,fun _ _ => u,fun _ _ => u,
     fun _ _ _ => ⟨l,l⟩,fun _ _ _ _ => ⟨rfl,rfl⟩⟩
  have eq (y : T₈) (b : y ≠ x) (t : I) : slice179 P P.left t y = R₇ N₂ q u := by
    change R₇ N₂ q (L₇ u (if y = x then v else u) t) = _
    rw [if_neg b,selectedV7147Fixed]
  have fixed (t : I) (y : T₈) : slice179 Q Q.left t y = R₇ N₂ q u := by
    change R₇ N₂ q (L₇ u u t) = _
    rw [selectedV7147Fixed]
  have hit : slice179 P P.left α₈ x = R₇ N₂ q (L₇ u v α₈) := by
    change R₇ N₂ q (L₇ u (if x = x then v else u) α₈) = _
    rw [if_pos rfl]
  have off : R₇ N₂ q (L₇ u v α₈) ≠ R₇ N₂ q u := by
    rw [show R₇ N₂ q u = o₀ from l]
    exact edge _ (by change (0:ℝ) < 1/3; norm_num) (by change (1:ℝ)/3 < 1; norm_num)
  have fail : ¬ pairs178 P.dim P.cell (graph178 P P.left) := by
    intro h
    have k : ((0,0) : T₈) ≠ x := by
      intro e
      apply nx
      rw [← e]
      exact Or.inl (Or.inl rfl)
    apply off
    refine selectedV7179TwoValues q _ _ _ (selectedV7179Slice P P.left h α₈) ?_ x (0,0) hit (eq _ k _)
    intro y
    by_cases e : y = x
    · subst y
      exact Or.inl hit
    exact Or.inr (eq y e _)
  have pass : pairs178 Q.dim Q.cell (graph178 Q Q.left) := by
    apply (selectedV7179Exact Q Q.left).mpr
    intro t _
    rw [show slice179 Q Q.left t = fun _ => R₇ N₂ q u from funext (fixed t)]
    exact continuous_const
  refine ⟨δ,P,Q,x,nx,fail,fail,⟨pass,pass⟩,?_,?_⟩
  · intro y e t
    have k := (eq y e t).trans (fixed t y).symm
    exact ⟨k,k⟩
  rw [hit,fixed]
  exact off

def covered179 : Prop :=
  ∀ γ : Γ₈, SelectedV7139Closed γ →
    ∃ (v w : Γ₈) (k : ℕ)
      (A : (Fin k → Bool) → Plan178 (normalized173 v) (normalized173 w))
      (W : T₈ → Fin k → Bool),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
      (∀ x, stable179 (A (W x)) x) ∧ matching179 A W

theorem selectedV7179Tracks (h : covered179) : local178 := by
  intro γ c
  obtain ⟨v,w,k,A,W,l,r,b,e⟩ := h γ c
  obtain ⟨u,g,_⟩ := selectedV7179Assemble A W b e
  exact ⟨v,w,A u,l,r,g⟩

theorem selectedV7179Powers (h : covered179) {γ u : Γ₈}
    (c : SelectedV7139Closed γ) (t : track172 γ u) :
    spherical173 (sq172 u) ∧ spherical173 (cube172 u) := by
  obtain ⟨v,w,P,l,r,b⟩ := selectedV7179Tracks h γ c
  exact selectedV7177Powers c t l r (selectedV7178Bridge P b)

theorem selectedV7179Kernel (h : covered179) :
    Subsingleton fibre173 ∧ (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) :=
  selectedV7178Kernel (selectedV7179Tracks h)

theorem selectedV7179Standard (h : covered179) :
    (∀ γ : Γ₈, γ.Homotopic (w₀ (d₈ (C₉ γ)))) ∧ Function.Bijective a₀ := by
  have k := selectedV7178Standard (selectedV7179Tracks h)
  exact ⟨k,selectedV7178Weak.mp k⟩

local notation "P₂" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₂" => selectedV7128Two (X := X₀) (x := base177)

theorem selectedV7179NoFactor {D : Type}
    (observe : (Fin 3 → (Δ[1] ⟶ S₆ N₂)) → D) :
    ¬ ∃ r : D → Γ₈, ∀ f : P₂, (∀ s, test176 N₂ f.map s) →
      (r (observe (fun i => stdSimplex.δ i ≫ f.map))).Homotopic (w₀ (d₈ (val₂ f))) := by
  rintro ⟨r,h⟩
  apply selectedV7178NoRead
  refine ⟨fun b => C₉ (r (observe b)),?_⟩
  intro f t
  have e := (selectedV7159Equal _ _).mpr (h f t)
  rw [selectedV7171Sphere] at e
  exact e.trans ((selectedV7177Image (val₂ f)).mp ⟨f,rfl,t⟩)

#print axioms selectedV7179Threshold
#print axioms selectedV7179Orbit
#print axioms selectedV7179Slice
#print axioms selectedV7179Exact
#print axioms selectedV7179Local
#print axioms selectedV7179Self
#print axioms selectedV7179Least
#print axioms selectedV7179NoGo
#print axioms selectedV7179Repair
#print axioms selectedV7179Assemble
#print axioms selectedV7179Finite
#print axioms selectedV7179Overlap
#print axioms selectedV7179Diagonal
#print axioms selectedV7179TwoValues
#print axioms selectedV7179Spike
#print axioms selectedV7179Tracks
#print axioms selectedV7179Powers
#print axioms selectedV7179Kernel
#print axioms selectedV7179Standard
#print axioms selectedV7179NoFactor
end
end KUOS.Architecture.QiC60KanV7179
