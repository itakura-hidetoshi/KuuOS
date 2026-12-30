import Lean
#eval Lean.versionString

namespace Madhyamaka.Ch24V30

-- Scoped dependency model, not a definition of Buddhist doctrine.
variable {T D S B : Prop}
def DharmaBridge (T D : Prop) : Prop := D → T
def WeakBuddha (D S B : Prop) : Prop := B → D ∨ S
def StrongBuddha (D S B : Prop) : Prop := B → D ∧ S

theorem no_truth_no_dharma (h : DharmaBridge T D) (nt : ¬ T) : ¬ D :=
  fun d => nt (h d)
theorem no_two_no_buddha (h : WeakBuddha D S B) (nd : ¬ D) (ns : ¬ S) : ¬ B :=
  fun b => (h b).elim nd ns
theorem no_truth_no_sangha (hd : DharmaBridge T D) (hb : WeakBuddha D S B)
    (nt : ¬ T) (ns : ¬ S) : ¬ B :=
  no_two_no_buddha hb (no_truth_no_dharma hd nt) ns
theorem weak_necessity (hd : DharmaBridge T D) (hb : WeakBuddha D S B)
    (b : B) : T ∨ S :=
  (hb b).elim (fun d => Or.inl (hd d)) Or.inr
theorem strong_implies_weak (h : StrongBuddha D S B) : WeakBuddha D S B :=
  fun b => Or.inl (h b).1
theorem strong_dharma (h : StrongBuddha D S B) (b : B) : D := (h b).1
theorem strong_sangha (h : StrongBuddha D S B) (b : B) : S := (h b).2
theorem strong_truth (hd : DharmaBridge T D) (hb : StrongBuddha D S B) (b : B) : T :=
  hd (strong_dharma hb b)
theorem strong_loss_truth (hd : DharmaBridge T D) (hb : StrongBuddha D S B)
    (nt : ¬ T) : ¬ B := fun b => nt (strong_truth hd hb b)
theorem strong_loss_sangha (hb : StrongBuddha D S B) (ns : ¬ S) : ¬ B :=
  fun b => ns (strong_sangha hb b)
theorem negative_bridge_classical (h : (¬ D ∧ ¬ S) → ¬ B) : WeakBuddha D S B := by
  classical
  intro b
  by_cases d : D
  · exact Or.inl d
  · by_cases s : S
    · exact Or.inr s
    · exact False.elim (h ⟨d,s⟩ b)
theorem weak_allows_sangha_only : DharmaBridge False False ∧ WeakBuddha False True True :=
  ⟨False.elim, fun _ => Or.inr trivial⟩
theorem weak_allows_dharma_only : DharmaBridge True True ∧ WeakBuddha True False True :=
  ⟨id, fun _ => Or.inl trivial⟩
theorem weak_not_strong : ¬ StrongBuddha False True True :=
  fun h => (h trivial).1
theorem both_not_sufficient : DharmaBridge True True ∧ StrongBuddha True True False :=
  ⟨id, False.elim⟩
theorem truth_not_dharma : DharmaBridge True False := False.elim
theorem bridge_essential : ¬ DharmaBridge False True := fun h => h trivial

def Complete (q : Fin 4 → Prop) : Prop := ∀ i, q i
theorem complete_each {q : Fin 4 → Prop} (h : Complete q) (i : Fin 4) : q i := h i
theorem missing_one_not_complete {q : Fin 4 → Prop} (i : Fin 4) (h : ¬ q i) :
    ¬ Complete q := fun c => h (c i)
theorem missing_truth_no_dharma {q : Fin 4 → Prop} (h : D → Complete q)
    (i : Fin 4) (n : ¬ q i) : ¬ D :=
  fun d => n (h d i)
theorem incomplete_has_missing {q : Fin 4 → Prop} (h : ¬ Complete q) : ∃ i, ¬ q i := by
  classical
  exact Classical.byContradiction fun hn =>
    h (fun i => Classical.byContradiction fun hi => hn ⟨i, hi⟩)
theorem absence_not_all_absent :
    ¬ Complete (fun i : Fin 4 => i.val ≠ 0) ∧ (∃ i : Fin 4, i.val ≠ 0) :=
  ⟨fun h => h 0 rfl, ⟨1, by decide⟩⟩

-- Person, qualification, report, authority and context are separate.
variable {P W : Type}
def Sound (report valid : P → Prop) : Prop := ∀ p, report p → valid p
theorem sound_report {R V : P → Prop} (h : Sound R V) {p : P} (r : R p) : V p := h p r
theorem absence_no_sound_report {R V : P → Prop} (h : Sound R V)
    (n : ∀ p, ¬ V p) : ∀ p, ¬ R p := fun p r => n p (h p r)
theorem no_valid_not_no_person : (Nonempty Unit) ∧ (∀ _ : Unit, ¬ False) :=
  ⟨⟨()⟩, fun _ f => f⟩
theorem valid_without_report : Sound (fun _ : Unit => False) (fun _ => True) :=
  fun _ => False.elim
theorem report_without_valid_not_sound :
    ¬ Sound (fun _ : Unit => True) (fun _ => False) := fun h => h () trivial
def Permit (qual authority : Prop) : Prop := qual ∧ authority
theorem qualification_not_permission : ¬ Permit True False := fun h => h.2
theorem permission_needs_both {q a : Prop} (h : Permit q a) : q ∧ a := h

def KnownAbsent (o : Option Bool) : Prop := o = some false
theorem missing_not_absent : ¬ KnownAbsent none := by
  intro h
  change (none : Option Bool) = some false at h
  cases h
theorem observed_false_absent : KnownAbsent (some false) := rfl
theorem known_absence_sound {o : Option Bool} {actual : Bool}
    (h : ∀ v, o = some v → actual = v) (n : KnownAbsent o) : actual = false :=
  h false n

def Joint (d s : W → Prop) : Prop := ∃ w, d w ∧ s w
theorem joint_each {d s : W → Prop} (h : Joint d s) :
    (∃ w, d w) ∧ (∃ w, s w) := by
  obtain ⟨w, hd, hs⟩ := h
  exact ⟨⟨w,hd⟩,⟨w,hs⟩⟩
theorem each_not_joint :
    (∃ w : Bool, w = true) ∧ (∃ w : Bool, w = false) ∧
    ¬ Joint (fun w : Bool => w = true) (fun w => w = false) := by
  refine ⟨⟨true,rfl⟩,⟨false,rfl⟩,?_⟩
  rintro ⟨w, ht,hf⟩
  cases w <;> contradiction
theorem some_buddha_joint {d s b : W → Prop}
    (h : ∀ w, StrongBuddha (d w) (s w) (b w))
    (e : ∃ w, b w) : Joint d s := by
  obtain ⟨w,hw⟩ := e
  exact ⟨w,h w hw⟩
theorem joint_without_buddha :
    Joint (fun _ : Unit => True) (fun _ => True) ∧ ¬ (∃ _ : Unit, False) :=
  ⟨⟨(),trivial,trivial⟩,fun ⟨_,h⟩ => h⟩

-- Current validity and past support are distinct typing choices.
theorem current_truth_needed {t d b s : Nat → Prop}
    (hd : ∀ n, DharmaBridge (t n) (d n))
    (hb : ∀ n, StrongBuddha (d n) (s n) (b n))
    {n : Nat} (h : b n) : t n := strong_truth (hd n) (hb n) h
theorem past_not_current :
    (∃ n : Nat, n < 1 ∧ n = 0) ∧ ¬ (1 = 0) :=
  ⟨⟨0,by decide,rfl⟩,by decide⟩
theorem historical_bridge_not_current :
    (∀ n : Nat, (n = 1) → ∃ k : Nat, k ≤ n ∧ k = 0) ∧
    (1 = 1) ∧ ¬ (1 = 0) :=
  ⟨fun n _ => ⟨0,Nat.zero_le n,rfl⟩, rfl,by decide⟩

-- Acyclic grounded support for a particular proof system.
inductive Node where | truth | dharma | sangha | buddha deriving DecidableEq
inductive Grounded (rootT rootS : Prop) : Node → Prop where
  | truth : rootT → Grounded rootT rootS .truth
  | sangha : rootS → Grounded rootT rootS .sangha
  | dharma : Grounded rootT rootS .truth → Grounded rootT rootS .dharma
  | buddha : Grounded rootT rootS .dharma → Grounded rootT rootS .sangha →
      Grounded rootT rootS .buddha
variable {rT rS : Prop}
theorem truth_grounded_iff : Grounded rT rS .truth ↔ rT := by
  constructor
  · intro h; cases h with | truth t => exact t
  · exact Grounded.truth
theorem sangha_grounded_iff : Grounded rT rS .sangha ↔ rS := by
  constructor
  · intro h; cases h with | sangha t => exact t
  · exact Grounded.sangha
theorem dharma_grounded_iff : Grounded rT rS .dharma ↔ rT := by
  constructor
  · intro h; cases h with | dharma t => exact truth_grounded_iff.mp t
  · intro h; exact Grounded.dharma (Grounded.truth h)
theorem buddha_grounded_iff : Grounded rT rS .buddha ↔ rT ∧ rS := by
  constructor
  · intro h
    cases h with | buddha d s => exact ⟨dharma_grounded_iff.mp d,sangha_grounded_iff.mp s⟩
  · intro h; exact Grounded.buddha (dharma_grounded_iff.mpr h.1) (Grounded.sangha h.2)
theorem no_root_truth_no_grounded_buddha (n : ¬ rT) : ¬ Grounded rT rS .buddha :=
  fun h => n (buddha_grounded_iff.mp h).1
theorem no_root_sangha_no_grounded_buddha (n : ¬ rS) : ¬ Grounded rT rS .buddha :=
  fun h => n (buddha_grounded_iff.mp h).2
theorem root_support_monotone {t s t' s' : Prop} (ht : t → t') (hs : s → s')
    (h : Grounded t s .buddha) : Grounded t' s' .buddha :=
  buddha_grounded_iff.mpr ⟨ht (buddha_grounded_iff.mp h).1,hs (buddha_grounded_iff.mp h).2⟩
theorem mere_labels_not_grounded : (True ∧ True ∧ True) ∧ ¬ Grounded False False .buddha :=
  ⟨⟨trivial,trivial,trivial⟩, no_root_truth_no_grounded_buddha id⟩

-- Negative form is constructively weaker than explicit disjunctive evidence.
def NegativeBuddha (D S B : Prop) : Prop := (¬ D ∧ ¬ S) → ¬ B
theorem weak_to_negative (h : WeakBuddha D S B) : NegativeBuddha D S B :=
  fun n => no_two_no_buddha h n.1 n.2
theorem negative_chain (hd : DharmaBridge T D) (hb : NegativeBuddha D S B)
    (nt : ¬ T) (ns : ¬ S) : ¬ B :=
  hb ⟨no_truth_no_dharma hd nt,ns⟩
theorem negative_double_neg (hb : NegativeBuddha D S B) (b : B) :
    ¬ ¬ (D ∨ S) := fun n => hb ⟨fun d => n (Or.inl d),fun s => n (Or.inr s)⟩ b
theorem double_neg_negative (h : B → ¬ ¬ (D ∨ S)) : NegativeBuddha D S B :=
  fun n b => h b (fun ds => ds.elim n.1 n.2)
theorem named_but_not_qualified :
    (∃ _ : Unit, True) ∧ ¬ (∃ _ : Unit, False) :=
  ⟨⟨(),trivial⟩,fun ⟨_,h⟩ => h⟩
theorem local_bridge_not_global :
    (∀ w : Bool, w = true → DharmaBridge False (w = false)) ∧
    ¬ (∀ w : Bool, DharmaBridge False (w = false)) := by
  constructor
  · intro w ht hf
    rw [ht] at hf
    cases hf
  · intro h; exact h false rfl
inductive CycleNode where | b | d | s
inductive CycleDerivation : CycleNode → Prop where
  | bd : CycleDerivation .b → CycleDerivation .d
  | ds : CycleDerivation .d → CycleDerivation .s
  | sb : CycleDerivation .s → CycleDerivation .b
theorem unsupported_cycle_no_derivation {n : CycleNode} (h : CycleDerivation n) : False := by
  induction h <;> assumption
theorem cycle_true_valuation : (True ↔ True) ∧ (True ↔ True) ∧ (True ↔ True) :=
  ⟨Iff.rfl,Iff.rfl,Iff.rfl⟩
theorem cycle_false_valuation : (False ↔ False) ∧ (False ↔ False) ∧ (False ↔ False) :=
  ⟨Iff.rfl,Iff.rfl,Iff.rfl⟩

theorem negative_only_chain (hd : ¬ T → ¬ D)
    (hb : NegativeBuddha D S B) (nt : ¬ T) (ns : ¬ S) : ¬ B :=
  hb ⟨hd nt,ns⟩
theorem dharma_negative_double_neg (h : ¬ T → ¬ D) (d : D) : ¬ ¬ T :=
  fun nt => h nt d
theorem dharma_positive_classical (h : ¬ T → ¬ D) : DharmaBridge T D := by
  classical
  intro d
  exact Classical.byContradiction (fun nt => h nt d)

#print axioms no_truth_no_dharma
#print axioms no_two_no_buddha
#print axioms no_truth_no_sangha
#print axioms weak_necessity
#print axioms strong_implies_weak
#print axioms strong_dharma
#print axioms strong_sangha
#print axioms strong_truth
#print axioms strong_loss_truth
#print axioms strong_loss_sangha
#print axioms negative_bridge_classical
#print axioms weak_allows_sangha_only
#print axioms weak_allows_dharma_only
#print axioms weak_not_strong
#print axioms both_not_sufficient
#print axioms truth_not_dharma
#print axioms bridge_essential
#print axioms complete_each
#print axioms missing_one_not_complete
#print axioms missing_truth_no_dharma
#print axioms incomplete_has_missing
#print axioms absence_not_all_absent
#print axioms sound_report
#print axioms absence_no_sound_report
#print axioms no_valid_not_no_person
#print axioms valid_without_report
#print axioms report_without_valid_not_sound
#print axioms qualification_not_permission
#print axioms permission_needs_both
#print axioms missing_not_absent
#print axioms observed_false_absent
#print axioms known_absence_sound
#print axioms joint_each
#print axioms each_not_joint
#print axioms some_buddha_joint
#print axioms joint_without_buddha
#print axioms current_truth_needed
#print axioms past_not_current
#print axioms historical_bridge_not_current
#print axioms truth_grounded_iff
#print axioms sangha_grounded_iff
#print axioms dharma_grounded_iff
#print axioms buddha_grounded_iff
#print axioms no_root_truth_no_grounded_buddha
#print axioms no_root_sangha_no_grounded_buddha
#print axioms root_support_monotone
#print axioms mere_labels_not_grounded
#print axioms weak_to_negative
#print axioms negative_chain
#print axioms negative_double_neg
#print axioms double_neg_negative
#print axioms named_but_not_qualified
#print axioms local_bridge_not_global
#print axioms unsupported_cycle_no_derivation
#print axioms cycle_true_valuation
#print axioms cycle_false_valuation
#print axioms negative_only_chain
#print axioms dharma_negative_double_neg
#print axioms dharma_positive_classical

end Madhyamaka.Ch24V30
