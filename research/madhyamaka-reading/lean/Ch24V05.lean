import Lean
namespace Madhyamaka.Ch24V05
-- Abstract implication models, not definitions of the Three Jewels.
def JointAbsenceBridge (b d s : Prop) : Prop := b → d ∨ s
def BothNeeded (b d s : Prop) : Prop := b → d ∧ s
theorem both_absent_no_b {b d s : Prop} (h : JointAbsenceBridge b d s)
    (nd : ¬ d) (ns : ¬ s) : ¬ b := fun hb => (h hb).elim nd ns
theorem stronger_implies_joint {b d s : Prop} (h : BothNeeded b d s) :
    JointAbsenceBridge b d s := fun hb => Or.inl (h hb).1
theorem stronger_no_d {b d s : Prop} (h : BothNeeded b d s) (n : ¬ d) : ¬ b :=
  fun hb => n (h hb).1
theorem stronger_no_s {b d s : Prop} (h : BothNeeded b d s) (n : ¬ s) : ¬ b :=
  fun hb => n (h hb).2
theorem joint_not_stronger : JointAbsenceBridge True True False ∧
    ¬ BothNeeded True True False :=
  ⟨fun _ => Or.inl True.intro,fun h => (h True.intro).2⟩
theorem joint_not_single_d : JointAbsenceBridge True False True ∧ ¬ False :=
  ⟨fun _ => Or.inr True.intro,fun h => h⟩
theorem bridge_needed :
    ¬ ∀ b d s : Prop, (¬ d) → (¬ s) → ¬ b := by
  intro h
  exact h True False False (fun k => k) (fun k => k) True.intro
theorem both_not_sufficient :
    ¬ ∀ b d s : Prop, BothNeeded b d s → d → s → b := by
  intro h
  exact h False True True (fun k => False.elim k) True.intro True.intro
theorem no_b_not_no_d_s :
    ¬ ∀ b d s : Prop, BothNeeded b d s → (¬ b) → (¬ d ∧ ¬ s) := by
  intro h
  exact (h False True True (fun k => False.elim k) (fun k => k)).1 True.intro
-- A toy monotone proof-availability update, not metaphysical causation.
structure Board where
  d : Bool
  s : Bool
  b : Bool
  deriving DecidableEq, Repr
def empty : Board := ⟨false,false,false⟩
def full : Board := ⟨true,true,true⟩
def seedD : Board := ⟨true,false,false⟩
def seedS : Board := ⟨false,true,false⟩
def seedB : Board := ⟨false,false,true⟩
def seedDS : Board := ⟨true,true,false⟩
def bitLe (a b : Bool) : Prop := a = true → b = true
def LEq (a b : Board) : Prop := bitLe a.d b.d ∧ bitLe a.s b.s ∧ bitLe a.b b.b
theorem bit_refl (a : Bool) : bitLe a a := fun h => h
theorem bit_trans {a b c : Bool} (h : bitLe a b) (k : bitLe b c) : bitLe a c :=
  fun e => k (h e)
theorem bit_or {a b c d : Bool} (h : bitLe a b) (k : bitLe c d) :
    bitLe (a || c) (b || d) := by
  cases a <;> cases c <;> cases b <;> cases d <;> simp_all [bitLe]
theorem bit_and {a b c d : Bool} (h : bitLe a b) (k : bitLe c d) :
    bitLe (a && c) (b && d) := by
  cases a <;> cases c <;> cases b <;> cases d <;> simp_all [bitLe]
theorem bit_left (a b : Bool) : bitLe a (a || b) := by cases a <;> cases b <;> simp [bitLe]
theorem le_refl (a : Board) : LEq a a := ⟨bit_refl _,bit_refl _,bit_refl _⟩
theorem le_trans {a b c : Board} (h : LEq a b) (k : LEq b c) : LEq a c :=
  ⟨bit_trans h.1 k.1,bit_trans h.2.1 k.2.1,bit_trans h.2.2 k.2.2⟩
theorem empty_le (a : Board) : LEq empty a := by
  exact ⟨fun h => Bool.noConfusion h,fun h => Bool.noConfusion h,fun h => Bool.noConfusion h⟩
def step (seed a : Board) : Board :=
  ⟨(a.d || seed.d) || a.b,(a.s || seed.s) || a.b,(a.b || seed.b) || (a.d && a.s)⟩
theorem step_extensive (seed a : Board) : LEq a (step seed a) :=
  ⟨bit_trans (bit_left _ _) (bit_left _ _),
   bit_trans (bit_left _ _) (bit_left _ _),
   bit_trans (bit_left _ _) (bit_left _ _)⟩
theorem step_mono (seed : Board) {a b : Board} (h : LEq a b) :
    LEq (step seed a) (step seed b) :=
  ⟨bit_or (bit_or h.1 (bit_refl _)) h.2.2,
   bit_or (bit_or h.2.1 (bit_refl _)) h.2.2,
   bit_or (bit_or h.2.2 (bit_refl _)) (bit_and h.1 h.2.1)⟩
theorem seed_mono (a : Board) {s t : Board} (h : LEq s t) :
    LEq (step s a) (step t a) :=
  ⟨bit_or (bit_or (bit_refl _) h.1) (bit_refl _),
   bit_or (bit_or (bit_refl _) h.2.1) (bit_refl _),
   bit_or (bit_or (bit_refl _) h.2.2) (bit_refl _)⟩
def run (seed initial : Board) : Nat → Board
  | 0 => initial
  | n+1 => step seed (run seed initial n)
theorem run_empty_no_seed (n : Nat) : run empty empty n = empty := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,ih]; rfl
theorem run_full_no_seed (n : Nat) : run empty full n = full := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,ih]; rfl
theorem fixed_not_derivable : step empty full = full ∧
    ∀ n, run empty empty n ≠ full := by
  refine ⟨rfl,?_⟩
  intro n
  rw [run_empty_no_seed]
  decide
theorem step_ascending (seed a : Board) (n : Nat) :
    LEq (run seed a n) (run seed a (n+1)) := step_extensive _ _
theorem reaches_fixed_bound (seed initial : Board) :
    step seed (run seed initial 2) = run seed initial 2 := by
  cases seed with
  | mk d s b =>
    cases initial with
    | mk dd ss bb =>
      cases d <;> cases s <;> cases b <;> cases dd <;> cases ss <;> cases bb <;> decide
theorem run_after_two (seed initial : Board) (k : Nat) :
    run seed initial (k+2) = run seed initial 2 := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [show k.succ + 2 = (k+2)+1 by omega,run,ih]
    exact reaches_fixed_bound _ _
theorem run_below_fixed (seed initial fixed : Board) (h : LEq initial fixed)
    (hf : step seed fixed = fixed) (n : Nat) : LEq (run seed initial n) fixed := by
  induction n with
  | zero => exact h
  | succ n ih =>
    rw [run, ← hf]
    exact step_mono seed ih
theorem least_fixed (seed fixed : Board) (hf : step seed fixed = fixed) :
    LEq (run seed empty 2) fixed := run_below_fixed _ _ _ (empty_le _) hf 2
theorem d_only (n : Nat) : run seedD empty (n+1) = seedD := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,ih]; rfl
theorem s_only (n : Nat) : run seedS empty (n+1) = seedS := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,ih]; rfl
theorem two_seeds_full : run seedDS empty 2 = full := rfl
theorem b_seed_full : run seedB empty 2 = full := rfl
theorem different_sources_same_outcome : run seedDS empty 2 = run seedB empty 2 ∧
    seedDS ≠ seedB := ⟨rfl,by decide⟩
theorem no_seed_decoder : ¬ ∃ f : Board → Board, ∀ seed, f (run seed empty 2) = seed := by
  rintro ⟨f,h⟩
  have e : seedDS = seedB := (h seedDS).symm.trans (h seedB)
  exact different_sources_same_outcome.2 e
def archive (seed : Board) : List Board := [empty,run seed empty 1,run seed empty 2]
theorem different_source_histories : archive seedDS ≠ archive seedB := by decide
theorem no_history_decoder :
    ¬ ∃ f : Board → List Board, ∀ seed, f (run seed empty 2) = archive seed := by
  rintro ⟨f,h⟩
  exact different_source_histories ((h seedDS).symm.trans (h seedB))
-- Fresh recomputation and historical receipts are distinct.
def revalidate (newSeed : Board) : Board := run newSeed empty 2
theorem withdrawn_seed_no_current : revalidate empty = empty := rfl
theorem old_record_not_current :
    run seedDS empty 2 = full ∧ revalidate empty = empty := ⟨rfl,rfl⟩
theorem merely_continuing_not_revalidation :
    run empty full 2 = full ∧ revalidate empty ≠ full := ⟨rfl,by decide⟩
def observed (seen : Bool) (a : Board) : Option Board := if seen then some a else none
theorem missing_not_empty (a : Board) : observed false a ≠ some empty := by simp [observed]
theorem missing_ambiguity : observed false full = observed false empty := rfl
theorem no_missing_decoder : ¬ ∃ f : Option Board → Board, ∀ a, f (observed false a) = a := by
  rintro ⟨f,h⟩
  have e : full = empty := (h full).symm.trans (h empty)
  cases e
theorem no_both_not_both_absent : ¬ (True ∧ False) ∧ ¬ (¬ True ∧ ¬ False) :=
  ⟨fun h => h.2,fun h => h.1 True.intro⟩
theorem absence_bridge_double_neg {b d s : Prop}
    (h : (¬ d ∧ ¬ s) → ¬ b) (hb : b) : ¬ ¬ (d ∨ s) :=
  fun n => h ⟨fun hd => n (Or.inl hd),fun hs => n (Or.inr hs)⟩ hb
theorem absence_bridge_classical {b d s : Prop}
    (h : (¬ d ∧ ¬ s) → ¬ b) : JointAbsenceBridge b d s := by
  classical
  intro hb
  by_cases hd : d
  · exact Or.inl hd
  · by_cases hs : s
    · exact Or.inr hs
    · exact False.elim (h ⟨hd,hs⟩ hb)
theorem full_iff_seed (seed : Board) : run seed empty 2 = full ↔
    (seed.b = true ∨ (seed.d = true ∧ seed.s = true)) := by
  cases seed with
  | mk d s b => cases d <;> cases s <;> cases b <;> simp [run,step,empty,full]
-- Acceptance flags are separately supplied by the containing context.
def acceptedSeed (candidate acceptance : Board) : Board :=
  ⟨candidate.d && acceptance.d,candidate.s && acceptance.s,candidate.b && acceptance.b⟩
theorem reject_all_seed (candidate : Board) : acceptedSeed candidate empty = empty := by
  cases candidate with
  | mk d s b => cases d <;> cases s <;> cases b <;> rfl
theorem unaccepted_candidate_not_derived (candidate : Board) (n : Nat) :
    run (acceptedSeed candidate empty) empty n = empty := by
  rw [reject_all_seed]
  exact run_empty_no_seed n
theorem accepted_context_changes : acceptedSeed full empty = empty ∧
    acceptedSeed full seedDS = seedDS := ⟨rfl,rfl⟩
end Madhyamaka.Ch24V05
#eval Lean.versionString
#print axioms Madhyamaka.Ch24V05.both_absent_no_b
#print axioms Madhyamaka.Ch24V05.stronger_implies_joint
#print axioms Madhyamaka.Ch24V05.stronger_no_d
#print axioms Madhyamaka.Ch24V05.stronger_no_s
#print axioms Madhyamaka.Ch24V05.joint_not_stronger
#print axioms Madhyamaka.Ch24V05.joint_not_single_d
#print axioms Madhyamaka.Ch24V05.bridge_needed
#print axioms Madhyamaka.Ch24V05.both_not_sufficient
#print axioms Madhyamaka.Ch24V05.no_b_not_no_d_s
#print axioms Madhyamaka.Ch24V05.bit_refl
#print axioms Madhyamaka.Ch24V05.bit_trans
#print axioms Madhyamaka.Ch24V05.bit_or
#print axioms Madhyamaka.Ch24V05.bit_and
#print axioms Madhyamaka.Ch24V05.bit_left
#print axioms Madhyamaka.Ch24V05.le_refl
#print axioms Madhyamaka.Ch24V05.le_trans
#print axioms Madhyamaka.Ch24V05.empty_le
#print axioms Madhyamaka.Ch24V05.step_extensive
#print axioms Madhyamaka.Ch24V05.step_mono
#print axioms Madhyamaka.Ch24V05.seed_mono
#print axioms Madhyamaka.Ch24V05.run_empty_no_seed
#print axioms Madhyamaka.Ch24V05.run_full_no_seed
#print axioms Madhyamaka.Ch24V05.fixed_not_derivable
#print axioms Madhyamaka.Ch24V05.step_ascending
#print axioms Madhyamaka.Ch24V05.reaches_fixed_bound
#print axioms Madhyamaka.Ch24V05.run_after_two
#print axioms Madhyamaka.Ch24V05.run_below_fixed
#print axioms Madhyamaka.Ch24V05.least_fixed
#print axioms Madhyamaka.Ch24V05.d_only
#print axioms Madhyamaka.Ch24V05.s_only
#print axioms Madhyamaka.Ch24V05.two_seeds_full
#print axioms Madhyamaka.Ch24V05.b_seed_full
#print axioms Madhyamaka.Ch24V05.different_sources_same_outcome
#print axioms Madhyamaka.Ch24V05.no_seed_decoder
#print axioms Madhyamaka.Ch24V05.different_source_histories
#print axioms Madhyamaka.Ch24V05.no_history_decoder
#print axioms Madhyamaka.Ch24V05.withdrawn_seed_no_current
#print axioms Madhyamaka.Ch24V05.old_record_not_current
#print axioms Madhyamaka.Ch24V05.merely_continuing_not_revalidation
#print axioms Madhyamaka.Ch24V05.missing_not_empty
#print axioms Madhyamaka.Ch24V05.missing_ambiguity
#print axioms Madhyamaka.Ch24V05.no_missing_decoder
#print axioms Madhyamaka.Ch24V05.no_both_not_both_absent
#print axioms Madhyamaka.Ch24V05.absence_bridge_double_neg
#print axioms Madhyamaka.Ch24V05.absence_bridge_classical
#print axioms Madhyamaka.Ch24V05.full_iff_seed
#print axioms Madhyamaka.Ch24V05.reject_all_seed
#print axioms Madhyamaka.Ch24V05.unaccepted_candidate_not_derived
#print axioms Madhyamaka.Ch24V05.accepted_context_changes
