import Mathlib

namespace KuuOS.Madhyamaka.Ch20V23

-- Synthetic model: distinguish existing, being externally formed, and acting.
theorem unformed_cannot_act {Formed Acts : Prop}
    (needsFormed : Acts → Formed) (unformed : ¬ Formed) : ¬ Acts :=
  fun act => unformed (needsFormed act)

theorem new_self_formation_excluded {Prior SelfMakes : Prop}
    (mustActAsAlreadyFormed : SelfMakes → Prior)
    (mustBeNew : SelfMakes → ¬ Prior) : ¬ SelfMakes :=
  fun h => mustBeNew h (mustActAsAlreadyFormed h)

theorem no_effect_with_self_formation_bridge {SelfMakes MakesFruit : Prop}
    (bridge : MakesFruit → SelfMakes) (noSelf : ¬ SelfMakes) : ¬ MakesFruit :=
  fun h => noSelf (bridge h)

structure Run where
  firstPresent : Bool
  secondPresent : Bool
  externallyPaired : Bool
  ruleEnabled : Bool

def assembled (r : Run) : Bool :=
  r.firstPresent && r.secondPresent && r.externallyPaired

def emits (r : Run) : Bool := assembled r && r.ruleEnabled

def selfMakes (_ : Run) : Prop := False

def joined : Run := ⟨true, true, true, true⟩
def split : Run := ⟨true, true, false, true⟩

theorem conventional_effect_without_self_formation :
    assembled joined = true ∧ emits joined = true ∧ ¬ selfMakes joined :=
  ⟨rfl, rfl, fun h => h⟩

theorem same_inputs_different_assembly :
    joined.firstPresent = split.firstPresent ∧ joined.secondPresent = split.secondPresent ∧
    assembled joined = true ∧ assembled split = false :=
  ⟨rfl, rfl, rfl, rfl⟩

theorem role_requires_configuration (r : Run) (h : emits r = true) : assembled r = true :=
  by
    cases e : assembled r with
    | true => rfl
    | false =>
      have hh := congrArg (fun b => b && r.ruleEnabled) e
      exact Bool.noConfusion (hh.symm.trans h)

theorem assembly_does_not_enable_rule :
    assembled { joined with ruleEnabled := false } = true ∧
    emits { joined with ruleEnabled := false } = false := ⟨rfl, rfl⟩

-- In the witness, external formation at 1 precedes the fruit at 2.
theorem ordered_external_formation_witness :
    0 < (1 : Nat) ∧ 1 < (2 : Nat) ∧ assembled joined = true ∧
    emits joined = true ∧ ¬ selfMakes joined :=
  ⟨Nat.zero_lt_succ 0, Nat.succ_lt_succ (Nat.zero_lt_succ 0), rfl, rfl, fun h => h⟩

#print axioms unformed_cannot_act
#print axioms new_self_formation_excluded
#print axioms no_effect_with_self_formation_bridge
#print axioms conventional_effect_without_self_formation
#print axioms same_inputs_different_assembly
#print axioms role_requires_configuration
#print axioms assembly_does_not_enable_rule
#print axioms ordered_external_formation_witness

end KuuOS.Madhyamaka.Ch20V23
