import Lean
namespace Madhyamaka.Ch27V19
def Incoming (R : A → A → Prop) : Prop := ∀ x, ∃ y, R y x
def Outgoing (R : A → A → Prop) : Prop := ∀ x, ∃ y, R x y
def Start (R : A → A → Prop) (x : A) : Prop := ∀ y, ¬ R y x
def End (R : A → A → Prop) (x : A) : Prop := ∀ y, ¬ R x y
def Preserves (R : A → A → Prop) (k : A → K) : Prop := ∀ x y, R x y → k x = k y
def StrictTime (R : A → A → Prop) (t : A → Int) : Prop := ∀ x y, R x y → t x < t y
inductive Path (R : A → A → Prop) : A → A → Prop
  | refl (x) : Path R x x
  | step {x y z} : R x y → Path R y z → Path R x z
inductive PositivePath (R : A → A → Prop) : A → A → Prop
  | one {x y} : R x y → PositivePath R x y
  | cons {x y z} : R x y → PositivePath R y z → PositivePath R x z

variable {A K : Type} {R : A → A → Prop} {k : A → K} {t : A → Int} {x y : A}

theorem incoming_no_start (h : Incoming R) (x : A) : ¬ Start R x := by
  intro hs
  obtain ⟨y, hy⟩ := h x
  exact hs y hy
theorem outgoing_no_end (h : Outgoing R) (x : A) : ¬ End R x := by
  intro hs
  obtain ⟨y, hy⟩ := h x
  exact hs y hy
theorem no_start_incoming (h : ∀ x, ¬ Start R x) : Incoming R := by
  classical
  intro x
  apply Classical.byContradiction
  intro hn
  apply h x
  intro y hy
  exact hn ⟨y, hy⟩
theorem no_end_outgoing (h : ∀ x, ¬ End R x) : Outgoing R := by
  classical
  intro x
  apply Classical.byContradiction
  intro hn
  apply h x
  intro y hy
  exact hn ⟨y, hy⟩
theorem start_blocks_incoming (hs : Start R x) : ¬ Incoming R := by
  intro h
  exact incoming_no_start h x hs
theorem end_blocks_outgoing (hs : End R x) : ¬ Outgoing R := by
  intro h
  exact outgoing_no_end h x hs
theorem converse_incoming (R : A → A → Prop) : Incoming (fun x y => R y x) ↔ Outgoing R := Iff.rfl
theorem converse_outgoing (R : A → A → Prop) : Outgoing (fun x y => R y x) ↔ Incoming R := Iff.rfl
theorem vacuous_empty : Incoming (fun (_ _ : Empty) => False) ∧ Outgoing (fun (_ _ : Empty) => False) := by
  constructor <;> intro x <;> exact Empty.elim x
theorem no_edges_no_incoming (x : A) : ¬ Incoming (fun (_ _ : A) => False) := by
  intro h
  obtain ⟨_, hy⟩ := h x
  exact hy
theorem path_preserves (h : Preserves R k) (p : Path R x y) : k x = k y := by
  induction p with
  | refl => rfl
  | step e _ ih => exact (h _ _ e).trans ih
theorem connected_key (h : Preserves R k) (connected : ∀ x y, Path R x y ∨ Path R y x) : ∀ x y, k x = k y := by
  intro x y
  rcases connected x y with p | p
  · exact path_preserves h p
  · exact (path_preserves h p).symm
theorem constant_preserved (R : A → A → Prop) (v : K) : Preserves R (fun _ => v) := by
  intro _ _ _
  rfl
theorem strict_positive (h : StrictTime R t) (p : PositivePath R x y) : t x < t y := by
  induction p with
  | one e => exact h _ _ e
  | cons e _ ih => exact Int.lt_trans (h _ _ e) ih
theorem no_positive_cycle (h : StrictTime R t) (x : A) : ¬ PositivePath R x x := by
  intro p
  exact (Int.lt_irrefl _) (strict_positive h p)
theorem strict_not_reflexive (h : StrictTime R t) (x : A) : ¬ R x x := by
  intro e
  exact (Int.lt_irrefl _) (h _ _ e)
theorem strict_not_symmetric (h : StrictTime R t) (e : R x y) : ¬ R y x := by
  intro f
  have h1 := h _ _ e
  have h2 := h _ _ f
  omega

def NatStep (x y : Nat) : Prop := y = x + 1
def IntStep (x y : Int) : Prop := y = x + 1
theorem nat_outgoing : Outgoing NatStep := by
  intro x
  exact ⟨x+1, rfl⟩
theorem nat_start : Start NatStep 0 := by
  intro y h
  unfold NatStep at h
  omega
theorem nat_not_incoming : ¬ Incoming NatStep := start_blocks_incoming nat_start
theorem reverse_nat_incoming : Incoming (fun x y => NatStep y x) := (converse_incoming _).2 nat_outgoing
theorem reverse_nat_not_outgoing : ¬ Outgoing (fun x y => NatStep y x) := by
  intro h
  exact nat_not_incoming ((converse_outgoing _).1 h)
theorem int_incoming : Incoming IntStep := by
  intro x
  refine ⟨x-1, ?_⟩
  unfold IntStep
  omega
theorem int_outgoing : Outgoing IntStep := by
  intro x
  exact ⟨x+1, rfl⟩
theorem int_strict : StrictTime IntStep id := by
  intro x y h
  unfold IntStep at h
  change x < y
  omega
theorem int_no_cycle (x : Int) : ¬ PositivePath IntStep x x := no_positive_cycle int_strict x
theorem int_no_fixed_state (x : Int) : ¬ IntStep x x := strict_not_reflexive int_strict x
theorem int_no_start (x : Int) : ¬ Start IntStep x := incoming_no_start int_incoming x
theorem int_constant_observation : Preserves IntStep (fun (_ : Int) => true) := constant_preserved _ _
theorem int_key_can_change : ¬ Preserves IntStep id := by
  intro h
  have he : IntStep 0 1 := by rfl
  have hc := h 0 1 he
  change (0 : Int) = 1 at hc
  omega
theorem int_distinct_states_same_observation : ∃ x y : Int, x ≠ y ∧ (fun (_ : Int) => true) x = (fun (_ : Int) => true) y :=
  ⟨0, 1, by decide, rfl⟩
def Flip (x y : Bool) : Prop := y = !x
theorem flip_incoming : Incoming Flip := by
  intro x
  refine ⟨!x, ?_⟩
  cases x <;> rfl
theorem flip_outgoing : Outgoing Flip := by
  intro x
  exact ⟨!x, rfl⟩
theorem flip_cycle (x : Bool) : PositivePath Flip x x := by
  cases x
  · exact PositivePath.cons (y := true) rfl (PositivePath.one rfl)
  · exact PositivePath.cons (y := false) rfl (PositivePath.one rfl)
theorem flip_no_strict_time (t : Bool → Int) : ¬ StrictTime Flip t := by
  intro h
  exact no_positive_cycle h false (flip_cycle false)
theorem disconnected_preserved : Preserves (fun x y : Bool => x = y) id := by
  intro x y h
  exact h
theorem disconnected_not_constant : ¬ (∀ x y : Bool, id x = id y) := by
  intro h
  have he := h false true
  contradiction
theorem windows_agree (x y : Nat) : NatStep x y ↔ IntStep (Int.ofNat x) (Int.ofNat y) := by
  change y = x + 1 ↔ (y : Int) = (x : Int) + 1
  omega
theorem window_external_predecessor : IntStep (-1) 0 ∧ ¬ ∃ n : Nat, IntStep (Int.ofNat n) 0 := by
  constructor
  · rfl
  · intro ⟨n,h⟩
    change (0 : Int) = (n : Int) + 1 at h
    omega
theorem finite_observation_not_global_start (N : Nat) :
    (∀ x y : Nat, x ≤ N → y ≤ N → (NatStep x y ↔ IntStep (Int.ofNat x) (Int.ofNat y))) ∧
    Start NatStep 0 ∧ ¬ Start IntStep 0 := by
  exact ⟨fun x y _ _ => windows_agree x y, nat_start, int_no_start 0⟩
theorem same_incoming_outgoing_different_cycles :
  Incoming Flip ∧ Outgoing Flip ∧ Incoming IntStep ∧ Outgoing IntStep ∧
  PositivePath Flip false false ∧ ¬ PositivePath IntStep 0 0 :=
  ⟨flip_incoming, flip_outgoing, int_incoming, int_outgoing, flip_cycle false, int_no_cycle 0⟩

inductive Zigzag (R : A → A → Prop) : A → A → Prop
  | refl (x : A) : Zigzag R x x
  | forward {x y z} : R x y → Zigzag R y z → Zigzag R x z
  | backward {x y z} : R y x → Zigzag R y z → Zigzag R x z
theorem zigzag_preserves (h : Preserves R k) (p : Zigzag R x y) : k x = k y := by
  induction p with
  | refl => rfl
  | forward e _ ih => exact (h _ _ e).trans ih
  | backward e _ ih => exact (h _ _ e).symm.trans ih
theorem zigzag_global (h : Preserves R k) (c : ∀ x y, Zigzag R x y) (base : A) :
    ∃ v, ∀ x, k x = v := ⟨k base, fun x => zigzag_preserves h (c x base)⟩
theorem global_key_unique (base : A) (u v : K) (hu : ∀ x, k x = u) (hv : ∀ x, k x = v) :
    u = v := (hu base).symm.trans (hv base)
theorem empty_key_not_unique :
    (∀ x : Empty, (fun _ => false) x = false) ∧
    (∀ x : Empty, (fun _ => false) x = true) ∧ false ≠ true := by
  exact ⟨fun x => Empty.elim x, fun x => Empty.elim x, by decide⟩
theorem local_window_can_have_start (N : Nat) :
    ∀ y : Nat, y ≤ N → ¬ IntStep (Int.ofNat y) 0 := by
  intro y _ hy
  have h := (window_external_predecessor).2
  exact h ⟨y,hy⟩

end Madhyamaka.Ch27V19
#eval Lean.versionString
#print axioms Madhyamaka.Ch27V19.incoming_no_start
#print axioms Madhyamaka.Ch27V19.outgoing_no_end
#print axioms Madhyamaka.Ch27V19.no_start_incoming
#print axioms Madhyamaka.Ch27V19.no_end_outgoing
#print axioms Madhyamaka.Ch27V19.start_blocks_incoming
#print axioms Madhyamaka.Ch27V19.end_blocks_outgoing
#print axioms Madhyamaka.Ch27V19.converse_incoming
#print axioms Madhyamaka.Ch27V19.converse_outgoing
#print axioms Madhyamaka.Ch27V19.vacuous_empty
#print axioms Madhyamaka.Ch27V19.no_edges_no_incoming
#print axioms Madhyamaka.Ch27V19.path_preserves
#print axioms Madhyamaka.Ch27V19.connected_key
#print axioms Madhyamaka.Ch27V19.constant_preserved
#print axioms Madhyamaka.Ch27V19.strict_positive
#print axioms Madhyamaka.Ch27V19.no_positive_cycle
#print axioms Madhyamaka.Ch27V19.strict_not_reflexive
#print axioms Madhyamaka.Ch27V19.strict_not_symmetric
#print axioms Madhyamaka.Ch27V19.nat_outgoing
#print axioms Madhyamaka.Ch27V19.nat_start
#print axioms Madhyamaka.Ch27V19.nat_not_incoming
#print axioms Madhyamaka.Ch27V19.reverse_nat_incoming
#print axioms Madhyamaka.Ch27V19.reverse_nat_not_outgoing
#print axioms Madhyamaka.Ch27V19.int_incoming
#print axioms Madhyamaka.Ch27V19.int_outgoing
#print axioms Madhyamaka.Ch27V19.int_strict
#print axioms Madhyamaka.Ch27V19.int_no_cycle
#print axioms Madhyamaka.Ch27V19.int_no_fixed_state
#print axioms Madhyamaka.Ch27V19.int_no_start
#print axioms Madhyamaka.Ch27V19.int_constant_observation
#print axioms Madhyamaka.Ch27V19.int_key_can_change
#print axioms Madhyamaka.Ch27V19.int_distinct_states_same_observation
#print axioms Madhyamaka.Ch27V19.flip_incoming
#print axioms Madhyamaka.Ch27V19.flip_outgoing
#print axioms Madhyamaka.Ch27V19.flip_cycle
#print axioms Madhyamaka.Ch27V19.flip_no_strict_time
#print axioms Madhyamaka.Ch27V19.disconnected_preserved
#print axioms Madhyamaka.Ch27V19.disconnected_not_constant
#print axioms Madhyamaka.Ch27V19.windows_agree
#print axioms Madhyamaka.Ch27V19.window_external_predecessor
#print axioms Madhyamaka.Ch27V19.finite_observation_not_global_start
#print axioms Madhyamaka.Ch27V19.same_incoming_outgoing_different_cycles
#print axioms Madhyamaka.Ch27V19.zigzag_preserves
#print axioms Madhyamaka.Ch27V19.zigzag_global
#print axioms Madhyamaka.Ch27V19.global_key_unique
#print axioms Madhyamaka.Ch27V19.empty_key_not_unique
#print axioms Madhyamaka.Ch27V19.local_window_can_have_start
