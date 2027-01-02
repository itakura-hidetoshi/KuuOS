import Lean

namespace Madhyamaka.Ch27V30

/-! An explicit model of removing an immunity-to-revision flag.
The flags are not authenticated evidence, actual permission, or Buddhist liberation. -/
structure State where
  claim : Option Bool
  locked : Bool
  archive : List Bool
  permitted : Bool
  deriving DecidableEq

structure Input where
  report : Option Bool
  separate : Bool
  inScope : Bool
  deriving DecidableEq

def qualified (i : Input) : Option Bool :=
  if i.separate && i.inScope then i.report else none

def release (s : State) : State := {s with locked := false}
def freeze (s : State) : State := {s with locked := true}
def erase (s : State) : State := {s with claim := none, archive := []}

def revise (s : State) (i : Input) : State :=
  if s.locked then s else
    match qualified i with
    | none => s
    | some v => {s with claim := some v}

def candidate (s : State) (i : Input) : Option Bool :=
  match qualified i with
  | none => none
  | some v => if s.claim = some v ∧ s.permitted = true then some v else none

def provenance (s : State) : State × State := (s, release s)

theorem release_unlocked (s : State) : (release s).locked = false := rfl
theorem release_claim (s : State) : (release s).claim = s.claim := rfl
theorem release_archive (s : State) : (release s).archive = s.archive := rfl
theorem release_permission (s : State) : (release s).permitted = s.permitted := rfl
theorem release_idem (s : State) : release (release s) = release s := rfl
theorem freeze_release (s : State) : freeze (release s) = freeze s := rfl
theorem release_freeze (s : State) : release (freeze s) = release s := rfl
theorem release_not_injective :
    ∃ a b : State, a ≠ b ∧ release a = release b := by
  refine ⟨⟨some true,true,[true],false⟩,⟨some true,false,[true],false⟩,?_,rfl⟩
  intro h
  exact Bool.noConfusion (congrArg State.locked h)

theorem no_release_left_inverse : ¬ ∃ f : State → State, ∀ s, f (release s) = s := by
  rintro ⟨f,hf⟩
  obtain ⟨a,b,hab,hr⟩ := release_not_injective
  exact hab ((hf a).symm.trans ((congrArg f hr).trans (hf b)))

theorem provenance_left_inverse (s : State) : (provenance s).1 = s := rfl
theorem provenance_injective (a b : State) (h : provenance a = provenance b) : a = b :=
  congrArg Prod.fst h

theorem release_not_erase :
    ∃ s, release s ≠ erase s ∧ (release s).archive ≠ [] := by
  refine ⟨⟨some true,true,[true],false⟩,?_,?_⟩
  · intro h
    have ha := congrArg State.archive h
    change ([true] : List Bool) = [] at ha
    contradiction
  · intro h
    change ([true] : List Bool) = [] at h
    contradiction

theorem qualified_none (i : Input) (h : i.report = none) : qualified i = none := by
  simp [qualified,h]
theorem qualified_no_separate (i : Input) (h : i.separate = false) : qualified i = none := by
  simp [qualified,h]
theorem qualified_outside_scope (i : Input) (h : i.inScope = false) : qualified i = none := by
  simp [qualified,h]
theorem qualified_some (i : Input) (v : Bool) :
    qualified i = some v ↔ i.report = some v ∧ i.separate = true ∧ i.inScope = true := by
  cases i with
  | mk report separate inScope =>
    cases separate <;> cases inScope <;> simp [qualified]

theorem locked_no_revision (s : State) (i : Input) (h : s.locked = true) :
    revise s i = s := by simp [revise,h]

theorem unqualified_no_revision (s : State) (i : Input) (h : qualified i = none) :
    revise s i = s := by simp [revise,h]

theorem revision_lock (s : State) (i : Input) :
    (revise s i).locked = s.locked := by
  unfold revise
  split
  · rfl
  · cases qualified i <;> rfl

theorem revision_archive (s : State) (i : Input) :
    (revise s i).archive = s.archive := by
  unfold revise
  split
  · rfl
  · cases qualified i <;> rfl

theorem revision_permission (s : State) (i : Input) :
    (revise s i).permitted = s.permitted := by
  unfold revise
  split
  · rfl
  · cases qualified i <;> rfl

theorem unlocked_qualified_claim (s : State) (i : Input) (v : Bool)
    (hl : s.locked = false) (hi : qualified i = some v) :
    (revise s i).claim = some v := by simp [revise,hl,hi]

theorem release_then_qualified (s : State) (i : Input) (v : Bool)
    (hi : qualified i = some v) : (revise (release s) i).claim = some v :=
  unlocked_qualified_claim _ _ _ (release_unlocked s) hi

theorem release_no_information (s : State) (i : Input) (h : qualified i = none) :
    (revise (release s) i).claim = s.claim := by rw [unqualified_no_revision _ _ h]; rfl

theorem release_then_revision_correct_given_exact (s : State) (i : Input) (truth : Bool)
    (h : qualified i = some truth) :
    (revise (release s) i).claim = some truth :=
  release_then_qualified _ _ _ h

theorem release_alone_not_truth :
    ∃ s : State, (release s).claim = some false := ⟨⟨some false,true,[],false⟩,rfl⟩

theorem qualify_not_truth :
    ∃ i : Input, qualified i = some false := ⟨⟨some false,true,true⟩,rfl⟩

theorem release_then_bad_report_can_err :
    ∃ s i, s.claim = some true ∧ (revise (release s) i).claim = some false :=
  ⟨⟨some true,true,[true],true⟩,⟨some false,true,true⟩,rfl,rfl⟩

theorem revise_release_order_matters :
    ∃ s i, revise (release s) i ≠ release (revise s i) := by
  refine ⟨⟨some false,true,[false],true⟩,⟨some true,true,true⟩,?_⟩
  intro h
  have hc := congrArg State.claim h
  change (some true : Option Bool) = some false at hc
  exact Bool.noConfusion (Option.some.inj hc)

theorem relock_blocks_repair (s : State) (i : Input) :
    revise (freeze (release s)) i = freeze (release s) :=
  locked_no_revision _ _ rfl

theorem revision_idem (s : State) (i : Input) :
    revise (revise s i) i = revise s i := by
  unfold revise
  split <;> rename_i h
  · simp
  · cases qualified i <;> simp [h]

theorem candidate_iff (s : State) (i : Input) (v : Bool) :
    candidate s i = some v ↔
      qualified i = some v ∧ s.claim = some v ∧ s.permitted = true := by
  unfold candidate
  cases qualified i with
  | none => simp
  | some w =>
    change (if s.claim = some w ∧ s.permitted = true then some w else none) = some v ↔
      some w = some v ∧ s.claim = some v ∧ s.permitted = true
    by_cases hp : s.claim = some w ∧ s.permitted = true
    · rw [if_pos hp]
      constructor
      · intro he
        have hw : w = v := Option.some.inj he
        subst v
        exact ⟨rfl,hp.1,hp.2⟩
      · rintro ⟨he,_,_⟩
        exact he
    · rw [if_neg hp]
      constructor
      · intro he
        contradiction
      · rintro ⟨he,hc,hp2⟩
        have hw : w = v := Option.some.inj he
        subst v
        exact False.elim (hp ⟨hc,hp2⟩)

theorem candidate_requires_current (s : State) (i : Input) (v : Bool)
    (h : candidate s i = some v) : qualified i = some v :=
  ((candidate_iff s i v).mp h).1

theorem candidate_requires_permission (s : State) (i : Input) (v : Bool)
    (h : candidate s i = some v) : s.permitted = true :=
  ((candidate_iff s i v).mp h).2.2

theorem candidate_hold_unqualified (s : State) (i : Input) (h : qualified i = none) :
    candidate s i = none := by simp [candidate,h]

theorem candidate_hold_denied (s : State) (i : Input) (h : s.permitted = false) :
    candidate s i = none := by
  unfold candidate
  cases qualified i <;> simp [h]

theorem candidate_after_release_revision (s : State) (i : Input) (v : Bool)
    (he : qualified i = some v) (hp : s.permitted = true) :
    candidate (revise (release s) i) i = some v := by
  apply (candidate_iff _ _ _).mpr
  exact ⟨he,release_then_qualified _ _ _ he,
    (revision_permission _ _).trans ((release_permission s).trans hp)⟩

theorem release_no_new_permission (s : State) (i : Input) (h : s.permitted = false) :
    candidate (revise (release s) i) i = none := by
  apply candidate_hold_denied
  rw [revision_permission,release_permission,h]

theorem locked_but_agreeing_candidate :
    ∃ s i, s.locked = true ∧ candidate s i = some true :=
  ⟨⟨some true,true,[true],true⟩,⟨some true,true,true⟩,rfl,rfl⟩

theorem unlocked_but_missing_hold :
    ∃ s i, s.locked = false ∧ candidate s i = none :=
  ⟨⟨some true,false,[true],true⟩,⟨none,true,true⟩,rfl,rfl⟩

theorem unlocked_but_denied_hold :
    ∃ s i, s.locked = false ∧ qualified i = some true ∧ candidate s i = none :=
  ⟨⟨some true,false,[true],false⟩,⟨some true,true,true⟩,rfl,rfl,rfl⟩

def follow (s : State) (is : List Input) : State :=
  is.foldl revise s

theorem follow_lock (s : State) (is : List Input) : (follow s is).locked = s.locked := by
  induction is generalizing s with
  | nil => rfl
  | cons i rest ih =>
    change (follow (revise s i) rest).locked = s.locked
    rw [ih,revision_lock]

theorem follow_archive (s : State) (is : List Input) : (follow s is).archive = s.archive := by
  induction is generalizing s with
  | nil => rfl
  | cons i rest ih =>
    change (follow (revise s i) rest).archive = s.archive
    rw [ih,revision_archive]

theorem follow_permission (s : State) (is : List Input) : (follow s is).permitted = s.permitted := by
  induction is generalizing s with
  | nil => rfl
  | cons i rest ih =>
    change (follow (revise s i) rest).permitted = s.permitted
    rw [ih,revision_permission]

theorem follow_append_one (s : State) (is : List Input) (i : Input) :
    follow s (is ++ [i]) = revise (follow s is) i := by
  simp [follow,List.foldl_append]

theorem latest_qualified_wins_unlocked (s : State) (is : List Input) (i : Input) (v : Bool)
    (he : qualified i = some v) :
    (follow (release s) (is ++ [i])).claim = some v := by
  rw [follow_append_one]
  apply unlocked_qualified_claim _ _ _ _ he
  rw [follow_lock,release_unlocked]

theorem declared_purpose_not_effect :
    ∃ (goal : Bool) (s : State) (i : Input),
      goal = true ∧ s.locked = true ∧ (revise s i).claim = some false :=
  ⟨true,⟨some false,true,[],true⟩,⟨some true,true,true⟩,rfl,rfl,rfl⟩

def Correct (s : State) (truth : Bool) : Prop := s.claim = some truth

theorem release_correctness_unchanged (s : State) (truth : Bool) :
    Correct (release s) truth ↔ Correct s truth := Iff.rfl

theorem released_wrong_can_remain_wrong :
    ∃ s, ¬ Correct (release s) true := by
  refine ⟨⟨some false,true,[],true⟩,?_⟩
  intro h
  exact Bool.noConfusion (Option.some.inj h)

theorem candidate_true_if_exact (s : State) (i : Input) (v truth : Bool)
    (hc : candidate s i = some v) (he : qualified i = some truth) : v = truth :=
  Option.some.inj ((candidate_requires_current _ _ _ hc).symm.trans he)

theorem qualified_and_permitted_can_still_be_wrong :
    ∃ s i, candidate (revise (release s) i) i = some false ∧
      ¬ Correct (revise (release s) i) true := by
  refine ⟨⟨some true,true,[true],true⟩,⟨some false,true,true⟩,rfl,?_⟩
  intro h
  exact Bool.noConfusion (Option.some.inj h)

end Madhyamaka.Ch27V30
#eval Lean.versionString
#print axioms Madhyamaka.Ch27V30.release_unlocked
#print axioms Madhyamaka.Ch27V30.release_claim
#print axioms Madhyamaka.Ch27V30.release_archive
#print axioms Madhyamaka.Ch27V30.release_permission
#print axioms Madhyamaka.Ch27V30.release_idem
#print axioms Madhyamaka.Ch27V30.freeze_release
#print axioms Madhyamaka.Ch27V30.release_freeze
#print axioms Madhyamaka.Ch27V30.release_not_injective
#print axioms Madhyamaka.Ch27V30.no_release_left_inverse
#print axioms Madhyamaka.Ch27V30.provenance_left_inverse
#print axioms Madhyamaka.Ch27V30.provenance_injective
#print axioms Madhyamaka.Ch27V30.release_not_erase
#print axioms Madhyamaka.Ch27V30.qualified_none
#print axioms Madhyamaka.Ch27V30.qualified_no_separate
#print axioms Madhyamaka.Ch27V30.qualified_outside_scope
#print axioms Madhyamaka.Ch27V30.qualified_some
#print axioms Madhyamaka.Ch27V30.locked_no_revision
#print axioms Madhyamaka.Ch27V30.unqualified_no_revision
#print axioms Madhyamaka.Ch27V30.revision_lock
#print axioms Madhyamaka.Ch27V30.revision_archive
#print axioms Madhyamaka.Ch27V30.revision_permission
#print axioms Madhyamaka.Ch27V30.unlocked_qualified_claim
#print axioms Madhyamaka.Ch27V30.release_then_qualified
#print axioms Madhyamaka.Ch27V30.release_no_information
#print axioms Madhyamaka.Ch27V30.release_then_revision_correct_given_exact
#print axioms Madhyamaka.Ch27V30.release_alone_not_truth
#print axioms Madhyamaka.Ch27V30.qualify_not_truth
#print axioms Madhyamaka.Ch27V30.release_then_bad_report_can_err
#print axioms Madhyamaka.Ch27V30.revise_release_order_matters
#print axioms Madhyamaka.Ch27V30.relock_blocks_repair
#print axioms Madhyamaka.Ch27V30.revision_idem
#print axioms Madhyamaka.Ch27V30.candidate_iff
#print axioms Madhyamaka.Ch27V30.candidate_requires_current
#print axioms Madhyamaka.Ch27V30.candidate_requires_permission
#print axioms Madhyamaka.Ch27V30.candidate_hold_unqualified
#print axioms Madhyamaka.Ch27V30.candidate_hold_denied
#print axioms Madhyamaka.Ch27V30.candidate_after_release_revision
#print axioms Madhyamaka.Ch27V30.release_no_new_permission
#print axioms Madhyamaka.Ch27V30.locked_but_agreeing_candidate
#print axioms Madhyamaka.Ch27V30.unlocked_but_missing_hold
#print axioms Madhyamaka.Ch27V30.unlocked_but_denied_hold
#print axioms Madhyamaka.Ch27V30.follow_lock
#print axioms Madhyamaka.Ch27V30.follow_archive
#print axioms Madhyamaka.Ch27V30.follow_permission
#print axioms Madhyamaka.Ch27V30.follow_append_one
#print axioms Madhyamaka.Ch27V30.latest_qualified_wins_unlocked
#print axioms Madhyamaka.Ch27V30.declared_purpose_not_effect
#print axioms Madhyamaka.Ch27V30.release_correctness_unchanged
#print axioms Madhyamaka.Ch27V30.released_wrong_can_remain_wrong
#print axioms Madhyamaka.Ch27V30.candidate_true_if_exact
#print axioms Madhyamaka.Ch27V30.qualified_and_permitted_can_still_be_wrong
