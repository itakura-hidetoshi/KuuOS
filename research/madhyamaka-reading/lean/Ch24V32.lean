import Lean
namespace Madhyamaka.Ch24V32
#eval Lean.versionString
universe u v
variable {S : Type u} {A : Type v}
inductive Reach (R : S → S → Prop) (s : S) : S → Prop
  | refl : Reach R s s
  | step {x y : S} : Reach R s x → R x y → Reach R s y

def Possible (R : S → S → Prop) (G : S → Prop) (s : S) : Prop :=
  ∃ t, Reach R s t ∧ G t
def Closed (R : S → S → Prop) (P : S → Prop) := ∀ x y, P x → R x y → P y
def Subrel (R Q : S → S → Prop) := ∀ x y, R x y → Q x y
def Invariant (R : S → S → Prop) (G : S → Prop) := ∀ x y, R x y → (G x ↔ G y)

theorem reach_trans {R : S → S → Prop} {s t z : S}
    (h : Reach R s t) (k : Reach R t z) : Reach R s z := by
  induction k with
  | refl => exact h
  | step _ e ih => exact .step ih e

theorem closed_reach {R : S → S → Prop} {P : S → Prop} {s t : S}
    (c : Closed R P) (hs : P s) (r : Reach R s t) : P t := by
  induction r with
  | refl => exact hs
  | step _ e ih => exact c _ _ ih e

theorem nonqualification_no_reach {R : S → S → Prop} {G : S → Prop} {s : S}
    (c : Closed R (fun x => ¬ G x)) (hs : ¬ G s) : ¬ Possible R G s := by
  rintro ⟨t, r, ht⟩
  exact closed_reach c hs r ht

theorem fixed_no_gain {R : S → S → Prop} {G : S → Prop} {s : S}
    (f : Invariant R G) (hs : ¬ G s) : ¬ Possible R G s :=
  nonqualification_no_reach (fun x y hx e gy => hx ((f x y e).mpr gy)) hs

theorem actual_gain_refutes_fixed {R : S → S → Prop} {G : S → Prop} {s : S}
    (hs : ¬ G s) (h : Possible R G s) : ¬ Invariant R G :=
  fun f => fixed_no_gain f hs h

theorem no_possible_iff_reachable_nonqualification {R : S → S → Prop} {G : S → Prop} {s : S} :
    (¬ Possible R G s) ↔ ∀ t, Reach R s t → ¬ G t := by
  constructor
  · intro h t r g; exact h ⟨t,r,g⟩
  · rintro h ⟨t,r,g⟩; exact h t r g

theorem reachable_closed {R : S → S → Prop} {s : S} : Closed R (Reach R s) :=
  fun _ _ r e => .step r e

theorem obstacle_iff {R : S → S → Prop} {G : S → Prop} {s : S} :
    (¬ Possible R G s) ↔ ∃ P : S → Prop, P s ∧ Closed R P ∧ (∀ x, P x → ¬ G x) := by
  constructor
  · intro h
    exact ⟨Reach R s, .refl, reachable_closed, no_possible_iff_reachable_nonqualification.mp h⟩
  · rintro ⟨P, hs, c, d⟩ ⟨t,r,g⟩
    exact d t (closed_reach c hs r) g

theorem reach_mono {R Q : S → S → Prop} {s t : S} (h : Subrel R Q)
    (r : Reach R s t) : Reach Q s t := by
  induction r with
  | refl => exact .refl
  | step _ e ih => exact .step ih (h _ _ e)

theorem possible_mono {R Q : S → S → Prop} {G : S → Prop} {s : S}
    (h : Subrel R Q) : Possible R G s → Possible Q G s := by
  rintro ⟨t,r,g⟩
  exact ⟨t, reach_mono h r,g⟩

theorem obstruction_survives_extension {Q : S → S → Prop} {P G : S → Prop} {s : S}
    (hs : P s) (c : Closed Q P) (d : ∀ x, P x → ¬ G x) : ¬ Possible Q G s :=
  obstacle_iff.mpr ⟨P,hs,c,d⟩

theorem repair_crosses_obstacle {Q : S → S → Prop} {P G : S → Prop} {s : S}
    (hs : P s) (d : ∀ x, P x → ¬ G x) (p : Possible Q G s) : ¬ Closed Q P :=
  fun c => (obstacle_iff.mpr ⟨P,hs,c,d⟩) p

theorem repair_witness {R Q : S → S → Prop} {G : S → Prop} {s x y : S}
    (r : Reach R s x) (m : Subrel R Q) (e : Q x y) (g : G y) : Possible Q G s :=
  ⟨y,.step (reach_mono m r) e,g⟩

theorem goal_change_not_transition {R : S → S → Prop} {G H : S → Prop} {s : S}
    (g : H s) (n : ¬ Possible R G s) : Possible R H s ∧ ¬ Possible R G s :=
  ⟨⟨s,.refl,g⟩,n⟩

def Authorized (E : S → A → S → Prop) (Allow : S → A → Prop) (x y : S) :=
  ∃ a, Allow x a ∧ E x a y
def Physical (E : S → A → S → Prop) (x y : S) := ∃ a, E x a y

theorem authorized_physical {E : S → A → S → Prop} {Allow : S → A → Prop} :
    Subrel (Authorized E Allow) (Physical E) := by
  rintro x y ⟨a,_,e⟩; exact ⟨a,e⟩

theorem authorized_possible_physical {E : S → A → S → Prop} {Allow : S → A → Prop}
    {G : S → Prop} {s : S} :
    Possible (Authorized E Allow) G s → Possible (Physical E) G s :=
  possible_mono authorized_physical

inductive Effort (E : S → A → S → Prop) (P : A → Prop) : Nat → S → S → Prop
  | zero (s : S) : Effort E P 0 s s
  | step {n : Nat} {x y z : S} {a : A} :
      Effort E P n x y → P a → E y a z → Effort E P (n+1) x z

theorem effort_reach {E : S → A → S → Prop} {P : A → Prop} {n : Nat} {s t : S}
    (e : Effort E P n s t) : Reach (Physical E) s t := by
  induction e with
  | zero => exact .refl
  | step _ _ edge ih => exact .step ih ⟨_,edge⟩

theorem effort_under_barrier {E : S → A → S → Prop} {P : A → Prop} {G : S → Prop}
    {n : Nat} {s t : S} (c : Closed (Physical E) (fun x => ¬ G x))
    (hs : ¬ G s) (e : Effort E P n s t) : ¬ G t :=
  closed_reach (P := fun x => ¬ G x) c hs (effort_reach e)

theorem repeated_effort {E : S → A → S → Prop} {P : A → Prop} {s : S} {a : A}
    (p : P a) (e : E s a s) (n : Nat) : Effort E P n s s := by
  induction n with
  | zero => exact .zero s
  | succ n ih => exact .step ih p e

inductive Win (E : S → A → S → Prop) (Allow : S → A → Prop) (G : S → Prop) : Nat → S → Prop
  | goal {n s} : G s → Win E Allow G n s
  | act {n s a} : Allow s a → (∃ t, E s a t) →
      (∀ t, E s a t → Win E Allow G n t) → Win E Allow G (n+1) s

theorem win_possible {E : S → A → S → Prop} {Allow : S → A → Prop} {G : S → Prop} {n : Nat} {s : S}
    (w : Win E Allow G n s) : Possible (Authorized E Allow) G s := by
  induction w with
  | goal g => exact ⟨_,.refl,g⟩
  | act p ne _ ih =>
    obtain ⟨t,e⟩ := ne
    obtain ⟨z,r,g⟩ := ih t e
    exact ⟨z,reach_trans (.step .refl ⟨_,p,e⟩) r,g⟩

theorem persistent_selfloop_no_win {E : S → A → S → Prop} {Allow : S → A → Prop} {G : S → Prop}
    {s : S} (ng : ¬ G s) (loop : ∀ a, Allow s a → E s a s) (n : Nat) :
    ¬ Win E Allow G n s := by
  induction n with
  | zero =>
    intro w; cases w with | goal g => exact ng g
  | succ n ih =>
    intro w
    cases w with
    | goal g => exact ng g
    | act p _ k => exact ih (k s (loop _ p))

def goalB (b : Bool) : Prop := b = true
def loopB (x y : Bool) : Prop := x = y
def jumpB (x y : Bool) : Prop := x = false ∧ y = true
def broadB (x y : Bool) : Prop := loopB x y ∨ jumpB x y
def actionB (x : Bool) (_ : Unit) (y : Bool) : Prop := broadB x y

theorem initial_nonqualification : ¬ goalB false := by unfold goalB; decide
theorem old_no_gain : ¬ Possible loopB goalB false :=
  nonqualification_no_reach (by intro x y hx e; exact e ▸ hx) initial_nonqualification
theorem new_gain : Possible broadB goalB false :=
  ⟨true,.step .refl (Or.inr ⟨rfl,rfl⟩),rfl⟩
theorem extension_preserves_old : Subrel loopB broadB := fun _ _ e => Or.inl e
theorem no_fixed_essential_nonqualification : ¬ Invariant broadB goalB :=
  actual_gain_refutes_fixed initial_nonqualification new_gain
theorem arbitrary_effort_without_gain (n : Nat) :
    Effort (fun x (_ : Unit) y => loopB x y) (fun _ => True) n false false ∧ ¬ goalB false :=
  ⟨repeated_effort (a := ()) trivial rfl n, initial_nonqualification⟩
theorem possible_but_no_guarantee (n : Nat) :
    Possible (Authorized actionB (fun _ _ => True)) goalB false ∧
    ¬ Win actionB (fun _ _ => True) goalB n false := by
  constructor
  · exact ⟨true,.step .refl ⟨(),trivial,Or.inr ⟨rfl,rfl⟩⟩,rfl⟩
  · exact persistent_selfloop_no_win initial_nonqualification (fun _ _ => Or.inl rfl) n

theorem physical_not_authorized :
    Possible (Physical actionB) goalB false ∧
    ¬ Possible (Authorized actionB (fun _ _ => False)) goalB false := by
  constructor
  · exact ⟨true,.step .refl ⟨(),Or.inr ⟨rfl,rfl⟩⟩,rfl⟩
  · exact nonqualification_no_reach (by rintro x y _ ⟨_,f,_⟩; exact False.elim f) initial_nonqualification

def localR (x y : Nat) : Prop := x = 1 ∧ y = 2
def localG (x : Nat) : Prop := x = 2

theorem local_no_global_invariance :
    (¬ Possible localR localG 0) ∧ ¬ Closed localR (fun x => ¬ localG x) := by
  constructor
  · apply obstacle_iff.mpr
    refine ⟨fun x => x = 0,rfl,?_,?_⟩
    · rintro x y r ⟨e,_⟩; omega
    · intro x h g; unfold localG at g; omega
  · intro c
    exact c 1 2 (by unfold localG; decide) ⟨rfl,rfl⟩ rfl

theorem changed_evaluation_no_old_gain :
    Possible loopB (fun _ => True) false ∧ ¬ Possible loopB goalB false :=
  goal_change_not_transition trivial old_no_gain

theorem old_reach_if_no_new_exit {R Q : S → S → Prop} {s t : S}
    (h : ∀ x y, Reach R s x → Q x y → Reach R s y)
    (r : Reach Q s t) : Reach R s t :=
  closed_reach (P := Reach R s) h .refl r

theorem new_goal_requires_new_exit {R Q : S → S → Prop} {G : S → Prop} {s : S}
    (old : ¬ Possible R G s) (new : Possible Q G s) :
    ∃ x y, Reach R s x ∧ Q x y ∧ ¬ Reach R s y := by
  apply Classical.byContradiction
  intro h
  obtain ⟨t,rt,gt⟩ := new
  apply old
  refine ⟨t,old_reach_if_no_new_exit (R := R) ?_ rt,gt⟩
  intro x y rx e
  apply Classical.byContradiction
  intro nr
  exact h ⟨x,y,rx,e,nr⟩

theorem new_exit_not_old_edge {R : S → S → Prop} {s x y : S}
    (r : Reach R s x) (nr : ¬ Reach R s y) : ¬ R x y :=
  fun e => nr (.step r e)

theorem no_gain_on_restricted_support {R : S → S → Prop} {G P : S → Prop} {s : S}
    (hs : P s) (c : Closed R P) (ng : ¬ G s)
    (pres : ∀ x y, P x → R x y → (¬ G x → ¬ G y)) : ¬ Possible R G s := by
  apply obstacle_iff.mpr
  exact ⟨fun x => P x ∧ ¬ G x,⟨hs,ng⟩,fun x y hx e => ⟨c x y hx.1 e,pres x y hx.1 e hx.2⟩,fun _ h => h.2⟩

end Madhyamaka.Ch24V32

#print axioms Madhyamaka.Ch24V32.reach_trans
#print axioms Madhyamaka.Ch24V32.closed_reach
#print axioms Madhyamaka.Ch24V32.nonqualification_no_reach
#print axioms Madhyamaka.Ch24V32.fixed_no_gain
#print axioms Madhyamaka.Ch24V32.actual_gain_refutes_fixed
#print axioms Madhyamaka.Ch24V32.no_possible_iff_reachable_nonqualification
#print axioms Madhyamaka.Ch24V32.reachable_closed
#print axioms Madhyamaka.Ch24V32.obstacle_iff
#print axioms Madhyamaka.Ch24V32.reach_mono
#print axioms Madhyamaka.Ch24V32.possible_mono
#print axioms Madhyamaka.Ch24V32.obstruction_survives_extension
#print axioms Madhyamaka.Ch24V32.repair_crosses_obstacle
#print axioms Madhyamaka.Ch24V32.repair_witness
#print axioms Madhyamaka.Ch24V32.goal_change_not_transition
#print axioms Madhyamaka.Ch24V32.authorized_physical
#print axioms Madhyamaka.Ch24V32.authorized_possible_physical
#print axioms Madhyamaka.Ch24V32.effort_reach
#print axioms Madhyamaka.Ch24V32.effort_under_barrier
#print axioms Madhyamaka.Ch24V32.repeated_effort
#print axioms Madhyamaka.Ch24V32.win_possible
#print axioms Madhyamaka.Ch24V32.persistent_selfloop_no_win
#print axioms Madhyamaka.Ch24V32.initial_nonqualification
#print axioms Madhyamaka.Ch24V32.old_no_gain
#print axioms Madhyamaka.Ch24V32.new_gain
#print axioms Madhyamaka.Ch24V32.extension_preserves_old
#print axioms Madhyamaka.Ch24V32.no_fixed_essential_nonqualification
#print axioms Madhyamaka.Ch24V32.arbitrary_effort_without_gain
#print axioms Madhyamaka.Ch24V32.possible_but_no_guarantee
#print axioms Madhyamaka.Ch24V32.physical_not_authorized
#print axioms Madhyamaka.Ch24V32.local_no_global_invariance
#print axioms Madhyamaka.Ch24V32.changed_evaluation_no_old_gain
#print axioms Madhyamaka.Ch24V32.old_reach_if_no_new_exit
#print axioms Madhyamaka.Ch24V32.new_goal_requires_new_exit
#print axioms Madhyamaka.Ch24V32.new_exit_not_old_edge
#print axioms Madhyamaka.Ch24V32.no_gain_on_restricted_support
