namespace KuuMadhyamaka.Ch22V06

structure Trace where
  priorBearer : Bool
  bearerAtEvent : Bool
  supportAtEvent : Bool
  priorRole : Bool
  act : Bool
  roleAtEvent : Bool
  priorRoleSeen : Option Bool
  receipt : Bool := true

def RequiresPrior (claim : Trace → Prop) : Prop :=
  ∀ t, claim t → t.priorRole = true

theorem noClaimWithoutPrior (claim : Trace → Prop)
    (bridge : RequiresPrior claim) (t : Trace) (h : t.priorRole = false) : ¬ claim t := by
  intro a
  have e := bridge t a
  rw [h] at e
  cases e

def appointment : Trace := ⟨true, true, true, false, true, true, none, true⟩
def atEventOnly : Trace := ⟨false, true, true, false, true, true, none, true⟩
def noAppointment : Trace := { appointment with act := false, roleAtEvent := false }
def alreadyEligible : Trace := { appointment with priorRole := true }

theorem newRole : appointment.priorBearer = true ∧ appointment.priorRole = false ∧
    appointment.act = true ∧ appointment.roleAtEvent = true := by decide

theorem conditionNotMissing : atEventOnly.priorBearer = false ∧
    atEventOnly.bearerAtEvent = true ∧ atEventOnly.supportAtEvent = true := by decide

theorem supportNotSufficient : noAppointment.supportAtEvent = true ∧
    noAppointment.roleAtEvent = false := by decide

theorem observedActNoBridge : ¬ RequiresPrior (fun t => t.act = true) := by
  intro h
  have e : false = true := h appointment rfl
  cases e

theorem missingObservationNotNegation : alreadyEligible.priorRoleSeen = none ∧
    alreadyEligible.priorRole = true := by decide

abbrev Scoped := Nat → Nat → Nat → Nat → Prop

def PriorAt (q : Scoped) (x b c t : Nat) : Prop :=
  ∃ s, s < t ∧ q x b c s

theorem noScopedAcquisition (a q : Scoped)
    (bridge : ∀ x b c t, a x b c t → PriorAt q x b c t)
    (x b c t : Nat) (absent : ¬ PriorAt q x b c t) : ¬ a x b c t :=
  fun h => absent (bridge x b c t h)

def qualification : Scoped := fun x b c t => x = 2 ∧ b = 3 ∧ c = 4 ∧ t = 1

theorem sameScopeHasEarlierWitness : PriorAt qualification 2 3 4 2 :=
  ⟨1, by decide, rfl, rfl, rfl, rfl⟩

theorem otherContextDoesNotTransfer : ¬ PriorAt qualification 2 3 5 2 := by
  intro h
  obtain ⟨_, _, _, _, hc, _⟩ := h
  cases hc

theorem simultaneousIsNotEarlier : ¬ PriorAt qualification 2 3 4 1 := by
  intro h
  obtain ⟨s, hlt, _, _, _, ht⟩ := h
  exact Nat.lt_irrefl 1 (ht ▸ hlt)

theorem receiptNotEffect : noAppointment.receipt = true ∧ noAppointment.act = false := by decide

#print axioms noScopedAcquisition
#print axioms sameScopeHasEarlierWitness
#print axioms otherContextDoesNotTransfer
#print axioms simultaneousIsNotEarlier
#print axioms receiptNotEffect
#print axioms noClaimWithoutPrior
#print axioms newRole
#print axioms conditionNotMissing
#print axioms supportNotSufficient
#print axioms observedActNoBridge
#print axioms missingObservationNotNegation

end KuuMadhyamaka.Ch22V06
