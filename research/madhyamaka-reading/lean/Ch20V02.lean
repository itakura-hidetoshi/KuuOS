/-!
# MMK 20.2: absence in an assembly and production by a route
A synthetic separation model, not a proof of the verse or its commentaries.
-/
namespace Madhyamaka.Ch20V02

structure Case where
  inAssembly : Bool
  beforeResult : Bool
  afterResult : Bool
  compatible : Bool
  possible : Bool
  occurred : Bool

def Produces (c : Case) : Prop :=
  c.beforeResult = false ∧ c.afterResult = true ∧
  c.compatible = true ∧ c.possible = true ∧ c.occurred = true

def seed : Case := ⟨false, false, true, true, true, true⟩
def sand : Case := ⟨false, false, false, false, false, false⟩
def idle : Case := ⟨false, false, false, true, true, false⟩
def brought : Case := ⟨false, false, true, false, false, false⟩
def elsewhere : Case := ⟨false, true, true, false, false, false⟩

theorem seed_absent_yet_produced : seed.inAssembly = false ∧ Produces seed :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem no_capacity_blocks_this_route (c : Case) (h : c.compatible = false) :
    ¬ Produces c := by
  intro hp
  exact Bool.noConfusion (h.symm.trans hp.2.2.1)

theorem sand_absent_and_blocked : sand.inAssembly = false ∧ ¬ Produces sand :=
  ⟨rfl, no_capacity_blocks_this_route sand rfl⟩

theorem capacity_without_run : idle.possible = true ∧ ¬ Produces idle := by
  refine ⟨rfl, ?_⟩
  intro hp
  exact Bool.noConfusion hp.2.2.2.2

theorem appearance_without_this_production : brought.afterResult = true ∧ ¬ Produces brought :=
  ⟨rfl, no_capacity_blocks_this_route brought rfl⟩

theorem assembly_absence_not_prior_absence :
    elsewhere.inAssembly = false ∧ elsewhere.beforeResult = true := ⟨rfl, rfl⟩

theorem blocked_route_does_not_block_another :
    brought.beforeResult = seed.beforeResult ∧ brought.afterResult = seed.afterResult ∧
      ¬ Produces brought ∧ Produces seed :=
  ⟨rfl, rfl, appearance_without_this_production.2, seed_absent_yet_produced.2⟩

theorem no_absence_to_incapacity_rule :
    ¬ (∀ c : Case, c.inAssembly = false → c.compatible = false) := by
  intro h
  exact Bool.noConfusion (h seed rfl)

def compatibleOnly : Case := ⟨false, false, false, true, false, false⟩

theorem compatibility_without_possibility :
    compatibleOnly.compatible = true ∧ compatibleOnly.possible = false := ⟨rfl, rfl⟩

theorem two_branches_same_claim {P G : Prop} (cover : P ∨ ¬ P)
    (positive : P → ¬ G) (negative : ¬ P → ¬ G) : ¬ G :=
  cover.elim positive negative

#print axioms compatibility_without_possibility
#print axioms two_branches_same_claim
#print axioms seed_absent_yet_produced
#print axioms no_capacity_blocks_this_route
#print axioms sand_absent_and_blocked
#print axioms capacity_without_run
#print axioms appearance_without_this_production
#print axioms assembly_absence_not_prior_absence
#print axioms blocked_route_does_not_block_another
#print axioms no_absence_to_incapacity_rule
end Madhyamaka.Ch20V02
