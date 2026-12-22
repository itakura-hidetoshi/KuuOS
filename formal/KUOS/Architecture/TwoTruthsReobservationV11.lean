import KUOS.Architecture.TwoTruthsReobservationV10

/-! Two truths v11. Action-local restart on a common stream of changes.
Supports must cover all dependencies. Epoch-wide invalidation is never masked.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.TwoTruthsReobservationV11
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.Architecture.TwoTruthsReobservationV2
open KUOS.Architecture.TwoTruthsReobservationV3

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 12000000
open KUOS.Architecture.TwoTruthsReobservationV4
open KUOS.Architecture.TwoTruthsReobservationV5
open KUOS.Architecture.TwoTruthsReobservationV7
open KUOS.Architecture.TwoTruthsReobservationV8
open KUOS.Architecture.TwoTruthsReobservationV9
open KUOS.Architecture.TwoTruthsReobservationV10

variable {m n k : Nat} (h : History m n) (i : Fin n)

/-- Coordinates can include the two endpoints, policy, shared read and chart context. -/
def hit (D : Finset (Fin k)) (updates : Nat → Fin k → Bool) (t : Nat) : Bool :=
  decide (∃ x ∈ D, updates t x = true)

def EventuallyOff (f : Nat → Bool) : Prop := ∃ t, ∀ u ≥ t, f u = false

theorem finiteSupport (D : Finset (Fin k)) (updates : Nat → Fin k → Bool) :
    EventuallyOff (hit D updates) ↔
    ∀ x ∈ D, EventuallyOff (fun t => updates t x) := by
  constructor
  · rintro ⟨t, off⟩ x hx
    refine ⟨t, fun u hu => ?_⟩
    cases e : updates u x
    · exact e
    · have yes : hit D updates u = true := by
        simp only [hit, decide_eq_true_eq]
        exact ⟨x, hx, e⟩
      rw [off u hu] at yes
      cases yes
  · intro each
    classical
    have all : ∀ x : Fin k, ∃ t, ∀ u ≥ t, x ∈ D → updates u x = false := by
      intro x
      by_cases hx : x ∈ D
      · obtain ⟨t, ht⟩ := each x hx
        exact ⟨t, fun u hu _ => ht u hu⟩
      · exact ⟨0, fun _ _ mem => False.elim (hx mem)⟩
    choose cut hc using all
    refine ⟨D.sup cut, fun u hu => ?_⟩
    cases e : hit D updates u
    · rfl
    · simp only [hit, decide_eq_true_eq] at e
      obtain ⟨x, hx, on⟩ := e
      have le := (Finset.le_sup (f := cut) hx).trans hu
      rw [hc x u le hx] at on
      cases on

variable (f : Nat → Bool)

def pulse (e start u : Nat) : Bool :=
  (h.events e).changed u || f (start + u)

/-- Restart consumes no extra input. The next window starts just after the
first invalidating event. Unreachable windows still have a total definition. -/
noncomputable def width (e start : Nat) : Nat := by
  classical
  exact if p : ∃ u, pulse h f e start u = true then Nat.find p + 1 else 1

noncomputable def origin : Nat → Nat
  | 0 => 0
  | e+1 => origin e + width h f e (origin e)

theorem originBound (e : Nat) : e ≤ origin h f e := by
  induction e with
  | zero => exact Nat.zero_le _
  | succ e ih =>
    rw [origin]
    unfold width
    split <;> omega

theorem firstChange (e u : Nat) (on : pulse h f e (origin h f e) u = true)
    (prior : ∀ v < u, pulse h f e (origin h f e) v ≠ true) :
    origin h f (e+1) = origin h f e + (u+1) := by
  classical
  have p : ∃ v, pulse h f e (origin h f e) v = true := ⟨u, on⟩
  rw [origin, width, dif_pos p]
  have eq : Nat.find p = u := le_antisymm (Nat.find_min' p on)
    (le_of_not_gt (fun lt => prior _ lt (Nat.find_spec p)))
  rw [eq]

noncomputable def projected : History m n :=
  {h with events := fun e => {h.events e with changed := pulse h f e (origin h f e)}}

theorem outsideIrrelevant (D : Finset (Fin k)) (a b : Nat → Fin k → Bool)
    (agree : ∀ t, ∀ x ∈ D, a t x = b t x) :
    projected h (hit D a) = projected h (hit D b) := by
  have eq : hit D a = hit D b := by
    funext t
    have iff : (∃ x ∈ D, a t x = true) ↔ ∃ x ∈ D, b t x = true := by
      constructor
      · rintro ⟨x, hx, ha⟩
        exact ⟨x, hx, (agree t x hx).symm.trans ha⟩
      · rintro ⟨x, hx, hb⟩
        exact ⟨x, hx, (agree t x hx).trans hb⟩
    simp only [hit, iff]
  rw [eq]

/-- Mandatory changes have their own budget, independent of the local stream. -/
def BaseStable : Prop := ∃ cap, ∀ e ≥ cap, ∀ u, (h.events e).changed u = false

theorem finiteRestarts (base : BaseStable h) (off : EventuallyOff f) :
    BoundedEpochs (projected h f) := by
  obtain ⟨a, ha⟩ := base
  obtain ⟨b, hb⟩ := off
  let cap := max a b
  have clear (p : Cursor) (eq : p.epoch = cap) :
      dirty (projected h f) p = false := by
    cases d : dirty (projected h f) p
    · rfl
    · unfold dirty at d
      obtain ⟨u, _, on⟩ := (seenIff _ _).mp d
      change pulse h f p.epoch (origin h f p.epoch) u = true at on
      have le := originBound h f p.epoch
      unfold cap at eq
      rw [pulse, ha _ (by omega), hb _ (by omega)] at on
      cases on
  refine ⟨cap, fun t => ?_⟩
  induction t with
  | zero => exact Nat.zero_le _
  | succ t ih =>
    rw [cursor, advance]
    split
    · next d =>
        have ne : (cursor (projected h f) t).epoch ≠ cap := by
          intro eq
          rw [clear _ eq] at d
          cases d
        exact Nat.succ_le_of_lt (lt_of_le_of_ne ih ne)
    · exact ih

theorem quietForcesOff (q : Quiet (projected h f)) : EventuallyOff f := by
  obtain ⟨t, calm⟩ := q
  let p := cursor (projected h f) t
  refine ⟨origin h f p.epoch, ?_⟩
  intro u hu
  cases ev : f u
  · rfl
  · let v := u - origin h f p.epoch
    have on : pulse h f p.epoch (origin h f p.epoch) v = true := by
      rw [pulse, show origin h f p.epoch + v = u by unfold v; omega, ev]
      simp
    have no := calm (t+(v+1)) (by omega)
    rw [quietTail _ t calm (v+1)] at no
    have yes : dirty (projected h f) ⟨p.epoch, p.age+(v+1)⟩ = true := by
      unfold dirty
      apply (seenIff _ _).mpr
      exact ⟨v, show v < p.age + (v+1) by omega, on⟩
    exact False.elim (Bool.noConfusion (no.symm.trans yes))

def StableAction : Prop := ∃ t r, ∀ u ≥ t, outcome h i u = .halt r

theorem actionConvergence (calm : Quiet h) (fair : ∀ e, Fair (schedule h e) i)
    (reply : ∀ e, Responsive (h.batch e) (schedule h e)) : StableAction h i := by
  obtain ⟨t, q⟩ := calm
  let e := (cursor h t).epoch
  obtain ⟨k, r, hr⟩ := stableOutcome (h.batch e) (schedule h e) i (fair e) (reply e)
  refine ⟨t+k, if boundTo h i e then r else .invalid, ?_⟩
  intro u hu
  unfold outcome
  rw [show u = t + (u-t) by omega, quietTail h t q]
  change localPhase h i e ((cursor h t).age + (u-t)) = _
  rw [localPhase, hr _ (by omega)]
  split <;> rfl

theorem actionNeedsQuiet (tags : ∀ e, boundTo h i e = true)
    (stable : StableAction h i) : Quiet h := by
  obtain ⟨t, r, hr⟩ := stable
  refine ⟨t, fun u hu => ?_⟩
  cases bad : dirty h (cursor h u)
  · rfl
  · have e := hr (u+1) (by omega)
    unfold outcome at e
    rw [(restart h i u bad).2.1] at e
    change localPhase h i ((cursor h u).epoch + 1) 0 = .halt r at e
    rw [freshStart h i _ (tags _)] at e
    cases e

theorem localConvergenceIff (D : Finset (Fin k)) (updates : Nat → Fin k → Bool)
    (base : BaseStable h) (tags : ∀ e, boundTo h i e = true)
    (fair : ∀ e, Fair (schedule h e) i)
    (reply : ∀ e, Responsive (h.batch e) (schedule h e)) :
    StableAction (projected h (hit D updates)) i ↔
    ∀ x ∈ D, EventuallyOff (fun t => updates t x) := by
  rw [← finiteSupport]
  constructor
  · intro stable
    exact quietForcesOff h _ (actionNeedsQuiet _ i tags stable)
  · intro off
    exact actionConvergence _ i ((boundedIffQuiet _).mp (finiteRestarts h _ base off)) fair reply

theorem localSafetyPreserved (e age : Nat)
    (ok : localPhase (projected h f) i e age = .halt .eligible) :
    (∀ u < age, (h.events e).changed u ≠ true ∧
      f (origin h f e + u) ≠ true ∧ (h.events e).revoked i u ≠ true) ∧
    authorized (snapshot (h.batch e) ((h.batch e).target i))
      ((h.batch e).action i) ((h.batch e).current i) = true ∧
    (h.batch e).descent i = true ∧
    Compatible (snapshot (h.batch e) ((h.batch e).source i))
      (snapshot (h.batch e) ((h.batch e).target i)) := by
  obtain ⟨_, _, clear, _, _, authority, descent, comp⟩ := localSafety _ i e age ok
  refine ⟨?_, authority, descent, comp⟩
  intro u hu
  obtain ⟨no, rev⟩ := clear u hu
  change ((h.events e).changed u || f (origin h f e + u)) ≠ true at no
  exact ⟨fun a => no (by simp [a]), fun a => no (by simp [a]), rev⟩

def exampleHistory : History 2 3 :=
  ⟨fun _ => mixed, fun _ => race false false,
   fun e _ => e, fun e _ => e, fun e _ => e⟩

def changes (_ : Nat) (x : Fin 2) : Bool := decide (x.val = 1)

theorem separation :
    StableAction (projected exampleHistory (hit {0} changes)) 0 ∧
    ¬ StableAction (projected exampleHistory (hit {1} changes)) 1 ∧
    ¬ BoundedEpochs (projected exampleHistory (hit Finset.univ changes)) := by
  have base : BaseStable exampleHistory := ⟨0, fun _ _ _ => rfl⟩
  have tags (j : Fin 3) (e : Nat) : boundTo exampleHistory j e = true := by
    simp [boundTo, exampleHistory]
  have fair (j : Fin 3) (e : Nat) : Fair (schedule exampleHistory e) j :=
    fun t => ⟨t, le_rfl, rfl⟩
  have reply (e : Nat) : Responsive (exampleHistory.batch e) (schedule exampleHistory e) := by
    intro _
    exact ⟨2, (taggedReply _ _ _).mpr ⟨rfl, rfl⟩⟩
  have endless : ¬ EventuallyOff (fun t => changes t 1) := by
    rintro ⟨t, ht⟩
    have no := ht t le_rfl
    cases no
  refine ⟨?_, ?_, ?_⟩
  · apply (localConvergenceIff exampleHistory 0 {0} changes base (tags 0) (fair 0) reply).mpr
    intro x hx
    rw [Finset.mem_singleton] at hx
    subst x
    exact ⟨0, fun _ _ => rfl⟩
  · intro stable
    exact endless ((localConvergenceIff exampleHistory 1 {1} changes base (tags 1)
      (fair 1) reply).mp stable 1 (Finset.mem_singleton_self _))
  · intro bound
    have off := quietForcesOff _ _ ((boundedIffQuiet _).mp bound)
    exact endless ((finiteSupport Finset.univ changes).mp off 1 (Finset.mem_univ _))

theorem liveDespiteChurn (t : Nat) (ht : 6 ≤ t) :
    outcome (projected exampleHistory (hit {0} changes)) 0 t = .halt .eligible := by
  let p := projected exampleHistory (hit {0} changes)
  have off (u : Nat) : hit {0} changes u = false := by
    simp [hit, changes]
  have never (e u : Nat) : (schedule p e).changed u = false := by
    change pulse exampleHistory (hit {0} changes) e (origin exampleHistory (hit {0} changes) e) u = false
    rw [pulse, off]
    rfl
  have q (u : Nat) (_ : 0 ≤ u) : dirty p (cursor p u) = false := by
    cases d : dirty p (cursor p u)
    · rfl
    · unfold dirty at d
      obtain ⟨v, _, on⟩ := (seenIff _ _).mp d
      rw [never] at on
      cases on
  have pos : cursor p t = ⟨0, t⟩ := by
    have e := quietTail p 0 q t
    rw [Nat.zero_add] at e
    change cursor p t = ⟨0, 0+t⟩ at e
    rw [Nat.zero_add] at e
    exact e
  have cleanNow : clean (schedule p 0) 0 t = true := by
    apply (cleanIff _ _ _).mpr
    intro u _
    exact ⟨by rw [never]; decide, fun e => Bool.noConfusion e⟩
  have enough : 6 ≤ clock mixed (schedule p 0) 0 t :=
    (show 6 ≤ clock mixed (schedule p 0) 0 6 from le_rfl).trans
      (clockMono mixed (schedule p 0) 0 ht)
  change outcome p 0 t = _
  rw [outcome, pos]
  change localPhase p 0 0 t = _
  rw [localPhase, if_pos (show boundTo p 0 0 = true from rfl), phaseAt, if_pos cleanNow]
  change run (lane mixed 0) (clock mixed (schedule p 0) 0 t) .admission = _
  rw [saturated _ _ enough]
  rfl

noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)

theorem localEtaReply (e age : Nat)
    (ok : localPhase (projected h f) i e age = .halt .eligible)
    (need : ∃ j : Fin n, admitted (inquiry (h.batch e) j) = true ∧
      retryPair (recover W A hi hn c (present W A hi hn c
        ((h.batch e).before ((h.batch e).source j))))
        (recover W A hi hn c (present W A hi hn c
          ((h.batch e).before ((h.batch e).target j)))) (h.batch e).validated false = true) :
    ∃ u < age, (h.events e).response u = true ∧ h.replyTag e u = e ∧
      ∀ v, u ≤ v → v < age → f (origin h f e + v) ≠ true ∧
        (h.events e).revoked i v ≠ true := by
  obtain ⟨u, lt, received, tag⟩ := epochEtaReply (projected h f) i W A hi hn c e age ok need
  have clear := (localSafetyPreserved h i f e age ok).1
  exact ⟨u, lt, received, tag, fun v _ hv => (clear v hv).2⟩

theorem localEtaIff (signal : Nat → Bool) (e cut : Nat) (done : 6 ≤ clock (h.batch e) (schedule (projected h signal) e) i cut) {l t p q : Nat}
    (l₀ l₁ : Fin (l+2) → Row) (r₀ r₁ : Fin (t+2) → Row)
    (u₁ u₂ : String) (build : String → String)
    (f : Fin (p+2) → Fin (l+2)) (hf : Function.Surjective f)
    (g : Fin (q+2) → Fin (t+2)) (hg : Function.Surjective g) :
    let b := h.batch e
    let s := schedule (projected h signal) e
    let x := snapshot b (b.source i)
    let y := snapshot b (b.target i)
    let leftGate := packetGate (transported W A hi hn c f l₀) (transported W A hi hn c f l₁)
      u₁ build x.carrier
    let rightGate := packetGate (transported W A hi hn c g r₀) (transported W A hi hn c g r₁)
      u₂ build y.carrier
    let machine := {lane b i with
      descended := leftGate && rightGate
      compatible := permits (etaCompare W A hi hn c (present W A hi hn c x) (present W A hi hn c y))
      qualified := executionEligible (recover W A hi hn c (present W A hi hn c y))
        (b.action i) (b.current i)}
    (boundTo h i e = true ∧ clean s i cut = true ∧ run machine (clock b s i cut) .admission = .halt .eligible) ↔
      (h.initialTag e i = e ∧ h.currentTag e i = e) ∧
      (∀ u < cut, pulse h signal e (origin h signal e) u ≠ true ∧ (h.events e).revoked i u ≠ true) ∧
      admitted (inquiry b i) = true ∧ b.validated = true ∧ scopeValid b = true ∧
      ((packetGate l₀ l₁ u₁ build x.carrier = true ∧
        packetGate r₀ r₁ u₂ build y.carrier = true ∧ Compatible x y) ∧
        Ready y (b.action i) (b.current i)) ∧ (b.action i).direct = true :=
  epochEtaIff (projected h signal) i W A hi hn c e cut done
    l₀ l₁ r₀ r₁ u₁ u₂ build f hf g hg

end

#print axioms hit
#print axioms EventuallyOff
#print axioms finiteSupport
#print axioms pulse
#print axioms width
#print axioms origin
#print axioms originBound
#print axioms firstChange
#print axioms projected
#print axioms outsideIrrelevant
#print axioms BaseStable
#print axioms finiteRestarts
#print axioms quietForcesOff
#print axioms StableAction
#print axioms actionConvergence
#print axioms actionNeedsQuiet
#print axioms localConvergenceIff
#print axioms localSafetyPreserved
#print axioms exampleHistory
#print axioms changes
#print axioms separation
#print axioms liveDespiteChurn
#print axioms localEtaReply
#print axioms localEtaIff
end KUOS.Architecture.TwoTruthsReobservationV11
