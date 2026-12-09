/- A synthetic separation of material, realized role, and observation. -/
namespace Madhyamaka.Ch04V01

structure Snapshot where
  material : Prop
  arranged : Prop
  observed : Prop

def Cloth (s : Snapshot) : Prop := s.material ∧ s.arranged

def Constituent (s : Snapshot) : Prop := s.material ∧ Cloth s

theorem no_cloth_without_material (s : Snapshot) (h : ¬ s.material) :
    ¬ Cloth s := fun c => h c.1

theorem no_realized_role_without_whole (s : Snapshot) (h : ¬ Cloth s) :
    ¬ Constituent s := fun r => h r.2

-- This is a logical equivalence inside this model, not a causal symmetry.
theorem role_iff_whole_here (s : Snapshot) : Constituent s ↔ Cloth s :=
  ⟨fun r => r.2, fun c => ⟨c.1, c⟩⟩

def beforeWeaving : Snapshot := ⟨True, False, False⟩

def afterWeaving : Snapshot := ⟨True, True, False⟩

theorem material_can_precede_role :
    beforeWeaving.material ∧ ¬ Constituent beforeWeaving ∧
      Cloth afterWeaving ∧ Constituent afterWeaving :=
  ⟨True.intro, fun r => r.2.2, ⟨True.intro, True.intro⟩,
    ⟨True.intro, True.intro, True.intro⟩⟩

theorem no_observation_can_coexist_with_whole :
    ¬ afterWeaving.observed ∧ Cloth afterWeaving :=
  ⟨fun h => h, ⟨True.intro, True.intro⟩⟩

-- Pair-indexing prevents transferring the material role to another whole.
theorem role_requires_its_own_whole {Part Whole : Type}
    (occurs : Whole → Prop) (supports : Part → Whole → Prop)
    (p : Part) (w : Whole) (h : ¬ occurs w) :
    ¬ (supports p w ∧ occurs w) := fun r => h r.2

-- An independent history field is not recoverable from the final part relation.
structure Trace where
  partOf : Nat → Nat → Nat → Prop
  contributes : Nat → Nat → Nat → Nat → Prop

def sharedParts (material whole time : Nat) : Prop :=
  material = 0 ∧ whole = 7 ∧ time = 1

def earlyTrace : Trace :=
  ⟨sharedParts, fun material time whole later =>
    material = 0 ∧ time = 0 ∧ whole = 7 ∧ later = 1⟩

def lateTrace : Trace :=
  ⟨sharedParts, fun material time whole later =>
    material = 0 ∧ time = 1 ∧ whole = 7 ∧ later = 1⟩

theorem final_parts_do_not_determine_earlier_contribution :
    earlyTrace.partOf = lateTrace.partOf ∧ earlyTrace.partOf 0 7 1 ∧
      earlyTrace.contributes 0 0 7 1 ∧ ¬ lateTrace.contributes 0 0 7 1 :=
  ⟨rfl, ⟨rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl⟩,
    fun h => Nat.noConfusion h.2.1⟩

#print axioms no_cloth_without_material
#print axioms no_realized_role_without_whole
#print axioms role_iff_whole_here
#print axioms material_can_precede_role
#print axioms no_observation_can_coexist_with_whole
#print axioms role_requires_its_own_whole
#print axioms final_parts_do_not_determine_earlier_contribution

end Madhyamaka.Ch04V01
