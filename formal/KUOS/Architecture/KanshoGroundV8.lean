import KUOS.Architecture.KanshoGroundV7
import KUOS.Architecture.QiC60KanV7_207

/-! Changed neighborhoods and provenance-preserving reuse.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.KanshoGroundV8
open KUOS.Architecture.KanshoGroundV7
open KUOS.Architecture.KanshoGroundV5
set_option autoImplicit false
set_option maxHeartbeats 24000000
set_option maxRecDepth 65536

def around (i : Fin 32) := (rows.getD i.val []).erase i.val
def common (i j : Fin 32) := (around i).filter (fun k => (around j).contains k)
def OpenCover8 (S : Finset ℕ) : Prop :=
  ∀ i j : Fin 32, i ≠ j → common i j ≠ [] → ∃ z ∈ common i j, z ∈ S

def table : List (List (Fin 32 × Fin 32)) := [
  [(0,0),(0,0),(12,16),(12,13),(13,14),(14,15),(15,16),(0,0),(0,0),(0,0),(0,0),(0,0)],
  [(0,0),(0,0),(0,0),(0,0),(0,0),(0,0),(0,0),(17,21),(17,18),(18,19),(19,20),(20,21)],
  [(12,16),(0,0),(0,0),(12,22),(0,0),(0,0),(16,26),(22,31),(0,0),(0,0),(0,0),(26,31)],
  [(12,13),(0,0),(12,22),(0,0),(13,23),(0,0),(0,0),(22,27),(23,27),(0,0),(0,0),(0,0)],
  [(13,14),(0,0),(0,0),(13,23),(0,0),(14,24),(0,0),(0,0),(23,28),(24,28),(0,0),(0,0)],
  [(14,15),(0,0),(0,0),(0,0),(14,24),(0,0),(15,25),(0,0),(0,0),(24,29),(25,29),(0,0)],
  [(15,16),(0,0),(16,26),(0,0),(0,0),(15,25),(0,0),(0,0),(0,0),(0,0),(25,30),(26,30)],
  [(0,0),(17,21),(22,31),(22,27),(0,0),(0,0),(0,0),(0,0),(17,27),(0,0),(0,0),(21,31)],
  [(0,0),(17,18),(0,0),(23,27),(23,28),(0,0),(0,0),(17,27),(0,0),(18,28),(0,0),(0,0)],
  [(0,0),(18,19),(0,0),(0,0),(24,28),(24,29),(0,0),(0,0),(18,28),(0,0),(19,29),(0,0)],
  [(0,0),(19,20),(0,0),(0,0),(0,0),(25,29),(25,30),(0,0),(0,0),(19,29),(0,0),(20,30)],
  [(0,0),(20,21),(26,31),(0,0),(0,0),(0,0),(26,30),(21,31),(0,0),(0,0),(20,30),(0,0)]]
def pair8 (i j : ℕ) := (table.getD i []).getD j (0,0)
def free8 (i j : ℕ) : Bool := i != j && (pair8 i j).1 == (pair8 i j).2

theorem pin8 : ∀ k : Fin 20, let a := pins.getD k.val (0,0);
    a.1 ≠ a.2 ∧ common a.1 a.2 = [k.val+12] := by decide +kernel

theorem hexRequired (S : Finset ℕ) (h : OpenCover8 S) : hex ⊆ S := by
  intro z m
  obtain ⟨lo,hi⟩ := Finset.mem_Ico.mp m
  let k : Fin 20 := ⟨z-12,by omega⟩
  have eq : k.val+12 = z := Nat.sub_add_cancel lo
  let a := pins.getD k.val (0,0)
  have u : a.1 ≠ a.2 ∧ common a.1 a.2 = [z] := by
    have t : a.1 ≠ a.2 ∧ common a.1 a.2 = [k.val+12] := pin8 k
    rw [eq] at t
    exact t
  obtain ⟨x,r,t⟩ := h a.1 a.2 u.1 (by rw [u.2]; simp)
  rw [u.2,List.mem_singleton] at r
  exact r ▸ t

theorem tableSound : ∀ i j : Fin 12, let a := pair8 i.val j.val;
    a.1 ≠ a.2 → common a.1 a.2 = [min i.val j.val, max i.val j.val] := by decide +kernel

theorem noFour : ∀ a b c d : Fin 12,
    free8 a.val b.val = true → free8 a.val c.val = true → free8 a.val d.val = true →
    free8 b.val c.val = true → free8 b.val d.val = true → free8 c.val d.val = true → False := by
  decide +kernel

theorem sparse (S : Finset ℕ) (h : OpenCover8 S) (i j : ℕ)
    (a : i ∈ Finset.range 32 \ S) (b : j ∈ Finset.range 32 \ S) (d : i ≠ j) :
    free8 i j = true := by
  have bound (x : ℕ) (m : x ∈ Finset.range 32 \ S) : x < 12 := by
    obtain ⟨t,n⟩ := Finset.mem_sdiff.mp m
    exact lt_of_not_ge (fun l => n (hexRequired _ h (Finset.mem_Ico.mpr ⟨l,Finset.mem_range.mp t⟩)))
  have e : (pair8 i j).1 = (pair8 i j).2 := by
    by_contra ne
    have t : common (pair8 i j).1 (pair8 i j).2 = [min i j,max i j] :=
      tableSound ⟨i,bound i a⟩ ⟨j,bound j b⟩ ne
    obtain ⟨z,k,l⟩ := h _ _ ne (by rw [t]; simp)
    rw [t] at k
    simp only [List.mem_cons,List.not_mem_nil,or_false] at k
    have r : z = i ∨ z = j := by omega
    exact r.elim (fun m => (Finset.mem_sdiff.mp a).2 (m ▸ l))
      (fun m => (Finset.mem_sdiff.mp b).2 (m ▸ l))
  simp [free8,d,e]

theorem missingThree (S : Finset ℕ) (h : OpenCover8 S) :
    (Finset.range 32 \ S).card ≤ 3 := by
  let M := Finset.range 32 \ S
  have small {x : ℕ} (m : x ∈ M) : x < 12 := by
    obtain ⟨t,n⟩ := Finset.mem_sdiff.mp m
    exact lt_of_not_ge (fun l => n (hexRequired _ h (Finset.mem_Ico.mpr ⟨l,Finset.mem_range.mp t⟩)))
  change M.card ≤ 3
  by_contra n
  obtain ⟨a,ha⟩ := Finset.card_pos.mp (show 0 < M.card by omega)
  have e := Finset.card_erase_of_mem ha
  obtain ⟨b,hb⟩ := Finset.card_pos.mp (show 0 < (M.erase a).card by omega)
  have f := Finset.card_erase_of_mem hb
  obtain ⟨c,hc⟩ := Finset.card_pos.mp (show 0 < ((M.erase a).erase b).card by omega)
  have g := Finset.card_erase_of_mem hc
  obtain ⟨d,hd⟩ := Finset.card_pos.mp (show 0 < (((M.erase a).erase b).erase c).card by omega)
  simp only [Finset.mem_erase] at hb hc hd
  exact noFour ⟨d,small hd.2.2.2⟩ ⟨c,small hc.2.2⟩ ⟨b,small hb.2⟩ ⟨a,small ha⟩
    (sparse S h d c hd.2.2.2 hc.2.2 hd.1) (sparse S h d b hd.2.2.2 hb.2 hd.2.1)
    (sparse S h d a hd.2.2.2 ha hd.2.2.1) (sparse S h c b hc.2.2 hb.2 hc.1)
    (sparse S h c a hc.2.2 ha hc.2.1) (sparse S h b a hb.2 ha hb.1)

theorem lower29 (S : Finset ℕ) (h : OpenCover8 S) : 29 ≤ S.card := by
  have a := missingThree S h
  have b := Finset.card_le_card (show Finset.range 32 ⊆ (Finset.range 32 \ S) ∪ S from by
    intro x m
    by_cases k : x ∈ S
    · exact Finset.mem_union_right _ k
    exact Finset.mem_union_left _ (Finset.mem_sdiff.mpr ⟨m,k⟩))
  have c := Finset.card_union_le (Finset.range 32 \ S) S
  rw [Finset.card_range] at b
  omega

def chosen : Finset ℕ := (((Finset.range 32).erase 6).erase 7).erase 9
theorem attain29 : chosen.card = 29 ∧ OpenCover8 chosen := by
  have t : ∀ i j : Fin 32, i ≠ j → common i j = [] ∨
      (common i j).any (fun z => decide (z < 32 ∧ z ≠ 6 ∧ z ≠ 7 ∧ z ≠ 9)) = true := by
    decide +kernel
  refine ⟨by decide +kernel,?_⟩
  intro i j e m
  obtain ⟨z,l,b⟩ := List.any_eq_true.mp ((t i j e).resolve_left m)
  obtain ⟨u,r,s,q⟩ := of_decide_eq_true b
  exact ⟨z,l,by simp [chosen,u,r,s,q]⟩

theorem direction (S : Finset ℕ) (h : OpenCover8 S) : Covers7 S ∧ ¬ OpenCover8 hex :=
  ⟨(coverIff S).mpr (hexRequired S h),fun a => by
    have bad := lower29 hex a
    rw [hexCount] at bad
    omega⟩

section
open KUOS.Architecture.KanshoGroundV1
variable {P : Type} (r : P → Set P → Prop) (b goals : Set P)
def Feasible (n : ℕ) : Prop :=
  ∃ (s : Finset P) (rank : P → ℕ), s.card = n ∧ goals ⊆ b ∪ (↑s : Set P) ∧
    ∀ q ∈ s, ∃ t, r q t ∧ ∀ p ∈ t, p ∈ b ∨ (p ∈ s ∧ rank p < rank q)

theorem planSound (n : ℕ) (h : Feasible r b goals n) : goals ⊆ Ground r b := by
  obtain ⟨s,k,_,g,a⟩ := h
  apply Set.Subset.trans g
  classical
  apply acyclic r b (fun x => if x ∈ b then 0 else k x + 1)
  intro q m u
  obtain ⟨t,f,p⟩ := a q (Or.resolve_left m u)
  refine ⟨t,f,?_⟩
  intro x hx
  rcases p x hx with z|⟨v,l⟩
  · exact ⟨Or.inl z,by simp [z,u]⟩
  exact ⟨Or.inr v,by by_cases z : x ∈ b <;> simp [z,u,l]⟩

theorem minimumPlan (h : ∃ n, Feasible r b goals n) :
    ∃ n, Feasible r b goals n ∧ ∀ k, Feasible r b goals k → n ≤ k := by
  classical
  exact ⟨Nat.find h,Nat.find_spec h,fun _ a => Nat.find_min' h a⟩
end

noncomputable section
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7205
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





theorem discharge7 : both202 ∧ Nonempty (ℤ ≃+ Additive (HomotopyGroup.Pi 2 X₀ o₀)) := by
  obtain ⟨a⟩ := selectedV7205Atlas
  exact ⟨selectedV7203Both.mp (selectedV7204Both a), selectedV7204Integer a⟩

theorem closeTests (γ : Γ₈) (k : SelectedV7139Closed γ) :
    Testing (sq172 γ) ∧ Testing (cube172 γ) := by
  obtain ⟨a⟩ := selectedV7205Atlas
  exact atlasTests a γ k

theorem safeTransfer {y : X₀} (p q : Path o₀ y) (x : Pi207 y) :
    (windingAt207 p x = 0 ↔ windingAt207 q x = 0) := by
  constructor
  · intro h
    have e : x = 0 := (windingAt207 p).injective (h.trans (map_zero _).symm)
    rw [e,map_zero]
  intro h
  have e : x = 0 := (windingAt207 q).injective (h.trans (map_zero _).symm)
  rw [e,map_zero]
end
#print axioms pin8
#print axioms hexRequired
#print axioms tableSound
#print axioms noFour
#print axioms sparse
#print axioms missingThree
#print axioms lower29
#print axioms attain29
#print axioms direction
#print axioms planSound
#print axioms minimumPlan
#print axioms discharge7
#print axioms closeTests
#print axioms safeTransfer
end KUOS.Architecture.KanshoGroundV8
