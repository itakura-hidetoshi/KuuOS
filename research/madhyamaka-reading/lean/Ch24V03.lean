import Lean
namespace Madhyamaka.Ch24V03
-- Four abstract goal labels, not a definition of the Buddhist four fruits.
inductive Fruit where
  | one | two | three | four
  deriving DecidableEq, Repr
def Absent {A : Type} (p : A → Prop) : Prop := ∀ a, ¬ p a
def Requires (practice available : Fruit → Prop) : Prop :=
  ∀ f, available f → practice f
def RolesRequire {P : Type} (available : Fruit → Prop)
    (path attained : P → Fruit → Prop) : Prop :=
  ∀ p f, (path p f ∨ attained p f) → available f
theorem no_practice_no_goal {p a : Fruit → Prop} (h : Requires p a)
    (n : Absent p) : Absent a := fun f k => n f (h f k)
theorem no_goal_no_roles {P : Type} {a : Fruit → Prop} {p t : P → Fruit → Prop}
    (h : RolesRequire a p t) (n : Absent a) :
    (∀ x f, ¬ p x f) ∧ (∀ x f, ¬ t x f) :=
  ⟨fun x f k => n f (h x f (Or.inl k)),fun x f k => n f (h x f (Or.inr k))⟩
theorem chain {P : Type} {p a : Fruit → Prop} {path attained : P → Fruit → Prop}
    (h : Requires p a) (k : RolesRequire a path attained) (n : Absent p) :
    (∀ x f, ¬ path x f) ∧ (∀ x f, ¬ attained x f) :=
  no_goal_no_roles k (no_practice_no_goal h n)
theorem bridge_not_automatic :
    ¬ ∀ p a : Fruit → Prop, Absent p → Absent a := by
  intro h
  exact h (fun _ => False) (fun _ => True) (fun _ f => f) .one True.intro
theorem lack_goal_not_lack_practice :
    ¬ ∀ p a : Fruit → Prop, Requires p a → Absent a → Absent p := by
  intro h
  exact h (fun _ => True) (fun _ => False) (fun _ f => False.elim f)
    (fun _ f => f) .one True.intro
theorem availability_not_attainment :
    ¬ ∀ a : Fruit → Prop, ∀ p t : Unit → Fruit → Prop,
      RolesRequire a p t → a .one → ∃ x, t x .one := by
  intro h
  obtain ⟨_,k⟩ := h (fun _ => True) (fun _ _ => False) (fun _ _ => False)
      (fun _ _ _ => True.intro) True.intro
  exact k
theorem no_actual_attainment_not_no_goal :
    ¬ ∀ a : Fruit → Prop, ∀ p t : Unit → Fruit → Prop,
      RolesRequire a p t → (∀ x f, ¬ t x f) → Absent a := by
  intro h
  exact h (fun _ => True) (fun _ _ => False) (fun _ _ => False)
    (fun _ _ _ => True.intro) (fun _ _ k => k) .one True.intro
theorem path_not_attainment :
    ∃ a : Fruit → Prop, ∃ p t : Unit → Fruit → Prop,
      RolesRequire a p t ∧ p () .one ∧ ¬ t () .one := by
  exact ⟨fun _ => True,fun _ _ => True,fun _ _ => False,
    fun _ _ _ => True.intro,True.intro,fun h => h⟩
-- Context and persons are separate indices; roles do not identify persons.
def Contextual {W P : Type} (a : W → Fruit → Prop)
    (path attained : W → P → Fruit → Prop) : Prop :=
  ∀ w, RolesRequire (a w) (path w) (attained w)
theorem local_no_roles {W P : Type} {a : W → Fruit → Prop}
    {p t : W → P → Fruit → Prop} (h : Contextual a p t) (w : W)
    (n : Absent (a w)) : (∀ x f, ¬ p w x f) ∧ (∀ x f, ¬ t w x f) :=
  no_goal_no_roles (h w) n
def byWorld (w : Bool) (_ : Fruit) : Prop := w = true
def byWorldPerson (w : Bool) (_ : Unit) (_ : Fruit) : Prop := w = true
theorem context_bridge : Contextual byWorld byWorldPerson byWorldPerson :=
  fun _ _ _ h => h.elim id id
theorem local_absence_not_global : Absent (byWorld false) ∧ byWorld true .one :=
  ⟨fun _ h => Bool.noConfusion h,rfl⟩
inductive Kind where
  | towards | established
  deriving DecidableEq, Repr
abbrev Role := Fruit × Kind
def eight : List Role :=
  [(.one,.towards),(.one,.established),(.two,.towards),(.two,.established),
   (.three,.towards),(.three,.established),(.four,.towards),(.four,.established)]
theorem eight_labels : eight.length = 8 := rfl
theorem different_roles : (Fruit.one,Kind.towards) ≠ (Fruit.one,Kind.established) := by decide
def assigned (r : Role) (x : Unit) : Prop := r ∈ eight ∧ x = ()
theorem one_person_two_roles :
    assigned (.one,.towards) () ∧ assigned (.two,.established) () := by
  simp [assigned,eight]
theorem all_role_labels_one_person :
    ∀ r ∈ eight, ∃ x : Unit, assigned r x := fun _r h => ⟨(),h,rfl⟩
theorem no_distinct_persons : ¬ ∃ x y : Unit, x ≠ y := by
  rintro ⟨x,y,h⟩; cases x; cases y; exact h rfl
-- A graph of possible trajectories, separate from a person's actual history.
inductive Node where
  | initial | left | right | goal
  deriving DecidableEq, Repr
def start (chooseRight : Bool) : Node := if chooseRight then .right else .left
def finish (ready : Bool) (n : Node) : Node :=
  if ready then (match n with | .left | .right => .goal | _ => n) else n
def trace (b ready : Bool) : List Node := [.initial,start b,finish ready (start b)]
def out (b ready : Bool) : Node := finish ready (start b)
def Possible : Prop := ∃ b ready, out b ready = .goal
theorem goal_possible : Possible := ⟨false,true,rfl⟩
theorem possible_not_actual : Possible ∧ out false false ≠ .goal := ⟨goal_possible,by decide⟩
theorem distinct_paths : start false ≠ start true := by decide
theorem paths_same_goal : out false true = out true true := rfl
theorem histories_distinct : trace false true ≠ trace true true := by decide
theorem outcome_no_history_decoder :
    ¬ ∃ d : Node → List Node, ∀ b ready, d (out b ready) = trace b ready := by
  rintro ⟨d,h⟩
  exact histories_distinct ((h false true).symm.trans (h true true))
theorem actual_requires_ready (b ready : Bool) : out b ready = .goal → ready = true := by
  cases b <;> cases ready <;> simp [out,finish,start]
theorem ready_sufficient_here (b : Bool) : out b true = .goal := by cases b <;> rfl
theorem false_not_goal (b : Bool) : out b false ≠ .goal := by cases b <;> decide
def hasPrior (h : List Node) : Prop := Node.left ∈ h ∨ Node.right ∈ h
theorem actual_history_prior (b r : Bool) : hasPrior (trace b r) := by
  cases b <;> cases r <;> simp [hasPrior,trace,start,finish]
def historicalPractice (t : Nat) : Bool := decide (t = 1)
def stateAt (t : Nat) : Node := if t = 0 then .initial else if t = 1 then .left else .goal
theorem current_goal_no_current_practice :
    stateAt 2 = .goal ∧ historicalPractice 2 = false := ⟨rfl,rfl⟩
theorem past_practice_witness : ∃ t < 2, historicalPractice t = true := ⟨1,by decide,rfl⟩
theorem past_state_link : finish (historicalPractice 1) (stateAt 1) = stateAt 2 := rfl
def view (seen : Bool) (n : Node) : Option Node := if seen then some n else none
theorem missing_not_verified_initial (n : Node) : view false n ≠ some .initial := by simp [view]
theorem missing_not_verified_goal (n : Node) : view false n ≠ some .goal := by simp [view]
theorem missing_ambiguous : view false .goal = view false .initial := rfl
theorem no_missing_decoder :
    ¬ ∃ d : Option Node → Node, ∀ n, d (view false n) = n := by
  rintro ⟨d,h⟩
  have e : Node.goal = Node.initial := (h .goal).symm.trans (h .initial)
  cases e
theorem visible_goal (n : Node) : view true n = some .goal ↔ n = .goal := by simp [view]
def certified (seen : Bool) (n : Node) (receipt : Bool) : Prop :=
  view seen n = some .goal ∧ receipt = true
theorem certification_needs_observation (n : Node) (r : Bool) : ¬ certified false n r := by
  simp [certified,view]
theorem certification_needs_receipt (n : Node) (s : Bool) : ¬ certified s n false := by
  simp [certified]
theorem attained_not_certified : out false true = .goal ∧ ¬ certified true (out false true) false :=
  ⟨rfl,certification_needs_receipt _ _⟩
theorem certified_implies_goal (n : Node) (s r : Bool) (h : certified s n r) :
    n = .goal := by cases s <;> simp [certified,view] at h <;> exact h.1
theorem eight_distinct_labels : eight.Nodup := by decide
theorem no_roles_not_no_person :
    (∀ (_ : Unit) (_ : Fruit), ¬ False) ∧ Nonempty Unit :=
  ⟨fun _ _ h => h,⟨()⟩⟩
theorem no_current_practice_not_no_past :
    historicalPractice 2 = false ∧ (∃ t < 2, historicalPractice t = true) :=
  ⟨rfl,past_practice_witness⟩
end Madhyamaka.Ch24V03
#eval Lean.versionString
#print axioms Madhyamaka.Ch24V03.no_practice_no_goal
#print axioms Madhyamaka.Ch24V03.no_goal_no_roles
#print axioms Madhyamaka.Ch24V03.chain
#print axioms Madhyamaka.Ch24V03.bridge_not_automatic
#print axioms Madhyamaka.Ch24V03.lack_goal_not_lack_practice
#print axioms Madhyamaka.Ch24V03.availability_not_attainment
#print axioms Madhyamaka.Ch24V03.no_actual_attainment_not_no_goal
#print axioms Madhyamaka.Ch24V03.path_not_attainment
#print axioms Madhyamaka.Ch24V03.local_no_roles
#print axioms Madhyamaka.Ch24V03.context_bridge
#print axioms Madhyamaka.Ch24V03.local_absence_not_global
#print axioms Madhyamaka.Ch24V03.eight_labels
#print axioms Madhyamaka.Ch24V03.different_roles
#print axioms Madhyamaka.Ch24V03.one_person_two_roles
#print axioms Madhyamaka.Ch24V03.all_role_labels_one_person
#print axioms Madhyamaka.Ch24V03.no_distinct_persons
#print axioms Madhyamaka.Ch24V03.goal_possible
#print axioms Madhyamaka.Ch24V03.possible_not_actual
#print axioms Madhyamaka.Ch24V03.distinct_paths
#print axioms Madhyamaka.Ch24V03.paths_same_goal
#print axioms Madhyamaka.Ch24V03.histories_distinct
#print axioms Madhyamaka.Ch24V03.outcome_no_history_decoder
#print axioms Madhyamaka.Ch24V03.actual_requires_ready
#print axioms Madhyamaka.Ch24V03.ready_sufficient_here
#print axioms Madhyamaka.Ch24V03.false_not_goal
#print axioms Madhyamaka.Ch24V03.actual_history_prior
#print axioms Madhyamaka.Ch24V03.current_goal_no_current_practice
#print axioms Madhyamaka.Ch24V03.missing_not_verified_initial
#print axioms Madhyamaka.Ch24V03.missing_not_verified_goal
#print axioms Madhyamaka.Ch24V03.missing_ambiguous
#print axioms Madhyamaka.Ch24V03.no_missing_decoder
#print axioms Madhyamaka.Ch24V03.visible_goal
#print axioms Madhyamaka.Ch24V03.certification_needs_observation
#print axioms Madhyamaka.Ch24V03.certification_needs_receipt
#print axioms Madhyamaka.Ch24V03.attained_not_certified
#print axioms Madhyamaka.Ch24V03.certified_implies_goal

#print axioms Madhyamaka.Ch24V03.past_practice_witness
#print axioms Madhyamaka.Ch24V03.past_state_link
#print axioms Madhyamaka.Ch24V03.eight_distinct_labels
#print axioms Madhyamaka.Ch24V03.no_roles_not_no_person
#print axioms Madhyamaka.Ch24V03.no_current_practice_not_no_past
