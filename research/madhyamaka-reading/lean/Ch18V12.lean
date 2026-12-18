/- Synthetic observation and dependence; not a proof of MMK 18.12. -/
namespace Madhyamaka.Ch18V12

structure Scope where
  subject : Nat
  time : Nat
  direct : Bool
  deriving DecidableEq

structure Receipt where
  scope : Scope
  present : Bool
  deriving DecidableEq

def observed (s : Scope) (r : Option Receipt) : Option Bool :=
  match r with
  | none => none
  | some e => if e.scope = s then some e.present else none

structure Trial where
  current : Bool
  usesDirect : Bool
  earlier : Bool
  practice : Bool
  alternative : Bool

def result (t : Trial) : Bool :=
  (t.current && t.usesDirect) || (t.practice && (t.earlier || t.alternative))

def baseline : Trial := ⟨false, false, true, true, false⟩
def redundant : Trial := { baseline with alternative := true }
def blank : Trial := { baseline with earlier := false }
def noEarlier (t : Trial) : Trial := { t with earlier := false }

def query : Scope := ⟨1, 3, true⟩

theorem missingNotAbsence : observed query none = none := rfl

theorem matchingAbsence : observed query (some ⟨query, false⟩) = some false := by decide

theorem wrongTimeHolds : observed query (some ⟨⟨1, 2, true⟩, false⟩) = none := by decide

theorem wrongChannelHolds : observed query (some ⟨⟨1, 3, false⟩, false⟩) = none := by decide

theorem presentAndAbsentWorldsCanBothLackReceipt :
    baseline.current = false ∧ ({ baseline with current := true } : Trial).current = true ∧
      observed query none = none := by decide

theorem sameCurrentAndResultDifferentEarlierDependence :
    baseline.current = redundant.current ∧ baseline.earlier = redundant.earlier ∧
      result baseline = true ∧ result redundant = true ∧
      result (noEarlier baseline) = false ∧ result (noEarlier redundant) = true := by decide

theorem earlierInputAloneInsufficient :
    result { baseline with practice := false } = false := by decide

theorem sameCurrentAbsenceDifferentResult :
    baseline.current = blank.current ∧ result baseline = true ∧ result blank = false := by decide

theorem presentNotUsed :
    ({ baseline with current := true } : Trial).usesDirect = false ∧
    result { baseline with current := true } = result baseline := by decide

theorem wrongSubjectHolds :
    observed query (some ⟨⟨2, 3, true⟩, false⟩) = none := by decide

-- Active paths in the stipulated toy graph; not inferred from the result.
def earlierRouteActive (t : Trial) : Bool := t.practice && t.earlier

theorem earlierRouteActiveButNotNecessary :
    earlierRouteActive redundant = true ∧ result (noEarlier redundant) = true := by decide

#print axioms earlierRouteActiveButNotNecessary
#print axioms presentNotUsed
#print axioms wrongSubjectHolds
#print axioms missingNotAbsence
#print axioms matchingAbsence
#print axioms wrongTimeHolds
#print axioms wrongChannelHolds
#print axioms presentAndAbsentWorldsCanBothLackReceipt
#print axioms sameCurrentAndResultDifferentEarlierDependence
#print axioms earlierInputAloneInsufficient
#print axioms sameCurrentAbsenceDifferentResult

end Madhyamaka.Ch18V12
