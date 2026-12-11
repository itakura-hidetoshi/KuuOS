import Mathlib

/-! Synthetic scoped dependence and missing logs. Not a proof of MMK 7.29. -/
namespace Madhyamaka.Ch07V30

def RequiresStart {α : Type} (Start End : α → Prop) : Prop :=
  ∀ x, End x → Start x

theorem no_end_of_no_start {α : Type} {Start End : α → Prop}
    (requires : RequiresStart Start End) (x : α) (absent : ¬ Start x) :
    ¬ End x := fun finish => absent (requires x finish)

theorem scoped_absence_transfers {α : Type} {scope Start End : α → Prop}
    (requires : ∀ x, scope x → End x → Start x)
    (absent : ∀ x, scope x → ¬ Start x) : ∀ x, scope x → ¬ End x :=
  fun x hx finish => absent x hx (requires x hx finish)

theorem bridge_cannot_be_omitted :
    (¬ (fun _ : Unit => False) ()) ∧ (fun _ : Unit => True) () ∧
    ¬ RequiresStart (fun _ : Unit => False) (fun _ => True) :=
  ⟨id, trivial, fun h => h () trivial⟩

theorem start_does_not_force_end :
    RequiresStart (fun _ : Unit => True) (fun _ => False) ∧
    (fun _ : Unit => True) () ∧ ¬ (fun _ : Unit => False) () :=
  ⟨fun _ _ => trivial, trivial, id⟩

def observedStart (logAvailable : Bool) (Start : Unit → Prop) : Prop :=
  logAvailable = true ∧ Start ()

theorem missing_start_log_with_real_end :
    RequiresStart (fun _ : Unit => True) (fun _ => True) ∧
    ¬ observedStart false (fun _ => True) ∧ (fun _ : Unit => True) () :=
  ⟨fun _ _ => trivial, fun h => Bool.noConfusion h.1, trivial⟩

#print axioms no_end_of_no_start
#print axioms scoped_absence_transfers
#print axioms bridge_cannot_be_omitted
#print axioms start_does_not_force_end
#print axioms missing_start_log_with_real_end

end Madhyamaka.Ch07V30
