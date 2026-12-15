namespace MMK162

def InFive (n : Nat) : Prop := n < 5

theorem deny_with_coverage {P : Nat → Prop}
    (cover : ∀ n, P n → InFive n)
    (negative : ∀ n, InFive n → ¬ P n) : ¬ ∃ n, P n := by
  intro h
  obtain ⟨n, hn⟩ := h
  exact negative n (cover n hn) hn

theorem outside_counterexample :
    (∀ n, InFive n → n ≠ 5) ∧ ∃ n : Nat, n = 5 := by
  refine ⟨?_, ⟨5, rfl⟩⟩
  intro n hn he
  subst n
  exact (by decide : ¬ (5 : Nat) < 5) hn

inductive Finding where
  | unknown | excluded | matched

def AllExcluded (read : Nat → Finding) : Prop :=
  ∀ n, InFive n → read n = .excluded

theorem unknown_blocks {read : Nat → Finding} {n : Nat}
    (inside : InFive n) (missing : read n = .unknown) : ¬ AllExcluded read := by
  intro all
  have bad : Finding.unknown = Finding.excluded := missing.symm.trans (all n inside)
  cases bad

theorem transport_needs_result_bridge {A B : Type}
    {Old : A → Prop} {New : B → Prop} (map : B → A)
    (bridge : ∀ b, New b → Old (map b))
    (old_excluded : ∀ a, ¬ Old a) : ∀ b, ¬ New b :=
  fun b hb => old_excluded (map b) (bridge b hb)

theorem same_label_does_not_transport :
    ∃ (old new : Bool → Prop),
      (∀ b, ¬ old b) ∧ (∃ b, new b) :=
  ⟨fun _ => False, fun b => b = true, fun _ h => h, ⟨true, rfl⟩⟩

end MMK162

#print axioms MMK162.deny_with_coverage
#print axioms MMK162.outside_counterexample
#print axioms MMK162.unknown_blocks
#print axioms MMK162.transport_needs_result_bridge
#print axioms MMK162.same_label_does_not_transport
