import KUOS.Architecture.KanshoGroundV8

/-! Complete finite classification, reuse under growth and path-safe judgments.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.KanshoGroundV9
open KUOS.Architecture.KanshoGroundV8
open KUOS.Architecture.KanshoGroundV7
set_option autoImplicit false
set_option maxHeartbeats 40000000
set_option maxRecDepth 65536

def triples : List (List ℕ) := [[0,7,9],[0,7,10],[0,8,10],[0,8,11],[0,9,11],[1,2,4],[1,2,5],[1,3,5],[1,3,6],[1,4,6],[2,4,10],[2,5,8],[2,8,10],[3,5,11],[3,6,9],[3,9,11],[4,6,7],[4,7,10],[5,8,11],[6,7,9]]
def omit9 (t : Fin 20) := (triples.getD t.val []).toFinset
def basis9 (t : Fin 20) := Finset.range 32 \ omit9 t

theorem sizes : ∀ t : Fin 20, (omit9 t).card = 3 ∧ (basis9 t).card = 29 := by
  decide +kernel

theorem separated : ∀ t u : Fin 20, t ≠ u →
    ∃ z : Fin 12, z.val ∈ basis9 t ∧ z.val ∉ basis9 u := by decide +kernel

theorem distinct9 : Function.Injective basis9 := by
  intro t u h
  by_contra n
  obtain ⟨z,k,l⟩ := separated t u n
  exact l (h ▸ k)

theorem feasible9 (t : Fin 20) : OpenCover8 (basis9 t) := by
  have a : ∀ i j : Fin 32, i ≠ j → common i j = [] ∨
      ∀ u : Fin 20, (common i j).any
        (fun z => decide (z < 32 ∧ z ∉ triples.getD u.val [])) = true := by
    decide +kernel
  intro i j n m
  obtain ⟨z,l,e⟩ := List.any_eq_true.mp (((a i j n).resolve_left m) t)
  obtain ⟨b,c⟩ := of_decide_eq_true e
  exact ⟨z,l,Finset.mem_sdiff.mpr ⟨Finset.mem_range.mpr b,by simp only [omit9,List.mem_toFinset]; exact c⟩⟩

theorem index9 : ∀ a b c : Fin 12, free8 c.val b.val = true →
    free8 c.val a.val = true → free8 b.val a.val = true →
    ∃ t : Fin 20, a.val ∈ omit9 t ∧ b.val ∈ omit9 t ∧ c.val ∈ omit9 t := by
  decide +kernel

theorem classify9 (S : Finset ℕ) (h : OpenCover8 S) (k : S.card = 29) :
    ∃! t : Fin 20, basis9 t = S := by
  let M := Finset.range 32 \ S
  have lowerM : 3 ≤ M.card := by
    have d := Finset.card_le_card (show Finset.range 32 ⊆ M ∪ S from by
      intro x m
      by_cases a : x ∈ S
      · exact Finset.mem_union_right _ a
      exact Finset.mem_union_left _ (Finset.mem_sdiff.mpr ⟨m,a⟩))
    have l := Finset.card_union_le M S
    rw [Finset.card_range] at d
    omega
  have small {x : ℕ} (m : x ∈ M) : x < 12 := by
    obtain ⟨t,n⟩ := Finset.mem_sdiff.mp m
    exact lt_of_not_ge (fun l => n (hexRequired _ h (Finset.mem_Ico.mpr ⟨l,Finset.mem_range.mp t⟩)))
  obtain ⟨a,ha⟩ := Finset.card_pos.mp (show 0 < M.card by omega)
  have e := Finset.card_erase_of_mem ha
  obtain ⟨b,hb⟩ := Finset.card_pos.mp (show 0 < (M.erase a).card by omega)
  have f := Finset.card_erase_of_mem hb
  obtain ⟨c,hc⟩ := Finset.card_pos.mp (show 0 < ((M.erase a).erase b).card by omega)
  simp only [Finset.mem_erase] at hb hc
  obtain ⟨t,i,j,l⟩ := index9 ⟨a,small ha⟩ ⟨b,small hb.2⟩ ⟨c,small hc.2.2⟩
    (sparse S h c b hc.2.2 hb.2 hc.1) (sparse S h c a hc.2.2 ha hc.2.1)
    (sparse S h b a hb.2 ha hb.1)
  let D : Finset ℕ := {c,b,a}
  have size : D.card = 3 := by simp [D,hc.1,hc.2.1,hb.1]
  have eq : D = M := Finset.eq_of_subset_of_card_le
    (by simpa only [D,Finset.insert_subset_iff,Finset.singleton_subset_iff] using
      (show c ∈ M ∧ b ∈ M ∧ a ∈ M from ⟨hc.2.2,hb.2,ha⟩))
    (by rw [size]; exact missingThree S h)
  have cover : M ⊆ omit9 t := by
    rw [← eq]
    simp only [D,Finset.insert_subset_iff,Finset.singleton_subset_iff]
    exact ⟨l,j,i⟩
  have sub : basis9 t ⊆ S := by
    intro x hx
    obtain ⟨r,n⟩ := Finset.mem_sdiff.mp hx
    by_contra out
    exact n (cover (Finset.mem_sdiff.mpr ⟨r,out⟩))
  have done := Finset.eq_of_subset_of_card_le sub (by rw [k,(sizes t).2])
  exact ⟨t,done,fun _ d => distinct9 (d.trans done.symm)⟩

def catalog9 := Finset.univ.image basis9
theorem count9 : catalog9.card = 20 := by
  rw [catalog9,Finset.card_image_of_injective _ distinct9]
  simp

theorem catalogIff (S : Finset ℕ) : S ∈ catalog9 ↔ OpenCover8 S ∧ S.card = 29 := by
  constructor
  · intro m
    obtain ⟨t,_,rfl⟩ := Finset.mem_image.mp m
    exact ⟨feasible9 t,(sizes t).2⟩
  rintro ⟨h,k⟩
  obtain ⟨t,a,_⟩ := classify9 S h k
  exact Finset.mem_image.mpr ⟨t,Finset.mem_univ _,a⟩

theorem reindex9 (p : Fin 32 ≃ Fin 32) (e : ℕ ≃ ℕ)
    (law : ∀ i j z, z ∈ common i j ↔ e z ∈ common (p i) (p j))
    (back : ∀ i j, common (p i) (p j) ≠ [] → common i j ≠ [])
    (S : Finset ℕ) (h : S ∈ catalog9) : S.image e ∈ catalog9 := by
  obtain ⟨a,b⟩ := (catalogIff S).mp h
  apply (catalogIff _).mpr
  refine ⟨?_,by rw [Finset.card_image_of_injective _ e.injective,b]⟩
  intro i j d k
  obtain ⟨x,rfl⟩ := p.surjective i
  obtain ⟨y,rfl⟩ := p.surjective j
  obtain ⟨z,l,m⟩ := a x y (fun u => d (congrArg p u)) (back x y k)
  exact ⟨e z,(law x y z).mp l,Finset.mem_image.mpr ⟨z,m,rfl⟩⟩

section
open KUOS.Architecture.KanshoGroundV1
variable {P : Type} (r : P → Set P → Prop) (b c : Set P)
theorem refresh (q : P) (t : Set P) (edge : r q t)
    (ready : t ⊆ Ground r c) (old : q ∉ Ground r b) :
    q ∈ Ground r c ∧ ∃ x ∈ t, x ∈ Ground r c ∧ x ∉ Ground r b := by
  refine ⟨closed r c q t edge ready,?_⟩
  by_contra n
  apply old
  apply closed r b q t edge
  intro x m
  by_contra k
  exact n ⟨x,m,ready m,k⟩

theorem retained (inc : b ⊆ c) (q : P) (old : q ∈ Ground r b) : q ∈ Ground r c :=
  grow r b inc old

theorem noSelf (u : Set P) (a : Block r b u) (q : P) (h : q ∈ u) :
    q ∉ Ground r b := blockExcludes r b a h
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






theorem signNecessary {y : X₀} (J : ℤ → Prop)
    (h : ∀ p q : Path o₀ y, ∀ x : Pi207 y, J (windingAt207 p x) ↔ J (windingAt207 q x)) :
    ∀ n : ℤ, J n ↔ J (-n) := by
  obtain ⟨p⟩ := selectedV7207Reach y
  obtain ⟨q,e⟩ := selectedV7207Both p
  intro n
  obtain ⟨x,rfl⟩ := (windingAt207 p).surjective n
  have r := h p q x
  rw [e x] at r
  exact r

theorem signIff {y : X₀} (J : ℤ → Prop) :
    (∀ p q : Path o₀ y, ∀ x : Pi207 y, J (windingAt207 p x) ↔ J (windingAt207 q x)) ↔
      ∀ n : ℤ, J n ↔ J (-n) := by
  refine ⟨signNecessary J,?_⟩
  intro h p q x
  rw [selectedV7207Transition p q x]
  cases bit207 (lineClass207 (p.trans q.symm))
  · exact Iff.rfl
  · exact h _
end
#print axioms sizes
#print axioms separated
#print axioms distinct9
#print axioms feasible9
#print axioms index9
#print axioms classify9
#print axioms count9
#print axioms catalogIff
#print axioms reindex9
#print axioms refresh
#print axioms retained
#print axioms noSelf
#print axioms signNecessary
#print axioms signIff
end KUOS.Architecture.KanshoGroundV9
