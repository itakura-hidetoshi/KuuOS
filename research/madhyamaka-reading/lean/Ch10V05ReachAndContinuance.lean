import Init

namespace Ch10V05ReachAndContinuance

-- A synthetic, scoped model, not a proof of the verse.
structure Trace where
  lit : Nat → Bool
  reach : Nat → Prop
  burn : Nat → Prop
  scopedLoss : Nat → Prop

def GoesOut (s : Trace) (t : Nat) : Prop :=
  s.lit t = true ∧ s.lit (t + 1) = false

theorem noBurnOfNoReach (s : Trace) (t : Nat)
    (needsReach : s.burn t → s.reach t) (notReached : ¬ s.reach t) :
    ¬ s.burn t :=
  fun hb => notReached (needsReach hb)

theorem noScopedLossOfNoReach (s : Trace) (t : Nat)
    (needsReach : s.burn t → s.reach t)
    (lossUsesBurn : s.scopedLoss t → s.burn t)
    (notReached : ¬ s.reach t) : ¬ s.scopedLoss t :=
  fun hl => noBurnOfNoReach s t needsReach notReached (lossUsesBurn hl)

theorem litAtEveryStep (s : Trace) (initial : s.lit 0 = true)
    (coverage : ∀ t, GoesOut s t → s.scopedLoss t)
    (noLoss : ∀ t, ¬ s.scopedLoss t) : ∀ t, s.lit t = true := by
  intro t
  induction t with
  | zero => exact initial
  | succ t ih =>
    cases h : s.lit (t + 1) with
    | false => exact False.elim (noLoss t (coverage t ⟨ih, h⟩))
    | true => rfl

def Dark : Trace := ⟨fun _ => false, fun _ => False, fun _ => False, fun _ => False⟩

theorem noLossWithoutInitialLight :
    (∀ t, ¬ Dark.scopedLoss t) ∧ Dark.lit 0 = false := by
  exact ⟨fun _ h => h, rfl⟩

def OtherRoute : Trace :=
  ⟨fun t => match t with | 0 => true | _ + 1 => false,
   fun _ => False, fun _ => False, fun _ => False⟩

theorem noReachStillMayGoOut :
    (∀ t, ¬ OtherRoute.reach t) ∧ (∀ t, ¬ OtherRoute.scopedLoss t) ∧
    GoesOut OtherRoute 0 := by
  exact ⟨fun _ h => h, fun _ h => h, ⟨rfl, rfl⟩⟩

def Reaches (x y : Bool) : Prop := x = true ∧ y = false

theorem distinctMayReach : ∃ x y, x ≠ y ∧ Reaches x y := by
  refine ⟨true, false, ?_, rfl, rfl⟩
  intro h
  cases h

-- Presence is not required for existence, but use can still occur later.
def ExistsIn (_present : Bool) : Prop := True
def UsesIn (present : Bool) : Prop := present = true

theorem notRequiredStillUsable : ExistsIn false ∧ UsesIn true :=
  ⟨True.intro, rfl⟩

-- Equal lit snapshots are not a witness of equal bearer identity.
def BearerAt (t : Nat) : Bool := match t with | 0 => false | _ + 1 => true

theorem litReadingsMayHideReplacement :
    ∃ (light bearer : Nat → Bool), (∀ t, light t = true) ∧ bearer 0 ≠ bearer 1 := by
  refine ⟨fun _ => true, BearerAt, fun _ => rfl, ?_⟩
  intro h
  cases h

def WithGap (t : Nat) : Bool := match t with | 1 => false | _ => true

theorem samplesMayMissLoss :
    WithGap 0 = true ∧ WithGap 2 = true ∧ WithGap 1 = false :=
  ⟨rfl, rfl, rfl⟩

#print axioms samplesMayMissLoss
#print axioms notRequiredStillUsable
#print axioms litReadingsMayHideReplacement
#print axioms noBurnOfNoReach
#print axioms noScopedLossOfNoReach
#print axioms litAtEveryStep
#print axioms noLossWithoutInitialLight
#print axioms noReachStillMayGoOut
#print axioms distinctMayReach

end Ch10V05ReachAndContinuance
