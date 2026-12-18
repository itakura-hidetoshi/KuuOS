/- MMK 18.10: stipulated generation rules, not a theory of causation. -/
namespace MMK.Ch18V10

structure Inputs where
  original : Bool
  alternate : Bool
  support : Bool
  deriving DecidableEq

inductive Route where
  | original | alternate
  deriving DecidableEq

def enabled (x : Inputs) : Route → Bool
  | .original => x.original && x.support
  | .alternate => x.alternate && x.support

def effect (x : Inputs) : Bool := enabled x .original || enabled x .alternate

theorem missing_original_blocks_specified_route (a c : Bool) :
    enabled ⟨false, a, c⟩ .original = false := rfl

theorem original_alone_is_insufficient (a : Bool) :
    enabled ⟨true, a, false⟩ .original = false := rfl

theorem alternate_can_produce_effect_without_original :
    enabled ⟨false, true, true⟩ .original = false ∧
    effect ⟨false, true, true⟩ = true := ⟨rfl, rfl⟩

theorem same_effect_distinct_routes :
    effect ⟨true, false, true⟩ = effect ⟨false, true, true⟩ ∧
    enabled ⟨true, false, true⟩ .original ≠ enabled ⟨false, true, true⟩ .original :=
  ⟨rfl, by decide⟩

structure Transition where
  sourceId : Nat
  targetId : Nat
  sourceStillPresent : Bool
  inputs : Inputs

def exampleMove : Transition := ⟨1, 2, false, ⟨true, false, true⟩⟩

theorem distinct_ids_compatible_with_dependence :
    exampleMove.sourceId ≠ exampleMove.targetId ∧
    enabled exampleMove.inputs .original = true ∧
    enabled { exampleMove.inputs with original := false } .original = false :=
  ⟨by decide, rfl, rfl⟩

theorem no_persistence_with_effect :
    exampleMove.sourceStillPresent = false ∧ effect exampleMove.inputs = true := ⟨rfl, rfl⟩

#print axioms missing_original_blocks_specified_route
#print axioms original_alone_is_insufficient
#print axioms alternate_can_produce_effect_without_original
#print axioms same_effect_distinct_routes
#print axioms distinct_ids_compatible_with_dependence
#print axioms no_persistence_with_effect

/- Retained lineage is separate from survival of the source and result. -/
structure Audit where
  oldExists : Bool
  resultExists : Bool
  edgeRecorded : Bool

def traceRetained (x : Audit) : Bool := x.resultExists && x.edgeRecorded

theorem source_absent_lineage_retained :
    traceRetained ⟨false, true, true⟩ = true := rfl

theorem source_absent_lineage_not_retained :
    traceRetained ⟨false, true, false⟩ = false := rfl

#print axioms source_absent_lineage_retained
#print axioms source_absent_lineage_not_retained
end MMK.Ch18V10
