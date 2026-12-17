namespace MMK17V23

inductive Status where
  | hold | reject | checked
  deriving DecidableEq

def direct (actor : Option Nat) (person : Nat) (link : Option Bool) : Status :=
  match actor, link with
  | _, some false => .reject
  | none, _ => .hold
  | some a, l => if a = person then
      match l with
      | some true => .checked
      | _ => .hold
    else .reject

theorem missing_actor_holds (p : Nat) : direct none p (some true) = .hold := rfl

theorem missing_link_holds (p : Nat) : direct (some p) p none = .hold := by
  simp [direct]

theorem false_link_rejects (a : Option Nat) (p : Nat) :
    direct a p (some false) = .reject := by
  cases a <;> rfl

theorem wrong_actor_rejects {a p : Nat} (h : a ≠ p) :
    direct (some a) p (some true) = .reject := by
  simp [direct, h]

theorem direct_with_both (p : Nat) : direct (some p) p (some true) = .checked := by
  simp [direct]

structure Scene where
  actor : Nat
  affected : Nat
  effect : Nat

def display (s : Scene) : Nat × Nat := (s.affected, s.effect)

theorem same_effect_different_direct : ∃ a b : Scene,
    display a = display b ∧ direct (some a.actor) a.affected (some true) = .checked ∧
    direct (some b.actor) b.affected (some true) = .reject := by
  exact ⟨⟨1, 1, 7⟩, ⟨2, 1, 7⟩, rfl, rfl, rfl⟩

theorem planned_not_executed : ∃ planned executed : Nat → Bool,
    planned 0 = true ∧ executed 1 = false := by
  exact ⟨fun _ => true, fun _ => false, rfl, rfl⟩

#print axioms missing_actor_holds
#print axioms missing_link_holds
#print axioms false_link_rejects
#print axioms wrong_actor_rejects
#print axioms direct_with_both
#print axioms same_effect_different_direct
#print axioms planned_not_executed

def Performed (s : Scene) (p a : Nat) : Prop := p = s.actor ∧ a = 3
def Affected (s : Scene) (p r : Nat) : Prop := p = s.affected ∧ r = s.effect
def Caused (link : Bool) (a r : Nat) : Prop := link = true ∧ a = 3 ∧ r = 7
def Attributed (s : Scene) (link : Bool) (p a r : Nat) : Prop :=
  Performed s p a ∧ Caused link a r

theorem affected_without_performing :
    ∃ s : Scene, Affected s 1 7 ∧ Attributed s true 2 3 7 ∧ ¬ Attributed s true 1 3 7 := by
  refine ⟨⟨2, 1, 7⟩, ⟨rfl, rfl⟩, ⟨⟨rfl, rfl⟩, rfl, rfl, rfl⟩, ?_⟩
  intro h
  have bad : (1 : Nat) = 2 := h.1.1
  cases bad

theorem no_record_compatible_with_performance :
    ∃ (r : Option Nat) (s : Scene), r = none ∧ Performed s 1 3 := by
  exact ⟨none, ⟨1, 1, 7⟩, rfl, rfl, rfl⟩

theorem assumed_prior_existence_not_enough :
    ∃ prior : Bool, prior = true ∧ ¬ Attributed ⟨1, 1, 7⟩ false 1 3 7 := by
  refine ⟨true, rfl, ?_⟩
  intro h
  cases h.2.1

def future (prior preparation : Bool) : Bool := prior || preparation

theorem preparation_requires_open_outcome :
    future false false ≠ future false true ∧ future true false = future true true := by
  constructor
  · intro h
    change false = true at h
    cases h
  · rfl

#print axioms affected_without_performing
#print axioms no_record_compatible_with_performance
#print axioms assumed_prior_existence_not_enough
#print axioms preparation_requires_open_outcome
end MMK17V23
