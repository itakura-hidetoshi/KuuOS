/- Synthetic argument transport, not a formalization of the sensory mechanisms or MMK. -/
namespace Madhyamaka.Ch03V08

-- A purported autonomous witness in a target must produce one in the source.
theorem no_target_of_reflected_witness {Source Target : Type}
    (noSource : Source → False) (reflect : Target → Source) :
    Target → False :=
  fun w => noSource (reflect w)

-- Separate local support systems can use the same argument schema.
inductive Channel where
  | visual | auditory

def Support : Channel → Type
  | .visual => Bool
  | .auditory => Nat

def Valid : (c : Channel) → Support c → Prop
  | .visual, b => b = true
  | .auditory, n => n = (2 : Nat)

theorem no_event_without_local_support (c : Channel) (Event : Prop)
    (needs : Event → ∃ w : Support c, Valid c w)
    (missing : ∀ w : Support c, ¬ Valid c w) : ¬ Event := by
  intro occurs
  obtain ⟨w, valid⟩ := needs occurs
  exact missing w valid

theorem local_support_can_differ :
    Valid .visual true ∧ Valid .auditory (2 : Nat) ∧ ¬ Valid .auditory (1 : Nat) :=
  ⟨rfl, rfl, fun h => Nat.succ_ne_self 1 h.symm⟩

-- Matching labels and a forward implication do not reflect positive witnesses.
theorem forward_map_not_enough :
    Nonempty (Empty → Unit) ∧ Nonempty Unit ∧ ¬ Nonempty (Unit → Empty) := by
  refine ⟨⟨fun e => nomatch e⟩, ⟨()⟩, ?_⟩
  intro reverse
  obtain ⟨f⟩ := reverse
  exact nomatch f ()

theorem conditional_occurrence_without_autonomy
    (Occurs Autonomous : Prop) (h : Occurs) (n : ¬ Autonomous) :
    Occurs ∧ ¬ Autonomous := ⟨h, n⟩

#print axioms no_target_of_reflected_witness
#print axioms no_event_without_local_support
#print axioms local_support_can_differ
#print axioms forward_map_not_enough
#print axioms conditional_occurrence_without_autonomy

end Madhyamaka.Ch03V08
