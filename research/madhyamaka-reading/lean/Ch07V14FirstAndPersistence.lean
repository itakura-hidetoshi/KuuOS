/- A synthetic boundary model, not a proof of MMK 7.13. -/
namespace Ch07V14

inductive Key where
  | episode (label attempt : Nat)
  deriving DecidableEq

def label : Key → Nat
  | .episode n _ => n

def First (before after : Key → Bool) (target : Key) : Prop :=
  before target = false ∧ after target = true

def Persists (before after : Key → Bool) (target : Key) : Prop :=
  before target = true ∧ after target = true

def PriorSubject (before : Key → Bool) (actor : Key) : Prop :=
  before actor = true

theorem first_lacks_prior_subject {before after target}
    (h : First before after target) : ¬ PriorSubject before target := by
  intro p
  have bad : (false : Bool) = true := h.1.symm.trans p
  cases bad

theorem prior_subject_of_first_is_distinct {before after actor target}
    (h : First before after target) (p : PriorSubject before actor) :
    actor ≠ target := by
  intro same
  subst actor
  exact first_lacks_prior_subject h p

theorem persistence_is_not_first {before after target}
    (h : Persists before after target) : ¬ First before after target := by
  intro f
  exact first_lacks_prior_subject f h.1

def A : Key := .episode 0 0
def B : Key := .episode 0 1

def initial (_ : Key) : Bool := false
def afterA (k : Key) : Bool := decide (k = A)
def afterBoth (_ : Key) : Bool := true

theorem distinct_episode_same_label : A ≠ B ∧ label A = label B := by
  constructor
  · intro h
    cases h
  · rfl

theorem first_in_two_episodes : First initial afterA A ∧ First afterA afterBoth B := by
  exact ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

theorem same_label_distinct_subject_is_consistent :
    PriorSubject afterA A ∧ First afterA afterBoth B ∧ label A = label B := by
  exact ⟨rfl, ⟨rfl, rfl⟩, rfl⟩

theorem maintenance_and_new_episode_coexist :
    Persists afterA afterBoth A ∧ First afterA afterBoth B := by
  exact ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

def observed (_ : Key) : Option Bool := none

theorem missing_reading_does_not_determine_prior :
    observed A = none ∧ initial A = false ∧ afterA A = true := by
  exact ⟨rfl, rfl, rfl⟩

#print axioms first_lacks_prior_subject
#print axioms prior_subject_of_first_is_distinct
#print axioms persistence_is_not_first
#print axioms distinct_episode_same_label
#print axioms first_in_two_episodes
#print axioms same_label_distinct_subject_is_consistent
#print axioms maintenance_and_new_episode_coexist
#print axioms missing_reading_does_not_determine_prior
end Ch07V14
