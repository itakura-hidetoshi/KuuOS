namespace MMK22_08

inductive Branch where
  | same | different | contains | contained | possesses

variable {X : Type}

def Coverage (independent : X → Prop) (fits : X → Branch → Prop) : Prop :=
  ∀ x, independent x → ∃ b, fits x b

def Refuted (fits : X → Branch → Prop) : Prop :=
  ∀ x b, ¬ fits x b

theorem excludeWithCoverage (independent : X → Prop) (fits : X → Branch → Prop)
    (cover : Coverage independent fits) (negative : Refuted fits) :
    ¬ ∃ x, independent x := by
  rintro ⟨x, hx⟩
  obtain ⟨b, hb⟩ := cover x hx
  exact negative x b hb

def vacant : Bool → Branch → Prop := fun _ _ => False

theorem fiveFailuresWithoutCoverage :
    Refuted vacant ∧ (∃ x : Bool, x = true) ∧
    ¬ Coverage (fun x => x = true) vacant := by
  refine ⟨fun _ _ h => h, ⟨true, rfl⟩, ?_⟩
  intro h
  obtain ⟨b, hb⟩ := h true rfl
  exact hb

def supportedDesignation (basis : Bool → Bool → Prop) (name : Bool) : Prop :=
  ∃ support, basis name support

theorem supportedWithoutIndependent :
    Refuted vacant ∧ ¬ (∃ x : Bool, (fun _ => False) x) ∧
    supportedDesignation (fun n : Bool => fun s : Bool => n = s) true :=
  ⟨fun _ _ h => h, fun ⟨_, h⟩ => h, ⟨true, rfl⟩⟩

theorem bareNamingNotSupport :
    true = true ∧ ¬ (∃ x : Bool, (fun _ => False) x) ∧
    ¬ supportedDesignation (fun _ _ => False) true :=
  ⟨rfl, fun ⟨_, h⟩ => h, fun ⟨_, h⟩ => h⟩

def observed (b : Branch) : Option Bool :=
  match b with | .same => some false | _ => none

theorem missingNotNegative :
    observed .different = none ∧ observed .same = some false ∧
    observed .different ≠ some false := by decide

theorem scopedSupportNoTransfer :
    supportedDesignation (fun n s => n = s ∧ s = true) true ∧
    ¬ supportedDesignation (fun n s => n = s ∧ s = true) false :=
  ⟨⟨true, rfl, rfl⟩, fun ⟨_s, hs, ht⟩ => Bool.noConfusion (hs.trans ht)⟩

#print axioms excludeWithCoverage
#print axioms fiveFailuresWithoutCoverage
#print axioms supportedWithoutIndependent
#print axioms bareNamingNotSupport
#print axioms missingNotNegative
#print axioms scopedSupportNoTransfer

end MMK22_08
