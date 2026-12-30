import Lean
/- MMK 25.3: evidence about negative predicates and correction of a mistaken report.
   The six synthetic coordinates are not a definition of nirvāṇa.
   A truth bit, belief bit, report channel and fear bit are deliberately separate. -/
namespace Madhyamaka.Ch25V03
#eval Lean.versionString
abbrev Profile := Fin 6 → Bool
abbrev Report := Fin 6 → Option Bool
def AllNegative (p : Profile) : Prop := ∀ i, p i = false
def NegativeEvidence (o : Report) : Prop := ∀ i, o i = some false
def Sound (p : Profile) (o : Report) : Prop :=
  ∀ i b, o i = some b → p i = b
def Complete (o : Report) : Prop := ∀ i, ∃ b, o i = some b
theorem negative_sound (h : Sound p o) (e : NegativeEvidence o) : AllNegative p :=
  fun i => h i false (e i)
theorem negative_complete (h : NegativeEvidence o) : Complete o := fun i => ⟨false,h i⟩
theorem complete_negative (h : Sound p o) (c : Complete o) (n : AllNegative p) : NegativeEvidence o := by
  intro i
  obtain ⟨b,e⟩ := c i
  have k := h i b e
  rw [n i] at k
  rw [e,← k]
theorem negative_iff (h : Sound p o) (c : Complete o) :
    NegativeEvidence o ↔ AllNegative p := ⟨negative_sound h,complete_negative h c⟩
def Compatible (o : Report) (p : Profile) : Prop := Sound p o
def Supported (C : Profile → Prop) : Prop := ∀ p, C p → AllNegative p
theorem support_truth (h : Supported C) (m : C p) : AllNegative p := h p m
theorem negative_support (h : NegativeEvidence o) : Supported (Compatible o) :=
  fun _ m => negative_sound m h
theorem support_restrict (h : Supported C) (i : ∀ p, D p → C p) : Supported D :=
  fun p e => h p (i p e)
theorem empty_support : Supported (fun _ => False) := fun _ h => False.elim h
def zero : Profile := fun _ => false
def spike (k : Fin 6) : Profile := fun i => if i = k then true else false
def blank : Report := fun _ => none
theorem zero_negative : AllNegative zero := fun _ => rfl
theorem spike_pos (k : Fin 6) : spike k k = true := by simp [spike]
theorem spike_not_negative (k : Fin 6) : ¬ AllNegative (spike k) := by
  intro h
  have z := h k
  rw [spike_pos] at z
  contradiction
theorem blank_sound (p : Profile) : Sound p blank := by
  intro i b e
  contradiction
theorem blank_not_complete : ¬ Complete blank := by
  intro h
  obtain ⟨b,e⟩ := h 0
  contradiction
theorem blank_not_negative : ¬ NegativeEvidence blank := by
  intro h
  have e := h 0
  contradiction
theorem blank_possible_and_not : Compatible blank zero ∧ Compatible blank (spike 0) :=
  ⟨blank_sound zero,blank_sound (spike 0)⟩
theorem blank_not_supported : ¬ Supported (Compatible blank) := by
  intro h
  exact spike_not_negative 0 (h (spike 0) (blank_sound _))
def mask (m : Profile) (p : Profile) : Report := fun i => if m i then some (p i) else none
theorem mask_sound (m p : Profile) : Sound p (mask m p) := by
  intro i b e
  cases h : m i
  · simp [mask,h] at e
  · exact Option.some.inj (by simpa [mask,h] using e)
theorem mask_full_complete (h : ∀ i, m i = true) (p : Profile) : Complete (mask m p) :=
  fun i => ⟨p i, by simp [mask,h i]⟩
theorem mask_missing_not_complete (h : m k = false) (p : Profile) : ¬ Complete (mask m p) := by
  intro c
  obtain ⟨b,e⟩ := c k
  simp [mask,h] at e
theorem mask_missing_same (h : m k = false) : mask m zero = mask m (spike k) := by
  funext i
  by_cases e : i = k
  · subst i
    simp [mask,h]
  · simp [mask,zero,spike,e]
theorem mask_missing_not_supported (h : m k = false) : ¬ Supported (Compatible (mask m zero)) := by
  intro c
  have s : Compatible (mask m zero) (spike k) := by
    rw [mask_missing_same h]
    exact mask_sound _ _
  exact spike_not_negative k (c _ s)
theorem mask_full_support (h : ∀ i, m i = true) : Supported (Compatible (mask m zero)) := by
  apply negative_support
  intro i
  simp [mask,h i,zero]
theorem mask_missing_no_classifier (h : m k = false) :
    ¬ ∃ f : Report → Bool, ∀ p, f (mask m p) = true ↔ AllNegative p := by
  rintro ⟨f,c⟩
  have e := (c zero).mpr zero_negative
  rw [mask_missing_same h] at e
  exact spike_not_negative k ((c (spike k)).mp e)
theorem mask_full_classifier (h : ∀ i, m i = true) :
    ∃ f : Report → Bool, ∀ p, f (mask m p) = true ↔ AllNegative p := by
  classical
  let f : Report → Bool := fun o => if NegativeEvidence o then true else false
  refine ⟨f,?_⟩
  intro p
  have e := negative_iff (mask_sound m p) (mask_full_complete h p)
  simp [f,e]
theorem mask_support_iff_full (m : Profile) :
    Supported (Compatible (mask m zero)) ↔ ∀ i, m i = true := by
  constructor
  · intro h i
    cases e : m i
    · exact False.elim (mask_missing_not_supported e h)
    · rfl
  · exact mask_full_support
theorem mask_classifier_iff_full (m : Profile) :
    (∃ f : Report → Bool, ∀ p, f (mask m p) = true ↔ AllNegative p) ↔ ∀ i, m i = true := by
  constructor
  · intro h i
    cases e : m i
    · exact False.elim (mask_missing_no_classifier e h)
    · rfl
  · exact mask_full_classifier
structure State where
  actual : Bool
  belief : Bool
  fear : Bool
  useBelief : Bool
def reading (s : State) : Bool := if s.useBelief then s.belief else s.actual
def Correction (s t : State) : Prop :=
  s.actual = t.actual ∧ s.belief ≠ s.actual ∧ t.belief = t.actual
def Loss (s t : State) : Prop := s.actual = true ∧ t.actual = false
def FearGone (s t : State) : Prop := s.fear = true ∧ t.fear = false
def ReportDrop (s t : State) : Prop := reading s = true ∧ reading t = false
def Trace (s t : State) : Bool × Bool := (reading s,reading t)
def rectify (s : State) : State := { s with belief := s.actual }
theorem rectify_actual (s : State) : (rectify s).actual = s.actual := rfl
theorem rectify_belief (s : State) : (rectify s).belief = s.actual := rfl
theorem rectify_fear (s : State) : (rectify s).fear = s.fear := rfl
theorem rectify_correction (h : s.belief ≠ s.actual) : Correction s (rectify s) := ⟨rfl,h,rfl⟩
theorem correction_no_loss (h : Correction s t) : ¬ Loss s t := by
  intro k
  have e := h.1
  rw [k.1,k.2] at e
  contradiction
theorem loss_no_correction (h : Loss s t) : ¬ Correction s t := fun c => correction_no_loss c h
theorem rectify_no_loss (s : State) : ¬ Loss s (rectify s) := by
  intro h
  have e := (rectify_actual s).symm
  rw [h.1,h.2] at e
  contradiction
theorem rectify_no_fear_gone (s : State) : ¬ FearGone s (rectify s) := by
  intro h
  have e := (rectify_fear s).symm
  rw [h.1,h.2] at e
  contradiction
theorem actual_reading (h : s.useBelief = false) : reading s = s.actual := by simp [reading,h]
theorem belief_reading (h : s.useBelief = true) : reading s = s.belief := by simp [reading,h]
theorem faithful_drop_loss (h : ReportDrop s t) (a : reading s = s.actual)
    (b : reading t = t.actual) : Loss s t := ⟨a.symm.trans h.1,b.symm.trans h.2⟩
theorem faithful_drop_refutes_correction (h : ReportDrop s t) (a : reading s = s.actual)
    (b : reading t = t.actual) : ¬ Correction s t := loss_no_correction (faithful_drop_loss h a b)
def misread : State := ⟨false,true,true,true⟩
def clear : State := ⟨false,false,false,true⟩
def stillAfraid : State := ⟨false,false,true,true⟩
def realSource : State := ⟨true,true,true,true⟩
def switchOnly : State := ⟨false,true,true,false⟩
def lostButBelieved : State := ⟨false,true,true,true⟩
theorem mistaken_correction : Correction misread clear := ⟨rfl,by decide,rfl⟩
theorem corrected_afraid : Correction misread stillAfraid := ⟨rfl,by decide,rfl⟩
theorem initial_fear_cleared : FearGone misread clear := ⟨rfl,rfl⟩
theorem remaining_fear : ¬ FearGone misread stillAfraid := by
  intro h
  exact Bool.noConfusion h.2
theorem real_loss : Loss realSource clear := ⟨rfl,rfl⟩
theorem corrected_drop : ReportDrop misread clear := ⟨rfl,rfl⟩
theorem loss_drop : ReportDrop realSource clear := ⟨rfl,rfl⟩
theorem switched_drop : ReportDrop misread switchOnly := ⟨rfl,rfl⟩
theorem switch_no_correction : ¬ Correction misread switchOnly := by
  intro h
  exact Bool.noConfusion h.2.2
theorem switch_no_loss : ¬ Loss misread switchOnly := by
  intro h
  exact Bool.noConfusion h.1
theorem same_trace_three :
    Trace misread clear = Trace realSource clear ∧ Trace misread clear = Trace misread switchOnly := ⟨rfl,rfl⟩
theorem trace_no_loss_classifier :
    ¬ ∃ f : Bool × Bool → Bool, ∀ s t, f (Trace s t) = true ↔ Loss s t := by
  rintro ⟨f,h⟩
  have e := (h realSource clear).mpr real_loss
  rw [← same_trace_three.1] at e
  exact correction_no_loss mistaken_correction ((h misread clear).mp e)
theorem trace_no_correction_classifier :
    ¬ ∃ f : Bool × Bool → Bool, ∀ s t, f (Trace s t) = true ↔ Correction s t := by
  rintro ⟨f,h⟩
  have e := (h misread clear).mpr mistaken_correction
  rw [same_trace_three.2] at e
  exact switch_no_correction ((h misread switchOnly).mp e)
theorem trace_no_fear_classifier :
    ¬ ∃ f : Bool × Bool → Bool, ∀ s t, f (Trace s t) = true ↔ FearGone s t := by
  rintro ⟨f,h⟩
  have e := (h misread clear).mpr initial_fear_cleared
  have k : Trace misread clear = Trace misread stillAfraid := rfl
  rw [k] at e
  exact remaining_fear ((h misread stillAfraid).mp e)
theorem lost_but_report_persists : Loss realSource lostButBelieved ∧ ¬ ReportDrop realSource lostButBelieved := by
  exact ⟨⟨rfl,rfl⟩,fun h => Bool.noConfusion h.2⟩
def revise (s : State) (b : Bool) : State := { s with belief := b }
theorem revise_same_actual (s : State) (b : Bool) : (revise s b).actual = s.actual := rfl
theorem revise_correction_iff (h : s.belief ≠ s.actual) (b : Bool) :
    Correction s (revise s b) ↔ b = s.actual :=
  ⟨fun c => c.2.2,fun e => ⟨rfl,h,e⟩⟩
theorem wrong_revision_not_correction (h : b ≠ s.actual) :
    ¬ Correction s (revise s b) := fun c => h c.2.2
theorem reified_revision_counterexample :
    (revise clear true).actual = clear.actual ∧
    (revise clear true).belief ≠ (revise clear true).actual :=
  ⟨rfl,by decide⟩
theorem correction_not_irreversible :
    Correction misread clear ∧ (revise clear true).belief ≠ (revise clear true).actual :=
  ⟨mistaken_correction,reified_revision_counterexample.2⟩
def Certified (C : Profile → Prop) : Prop := (∃ p, C p) ∧ Supported C
theorem certified_truth (h : Certified C) (actual : C p) : AllNegative p := support_truth h.2 actual
theorem certified_not_empty : ¬ Certified (fun _ => False) := by
  rintro ⟨⟨_,v⟩,_⟩
  exact v
theorem nonempty_wrong_candidate : Certified (fun p => p = zero) ∧ ¬ AllNegative (spike 0) := by
  refine ⟨⟨⟨zero,rfl⟩,?_⟩,spike_not_negative 0⟩
  intro p h
  rw [h]
  exact zero_negative
theorem drop_correction_three_bits (h : ReportDrop s t) :
    Correction s t ↔ s.actual = false ∧ t.actual = false ∧ t.belief = false := by
  constructor
  · intro c
    have n : s.actual ≠ true := by
      intro hs
      have ht : t.actual = true := c.1.symm.trans hs
      have hb : t.belief = true := c.2.2.trans ht
      have hr : reading t = true := by simp [reading,hb,ht]
      rw [h.2] at hr
      contradiction
    have hs : s.actual = false := by
      cases e : s.actual
      · rfl
      · exact False.elim (n e)
    have ht := c.1.symm.trans hs
    exact ⟨hs,ht,c.2.2.trans ht⟩
  · rintro ⟨hs,ht,hb⟩
    have sb : s.belief = true := by
      cases e : s.useBelief
      · have hr := h.1
        simp [reading,e,hs] at hr
      · simpa [reading,e] using h.1
    refine ⟨hs.trans ht.symm,?_,hb.trans ht.symm⟩
    rw [sb,hs]
    decide
#print axioms negative_sound
#print axioms negative_complete
#print axioms complete_negative
#print axioms negative_iff
#print axioms support_truth
#print axioms negative_support
#print axioms support_restrict
#print axioms empty_support
#print axioms zero_negative
#print axioms spike_pos
#print axioms spike_not_negative
#print axioms blank_sound
#print axioms blank_not_complete
#print axioms blank_not_negative
#print axioms blank_possible_and_not
#print axioms blank_not_supported
#print axioms mask_sound
#print axioms mask_full_complete
#print axioms mask_missing_not_complete
#print axioms mask_missing_same
#print axioms mask_missing_not_supported
#print axioms mask_full_support
#print axioms mask_missing_no_classifier
#print axioms mask_full_classifier
#print axioms mask_support_iff_full
#print axioms mask_classifier_iff_full
#print axioms rectify_actual
#print axioms rectify_belief
#print axioms rectify_fear
#print axioms rectify_correction
#print axioms correction_no_loss
#print axioms loss_no_correction
#print axioms rectify_no_loss
#print axioms rectify_no_fear_gone
#print axioms actual_reading
#print axioms belief_reading
#print axioms faithful_drop_loss
#print axioms faithful_drop_refutes_correction
#print axioms mistaken_correction
#print axioms corrected_afraid
#print axioms initial_fear_cleared
#print axioms remaining_fear
#print axioms real_loss
#print axioms corrected_drop
#print axioms loss_drop
#print axioms switched_drop
#print axioms switch_no_correction
#print axioms switch_no_loss
#print axioms same_trace_three
#print axioms trace_no_loss_classifier
#print axioms trace_no_correction_classifier
#print axioms trace_no_fear_classifier
#print axioms lost_but_report_persists
#print axioms revise_same_actual
#print axioms revise_correction_iff
#print axioms wrong_revision_not_correction
#print axioms reified_revision_counterexample
#print axioms correction_not_irreversible
#print axioms certified_truth
#print axioms certified_not_empty
#print axioms nonempty_wrong_candidate
#print axioms drop_correction_three_bits
end Madhyamaka.Ch25V03
