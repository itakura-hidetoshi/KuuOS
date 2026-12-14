namespace Ch12V9JointGrounding

def JointAsTwo (self other : Prop) : Prop := self ∧ other

theorem jointAsTwo_blocked {self other : Prop} (h : ¬ self) :
    ¬ JointAsTwo self other := fun j => h j.1

def JointEffect (a b : Bool) : Bool := a && b

theorem cooperation_not_two_solo :
    JointEffect true true = true ∧
    JointEffect true false = false ∧ JointEffect false true = false :=
  ⟨rfl, rfl, rfl⟩

def RecordedSource : Bool → Prop := fun b => b = true

theorem missing_record_does_not_entail_no_source :
    ∃ actual recorded : Bool, actual = true ∧ ¬ RecordedSource recorded :=
  ⟨true, false, rfl, fun h => nomatch h⟩

#print axioms jointAsTwo_blocked
#print axioms cooperation_not_two_solo
#print axioms missing_record_does_not_entail_no_source

end Ch12V9JointGrounding
