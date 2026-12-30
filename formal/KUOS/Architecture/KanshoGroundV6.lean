import KUOS.Architecture.KanshoGroundV5

/-! Transfer through actual two-witness incidence regions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.KanshoGroundV6
open KUOS.Architecture.KanshoGroundV5
set_option autoImplicit false
set_option maxHeartbeats 4000000
set_option maxRecDepth 16384
open scoped Classical
section
variable {P Q R : Prop}
theorem bridge (h : P ↔ Q) (f : P → R) : Q → R := fun q => f (h.mpr q)
theorem routes (h : P ↔ Q) (f : P → R) (g : Q → R) : (P ∨ Q) → R :=
  fun a => a.elim f (fun q => g (h.mp (h.mpr q)))
theorem cycleBlocked (P : Prop) (n : ¬ P) : ¬ ((P → P) → P) := fun h => n (h id)
theorem reserveGate (past setup saved future : ℕ)
    (a : setup ≤ past) (b : future ≤ saved) :
    setup + future ≤ past + saved := Nat.add_le_add a b
theorem learnedBudget (fit check run old n low : ℕ)
    (a : fit ≤ low * (old - (check+run))) (b : check+run ≤ old) (c : low ≤ n) :
    fit + n * (check+run) ≤ n * old :=
  reuseBound fit check run old n (a.trans (Nat.mul_le_mul_right _ c)) b
theorem noForecast (setup : ℕ) (a : 0 < setup) :
    ¬ ∀ n : ℕ, setup ≤ n := fun h => Nat.not_le_of_lt a (h 0)
end
noncomputable section
open KUOS.Architecture.QiC60KanV7203
open KUOS.Architecture.QiC60KanV7202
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
open KUOS.Architecture.QiC60SharedEdgeV7120
open KUOS.Architecture.QiC60SharedEdgeV7121
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "T₈" => (I × I)
local notation "o₀" => selectedV7128Base
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "Γ₈" => Path z₀ z₀
local notation "C₉" => selectedV7159Class
open scoped Classical




local notation "S₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "α₈" => (⟨1/3,by constructor <;> norm_num⟩ : I)
local notation "β₈" => (⟨2/3,by constructor <;> norm_num⟩ : I)

variable {δ ε : Γ₈} (P : Plan178 δ ε)
local notation "Triple" => (fun j => S₂ (P.dim j) × S₂ (P.dim j) × S₂ (P.dim j))
local notation "times" => ({α₈,β₈} : Set I)




def Joint (i j : Fin P.size) (u : Triple i) (v : Triple j) : Set T₈ :=
  {z | (z,u) ∈ closure (raw181 P Set.univ i) ∧ (z,v) ∈ closure (raw181 P Set.univ j)}

def Region (c : Pair203) (A : Set T₈) : Prop :=
  ∃ (i j : Fin P.size) (u : Triple i) (v : Triple j),
    (⟨P.dim i,P.cell i⟩,⟨P.dim j,P.cell j⟩) = c ∧ A = Joint P i j u v

theorem closedJoint (i j : Fin P.size) (u : Triple i) (v : Triple j) :
    IsClosed (Joint P i j u v) := by
  have a : Continuous (fun z : T₈ => (z,u)) := continuous_id.prodMk continuous_const
  have b : Continuous (fun z : T₈ => (z,v)) := continuous_id.prodMk continuous_const
  exact ((isClosed_closure (s := raw181 P Set.univ i)).preimage a).inter
    ((isClosed_closure (s := raw181 P Set.univ j)).preimage b)

theorem moveBase {X Y : Type} [MetricSpace X] [MetricSpace Y]
    (a : (T₈ × X) × (T₈ × Y)) (x y : T₈) (u : X) (v : Y) :
    dist ((x,a.1.2),(x,a.2.2)) ((x,u),(x,v)) ≤ dist a ((y,u),(y,v)) := by
  simp only [Prod.dist_eq, dist_self, max_eq_right dist_nonneg]
  exact max_le_max (le_max_right _ _) (le_max_right _ _)

theorem clashRegion (c : Pair203) (y : T₈) (h : clash203 P c y) :
    ∃ A : Set T₈, Region P c A ∧ y ∈ A ∧ IsClosed A ∧ ∀ x ∈ A, clash203 P c x := by
  obtain ⟨i,j,u,v,k,l,m,b,t,p,r,o,d⟩ := h
  refine ⟨Joint P i j u v,⟨i,j,u,v,k,rfl⟩,⟨l,m⟩,closedJoint P i j u v,?_⟩
  intro x hx
  refine ⟨i,j,u,v,k,hx.1,hx.2,b,t,p,r,o,?_⟩
  intro a e
  exact (d ((y,a.1.2),(y,a.2.2)) e).trans (moveBase a y x u v)

variable {v w : Γ₈}
local notation "Family₆" => (Finset T₈ → Plan178 (normalized173 v) (normalized173 w))

theorem missedRegion (B : Family₆) (G : Finset T₈)
    (h : ready197 v w G (B G)) (c : Pair203) (y : T₈) (a : clash203 (B G) c y) :
    ∃ A : Set T₈, Region (B G) c A ∧ y ∈ A ∧ IsClosed A ∧ ¬ Hits G A ∧
      ∀ x ∈ A, x ∉ zone197 v w ∧ clash203 (B G) c x := by
  obtain ⟨A,k,l,m,p⟩ := clashRegion _ c y a
  have avoid (x : T₈) (hx : x ∈ A) (u : x ∈ zone197 v w ∨ x ∈ G) : False := by
    obtain ⟨i,j,s,t,_,e,f,g⟩ := p x hx
    exact (selectedV7200Vanish _ h.1 _ dense_univ (Set.subset_univ _) x).mpr
      (h.2 x u) ⟨i,j,s,t,e,f,g⟩
  refine ⟨A,k,l,m,?_,fun x hx => ⟨fun z => avoid x hx (.inl z),p x hx⟩⟩
  rintro ⟨x,hx,q⟩
  exact avoid x q (.inr hx)

def Mesh (B : Family₆) (x : T₈) (c : Pair203) : Prop :=
  ∃ U ∈ 𝓝 x, ∃ D : Finset T₈, ∃ L : Finset (Set T₈),
    ∀ G : Finset T₈, D ⊆ G → ∀ A : Set T₈, Region (B G) c A →
      ∀ y ∈ U, y ∈ A → ∃ E ∈ L, y ∈ E ∧ E ⊆ A

theorem meshTests (B : Family₆) (h : ∀ G, ready197 v w G (B G))
    (x : T₈) (c : Pair203) (a : Mesh B x c) : LocalTests B x c := by
  obtain ⟨U,o,D,L,f⟩ := a
  refine ⟨U,o,D,L,?_⟩
  intro G t y u l
  obtain ⟨A,r,z,_,n,_⟩ := missedRegion B G (h G) c y l
  obtain ⟨E,m,p,s⟩ := f G t A r y u z
  refine ⟨E,m,p,?_⟩
  rintro ⟨w',q,e⟩
  exact n ⟨w',q,s e⟩

theorem meshBudget (B : Family₆) (S : Finset Cell200)
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    (a : ∀ x, ∀ c ∈ S ×ˢ S, Mesh B x c) :
    ∃ D : Finset T₈, ∀ G : Finset T₈, ¬ good178 (B G) →
      ∃ x ∈ D, x ∉ G ∧ (D \ insert x G).card < (D \ G).card :=
  localBudget B S h (fun x c m => meshTests B (fun G => (h G).2) x c (a x c m))

theorem meshZero {γ : Γ₈} (B : Family₆) (S : Finset Cell200)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    (a : ∀ x, ∀ c ∈ S ×ˢ S, Mesh B x c) : C₉ γ = 0 :=
  (localZero γ).mp ⟨v,w,S,B,l,r,h,
    fun x c m => meshTests B (fun G => (h G).2) x c (a x c m)⟩

theorem escapeMesh (B : Family₆) (h : ∀ G, ready197 v w G (B G))
    (x : T₈) (c : Pair203) (r : recurs203 B x c)
    (U : Set T₈) (o : U ∈ 𝓝 x) (D : Finset T₈) (L : Finset (Set T₈)) :
    ∃ G : Finset T₈, D ⊆ G ∧ ∃ y ∈ U, ∃ A : Set T₈, Region (B G) c A ∧
      y ∈ A ∧ IsClosed A ∧ ¬ Hits G A ∧ ∀ E ∈ L, y ∈ E → ¬ E ⊆ A := by
  obtain ⟨_,_,G,t,y,u,l,b⟩ := blind B x c r U o D L
  obtain ⟨A,k,z,m,n,_⟩ := missedRegion B G (h G) c y l
  refine ⟨G,Finset.Subset.trans Finset.subset_union_left t,y,u,A,k,z,m,n,?_⟩
  intro E e p s
  obtain ⟨w',q,j⟩ := b E e p
  exact n ⟨w',q,s j⟩
end
#print axioms bridge
#print axioms routes
#print axioms cycleBlocked
#print axioms reserveGate
#print axioms learnedBudget
#print axioms noForecast
#print axioms closedJoint
#print axioms moveBase
#print axioms clashRegion
#print axioms missedRegion
#print axioms meshTests
#print axioms meshBudget
#print axioms meshZero
#print axioms escapeMesh
end KUOS.Architecture.KanshoGroundV6
