import KUOS.Architecture.KanshoGroundV6
import KUOS.Architecture.QiC60KanV7_204

/-! Finite physical incidence and conditional transfer to joint witnesses.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.KanshoGroundV7
open KUOS.Architecture.KanshoGroundV6
open KUOS.Architecture.KanshoGroundV5
set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 65536

-- Closed neighborhoods generated from the two K2 presentations.
def rows : List (List ℕ) := [[0,12,13,14,15,16],[1,17,18,19,20,21],[2,12,16,22,26,31],[3,12,13,22,23,27],[4,13,14,23,24,28],[5,14,15,24,25,29],[6,15,16,25,26,30],[7,17,21,22,27,31],[8,17,18,23,27,28],[9,18,19,24,28,29],[10,19,20,25,29,30],[11,20,21,26,30,31],[0,2,3,12,13,16,22],[0,3,4,12,13,14,23],[0,4,5,13,14,15,24],[0,5,6,14,15,16,25],[0,2,6,12,15,16,26],[1,7,8,17,18,21,27],[1,8,9,17,18,19,28],[1,9,10,18,19,20,29],[1,10,11,19,20,21,30],[1,7,11,17,20,21,31],[2,3,7,12,22,27,31],[3,4,8,13,23,27,28],[4,5,9,14,24,28,29],[5,6,10,15,25,29,30],[2,6,11,16,26,30,31],[3,7,8,17,22,23,27],[4,8,9,18,23,24,28],[5,9,10,19,24,25,29],[6,10,11,20,25,26,30],[2,7,11,21,22,26,31]]
def joint7 (i j : Fin 32) : List ℕ :=
  (rows.getD i.val []).filter (fun k => (rows.getD j.val []).contains k)
def pins : List (Fin 32 × Fin 32) := [(0,22),(0,23),(0,24),(0,25),(0,26),(1,27),(1,28),(1,29),(1,30),(1,31),(2,27),(3,28),(4,29),(5,30),(2,30),(3,17),(4,18),(5,19),(6,20),(2,21)]
def hex : Finset ℕ := Finset.Ico 12 32
def Covers7 (S : Finset ℕ) : Prop :=
  ∀ i j : Fin 32, i ≠ j → joint7 i j ≠ [] → ∃ z ∈ joint7 i j, z ∈ S

theorem pinsCorrect :
    ∀ k : Fin 20, let a := pins.getD k.val (0,0); a.1 ≠ a.2 ∧ joint7 a.1 a.2 = [k.val+12] := by decide +kernel

theorem sharedHex :
    ∀ i j : Fin 32, i ≠ j → joint7 i j = [] ∨
      (joint7 i j).any (fun z => decide (12 ≤ z ∧ z < 32)) = true := by decide +kernel

theorem coverage : Covers7 hex := by
  intro i j e ne
  obtain ⟨z,m,h⟩ := List.any_eq_true.mp ((sharedHex i j e).resolve_left ne)
  exact ⟨z,m,Finset.mem_Ico.mpr (of_decide_eq_true h)⟩

theorem forced (S : Finset ℕ) (h : Covers7 S) : hex ⊆ S := by
  intro z m
  obtain ⟨lo,hi⟩ := Finset.mem_Ico.mp m
  let k : Fin 20 := ⟨z-12,by omega⟩
  have eq : k.val+12 = z := Nat.sub_add_cancel lo
  let a := pins.getD k.val (0,0)
  have u : a.1 ≠ a.2 ∧ joint7 a.1 a.2 = [z] := by
    have t : a.1 ≠ a.2 ∧ joint7 a.1 a.2 = [k.val+12] := pinsCorrect k
    rw [eq] at t
    exact t
  obtain ⟨x,r,t⟩ := h a.1 a.2 u.1 (by rw [u.2]; simp)
  rw [u.2,List.mem_singleton] at r
  exact r ▸ t

theorem coverIff (S : Finset ℕ) : Covers7 S ↔ hex ⊆ S := by
  refine ⟨forced S,?_⟩
  intro sub i j e ne
  obtain ⟨z,m,t⟩ := coverage i j e ne
  exact ⟨z,m,sub t⟩

theorem hexCount : hex.card = 20 := by
  simp [hex]

theorem lower (S : Finset ℕ) (h : Covers7 S) : 20 ≤ S.card :=
  by rw [← hexCount]; exact Finset.card_le_card (forced S h)

theorem uniqueMinimum (S : Finset ℕ) :
    Covers7 S ∧ S.card ≤ 20 ↔ S = hex := by
  constructor
  · rintro ⟨h,k⟩
    exact (Finset.eq_of_subset_of_card_le (forced S h) (by rw [hexCount]; exact k)).symm
  rintro rfl
  exact ⟨coverage,hexCount.le⟩

theorem withdraw (x : ℕ) (m : x ∈ hex) : ¬ Covers7 (hex.erase x) :=
  fun h => Finset.notMem_erase x hex (forced _ h m)

section
open KUOS.Architecture.KanshoGroundV1
variable {P : Type} (r : P → Set P → Prop) (b : Set P)
theorem acyclic (rank : P → ℕ) (goals : Set P)
    (step : ∀ q ∈ goals, q ∉ b → ∃ t, r q t ∧ ∀ p ∈ t, p ∈ goals ∧ rank p < rank q) :
    goals ⊆ Ground r b := by
  have aux (n : ℕ) : ∀ q ∈ goals, rank q < n → q ∈ Ground r b := by
    induction n with
    | zero => intro q _ h; omega
    | succ n ih =>
      intro q m lt
      by_cases a : q ∈ b
      · exact KUOS.Architecture.KanshoGroundV1.seed r b a
      obtain ⟨t,e,f⟩ := step q m a
      apply closed r b q t e
      intro p hp
      obtain ⟨l,k⟩ := f p hp
      exact ih p l (by omega)
  exact fun q h => aux (rank q + 1) q h (Nat.lt_succ_self _)
end

noncomputable section
open KUOS.Architecture.QiC60KanV7204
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
local notation "Family₇" => (Finset T₈ → Plan178 (normalized173 v) (normalized173 w))

def Lift7 (B : Family₇) (c : Pair203) (f : ℕ → T₈) : Prop :=
  ∀ G : Finset T₈, ∀ A : Set T₈, Region (B G) c A → A.Nonempty →
    ∃ i j : Fin 32, i ≠ j ∧ joint7 i j ≠ [] ∧ ∀ k ∈ joint7 i j, f k ∈ A

theorem liftedHit (B : Family₇) (c : Pair203) (f : ℕ → T₈)
    (a : Lift7 B c f) (G : Finset T₈) (m : hex.image f ⊆ G)
    (A : Set T₈) (h : Region (B G) c A) (ne : A.Nonempty) : Hits G A := by
  obtain ⟨i,j,e,t,p⟩ := a G A h ne
  obtain ⟨k,z,b⟩ := coverage i j e t
  exact ⟨f k,m (Finset.mem_image.mpr ⟨k,b,rfl⟩),p k z⟩

theorem liftTests (B : Family₇) (c : Pair203) (f : ℕ → T₈)
    (a : Lift7 B c f) (h : ∀ G, ready197 v w G (B G)) (x : T₈) :
    LocalTests B x c := by
  apply (localIff B x c).mpr
  intro r
  obtain ⟨G,m,y,_,k⟩ := r (hex.image f) Set.univ (by simp)
  obtain ⟨A,p,z,_,n,_⟩ := missedRegion B G (h G) c y k
  exact n (liftedHit B c f a G m A p ⟨y,z⟩)

theorem liftZero {γ : Γ₈} (B : Family₇) (S : Finset Cell200)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    (a : ∀ c ∈ S ×ˢ S, ∃ f, Lift7 B c f) : C₉ γ = 0 := by
  apply (localZero γ).mp
  refine ⟨v,w,S,B,l,r,h,?_⟩
  intro x c m
  obtain ⟨f,k⟩ := a c m
  exact liftTests B c f k (fun G => (h G).2) x

theorem atlasTests (A : Atlas204) (γ : Γ₈) (k : SelectedV7139Closed γ) :
    Testing (sq172 γ) ∧ Testing (cube172 γ) :=
  ⟨(testClear _).mpr (selectedV7204Double A γ k),
   (testClear _).mpr (selectedV7204Triple A γ k)⟩
end
#print axioms pinsCorrect
#print axioms sharedHex
#print axioms coverage
#print axioms forced
#print axioms coverIff
#print axioms hexCount
#print axioms lower
#print axioms uniqueMinimum
#print axioms withdraw
#print axioms acyclic
#print axioms liftedHit
#print axioms liftTests
#print axioms liftZero
#print axioms atlasTests
end KUOS.Architecture.KanshoGroundV7
