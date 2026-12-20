namespace KuuOS.Madhyamaka.Ch22V02

structure Case where
  condition : Bool
  marker : Bool
  ownBasis : Bool
  otherBasis : Bool
  transfer : Bool

def Appears (c : Case) : Prop := c.condition = true ∧ c.marker = true
def Own (c : Case) : Prop := c.ownBasis = true
def Other (c : Case) : Prop := c.otherBasis = true
def Bridge (c : Case) : Prop := c.transfer = true
def Accredited (c : Case) : Prop := Other c ∧ Bridge c

def image : Case := ⟨true, true, false, false, false⟩
def noImage : Case := ⟨false, true, false, false, false⟩
def absentDesignation : Case := ⟨true, false, false, false, false⟩
def unsupportedTransfer : Case := ⟨true, true, false, true, false⟩
def differentGround : Case := ⟨true, true, true, false, false⟩

theorem image_without_own_or_other : Appears image ∧ ¬ Own image ∧ ¬ Other image :=
  ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h, fun h => Bool.noConfusion h⟩

theorem no_condition_no_image : ¬ Appears noImage := fun h => Bool.noConfusion h.1

theorem condition_does_not_create_designation :
    absentDesignation.condition = true ∧ ¬ Appears absentDesignation :=
  ⟨rfl, fun h => Bool.noConfusion h.2⟩

theorem other_exists_without_own : Other unsupportedTransfer ∧ ¬ Own unsupportedTransfer :=
  ⟨rfl, fun h => Bool.noConfusion h⟩

theorem other_without_bridge_not_accredited : ¬ Accredited unsupportedTransfer :=
  fun h => Bool.noConfusion h.2

theorem scope_rule_refutes_accredited (c : Case) (h : ¬ Own c)
    (rule : Other c → Bridge c → Own c) : ¬ Accredited c :=
  fun w => h (rule w.1 w.2)

theorem same_appearance_different_ground :
    Appears image ∧ Appears differentGround ∧ ¬ Own image ∧ Own differentGround :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h, rfl⟩

def authorizedTransfer : Case := ⟨true, true, false, true, true⟩

theorem same_appearance_distinct_accreditation :
    Appears unsupportedTransfer ∧ Appears authorizedTransfer ∧
      ¬ Accredited unsupportedTransfer ∧ Accredited authorizedTransfer :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩, other_without_bridge_not_accredited, ⟨rfl, rfl⟩⟩

def Displayed (c : Case) : Prop := c.marker = true

theorem displayed_without_supported_designation :
    Displayed noImage ∧ ¬ Appears noImage := ⟨rfl, no_condition_no_image⟩

theorem scope_rule_refutes_from_source (c : Case) (sourceOwn : Prop)
    (h : ¬ sourceOwn) (rule : Other c → Bridge c → sourceOwn) : ¬ Accredited c :=
  fun w => h (rule w.1 w.2)

#print axioms displayed_without_supported_designation
#print axioms scope_rule_refutes_from_source
#print axioms same_appearance_distinct_accreditation
#print axioms image_without_own_or_other
#print axioms no_condition_no_image
#print axioms condition_does_not_create_designation
#print axioms other_exists_without_own
#print axioms other_without_bridge_not_accredited
#print axioms scope_rule_refutes_accredited
#print axioms same_appearance_different_ground

end KuuOS.Madhyamaka.Ch22V02
