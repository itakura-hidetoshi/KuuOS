import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch25V17

-- Four operational labels for two independent Boolean predicates.
-- Not a definition of tathagata, nirvana, or catuskoti.
inductive Corner where
  | onlyFirst | onlySecond | both | neither
  deriving DecidableEq, Repr
def classify : Bool → Bool → Corner
  | true,false => .onlyFirst
  | false,true => .onlySecond
  | true,true => .both
  | false,false => .neither
def Claimed (r : Option Corner) (c : Corner) : Prop := r = some c
def Abstains (r : Option Corner) : Prop := r = none

theorem classify_first : classify true false = .onlyFirst := rfl
theorem classify_second : classify false true = .onlySecond := rfl
theorem classify_both : classify true true = .both := rfl
theorem classify_neither : classify false false = .neither := rfl
theorem classify_surj (c : Corner) : ∃ a b : Bool, classify a b = c := by
  cases c
  · exact ⟨true,false,rfl⟩
  · exact ⟨false,true,rfl⟩
  · exact ⟨true,true,rfl⟩
  · exact ⟨false,false,rfl⟩
theorem classify_injective {a b x y : Bool} (h : classify a b = classify x y) :
    a = x ∧ b = y := by
  cases a <;> cases b <;> cases x <;> cases y <;> simp [classify] at h ⊢
theorem abstains_iff_none (r : Option Corner) :
    Abstains r ↔ ∀ c, ¬ Claimed r c := by
  cases r with
  | none => simp [Abstains,Claimed]
  | some c =>
    constructor
    · simp [Abstains]
    · intro h
      exact False.elim (h c rfl)
theorem none_claims_no_corner (c : Corner) : ¬ Claimed none c := by simp [Claimed]
theorem none_not_neither : ¬ Claimed none .neither := none_claims_no_corner _
theorem some_not_abstain (c : Corner) : ¬ Abstains (some c) := by simp [Abstains]
theorem claim_unique {r : Option Corner} {c d : Corner} (h : Claimed r c) (g : Claimed r d) : c = d :=
  Option.some.inj (h.symm.trans g)
theorem abstention_not_all_false (c : Corner) :
    ∃ a b, Abstains none ∧ classify a b = c := by
  obtain ⟨a,b,h⟩ := classify_surj c
  exact ⟨a,b,rfl,h⟩

-- All objects in this finite analogy existed at the earlier observation.
-- same = original still present; other = some different object present.
structure After where
  same : Bool
  other : Bool
  deriving DecidableEq, Repr
def appearance (w : After) : Bool := w.same || w.other
def observe (openWindow : Bool) (w : After) : Option Bool :=
  if openWindow then some (appearance w) else none
def identityProbe (openWindow : Bool) (w : After) : Option Bool :=
  if openWindow then some w.same else none
def trace (openWindow : Bool) (w : After) : Option Bool × Option Bool :=
  (some true, observe openWindow w)
def survives : After := ⟨true,false⟩
def replaced : After := ⟨false,true⟩
def vanished : After := ⟨false,false⟩

theorem observation_closed (w : After) : observe false w = none := rfl
theorem observation_open (w : After) : observe true w = some (appearance w) := rfl
theorem identity_closed (w : After) : identityProbe false w = none := rfl
theorem identity_open (w : After) : identityProbe true w = some w.same := rfl
theorem appearance_absent_iff (w : After) : appearance w = false ↔ w.same = false ∧ w.other = false := by
  cases w with | mk a b => cases a <;> cases b <;> simp [appearance]
theorem appearance_positive_iff (w : After) : appearance w = true ↔ w.same = true ∨ w.other = true := by
  cases w with | mk a b => cases a <;> cases b <;> simp [appearance]
theorem original_implies_visible (w : After) (h : w.same = true) : appearance w = true :=
  (appearance_positive_iff w).mpr (Or.inl h)
theorem sound_negative_excludes_original (w : After) (h : observe true w = some false) : w.same = false :=
  ((appearance_absent_iff w).mp (Option.some.inj h)).1
theorem sound_negative_excludes_other (w : After) (h : observe true w = some false) : w.other = false :=
  ((appearance_absent_iff w).mp (Option.some.inj h)).2
theorem closed_survival_alias : trace false survives = trace false vanished := rfl
theorem closed_survival_diff : survives.same ≠ vanished.same := by decide
theorem open_replacement_alias : trace true survives = trace true replaced := rfl
theorem open_replacement_diff : survives.same ≠ replaced.same := by decide
theorem closed_no_survival_classifier :
    ¬ ∃ f : Option Bool × Option Bool → Bool, ∀ w, f (trace false w) = w.same := by
  rintro ⟨f,h⟩
  exact closed_survival_diff ((h survives).symm.trans (h vanished))
theorem open_no_survival_classifier :
    ¬ ∃ f : Option Bool × Option Bool → Bool, ∀ w, f (trace true w) = w.same := by
  rintro ⟨f,h⟩
  exact open_replacement_diff ((h survives).symm.trans (h replaced))
theorem same_positive_different_identity :
    observe true survives = some true ∧ observe true replaced = some true ∧ survives.same ≠ replaced.same :=
  ⟨rfl,rfl,open_replacement_diff⟩
theorem identity_separates {w v : After} (h : identityProbe true w = identityProbe true v) :
    w.same = v.same := Option.some.inj h
theorem identity_not_complete_world :
    ∃ w v : After, identityProbe true w = identityProbe true v ∧ w ≠ v := by
  refine ⟨⟨true,false⟩,⟨true,true⟩,rfl,?_⟩
  intro h
  have e := congrArg After.other h
  cases e
theorem appearance_identity_not_complete_world :
    ∃ w v : After, observe true w = observe true v ∧ identityProbe true w = identityProbe true v ∧ w ≠ v := by
  refine ⟨⟨true,false⟩,⟨true,true⟩,rfl,rfl,?_⟩
  intro h
  have e := congrArg After.other h
  cases e
theorem open_no_corner_classifier :
    ¬ ∃ f : Option Bool → Corner, ∀ w : After, f (observe true w) = classify w.same w.other := by
  rintro ⟨f,h⟩
  have e := (h survives).symm.trans (h replaced)
  cases e

-- Sound observations are constraints, and missing is not false.
def Fits (o : Option Bool) (b : Bool) : Prop :=
  ∀ x, o = some x → x = b
def Compatible (sig id : Option Bool) (w : After) : Prop :=
  Fits sig (appearance w) ∧ Fits id w.same
def Uniform (sig id : Option Bool) (v : Bool) : Prop :=
  (∃ w, Compatible sig id w) ∧ ∀ w, Compatible sig id w → w.same = v
def decideSame (sig id : Option Bool) : Option Bool :=
  match id with
  | some b => some b
  | none => if sig = some false then some false else none

theorem fits_none (b : Bool) : Fits none b := by intro x h; cases h
theorem fits_some {x b : Bool} : Fits (some x) b ↔ x = b := by
  constructor
  · intro h; exact h x rfl
  · intro e y h; exact (Option.some.inj h).symm.trans e
theorem compatible_no_data (w : After) : Compatible none none w :=
  ⟨fits_none _,fits_none _⟩
theorem decision_sound {sig id : Option Bool} {w : After} {v : Bool}
    (h : Compatible sig id w) (d : decideSame sig id = some v) : w.same = v := by
  cases id with
  | some i =>
    have ei := fits_some.mp h.2
    exact ei.symm.trans (Option.some.inj d)
  | none =>
    cases sig with
    | none => cases d
    | some s =>
      cases s with
      | true => cases d
      | false =>
        have e := fits_some.mp h.1
        have v0 : false = v := Option.some.inj d
        exact ((appearance_absent_iff w).mp e.symm).1.trans v0
theorem both_missing_ambiguous :
    Compatible none none survives ∧ Compatible none none vanished ∧ survives.same ≠ vanished.same :=
  ⟨compatible_no_data _,compatible_no_data _,closed_survival_diff⟩
theorem appearance_only_ambiguous :
    Compatible (some true) none survives ∧ Compatible (some true) none replaced ∧ survives.same ≠ replaced.same :=
  ⟨⟨fits_some.mpr rfl,fits_none _⟩,⟨fits_some.mpr rfl,fits_none _⟩,open_replacement_diff⟩
theorem decision_incomplete_iff {sig id : Option Bool} :
    decideSame sig id = none ↔ id = none ∧ (sig = none ∨ sig = some true) := by
  cases id with
  | none => cases sig with
    | none => simp [decideSame]
    | some s => cases s <;> simp [decideSame]
  | some i => simp [decideSame]
theorem unknown_ambiguous {sig id : Option Bool} (h : decideSame sig id = none) :
    ∃ w v, Compatible sig id w ∧ Compatible sig id v ∧ w.same ≠ v.same := by
  obtain ⟨hi,hs⟩ := decision_incomplete_iff.mp h
  rw [hi]
  rcases hs with e|e
  · rw [e]; exact ⟨survives,vanished,both_missing_ambiguous⟩
  · rw [e]; exact ⟨survives,replaced,appearance_only_ambiguous⟩
theorem unknown_no_uniform {sig id : Option Bool} (h : decideSame sig id = none) (v : Bool) :
    ¬ Uniform sig id v := by
  intro u
  obtain ⟨x,y,hx,hy,e⟩ := unknown_ambiguous h
  exact e ((u.2 x hx).trans (u.2 y hy).symm)
theorem uniform_iff_decision {sig id : Option Bool} {v : Bool}
    (existsWorld : ∃ w, Compatible sig id w) :
    Uniform sig id v ↔ decideSame sig id = some v := by
  constructor
  · intro u
    cases e : decideSame sig id with
    | none => exact False.elim (unknown_no_uniform e v u)
    | some b =>
      obtain ⟨w,hw⟩ := existsWorld
      have h : b = v := (decision_sound hw e).symm.trans (u.2 w hw)
      rw [h]
  · intro e
    exact ⟨existsWorld,fun w h => decision_sound h e⟩
theorem conflicting_signals_no_world : ¬ ∃ w, Compatible (some false) (some true) w := by
  rintro ⟨w,h,g⟩
  have e := (appearance_absent_iff w).mp (fits_some.mp h).symm
  have f := fits_some.mp g
  cases (f.trans e.1)
theorem contradiction_not_uniform (v : Bool) : ¬ Uniform (some false) (some true) v :=
  fun h => conflicting_signals_no_world h.1
theorem contradiction_may_emit_value :
    decideSame (some false) (some true) = some true := rfl
-- decision_sound alone can be vacuous in an empty candidate set.
theorem contradiction_requires_separate_check :
    decideSame (some false) (some true) = some true ∧ ¬ Uniform (some false) (some true) true :=
  ⟨contradiction_may_emit_value,contradiction_not_uniform _⟩

-- Time and reference tags must be retained independently of content.
abbrev History := Bool → Bool → Bool
structure Sample where
  time : Bool
  refTag : Bool
  reading : Option Bool

def Sound (w : History) (s : Sample) : Prop := Fits s.reading (w s.time s.refTag)

theorem aligned_sample {w : History} {s : Sample} {t r b : Bool}
    (h : Sound w s) (ht : s.time = t) (hr : s.refTag = r) (e : s.reading = some b) :
    w t r = b := by
  have q := h b e
  rw [ht,hr] at q
  exact q.symm
theorem transfer_iff_same_tags (t r u v : Bool) :
    (∀ w : History, w t r = w u v) ↔ t = u ∧ r = v := by
  constructor
  · intro h
    exact ⟨h (fun t _ => t),h (fun _ r => r)⟩
  · rintro ⟨rfl,rfl⟩ w
    rfl
theorem time_erasure_counterexample :
    ∃ w : History, Sound w ⟨true,false,some true⟩ ∧ w false false = false := by
  exact ⟨fun t _ => t,fits_some.mpr rfl,rfl⟩
theorem reference_erasure_counterexample :
    ∃ w : History, Sound w ⟨true,true,some true⟩ ∧ w true false = false := by
  exact ⟨fun _ r => r,fits_some.mpr rfl,rfl⟩
theorem missing_sample_sound (w : History) (t r : Bool) : Sound w ⟨t,r,none⟩ := fits_none _
theorem same_missing_different_world :
    ∃ w v : History, Sound w ⟨true,true,none⟩ ∧ Sound v ⟨true,true,none⟩ ∧
      w true true ≠ v true true := by
  refine ⟨fun _ _ => false,fun _ _ => true,fits_none _,fits_none _,?_⟩
  decide
theorem same_prior_different_later :
    ∃ w v : History, w false false = v false false ∧ w true false ≠ v true false := by
  refine ⟨fun _ _ => false,fun t _ => t,rfl,?_⟩
  decide
theorem prior_only_no_future_classifier :
    ¬ ∃ f : Bool → Bool, ∀ w : History, f (w false false) = w true false := by
  rintro ⟨f,h⟩
  obtain ⟨w,v,e,n⟩ := same_prior_different_later
  exact n ((h w).symm.trans ((congrArg f e).trans (h v)))
-- Independent feasibility guard. Do not confuse conflicting evidence with HOLD.
def conflict (sig id : Option Bool) : Bool :=
  (sig == some false) && (id == some true)
inductive Decision where
  | conflict | hold | known (b : Bool)
  deriving DecidableEq, Repr
def certifySame (sig id : Option Bool) : Decision :=
  if conflict sig id then .conflict else
    match decideSame sig id with
    | none => .hold
    | some b => .known b
theorem conflict_iff (sig id : Option Bool) :
    conflict sig id = true ↔ sig = some false ∧ id = some true := by
  cases sig <;> cases id <;> simp [conflict]
theorem feasible_iff (sig id : Option Bool) :
    (∃ w, Compatible sig id w) ↔ conflict sig id = false := by
  constructor
  · intro h
    cases e : conflict sig id with
    | false => rfl
    | true =>
      obtain ⟨a,b⟩ := (conflict_iff sig id).mp e
      rw [a,b] at h
      exact False.elim (conflicting_signals_no_world h)
  · intro h
    cases sig with
    | none =>
      cases id with
      | none => exact ⟨vanished,compatible_no_data _⟩
      | some b => exact ⟨⟨b,false⟩,fits_none _,fits_some.mpr rfl⟩
    | some a =>
      cases id with
      | none => exact ⟨⟨false,a⟩,fits_some.mpr (by cases a <;> rfl),fits_none _⟩
      | some b =>
        cases a <;> cases b
        · exact ⟨vanished,fits_some.mpr rfl,fits_some.mpr rfl⟩
        · cases h
        · exact ⟨replaced,fits_some.mpr rfl,fits_some.mpr rfl⟩
        · exact ⟨survives,fits_some.mpr rfl,fits_some.mpr rfl⟩
theorem certified_known_iff (sig id : Option Bool) (v : Bool) :
    certifySame sig id = .known v ↔ Uniform sig id v := by
  cases e : conflict sig id with
  | true =>
    constructor
    · intro h; simp [certifySame,e] at h
    · intro h
      have hf := (feasible_iff sig id).mp h.1
      rw [e] at hf
      cases hf
  | false =>
    have hex := (feasible_iff sig id).mpr e
    rw [uniform_iff_decision hex]
    cases d : decideSame sig id <;> simp [certifySame,e,d]
theorem certified_conflict_iff (sig id : Option Bool) :
    certifySame sig id = .conflict ↔ ¬ ∃ w, Compatible sig id w := by
  rw [feasible_iff]
  cases e : conflict sig id <;> cases d : decideSame sig id <;> simp [certifySame,e,d]
theorem certified_hold_two_witnesses (sig id : Option Bool) (h : certifySame sig id = .hold) :
    ∃ w v, Compatible sig id w ∧ Compatible sig id v ∧ w.same ≠ v.same := by
  cases e : conflict sig id <;> cases d : decideSame sig id <;> simp [certifySame,e,d] at h
  exact unknown_ambiguous d
-- A negative uncalibrated detector is weaker than a sound and complete one.
def detector (complete : Bool) (w : After) : Bool := complete && appearance w
theorem incomplete_detector_false_negative :
    detector false survives = false ∧ survives.same = true := ⟨rfl,rfl⟩
theorem detector_positive_sound (c : Bool) (w : After) (h : detector c w = true) :
    appearance w = true := by
  cases c <;> simp [detector] at h
  exact h
theorem complete_detector_negative (w : After) (h : detector true w = false) : w.same = false :=
  (appearance_absent_iff w).mp h |>.1

end Madhyamaka.Ch25V17

#print axioms Madhyamaka.Ch25V17.classify_first
#print axioms Madhyamaka.Ch25V17.classify_second
#print axioms Madhyamaka.Ch25V17.classify_both
#print axioms Madhyamaka.Ch25V17.classify_neither
#print axioms Madhyamaka.Ch25V17.classify_surj
#print axioms Madhyamaka.Ch25V17.classify_injective
#print axioms Madhyamaka.Ch25V17.abstains_iff_none
#print axioms Madhyamaka.Ch25V17.none_claims_no_corner
#print axioms Madhyamaka.Ch25V17.none_not_neither
#print axioms Madhyamaka.Ch25V17.some_not_abstain
#print axioms Madhyamaka.Ch25V17.claim_unique
#print axioms Madhyamaka.Ch25V17.abstention_not_all_false
#print axioms Madhyamaka.Ch25V17.observation_closed
#print axioms Madhyamaka.Ch25V17.observation_open
#print axioms Madhyamaka.Ch25V17.identity_closed
#print axioms Madhyamaka.Ch25V17.identity_open
#print axioms Madhyamaka.Ch25V17.appearance_absent_iff
#print axioms Madhyamaka.Ch25V17.appearance_positive_iff
#print axioms Madhyamaka.Ch25V17.original_implies_visible
#print axioms Madhyamaka.Ch25V17.sound_negative_excludes_original
#print axioms Madhyamaka.Ch25V17.sound_negative_excludes_other
#print axioms Madhyamaka.Ch25V17.closed_survival_alias
#print axioms Madhyamaka.Ch25V17.closed_survival_diff
#print axioms Madhyamaka.Ch25V17.open_replacement_alias
#print axioms Madhyamaka.Ch25V17.open_replacement_diff
#print axioms Madhyamaka.Ch25V17.closed_no_survival_classifier
#print axioms Madhyamaka.Ch25V17.open_no_survival_classifier
#print axioms Madhyamaka.Ch25V17.same_positive_different_identity
#print axioms Madhyamaka.Ch25V17.identity_separates
#print axioms Madhyamaka.Ch25V17.identity_not_complete_world
#print axioms Madhyamaka.Ch25V17.appearance_identity_not_complete_world
#print axioms Madhyamaka.Ch25V17.open_no_corner_classifier
#print axioms Madhyamaka.Ch25V17.fits_none
#print axioms Madhyamaka.Ch25V17.fits_some
#print axioms Madhyamaka.Ch25V17.compatible_no_data
#print axioms Madhyamaka.Ch25V17.decision_sound
#print axioms Madhyamaka.Ch25V17.both_missing_ambiguous
#print axioms Madhyamaka.Ch25V17.appearance_only_ambiguous
#print axioms Madhyamaka.Ch25V17.decision_incomplete_iff
#print axioms Madhyamaka.Ch25V17.unknown_ambiguous
#print axioms Madhyamaka.Ch25V17.unknown_no_uniform
#print axioms Madhyamaka.Ch25V17.uniform_iff_decision
#print axioms Madhyamaka.Ch25V17.conflicting_signals_no_world
#print axioms Madhyamaka.Ch25V17.contradiction_not_uniform
#print axioms Madhyamaka.Ch25V17.contradiction_may_emit_value
#print axioms Madhyamaka.Ch25V17.contradiction_requires_separate_check
#print axioms Madhyamaka.Ch25V17.aligned_sample
#print axioms Madhyamaka.Ch25V17.transfer_iff_same_tags
#print axioms Madhyamaka.Ch25V17.time_erasure_counterexample
#print axioms Madhyamaka.Ch25V17.reference_erasure_counterexample
#print axioms Madhyamaka.Ch25V17.missing_sample_sound
#print axioms Madhyamaka.Ch25V17.same_missing_different_world
#print axioms Madhyamaka.Ch25V17.same_prior_different_later
#print axioms Madhyamaka.Ch25V17.prior_only_no_future_classifier
#print axioms Madhyamaka.Ch25V17.conflict_iff
#print axioms Madhyamaka.Ch25V17.feasible_iff
#print axioms Madhyamaka.Ch25V17.certified_known_iff
#print axioms Madhyamaka.Ch25V17.certified_conflict_iff
#print axioms Madhyamaka.Ch25V17.certified_hold_two_witnesses
#print axioms Madhyamaka.Ch25V17.incomplete_detector_false_negative
#print axioms Madhyamaka.Ch25V17.detector_positive_sound
#print axioms Madhyamaka.Ch25V17.complete_detector_negative
