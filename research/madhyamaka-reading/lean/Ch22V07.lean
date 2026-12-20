namespace MMK22_07

variable {A B C : Type}

def Taker (r : A → B → C → Prop) (a : A) (c : C) : Prop :=
  ∃ b, r a b c

def Taken (r : A → B → C → Prop) (b : B) (c : C) : Prop :=
  ∃ a, r a b c

theorem bothRoles (r : A → B → C → Prop) {a b c} (h : r a b c) :
    Taker r a c ∧ Taken r b c := ⟨⟨b, h⟩, ⟨a, h⟩⟩

theorem sameScope (r : A → B → C → Prop) (c : C) :
    (∃ a, Taker r a c) ↔ (∃ b, Taken r b c) := by
  constructor
  · rintro ⟨a, b, h⟩
    exact ⟨b, a, h⟩
  · rintro ⟨b, a, h⟩
    exact ⟨a, b, h⟩

def empty : Bool → Bool → Bool → Prop := fun _ _ _ => False

def linked : Bool → Bool → Bool → Prop :=
  fun a b c => a = b ∧ c = true

theorem existingItemNotTaken : Nonempty Bool ∧ ¬ Taken empty true true :=
  ⟨⟨true⟩, fun ⟨_, h⟩ => h⟩

theorem emptyBoth : ¬ (∃ a, Taker empty a true) ∧ ¬ (∃ b, Taken empty b true) :=
  ⟨fun ⟨_, _, h⟩ => h, fun ⟨_, _, h⟩ => h⟩

theorem nonemptyBoth : Taker linked true true ∧ Taken linked true true :=
  bothRoles linked (a := true) (b := true) (c := true) ⟨rfl, rfl⟩

theorem crossPair : Taker linked true true ∧ Taken linked false true ∧
    ¬ linked true false true :=
  ⟨⟨true, rfl, rfl⟩, ⟨false, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

theorem noScopeTransfer : Taken linked true true ∧ ¬ Taken linked true false :=
  ⟨nonemptyBoth.2, fun ⟨_, h⟩ => Bool.noConfusion h.2⟩

theorem noObservationNotNoRelation :
    (∀ a b c, empty a b c → linked a b c) ∧
    ¬ Taken empty true true ∧ Taken linked true true :=
  ⟨fun _ _ _ h => False.elim h, existingItemNotTaken.2, nonemptyBoth.2⟩

theorem oneInactive :
    ¬ Taker (fun a b c : Bool => a = true ∧ b = true ∧ c = true) false true ∧
    Taken (fun a b c : Bool => a = true ∧ b = true ∧ c = true) true true :=
  ⟨fun ⟨_, h⟩ => Bool.noConfusion h.1, ⟨true, rfl, rfl, rfl⟩⟩

#print axioms oneInactive
#print axioms bothRoles
#print axioms sameScope
#print axioms existingItemNotTaken
#print axioms emptyBoth
#print axioms nonemptyBoth
#print axioms crossPair
#print axioms noScopeTransfer
#print axioms noObservationNotNoRelation

end MMK22_07
