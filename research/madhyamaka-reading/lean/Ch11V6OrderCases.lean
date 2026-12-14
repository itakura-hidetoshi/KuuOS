namespace Ch11V6

inductive OrderCase where
  | before | after | together

def NoCandidate (admissible : OrderCase → Prop) : Prop :=
  ¬ ∃ k, admissible k

theorem allCasesRefuted (p : OrderCase → Prop)
    (hb : ¬ p .before) (ha : ¬ p .after) (ht : ¬ p .together) :
    NoCandidate p := by
  rintro ⟨k, hk⟩
  cases k with
  | before => exact hb hk
  | after => exact ha hk
  | together => exact ht hk

structure Report where
  stamp : Nat

def reportsOrdered (a b : Report) : Prop := a.stamp < b.stamp

theorem orderSurvivesRejection (p : OrderCase → Prop)
    (h : NoCandidate p) : NoCandidate p ∧ ∃ a b, reportsOrdered a b := by
  refine ⟨h, ⟨⟨0⟩, ⟨1⟩, ?_⟩⟩
  change (0 : Nat) < 1
  decide

def supported (_ : OrderCase) : Prop := False
def alternative (k : OrderCase) : Prop :=
  match k with
  | .together => True
  | _ => False

theorem noSupportIsNotRefutation :
    NoCandidate supported ∧ ∃ k, alternative k :=
  ⟨fun ⟨_, h⟩ => h, ⟨.together, True.intro⟩⟩

#print axioms allCasesRefuted
#print axioms orderSurvivesRejection
#print axioms noSupportIsNotRefutation

end Ch11V6
