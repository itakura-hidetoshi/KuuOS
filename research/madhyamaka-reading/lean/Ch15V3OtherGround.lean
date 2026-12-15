namespace MMK15V3

def OtherGround {A : Type} (ground : A → Prop) (x : A) : Prop :=
  ∃ y, y ≠ x ∧ ground y

theorem noTransferOfGround {A : Type} (ground : A → Prop)
    (none : ∀ x, ¬ ground x) (x : A) : ¬ OtherGround ground x := by
  intro h
  obtain ⟨y, _, hy⟩ := h
  exact none y hy

theorem localAbsenceNotEnough :
    (¬ ((· = true) false)) ∧ OtherGround (· = true) false := by
  constructor
  · intro h
    cases h
  · exact ⟨true, by decide, rfl⟩

theorem ordinaryRelationCanRemain :
    ∃ R : Bool → Bool → Prop,
      R false true ∧ ¬ OtherGround (fun _ : Bool => False) false := by
  exact ⟨fun x y => x ≠ y, by decide, noTransferOfGround _ (fun _ h => h) _⟩

def RelatedOtherGround {A : Type} (related : A → A → Prop)
    (ground : A → Prop) (x : A) : Prop :=
  ∃ y, y ≠ x ∧ related x y ∧ ground y

theorem noRelatedOtherGround {A : Type} (related : A → A → Prop)
    (ground : A → Prop) (x : A)
    (blocked : ∀ y, related x y → ¬ ground y) :
    ¬ RelatedOtherGround related ground x := by
  intro h
  obtain ⟨y, _, hrel, hg⟩ := h
  exact blocked y hrel hg

theorem unrelatedGroundDoesNotCount :
    OtherGround (· = true) false ∧
      ¬ RelatedOtherGround (fun x y => x = y) (· = true) false := by
  constructor
  · exact localAbsenceNotEnough.2
  · apply noRelatedOtherGround
    intro y hrel hg
    exact localAbsenceNotEnough.1 (hrel.trans hg)

end MMK15V3

#print axioms MMK15V3.noTransferOfGround
#print axioms MMK15V3.localAbsenceNotEnough
#print axioms MMK15V3.ordinaryRelationCanRemain
#print axioms MMK15V3.noRelatedOtherGround
#print axioms MMK15V3.unrelatedGroundDoesNotCount
