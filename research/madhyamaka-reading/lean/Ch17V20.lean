/- Synthetic dependencies for MMK 17.20, not an interpretation theorem. -/
namespace Madhyamaka.Ch17V20

structure Trace where
  intrinsic : Bool
  sourcePersists : Bool
  firstLink : Bool
  secondLink : Bool
  fruitSeen : Bool
  witness : Option Bool

def linked (t : Trace) : Bool := t.firstLink && t.secondLink

def display (t : Trace) : Bool × Bool := (t.sourcePersists, t.fruitSeen)

def carried : Trace := ⟨false, false, true, true, true, some true⟩
def gap : Trace := ⟨false, false, true, false, true, none⟩

theorem linked_without_intrinsic_or_persistence :
    carried.intrinsic = false ∧ carried.sourcePersists = false ∧ linked carried = true :=
  ⟨rfl, rfl, rfl⟩

theorem nonintrinsic_without_link : gap.intrinsic = false ∧ linked gap = false :=
  ⟨rfl, rfl⟩

theorem display_cannot_decide_path :
    display carried = display gap ∧ linked carried ≠ linked gap := by
  refine ⟨rfl, ?_⟩
  intro h
  cases h

theorem no_recovery_from_display : ¬ ∃ f : Bool × Bool → Bool,
    ∀ t, f (display t) = linked t := by
  rintro ⟨f, hf⟩
  exact display_cannot_decide_path.2
    ((hf carried).symm.trans ((congrArg f display_cannot_decide_path.1).trans (hf gap)))

theorem missing_witness_not_missing_path :
    ∃ t : Trace, t.witness = none ∧ linked t = true :=
  ⟨{ carried with witness := none }, rfl, rfl⟩

theorem original_presence_not_path :
    ∃ t : Trace, t.sourcePersists = true ∧ linked t = false :=
  ⟨{ gap with sourcePersists := true }, rfl, rfl⟩

#print axioms missing_witness_not_missing_path
#print axioms original_presence_not_path
#print axioms linked_without_intrinsic_or_persistence
#print axioms nonintrinsic_without_link
#print axioms display_cannot_decide_path
#print axioms no_recovery_from_display

end Madhyamaka.Ch17V20
