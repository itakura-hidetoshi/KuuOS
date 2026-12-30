import Lean
/- MMK 25.1 — scoped transition and observation model, not a proof of nirvāṇa.
   Distinguish comparisons across contexts, permitted transitions, actual evidence,
   conditional cessation, and stability under future transitions. -/
namespace Madhyamaka.Ch25V01
#eval Lean.versionString
def Constant (p : C → Bool) : Prop := ∀ c d, p c = p d
def Rise (p : C → Bool) (c d : C) : Prop := p c = false ∧ p d = true
def Cease (p : C → Bool) (c d : C) : Prop := p c = true ∧ p d = false
def Live (p : C → Bool) (R : C → C → Prop) : Prop := ∃ c d, R c d ∧ Cease p c d
def FixedOn (p : C → Bool) (R : C → C → Prop) : Prop := ∀ c d, R c d → p c = p d
theorem constant_fixed (h : Constant p) : FixedOn p R := fun c d _ => h c d
theorem cease_not_constant (h : Cease p c d) : ¬ Constant p := by
  intro k
  have e := k c d
  rw [h.1, h.2] at e
  contradiction
theorem rise_not_constant (h : Rise p c d) : ¬ Constant p := by
  intro k
  have e := k c d
  rw [h.1,h.2] at e
  contradiction
theorem cease_reverse_rise (h : Cease p c d) : Rise p d c := ⟨h.2,h.1⟩
theorem rise_reverse_cease (h : Rise p c d) : Cease p d c := ⟨h.2,h.1⟩
theorem unequal_cases (h : p c ≠ p d) : Rise p c d ∨ Cease p c d := by
  cases hc : p c <;> cases hd : p d
  · exact False.elim (h (hc.trans hd.symm))
  · exact Or.inl ⟨hc,hd⟩
  · exact Or.inr ⟨hc,hd⟩
  · exact False.elim (h (hc.trans hd.symm))
theorem nonconstant_witness (h : ¬ Constant p) : ∃ c d, Cease p c d := by
  classical
  apply Classical.byContradiction
  intro k
  apply h
  intro c d
  apply Classical.byContradiction
  intro ne
  rcases unequal_cases ne with hr | hc
  · exact k ⟨d,c,rise_reverse_cease hr⟩
  · exact k ⟨c,d,hc⟩
theorem nonconstant_rise (h : ¬ Constant p) : ∃ c d, Rise p c d := by
  obtain ⟨c,d,k⟩ := nonconstant_witness h
  exact ⟨d,c,cease_reverse_rise k⟩
theorem live_nonconstant (h : Live p R) : ¬ Constant p := by
  obtain ⟨c,d,_,k⟩ := h
  exact cease_not_constant k
theorem fixed_blocks_cease (h : FixedOn p R) : ¬ Live p R := by
  rintro ⟨c,d,r,k⟩
  have e := h c d r
  rw [k.1,k.2] at e
  contradiction
theorem no_live_if_constant (h : Constant p) : ¬ Live p R :=
  fixed_blocks_cease (constant_fixed h)
theorem live_monotone (h : Live p R) (inc : ∀ c d, R c d → T c d) : Live p T := by
  obtain ⟨c,d,r,k⟩ := h
  exact ⟨c,d,inc c d r,k⟩
theorem fixed_restrict (h : FixedOn p T) (inc : ∀ c d, R c d → T c d) : FixedOn p R :=
  fun c d r => h c d (inc c d r)
def ActualCease (p : C → Bool) (R A : C → C → Prop) : Prop :=
  ∃ c d, R c d ∧ A c d ∧ Cease p c d
theorem actual_possible (h : ActualCease p R A) : Live p R := by
  obtain ⟨c,d,r,_,k⟩ := h
  exact ⟨c,d,r,k⟩
theorem actual_nonconstant (h : ActualCease p R A) : ¬ Constant p :=
  live_nonconstant (actual_possible h)
theorem actual_observed_edge (r : R c d) (a : A c d) (k : Cease p c d) : ActualCease p R A :=
  ⟨c,d,r,a,k⟩
inductive Reach (R : C → C → Prop) : C → C → Prop where
  | refl (c) : Reach R c c
  | tail : Reach R c d → R d e → Reach R c e
theorem reach_one (h : R c d) : Reach R c d := Reach.tail (.refl c) h
theorem reach_trans (h : Reach R c d) (k : Reach R d e) : Reach R c e := by
  induction k with
  | refl => exact h
  | tail _ r ih => exact Reach.tail ih r
def StableClear (p : C → Bool) (R : C → C → Prop) (c : C) : Prop :=
  ∀ d, Reach R c d → p d = false
theorem stable_current (h : StableClear p R c) : p c = false := h c (.refl c)
theorem stable_step (h : StableClear p R c) (r : R c d) : StableClear p R d :=
  fun e k => h e (reach_trans (reach_one r) k)
theorem stable_reach (h : StableClear p R c) (r : Reach R c d) : StableClear p R d :=
  fun e k => h e (reach_trans r k)
theorem relapse_refutes_stable (r : Reach R c d) (b : p d = true) : ¬ StableClear p R c := by
  intro h
  have e := h d r
  rw [b] at e
  contradiction
theorem stable_of_closed (p : C → Bool) (R : C → C → Prop) (c : C)
    (b : p c = false) (h : ∀ x y, R x y → p x = false → p y = false) : StableClear p R c := by
  intro d r
  induction r with
  | refl => exact b
  | tail _ e ih => exact h _ _ e ih
def Sound (p : C → Bool) (o : C → Option Bool) : Prop :=
  ∀ c b, o c = some b → p c = b
def Complete (o : C → Option Bool) : Prop := ∀ c, ∃ b, o c = some b
theorem observed_clear (h : Sound p o) (k : o c = some false) : p c = false := h c false k
theorem observed_positive (h : Sound p o) (k : o c = some true) : p c = true := h c true k
theorem observed_cease (h : Sound p o) (a : o c = some true) (b : o d = some false) : Cease p c d :=
  ⟨h c true a,h d false b⟩
theorem observed_actual_cease (h : Sound p o) (a : o c = some true) (b : o d = some false)
    (r : R c d) (e : A c d) : ActualCease p R A :=
  actual_observed_edge r e (observed_cease h a b)
theorem missing_not_complete (h : o c = none) : ¬ Complete o := by
  intro k
  obtain ⟨b,e⟩ := k c
  rw [h] at e
  contradiction
def signal (x : Bool) := x
def idle (x y : Bool) : Prop := x = y
def drop (x y : Bool) : Prop := x = true ∧ y = false
def restore (x y : Bool) : Prop := x = false ∧ y = true
def both (x y : Bool) : Prop := drop x y ∨ restore x y
theorem signal_cease : Cease signal true false := ⟨rfl,rfl⟩
theorem signal_nonconstant : ¬ Constant signal := cease_not_constant signal_cease
theorem signal_idle_fixed : FixedOn signal idle := fun _ _ h => h
theorem signal_idle_no_live : ¬ Live signal idle := fixed_blocks_cease signal_idle_fixed
theorem signal_drop_live : Live signal drop := ⟨true,false,⟨rfl,rfl⟩,signal_cease⟩
theorem no_actual_live_counterexample : ¬ ActualCease signal drop (fun _ _ => False) := by
  rintro ⟨_,_,_,h,_⟩
  exact h
theorem drop_stable : StableClear signal drop false := by
  apply stable_of_closed signal drop false rfl
  intro x y r b
  exact r.2
theorem restore_reaches : Reach both false true := reach_one (Or.inr ⟨rfl,rfl⟩)
theorem both_not_stable : ¬ StableClear signal both false :=
  relapse_refutes_stable restore_reaches rfl
theorem both_ceases : Live signal both := ⟨true,false,Or.inl ⟨rfl,rfl⟩,signal_cease⟩
theorem drop_and_both_same_cease :
    drop true false ∧ both true false ∧ StableClear signal drop false ∧ ¬ StableClear signal both false :=
  ⟨⟨rfl,rfl⟩,Or.inl ⟨rfl,rfl⟩,drop_stable,both_not_stable⟩
theorem blank_sound : Sound signal (fun _ => none) := by
  intro _ _ h
  contradiction
theorem blank_positive : (fun (_ : Bool) => (none : Option Bool)) true = none ∧ signal true = true := ⟨rfl,rfl⟩
theorem blank_negative : (fun (_ : Bool) => (none : Option Bool)) false = none ∧ signal false = false := ⟨rfl,rfl⟩
theorem blank_no_classifier : ¬ ∃ f : Option Bool → Bool, ∀ c : Bool, f none = signal c := by
  rintro ⟨f,h⟩
  have e := (h true).symm.trans (h false)
  contradiction
theorem drop_reverse_not_permitted : ¬ drop false true := by
  intro h
  exact Bool.noConfusion h.1
theorem context_reverse_not_actual : Rise signal false true ∧ ¬ drop false true :=
  ⟨cease_reverse_rise signal_cease,drop_reverse_not_permitted⟩
def AuthorizedCompare (p : C → Bool) (L : C → C → Prop) (c d : C) : Prop :=
  L c d ∧ Cease p c d
theorem lineage_cease (h : AuthorizedCompare p L c d) : Cease p c d := h.2
theorem lineage_required (h : ¬ L c d) : ¬ AuthorizedCompare p L c d :=
  fun k => h k.1
theorem comparison_not_lineage : Cease signal true false ∧
    ¬ AuthorizedCompare signal (fun x y => x = y) true false :=
  ⟨signal_cease, lineage_required (by intro h; contradiction)⟩
def support (x : Bool × Bool) : Bool := x.1 || x.2
def removeFirst (x : Bool × Bool) : Bool × Bool := (false,x.2)
theorem first_removed (x : Bool × Bool) : (removeFirst x).1 = false := rfl
theorem first_removal_retains_second (x : Bool × Bool) : (removeFirst x).2 = x.2 := rfl
theorem first_removed_not_clear : support (removeFirst (true,true)) = true := rfl
theorem first_removed_clear_if_second_absent (x : Bool × Bool) (h : x.2 = false) :
    support (removeFirst x) = false := by
  simp [support,removeFirst,h]
theorem first_removal_cease (x : Bool × Bool) (h : x.1 = true) (k : x.2 = false) :
    Cease support x (removeFirst x) := by
  exact ⟨by simp [support,h], first_removed_clear_if_second_absent x k⟩
#print axioms constant_fixed
#print axioms cease_not_constant
#print axioms rise_not_constant
#print axioms cease_reverse_rise
#print axioms rise_reverse_cease
#print axioms unequal_cases
#print axioms nonconstant_witness
#print axioms nonconstant_rise
#print axioms live_nonconstant
#print axioms fixed_blocks_cease
#print axioms no_live_if_constant
#print axioms live_monotone
#print axioms fixed_restrict
#print axioms actual_possible
#print axioms actual_nonconstant
#print axioms actual_observed_edge
#print axioms reach_one
#print axioms reach_trans
#print axioms stable_current
#print axioms stable_step
#print axioms stable_reach
#print axioms relapse_refutes_stable
#print axioms stable_of_closed
#print axioms observed_clear
#print axioms observed_positive
#print axioms observed_cease
#print axioms observed_actual_cease
#print axioms missing_not_complete
#print axioms signal_cease
#print axioms signal_nonconstant
#print axioms signal_idle_fixed
#print axioms signal_idle_no_live
#print axioms signal_drop_live
#print axioms no_actual_live_counterexample
#print axioms drop_stable
#print axioms restore_reaches
#print axioms both_not_stable
#print axioms both_ceases
#print axioms drop_and_both_same_cease
#print axioms blank_sound
#print axioms blank_positive
#print axioms blank_negative
#print axioms blank_no_classifier
#print axioms drop_reverse_not_permitted
#print axioms context_reverse_not_actual
#print axioms lineage_cease
#print axioms lineage_required
#print axioms comparison_not_lineage
#print axioms first_removed
#print axioms first_removal_retains_second
#print axioms first_removed_not_clear
#print axioms first_removed_clear_if_second_absent
#print axioms first_removal_cease
end Madhyamaka.Ch25V01
