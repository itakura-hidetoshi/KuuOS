namespace Madhyamaka.Ch06V10

inductive Mode where
  | withOther
  | withoutOther

structure Context where
  together : Bool
  condition : Bool
  independent : Bool

def modeOf (c : Context) : Mode := if c.together then .withOther else .withoutOther

def Explains (c : Context) (m : Mode) : Prop :=
  modeOf c = m ∧ c.independent = true

inductive Dependent : Context → Prop where
  | established (c : Context) (h : c.condition = true) : Dependent c

def simultaneous : Context := ⟨true, true, false⟩
def nonsimultaneous : Context := ⟨false, true, false⟩
def absentSupport : Context := ⟨true, false, false⟩
def alternateDomain : Context := ⟨true, true, true⟩

theorem noIndependentExplanation (c : Context) (h : c.independent = false) (m : Mode) :
    ¬ Explains c m := by
  intro hex
  have impossible : false = true := h.symm.trans hex.2
  cases impossible

theorem simultaneousYetBothExplanationsFail :
    modeOf simultaneous = .withOther ∧ Dependent simultaneous ∧
    (¬ Explains simultaneous .withOther) ∧ (¬ Explains simultaneous .withoutOther) :=
  ⟨rfl, .established _ rfl, noIndependentExplanation _ rfl _,
    noIndependentExplanation _ rfl _⟩

theorem nonSimultaneousYetBothExplanationsFail :
    modeOf nonsimultaneous = .withoutOther ∧ Dependent nonsimultaneous ∧
    (¬ Explains nonsimultaneous .withOther) ∧ (¬ Explains nonsimultaneous .withoutOther) :=
  ⟨rfl, .established _ rfl, noIndependentExplanation _ rfl _,
    noIndependentExplanation _ rfl _⟩

theorem absentSupportFails : ¬ Dependent absentSupport := by
  intro h
  cases h with
  | established flag => cases flag

theorem sameTimingDifferentEstablishment :
    modeOf simultaneous = modeOf absentSupport ∧ Dependent simultaneous ∧ ¬ Dependent absentSupport :=
  ⟨rfl, .established _ rfl, absentSupportFails⟩

theorem transferExclusion {New Old : Mode → Prop}
    (reflect : ∀ m, New m → Old m) (oldBlocked : ∀ m, ¬ Old m) :
    ∀ m, ¬ New m :=
  fun m h => oldBlocked m (reflect m h)

theorem sameTimingDoesNotTransferExclusion :
    modeOf simultaneous = modeOf alternateDomain ∧
    Explains alternateDomain .withOther ∧ ¬ Explains simultaneous .withOther :=
  ⟨rfl, ⟨rfl, rfl⟩, noIndependentExplanation _ rfl _⟩

theorem noUnjustifiedReflection :
    ¬ (∀ m, Explains alternateDomain m → Explains simultaneous m) :=
  fun reflect => sameTimingDoesNotTransferExclusion.2.2
    (reflect .withOther sameTimingDoesNotTransferExclusion.2.1)

theorem coverageWouldBlockEstablishment {Established Together Apart : Prop}
    (covers : Established → Together ∨ Apart)
    (noTogether : ¬ Together) (noApart : ¬ Apart) : ¬ Established := by
  intro h
  cases covers h with
  | inl ht => exact noTogether ht
  | inr ha => exact noApart ha

theorem coverageFailsInModel :
    ¬ (Dependent simultaneous →
      Explains simultaneous .withOther ∨ Explains simultaneous .withoutOther) := by
  intro covers
  have bad := coverageWouldBlockEstablishment covers
    (noIndependentExplanation simultaneous rfl .withOther)
    (noIndependentExplanation simultaneous rfl .withoutOther)
  exact bad (.established _ rfl)

end Madhyamaka.Ch06V10

#print axioms Madhyamaka.Ch06V10.noIndependentExplanation
#print axioms Madhyamaka.Ch06V10.simultaneousYetBothExplanationsFail
#print axioms Madhyamaka.Ch06V10.nonSimultaneousYetBothExplanationsFail
#print axioms Madhyamaka.Ch06V10.absentSupportFails
#print axioms Madhyamaka.Ch06V10.sameTimingDifferentEstablishment
#print axioms Madhyamaka.Ch06V10.transferExclusion
#print axioms Madhyamaka.Ch06V10.sameTimingDoesNotTransferExclusion
#print axioms Madhyamaka.Ch06V10.noUnjustifiedReflection
#print axioms Madhyamaka.Ch06V10.coverageWouldBlockEstablishment
#print axioms Madhyamaka.Ch06V10.coverageFailsInModel
