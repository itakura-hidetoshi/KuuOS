/- MMK 22.3: synthetic designation model, not a proof of the verse. -/
namespace KuuMadhyamaka.Ch22V03

structure Hand where
  fiveFingers : Bool
  closedForm : Bool

inductive Context where
  | inventory
  | demonstration

def Fist (h : Hand) : Prop := h.fiveFingers = true ∧ h.closedForm = true

def DemoRole (h : Hand) (c : Context) : Prop := Fist h ∧ c = .demonstration

def relax (h : Hand) : Hand := ⟨h.fiveFingers, false⟩

def IndependentOfClosure (h : Hand) : Prop := Fist h → Fist (relax h)

def closed : Hand := ⟨true, true⟩
def openHand : Hand := ⟨true, false⟩

theorem relaxed_preserves_inventory (h : Hand) :
    (relax h).fiveFingers = h.fiveFingers := rfl

theorem relaxed_does_not_support_fist (h : Hand) : ¬ Fist (relax h) := by
  intro hf
  exact Bool.noConfusion hf.2

theorem dependency_witness_refutes_independence (h : Hand) (hf : Fist h) :
    ¬ IndependentOfClosure h := by
  intro hi
  exact relaxed_does_not_support_fist h (hi hf)

theorem designation_without_independence : Fist closed ∧ ¬ IndependentOfClosure closed :=
  ⟨⟨rfl, rfl⟩, dependency_witness_refutes_independence closed ⟨rfl, rfl⟩⟩

theorem inventory_does_not_fix_designation :
    closed.fiveFingers = openHand.fiveFingers ∧ Fist closed ∧ ¬ Fist openHand :=
  ⟨rfl, ⟨rfl, rfl⟩, relaxed_does_not_support_fist closed⟩

theorem role_with_context : DemoRole closed .demonstration := ⟨⟨rfl, rfl⟩, rfl⟩

theorem designation_does_not_fix_role : Fist closed ∧ ¬ DemoRole closed .inventory := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro hr
  cases hr.2

theorem no_role_without_ground (h : Hand) (c : Context) (hn : ¬ Fist h) :
    ¬ DemoRole h c := fun hr => hn hr.1


structure Display where
  hand : Hand
  labelFist : Bool

def NamedFist (d : Display) : Prop := d.labelFist = true

def SupportedName (d : Display) : Prop := NamedFist d ∧ Fist d.hand

theorem label_without_supported_application :
    NamedFist ⟨openHand, true⟩ ∧ ¬ SupportedName ⟨openHand, true⟩ := by
  refine ⟨rfl, ?_⟩
  intro hs
  exact relaxed_does_not_support_fist closed hs.2

theorem supported_name_without_independence :
    SupportedName ⟨closed, true⟩ ∧ ¬ IndependentOfClosure closed :=
  ⟨⟨rfl, designation_without_independence.1⟩, designation_without_independence.2⟩

def PartReport (h : Hand) : Prop := h.fiveFingers = true

def ObservedVia (h : Hand) (signal : Bool) : Prop := PartReport h ∧ signal = true

def EssentialClosure (h : Hand) : Prop := Fist h ∧ ¬ Fist (relax h)

theorem weak_observation_allows_independence :
    ObservedVia closed true ∧ ¬ ObservedVia closed false ∧
    PartReport closed ∧ PartReport (relax closed) := by
  refine ⟨⟨rfl, rfl⟩, ?_, rfl, rfl⟩
  intro ho
  exact Bool.noConfusion ho.2

theorem essential_excludes_independence (h : Hand) (he : EssentialClosure h) :
    ¬ IndependentOfClosure h := fun hi => he.2 (hi he.1)

def ContextualName (d : Display) (c : Context) : Prop :=
  SupportedName d ∧ c = .demonstration

def LicensedRole (d : Display) (c : Context) (grant : Bool) : Prop :=
  ContextualName d c ∧ grant = true

theorem same_configuration_different_context :
    ContextualName ⟨closed, true⟩ .demonstration ∧
    ¬ ContextualName ⟨closed, true⟩ .inventory := by
  refine ⟨⟨supported_name_without_independence.1, rfl⟩, ?_⟩
  intro h
  cases h.2

theorem supported_name_does_not_grant_role :
    ContextualName ⟨closed, true⟩ .demonstration ∧
    ¬ LicensedRole ⟨closed, true⟩ .demonstration false := by
  refine ⟨same_configuration_different_context.1, ?_⟩
  intro h
  exact Bool.noConfusion h.2

theorem same_display_distinct_ground :
    (Display.mk openHand true).labelFist = (Display.mk closed true).labelFist ∧
    SupportedName ⟨closed, true⟩ ∧ ¬ SupportedName ⟨openHand, true⟩ :=
  ⟨rfl, supported_name_without_independence.1, label_without_supported_application.2⟩

#print axioms relaxed_preserves_inventory
#print axioms relaxed_does_not_support_fist
#print axioms dependency_witness_refutes_independence
#print axioms designation_without_independence
#print axioms inventory_does_not_fix_designation
#print axioms role_with_context
#print axioms designation_does_not_fix_role
#print axioms no_role_without_ground

#print axioms label_without_supported_application
#print axioms supported_name_without_independence

#print axioms weak_observation_allows_independence
#print axioms essential_excludes_independence
#print axioms same_configuration_different_context
#print axioms supported_name_does_not_grant_role
#print axioms same_display_distinct_ground

end KuuMadhyamaka.Ch22V03
