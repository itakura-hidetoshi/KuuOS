import Lean
namespace Madhyamaka.Ch23V01

inductive Appraisal where
  | pleasant | unpleasant | confused | neutral

inductive Affliction where
  | greed | anger | delusion

def relevant : Appraisal → Affliction → Prop
  | .pleasant, .greed => True
  | .unpleasant, .anger => True
  | .confused, .delusion => True
  | _, _ => False

structure Context where
  sound : Bool
  appraisal : Appraisal
  conceptualization : Prop
  enabling : Prop
  reported : Prop

def arising (c : Context) (a : Affliction) : Prop :=
  c.conceptualization ∧ relevant c.appraisal a ∧ c.enabling

theorem requiresConditions (c : Context) (a : Affliction)
    (h : arising c a) : c.conceptualization ∧ relevant c.appraisal a := ⟨h.1, h.2.1⟩

def pleasant : Context := ⟨true, .pleasant, True, True, False⟩
def unpleasant : Context := ⟨true, .unpleasant, True, True, False⟩
def inhibited : Context := ⟨true, .pleasant, True, False, False⟩
def reportOnly : Context := ⟨true, .neutral, False, False, True⟩

theorem sameSoundDifferentArising :
    pleasant.sound = unpleasant.sound ∧ arising pleasant .greed ∧
      ¬ arising unpleasant .greed :=
  ⟨rfl, ⟨True.intro, True.intro, True.intro⟩, fun h => h.2.1⟩

theorem necessaryNotSufficient :
    inhibited.conceptualization ∧ relevant inhibited.appraisal .greed ∧
      ¬ arising inhibited .greed :=
  ⟨True.intro, True.intro, fun h => h.2.2⟩

theorem missingReportNotAbsence :
    ¬ pleasant.reported ∧ arising pleasant .greed :=
  ⟨fun h => h, ⟨True.intro, True.intro, True.intro⟩⟩

theorem reportNotArising :
    reportOnly.reported ∧ ¬ arising reportOnly .greed :=
  ⟨True.intro, fun h => h.1⟩

theorem observedConditionNotIndependent
    (condition outcome : Prop) (requires : outcome → condition)
    (absent : ¬ condition) : ¬ outcome :=
  fun h => absent (requires h)

end Madhyamaka.Ch23V01

#eval Lean.versionString
#print axioms Madhyamaka.Ch23V01.requiresConditions
#print axioms Madhyamaka.Ch23V01.sameSoundDifferentArising
#print axioms Madhyamaka.Ch23V01.necessaryNotSufficient
#print axioms Madhyamaka.Ch23V01.missingReportNotAbsence
#print axioms Madhyamaka.Ch23V01.reportNotArising
#print axioms Madhyamaka.Ch23V01.observedConditionNotIndependent
