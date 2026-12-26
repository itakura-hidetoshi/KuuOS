import R85CO
open R85CJ R85CO R85CL R85CM R85CN R85CK
namespace R85CP

theorem received (C : Nat → Prop) (v : Nat → Option Bool) (a b : Nat)
    (ca : ∀ k, k < a → C k) (cb : ∀ k, k < b → C k) (k : Nat) (x : Bool) :
    Eligible (packed C (max a b)) (prune (max a b) v) k x ↔ Eligible C v k x := by
  apply pruneExact
  rcases Nat.le_total a b with h|h
  · rw [Nat.max_eq_right h]
    exact cb
  · rw [Nat.max_eq_left h]
    exact ca

theorem concurrent (C D : Nat → Prop) (u v : Nat → Option Bool)
    (k : Nat) (a b : Bool)
    (order : (Extends C D u v ∧ u k = some a ∧ Eligible D v k b) ∨
             (Extends D C v u ∧ v k = some b ∧ Eligible C u k a)) : a = b := by
  rcases order with ⟨e,h,l⟩|⟨e,h,l⟩
  · have x := ((transferIff _ _ _ _).mp e k b l).2
    rw [h] at x
    exact Option.some.inj (x.resolve_left (by intro z; cases z))
  · have x := ((transferIff _ _ _ _).mp e k a l).2
    rw [h] at x
    exact (Option.some.inj (x.resolve_left (by intro z; cases z))).symm

theorem overlap {V : Type} (F G : (V → Prop) → Prop) (K : V → Prop) (h : Bridge F G K)
    (s t : V → Prop) (a : F s) (b : G t) (k : Nat) (x y : Bool)
    (C D : V → Nat → Prop) (u v : V → Nat → Option Bool)
    (serial : ∀ i, s i → t i → K i →
      (Extends (C i) (D i) (u i) (v i) ∧ u i k = some x ∧ Eligible (D i) (v i) k y) ∨
      (Extends (D i) (C i) (v i) (u i) ∧ v i k = some y ∧ Eligible (C i) (u i) k x)) :
    x = y := by
  obtain ⟨i,p,q,r⟩ := h s t a b
  exact concurrent _ _ _ _ k x y (serial i p q r)

variable {A : Type}
def bill : List (List A) → Nat
  | [] => 0
  | p::ps => p.length + bill ps + 1

theorem restartRank (xs p : List A) (ps : List (List A)) :
    rank (Job.mk p (bill ps)) < rank (Job.mk xs (bill (p::ps))) :=
  dropRank (Action.restart xs p (bill ps))

theorem billBound (ps : List (List A)) (m : Nat) (h : ∀ p ∈ ps, p.length ≤ m) :
    bill ps ≤ (m+1)*ps.length := by
  induction ps with
  | nil => simp [bill]
  | cons p ps ih =>
    rw [bill,List.length_cons,Nat.mul_succ,Nat.add_comm p.length, Nat.add_assoc (bill ps) p.length 1]
    exact Nat.add_le_add (ih (fun x hx => h x (List.mem_cons_of_mem _ hx)))
      (Nat.succ_le_succ (h p (List.mem_cons_self ..)))

theorem noForecast (ps : List (List A)) (n : Nat) :
    ∃ qs : List (List A), n < bill (ps ++ qs) := by
  have grow (m : Nat) : ∃ qs : List (List A), m ≤ bill qs := by
    induction m with
    | zero => exact ⟨[],Nat.zero_le _⟩
    | succ m ih =>
      obtain ⟨qs,h⟩ := ih
      exact ⟨[]::qs,by simpa only [bill,List.length_nil,Nat.zero_add] using Nat.succ_le_succ h⟩
  obtain ⟨qs,h⟩ := grow (n+1)
  refine ⟨qs,?_⟩
  induction ps with
  | nil => exact h
  | cons p ps ih =>
    change n < p.length + bill (ps ++ qs) + 1
    exact Nat.lt_of_lt_of_le ih (Nat.le_trans (Nat.le_add_left _ _) (Nat.le_succ _))

#print axioms received
#print axioms concurrent
#print axioms overlap
#print axioms restartRank
#print axioms billBound
#print axioms noForecast
end R85CP
