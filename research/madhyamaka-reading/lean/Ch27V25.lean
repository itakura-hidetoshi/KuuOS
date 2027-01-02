import Lean
namespace Madhyamaka.Ch27V25
#eval Lean.versionString

def Bounded (P : Nat → Prop) : Prop := ∃ b, ∀ n, P n → n ≤ b
def Unbounded (P : Nat → Prop) : Prop := ∀ b, ∃ n, P n ∧ b < n
def Sub (P Q : Nat → Prop) : Prop := ∀ n, P n → Q n
def Union (P Q : Nat → Prop) : Nat → Prop := fun n => P n ∨ Q n
def Inter (P Q : Nat → Prop) : Nat → Prop := fun n => P n ∧ Q n
def Prefix (b : Nat) : Nat → Prop := fun n => n ≤ b
def Tail (b : Nat) : Nat → Prop := fun n => b < n
def Whole : Nat → Prop := fun _ => True

theorem bounded_not_unbounded {P : Nat → Prop} (h : Bounded P) : ¬ Unbounded P := by
  rintro k
  obtain ⟨b,hb⟩ := h
  obtain ⟨n,hn,lt⟩ := k b
  have le := hb n hn
  exact Nat.not_lt_of_ge le lt
theorem unbounded_not_bounded {P : Nat → Prop} (h : Unbounded P) : ¬ Bounded P :=
  fun k => bounded_not_unbounded k h
theorem not_bounded_unbounded {P : Nat → Prop} : ¬ Bounded P → Unbounded P := by
  intro h b
  apply Classical.byContradiction
  intro no
  apply h
  refine ⟨b,?_⟩
  intro n p
  apply Classical.byContradiction
  intro notle
  exact no ⟨n,p,by omega⟩
theorem unbounded_iff_not_bounded (P : Nat → Prop) : Unbounded P ↔ ¬ Bounded P :=
  ⟨unbounded_not_bounded,not_bounded_unbounded⟩
theorem bounded_or_unbounded (P : Nat → Prop) : Bounded P ∨ Unbounded P := by
  classical
  by_cases h : Bounded P
  · exact Or.inl h
  · exact Or.inr (not_bounded_unbounded h)
theorem bounded_downward {P Q : Nat → Prop} (sub : Sub P Q) (h : Bounded Q) : Bounded P := by
  obtain ⟨b,hb⟩ := h
  exact ⟨b,fun n p => hb n (sub n p)⟩
theorem unbounded_upward {P Q : Nat → Prop} (sub : Sub P Q) (h : Unbounded P) : Unbounded Q := by
  intro b
  obtain ⟨n,p,lt⟩ := h b
  exact ⟨n,sub n p,lt⟩
theorem bounded_union {P Q : Nat → Prop} (h : Bounded P) (k : Bounded Q) : Bounded (Union P Q) := by
  obtain ⟨b,hb⟩ := h
  obtain ⟨c,hc⟩ := k
  refine ⟨max b c,?_⟩
  intro n e
  rcases e with p | q
  · exact Nat.le_trans (hb n p) (Nat.le_max_left b c)
  · exact Nat.le_trans (hc n q) (Nat.le_max_right b c)
theorem bounded_union_iff (P Q : Nat → Prop) :
    Bounded (Union P Q) ↔ Bounded P ∧ Bounded Q := by
  constructor
  · intro h
    exact ⟨bounded_downward (fun _ p => Or.inl p) h,
      bounded_downward (fun _ q => Or.inr q) h⟩
  · rintro ⟨h,k⟩
    exact bounded_union h k
theorem unbounded_union_iff (P Q : Nat → Prop) :
    Unbounded (Union P Q) ↔ Unbounded P ∨ Unbounded Q := by
  constructor
  · intro h
    rcases bounded_or_unbounded P with p | p
    · rcases bounded_or_unbounded Q with q | q
      · exact False.elim (unbounded_not_bounded h (bounded_union p q))
      · exact Or.inr q
    · exact Or.inl p
  · rintro (p | q)
    · exact unbounded_upward (fun _ h => Or.inl h) p
    · exact unbounded_upward (fun _ h => Or.inr h) q
theorem bounded_inter_left {P Q : Nat → Prop} (h : Bounded P) : Bounded (Inter P Q) :=
  bounded_downward (fun _ h => h.1) h
theorem bounded_inter_right {P Q : Nat → Prop} (h : Bounded Q) : Bounded (Inter P Q) :=
  bounded_downward (fun _ h => h.2) h
theorem unbounded_inter_implies_both {P Q : Nat → Prop} (h : Unbounded (Inter P Q)) :
    Unbounded P ∧ Unbounded Q :=
  ⟨unbounded_upward (fun _ h => h.1) h,unbounded_upward (fun _ h => h.2) h⟩
theorem prefix_bounded (b : Nat) : Bounded (Prefix b) := ⟨b,fun _ h => h⟩
theorem tail_unbounded (b : Nat) : Unbounded (Tail b) := by
  intro c
  exact ⟨max b c + 1,by unfold Tail; omega,by omega⟩
theorem whole_unbounded : Unbounded Whole := by
  intro b; exact ⟨b+1,True.intro,by omega⟩
theorem prefix_tail_partition (b n : Nat) : Union (Prefix b) (Tail b) n := by
  unfold Union Prefix Tail
  omega
theorem prefix_tail_disjoint (b n : Nat) : ¬ Inter (Prefix b) (Tail b) n := by
  intro h
  have a := h.1
  have c := h.2
  unfold Prefix at a
  unfold Tail at c
  omega
theorem prefix_tail_both_inhabited (b : Nat) :
    (∃ n, Prefix b n) ∧ (∃ n, Tail b n) := by
  exact ⟨⟨0,Nat.zero_le _⟩,⟨b+1,by unfold Tail; omega⟩⟩
theorem mixed_parts_whole_unbounded (b : Nat) :
    Bounded (Prefix b) ∧ Unbounded (Tail b) ∧ Unbounded (Union (Prefix b) (Tail b)) :=
  ⟨prefix_bounded b,tail_unbounded b,(unbounded_union_iff _ _).mpr (Or.inr (tail_unbounded b))⟩
theorem mixed_parts_not_both_whole (b : Nat) :
    ¬ (Bounded (Union (Prefix b) (Tail b)) ∧ Unbounded (Union (Prefix b) (Tail b))) :=
  fun h => bounded_not_unbounded h.1 h.2
theorem bounded_part_does_not_bound_whole (b : Nat) :
    Sub (Prefix b) Whole ∧ Bounded (Prefix b) ∧ ¬ Bounded Whole :=
  ⟨fun _ _ => True.intro,prefix_bounded b,unbounded_not_bounded whole_unbounded⟩
theorem unbounded_whole_does_not_make_every_part_unbounded (b : Nat) :
    Sub (Prefix b) Whole ∧ Unbounded Whole ∧ ¬ Unbounded (Prefix b) :=
  ⟨fun _ _ => True.intro,whole_unbounded,bounded_not_unbounded (prefix_bounded b)⟩
def EvenSet (n : Nat) : Prop := ∃ k, n = 2*k
def OddSet (n : Nat) : Prop := ∃ k, n = 2*k+1
theorem even_unbounded : Unbounded EvenSet := by
  intro b
  exact ⟨2*(b+1),⟨b+1,rfl⟩,by omega⟩
theorem odd_unbounded : Unbounded OddSet := by
  intro b
  exact ⟨2*(b+1)+1,⟨b+1,rfl⟩,by omega⟩
theorem even_odd_inter_bounded : Bounded (Inter EvenSet OddSet) := by
  refine ⟨0,?_⟩
  intro n h
  obtain ⟨k,a⟩ := h.1
  obtain ⟨l,b⟩ := h.2
  omega
theorem unbounded_parts_may_have_bounded_overlap :
    Unbounded EvenSet ∧ Unbounded OddSet ∧ Bounded (Inter EvenSet OddSet) :=
  ⟨even_unbounded,odd_unbounded,even_odd_inter_bounded⟩

def Cover {I : Type} (W : I → Nat → Prop) (P : Nat → Prop) : Prop :=
  ∀ n, P n → ∃ i, W i n
def AllWindows {I : Type} (W : I → Nat → Prop) : Nat → Prop := fun n => ∃ i, W i n
def Uniform {I : Type} (W : I → Nat → Prop) : Prop :=
  ∃ b, ∀ i n, W i n → n ≤ b
theorem uniform_iff_union_bounded {I : Type} (W : I → Nat → Prop) :
    Uniform W ↔ Bounded (AllWindows W) := by
  constructor
  · rintro ⟨b,h⟩
    exact ⟨b,fun n ⟨i,p⟩ => h i n p⟩
  · rintro ⟨b,h⟩
    exact ⟨b,fun i n p => h n ⟨i,p⟩⟩
theorem uniform_implies_local {I : Type} (W : I → Nat → Prop) (h : Uniform W) :
    ∀ i, Bounded (W i) := by
  obtain ⟨b,hb⟩ := h
  exact fun i => ⟨b,hb i⟩
theorem uniform_cover_bounded {I : Type} {W : I → Nat → Prop} {P : Nat → Prop}
    (h : Uniform W) (c : Cover W P) : Bounded P :=
  bounded_downward c ((uniform_iff_union_bounded W).mp h)
theorem local_prefix_windows : ∀ i, Bounded (Prefix i) := prefix_bounded
theorem infinite_prefix_union_unbounded : Unbounded (AllWindows Prefix) := by
  intro b
  exact ⟨b+1,⟨b+1,Nat.le_refl _⟩,by omega⟩
theorem local_bounds_not_uniform : ¬ Uniform Prefix := by
  intro h
  exact unbounded_not_bounded infinite_prefix_union_unbounded ((uniform_iff_union_bounded _).mp h)
theorem infinite_prefix_cover : Cover Prefix Whole := by
  intro n _
  exact ⟨n,Nat.le_refl _⟩
theorem finite_prefix_window_uniform (N : Nat) :
    Uniform (fun i : Fin N => Prefix i.val) := by
  refine ⟨N,?_⟩
  intro i n p
  exact Nat.le_trans p (Nat.le_of_lt i.isLt)
theorem finite_prefix_windows_miss (N : Nat) :
    ¬ AllWindows (fun i : Fin N => Prefix i.val) N := by
  rintro ⟨i,h⟩
  have lt := i.isLt
  change N ≤ i.val at h
  omega

def ListUnion (ps : List (Nat → Prop)) : Nat → Prop :=
  fun n => ∃ p ∈ ps, p n
theorem list_union_bounded (ps : List (Nat → Prop)) (h : ∀ p ∈ ps, Bounded p) :
    Bounded (ListUnion ps) := by
  induction ps with
  | nil =>
    refine ⟨0,?_⟩
    rintro n ⟨p,hp,_⟩
    simp at hp
  | cons p ps ih =>
    have hp : Bounded p := h p (by simp)
    have hs : Bounded (ListUnion ps) := ih (fun q hq => h q (by simp [hq]))
    apply bounded_downward (Q := Union p (ListUnion ps)) ?_ (bounded_union hp hs)
    intro n e
    obtain ⟨q,hq,v⟩ := e
    simp only [List.mem_cons] at hq
    rcases hq with rfl | hq
    · exact Or.inl v
    · exact Or.inr ⟨q,hq,v⟩
theorem list_bounded_iff (ps : List (Nat → Prop)) :
    Bounded (ListUnion ps) ↔ ∀ p ∈ ps, Bounded p := by
  constructor
  · intro h p hp
    exact bounded_downward (fun n e => ⟨p,hp,e⟩) h
  · exact list_union_bounded ps

def EventuallyStops (T : Nat → Nat) : Prop := ∀ i, ∃ t, T i ≤ t
def UniformStop (T : Nat → Nat) : Prop := ∃ t, ∀ i, T i ≤ t
theorem each_stop_finite (T : Nat → Nat) : EventuallyStops T :=
  fun i => ⟨T i,Nat.le_refl _⟩
theorem uniform_stop_each {T : Nat → Nat} (_h : UniformStop T) : EventuallyStops T :=
  each_stop_finite T
theorem unbounded_delays_not_uniform : ¬ UniformStop id := by
  rintro ⟨b,h⟩
  have a := h (b+1)
  change b+1 ≤ b at a
  omega
theorem hidden_long_delay (b : Nat) :
    ∃ i, id i > b := ⟨b+1,by simp⟩
theorem finite_seen_stop (N : Nat) : ∀ i ≤ N, id i ≤ N := fun _ h => h
theorem finite_seen_not_global (N : Nat) :
    (∀ i ≤ N, id i ≤ N) ∧ ¬ UniformStop id :=
  ⟨finite_seen_stop N,unbounded_delays_not_uniform⟩
theorem uniform_stop_for_constant (T : Nat → Nat) (b : Nat) (h : ∀ i, T i = b) :
    UniformStop T := ⟨b,fun i => by rw [h i]; exact Nat.le_refl _⟩

def Scoped (P : Bool → Prop) : Prop := P false ∧ ¬ P true
theorem mixed_local_not_contradiction : Scoped (fun b => b = false) := by
  simp [Scoped]
theorem same_scope_no_contradiction {A : Type} (P : A → Prop) (x : A) :
    ¬ (P x ∧ ¬ P x) := by
  rintro ⟨p,np⟩; exact np p
theorem scope_bridge_excludes_pair {A : Type} (P : A → Prop) {a b : A} (h : a = b) :
    ¬ (P a ∧ ¬ P b) := by
  rintro ⟨p,np⟩
  exact np (h ▸ p)
theorem predicate_bridge_excludes_pair {A : Type} (P : A → Prop) {a b : A}
    (h : P a ↔ P b) : ¬ (P a ∧ ¬ P b) := by
  rintro ⟨p,np⟩; exact np (h.mp p)
theorem same_key_allows_mixed_scopes :
    ∃ k : Bool → Nat, k false = k true ∧ Scoped (fun b => b = false) :=
  ⟨fun _ => 0,rfl,mixed_local_not_contradiction⟩
theorem observation_missing_distinct : (none : Option Bool) ≠ some false := by decide

theorem finite_family_uniform (W : Nat → Nat → Prop) (N : Nat)
    (h : ∀ i < N, Bounded (W i)) : ∃ b, ∀ i < N, ∀ n, W i n → n ≤ b := by
  induction N with
  | zero =>
    refine ⟨0,?_⟩
    intro i hi
    omega
  | succ k ih =>
    obtain ⟨b,hb⟩ := ih (fun i hi => h i (by omega))
    obtain ⟨c,hc⟩ := h k (by omega)
    refine ⟨max b c,?_⟩
    intro i hi n hn
    by_cases e : i = k
    · subst i
      exact Nat.le_trans (hc n hn) (Nat.le_max_right _ _)
    · have lt : i < k := by omega
      exact Nat.le_trans (hb i lt n hn) (Nat.le_max_left _ _)
theorem finite_family_bounded_union (W : Nat → Nat → Prop) (N : Nat)
    (h : ∀ i < N, Bounded (W i)) : Bounded (fun n => ∃ i < N, W i n) := by
  obtain ⟨b,hb⟩ := finite_family_uniform W N h
  exact ⟨b,fun n ⟨i,hi,hn⟩ => hb i hi n hn⟩
theorem finite_cover_bounded {P : Nat → Prop} (W : Nat → Nat → Prop) (N : Nat)
    (h : ∀ i < N, Bounded (W i)) (c : ∀ n, P n → ∃ i < N, W i n) : Bounded P :=
  bounded_downward c (finite_family_bounded_union W N h)

def shortDelay : Nat → Nat := fun _ => 0
def longDelay (N i : Nat) : Nat := if i ≤ N then 0 else i
theorem same_observed_delays (N : Nat) : ∀ i ≤ N, shortDelay i = longDelay N i := by
  intro i h
  simp [shortDelay,longDelay,h]
theorem short_delay_uniform : UniformStop shortDelay := ⟨0,fun _ => Nat.le_refl _⟩
theorem long_delay_not_uniform (N : Nat) : ¬ UniformStop (longDelay N) := by
  rintro ⟨b,h⟩
  let i := max N b + 1
  have no : ¬ i ≤ N := by dsimp [i]; omega
  have a := h i
  simp [longDelay,no] at a
  dsimp [i] at a
  omega
theorem finite_observation_no_uniform_decision (N : Nat) :
    ∃ T U : Nat → Nat, (∀ i ≤ N, T i = U i) ∧ UniformStop T ∧ ¬ UniformStop U :=
  ⟨shortDelay,longDelay N,same_observed_delays N,short_delay_uniform,long_delay_not_uniform N⟩

def terminal (x : Bool) : Prop := x = false
def looping : Nat → Bool := fun _ => true
theorem terminal_state_exists : ∃ x : Bool, terminal x := ⟨false,rfl⟩
theorem loop_never_terminal : ∀ n, ¬ terminal (looping n) := by
  intro n
  simp [terminal,looping]
theorem terminal_not_all_paths_stop :
    (∃ x : Bool, terminal x) ∧
      (∀ n, looping (n+1) = id (looping n)) ∧ ¬ ∃ n, terminal (looping n) := by
  refine ⟨terminal_state_exists,fun _ => rfl,?_⟩
  rintro ⟨n,h⟩
  exact loop_never_terminal n h
end Madhyamaka.Ch27V25

#print axioms Madhyamaka.Ch27V25.bounded_not_unbounded
#print axioms Madhyamaka.Ch27V25.unbounded_not_bounded
#print axioms Madhyamaka.Ch27V25.not_bounded_unbounded
#print axioms Madhyamaka.Ch27V25.unbounded_iff_not_bounded
#print axioms Madhyamaka.Ch27V25.bounded_or_unbounded
#print axioms Madhyamaka.Ch27V25.bounded_downward
#print axioms Madhyamaka.Ch27V25.unbounded_upward
#print axioms Madhyamaka.Ch27V25.bounded_union
#print axioms Madhyamaka.Ch27V25.bounded_union_iff
#print axioms Madhyamaka.Ch27V25.unbounded_union_iff
#print axioms Madhyamaka.Ch27V25.bounded_inter_left
#print axioms Madhyamaka.Ch27V25.bounded_inter_right
#print axioms Madhyamaka.Ch27V25.unbounded_inter_implies_both
#print axioms Madhyamaka.Ch27V25.prefix_bounded
#print axioms Madhyamaka.Ch27V25.tail_unbounded
#print axioms Madhyamaka.Ch27V25.whole_unbounded
#print axioms Madhyamaka.Ch27V25.prefix_tail_partition
#print axioms Madhyamaka.Ch27V25.prefix_tail_disjoint
#print axioms Madhyamaka.Ch27V25.prefix_tail_both_inhabited
#print axioms Madhyamaka.Ch27V25.mixed_parts_whole_unbounded
#print axioms Madhyamaka.Ch27V25.mixed_parts_not_both_whole
#print axioms Madhyamaka.Ch27V25.bounded_part_does_not_bound_whole
#print axioms Madhyamaka.Ch27V25.unbounded_whole_does_not_make_every_part_unbounded
#print axioms Madhyamaka.Ch27V25.even_unbounded
#print axioms Madhyamaka.Ch27V25.odd_unbounded
#print axioms Madhyamaka.Ch27V25.even_odd_inter_bounded
#print axioms Madhyamaka.Ch27V25.unbounded_parts_may_have_bounded_overlap
#print axioms Madhyamaka.Ch27V25.uniform_iff_union_bounded
#print axioms Madhyamaka.Ch27V25.uniform_implies_local
#print axioms Madhyamaka.Ch27V25.uniform_cover_bounded
#print axioms Madhyamaka.Ch27V25.local_prefix_windows
#print axioms Madhyamaka.Ch27V25.infinite_prefix_union_unbounded
#print axioms Madhyamaka.Ch27V25.local_bounds_not_uniform
#print axioms Madhyamaka.Ch27V25.infinite_prefix_cover
#print axioms Madhyamaka.Ch27V25.finite_prefix_window_uniform
#print axioms Madhyamaka.Ch27V25.finite_prefix_windows_miss
#print axioms Madhyamaka.Ch27V25.list_union_bounded
#print axioms Madhyamaka.Ch27V25.list_bounded_iff
#print axioms Madhyamaka.Ch27V25.each_stop_finite
#print axioms Madhyamaka.Ch27V25.uniform_stop_each
#print axioms Madhyamaka.Ch27V25.unbounded_delays_not_uniform
#print axioms Madhyamaka.Ch27V25.hidden_long_delay
#print axioms Madhyamaka.Ch27V25.finite_seen_stop
#print axioms Madhyamaka.Ch27V25.finite_seen_not_global
#print axioms Madhyamaka.Ch27V25.uniform_stop_for_constant
#print axioms Madhyamaka.Ch27V25.mixed_local_not_contradiction
#print axioms Madhyamaka.Ch27V25.same_scope_no_contradiction
#print axioms Madhyamaka.Ch27V25.scope_bridge_excludes_pair
#print axioms Madhyamaka.Ch27V25.predicate_bridge_excludes_pair
#print axioms Madhyamaka.Ch27V25.same_key_allows_mixed_scopes
#print axioms Madhyamaka.Ch27V25.observation_missing_distinct
#print axioms Madhyamaka.Ch27V25.finite_family_uniform
#print axioms Madhyamaka.Ch27V25.finite_family_bounded_union
#print axioms Madhyamaka.Ch27V25.finite_cover_bounded
#print axioms Madhyamaka.Ch27V25.same_observed_delays
#print axioms Madhyamaka.Ch27V25.short_delay_uniform
#print axioms Madhyamaka.Ch27V25.long_delay_not_uniform
#print axioms Madhyamaka.Ch27V25.finite_observation_no_uniform_decision
#print axioms Madhyamaka.Ch27V25.terminal_state_exists
#print axioms Madhyamaka.Ch27V25.loop_never_terminal
#print axioms Madhyamaka.Ch27V25.terminal_not_all_paths_stop
