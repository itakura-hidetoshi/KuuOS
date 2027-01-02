import Lean
namespace Madhyamaka.Ch27V28
#eval Lean.versionString

def ScopedPos {W : Type} (D P : W → Prop) (w : W) : Prop := D w ∧ P w
def ScopedNeg {W : Type} (D P : W → Prop) (w : W) : Prop := D w ∧ ¬ P w
def Outside {W : Type} (D : W → Prop) (w : W) : Prop := ¬ D w

theorem scoped_disjoint {W : Type} (D P : W → Prop) (w : W) :
    ¬ (ScopedPos D P w ∧ ScopedNeg D P w) := by
  rintro ⟨p,n⟩
  exact n.2 p.2
theorem scoped_cover {W : Type} (D P : W → Prop) (w : W) :
    D w ↔ ScopedPos D P w ∨ ScopedNeg D P w := by
  constructor
  · intro h
    classical
    by_cases p : P w
    · exact Or.inl ⟨h,p⟩
    · exact Or.inr ⟨h,p⟩
  · rintro (p | n)
    · exact p.1
    · exact n.1
theorem outside_no_scoped_decision {W : Type} {D P : W → Prop} {w : W} (h : Outside D w) :
    ¬ ScopedPos D P w ∧ ¬ ScopedNeg D P w :=
  ⟨fun p => h p.1,fun n => h n.1⟩
theorem both_scoped_absent_iff_outside {W : Type} (D P : W → Prop) (w : W) :
    (¬ ScopedPos D P w ∧ ¬ ScopedNeg D P w) ↔ Outside D w := by
  constructor
  · rintro ⟨p,n⟩ d
    rcases (scoped_cover D P w).mp d with h | h
    · exact p h
    · exact n h
  · exact outside_no_scoped_decision
theorem scoped_negative_ne_unrestricted_negative :
    (¬ ((fun b : Bool => b = true) false)) ∧
      ¬ ScopedNeg (fun _ : Bool => False) (fun b => b = true) false := by
  exact ⟨by decide,fun h => h.1⟩
theorem reject_scoped_pos_not_neg :
    ¬ ScopedPos (fun _ : Bool => False) (fun _ => True) false ∧
      ¬ ScopedNeg (fun _ : Bool => False) (fun _ => True) false :=
  ⟨fun h => h.1,fun h => h.1⟩
theorem scoped_neg_downward {W : Type} {D E P : W → Prop} {w : W}
    (sub : ∀ w, E w → D w) (h : ScopedNeg E P w) : ScopedNeg D P w :=
  ⟨sub w h.1,h.2⟩
theorem scoped_pos_downward {W : Type} {D E P : W → Prop} {w : W}
    (sub : ∀ w, E w → D w) (h : ScopedPos E P w) : ScopedPos D P w :=
  ⟨sub w h.1,h.2⟩
theorem changing_domain_changes_relative_negation :
    ScopedNeg (fun _ : Bool => True) (fun b => b = true) false ∧
      ¬ ScopedNeg (fun b : Bool => b = true) (fun b => b = true) false := by
  exact ⟨⟨True.intro,by decide⟩,fun h => Bool.noConfusion h.1⟩

def NonemptyModels {W : Type} (M : W → Prop) : Prop := ∃ w, M w
def All {W : Type} (M P : W → Prop) : Prop := ∀ w, M w → P w
def Possible {W : Type} (M P : W → Prop) : Prop := ∃ w, M w ∧ P w
def Certain {W : Type} (M P : W → Prop) : Prop := NonemptyModels M ∧ All M P
def Refuted {W : Type} (M P : W → Prop) : Prop := Certain M (fun w => ¬ P w)
def Undecided {W : Type} (M P : W → Prop) : Prop :=
  Possible M P ∧ Possible M (fun w => ¬ P w)
def NoModel {W : Type} (M : W → Prop) : Prop := ¬ NonemptyModels M
def SubModels {W : Type} (M N : W → Prop) : Prop := ∀ w, M w → N w

theorem all_empty_vacuous {W : Type} (P : W → Prop) :
    All (fun _ => False) P ∧ All (fun _ => False) (fun w => ¬ P w) :=
  ⟨fun _ h => False.elim h,fun _ h => False.elim h⟩
theorem no_model_no_certain {W : Type} {M P : W → Prop} (h : NoModel M) : ¬ Certain M P :=
  fun k => h k.1
theorem no_model_no_refuted {W : Type} {M P : W → Prop} (h : NoModel M) : ¬ Refuted M P :=
  fun k => h k.1
theorem no_model_no_undecided {W : Type} {M P : W → Prop} (h : NoModel M) : ¬ Undecided M P := by
  rintro ⟨⟨w,m,_⟩,_⟩
  exact h ⟨w,m⟩
theorem certain_implies_possible {W : Type} {M P : W → Prop} (h : Certain M P) : Possible M P := by
  obtain ⟨⟨w,m⟩,p⟩ := h
  exact ⟨w,m,p w m⟩
theorem certain_refuted_disjoint {W : Type} (M P : W → Prop) : ¬ (Certain M P ∧ Refuted M P) := by
  rintro ⟨c,r⟩
  obtain ⟨w,m,p⟩ := certain_implies_possible c
  exact r.2 w m p
theorem undecided_nonempty {W : Type} {M P : W → Prop} (h : Undecided M P) : NonemptyModels M := by
  obtain ⟨⟨w,m,_⟩,_⟩ := h
  exact ⟨w,m⟩
theorem undecided_not_certain {W : Type} {M P : W → Prop} (h : Undecided M P) : ¬ Certain M P := by
  intro c
  obtain ⟨w,m,np⟩ := h.2
  exact np (c.2 w m)
theorem undecided_not_refuted {W : Type} {M P : W → Prop} (h : Undecided M P) : ¬ Refuted M P := by
  intro c
  obtain ⟨w,m,p⟩ := h.1
  exact c.2 w m p
theorem lack_all_gives_countermodel {W : Type} {M P : W → Prop} (h : ¬ All M P) :
    Possible M (fun w => ¬ P w) := by
  apply Classical.byContradiction
  intro no
  apply h
  intro w m
  apply Classical.byContradiction
  intro np
  exact no ⟨w,m,np⟩
theorem lack_all_neg_gives_witness {W : Type} {M P : W → Prop}
    (h : ¬ All M (fun w => ¬ P w)) : Possible M P := by
  apply Classical.byContradiction
  intro no
  apply h
  intro w m p
  exact no ⟨w,m,p⟩
theorem neither_certain_on_nonempty {W : Type} {M P : W → Prop} (m : NonemptyModels M) :
    (¬ Certain M P ∧ ¬ Refuted M P) ↔ Undecided M P := by
  constructor
  · rintro ⟨p,n⟩
    exact ⟨lack_all_neg_gives_witness (fun h => n ⟨m,h⟩),
      lack_all_gives_countermodel (fun h => p ⟨m,h⟩)⟩
  · intro h
    exact ⟨undecided_not_certain h,undecided_not_refuted h⟩
theorem three_way_on_nonempty {W : Type} {M P : W → Prop} (m : NonemptyModels M) :
    Certain M P ∨ Refuted M P ∨ Undecided M P := by
  classical
  by_cases p : All M P
  · exact Or.inl ⟨m,p⟩
  · by_cases n : All M (fun w => ¬ P w)
    · exact Or.inr (Or.inl ⟨m,n⟩)
    · exact Or.inr (Or.inr ⟨lack_all_neg_gives_witness n,lack_all_gives_countermodel p⟩)
theorem four_outcomes {W : Type} (M P : W → Prop) :
    NoModel M ∨ Certain M P ∨ Refuted M P ∨ Undecided M P := by
  classical
  by_cases h : NonemptyModels M
  · exact Or.inr (three_way_on_nonempty h)
  · exact Or.inl h

theorem certain_restrict {W : Type} {M N P : W → Prop} (h : Certain N P)
    (sub : SubModels M N) (m : NonemptyModels M) : Certain M P :=
  ⟨m,fun w hw => h.2 w (sub w hw)⟩
theorem refuted_restrict {W : Type} {M N P : W → Prop} (h : Refuted N P)
    (sub : SubModels M N) (m : NonemptyModels M) : Refuted M P :=
  certain_restrict h sub m
theorem possible_expand {W : Type} {M N P : W → Prop} (h : Possible M P)
    (sub : SubModels M N) : Possible N P := by
  obtain ⟨w,m,p⟩ := h
  exact ⟨w,sub w m,p⟩
theorem undecided_expand {W : Type} {M N P : W → Prop} (h : Undecided M P)
    (sub : SubModels M N) : Undecided N P :=
  ⟨possible_expand h.1 sub,possible_expand h.2 sub⟩
theorem certain_sound_if_retained {W : Type} {M P : W → Prop} (h : Certain M P)
    (truth : W) (m : M truth) : P truth := h.2 truth m
theorem refuted_sound_if_retained {W : Type} {M P : W → Prop} (h : Refuted M P)
    (truth : W) (m : M truth) : ¬ P truth := h.2 truth m
def allBool (_ : Bool) : Prop := True
def onlyTrue (b : Bool) : Prop := b = true
def onlyFalse (b : Bool) : Prop := b = false
theorem mixed_candidates : Undecided allBool onlyTrue :=
  ⟨⟨true,True.intro,rfl⟩,⟨false,True.intro,fun h => Bool.noConfusion h⟩⟩
theorem singleton_true_certain : Certain onlyTrue onlyTrue := ⟨⟨true,rfl⟩,fun _ h => h⟩
theorem singleton_false_refuted : Refuted onlyFalse onlyTrue := by
  refine ⟨⟨false,rfl⟩,?_⟩
  intro w h k
  exact Bool.noConfusion (h.symm.trans k)
theorem certain_expand_can_lose_certainty :
    Certain onlyTrue onlyTrue ∧ SubModels onlyTrue allBool ∧ ¬ Certain allBool onlyTrue :=
  ⟨singleton_true_certain,fun _ _ => True.intro,undecided_not_certain mixed_candidates⟩
theorem restriction_can_delete_true_model :
    Certain onlyTrue onlyTrue ∧ ¬ onlyTrue false :=
  ⟨singleton_true_certain,fun h => Bool.noConfusion h⟩
theorem excluded_middle_certain {W : Type} {M P : W → Prop} (h : NonemptyModels M) :
    Certain M (fun w => P w ∨ ¬ P w) := by
  classical
  exact ⟨h,fun w _ => Classical.em (P w)⟩
theorem certain_disjunction_not_individual :
    Certain allBool (fun b => onlyTrue b ∨ ¬ onlyTrue b) ∧
      ¬ Certain allBool onlyTrue ∧ ¬ Refuted allBool onlyTrue :=
  ⟨excluded_middle_certain ⟨false,True.intro⟩,
    undecided_not_certain mixed_candidates,undecided_not_refuted mixed_candidates⟩
theorem certain_conjunction_iff {W : Type} (M P Q : W → Prop) :
    Certain M (fun w => P w ∧ Q w) ↔ Certain M P ∧ Certain M Q := by
  constructor
  · rintro ⟨m,h⟩
    exact ⟨⟨m,fun w hw => (h w hw).1⟩,⟨m,fun w hw => (h w hw).2⟩⟩
  · rintro ⟨p,q⟩
    exact ⟨p.1,fun w hw => ⟨p.2 w hw,q.2 w hw⟩⟩
theorem disjunction_certain_from_either {W : Type} {M P Q : W → Prop}
    (h : Certain M P ∨ Certain M Q) : Certain M (fun w => P w ∨ Q w) := by
  rcases h with p | q
  · exact ⟨p.1,fun w hw => Or.inl (p.2 w hw)⟩
  · exact ⟨q.1,fun w hw => Or.inr (q.2 w hw)⟩
def OpposedOn {W : Type} (M P Q : W → Prop) : Prop :=
  ∀ w, M w → (Q w ↔ ¬ P w)
theorem opposed_certain_iff_refuted {W : Type} {M P Q : W → Prop} (h : OpposedOn M P Q) :
    Certain M Q ↔ Refuted M P := by
  constructor
  · intro c
    exact ⟨c.1,fun w m => (h w m).mp (c.2 w m)⟩
  · intro r
    exact ⟨r.1,fun w m => (h w m).mpr (r.2 w m)⟩
theorem opposed_no_both_certain {W : Type} {M P Q : W → Prop} (h : OpposedOn M P Q) :
    ¬ (Certain M P ∧ Certain M Q) := by
  rintro ⟨p,q⟩
  exact certain_refuted_disjoint M P ⟨p,(opposed_certain_iff_refuted h).mp q⟩
theorem opposed_no_both_refuted {W : Type} {M P Q : W → Prop} (h : OpposedOn M P Q) :
    ¬ (Refuted M P ∧ Refuted M Q) := by
  rintro ⟨p,q⟩
  obtain ⟨w,m⟩ := p.1
  exact q.2 w m ((h w m).mpr (p.2 w m))
theorem nonopposed_both_refuted :
    Refuted allBool (fun _ => False) ∧ Refuted allBool (fun _ => False) :=
  ⟨⟨⟨false,True.intro⟩,fun _ _ h => h⟩,⟨⟨false,True.intro⟩,fun _ _ h => h⟩⟩
theorem opponent_requires_domain_check :
    OpposedOn onlyTrue onlyTrue (fun _ => False) ∧
      ¬ OpposedOn allBool onlyTrue (fun _ => False) := by
  refine ⟨?_,?_⟩
  · intro w m
    exact ⟨False.elim,fun n => n m⟩
  · intro h
    exact (h false True.intro).mpr (fun h => Bool.noConfusion h)
theorem opposed_on_empty_vacuous {W : Type} (P Q : W → Prop) :
    OpposedOn (fun _ => False) P Q := fun _ h => False.elim h

inductive Outcome where
  | noModel | yes | no | undecided
  deriving DecidableEq

def bitsOutcome (pos neg : Bool) : Outcome :=
  match pos,neg with
  | false,false => .noModel
  | true,false => .yes
  | false,true => .no
  | true,true => .undecided

def classify (xs : List Bool) : Outcome :=
  bitsOutcome (xs.any id) (xs.any (fun x => !x))
theorem empty_classifies_noModel : classify [] = .noModel := rfl
theorem one_true_classifies_yes : classify [true] = .yes := rfl
theorem one_false_classifies_no : classify [false] = .no := rfl
theorem both_classifies_undecided : classify [false,true] = .undecided := rfl
theorem flip_bits_yes_no : bitsOutcome true false = .yes ∧ bitsOutcome false true = .no := ⟨rfl,rfl⟩
theorem position_not_candidate_count : classify [true,true] = classify [true] := rfl
theorem missing_not_no_model : (none : Option Outcome) ≠ some .noModel := by decide
theorem undecided_not_no_model : Outcome.undecided ≠ .noModel := by decide

theorem scoped_neg_restriction {W : Type} {D E P : W → Prop} (sub : ∀ w, E w → D w) (w : W) :
    ScopedNeg E P w ↔ E w ∧ ScopedNeg D P w :=
  ⟨fun h => ⟨h.1,sub w h.1,h.2⟩,fun h => ⟨h.1,h.2.2⟩⟩
theorem outside_expands {W : Type} {D E : W → Prop} (sub : ∀ w, E w → D w) (w : W)
    (h : Outside D w) : Outside E w := fun e => h (sub w e)
theorem neither_certain_iff {W : Type} (M P : W → Prop) :
    (¬ Certain M P ∧ ¬ Refuted M P) ↔ Undecided M P ∨ NoModel M := by
  constructor
  · intro h
    classical
    by_cases m : NonemptyModels M
    · exact Or.inl ((neither_certain_on_nonempty m).mp h)
    · exact Or.inr m
  · rintro (u | e)
    · exact ⟨undecided_not_certain u,undecided_not_refuted u⟩
    · exact ⟨no_model_no_certain e,no_model_no_refuted e⟩
theorem quantifier_disjunction_gap :
    All allBool (fun b => onlyTrue b ∨ ¬ onlyTrue b) ∧
      ¬ (All allBool onlyTrue ∨ All allBool (fun b => ¬ onlyTrue b)) := by
  classical
  refine ⟨fun b _ => Classical.em (onlyTrue b),?_⟩
  rintro (p | n)
  · exact Bool.noConfusion (p false True.intro)
  · exact n true True.intro rfl
theorem false_consensus_when_true_model_excluded :
    allBool false ∧ ¬ onlyTrue false ∧ Certain onlyTrue onlyTrue ∧ ¬ onlyTrue false :=
  ⟨True.intro,fun h => Bool.noConfusion h,singleton_true_certain,fun h => Bool.noConfusion h⟩
def longer (n ref : Nat) : Prop := n > ref
def shorter (n ref : Nat) : Prop := n < ref
theorem comparison_opposed_but_not_complement (n : Nat) :
    ¬ longer n n ∧ ¬ shorter n n := by
  exact ⟨Nat.lt_irrefl n,Nat.lt_irrefl n⟩
theorem long_short_exclusion (n ref : Nat) : ¬ (longer n ref ∧ shorter n ref) := by
  rintro ⟨h,k⟩
  exact Nat.lt_asymm h k
theorem fixed_object_different_reference : longer 2 1 ∧ shorter 2 3 := by
  exact ⟨by unfold longer; decide,by unfold shorter; decide⟩
theorem not_long_iff_le (n ref : Nat) : ¬ longer n ref ↔ n ≤ ref := by
  unfold longer
  omega

theorem seen_true_iff (xs : List Bool) : xs.any id = true ↔ true ∈ xs := by
  rw [List.any_eq_true]
  constructor
  · rintro ⟨b,h,e⟩
    change b = true at e
    rw [← e]
    exact h
  · intro h
    exact ⟨true,h,rfl⟩
theorem seen_false_iff (xs : List Bool) : xs.any (fun x => !x) = true ↔ false ∈ xs := by
  rw [List.any_eq_true]
  constructor
  · rintro ⟨b,h,e⟩
    cases b
    · exact h
    · cases e
  · intro h
    exact ⟨false,h,rfl⟩
theorem seen_true_false_iff (xs : List Bool) : xs.any id = false ↔ ¬ true ∈ xs := by
  have h := seen_true_iff xs
  cases e : xs.any id <;> simp_all
theorem seen_false_false_iff (xs : List Bool) : xs.any (fun x => !x) = false ↔ ¬ false ∈ xs := by
  have h := seen_false_iff xs
  cases e : xs.any (fun x => !x) <;> simp_all
theorem bits_yes_iff (p n : Bool) : bitsOutcome p n = .yes ↔ p = true ∧ n = false := by
  cases p <;> cases n <;> decide
theorem bits_no_iff (p n : Bool) : bitsOutcome p n = .no ↔ p = false ∧ n = true := by
  cases p <;> cases n <;> decide
theorem bits_undecided_iff (p n : Bool) : bitsOutcome p n = .undecided ↔ p = true ∧ n = true := by
  cases p <;> cases n <;> decide
theorem bits_no_model_iff (p n : Bool) : bitsOutcome p n = .noModel ↔ p = false ∧ n = false := by
  cases p <;> cases n <;> decide
theorem classifier_yes_sound (xs : List Bool) : classify xs = .yes ↔ true ∈ xs ∧ ¬ false ∈ xs := by
  rw [classify,bits_yes_iff,seen_true_iff,seen_false_false_iff]
theorem classifier_no_sound (xs : List Bool) : classify xs = .no ↔ ¬ true ∈ xs ∧ false ∈ xs := by
  rw [classify,bits_no_iff,seen_true_false_iff,seen_false_iff]
theorem classifier_undecided_sound (xs : List Bool) :
    classify xs = .undecided ↔ true ∈ xs ∧ false ∈ xs := by
  rw [classify,bits_undecided_iff,seen_true_iff,seen_false_iff]
theorem classifier_empty_iff (xs : List Bool) : classify xs = .noModel ↔ xs = [] := by
  rw [classify,bits_no_model_iff,seen_true_false_iff,seen_false_false_iff,List.eq_nil_iff_forall_not_mem]
  constructor
  · rintro ⟨t,f⟩ b
    cases b
    · exact f
    · exact t
  · intro h
    exact ⟨h true,h false⟩
end Madhyamaka.Ch27V28

#print axioms Madhyamaka.Ch27V28.scoped_disjoint
#print axioms Madhyamaka.Ch27V28.scoped_cover
#print axioms Madhyamaka.Ch27V28.outside_no_scoped_decision
#print axioms Madhyamaka.Ch27V28.both_scoped_absent_iff_outside
#print axioms Madhyamaka.Ch27V28.scoped_negative_ne_unrestricted_negative
#print axioms Madhyamaka.Ch27V28.reject_scoped_pos_not_neg
#print axioms Madhyamaka.Ch27V28.scoped_neg_downward
#print axioms Madhyamaka.Ch27V28.scoped_pos_downward
#print axioms Madhyamaka.Ch27V28.changing_domain_changes_relative_negation
#print axioms Madhyamaka.Ch27V28.all_empty_vacuous
#print axioms Madhyamaka.Ch27V28.no_model_no_certain
#print axioms Madhyamaka.Ch27V28.no_model_no_refuted
#print axioms Madhyamaka.Ch27V28.no_model_no_undecided
#print axioms Madhyamaka.Ch27V28.certain_implies_possible
#print axioms Madhyamaka.Ch27V28.certain_refuted_disjoint
#print axioms Madhyamaka.Ch27V28.undecided_nonempty
#print axioms Madhyamaka.Ch27V28.undecided_not_certain
#print axioms Madhyamaka.Ch27V28.undecided_not_refuted
#print axioms Madhyamaka.Ch27V28.lack_all_gives_countermodel
#print axioms Madhyamaka.Ch27V28.lack_all_neg_gives_witness
#print axioms Madhyamaka.Ch27V28.neither_certain_on_nonempty
#print axioms Madhyamaka.Ch27V28.three_way_on_nonempty
#print axioms Madhyamaka.Ch27V28.four_outcomes
#print axioms Madhyamaka.Ch27V28.certain_restrict
#print axioms Madhyamaka.Ch27V28.refuted_restrict
#print axioms Madhyamaka.Ch27V28.possible_expand
#print axioms Madhyamaka.Ch27V28.undecided_expand
#print axioms Madhyamaka.Ch27V28.certain_sound_if_retained
#print axioms Madhyamaka.Ch27V28.refuted_sound_if_retained
#print axioms Madhyamaka.Ch27V28.mixed_candidates
#print axioms Madhyamaka.Ch27V28.singleton_true_certain
#print axioms Madhyamaka.Ch27V28.singleton_false_refuted
#print axioms Madhyamaka.Ch27V28.certain_expand_can_lose_certainty
#print axioms Madhyamaka.Ch27V28.restriction_can_delete_true_model
#print axioms Madhyamaka.Ch27V28.excluded_middle_certain
#print axioms Madhyamaka.Ch27V28.certain_disjunction_not_individual
#print axioms Madhyamaka.Ch27V28.certain_conjunction_iff
#print axioms Madhyamaka.Ch27V28.disjunction_certain_from_either
#print axioms Madhyamaka.Ch27V28.opposed_certain_iff_refuted
#print axioms Madhyamaka.Ch27V28.opposed_no_both_certain
#print axioms Madhyamaka.Ch27V28.opposed_no_both_refuted
#print axioms Madhyamaka.Ch27V28.nonopposed_both_refuted
#print axioms Madhyamaka.Ch27V28.opponent_requires_domain_check
#print axioms Madhyamaka.Ch27V28.opposed_on_empty_vacuous
#print axioms Madhyamaka.Ch27V28.empty_classifies_noModel
#print axioms Madhyamaka.Ch27V28.one_true_classifies_yes
#print axioms Madhyamaka.Ch27V28.one_false_classifies_no
#print axioms Madhyamaka.Ch27V28.both_classifies_undecided
#print axioms Madhyamaka.Ch27V28.flip_bits_yes_no
#print axioms Madhyamaka.Ch27V28.position_not_candidate_count
#print axioms Madhyamaka.Ch27V28.missing_not_no_model
#print axioms Madhyamaka.Ch27V28.undecided_not_no_model
#print axioms Madhyamaka.Ch27V28.scoped_neg_restriction
#print axioms Madhyamaka.Ch27V28.outside_expands
#print axioms Madhyamaka.Ch27V28.neither_certain_iff
#print axioms Madhyamaka.Ch27V28.quantifier_disjunction_gap
#print axioms Madhyamaka.Ch27V28.false_consensus_when_true_model_excluded
#print axioms Madhyamaka.Ch27V28.comparison_opposed_but_not_complement
#print axioms Madhyamaka.Ch27V28.long_short_exclusion
#print axioms Madhyamaka.Ch27V28.fixed_object_different_reference
#print axioms Madhyamaka.Ch27V28.not_long_iff_le
#print axioms Madhyamaka.Ch27V28.seen_true_iff
#print axioms Madhyamaka.Ch27V28.seen_false_iff
#print axioms Madhyamaka.Ch27V28.seen_true_false_iff
#print axioms Madhyamaka.Ch27V28.seen_false_false_iff
#print axioms Madhyamaka.Ch27V28.bits_yes_iff
#print axioms Madhyamaka.Ch27V28.bits_no_iff
#print axioms Madhyamaka.Ch27V28.bits_undecided_iff
#print axioms Madhyamaka.Ch27V28.bits_no_model_iff
#print axioms Madhyamaka.Ch27V28.classifier_yes_sound
#print axioms Madhyamaka.Ch27V28.classifier_no_sound
#print axioms Madhyamaka.Ch27V28.classifier_undecided_sound
#print axioms Madhyamaka.Ch27V28.classifier_empty_iff
