import R85CP
open R85CJ R85CK R85CL R85CM R85CN R85CO R85CP
namespace R85CQ

def join (n : Nat) : List Nat → Nat
  | [] => n
  | b::bs => join (max n b) bs

theorem covered (C : Nat → Prop) (n : Nat) (bs : List Nat)
    (init : ∀ k, k < n → C k) (cert : ∀ b ∈ bs, ∀ k, k < b → C k) :
    ∀ k, k < join n bs → C k := by
  induction bs generalizing n with
  | nil => exact init
  | cons b bs ih =>
    apply ih (max n b)
    · rcases Nat.le_total n b with h|h
      · rw [Nat.max_eq_right h]
        exact cert b (List.mem_cons_self ..)
      · rw [Nat.max_eq_left h]
        exact init
    · exact fun x hx => cert x (List.mem_cons_of_mem _ hx)

theorem delayed (C : Nat → Prop) (n : Nat) (bs : List Nat)
    (init : ∀ k, k < n → C k) (cert : ∀ b ∈ bs, ∀ k, k < b → C k)
    (v : Nat → Option Bool) (k : Nat) (x : Bool) :
    Eligible (packed C (join n bs)) (prune (join n bs) v) k x ↔ Eligible C v k x :=
  pruneExact C _ v (covered C n bs init cert) k x

theorem delivered (n b : Nat) (bs : List Nat) (h : b ≤ n ∨ b ∈ bs) :
    b ≤ join n bs := by
  induction bs generalizing n with
  | nil => exact h.resolve_right (by simp)
  | cons a bs ih =>
    apply ih (max n a)
    rcases h with h|h
    · exact Or.inl (Nat.le_trans h (Nat.le_max_left _ _))
    rcases List.mem_cons.mp h with e|m
    · subst b
      exact Or.inl (Nat.le_max_right _ _)
    · exact Or.inr m

theorem separate {V W : Type} (old : V → Prop) (fenced : V → Prop) (fresh : W → Prop)
    (vote snap : V → Option Bool) (allowed : W → Bool → Prop)
    (meet : ∃ i, old i ∧ fenced i) (live : ∃ j, fresh j)
    (frozen : ∀ i, fenced i → vote i = snap i)
    (copied : ∀ j, fresh j → ∀ i, fenced i → ∀ a b,
      snap i = some a → allowed j b → a = b)
    (x y : Bool) (a : ∀ i, old i → vote i = some x) (b : ∀ j, fresh j → allowed j y) :
    x = y := by
  obtain ⟨i,u,v⟩ := meet
  obtain ⟨j,w⟩ := live
  exact copied j w i v x y ((frozen i v).symm.trans (a i u)) (b j w)

theorem shutdown (writes : Nat → Nat) (busy : Nat → Prop) (B : Nat)
    (cap : ∀ n, writes n ≤ B)
    (work : ∀ n, busy (n+1) → busy n ∧ writes n < writes (n+1)) :
    ∀ n, B < n → ¬ busy n := by
  have lower (n : Nat) (a : busy n) : n ≤ writes n := by
    induction n with
    | zero => exact Nat.zero_le _
    | succ n ih =>
      obtain ⟨b,l⟩ := work n a
      exact Nat.lt_of_le_of_lt (ih b) l
  intro n h a
  exact Nat.not_le_of_gt h (Nat.le_trans (lower n a) (cap n))

theorem drain (writes : Nat → Nat) (busy : Nat → Prop)
    (cap : ∀ n, writes n ≤ 65536)
    (work : ∀ n, busy (1032+32*(n+1)) →
      busy (1032+32*n) ∧ writes n < writes (n+1)) :
    ¬ busy (1032+32*65537) :=
  shutdown writes (fun n => busy (1032+32*n)) 65536 cap work 65537 (Nat.lt_succ_self _)

#print axioms covered
#print axioms delayed
#print axioms delivered
#print axioms separate
#print axioms shutdown
#print axioms drain
end R85CQ
