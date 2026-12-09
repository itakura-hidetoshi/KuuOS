/- Synthetic checks for MMK 5.2, not a proof of its ontology. -/
namespace Madhyamaka.Ch05V02

inductive Mark where
  | arises | noArising

structure Scope where
  existsHere : Prop
  changing : Prop
  constant : Prop
  holds : Mark → Prop
  logged : Mark → Prop

def Covered (s : Scope) : Prop := s.existsHere → s.changing ∨ s.constant

def Bridges (s : Scope) : Prop :=
  (s.changing → s.holds .arises) ∧ (s.constant → s.holds .noArising)

def Unmarked (s : Scope) : Prop := ∀ m, ¬ s.holds m

theorem markedFromCoverage {s : Scope} (h : Covered s) (b : Bridges s)
    (e : s.existsHere) : ∃ m, s.holds m := by
  cases h e with
  | inl c => exact ⟨.arises, b.1 c⟩
  | inr c => exact ⟨.noArising, b.2 c⟩

theorem excludesUnmarked {s : Scope} (h : Covered s) (b : Bridges s) :
    ¬ (s.existsHere ∧ Unmarked s) := by
  intro hn
  obtain ⟨m, hm⟩ := markedFromCoverage h b hn.1
  exact hn.2 m hm

def uncovered : Scope := ⟨True, False, False, fun _ => False, fun _ => False⟩
def unsupported : Scope := ⟨True, True, False, fun _ => False, fun _ => False⟩
def markedSilent : Scope := ⟨True, False, True, fun m => m = .noArising, fun _ => False⟩

theorem noCoverageCountermodel :
    Bridges uncovered ∧ uncovered.existsHere ∧ Unmarked uncovered :=
  ⟨⟨fun h => h, fun h => h⟩, True.intro, fun _ h => h⟩

theorem noBridgeCountermodel :
    Covered unsupported ∧ unsupported.existsHere ∧ Unmarked unsupported :=
  ⟨fun _ => Or.inl True.intro, True.intro, fun _ h => h⟩

theorem oneMarkMissing : ¬ markedSilent.holds .arises ∧ markedSilent.holds .noArising :=
  ⟨(by intro h; cases h), rfl⟩

theorem identicalLogsDifferentMarks :
    (∀ m, markedSilent.logged m ↔ unsupported.logged m) ∧
    (∃ m, markedSilent.holds m) ∧ Unmarked unsupported :=
  ⟨fun _ => Iff.rfl, ⟨.noArising, rfl⟩, fun _ h => h⟩

inductive Time where
  | before | after

theorem noBearerNoApplication {X C : Type} (bearing : X → C → Time → Prop)
    (applies : X → C → Time → Mark → Prop) (x : X) (c : C) (t : Time)
    (typing : ∀ m, applies x c t m → bearing x c t)
    (noBearer : ¬ bearing x c t) : ∀ m, ¬ applies x c t m :=
  fun m h => noBearer (typing m h)

def laterBearer (t : Time) : Prop := t = .after

def laterApplies (t : Time) (_ : Mark) : Prop := t = .after

theorem earlyAbsenceDoesNotSettleLate :
    (∀ t m, laterApplies t m → laterBearer t) ∧
    ¬ laterBearer .before ∧ laterApplies .after .arises :=
  ⟨fun _ _ h => h, (by intro h; cases h), rfl⟩

theorem noLateApplicationWithEarlierBridge (B A : Time → Prop)
    (priorRequired : A .after → B .before) (absent : ¬ B .before) :
    ¬ A .after := fun h => absent (priorRequired h)

/-- Two admissibility models can agree on actual marks and disagree under a change. -/
structure Revision where
  present : Bool → Prop
  selectedMark : Bool → Prop
  otherMark : Bool → Prop

def dependent : Revision := ⟨fun b => b = true, fun b => b = true, fun _ => True⟩
def persists : Revision := ⟨fun _ => True, fun b => b = true, fun _ => True⟩

def SomeMarkWheneverPresent (r : Revision) : Prop :=
  ∀ b, r.present b → r.selectedMark b ∨ r.otherMark b

def NeedsSelected (r : Revision) : Prop := ∀ b, r.present b → r.selectedMark b

theorem bothStayWithinCoverage :
    SomeMarkWheneverPresent dependent ∧ SomeMarkWheneverPresent persists :=
  ⟨fun _ _ => Or.inr True.intro, fun _ _ => Or.inr True.intro⟩

theorem sameActualDifferentDependence :
    (dependent.present true ↔ persists.present true) ∧
    (dependent.selectedMark true ↔ persists.selectedMark true) ∧
    NeedsSelected dependent ∧ ¬ NeedsSelected persists := by
  refine ⟨⟨fun _ => True.intro, fun _ => rfl⟩, Iff.rfl, fun _ h => h, ?_⟩
  intro need
  have h : false = true := need false True.intro
  cases h

/-- The two textual classifications are not identified by definition. -/
structure Axes where
  present : Prop
  permanent : Prop
  impermanent : Prop
  formed : Prop
  unformed : Prop
  holds : Mark → Prop

def AxisCoverage (s : Axes) : Prop := s.present → s.permanent ∨ s.impermanent

def AxisBridge (s : Axes) : Prop :=
  (s.permanent → s.unformed) ∧ (s.impermanent → s.formed)

def AxisMarks (s : Axes) : Prop :=
  (s.formed → s.holds .arises) ∧ (s.unformed → s.holds .noArising)

theorem markedViaTwoAxes {s : Axes} (cover : AxisCoverage s) (map : AxisBridge s)
    (marks : AxisMarks s) (here : s.present) : ∃ m, s.holds m := by
  cases cover here with
  | inl p => exact ⟨.noArising, marks.2 (map.1 p)⟩
  | inr p => exact ⟨.arises, marks.1 (map.2 p)⟩

def disconnectedAxes : Axes := ⟨True, True, False, False, False, fun _ => False⟩

theorem missingAxisBridgeCountermodel :
    disconnectedAxes.present ∧ AxisCoverage disconnectedAxes ∧ AxisMarks disconnectedAxes ∧
    (∀ m, ¬ disconnectedAxes.holds m) :=
  ⟨True.intro, (fun _ => Or.inl True.intro), ⟨fun h => h, fun h => h⟩, fun _ h => h⟩

end Madhyamaka.Ch05V02

#print axioms Madhyamaka.Ch05V02.markedFromCoverage
#print axioms Madhyamaka.Ch05V02.excludesUnmarked
#print axioms Madhyamaka.Ch05V02.noCoverageCountermodel
#print axioms Madhyamaka.Ch05V02.noBridgeCountermodel
#print axioms Madhyamaka.Ch05V02.oneMarkMissing
#print axioms Madhyamaka.Ch05V02.identicalLogsDifferentMarks
#print axioms Madhyamaka.Ch05V02.noBearerNoApplication
#print axioms Madhyamaka.Ch05V02.earlyAbsenceDoesNotSettleLate
#print axioms Madhyamaka.Ch05V02.noLateApplicationWithEarlierBridge
#print axioms Madhyamaka.Ch05V02.bothStayWithinCoverage
#print axioms Madhyamaka.Ch05V02.sameActualDifferentDependence
#print axioms Madhyamaka.Ch05V02.markedViaTwoAxes
#print axioms Madhyamaka.Ch05V02.missingAxisBridgeCountermodel
