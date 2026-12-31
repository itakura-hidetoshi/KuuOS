import Lean
namespace Madhyamaka.Ch25V21
#eval Lean.versionString

def FutureUnbounded (P : Int → Prop) : Prop := ∀ t, ∃ u, t ≤ u ∧ P u
def PastUnbounded (P : Int → Prop) : Prop := ∀ t, ∃ u, u ≤ t ∧ P u
def Always (P : Int → Prop) : Prop := ∀ t, P t
def Beyond (P : Int → Prop) (t : Int) : Prop := ∀ u, t < u → ¬ P u
def Before (P : Int → Prop) (t : Int) : Prop := ∀ u, u < t → ¬ P u
def WindowEq (P Q : Int → Prop) (lo hi : Int) : Prop :=
  ∀ t, lo ≤ t → t ≤ hi → (P t ↔ Q t)
def Shift (P : Int → Prop) (k : Int) : Int → Prop := fun t => P (t + k)
def EventuallyAlways (P : Int → Prop) : Prop := ∃ t, ∀ u, t ≤ u → P u

theorem always_future {P : Int → Prop} (h : Always P) : FutureUnbounded P :=
  fun t => ⟨t,Int.le_refl _,h t⟩
theorem always_past {P : Int → Prop} (h : Always P) : PastUnbounded P :=
  fun t => ⟨t,Int.le_refl _,h t⟩
theorem eventual_future {P : Int → Prop} (h : EventuallyAlways P) : FutureUnbounded P := by
  obtain ⟨t,h⟩ := h
  intro u
  refine ⟨max u t,?_,h _ ?_⟩ <;> omega
theorem future_mono {P Q : Int → Prop} (h : ∀ t, P t → Q t) (f : FutureUnbounded P) :
    FutureUnbounded Q := fun t => let ⟨u,e,p⟩ := f t; ⟨u,e,h u p⟩
theorem past_mono {P Q : Int → Prop} (h : ∀ t, P t → Q t) (f : PastUnbounded P) :
    PastUnbounded Q := fun t => let ⟨u,e,p⟩ := f t; ⟨u,e,h u p⟩
theorem beyond_not_future {P : Int → Prop} {t : Int} (h : Beyond P t) : ¬ FutureUnbounded P := by
  intro f
  obtain ⟨u,e,p⟩ := f (t+1)
  exact h u (by omega) p
theorem before_not_past {P : Int → Prop} {t : Int} (h : Before P t) : ¬ PastUnbounded P := by
  intro f
  obtain ⟨u,e,p⟩ := f (t-1)
  exact h u (by omega) p
theorem not_future_iff_bound (P : Int → Prop) : ¬ FutureUnbounded P ↔ ∃ t, Beyond P t := by
  constructor
  · intro h
    classical
    apply Classical.byContradiction
    intro hn
    apply h
    intro t
    apply Classical.byContradiction
    intro e
    apply hn
    exact ⟨t,fun u hu p => e ⟨u,by omega,p⟩⟩
  · intro ⟨t,h⟩
    exact beyond_not_future h
theorem not_past_iff_bound (P : Int → Prop) : ¬ PastUnbounded P ↔ ∃ t, Before P t := by
  constructor
  · intro h
    classical
    apply Classical.byContradiction
    intro hn
    apply h
    intro t
    apply Classical.byContradiction
    intro e
    apply hn
    exact ⟨t,fun u hu p => e ⟨u,by omega,p⟩⟩
  · intro ⟨t,h⟩
    exact before_not_past h
theorem shift_future (P : Int → Prop) (k : Int) : FutureUnbounded (Shift P k) ↔ FutureUnbounded P := by
  constructor
  · intro h t
    obtain ⟨u,e,p⟩ := h (t-k)
    exact ⟨u+k,by omega,p⟩
  · intro h t
    obtain ⟨u,e,p⟩ := h (t+k)
    refine ⟨u-k,by omega,?_⟩
    unfold Shift
    have a : u-k+k=u := by omega
    rwa [a]
theorem shift_past (P : Int → Prop) (k : Int) : PastUnbounded (Shift P k) ↔ PastUnbounded P := by
  constructor
  · intro h t
    obtain ⟨u,e,p⟩ := h (t-k)
    exact ⟨u+k,by omega,p⟩
  · intro h t
    obtain ⟨u,e,p⟩ := h (t+k)
    refine ⟨u-k,by omega,?_⟩
    unfold Shift
    have a : u-k+k=u := by omega
    rwa [a]
theorem shift_always (P : Int → Prop) (k : Int) : Always (Shift P k) ↔ Always P := by
  constructor
  · intro h t
    have p := h (t-k)
    unfold Shift at p
    have e : t-k+k=t := by omega
    rwa [e] at p
  · intro h t
    exact h (t+k)
theorem shift_window {P Q : Int → Prop} {lo hi : Int} (h : WindowEq P Q lo hi) (k : Int) :
    WindowEq (Shift P k) (Shift Q k) (lo-k) (hi-k) :=
  fun t a b => h (t+k) (by omega) (by omega)
theorem window_refl (P : Int → Prop) (lo hi : Int) : WindowEq P P lo hi := fun _ _ _ => Iff.rfl
theorem window_symm {P Q : Int → Prop} {lo hi : Int} (h : WindowEq P Q lo hi) : WindowEq Q P lo hi :=
  fun t a b => (h t a b).symm
theorem window_trans {P Q R : Int → Prop} {lo hi : Int} (h : WindowEq P Q lo hi)
    (k : WindowEq Q R lo hi) : WindowEq P R lo hi := fun t a b => (h t a b).trans (k t a b)
theorem window_restrict {P Q : Int → Prop} {lo hi lo' hi' : Int}
    (h : WindowEq P Q lo hi) (a : lo ≤ lo') (b : hi' ≤ hi) : WindowEq P Q lo' hi' :=
  fun t c d => h t (Int.le_trans a c) (Int.le_trans d b)
theorem window_empty (P Q : Int → Prop) {lo hi : Int} (h : hi < lo) : WindowEq P Q lo hi := by
  intro t a b
  omega
theorem all_windows_pointwise {P Q : Int → Prop} (h : ∀ lo hi, WindowEq P Q lo hi) :
    ∀ t, P t ↔ Q t := fun t => h t t t (Int.le_refl _) (Int.le_refl _)
theorem all_windows_future {P Q : Int → Prop} (h : ∀ lo hi, WindowEq P Q lo hi) :
    FutureUnbounded P ↔ FutureUnbounded Q :=
  ⟨future_mono (fun t => (all_windows_pointwise h t).mp),future_mono (fun t => (all_windows_pointwise h t).mpr)⟩
theorem all_windows_past {P Q : Int → Prop} (h : ∀ lo hi, WindowEq P Q lo hi) :
    PastUnbounded P ↔ PastUnbounded Q :=
  ⟨past_mono (fun t => (all_windows_pointwise h t).mp),past_mono (fun t => (all_windows_pointwise h t).mpr)⟩

def FiniteInterval (lo hi : Int) : Int → Prop := fun t => lo ≤ t ∧ t ≤ hi
def Full : Int → Prop := fun _ => True
def FutureRay (lo : Int) : Int → Prop := fun t => lo ≤ t
def PastRay (hi : Int) : Int → Prop := fun t => t ≤ hi

theorem finite_window_agrees (lo hi : Int) : WindowEq (FiniteInterval lo hi) Full lo hi :=
  fun _ a b => ⟨fun _ => True.intro,fun _ => ⟨a,b⟩⟩
theorem finite_beyond (lo hi : Int) : Beyond (FiniteInterval lo hi) hi := by
  intro u e h
  exact (Int.not_le.mpr e) h.2
theorem finite_before (lo hi : Int) : Before (FiniteInterval lo hi) lo := by
  intro u e h
  exact (Int.not_le.mpr e) h.1
theorem finite_not_future (lo hi : Int) : ¬ FutureUnbounded (FiniteInterval lo hi) :=
  beyond_not_future (finite_beyond lo hi)
theorem finite_not_past (lo hi : Int) : ¬ PastUnbounded (FiniteInterval lo hi) :=
  before_not_past (finite_before lo hi)
theorem full_always : Always Full := fun _ => True.intro
theorem full_future : FutureUnbounded Full := always_future full_always
theorem full_past : PastUnbounded Full := always_past full_always
theorem window_not_future_identifying (lo hi : Int) :
    WindowEq (FiniteInterval lo hi) Full lo hi ∧
    ¬ FutureUnbounded (FiniteInterval lo hi) ∧ FutureUnbounded Full :=
  ⟨finite_window_agrees lo hi,finite_not_future lo hi,full_future⟩
theorem window_not_past_identifying (lo hi : Int) :
    WindowEq (FiniteInterval lo hi) Full lo hi ∧
    ¬ PastUnbounded (FiniteInterval lo hi) ∧ PastUnbounded Full :=
  ⟨finite_window_agrees lo hi,finite_not_past lo hi,full_past⟩
theorem forward_ray_future (lo : Int) : FutureUnbounded (FutureRay lo) := by
  intro t
  exact ⟨max t lo,by omega,by unfold FutureRay; omega⟩
theorem forward_ray_not_past (lo : Int) : ¬ PastUnbounded (FutureRay lo) := by
  apply before_not_past (t:=lo)
  intro u h e
  unfold FutureRay at e
  omega
theorem backward_ray_past (hi : Int) : PastUnbounded (PastRay hi) := by
  intro t
  exact ⟨min t hi,by omega,by unfold PastRay; omega⟩
theorem backward_ray_not_future (hi : Int) : ¬ FutureUnbounded (PastRay hi) := by
  apply beyond_not_future (t:=hi)
  intro u h e
  unfold PastRay at e
  omega
theorem forward_ray_window (lo hi : Int) : WindowEq (FutureRay lo) Full lo hi :=
  fun _ a _ => ⟨fun _ => True.intro,fun _ => a⟩
theorem backward_ray_window (lo hi : Int) : WindowEq (PastRay hi) Full lo hi :=
  fun _ _ b => ⟨fun _ => True.intro,fun _ => b⟩
def Punctured : Int → Prop := fun t => t ≠ 0
theorem punctured_future : FutureUnbounded Punctured := by
  intro t
  exact ⟨max t 1,by omega,by unfold Punctured; omega⟩
theorem punctured_past : PastUnbounded Punctured := by
  intro t
  exact ⟨min t (-1),by omega,by unfold Punctured; omega⟩
theorem punctured_not_always : ¬ Always Punctured := fun h => h 0 rfl
theorem punctured_eventual : EventuallyAlways Punctured := by
  exact ⟨1,fun u e => by unfold Punctured; omega⟩
def EvenTime : Int → Prop := fun t => ∃ n : Int, t = 2*n
theorem even_future : FutureUnbounded EvenTime := by
  intro t
  let n := max t 0
  exact ⟨2*n,by dsimp [n]; omega,⟨n,rfl⟩⟩
theorem even_past : PastUnbounded EvenTime := by
  intro t
  let n := min t 0
  exact ⟨2*n,by dsimp [n]; omega,⟨n,rfl⟩⟩
theorem even_not_eventual : ¬ EventuallyAlways EvenTime := by
  intro ⟨t,h⟩
  let n := max t 0
  obtain ⟨m,e⟩ := h (2*n+1) (by dsimp [n]; omega)
  omega
theorem no_finite_window_classifier (lo hi : Int)
    (judge : (Int → Prop) → Prop)
    (locality : ∀ P Q, WindowEq P Q lo hi → (judge P ↔ judge Q)) :
    ¬ ∀ P, judge P ↔ FutureUnbounded P := by
  intro h
  have j := (h Full).mpr full_future
  have k := (locality (FiniteInterval lo hi) Full (finite_window_agrees lo hi)).mpr j
  exact finite_not_future lo hi ((h _).mp k)
theorem closed_world_bound {P : Int → Prop} {hi : Int}
    (h : ∀ t, P t → t ≤ hi) : Beyond P hi :=
  fun t e p => (Int.not_le.mpr e) (h t p)
theorem actual_end_requires_attainment {P : Int → Prop} {hi : Int}
    (h : Beyond P hi) (p : P hi) :
    P hi ∧ ∀ t, P t → t ≤ hi := by
  refine ⟨p,?_⟩
  intro t ht
  exact Int.le_of_not_gt (fun e => h t e ht)
theorem loose_bound_not_attained : Beyond (FiniteInterval 0 0) 1 ∧
    ¬ FiniteInterval 0 0 1 := by
  constructor
  · intro t e h
    unfold FiniteInterval at h
    omega
  · intro h
    unfold FiniteInterval at h
    omega

def PastEventuallyAlways (P : Int → Prop) : Prop := ∃ t, ∀ u, u ≤ t → P u
theorem past_eventual_unbounded {P : Int → Prop} (h : PastEventuallyAlways P) : PastUnbounded P := by
  obtain ⟨t,h⟩ := h
  intro u
  exact ⟨min t u,by omega,h _ (by omega)⟩
theorem punctured_past_eventual : PastEventuallyAlways Punctured := by
  exact ⟨-1,fun u e => by unfold Punctured; omega⟩
theorem two_tails_not_always : EventuallyAlways Punctured ∧ PastEventuallyAlways Punctured ∧
    ¬ Always Punctured := ⟨punctured_eventual,punctured_past_eventual,punctured_not_always⟩
theorem even_not_past_eventual : ¬ PastEventuallyAlways EvenTime := by
  intro ⟨t,h⟩
  let n := min t 0
  obtain ⟨m,e⟩ := h (2*n-1) (by dsimp [n]; omega)
  omega
theorem actual_negative_refutes_always {P : Int → Prop} {t : Int} (h : ¬ P t) : ¬ Always P :=
  fun all => h (all t)
theorem presence_not_constancy : (Always Full) ∧ ¬ (∀ s t : Int, id s = id t) := by
  refine ⟨full_always,?_⟩
  intro h
  have e : (0:Int) = 1 := h 0 1
  omega
def PresentAt (t x : Int) : Prop := t = x
theorem every_time_some_object : ∀ t, ∃ x, PresentAt t x := fun t => ⟨t,rfl⟩
theorem no_single_object_all_times : ¬ ∃ x, ∀ t, PresentAt t x := by
  intro ⟨x,h⟩
  have e : (0:Int) = 1 := (h 0).trans (h 1).symm
  omega
theorem fixed_window_shift_changes :
    ¬ WindowEq (FiniteInterval 0 0) (Shift (FiniteInterval 0 0) 1) 0 0 := by
  intro h
  have e := (h 0 (by omega) (by omega)).mp (show FiniteInterval 0 0 0 from ⟨by omega,by omega⟩)
  unfold Shift FiniteInterval at e
  omega
theorem all_finite_windows_local_bounded :
    ∀ lo hi, ∃ P, (∃ b, Beyond P b) ∧ WindowEq P Full lo hi :=
  fun lo hi => ⟨FiniteInterval lo hi,⟨hi,finite_beyond lo hi⟩,finite_window_agrees lo hi⟩
theorem no_single_bounded_all_windows :
    ¬ ∃ P, (∃ b, Beyond P b) ∧ ∀ lo hi, WindowEq P Full lo hi := by
  intro ⟨P,⟨b,hb⟩,h⟩
  exact beyond_not_future hb ((all_windows_future h).mpr full_future)
theorem propagate_absence {P : Int → Prop}
    (law : ∀ t, ¬ P t → ¬ P (t+1)) {b : Int} (h : ¬ P b) (n : Nat) :
    ¬ P (b+(n:Int)) := by
  induction n with
  | zero => simpa using h
  | succ n ih =>
    have e : b+((n+1:Nat):Int) = (b+(n:Int))+1 := by omega
    rw [e]
    exact law _ ih
theorem irreversible_bound {P : Int → Prop}
    (law : ∀ t, ¬ P t → ¬ P (t+1)) {b : Int} (h : ¬ P b) :
    ∀ u, b ≤ u → ¬ P u := by
  intro u e
  let n := (u-b).toNat
  have k : b+(n:Int) = u := by dsimp [n]; omega
  rw [← k]
  exact propagate_absence law h n
theorem irreversible_last {P : Int → Prop}
    (law : ∀ t, ¬ P t → ¬ P (t+1)) {b : Int} (h : ¬ P b) (p : P (b-1)) :
    P (b-1) ∧ ∀ t, P t → t ≤ b-1 := by
  apply actual_end_requires_attainment _ p
  intro t e
  exact irreversible_bound law h t (by omega)
theorem reversible_gap_counterexample :
    ¬ Punctured 0 ∧ Punctured 1 ∧ ¬ (∀ t, ¬ Punctured t → ¬ Punctured (t+1)) := by
  refine ⟨fun h => h rfl,by unfold Punctured; omega,?_⟩
  intro h
  exact h 0 (fun p => p rfl) (by unfold Punctured; omega)

end Madhyamaka.Ch25V21
#print axioms Madhyamaka.Ch25V21.always_future
#print axioms Madhyamaka.Ch25V21.always_past
#print axioms Madhyamaka.Ch25V21.eventual_future
#print axioms Madhyamaka.Ch25V21.future_mono
#print axioms Madhyamaka.Ch25V21.past_mono
#print axioms Madhyamaka.Ch25V21.beyond_not_future
#print axioms Madhyamaka.Ch25V21.before_not_past
#print axioms Madhyamaka.Ch25V21.not_future_iff_bound
#print axioms Madhyamaka.Ch25V21.not_past_iff_bound
#print axioms Madhyamaka.Ch25V21.shift_future
#print axioms Madhyamaka.Ch25V21.shift_past
#print axioms Madhyamaka.Ch25V21.shift_always
#print axioms Madhyamaka.Ch25V21.shift_window
#print axioms Madhyamaka.Ch25V21.window_refl
#print axioms Madhyamaka.Ch25V21.window_symm
#print axioms Madhyamaka.Ch25V21.window_trans
#print axioms Madhyamaka.Ch25V21.window_restrict
#print axioms Madhyamaka.Ch25V21.window_empty
#print axioms Madhyamaka.Ch25V21.all_windows_pointwise
#print axioms Madhyamaka.Ch25V21.all_windows_future
#print axioms Madhyamaka.Ch25V21.all_windows_past
#print axioms Madhyamaka.Ch25V21.finite_window_agrees
#print axioms Madhyamaka.Ch25V21.finite_beyond
#print axioms Madhyamaka.Ch25V21.finite_before
#print axioms Madhyamaka.Ch25V21.finite_not_future
#print axioms Madhyamaka.Ch25V21.finite_not_past
#print axioms Madhyamaka.Ch25V21.full_always
#print axioms Madhyamaka.Ch25V21.full_future
#print axioms Madhyamaka.Ch25V21.full_past
#print axioms Madhyamaka.Ch25V21.window_not_future_identifying
#print axioms Madhyamaka.Ch25V21.window_not_past_identifying
#print axioms Madhyamaka.Ch25V21.forward_ray_future
#print axioms Madhyamaka.Ch25V21.forward_ray_not_past
#print axioms Madhyamaka.Ch25V21.backward_ray_past
#print axioms Madhyamaka.Ch25V21.backward_ray_not_future
#print axioms Madhyamaka.Ch25V21.forward_ray_window
#print axioms Madhyamaka.Ch25V21.backward_ray_window
#print axioms Madhyamaka.Ch25V21.punctured_future
#print axioms Madhyamaka.Ch25V21.punctured_past
#print axioms Madhyamaka.Ch25V21.punctured_not_always
#print axioms Madhyamaka.Ch25V21.punctured_eventual
#print axioms Madhyamaka.Ch25V21.even_future
#print axioms Madhyamaka.Ch25V21.even_past
#print axioms Madhyamaka.Ch25V21.even_not_eventual
#print axioms Madhyamaka.Ch25V21.no_finite_window_classifier
#print axioms Madhyamaka.Ch25V21.closed_world_bound
#print axioms Madhyamaka.Ch25V21.actual_end_requires_attainment
#print axioms Madhyamaka.Ch25V21.loose_bound_not_attained
#print axioms Madhyamaka.Ch25V21.past_eventual_unbounded
#print axioms Madhyamaka.Ch25V21.punctured_past_eventual
#print axioms Madhyamaka.Ch25V21.two_tails_not_always
#print axioms Madhyamaka.Ch25V21.even_not_past_eventual
#print axioms Madhyamaka.Ch25V21.actual_negative_refutes_always
#print axioms Madhyamaka.Ch25V21.presence_not_constancy
#print axioms Madhyamaka.Ch25V21.every_time_some_object
#print axioms Madhyamaka.Ch25V21.no_single_object_all_times
#print axioms Madhyamaka.Ch25V21.fixed_window_shift_changes
#print axioms Madhyamaka.Ch25V21.all_finite_windows_local_bounded
#print axioms Madhyamaka.Ch25V21.no_single_bounded_all_windows
#print axioms Madhyamaka.Ch25V21.propagate_absence
#print axioms Madhyamaka.Ch25V21.irreversible_bound
#print axioms Madhyamaka.Ch25V21.irreversible_last
#print axioms Madhyamaka.Ch25V21.reversible_gap_counterexample
