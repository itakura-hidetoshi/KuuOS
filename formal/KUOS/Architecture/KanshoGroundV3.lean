import KUOS.Architecture.KanshoGroundV2
import KUOS.Architecture.QiC60KanV7_202

/-! Deadlines, intrinsic protection and a sampled Kan obstruction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.KanshoGroundV3
open KUOS.Architecture.KanshoGroundV1
open KUOS.Architecture.KanshoGroundV2
open KUOS.Architecture.TwoTruthsReobservationV12
open KUOS.Architecture.KanshoLanguageV2
set_option autoImplicit false
set_option maxHeartbeats 4000000
set_option maxRecDepth 16384

section
variable {P : Type} (a b : ℕ → Set P)

-- At slot n either the original made no progress, or all original gains
-- are retained. This permits an arbitrary productive replacement of a stall.
theorem deadlines (start : a 0 ⊆ b 0)
    (keep : ∀ n, b n ⊆ b (n+1))
    (slot : ∀ n, a n ⊆ b n → a (n+1) ⊆ a n ∨ a (n+1) ⊆ b (n+1))
    (n : ℕ) : a n ⊆ b n := by
  induction n with
  | zero => exact start
  | succ n ih =>
    rcases slot n ih with h | h
    · exact Set.Subset.trans h (Set.Subset.trans ih (keep n))
    · exact h

theorem fillSlot (start : a 0 ⊆ b 0) (keep : ∀ n, b n ⊆ b (n+1))
    (step : ℕ → Set P → Set P) (mono : ∀ n, Monotone (step n))
    (old : ∀ n, a (n+1) = step n (a n))
    (dispatch : ∀ n, step n (b n) ⊆ b n ∨ step n (b n) ⊆ b (n+1))
    (n : ℕ) : a n ⊆ b n := by
  apply deadlines a b start keep _ n
  intro i ih
  right
  rw [old]
  apply Set.Subset.trans (mono i ih)
  exact (dispatch i).elim (fun h => Set.Subset.trans h (keep i)) id

-- With nonmonotone observations only slots revalidated in context survive.
theorem replaceContext (initial : a 0 ⊆ b 0)
    (survive : ∀ n, a n ⊆ b n → a (n+1) ∩ a n ⊆ b (n+1))
    (born : ∀ n, a (n+1) \ a n ⊆ b (n+1)) (n : ℕ) : a n ⊆ b n := by
  classical
  induction n with
  | zero => exact initial
  | succ n ih =>
    intro p hp
    by_cases prev : p ∈ a n
    · exact survive n ih ⟨hp,prev⟩
    · exact born n ⟨hp,prev⟩

theorem eraseNoGo (p : P) :
    ¬ Monotone (fun s : Set P => sᶜ) := by
  intro h
  have m : (∅ : Set P)ᶜ ⊆ (Set.univ : Set P)ᶜ := h (Set.empty_subset _)
  exact m (show p ∈ (∅ : Set P)ᶜ from fun e => e) (Set.mem_univ p)

theorem replayLearned (r : P → Set P → Prop) (q : P) (t u : Set P)
    (w : q ∈ Ground r t) (ok : t ⊆ Ground r u) (base : Set P) :
    Ground (KUOS.Architecture.KanshoGroundV1.Add r q u) base = Ground r base := by
  apply conservative
  solve_by_elim only [splice r u t q, w, ok]
end

section
variable {k : Nat} (F G : (Fin k → Bool) → List Bool)
theorem protectBoth (D : Finset (Fin k)) :
    Determines F D ∧ Determines G D ↔ required F ∪ required G ⊆ D := by
  rw [determinesIff, determinesIff, Finset.union_subset_iff]

theorem irreducible (i : Fin k) (h : i ∈ required F ∪ required G) :
    ∃ x : Fin k → Bool, ∃ b : Bool,
      F x ≠ F (Function.update x i b) ∨ G x ≠ G (Function.update x i b) := by
  rcases Finset.mem_union.mp h with a | a
  · obtain ⟨x,b,d⟩ := (memRequired F i).mp a
    exact ⟨x,b,Or.inl d⟩
  · obtain ⟨x,b,d⟩ := (memRequired G i).mp a
    exact ⟨x,b,Or.inr d⟩

theorem faithful (h : ∀ x, F x = G x) : required F = required G :=
  congrArg required (funext h)

theorem synthesis {O : Type} (old : Set O) (fresh : O) (h : fresh ∉ old)
    (p : List O) (ok : ∀ a ∈ p, a ∈ old) :
    (∀ a ∈ fresh :: p, a ∈ insert fresh old) ∧ ¬ (∀ a ∈ fresh :: p, a ∈ old) :=
  langBirth old fresh h p ok

theorem preserveProgram {O X : Type} (old new : O → (X → Bool) → X → Bool)
    (p : List O) (base : X → Bool) (agree : ∀ i ∈ p, old i = new i) :
    p.foldr old base = p.foldr new base :=
  langConservative old new p base agree
end

noncomputable section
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

-- Only require that samples already in G protect their own label fibers.
-- No constancy is required between two unseen points.
def protects {v w : Γ₈}
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    {J : Type} (c : T₈ → J) : Prop :=
  ∀ G : Finset T₈, ∀ y ∈ G, ∀ x, c y = c x → x ∈ pattern201 (B G)

theorem sampledRank {v w : Γ₈}
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    {J : Type} [Fintype J] (c : T₈ → J) (a : protects B c)
    (G : Finset T₈) (x : T₈) (k : x ∉ pattern201 (B G)) :
    Fintype.card J - ((insert x G : Finset T₈).image c).card <
      Fintype.card J - (G.image c).card := by
  have n : c x ∉ G.image c := by
    intro m
    obtain ⟨y,l,e⟩ := Finset.mem_image.mp m
    exact k (a G y l x e)
  have b := Finset.card_le_univ ((insert x G : Finset T₈).image c)
  rw [Finset.image_insert,Finset.card_insert_of_notMem n] at b ⊢
  omega

theorem sampledStop {v w : Γ₈}
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    {J : Type} [Fintype J] (c : T₈ → J) (a : protects B c) :
    ¬ ∃ F p, run202 B F p := by
  apply selectedV7202Rank B (fun G => Fintype.card J - (G.image c).card)
  exact sampledRank B c a

theorem sampledFinite {γ v w : Γ₈}
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (S : Finset Cell200) (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    {J : Type} [Fintype J] (c : T₈ → J) (a : protects B c) : finite201 γ := by
  apply (selectedV7202Stop γ).mp
  exact ⟨v,w,S,B,l,r,h,sampledStop B c a⟩

theorem sampledCollision {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (S : Finset Cell200) (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (h : ∀ G, uses201 (B G) S ∧ ready197 v w G (B G))
    {J : Type} [Fintype J] (c : T₈ → J) :
    ∃ G : Finset T₈, ∃ y ∈ G, ∃ x, c y = c x ∧ x ∉ pattern201 (B G) := by
  by_contra bad
  have a : protects B c := by
    intro G y hy x eq
    exact Classical.byContradiction (fun k => bad ⟨G,y,hy,x,eq,k⟩)
  exact e ((selectedV7200Menu γ).mp ((selectedV7201Menu γ).mp
    (sampledFinite l r S B h c a)))
end

#print axioms deadlines
#print axioms fillSlot
#print axioms replaceContext
#print axioms eraseNoGo
#print axioms replayLearned
#print axioms protectBoth
#print axioms irreducible
#print axioms faithful
#print axioms synthesis
#print axioms preserveProgram
#print axioms sampledRank
#print axioms sampledStop
#print axioms sampledFinite
#print axioms sampledCollision
end KUOS.Architecture.KanshoGroundV3
