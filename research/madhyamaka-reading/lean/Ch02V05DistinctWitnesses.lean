/- Synthetic models for MMK 2.5. Role and witness counts are distinct. -/
namespace Ch02V05

universe u
variable {E : Type u}

def Both (A B : E → Prop) : Prop := (∃ a, A a) ∧ (∃ b, B b)

def Distinct (A B : E → Prop) : Prop := ∃ a b, A a ∧ B b ∧ a ≠ b

theorem distinct_implies_both {A B : E → Prop} (h : Distinct A B) : Both A B := by
  obtain ⟨a, b, ha, hb, _⟩ := h
  exact ⟨⟨a, ha⟩, ⟨b, hb⟩⟩

theorem singleton_both : Both (fun _ : Unit => True) (fun _ => True) :=
  ⟨⟨(), trivial⟩, ⟨(), trivial⟩⟩

theorem singleton_not_distinct : ¬ Distinct (fun _ : Unit => True) (fun _ => True) := by
  rintro ⟨a, b, _, _, ne⟩
  cases a
  cases b
  exact ne rfl

theorem distinct_of_excluded_first {A B : E → Prop}
    (hx : ∃ a, A a ∧ ¬ B a) (hy : ∃ b, B b) : Distinct A B := by
  obtain ⟨a, ha, notB⟩ := hx
  obtain ⟨b, hb⟩ := hy
  exact ⟨a, b, ha, hb, fun eq => notB (eq.symm ▸ hb)⟩

inductive Event where
  | support | overlap | assertion

def Supports (e : Event) : Prop := e = .support ∨ e = .overlap

def Asserts (e : Event) : Prop := e = .overlap ∨ e = .assertion

theorem coexist : Distinct Supports Asserts ∧ ∃ e, Supports e ∧ Asserts e := by
  refine ⟨?_, ⟨.overlap, Or.inr rfl, Or.inl rfl⟩⟩
  exact ⟨.support, .assertion, Or.inl rfl, Or.inr rfl, fun eq => Event.noConfusion eq⟩

theorem no_exclusion_needed :
    Distinct (fun _ : Bool => True) (fun _ => True) ∧
      ¬ (∃ _ : Bool, True ∧ ¬ True) := by
  refine ⟨⟨false, true, trivial, trivial, Bool.noConfusion⟩, ?_⟩
  rintro ⟨_, _, h⟩
  exact h trivial

theorem different_ids_shared_origin :
    ∃ a b : Bool, a ≠ b ∧ (fun _ : Bool => ()) a = (fun _ : Bool => ()) b :=
  ⟨false, true, Bool.noConfusion, rfl⟩

#print axioms distinct_implies_both
#print axioms singleton_both
#print axioms singleton_not_distinct
#print axioms distinct_of_excluded_first
#print axioms coexist
#print axioms no_exclusion_needed
#print axioms different_ids_shared_origin

end Ch02V05
