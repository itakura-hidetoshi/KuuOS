import Lean
namespace Madhyamaka.Ch26V09

-- Necessary and sufficient conditions, at stated temporal lags.
def EventuallyAbsent (p : Nat → Prop) := ∃ T, ∀ t, T ≤ t → ¬ p t
def NecessaryLag (p q : Nat → Prop) (d : Nat) := ∀ t, q (t+d) → p t
theorem absent_if_necessary_lag {p q : Nat → Prop} {d : Nat}
    (h : NecessaryLag p q d) (hp : EventuallyAbsent p) : EventuallyAbsent q := by
  obtain ⟨T,hT⟩ := hp
  refine ⟨T+d,?_⟩
  intro t ht hq
  have he : t-d+d = t := by omega
  have hq' : q (t-d+d) := by rw [he]; exact hq
  exact hT (t-d) (by omega) (h (t-d) hq')
theorem necessary_lag_comp {p q r : Nat → Prop} {d e : Nat}
    (h : NecessaryLag p q d) (k : NecessaryLag q r e) : NecessaryLag p r (d+e) := by
  intro t hr
  apply h t
  apply k (t+d)
  rw [Nat.add_assoc]
  exact hr
theorem absent_after_two_lags {p q r : Nat → Prop} {d e : Nat}
    (h : NecessaryLag p q d) (k : NecessaryLag q r e) (hp : EventuallyAbsent p) :
    EventuallyAbsent r := absent_if_necessary_lag (necessary_lag_comp h k) hp
theorem absent_conj_left {p q : Nat → Prop} (h : EventuallyAbsent p) :
    EventuallyAbsent (fun t => p t ∧ q t) := by
  obtain ⟨T,hT⟩ := h
  exact ⟨T,fun t ht hc => hT t ht hc.1⟩
theorem absent_disj_both {p q : Nat → Prop} (h : EventuallyAbsent p) (k : EventuallyAbsent q) :
    EventuallyAbsent (fun t => p t ∨ q t) := by
  obtain ⟨T,hT⟩ := h
  obtain ⟨U,hU⟩ := k
  refine ⟨T+U,?_⟩
  intro t ht hc
  exact hc.elim (hT t (by omega)) (hU t (by omega))
theorem absent_disj_implies_each {p q : Nat → Prop} (h : EventuallyAbsent (fun t => p t ∨ q t)) :
    EventuallyAbsent p ∧ EventuallyAbsent q := by
  obtain ⟨T,hT⟩ := h
  exact ⟨⟨T,fun t ht hp => hT t ht (.inl hp)⟩,⟨T,fun t ht hq => hT t ht (.inr hq)⟩⟩
theorem alternative_root_survives :
    EventuallyAbsent (fun _ => False) ∧ ¬ EventuallyAbsent (fun _ => False ∨ True) := by
  refine ⟨⟨0,fun _ _ h => h⟩,?_⟩
  intro h
  obtain ⟨T,hT⟩ := h
  exact hT T (Nat.le_refl _) (.inr True.intro)
theorem sufficient_not_necessary :
    (∀ _ : Nat, False → True) ∧ ¬ NecessaryLag (fun _ => False) (fun _ => True) 1 :=
  ⟨fun _ _ => True.intro,fun h => h 0 True.intro⟩
-- A complete cut for least grounded closure in a unary/binary rule system.
inductive Derives {A : Type} (r : A → Prop) (e : A → A → Prop)
    (j : A → A → A → Prop) : A → Prop
  | root {x} : r x → Derives r e j x
  | unary {x y} : Derives r e j x → e x y → Derives r e j y
  | binary {x y z} : Derives r e j x → Derives r e j y → j x y z → Derives r e j z
def CutClosed {A : Type} (r cut : A → Prop) (e : A → A → Prop) (j : A → A → A → Prop) :=
    (∀ x, cut x → ¬ r x) ∧
    (∀ x y, e x y → cut y → cut x) ∧
    (∀ x y z, j x y z → cut z → cut x ∨ cut y)
theorem cut_blocks {A : Type} {r c : A → Prop} {e : A → A → Prop} {j : A → A → A → Prop}
    (h : CutClosed r c e j) {x : A} (d : Derives r e j x) : ¬ c x := by
  induction d with
  | root hr => exact fun hc => h.1 _ hc hr
  | unary _ he ih => exact fun hc => ih (h.2.1 _ _ he hc)
  | binary _ _ hj ih1 ih2 => exact fun hc => (h.2.2 _ _ _ hj hc).elim ih1 ih2
theorem cut_nonproduction {A : Type} {r c : A → Prop} {e : A → A → Prop} {j : A → A → A → Prop}
    (h : CutClosed r c e j) {x : A} (hc : c x) : ¬ Derives r e j x :=
  fun d => cut_blocks h d hc
theorem complete_cut_for_nonderived {A : Type} (r : A → Prop) (e : A → A → Prop)
    (j : A → A → A → Prop) : CutClosed r (fun x => ¬ Derives r e j x) e j := by
  classical
  refine ⟨?_,?_,?_⟩
  · intro x hx hr
    exact hx (.root hr)
  · intro x y he hy hx
    exact hy (.unary hx he)
  · intro x y z hj hz
    by_cases hx : Derives r e j x
    · exact Or.inr (fun hy => hz (.binary hx hy hj))
    · exact Or.inl hx
theorem cut_iff_nonderived {A : Type} (r : A → Prop) (e : A → A → Prop) (j : A → A → A → Prop) (x : A) :
    (¬ Derives r e j x) ↔ ∃ c : A → Prop, CutClosed r c e j ∧ c x :=
  ⟨fun h => ⟨_,complete_cut_for_nonderived r e j,h⟩,fun ⟨_,hc,hx⟩ => cut_nonproduction hc hx⟩
theorem retain_independent_root {A : Type} {r : A → Prop} {e : A → A → Prop} {j : A → A → A → Prop}
    {x : A} (h : r x) : Derives r e j x := .root h
theorem rootless_derivation_impossible {A : Type} (e : A → A → Prop) (j : A → A → A → Prop) (x : A) :
    ¬ Derives (fun _ => False) e j x := by
  apply cut_nonproduction (c := fun _ => True)
  · exact ⟨fun _ _ h => h, fun _ _ _ _ => True.intro,fun _ _ _ _ _ => Or.inl True.intro⟩
  · exact True.intro
-- A root may be cut while independent protection remains supported.
inductive N where | bad | kept | shared deriving DecidableEq
def Roots (x : N) := x = .kept
def Cut (x : N) := x = .bad
def Edge (x y : N) := x = .kept ∧ y = .shared
def NoJoint (_ _ _ : N) : Prop := False
theorem local_cut_closed : CutClosed Roots Cut Edge NoJoint := by
  refine ⟨?_,?_,?_⟩
  · intro x h hx
    exact (by decide : N.bad ≠ N.kept) (h.symm.trans hx)
  · intro x y h hy
    exact False.elim ((by decide : N.shared ≠ N.bad) (h.2.symm.trans hy))
  · intro x y z h _
    exact False.elim h
theorem bad_cut : ¬ Derives Roots Edge NoJoint N.bad :=
  cut_nonproduction local_cut_closed rfl
theorem kept_retained : Derives Roots Edge NoJoint N.kept := .root rfl
theorem shared_retained : Derives Roots Edge NoJoint N.shared := .unary kept_retained ⟨rfl,rfl⟩
-- Least grounded derivation versus persistent state.
def latch (state input : Bool) : Bool := state || input
theorem no_input_existing_true : latch true false = true := rfl
theorem no_input_no_new_true : latch false false = false := rfl
def run {S : Type} (step : S → S) (s : S) : Nat → S
  | 0 => s
  | n+1 => step (run step s n)
theorem run_add {S : Type} (step : S → S) (s : S) (m n : Nat) :
    run step s (m+n) = run step (run step s m) n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [Nat.add_succ,run,run,ih]
theorem run_fixed {S : Type} (step : S → S) (s : S) (h : step s = s) (n : Nat) :
    run step s n = s := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,ih,h]
theorem latch_survives_no_input (n : Nat) : run (fun s => latch s false) true n = true :=
  run_fixed (fun s => latch s false) true rfl n
theorem clean_stably {S : Type} (step : S → S) {clean : S → Prop}
    (stable : ∀ x, clean x → clean (step x)) {s : S} (h : clean s) (n : Nat) :
    clean (run step s n) := by
  induction n with
  | zero => exact h
  | succ n ih => exact stable _ ih
theorem clean_persists_after {S : Type} (step : S → S) {clean : S → Prop}
    (stable : ∀ x, clean x → clean (step x)) (s : S) (m n : Nat)
    (h : clean (run step s m)) : clean (run step s (m+n)) := by
  rw [run_add]
  exact clean_stably step stable h n
-- Ranking gives eventual persistent cessation, given independent checked premises.
theorem rank_bound_while_unclean {S : Type} (step : S → S) (clean : S → Prop)
    (rank : S → Nat) (stable : ∀ x, clean x → clean (step x))
    (decrease : ∀ x, ¬ clean x → rank (step x) < rank x)
    (s : S) (n : Nat) :
    ¬ clean (run step s n) → rank (run step s n) + n ≤ rank s := by
  induction n with
  | zero => intro _; simp [run]
  | succ n ih =>
    intro h
    have hn : ¬ clean (run step s n) := fun hn => h (stable _ hn)
    have hd := decrease (run step s n) hn
    have hi := ih hn
    change rank (step (run step s n)) + (n+1) ≤ rank s
    omega
theorem ranked_eventually_clean {S : Type} (step : S → S) (clean : S → Prop)
    (rank : S → Nat) (stable : ∀ x, clean x → clean (step x))
    (decrease : ∀ x, ¬ clean x → rank (step x) < rank x)
    (s : S) : clean (run step s (rank s + 1)) := by
  apply Classical.byContradiction
  intro h
  have hb := rank_bound_while_unclean step clean rank stable decrease s (rank s+1) h
  omega
theorem ranked_permanently_clean {S : Type} (step : S → S) (clean : S → Prop)
    (rank : S → Nat) (stable : ∀ x, clean x → clean (step x))
    (decrease : ∀ x, ¬ clean x → rank (step x) < rank x) (s : S) (n : Nat) :
    clean (run step s (rank s+1+n)) :=
  clean_persists_after step stable s (rank s+1) n
    (ranked_eventually_clean step clean rank stable decrease s)
def down (n : Nat) := n-1
theorem down_stable (n : Nat) (h : n = 0) : down n = 0 := by rw [h]; rfl
theorem down_decreases (n : Nat) (h : n ≠ 0) : down n < n := by unfold down; omega
theorem down_clean (n k : Nat) : run down n (n+1+k) = 0 :=
  ranked_permanently_clean down (fun x => x = 0) id down_stable down_decreases n k
-- Temporary nonproduction, hidden persistence, and finite inspection.
def alternating (b : Bool) := !b
theorem transient_clean : run alternating true 1 = false ∧ run alternating true 2 = true := by decide
theorem no_stability_of_toggle : ¬ ∀ b : Bool, b = false → alternating b = false :=
  fun h => (by decide : alternating false ≠ false) (h false rfl)
def visible (gate state : Bool) := gate && state
theorem gate_masks : visible false true = visible false false := rfl
theorem gate_reopening_distinguishes : visible true true ≠ visible true false := by decide
def delayed (N t : Nat) : Prop := t = N+1
theorem sufficiently_long_silence (N : Nat) :
    (∀ t, t ≤ N → ¬ delayed N t) ∧ delayed N (N+1) := by
  constructor
  · intro t ht h
    unfold delayed at h
    omega
  · rfl
def lateRecurring (N t : Nat) : Prop := N < t
theorem arbitrary_prefix_not_eventual_absence (N : Nat) :
    (∀ t, t ≤ N → ¬ lateRecurring N t) ∧ ¬ EventuallyAbsent (lateRecurring N) := by
  refine ⟨?_,?_⟩
  · intro t ht h
    unfold lateRecurring at h
    omega
  · intro h
    obtain ⟨T,hT⟩ := h
    exact hT (T+N+1) (by omega) (by unfold lateRecurring; omega)
-- Preserve the distinction between knowing a relation and applying a revision.
def reviseWith (b : Bool) (o : Option Bool) := o.getD b
theorem report_withheld_no_revision (b : Bool) : reviseWith b none = b := rfl
theorem independent_correction_can_change : reviseWith true (some false) = false := rfl
theorem correct_label_no_rule_change :
    (fun _ : Bool => true) true = true ∧ (fun _ : Bool => true) false ≠ false := by decide
-- Conditional repair and protection under a varying sequence of permitted inputs.
def runInput {S I : Type} (step : S → I → S) (inputs : Nat → I) (s : S) : Nat → S
  | 0 => s
  | n+1 => step (runInput step inputs s n) (inputs n)
theorem input_invariant {S I : Type} (step : S → I → S) (inputs : Nat → I)
    {safe : S → Prop} {allowed : I → Prop} (s : S)
    (h : safe s) (permit : ∀ n, allowed (inputs n))
    (stable : ∀ x i, safe x → allowed i → safe (step x i)) (n : Nat) :
    safe (runInput step inputs s n) := by
  induction n with
  | zero => exact h
  | succ n ih => exact stable _ _ ih (permit n)
theorem clean_and_protected {S I : Type} (step : S → I → S) (inputs : Nat → I)
    {clean preserved : S → Prop} {allowed : I → Prop} (s : S)
    (h : clean s ∧ preserved s) (permit : ∀ n, allowed (inputs n))
    (stable : ∀ x i, clean x ∧ preserved x → allowed i → clean (step x i) ∧ preserved (step x i))
    (n : Nat) : clean (runInput step inputs s n) ∧ preserved (runInput step inputs s n) :=
  input_invariant step inputs s h permit stable n
theorem invariant_region_not_reached :
    (∀ x : Bool, x = false → id x = false) ∧ (∀ n, run id true n = true) :=
  ⟨fun _ h => h,run_fixed id true rfl⟩
theorem training_update_can_fail_with_wrong_data : reviseWith false (some true) = true := rfl
end Madhyamaka.Ch26V09
#eval Lean.versionString
#print axioms Madhyamaka.Ch26V09.absent_if_necessary_lag
#print axioms Madhyamaka.Ch26V09.necessary_lag_comp
#print axioms Madhyamaka.Ch26V09.absent_after_two_lags
#print axioms Madhyamaka.Ch26V09.absent_conj_left
#print axioms Madhyamaka.Ch26V09.absent_disj_both
#print axioms Madhyamaka.Ch26V09.absent_disj_implies_each
#print axioms Madhyamaka.Ch26V09.alternative_root_survives
#print axioms Madhyamaka.Ch26V09.sufficient_not_necessary
#print axioms Madhyamaka.Ch26V09.cut_blocks
#print axioms Madhyamaka.Ch26V09.cut_nonproduction
#print axioms Madhyamaka.Ch26V09.complete_cut_for_nonderived
#print axioms Madhyamaka.Ch26V09.cut_iff_nonderived
#print axioms Madhyamaka.Ch26V09.retain_independent_root
#print axioms Madhyamaka.Ch26V09.rootless_derivation_impossible
#print axioms Madhyamaka.Ch26V09.local_cut_closed
#print axioms Madhyamaka.Ch26V09.bad_cut
#print axioms Madhyamaka.Ch26V09.kept_retained
#print axioms Madhyamaka.Ch26V09.shared_retained
#print axioms Madhyamaka.Ch26V09.no_input_existing_true
#print axioms Madhyamaka.Ch26V09.no_input_no_new_true
#print axioms Madhyamaka.Ch26V09.run_add
#print axioms Madhyamaka.Ch26V09.run_fixed
#print axioms Madhyamaka.Ch26V09.latch_survives_no_input
#print axioms Madhyamaka.Ch26V09.clean_stably
#print axioms Madhyamaka.Ch26V09.clean_persists_after
#print axioms Madhyamaka.Ch26V09.rank_bound_while_unclean
#print axioms Madhyamaka.Ch26V09.ranked_eventually_clean
#print axioms Madhyamaka.Ch26V09.ranked_permanently_clean
#print axioms Madhyamaka.Ch26V09.down_stable
#print axioms Madhyamaka.Ch26V09.down_decreases
#print axioms Madhyamaka.Ch26V09.down_clean
#print axioms Madhyamaka.Ch26V09.transient_clean
#print axioms Madhyamaka.Ch26V09.no_stability_of_toggle
#print axioms Madhyamaka.Ch26V09.gate_masks
#print axioms Madhyamaka.Ch26V09.gate_reopening_distinguishes
#print axioms Madhyamaka.Ch26V09.sufficiently_long_silence
#print axioms Madhyamaka.Ch26V09.arbitrary_prefix_not_eventual_absence
#print axioms Madhyamaka.Ch26V09.report_withheld_no_revision
#print axioms Madhyamaka.Ch26V09.independent_correction_can_change
#print axioms Madhyamaka.Ch26V09.correct_label_no_rule_change
#print axioms Madhyamaka.Ch26V09.input_invariant
#print axioms Madhyamaka.Ch26V09.clean_and_protected
#print axioms Madhyamaka.Ch26V09.invariant_region_not_reached
#print axioms Madhyamaka.Ch26V09.training_update_can_fail_with_wrong_data
