import KUOS.Architecture.KanshoGroundV3

/-! Paid observation, contextual switching and cofinal local defects.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.KanshoGroundV4
open KUOS.Architecture.KanshoGroundV1
open KUOS.Architecture.KanshoGroundV2
open KUOS.Architecture.KanshoGroundV3
open KUOS.Architecture.TwoTruthsReobservationV12
set_option autoImplicit false
set_option maxHeartbeats 4000000
set_option maxRecDepth 16384
section
variable {P : Type} (u v : P → ℕ → Prop) (fee : P → ℕ)
def Charged (p : P) (k : ℕ) : Prop :=
  ∃ j, v p j ∧ fee p + j = k

theorem paidIff :
    (∀ p b, Wins u p b → Wins (Charged v fee) p b) ↔
    ∀ p k, u p k → ∃ j, v p j ∧ fee p + j ≤ k := by
  rw [allBudgets]
  constructor
  · intro h p k hk
    obtain ⟨m,le,j,e,rfl⟩ := h p k hk
    exact ⟨j,e,le⟩
  · intro h p k hk
    obtain ⟨j,e,le⟩ := h p k hk
    exact ⟨_,le,j,e,rfl⟩

theorem observeNoGo (p : P) (k : ℕ) (old : u p k)
    (tight : ∀ j, v p j → k ≤ j) (cost : 0 < fee p) :
    ¬ (∀ x b, Wins u x b → Wins (Charged v fee) x b) := by
  intro safe
  obtain ⟨j,e,le⟩ := (paidIff u v fee).mp safe p k old
  exact noSlack (fee p) j cost (le.trans (tight j e))

theorem ledger (old new overhead : ℕ → ℕ) (credit : ℕ → ℕ)
    (balance : ∀ n, credit (n+1) + new n + overhead n ≤ credit n + old n)
    (n : ℕ) :
    credit n + (∑ i ∈ Finset.range n, (new i + overhead i)) ≤
      credit 0 + ∑ i ∈ Finset.range n, old i := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ,Finset.sum_range_succ]
    have h := balance n
    omega

theorem restart (s cold warm saved : ℕ) (ok : cold + warm ≤ saved)
    (cap : saved ≤ s) (next : ℕ) (delay : next ≤ s - saved) :
    cold + warm + next ≤ s ∧ s - saved ≤ s - (cold + warm) := by omega

variable {X Y : Type} (f : X → Y)
def Sufficient (r : X → X → Prop) : Prop := ∀ x y, r x y → f x = f y

theorem handoff (r t : X → X → Prop) (hr : Sufficient f r) (ht : Sufficient f t)
    (x z : X) (bridge : ∃ y, r x y ∧ t y z) : f x = f z := by
  obtain ⟨y,a,b⟩ := bridge
  exact (hr _ _ a).trans (ht _ _ b)

theorem mixedNoGo :
    ¬ (∀ x y : Bool × Bool, x.1 = x.2 → y.1 = y.2 → x.1 = y.1) := by
  intro h
  exact Bool.noConfusion (h (false,false) (true,true) rfl rfl)

theorem composeProgram (f g : X → X) (r : X → X → Prop)
    (a : ∀ x y, r x y → r (f x) (f y))
    (b : ∀ x y, r x y → r (g x) (g y)) :
    ∀ x y, r x y → r ((g ∘ f) x) ((g ∘ f) y) :=
  fun x y e => b _ _ (a x y e)

theorem subproof (r : P → Set P → Prop) (b t c : Set P)
    (goal : P) (a : goal ∈ Ground r t) (d : t ⊆ Ground r c)
    (e : c ⊆ Ground r b) : goal ∈ Ground r b := by
  apply splice r b c goal
  · solve_by_elim only [splice r c t goal, a, d]
  · exact e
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


-- Neighborhoods need only stabilize on a tail of finite tests.
def Tail (D : Finset T₈ → Set T₈) : Prop :=
  ∀ z : T₈, ∃ U : Set T₈, IsOpen U ∧ z ∈ U ∧
    ∃ F : Finset T₈, ∀ G : Finset T₈, F ⊆ G → z ∈ G → U ⊆ D G

theorem compactTail (D : Finset T₈ → Set T₈) (a : Tail D) :
    ∃ H : Finset T₈, ∀ G : Finset T₈, H ⊆ G → ∀ x, x ∈ D G := by
  unfold Tail at a
  choose U op atZ tailW using a
  choose F lock using tailW
  obtain ⟨s,hs⟩ := isCompact_univ.elim_finite_subcover U op
    (fun x _ => Set.mem_iUnion.mpr ⟨x,atZ x⟩)
  refine ⟨s ∪ s.biUnion F, ?_⟩
  intro G hG x
  obtain ⟨z,k⟩ := Set.mem_iUnion.mp (hs (Set.mem_univ x))
  obtain ⟨hz,hx⟩ := Set.mem_iUnion.mp k
  exact lock z G (fun y hy => hG (Finset.mem_union_right _
    (Finset.mem_biUnion.mpr ⟨z,hz,hy⟩))) (hG (Finset.mem_union_left _ hz)) hx

theorem tailIff (D : Finset T₈ → Set T₈) :
    Tail D ↔ ∃ H : Finset T₈, ∀ G : Finset T₈, H ⊆ G → ∀ x, x ∈ D G := by
  refine ⟨compactTail D, ?_⟩
  rintro ⟨H,h⟩ z
  exact ⟨Set.univ,isOpen_univ,Set.mem_univ _,H,fun G a _ x _ => h G a x⟩

theorem tailLabels {v w : Γ₈}
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (a : Tail (fun G => pattern201 (B G))) :
    ∃ H : Finset T₈, protects (fun G => B (H ∪ G)) (fun _ => (0 : Fin 1)) := by
  obtain ⟨H,h⟩ := compactTail _ a
  exact ⟨H,fun G _ _ x _ => h _ Finset.subset_union_left x⟩

theorem tailStop {v w : Γ₈}
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (a : Tail (fun G => pattern201 (B G))) :
    ∃ H : Finset T₈, ¬ ∃ F p, run202 (fun G => B (H ∪ G)) F p := by
  obtain ⟨H,ok⟩ := tailLabels B a
  exact ⟨H,sampledStop _ _ ok⟩

theorem tailMenu {γ v w : Γ₈}
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (h : ∀ G, ready197 v w G (B G))
    (a : Tail (fun G => pattern201 (B G))) : menu200 γ := by
  obtain ⟨H,ok⟩ := compactTail _ a
  exact ⟨v,w,1,fun _ => B H,l,r,fun _ => ⟨0,(h H).1,fun x _ => ok H (fun _ e => e) x⟩⟩

theorem recurrentGap {γ v w : Γ₈} (e : C₉ γ ≠ 0)
    (l : track172 γ.symm v) (r : track172 (sq172 γ).symm w)
    (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w))
    (h : ∀ G, ready197 v w G (B G)) :
    ∃ z : T₈, ∀ U : Set T₈, IsOpen U → z ∈ U → ∀ F : Finset T₈,
      ∃ G : Finset T₈, F ⊆ G ∧ z ∈ G ∧ ∃ x ∈ U, x ∉ G ∧ x ∉ pattern201 (B G) := by
  by_contra bad
  apply e
  apply (selectedV7200Menu γ).mp
  apply tailMenu l r B h
  intro z
  by_contra missing
  apply bad
  refine ⟨z,?_⟩
  intro U op hz F
  by_contra no
  apply missing
  refine ⟨U,op,hz,F,?_⟩
  intro G sub mem x hx
  by_contra out
  have nex : x ∉ G := fun m => out ((h G).2 x (Or.inr m))
  exact no ⟨G,sub,mem,x,hx,nex,out⟩
end

#print axioms paidIff
#print axioms observeNoGo
#print axioms ledger
#print axioms restart
#print axioms handoff
#print axioms mixedNoGo
#print axioms composeProgram
#print axioms subproof
#print axioms compactTail
#print axioms tailIff
#print axioms tailLabels
#print axioms tailStop
#print axioms tailMenu
#print axioms recurrentGap
end KUOS.Architecture.KanshoGroundV4
