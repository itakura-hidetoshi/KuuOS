import KUOS.Architecture.TwoTruthsReobservationV9

/-! Two truths v10. Versioned restart and convergence across epochs.
Tags bind authenticated inputs. A cancellation alone never renews a grant.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.TwoTruthsReobservationV10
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

structure History (m n : Nat) where
  batch : Nat → Batch m n
  events : Nat → Schedule n
  replyTag : Nat → Nat → Nat
  initialTag : Nat → Fin n → Nat
  currentTag : Nat → Fin n → Nat

structure Cursor where
  epoch : Nat
  age : Nat

variable {m n : Nat} (h : History m n) (i : Fin n)

def schedule (e : Nat) : Schedule n :=
  {h.events e with response := fun u =>
    (h.events e).response u && decide (h.replyTag e u = e)}

def boundTo (e : Nat) : Bool :=
  decide (h.initialTag e i = e ∧ h.currentTag e i = e)

def dirty (p : Cursor) : Bool := seen (schedule h p.epoch).changed p.age

def advance (p : Cursor) : Cursor :=
  if dirty h p then ⟨p.epoch + 1, 0⟩ else ⟨p.epoch, p.age + 1⟩

def cursor : Nat → Cursor
  | 0 => ⟨0, 0⟩
  | t+1 => advance h (cursor t)

def localPhase (e k : Nat) : Phase :=
  if boundTo h i e then phaseAt (h.batch e) (schedule h e) i k
  else .halt .invalid

def outcome (t : Nat) : Phase :=
  localPhase h i (cursor h t).epoch (cursor h t).age

theorem epochMono : Monotone (fun t => (cursor h t).epoch) := by
  apply monotone_nat_of_le_succ
  intro t
  simp only [cursor, advance]
  split <;> simp

theorem restart (t : Nat) (bad : dirty h (cursor h t) = true) :
    outcome h i t = .halt .invalid ∧
    cursor h (t+1) = ⟨(cursor h t).epoch+1, 0⟩ ∧
    (∀ u ≥ t+1, (cursor h t).epoch < (cursor h u).epoch) := by
  have step : cursor h (t+1) = ⟨(cursor h t).epoch+1, 0⟩ := by
    rw [cursor, advance, if_pos bad]
  refine ⟨?_, step, ?_⟩
  · unfold dirty at bad
    obtain ⟨v, lt, event⟩ := (seenIff _ _).mp bad
    unfold outcome localPhase
    split
    · exact invalidationWins _ _ _ v _ lt (Or.inl event)
    · rfl
  · intro u hu
    have k : (cursor h (t+1)).epoch ≤ (cursor h u).epoch := epochMono h hu
    rw [step] at k
    exact k

theorem freshStart (e : Nat) (ok : boundTo h i e = true) :
    localPhase h i e 0 = .admission := by
  rw [localPhase, if_pos ok]
  rfl

theorem taggedReply (e u : Nat) :
    (schedule h e).response u = true ↔
    (h.events e).response u = true ∧ h.replyTag e u = e := by
  simp only [schedule, Bool.and_eq_true, decide_eq_true_eq]

theorem localSafety (e k : Nat) (ok : localPhase h i e k = .halt .eligible) :
    h.initialTag e i = e ∧ h.currentTag e i = e ∧
    (∀ u < k, (h.events e).changed u ≠ true ∧ (h.events e).revoked i u ≠ true) ∧
    (sharedRead (h.batch e) = true →
      ∃ u < k, (h.events e).response u = true ∧ h.replyTag e u = e) ∧
    authorized ((h.batch e).before ((h.batch e).target i))
      ((h.batch e).action i) ((h.batch e).initial i) = true ∧
    authorized (snapshot (h.batch e) ((h.batch e).target i))
      ((h.batch e).action i) ((h.batch e).current i) = true ∧
    (h.batch e).descent i = true ∧
    Compatible (snapshot (h.batch e) ((h.batch e).source i))
      (snapshot (h.batch e) ((h.batch e).target i)) := by
  unfold localPhase at ok
  split at ok
  · next tags =>
      simp only [boundTo, decide_eq_true_eq] at tags
      obtain ⟨clear, reply, a, b, _, _, _, d, c, _⟩ := asyncSafety _ _ _ _ ok
      refine ⟨tags.1, tags.2, clear, ?_, a, b, d, c⟩
      intro need
      obtain ⟨u, hu, received⟩ := reply need
      exact ⟨u, hu, (taggedReply h e u).mp received⟩
  · cases ok

theorem noCarry (t u : Nat) (bad : dirty h (cursor h t) = true) (later : t+1 ≤ u)
    (ok : outcome h i u = .halt .eligible) :
    let e := (cursor h u).epoch
    (cursor h t).epoch < h.initialTag e i ∧ (cursor h t).epoch < h.currentTag e i ∧
    (sharedRead (h.batch e) = true →
      ∃ v < (cursor h u).age, (h.events e).response v = true ∧
        (cursor h t).epoch < h.replyTag e v) := by
  have lt := (restart h i t bad).2.2 u later
  have safe := localSafety h i (cursor h u).epoch (cursor h u).age ok
  dsimp only
  rw [safe.1, safe.2.1]
  refine ⟨lt, lt, ?_⟩
  intro need
  obtain ⟨v, hv, received, tag⟩ := safe.2.2.2.1 need
  exact ⟨v, hv, received, by rw [tag]; exact lt⟩

def Quiet : Prop := ∃ t, ∀ u ≥ t, dirty h (cursor h u) = false

def BoundedEpochs : Prop := ∃ cap, ∀ t, (cursor h t).epoch ≤ cap

theorem quietTail (t : Nat) (q : ∀ u ≥ t, dirty h (cursor h u) = false) (k : Nat) :
    cursor h (t+k) = ⟨(cursor h t).epoch, (cursor h t).age+k⟩ := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [Nat.add_succ, cursor, advance, if_neg (by rw [q (t+k) (by omega)]; decide), ih]
    rfl

theorem boundedIffQuiet : BoundedEpochs h ↔ Quiet h := by
  constructor
  · rintro ⟨cap, bound⟩
    by_contra endless
    have disorder (t : Nat) : ∃ u ≥ t, dirty h (cursor h u) = true := by
      by_contra absent
      apply endless
      refine ⟨t, fun u hu => ?_⟩
      cases d : dirty h (cursor h u)
      · rfl
      · exact False.elim (absent ⟨u, hu, d⟩)
    have grows : ∀ k : Nat, ∃ t, k ≤ (cursor h t).epoch := by
      intro k
      induction k with
      | zero => exact ⟨0, Nat.zero_le _⟩
      | succ k ih =>
        obtain ⟨t, ht⟩ := ih
        obtain ⟨u, hu, yes⟩ := disorder t
        have e : (cursor h t).epoch ≤ (cursor h u).epoch := epochMono h hu
        refine ⟨u+1, ?_⟩
        rw [cursor, advance, if_pos yes]
        exact Nat.succ_le_succ (ht.trans e)
    obtain ⟨t, ht⟩ := grows (cap+1)
    exact Nat.not_succ_le_self cap (ht.trans (bound t))
  · rintro ⟨t, q⟩
    refine ⟨(cursor h t).epoch, fun u => ?_⟩
    rcases le_total u t with hu | hu
    · exact epochMono h hu
    · rw [show u = t + (u-t) by omega, quietTail h t q]
      exact Nat.le_refl _

def Settled : Prop :=
  ∃ t, ∀ j : Fin n, ∃ r, ∀ u ≥ t, outcome h j u = .halt r

theorem convergence (q : Quiet h)
    (fair : ∀ e j, Fair (schedule h e) j)
    (reply : ∀ e, Responsive (h.batch e) (schedule h e)) : Settled h := by
  obtain ⟨t, calm⟩ := q
  let e := (cursor h t).epoch
  obtain ⟨k, stable⟩ := batchStabilizes (h.batch e) (schedule h e) (fair e) (reply e)
  refine ⟨t+k, fun j => ?_⟩
  obtain ⟨r, hr⟩ := stable j
  refine ⟨if boundTo h j e then r else .invalid, ?_⟩
  intro u hu
  unfold outcome
  rw [show u = t + (u-t) by omega, quietTail h t calm]
  change localPhase h j e ((cursor h t).age + (u-t)) = _
  rw [localPhase, hr _ (by omega)]
  split <;> rfl

theorem settledNeedsQuiet (tags : ∀ e, boundTo h i e = true)
    (stable : Settled h) : Quiet h := by
  obtain ⟨t, all⟩ := stable
  obtain ⟨r, hr⟩ := all i
  refine ⟨t, fun u hu => ?_⟩
  cases bad : dirty h (cursor h u)
  · rfl
  · have e := hr (u+1) (by omega)
    unfold outcome at e
    rw [(restart h i u bad).2.1] at e
    change localPhase h i ((cursor h u).epoch + 1) 0 = .halt r at e
    rw [freshStart h i _ (tags _)] at e
    cases e

theorem convergenceIff (tags : ∀ e, boundTo h i e = true)
    (fair : ∀ e j, Fair (schedule h e) j)
    (reply : ∀ e, Responsive (h.batch e) (schedule h e)) :
    Settled h ↔ BoundedEpochs h := by
  rw [boundedIffQuiet]
  exact ⟨settledNeedsQuiet h i tags, fun q => convergence h q fair reply⟩

def churn : History 2 3 :=
  ⟨fun _ => mixed, fun _ => {frozen with response := fun _ => true, changed := fun _ => true},
   fun e _ => e, fun e _ => e, fun e _ => e⟩

theorem churnWitness :
    (∀ e j, Fair (schedule churn e) j) ∧
    (∀ e, Responsive (churn.batch e) (schedule churn e)) ∧ ¬ Settled churn := by
  refine ⟨fun _ _ t => ⟨t, le_rfl, rfl⟩, ?_, ?_⟩
  · intro e _
    exact ⟨0, (taggedReply churn e 0).mpr ⟨rfl, rfl⟩⟩
  · intro stable
    have tags : ∀ e, boundTo churn 0 e = true := by
      intro e
      simp [boundTo, churn]
    obtain ⟨t, q⟩ := settledNeedsQuiet churn 0 tags stable
    have no := q (t+1) (by omega)
    rw [quietTail churn t q 1] at no
    have yes : dirty churn ⟨(cursor churn t).epoch, (cursor churn t).age + 1⟩ = true :=
      (seenIff _ _).mpr ⟨0, Nat.zero_lt_succ _, rfl⟩
    rw [no] at yes
    cases yes

def replay (staleReply staleGrant : Bool) : History 2 3 :=
  ⟨fun _ => mixed, fun e => race false (decide (e = 0)),
   fun e _ => if staleReply then 0 else e, fun e _ => e,
   fun e _ => if staleGrant then 0 else e⟩

theorem restartWitness :
    outcome (replay false false) 0 6 = .halt .invalid ∧
    outcome (replay false false) 0 7 = .admission ∧
    outcome (replay false false) 0 13 = .halt .eligible ∧
    outcome (replay true false) 0 13 = .refresh ∧
    outcome (replay false true) 0 13 = .halt .invalid :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)

theorem epochEtaReply (e k : Nat) (ok : localPhase h i e k = .halt .eligible)
    (need : ∃ j : Fin n, admitted (inquiry (h.batch e) j) = true ∧
      retryPair (recover W A hi hn c (present W A hi hn c
        ((h.batch e).before ((h.batch e).source j))))
        (recover W A hi hn c (present W A hi hn c
          ((h.batch e).before ((h.batch e).target j)))) (h.batch e).validated false = true) :
    ∃ u < k, (h.events e).response u = true ∧ h.replyTag e u = e := by
  unfold localPhase at ok
  split at ok
  · obtain ⟨u, lt, resp⟩ := etaResponseRequired (h.batch e) (schedule h e) i
      W A hi hn c k ok need
    exact ⟨u, lt, (taggedReply h e u).mp resp⟩
  · cases ok

theorem epochEtaIff (e cut : Nat) (done : 6 ≤ clock (h.batch e) (schedule h e) i cut) {l t p q : Nat}
    (l₀ l₁ : Fin (l+2) → Row) (r₀ r₁ : Fin (t+2) → Row)
    (u₁ u₂ : String) (build : String → String)
    (f : Fin (p+2) → Fin (l+2)) (hf : Function.Surjective f)
    (g : Fin (q+2) → Fin (t+2)) (hg : Function.Surjective g) :
    let b := h.batch e
    let s := schedule h e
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
    (∀ u < cut, s.changed u ≠ true ∧ s.revoked i u ≠ true) ∧
      admitted (inquiry b i) = true ∧ b.validated = true ∧ scopeValid b = true ∧
      ((packetGate l₀ l₁ u₁ build x.carrier = true ∧
        packetGate r₀ r₁ u₂ build y.carrier = true ∧ Compatible x y) ∧
        Ready y (b.action i) (b.current i)) ∧ (b.action i).direct = true := by
  dsimp only
  have tags : boundTo h i e = true ↔ h.initialTag e i = e ∧ h.currentTag e i = e := by
    simp only [boundTo, decide_eq_true_eq]
  exact and_congr tags (asyncEtaIff (h.batch e) (schedule h e) i W A hi hn c cut done
    l₀ l₁ r₀ r₁ u₁ u₂ build f hf g hg)

end

#print axioms History
#print axioms Cursor
#print axioms schedule
#print axioms boundTo
#print axioms dirty
#print axioms advance
#print axioms cursor
#print axioms localPhase
#print axioms outcome
#print axioms epochMono
#print axioms restart
#print axioms freshStart
#print axioms taggedReply
#print axioms localSafety
#print axioms noCarry
#print axioms Quiet
#print axioms BoundedEpochs
#print axioms quietTail
#print axioms boundedIffQuiet
#print axioms Settled
#print axioms convergence
#print axioms settledNeedsQuiet
#print axioms convergenceIff
#print axioms churn
#print axioms churnWitness
#print axioms replay
#print axioms restartWitness
#print axioms epochEtaReply
#print axioms epochEtaIff
end KUOS.Architecture.TwoTruthsReobservationV10
