import Lean

namespace Madhyamaka.Ch23V05

structure Five where
  same : Prop
  independentOther : Prop
  inside : Prop
  contains : Prop
  owns : Prop

def Five.any (f : Five) : Prop :=
  f.same ∨ f.independentOther ∨ f.inside ∨ f.contains ∨ f.owns

def Five.excluded (f : Five) : Prop :=
  ¬ f.same ∧ ¬ f.independentOther ∧ ¬ f.inside ∧ ¬ f.contains ∧ ¬ f.owns

theorem fiveExcluded (f : Five) (h : f.excluded) : ¬ f.any := by
  rcases h with ⟨h₁, h₂, h₃, h₄, h₅⟩
  intro e
  rcases e with e | e | e | e | e
  exact h₁ e
  exact h₂ e
  exact h₃ e
  exact h₄ e
  exact h₅ e

theorem establishedBlockedWithCoverage (f : Five) (established : Prop)
    (cover : established → f.any) (h : f.excluded) : ¬ established :=
  fun e => fiveExcluded f h (cover e)

theorem twoDirectionsNeedCoverage (f g : Five) (forward backward : Prop)
    (coverF : forward → f.any) (coverG : backward → g.any)
    (hf : f.excluded) (hg : g.excluded) :
    ¬ forward ∧ ¬ backward :=
  ⟨establishedBlockedWithCoverage f forward coverF hf,
   establishedBlockedWithCoverage g backward coverG hg⟩

def emptyFive : Five := ⟨False, False, False, False, False⟩

theorem noCoverageCounterexample :
    ∃ (f : Five) (relation : Prop), f.excluded ∧ relation ∧ ¬ (relation → f.any) := by
  have excluded : emptyFive.excluded := ⟨id,id,id,id,id⟩
  exact ⟨emptyFive, True, excluded, trivial,
    fun h => fiveExcluded emptyFive excluded (h trivial)⟩

theorem forwardCoverageNotBackward :
    ∃ (f g : Five) (r s : Prop), f.excluded ∧ g.excluded ∧
      (r → f.any) ∧ ¬ r ∧ s := by
  exact ⟨emptyFive, emptyFive, False, True,
    ⟨id,id,id,id,id⟩, ⟨id,id,id,id,id⟩, False.elim, id, trivial⟩

def independentOther (x y : Bool) (depends : Bool → Bool → Prop) : Prop :=
  x ≠ y ∧ ¬ depends x y ∧ ¬ depends y x

theorem differentYetDependent :
    ∃ (d : Bool → Bool → Prop) (x y : Bool),
      x ≠ y ∧ d x y ∧ d y x ∧ ¬ independentOther x y d := by
  refine ⟨fun _ _ => True, false, true, ?_, trivial, trivial, ?_⟩
  · exact fun h => Bool.noConfusion h
  · exact fun h => h.2.1 trivial

def fiveAt (contains owns : Bool → Bool → Prop)
    (depends : Bool → Bool → Prop) (x y : Bool) : Five :=
  ⟨x = y, independentOther x y depends, contains y x, contains x y, owns x y⟩

theorem reverseInterchangesContainment (c o d : Bool → Bool → Prop) (x y : Bool) :
    (fiveAt c o d x y).inside = (fiveAt c o d y x).contains ∧
    (fiveAt c o d x y).contains = (fiveAt c o d y x).inside := ⟨rfl, rfl⟩

theorem ownershipNotReciprocal :
    ∃ o : Bool → Bool → Prop, o false true ∧ ¬ o true false := by
  exact ⟨fun a b => a = false ∧ b = true, ⟨rfl,rfl⟩,
    fun h => Bool.noConfusion h.1⟩

def mutualEquations (c x y : Bool) : Prop :=
  x = (c && y) ∧ y = (c && x)

theorem noConditionUnique (x y : Bool) :
    mutualEquations false x y ↔ x = false ∧ y = false := by
  simp [mutualEquations]

theorem withConditionTwoSolutions (x y : Bool) :
    mutualEquations true x y ↔ x = y := by
  cases x <;> cases y <;> simp [mutualEquations]

theorem sameConditionNotUnique :
    mutualEquations true false false ∧ mutualEquations true true true ∧
    (false, false) ≠ (true, true) := by
  refine ⟨⟨rfl,rfl⟩, ⟨rfl,rfl⟩, ?_⟩
  intro h
  exact Bool.noConfusion (congrArg Prod.fst h)

def inconsistentCycle (x y : Bool) : Prop := x = !y ∧ y = x

theorem cycleNeedNotExist : ¬ ∃ x y, inconsistentCycle x y := by
  intro ⟨x, y, h⟩
  cases x <;> cases y <;> simp [inconsistentCycle] at h

def commonCause (c : Bool) : Bool × Bool := (c,c)
def directedCause (c : Bool) : Bool × Bool := (c,c)
def interveneCommon (c x : Bool) : Bool × Bool := (x,c)
def interveneDirected (_c x : Bool) : Bool × Bool := (x,x)

theorem sameObservationsDifferentIntervention :
    (∀ c, commonCause c = directedCause c) ∧
    interveneCommon true false ≠ interveneDirected true false := by
  refine ⟨fun _ => rfl, ?_⟩
  intro h
  exact Bool.noConfusion (congrArg Prod.snd h)

theorem concreteNoCoverage :
    ∃ (c o d : Bool → Bool → Prop) (x y : Bool),
      (fiveAt c o d x y).excluded ∧ d x y := by
  refine ⟨fun _ _ => False, fun _ _ => False, fun _ _ => True,
    false, true, ?_, trivial⟩
  exact ⟨fun h => Bool.noConfusion h, fun h => h.2.1 trivial, id, id, id⟩

theorem sameObjectTwoRoles :
    ∃ (actor patient : Unit → Prop) (x : Unit), actor x ∧ patient x := by
  exact ⟨fun _ => True, fun _ => True, (), trivial, trivial⟩

theorem relationConditionSensitive :
    (∃ x y, mutualEquations true x y ∧ x = true ∧ y = true) ∧
    ¬ (∃ x y, mutualEquations false x y ∧ x = true ∧ y = true) := by
  refine ⟨⟨true,true,⟨rfl,rfl⟩,rfl,rfl⟩, ?_⟩
  intro ⟨x,y,h,hx,_⟩
  exact Bool.noConfusion (hx.symm.trans ((noConditionUnique x y).mp h).1)

def step (c : Bool) (s : Bool × Bool) : Bool × Bool :=
  (c && s.2, c && s.1)

theorem fixedPointsDoNotGuaranteeConvergence :
    mutualEquations true true true ∧
    step true (true,false) = (false,true) ∧
    step true (false,true) = (true,false) ∧
    (true,false) ≠ (false,true) := by
  exact ⟨⟨rfl,rfl⟩,rfl,rfl,fun h => Bool.noConfusion (congrArg Prod.fst h)⟩

inductive Model where | common | forward | reverse

def obs (_m : Model) (c : Bool) : Bool × Bool := (c,c)
def doX (m : Model) (c x : Bool) : Bool × Bool :=
  match m with
  | .forward => (x,x)
  | _ => (x,c)
def doY (m : Model) (c y : Bool) : Bool × Bool :=
  match m with
  | .reverse => (y,y)
  | _ => (c,y)

def signature (m : Model) := (doX m false true, doY m false true)

theorem bilateralInterventionIdentifies :
    ∀ m n : Model, signature m = signature n → m = n := by
  intro m n h
  cases m <;> cases n <;> simp_all [signature, doX, doY]

theorem oneDirectionInsufficient :
    doX .common false true = doX .reverse false true ∧
    doY .common false true = doY .forward false true := ⟨rfl,rfl⟩

end Madhyamaka.Ch23V05

#eval Lean.versionString
#print axioms Madhyamaka.Ch23V05.fiveExcluded
#print axioms Madhyamaka.Ch23V05.establishedBlockedWithCoverage
#print axioms Madhyamaka.Ch23V05.twoDirectionsNeedCoverage
#print axioms Madhyamaka.Ch23V05.noCoverageCounterexample
#print axioms Madhyamaka.Ch23V05.forwardCoverageNotBackward
#print axioms Madhyamaka.Ch23V05.differentYetDependent
#print axioms Madhyamaka.Ch23V05.reverseInterchangesContainment
#print axioms Madhyamaka.Ch23V05.ownershipNotReciprocal
#print axioms Madhyamaka.Ch23V05.noConditionUnique
#print axioms Madhyamaka.Ch23V05.withConditionTwoSolutions
#print axioms Madhyamaka.Ch23V05.sameConditionNotUnique
#print axioms Madhyamaka.Ch23V05.cycleNeedNotExist
#print axioms Madhyamaka.Ch23V05.sameObservationsDifferentIntervention

#print axioms Madhyamaka.Ch23V05.concreteNoCoverage
#print axioms Madhyamaka.Ch23V05.sameObjectTwoRoles
#print axioms Madhyamaka.Ch23V05.relationConditionSensitive
#print axioms Madhyamaka.Ch23V05.fixedPointsDoNotGuaranteeConvergence
#print axioms Madhyamaka.Ch23V05.bilateralInterventionIdentifies
#print axioms Madhyamaka.Ch23V05.oneDirectionInsufficient
