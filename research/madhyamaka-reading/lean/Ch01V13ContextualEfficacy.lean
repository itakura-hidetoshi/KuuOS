namespace KuuOS.Madhyamaka.Ch01V13

structure Context where
  power : Bool
  linked : Bool
  start : Bool

def ready (c : Context) : Bool := c.power && c.linked

def output (c : Context) : Bool := ready c && c.start

theorem readyNotConstant : ¬ ∃ b : Bool, ∀ c, ready c = b := by
  intro ⟨b, hb⟩
  have yes := hb ⟨true, true, false⟩
  have no := hb ⟨true, false, false⟩
  change true = b at yes
  change false = b at no
  cases yes.trans no.symm

theorem contextualChangeWithSamePowerAndStart :
    output ⟨true, true, true⟩ = true ∧
    output ⟨true, false, true⟩ = false := ⟨rfl, rfl⟩

theorem readyDoesNotSuffice :
    ready ⟨true, true, false⟩ = true ∧
    output ⟨true, true, false⟩ = false := ⟨rfl, rfl⟩

theorem outputRequiresInputs (c : Context) (h : output c = true) :
    c.power = true ∧ c.linked = true ∧ c.start = true := by
  cases c with
  | mk power linked start =>
    cases power <;> cases linked <;> cases start <;>
      first | exact ⟨rfl, rfl, rfl⟩ | exact False.elim (Bool.noConfusion h)

/-- The proposed bridge fails for this model, not for a metaphysical reading. -/
theorem constancyBridgeFails :
    ¬ ((∃ c, output c = true) → ∃ b : Bool, ∀ c, ready c = b) := by
  intro bridge
  exact readyNotConstant (bridge ⟨⟨true, true, true⟩, rfl⟩)

/-- Rival stipulated rule; the ready predicate has not changed. -/
def rivalOutput (c : Context) : Bool := c.power && c.start

theorem rivalsAgreeWhenLinked (c : Context) (h : c.linked = true) :
    output c = rivalOutput c := by
  cases c with
  | mk power linked start =>
    change linked = true at h
    cases h
    cases power <;> cases start <;> rfl

theorem rivalsDisagreeWhenUnlinked :
    output ⟨true, false, true⟩ ≠ rivalOutput ⟨true, false, true⟩ := by
  intro h
  exact Bool.noConfusion h

#print axioms rivalsAgreeWhenLinked
#print axioms rivalsDisagreeWhenUnlinked
#print axioms readyNotConstant
#print axioms contextualChangeWithSamePowerAndStart
#print axioms readyDoesNotSuffice
#print axioms outputRequiresInputs
#print axioms constancyBridgeFails

end KuuOS.Madhyamaka.Ch01V13
