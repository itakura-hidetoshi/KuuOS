/- Synthetic model for MMK 5.1; no claim about physical space or the text's truth. -/
namespace Madhyamaka.Ch05V01

inductive Moment where
  | early | late

inductive Window where
  | primary | alternate

structure State where
  carrier : Moment → Prop
  mark : Moment → Prop
  role : Moment → Prop
  recorded : Window → Moment → Prop

def NeedsMark (s : State) : Prop := ∀ t, s.role t → s.mark t

def SoundWindow (s : State) (w : Window) : Prop :=
  ∀ t, s.recorded w t → s.mark t

theorem noRoleWithoutMark {s : State} (h : NeedsMark s) (t : Moment)
    (none : ¬ s.mark t) : ¬ s.role t :=
  fun r => none (h t r)

theorem soundPositive {s : State} {w : Window} {t : Moment}
    (h : SoundWindow s w) (seen : s.recorded w t) : s.mark t := h t seen

def changed : State where
  carrier := fun _ => True
  mark := fun t => t = .late
  role := fun t => t = .late
  recorded := fun w t => w = .alternate ∧ t = .late

def silent : State where
  carrier := fun _ => True
  mark := fun _ => False
  role := fun _ => False
  recorded := fun _ _ => False

def noBridge : State where
  carrier := fun _ => True
  mark := fun _ => False
  role := fun _ => True
  recorded := fun _ _ => False

theorem changedNeedsMark : NeedsMark changed := fun _ h => h

theorem carrierBeforeMark : changed.carrier .early ∧ ¬ changed.mark .early ∧
    ¬ changed.role .early ∧ changed.role .late :=
  ⟨True.intro, (by intro h; cases h), (by intro h; cases h), rfl⟩

theorem samePrimaryDifferentWorlds :
    (changed.recorded .primary .late ↔ silent.recorded .primary .late) ∧
    changed.mark .late ∧ ¬ silent.mark .late := by
  refine ⟨⟨?_, ?_⟩, rfl, fun h => h⟩
  · intro h
    cases h.1
  · intro h
    exact False.elim h

theorem alternateSound : SoundWindow changed .alternate := fun _ h => h.2

theorem alternatePositive : changed.recorded .alternate .late := ⟨rfl, rfl⟩

theorem withoutBridgeCounterexample : ¬ noBridge.mark .early ∧ noBridge.role .early :=
  ⟨fun h => h, True.intro⟩

/-- A late report can also occur when the mark and role held all along. -/
def premarked : State where
  carrier := fun _ => True
  mark := fun _ => True
  role := fun _ => True
  recorded := changed.recorded

theorem sameReportsDifferentEarlyMarks :
    (∀ w t, changed.recorded w t ↔ premarked.recorded w t) ∧
    ¬ changed.mark .early ∧ premarked.mark .early :=
  ⟨fun _ _ => Iff.rfl, (by intro h; cases h), True.intro⟩

theorem alternateReportNotOnset :
    SoundWindow premarked .alternate ∧ premarked.recorded .alternate .late ∧
    premarked.role .early :=
  ⟨fun _ _ => True.intro, alternatePositive, True.intro⟩

/-- Two histories with no current form. The contrast policy is an explicit choice. -/
inductive FormHistory where
  | neverAppeared | presentThenCeased

def currentForm (_ : FormHistory) : Prop := False

def cessation (h : FormHistory) : Prop := h = .presentThenCeased

def byAbsence (h : FormHistory) : Prop := ¬ currentForm h

def byCessationContrast (h : FormHistory) : Prop :=
  byAbsence h ∧ cessation h

theorem absenceDoesNotRequireCessation :
    byAbsence .neverAppeared ∧ ¬ cessation .neverAppeared :=
  ⟨fun h => h, (by intro h; cases h)⟩

theorem contrastChangesBoundary :
    byCessationContrast .presentThenCeased ∧ ¬ byCessationContrast .neverAppeared := by
  refine ⟨⟨fun h => h, rfl⟩, ?_⟩
  intro h
  have k : FormHistory.neverAppeared = .presentThenCeased := h.2
  cases k

/-- A bridge is indexed by the same entity, context, and time. -/
theorem noRoleWithoutScopedMark {X C T : Type}
    (mark role : X → C → T → Prop) (x : X) (c : C) (t : T)
    (bridge : role x c t → mark x c t) (missing : ¬ mark x c t) :
    ¬ role x c t := fun h => missing (bridge h)

theorem oneMarkMissingNotAll :
    ∃ mark : Bool → Moment → Prop,
      ¬ mark false .early ∧ mark true .early := by
  exact ⟨fun k _ => k = true, (by intro h; cases h), rfl⟩

end Madhyamaka.Ch05V01

#print axioms Madhyamaka.Ch05V01.noRoleWithoutMark
#print axioms Madhyamaka.Ch05V01.soundPositive
#print axioms Madhyamaka.Ch05V01.changedNeedsMark
#print axioms Madhyamaka.Ch05V01.carrierBeforeMark
#print axioms Madhyamaka.Ch05V01.samePrimaryDifferentWorlds
#print axioms Madhyamaka.Ch05V01.alternateSound
#print axioms Madhyamaka.Ch05V01.alternatePositive
#print axioms Madhyamaka.Ch05V01.withoutBridgeCounterexample
#print axioms Madhyamaka.Ch05V01.sameReportsDifferentEarlyMarks
#print axioms Madhyamaka.Ch05V01.alternateReportNotOnset
#print axioms Madhyamaka.Ch05V01.absenceDoesNotRequireCessation
#print axioms Madhyamaka.Ch05V01.contrastChangesBoundary
#print axioms Madhyamaka.Ch05V01.noRoleWithoutScopedMark
#print axioms Madhyamaka.Ch05V01.oneMarkMissingNotAll
