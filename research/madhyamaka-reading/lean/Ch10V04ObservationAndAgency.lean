/- Synthetic observational limits for MMK 10.4; not a proof of the text. -/
namespace Ch10V04

structure View where
  burning : Bool
  calledFuel : Bool
  assigned : Option Bool

def report (v : View) : Bool × Bool := (v.burning, v.calledFuel)

theorem sameReportDifferentAgent :
    ∃ a b : View, report a = report b ∧ a.assigned ≠ b.assigned :=
  ⟨⟨true, true, some false⟩, ⟨true, true, some true⟩, rfl, (by decide)⟩

theorem sameReportNoAssignedAgent :
    ∃ a b : View, report a = report b ∧ a.assigned = some true ∧ b.assigned = none :=
  ⟨⟨true, true, some true⟩, ⟨true, true, none⟩, rfl, rfl, rfl⟩

theorem labelNeedNotTrackCapacity :
    ∃ (label capacity : Bool), label = false ∧ capacity = true :=
  ⟨false, true, rfl, rfl⟩

theorem identifyWithBridge {A : Type} (agency support : A → Prop)
    (bridge : ∀ a, agency a → support a)
    (found : ∃ a, agency a)
    (uniqueSupport : ∀ a b, support a → support b → a = b) :
    ∃ a, agency a ∧ ∀ b, agency b → b = a := by
  obtain ⟨a, ha⟩ := found
  exact ⟨a, ha, fun b hb => uniqueSupport b a (bridge b hb) (bridge a ha)⟩

theorem unobservedWithoutCoverage :
    ∃ (seen present : Unit → Prop), (∀ x, ¬ seen x) ∧ (∃ x, present x) :=
  ⟨(fun _ => False), (fun _ => True), (fun _ h => h), ⟨(), True.intro⟩⟩

theorem absentWithCoverage {A : Type} (seen present : A → Prop)
    (cover : ∀ a, present a → seen a) (empty : ∀ a, ¬ seen a) :
    ¬ ∃ a, present a := by
  intro h
  obtain ⟨a, ha⟩ := h
  exact empty a (cover a ha)

end Ch10V04

#print axioms Ch10V04.sameReportDifferentAgent
#print axioms Ch10V04.sameReportNoAssignedAgent
#print axioms Ch10V04.labelNeedNotTrackCapacity
#print axioms Ch10V04.identifyWithBridge
#print axioms Ch10V04.unobservedWithoutCoverage
#print axioms Ch10V04.absentWithCoverage
