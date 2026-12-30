import KUOS.Architecture.KanshoGroundV4
import KUOS.Architecture.QiC60KanV7_203

/-! Finite local tests and paid reuse.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.KanshoGroundV5
open KUOS.Architecture.KanshoGroundV4
set_option autoImplicit false
set_option maxHeartbeats 4000000
set_option maxRecDepth 16384
open scoped Classical
section
variable {X : Type}
def Hits (G : Finset X) (A : Set X) : Prop := ∃ x ∈ G, x ∈ A

theorem hitUp {G H : Finset X} {A : Set X} (s : G ⊆ H) (a : Hits G A) : Hits H A := by
  obtain ⟨x,h,p⟩ := a
  exact ⟨x,s h,p⟩

theorem seed (L : Finset (Set X)) :
    ∃ D : Finset X, D.card ≤ L.card ∧ ∀ A ∈ L, ∀ x ∈ A, Hits D A := by
  induction L using Finset.induction_on with
  | empty => exact ⟨∅,le_rfl,by simp⟩
  | @insert A L n ih =>
    obtain ⟨D,k,h⟩ := ih
    rw [Finset.card_insert_of_notMem n]
    by_cases q : A.Nonempty
    · obtain ⟨a,ha⟩ := q
      refine ⟨insert a D,(Finset.card_insert_le _ _).trans (Nat.succ_le_succ k),?_⟩
      intro B b x hx
      rcases Finset.mem_insert.mp b with rfl|m
      · exact ⟨a,Finset.mem_insert_self _ _,ha⟩
      exact hitUp (fun _ e => Finset.mem_insert_of_mem e) (h B m x hx)
    refine ⟨D,k.trans (Nat.le_succ _),?_⟩
    intro B b x hx
    rcases Finset.mem_insert.mp b with rfl|m
    · exact (q ⟨x,hx⟩).elim
    exact h B m x hx

theorem seedTransfer (L : Finset (Set X)) (G : Finset X)
    (h : ∀ A ∈ L, ∀ x ∈ A, Hits G A)
    (B : Set X) (a : ∀ x ∈ B, ∃ A ∈ L, x ∈ A ∧ A ⊆ B) :
    ∀ x ∈ B, Hits G B := by
  intro x hx
  obtain ⟨A,m,l,s⟩ := a x hx
  obtain ⟨y,e,k⟩ := h A m x l
  exact ⟨y,e,s k⟩

theorem singletonCost (G : Finset X) (x : X) :
    Hits G ({x} : Set X) ↔ x ∈ G := by simp [Hits]

theorem preserveRule {Y : Type} (r : X → X → Prop) (ops : Y → X → X)
    (a : ∀ i x y, r x y → r (ops i x) (ops i y)) (p : List Y) :
    ∀ x y, r x y → r (p.foldl (fun z i => ops i z) x) (p.foldl (fun z i => ops i z) y) := by
  induction p with
  | nil => exact fun _ _ e => e
  | cons i p ih => exact fun x y e => ih _ _ (a i x y e)

theorem reuseBound (fit check run old n : ℕ) (ok : fit ≤ n * (old - (check+run)))
    (safe : check+run ≤ old) : fit + n * (check+run) ≤ n * old := by
  rw [Nat.mul_sub] at ok
  have h := Nat.mul_le_mul_left n safe
  omega

theorem firstNoGo (fit check run old : ℕ) (h : old < fit + check + run) :
    ¬ ∀ n : ℕ, 0 < n → fit + n * (check + run) ≤ n * old := by
  intro a
  have b := a 1 (by decide)
  simp only [one_mul] at b
  omega

theorem totalPaid (old new validate train : ℕ → ℕ) (credit : ℕ → ℕ)
    (h : ∀ n, credit (n+1) + new n + (validate n + train n) ≤ credit n + old n)
    (n : ℕ) :
    credit n + (∑ i ∈ Finset.range n, (new i + (validate i + train i))) ≤
      credit 0 + ∑ i ∈ Finset.range n, old i :=
  ledger old new (fun i => validate i + train i) credit h n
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



variable {v w : Γ₈}
local notation "Family₅" => (Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
def LocalTests (B : Family₅) (x : T₈) (c : Pair203) : Prop :=
  ∃ U ∈ 𝓝 x, ∃ D : Finset T₈, ∃ L : Finset (Set T₈),
    ∀ G : Finset T₈, D ⊆ G → ∀ y ∈ U, clash203 (B G) c y →
      ∃ A ∈ L, y ∈ A ∧ ¬ Hits G A

theorem blind (B : Family₅) (x : T₈) (c : Pair203) (r : recurs203 B x c)
    (U : Set T₈) (o : U ∈ 𝓝 x) (D : Finset T₈) (L : Finset (Set T₈)) :
    ∃ E : Finset T₈, E.card ≤ L.card ∧ ∃ G : Finset T₈, D ∪ E ⊆ G ∧
      ∃ y ∈ U, clash203 (B G) c y ∧ ∀ A ∈ L, y ∈ A → Hits G A := by
  obtain ⟨E,k,a⟩ := seed L
  obtain ⟨G,t,y,u,l⟩ := r (D ∪ E) U o
  exact ⟨E,k,G,t,y,u,l,fun A m z => hitUp
    (Finset.Subset.trans Finset.subset_union_right t) (a A m y z)⟩

theorem localIff (B : Family₅) (x : T₈) (c : Pair203) :
    LocalTests B x c ↔ ¬ recurs203 B x c := by
  constructor
  · rintro ⟨U,o,D,L,p⟩ r
    obtain ⟨E,_,G,t,y,u,l,b⟩ := blind B x c r U o D L
    obtain ⟨A,m,z,f⟩ := p G (Finset.Subset.trans Finset.subset_union_left t) y u l
    exact f (b A m z)
  intro r
  unfold recurs203 at r
  push Not at r
  obtain ⟨D,U,o,n⟩ := r
  exact ⟨U,o,D,∅,fun G t y u l => (n G t y u l).elim⟩

theorem localBudget (B : Family₅) (S : Finset Cell200)
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    (a : ∀ x, ∀ c ∈ S ×ˢ S, LocalTests B x c) :
    ∃ D : Finset T₈, ∀ G : Finset T₈, ¬ good178 (B G) →
      ∃ x ∈ D, x ∉ G ∧ (D \ insert x G).card < (D \ G).card :=
  selectedV7203Budget B S h (fun x c m => (localIff B x c).mp (a x c m))

def Testing (γ : Γ₈) : Prop :=
  ∃ (v w : Γ₈) (S : Finset Cell200)
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w)),
    track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧
    (∀ G, uses201 (B G) S ∧ ready197 v w G (B G)) ∧
    ∀ x, ∀ c ∈ S ×ˢ S, LocalTests B x c

theorem testClear (γ : Γ₈) : Testing γ ↔ clear203 γ := by
  simp only [Testing,clear203,localIff]

theorem testBoth :
    (∀ γ : Γ₈, SelectedV7139Closed γ → Testing (sq172 γ) ∧ Testing (cube172 γ)) ↔
      both202 := by
  rw [← selectedV7203Both]
  simp only [both203,testClear]

theorem localZero (γ : Γ₈) : Testing γ ↔ C₉ γ = 0 :=
  (testClear γ).trans (selectedV7203Clear γ)
end
#print axioms hitUp
#print axioms seed
#print axioms seedTransfer
#print axioms singletonCost
#print axioms preserveRule
#print axioms reuseBound
#print axioms firstNoGo
#print axioms totalPaid
#print axioms blind
#print axioms localIff
#print axioms localBudget
#print axioms testClear
#print axioms testBoth
#print axioms localZero
end KUOS.Architecture.KanshoGroundV5
