import Lean
namespace Madhyamaka.Ch25V07
#eval Lean.versionString

structure History where
  before : Bool
  now : Bool
  later : Bool
  deriving DecidableEq, Repr

def Absent (h : History) : Prop := h.now = false
def Ceased (h : History) : Prop := h.before = true ∧ h.now = false
def NeverYet (h : History) : Prop := h.before = false ∧ h.now = false
def Stable (h : History) : Prop := Ceased h ∧ h.later = false
def Relapse (h : History) : Prop := Ceased h ∧ h.later = true
def lost : History := ⟨true,false,false⟩
def never : History := ⟨false,false,false⟩
def returns : History := ⟨true,false,true⟩
def present : History := ⟨true,true,true⟩

theorem ceased_absent {h : History} (p : Ceased h) : Absent h := p.2
theorem never_absent {h : History} (p : NeverYet h) : Absent h := p.2
theorem absent_cases {h : History} (p : Absent h) : Ceased h ∨ NeverYet h := by
  cases e : h.before with
  | false => exact Or.inr ⟨e,p⟩
  | true => exact Or.inl ⟨e,p⟩
theorem cases_absent {h : History} (p : Ceased h ∨ NeverYet h) : Absent h :=
  p.elim ceased_absent never_absent
theorem absent_iff {h : History} : Absent h ↔ Ceased h ∨ NeverYet h :=
  ⟨absent_cases,cases_absent⟩
theorem histories_exclusive {h : History} (p : Ceased h) (q : NeverYet h) : False := by
  have e := p.1.symm.trans q.1
  contradiction
theorem stable_ceased {h : History} (p : Stable h) : Ceased h := p.1
theorem relapse_ceased {h : History} (p : Relapse h) : Ceased h := p.1
theorem ceased_cases {h : History} (p : Ceased h) : Stable h ∨ Relapse h := by
  cases e : h.later with
  | false => exact Or.inl ⟨p,e⟩
  | true => exact Or.inr ⟨p,e⟩
theorem stable_relapse_exclusive {h : History} (p : Stable h) (q : Relapse h) : False := by
  have e := p.2.symm.trans q.2
  contradiction
theorem lost_ceased : Ceased lost := ⟨rfl,rfl⟩
theorem never_neveryet : NeverYet never := ⟨rfl,rfl⟩
theorem never_not_ceased : ¬Ceased never := by
  intro p
  have e : false = true := p.1
  contradiction
theorem lost_never_same_now : lost.now = never.now := rfl
theorem lost_never_distinct : lost ≠ never := by
  intro e
  have p : false = true := congrArg History.before e.symm
  contradiction
theorem lost_stable : Stable lost := ⟨lost_ceased,rfl⟩
theorem returns_relapse : Relapse returns := ⟨⟨rfl,rfl⟩,rfl⟩
theorem returns_not_stable : ¬Stable returns := fun p => stable_relapse_exclusive p returns_relapse
theorem same_two_times : lost.before = returns.before ∧ lost.now = returns.now := ⟨rfl,rfl⟩
theorem no_now_classifier : ¬∃ f : Bool → Prop, ∀ h : History, f h.now ↔ Ceased h := by
  rintro ⟨f,h⟩
  exact never_not_ceased ((h never).mp ((h lost).mpr lost_ceased))
theorem no_two_time_stability_classifier :
    ¬∃ f : Bool → Bool → Prop, ∀ h : History, f h.before h.now ↔ Stable h := by
  rintro ⟨f,h⟩
  exact returns_not_stable ((h returns).mp ((h lost).mpr lost_stable))

def Compatible (o : Option Bool) (x : Bool) : Prop :=
  o = none ∨ o = some x
def Belief (o : Option Bool) (h : History) : Prop := Compatible o h.now
def Sure (C : History → Prop) (P : History → Prop) : Prop := ∀ h, C h → P h
def Possible (C : History → Prop) (P : History → Prop) : Prop := ∃ h, C h ∧ P h

theorem missing_compatible (x : Bool) : Compatible none x := Or.inl rfl
theorem actual_compatible (x : Bool) : Compatible (some x) x := Or.inr rfl
theorem reported_value {x y : Bool} (p : Compatible (some x) y) : x = y := by
  rcases p with e | e
  · contradiction
  · exact Option.some.inj e
theorem report_absent {h : History} (p : Belief (some false) h) : Absent h :=
  (reported_value p).symm
theorem report_present {h : History} (p : Belief (some true) h) : h.now = true :=
  (reported_value p).symm
theorem missing_not_sure_absent : ¬Sure (Belief none) Absent := by
  intro p
  have e : true = false := p present (missing_compatible true)
  contradiction
theorem missing_possible_absent : Possible (Belief none) Absent := ⟨lost,missing_compatible false,rfl⟩
theorem missing_possible_present : Possible (Belief none) (fun h => h.now = true) :=
  ⟨present,missing_compatible true,rfl⟩
theorem sure_absence_report : Sure (Belief (some false)) Absent := fun _ h => report_absent h
theorem false_report_not_sure_ceased : ¬Sure (Belief (some false)) Ceased :=
  fun h => never_not_ceased (h never (actual_compatible false))
theorem false_report_possible_ceased : Possible (Belief (some false)) Ceased :=
  ⟨lost,actual_compatible false,lost_ceased⟩
theorem false_report_possible_never : Possible (Belief (some false)) NeverYet :=
  ⟨never,actual_compatible false,never_neveryet⟩
theorem sure_sound {C P : History → Prop} {h : History} (mem : C h) (s : Sure C P) : P h :=
  s h mem
theorem sure_negative_sound {C P : History → Prop} {h : History} (mem : C h)
    (s : Sure C (fun h => ¬P h)) : ¬P h := s h mem
theorem sure_negative_excludes_possible {C P : History → Prop}
    (n : Sure C (fun h => ¬P h)) : ¬Possible C P := by
  rintro ⟨h,mem,p⟩
  exact n h mem p
theorem not_possible_sure_negative {C P : History → Prop} (n : ¬Possible C P) :
    Sure C (fun h => ¬P h) := fun h mem p => n ⟨h,mem,p⟩
theorem sure_negative_iff {C P : History → Prop} :
    Sure C (fun h => ¬P h) ↔ ¬Possible C P :=
  ⟨sure_negative_excludes_possible,not_possible_sure_negative⟩
theorem nonempty_excludes_double_sure {C P : History → Prop} (e : ∃ h, C h)
    (p : Sure C P) (n : Sure C (fun h => ¬P h)) : False := by
  obtain ⟨h,mem⟩ := e
  exact n h mem (p h mem)
theorem empty_sure_both (P : History → Prop) :
    Sure (fun _ => False) P ∧ Sure (fun _ => False) (fun h => ¬P h) :=
  ⟨fun _ h => False.elim h,fun _ h => False.elim h⟩
theorem refine_sure {C D P : History → Prop} (r : ∀ h, D h → C h) (s : Sure C P) :
    Sure D P := fun h d => s h (r h d)
theorem refine_possible {C D P : History → Prop} (r : ∀ h, D h → C h) (s : Possible D P) :
    Possible C P := by
  obtain ⟨h,d,p⟩ := s
  exact ⟨h,r h d,p⟩
theorem partial_not_sure_not_negative :
    ¬Sure (Belief (some false)) Ceased ∧
    ¬Sure (Belief (some false)) (fun h => ¬Ceased h) :=
  ⟨false_report_not_sure_ceased,fun n => sure_negative_excludes_possible n false_report_possible_ceased⟩

-- A partial predicate is not a total Boolean classification.
def Positive (valid : Prop) (p : Prop) : Prop := valid ∧ p
def Negative (valid : Prop) (p : Prop) : Prop := valid ∧ ¬p
theorem positive_negative_exclusive {v p : Prop} (a : Positive v p) (b : Negative v p) : False :=
  b.2 a.2
theorem invalid_neither {v p : Prop} (h : ¬v) : ¬Positive v p ∧ ¬Negative v p :=
  ⟨fun a => h a.1,fun b => h b.1⟩
theorem valid_not_positive_negative {v p : Prop} (v0 : v) (n : ¬Positive v p) : Negative v p :=
  ⟨v0,fun p0 => n ⟨v0,p0⟩⟩
theorem negative_not_positive {v p : Prop} (n : Negative v p) : ¬Positive v p :=
  fun a => positive_negative_exclusive a n
theorem negative_needs_domain {v p : Prop} (n : Negative v p) : v := n.1
theorem not_positive_without_negative : ¬Positive False True ∧ ¬Negative False True :=
  invalid_neither (fun h => h)
theorem no_unconditional_complement : ¬∀ v p : Prop, ¬Positive v p → Negative v p := by
  intro h
  exact not_positive_without_negative.2 (h False True not_positive_without_negative.1)

-- Same cessation observation, distinct intervention history/criterion.
def Accomplished (h : History) (action : Bool) : Prop := Stable h ∧ action = true
theorem accomplishment_stable {h : History} {a : Bool} (p : Accomplished h a) : Stable h := p.1
theorem stable_without_action : Stable lost ∧ ¬Accomplished lost false := by
  refine ⟨lost_stable,?_⟩
  intro p
  have e : false = true := p.2
  contradiction
theorem stable_with_action : Accomplished lost true := ⟨lost_stable,rfl⟩
theorem action_without_achievement : ¬Accomplished returns true := fun p => returns_not_stable p.1
theorem no_history_only_accomplishment :
    ¬∃ f : History → Prop, ∀ h a, f h ↔ Accomplished h a := by
  rintro ⟨f,h⟩
  exact stable_without_action.2 ((h lost false).mp ((h lost true).mpr stable_with_action))

-- Arbitrarily long agreement is not unbounded agreement.
def quiet (_ : Nat) : Bool := false
def delayed (n t : Nat) : Bool := if t ≤ n then false else true
theorem finite_agreement (n : Nat) : ∀ t, t ≤ n → quiet t = delayed n t := by
  intro t h
  simp [quiet,delayed,h]
theorem later_difference (n : Nat) : quiet (n+1) ≠ delayed n (n+1) := by
  have h : ¬n+1 ≤ n := by omega
  simp [quiet,delayed,h]
theorem finite_no_global_agreement (n : Nat) :
    (∀ t, t ≤ n → quiet t = delayed n t) ∧ ¬(∀ t, quiet t = delayed n t) :=
  ⟨finite_agreement n,fun h => later_difference n (h (n+1))⟩

end Madhyamaka.Ch25V07

#print axioms Madhyamaka.Ch25V07.ceased_absent
#print axioms Madhyamaka.Ch25V07.never_absent
#print axioms Madhyamaka.Ch25V07.absent_cases
#print axioms Madhyamaka.Ch25V07.cases_absent
#print axioms Madhyamaka.Ch25V07.absent_iff
#print axioms Madhyamaka.Ch25V07.histories_exclusive
#print axioms Madhyamaka.Ch25V07.stable_ceased
#print axioms Madhyamaka.Ch25V07.relapse_ceased
#print axioms Madhyamaka.Ch25V07.ceased_cases
#print axioms Madhyamaka.Ch25V07.stable_relapse_exclusive
#print axioms Madhyamaka.Ch25V07.lost_ceased
#print axioms Madhyamaka.Ch25V07.never_neveryet
#print axioms Madhyamaka.Ch25V07.never_not_ceased
#print axioms Madhyamaka.Ch25V07.lost_never_same_now
#print axioms Madhyamaka.Ch25V07.lost_never_distinct
#print axioms Madhyamaka.Ch25V07.lost_stable
#print axioms Madhyamaka.Ch25V07.returns_relapse
#print axioms Madhyamaka.Ch25V07.returns_not_stable
#print axioms Madhyamaka.Ch25V07.same_two_times
#print axioms Madhyamaka.Ch25V07.no_now_classifier
#print axioms Madhyamaka.Ch25V07.no_two_time_stability_classifier
#print axioms Madhyamaka.Ch25V07.missing_compatible
#print axioms Madhyamaka.Ch25V07.actual_compatible
#print axioms Madhyamaka.Ch25V07.reported_value
#print axioms Madhyamaka.Ch25V07.report_absent
#print axioms Madhyamaka.Ch25V07.report_present
#print axioms Madhyamaka.Ch25V07.missing_not_sure_absent
#print axioms Madhyamaka.Ch25V07.missing_possible_absent
#print axioms Madhyamaka.Ch25V07.missing_possible_present
#print axioms Madhyamaka.Ch25V07.sure_absence_report
#print axioms Madhyamaka.Ch25V07.false_report_not_sure_ceased
#print axioms Madhyamaka.Ch25V07.false_report_possible_ceased
#print axioms Madhyamaka.Ch25V07.false_report_possible_never
#print axioms Madhyamaka.Ch25V07.sure_sound
#print axioms Madhyamaka.Ch25V07.sure_negative_sound
#print axioms Madhyamaka.Ch25V07.sure_negative_excludes_possible
#print axioms Madhyamaka.Ch25V07.not_possible_sure_negative
#print axioms Madhyamaka.Ch25V07.sure_negative_iff
#print axioms Madhyamaka.Ch25V07.nonempty_excludes_double_sure
#print axioms Madhyamaka.Ch25V07.empty_sure_both
#print axioms Madhyamaka.Ch25V07.refine_sure
#print axioms Madhyamaka.Ch25V07.refine_possible
#print axioms Madhyamaka.Ch25V07.partial_not_sure_not_negative
#print axioms Madhyamaka.Ch25V07.positive_negative_exclusive
#print axioms Madhyamaka.Ch25V07.invalid_neither
#print axioms Madhyamaka.Ch25V07.valid_not_positive_negative
#print axioms Madhyamaka.Ch25V07.negative_not_positive
#print axioms Madhyamaka.Ch25V07.negative_needs_domain
#print axioms Madhyamaka.Ch25V07.not_positive_without_negative
#print axioms Madhyamaka.Ch25V07.no_unconditional_complement
#print axioms Madhyamaka.Ch25V07.accomplishment_stable
#print axioms Madhyamaka.Ch25V07.stable_without_action
#print axioms Madhyamaka.Ch25V07.stable_with_action
#print axioms Madhyamaka.Ch25V07.action_without_achievement
#print axioms Madhyamaka.Ch25V07.no_history_only_accomplishment
#print axioms Madhyamaka.Ch25V07.finite_agreement
#print axioms Madhyamaka.Ch25V07.later_difference
#print axioms Madhyamaka.Ch25V07.finite_no_global_agreement
