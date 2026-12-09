namespace Madhyamaka.Ch03V06

theorem mutual_support_transfers_negation {V S O : Prop}
    (hVS : V ↔ S) (hVO : V ↔ O) (h : ¬ V) : ¬ S ∧ ¬ O :=
  ⟨fun hs => h (hVS.mpr hs), fun ho => h (hVO.mpr ho)⟩

theorem same_scope_exhaustion {V S O L : Prop}
    (cover : L ∨ ¬ L) (sep : L → ¬ V) (nonsep : ¬ L → ¬ V)
    (hVS : V ↔ S) (hVO : V ↔ O) : ¬ V ∧ ¬ S ∧ ¬ O := by
  have h : ¬ V := cover.elim sep nonsep
  exact ⟨h, mutual_support_transfers_negation hVS hVO h⟩

def Seen (r : Unit → Unit → Unit → Prop) : Prop := ∃ p e o, r p e o
def Seer (r : Unit → Unit → Unit → Prop) : Prop := ∃ e o, r () e o
def SeenAs (r : Unit → Unit → Unit → Prop) : Prop := ∃ p e, r p e ()
def BodyExists : Prop := Nonempty Unit

theorem shared_relation_support (r : Unit → Unit → Unit → Prop) :
    (Seer r ↔ Seen r) ∧ (Seer r ↔ SeenAs r) := by
  constructor
  · constructor
    · rintro ⟨e, o, h⟩
      exact ⟨(), e, o, h⟩
    · rintro ⟨⟨⟩, e, o, h⟩
      exact ⟨e, o, h⟩
  · constructor
    · rintro ⟨e, ⟨⟩, h⟩
      exact ⟨(), e, h⟩
    · rintro ⟨⟨⟩, e, h⟩
      exact ⟨e, (), h⟩

def Full (_ _ _ : Unit) : Prop := True
def EmptyRelation (_ _ _ : Unit) : Prop := False

theorem full_model_all_roles : Seer Full ∧ Seen Full ∧ SeenAs Full :=
  ⟨⟨(), (), True.intro⟩, ⟨(), (), (), True.intro⟩, ⟨(), (), True.intro⟩⟩

theorem empty_model_body_without_roles :
    BodyExists ∧ ¬ Seer EmptyRelation ∧
      ¬ Seen EmptyRelation ∧ ¬ SeenAs EmptyRelation := by
  have h : ¬ Seer EmptyRelation := by
    rintro ⟨_, _, absurdity⟩
    exact absurdity
  have support := shared_relation_support EmptyRelation
  exact ⟨⟨()⟩, h, mutual_support_transfers_negation support.1 support.2 h⟩

theorem one_direction_not_enough :
    (False → True) ∧ ¬ False ∧ True :=
  ⟨False.elim, fun h => h, True.intro⟩

#print axioms mutual_support_transfers_negation
#print axioms same_scope_exhaustion
#print axioms shared_relation_support
#print axioms full_model_all_roles
#print axioms empty_model_body_without_roles
#print axioms one_direction_not_enough

end Madhyamaka.Ch03V06
