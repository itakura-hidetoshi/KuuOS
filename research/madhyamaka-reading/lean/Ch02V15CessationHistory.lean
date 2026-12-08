/- MMK 2.15: a two-time synthetic test, not an exegesis theorem. -/
namespace KuuOS.Madhyamaka.Ch02V15

structure Trace where
  before : Bool
  now : Bool

def Moving (w : Trace) : Prop := w.now = true
def Still (w : Trace) : Prop := w.now = false
def Ceased (w : Trace) : Prop := w.before = true ∧ Still w

theorem ceased_requires_prior_motion (w : Trace) (h : Ceased w) :
    w.before = true := h.1

theorem moving_excludes_cessation_at_same_sample (w : Trace)
    (move : Moving w) : ¬ Ceased w := by
  intro stop
  have clash : true = false := move.symm.trans stop.2
  cases clash

theorem prior_motion_makes_now_still_iff_ceased (w : Trace)
    (prior : w.before = true) : Still w ↔ Ceased w :=
  ⟨fun h => ⟨prior, h⟩, fun h => h.2⟩

def stopped : Trace := ⟨true, false⟩
def alwaysStill : Trace := ⟨false, false⟩

theorem same_now_opposite_cessation :
    stopped.now = alwaysStill.now ∧ Ceased stopped ∧ ¬ Ceased alwaysStill := by
  refine ⟨rfl, ⟨rfl, rfl⟩, ?_⟩
  intro h
  have clash : false = true := h.1
  cases clash

theorem no_now_only_cessation_classifier :
    ¬ (∃ classify : Bool → Prop, ∀ w, classify w.now ↔ Ceased w) := by
  rintro ⟨f, spec⟩
  obtain ⟨same, yes, no⟩ := same_now_opposite_cessation
  have fst : f stopped.now := (spec stopped).2 yes
  have snd : f alwaysStill.now := same ▸ fst
  exact no ((spec alwaysStill).1 snd)

#print axioms ceased_requires_prior_motion
#print axioms moving_excludes_cessation_at_same_sample
#print axioms prior_motion_makes_now_still_iff_ceased
#print axioms same_now_opposite_cessation
#print axioms no_now_only_cessation_classifier
end KuuOS.Madhyamaka.Ch02V15
