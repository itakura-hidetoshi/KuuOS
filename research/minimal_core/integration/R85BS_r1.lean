import R85BR
namespace R85BS
variable {X : Type}

theorem restrictRows (keep hit : X → Bool) (h : ∀ x, hit x = true → keep x = true)
    (xs : List X) : (xs.filter keep).filter hit = xs.filter hit := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases e : hit x with
    | true => simp [List.filter, h x e, e, ih]
    | false => cases k : keep x <;> simp [List.filter, k, e, ih]

theorem rank (keep hit : X → Bool) (h : ∀ x, hit x = true → keep x = true)
    (xs : List X) (i : Nat) :
    ((xs.filter keep).filter hit)[i]? = (xs.filter hit)[i]? := by
  rw [restrictRows keep hit h]

theorem adaptive {V A Q M : Type} (step : V → A → Q → Q) (enc : V → A → Q → M)
    (fast slow : V → A → Q → M → Q)
    (h : ∀ v a q, fast v a (step v a q) (enc v a q) = q)
    (s : ∀ v a q, slow v a (step v a q) (enc v a q) = q)
    (policy : X → Bool) (history : X) (v : V) (a : A) (q : Q) :
    R85BK.choose fast slow (v,policy history) a (step v a q) (enc v a q) = q :=
  R85BK.switchExact step enc fast slow h s (v,policy history) a q

theorem guaranteed (m o cost upper limit : Nat)
    (bound : cost ≤ upper) (start : m + o ≤ limit) (room : upper ≤ limit - (m + o)) :
    m + o + cost ≤ limit :=
  (R85BR.budget m o cost limit).mpr ⟨start,Nat.le_trans bound room⟩

theorem infeasible (m o a b low limit : Nat)
    (ha : low ≤ a) (hb : low ≤ b) (over : limit < m + o + low) :
    ¬ (m + o + a ≤ limit ∨ m + o + b ≤ limit) := by
  omega

theorem historyLimit (past : List Nat) (limit : Nat) :
    ∃ a b : Nat, past ++ [a] ≠ past ++ [b] ∧ a ≤ limit ∧ limit < b := by
  refine ⟨limit,limit+1,?_,Nat.le_refl _,Nat.lt_succ_self _⟩
  intro h
  induction past with
  | nil => exact (Nat.ne_of_lt (Nat.lt_succ_self limit)) (List.cons.inj h).1
  | cons x xs ih => exact ih (List.cons.inj h).2

end R85BS
#print axioms R85BS.restrictRows
#print axioms R85BS.rank
#print axioms R85BS.adaptive
#print axioms R85BS.guaranteed
#print axioms R85BS.infeasible
#print axioms R85BS.historyLimit
