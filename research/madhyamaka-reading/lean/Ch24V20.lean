import Lean
namespace Madhyamaka.Ch24V20
#eval Lean.versionString

def Invariant (R : S → S → Prop) (p : S → Bool) : Prop :=
  ∀ a b, R a b → p a = p b
def Birth (R : S → S → Prop) (p : S → Bool) : Prop :=
  ∃ a b, R a b ∧ p a = false ∧ p b = true
def Death (R : S → S → Prop) (p : S → Bool) : Prop :=
  ∃ a b, R a b ∧ p a = true ∧ p b = false
def Change (R : S → S → Prop) (p : S → Bool) : Prop :=
  ∃ a b, R a b ∧ p a ≠ p b

theorem birth_change (h : Birth R p) : Change R p := by
  obtain ⟨a,b,e,ha,hb⟩ := h
  exact ⟨a,b,e,by simp [ha,hb]⟩
theorem death_change (h : Death R p) : Change R p := by
  obtain ⟨a,b,e,ha,hb⟩ := h
  exact ⟨a,b,e,by simp [ha,hb]⟩
theorem change_directions (h : Change R p) : Birth R p ∨ Death R p := by
  obtain ⟨a,b,e,ne⟩ := h
  cases ha : p a <;> cases hb : p b
  · exact False.elim (ne (ha.trans hb.symm))
  · exact Or.inl ⟨a,b,e,ha,hb⟩
  · exact Or.inr ⟨a,b,e,ha,hb⟩
  · exact False.elim (ne (ha.trans hb.symm))
theorem change_iff : Change R p ↔ Birth R p ∨ Death R p :=
  ⟨change_directions, fun h => h.elim birth_change death_change⟩
theorem inv_no_change (h : Invariant R p) : ¬ Change R p := by
  rintro ⟨a,b,e,ne⟩
  exact ne (h a b e)
theorem no_change_inv (h : ¬ Change R p) : Invariant R p := by
  intro a b e
  cases ha : p a <;> cases hb : p b
  · exact rfl
  · exact False.elim (h ⟨a,b,e,by simp [ha,hb]⟩)
  · exact False.elim (h ⟨a,b,e,by simp [ha,hb]⟩)
  · exact rfl
theorem invariant_iff_no_birth_death :
    Invariant R p ↔ ¬ Birth R p ∧ ¬ Death R p := by
  constructor
  · intro h
    exact ⟨fun b => inv_no_change h (birth_change b), fun d => inv_no_change h (death_change d)⟩
  · rintro ⟨nb,nd⟩
    exact no_change_inv (fun c => (change_directions c).elim nb nd)

inductive Path (R : S → S → Prop) : S → S → Prop
  | nil (a) : Path R a a
  | cons : R a b → Path R b c → Path R a c

theorem path_inv (h : Invariant R p) (r : Path R a b) : p a = p b := by
  induction r with
  | nil => rfl
  | cons e _ ih => exact (h _ _ e).trans ih
theorem path_inv_iff : Invariant R p ↔ Invariant (Path R) p := by
  exact ⟨fun h _ _ r => path_inv h r, fun h a b e => h a b (.cons e (.nil b))⟩
theorem path_death (r : Path R a b) (ha : p a = true) (hb : p b = false) : Death R p := by
  induction r with
  | nil => simp [ha] at hb
  | @cons a x b e _ ih =>
    cases hx : p x
    · exact ⟨a,x,e,ha,hx⟩
    · exact ih hx hb
theorem path_birth (r : Path R a b) (ha : p a = false) (hb : p b = true) : Birth R p := by
  induction r with
  | nil => simp [ha] at hb
  | @cons a x b e _ ih =>
    cases hx : p x
    · exact ih hx hb
    · exact ⟨a,x,e,ha,hx⟩
theorem path_birth_iff : Birth (Path R) p ↔ Birth R p := by
  constructor
  · rintro ⟨a,b,r,ha,hb⟩
    exact path_birth r ha hb
  · rintro ⟨a,b,e,ha,hb⟩
    exact ⟨a,b,.cons e (.nil b),ha,hb⟩
theorem path_death_iff : Death (Path R) p ↔ Death R p := by
  constructor
  · rintro ⟨a,b,r,ha,hb⟩
    exact path_death r ha hb
  · rintro ⟨a,b,e,ha,hb⟩
    exact ⟨a,b,.cons e (.nil b),ha,hb⟩

def Relief (R : S → S → Prop) (p : S → Bool) (a : S) : Prop :=
  p a = true ∧ ∃ b, Path R a b ∧ p b = false

theorem relief_death (h : Relief R p a) : Death R p := by
  obtain ⟨ha,b,r,hb⟩ := h
  exact path_death r ha hb
theorem fixed_no_relief (h : Invariant R p) : ¬ Relief R p a :=
  fun k => inv_no_change h (death_change (relief_death k))
theorem four_bridges (h : Invariant R p) (Q1 Q2 Q3 Q4 : Prop)
    (b1 : Q1 → Change R p) (b2 : Q2 → Birth R p)
    (b3 : Q3 → Death R p) (b4 : Q4 → Relief R p a) :
    ¬ Q1 ∧ ¬ Q2 ∧ ¬ Q3 ∧ ¬ Q4 :=
  ⟨fun q => inv_no_change h (b1 q),
   fun q => inv_no_change h (birth_change (b2 q)),
   fun q => inv_no_change h (death_change (b3 q)),
   fun q => fixed_no_relief h (b4 q)⟩
theorem four_all_impossible (h : Invariant R p) (Q1 Q2 Q3 Q4 : Prop)
    (b1 : Q1 → Change R p) (b2 : Q2 → Birth R p)
    (b3 : Q3 → Death R p) (b4 : Q4 → Relief R p a) :
    ¬ (Q1 ∨ Q2 ∨ Q3 ∨ Q4) := by
  obtain ⟨n1,n2,n3,n4⟩ := four_bridges h Q1 Q2 Q3 Q4 b1 b2 b3 b4
  intro q
  exact q.elim n1 (fun k => k.elim n2 (fun j => j.elim n3 n4))

def Grow (a b : Bool) : Prop := a = false ∧ b = true
def Drop (a b : Bool) : Prop := a = true ∧ b = false
def Flip (a b : Bool) : Prop := a ≠ b
def NoStep (_ _ : Bool) : Prop := False

theorem grow_birth : Birth Grow id := ⟨false,true,⟨rfl,rfl⟩,rfl,rfl⟩
theorem grow_no_death : ¬ Death Grow id := by
  rintro ⟨a,b,⟨ha,_⟩,ht,_⟩
  simp [id,ha] at ht
theorem drop_death : Death Drop id := ⟨true,false,⟨rfl,rfl⟩,rfl,rfl⟩
theorem drop_no_birth : ¬ Birth Drop id := by
  rintro ⟨a,b,⟨ha,_⟩,hf,_⟩
  simp [id,ha] at hf
theorem no_step_invariant : Invariant NoStep id := fun _ _ e => False.elim e
theorem no_step_nonconstant : id false ≠ id true := by decide
theorem flip_birth : Birth Flip id := ⟨false,true,by simp [Flip],rfl,rfl⟩
theorem flip_death : Death Flip id := ⟨true,false,by simp [Flip],rfl,rfl⟩
theorem flip_relief : Relief Flip id true :=
  ⟨rfl,false,.cons (by simp [Flip]) (.nil false),rfl⟩
theorem grow_no_relief : ¬ Relief Grow id true :=
  fun h => grow_no_death (relief_death h)
theorem change_not_enough_for_death : Change Grow id ∧ ¬ Death Grow id :=
  ⟨birth_change grow_birth,grow_no_death⟩
theorem change_not_enough_for_birth : Change Drop id ∧ ¬ Birth Drop id :=
  ⟨death_change drop_death,drop_no_birth⟩

def OtherStep (a b : Bool × Bool) : Prop := a.1 = b.1 ∧ a.2 ≠ b.2
theorem first_fixed : Invariant OtherStep Prod.fst := fun _ _ e => e.1
theorem second_changes : Change OtherStep Prod.snd :=
  ⟨(false,false),(false,true),⟨rfl,by decide⟩,by decide⟩
theorem first_fixed_not_whole_state :
    ∃ a b, OtherStep a b ∧ a ≠ b :=
  ⟨(false,false),(false,true),⟨rfl,by decide⟩,by decide⟩
theorem bridge_not_automatic :
    Invariant OtherStep Prod.fst ∧ Change OtherStep Prod.snd :=
  ⟨first_fixed,second_changes⟩

def Isolated (a b : Bool × Bool) : Prop := a.1 = true ∧ b.1 = true ∧ a.2 ≠ b.2
theorem isolated_birth : Birth Isolated Prod.snd :=
  ⟨(true,false),(true,true),⟨rfl,rfl,by decide⟩,rfl,rfl⟩
theorem isolated_death : Death Isolated Prod.snd :=
  ⟨(true,true),(true,false),⟨rfl,rfl,by decide⟩,rfl,rfl⟩
theorem isolated_tag : Invariant Isolated Prod.fst := by
  intro a b e
  exact e.1.trans e.2.1.symm
theorem isolated_path_no_move (r : Path Isolated (false,true) b) : b = (false,true) := by
  cases r with
  | nil => rfl
  | cons e _ => simp [Isolated] at e
theorem isolated_no_relief : ¬ Relief Isolated Prod.snd (false,true) := by
  rintro ⟨_,b,r,hb⟩
  have h := isolated_path_no_move r
  simp [h] at hb
theorem both_directions_not_local_relief :
    Birth Isolated Prod.snd ∧ Death Isolated Prod.snd ∧
    ¬ Relief Isolated Prod.snd (false,true) :=
  ⟨isolated_birth,isolated_death,isolated_no_relief⟩

def Executed (R : S → S → Prop) (enabled : S → S → Bool) (a b : S) : Prop :=
  R a b ∧ enabled a b = true
theorem exec_subset (e : Executed R enabled a b) : R a b := e.1
theorem invariant_exec (h : Invariant R p) : Invariant (Executed R enabled) p :=
  fun a b e => h a b e.1
theorem executed_death_allowed (h : Death (Executed R enabled) p) : Death R p := by
  obtain ⟨a,b,e,ha,hb⟩ := h
  exact ⟨a,b,e.1,ha,hb⟩
theorem allowed_death_not_executed :
    Death Flip id ∧ ¬ Death (Executed Flip (fun _ _ => false)) id := by
  refine ⟨flip_death,?_⟩
  rintro ⟨_,_,⟨_,h⟩,_,_⟩
  contradiction

def Report (visible : Bool) (state : Bool) : Option Bool :=
  if visible then some state else none
theorem missing_true : Report false true = none := rfl
theorem missing_false : Report false false = none := rfl
theorem missing_not_negative : Report false true ≠ some false := by decide
theorem report_complete (b : Bool) : Report true b = some b := rfl
theorem missing_no_decoder :
    ¬ ∃ f : Option Bool → Bool, ∀ state, f (Report false state) = state := by
  rintro ⟨f,h⟩
  have h1 := h true
  have h0 := h false
  change f none = true at h1
  change f none = false at h0
  have k := h1.symm.trans h0
  contradiction

theorem exec_path_allowed (r : Path (Executed R enabled) a b) : Path R a b := by
  induction r with
  | nil => exact .nil _
  | cons e _ ih => exact .cons e.1 ih
theorem exec_relief_allowed (h : Relief (Executed R enabled) p a) : Relief R p a := by
  obtain ⟨ha,b,r,hb⟩ := h
  exact ⟨ha,b,exec_path_allowed r,hb⟩
theorem fixed_no_executed_relief (h : Invariant R p) :
    ¬ Relief (Executed R enabled) p a :=
  fun r => fixed_no_relief h (exec_relief_allowed r)
theorem actual_four_bridges (h : Invariant R p) (Q1 Q2 Q3 Q4 : Prop)
    (b1 : Q1 → Change R p) (b2 : Q2 → Birth R p)
    (b3 : Q3 → Death R p) (b4 : Q4 → Relief (Executed R enabled) p a) :
    ¬ Q1 ∧ ¬ Q2 ∧ ¬ Q3 ∧ ¬ Q4 :=
  four_bridges h Q1 Q2 Q3 Q4 b1 b2 b3 (fun q => exec_relief_allowed (b4 q))
theorem separate_observers (p1 p2 p3 p4 : S → Bool)
    (h1 : Invariant R p1) (h2 : Invariant R p2)
    (h3 : Invariant R p3) (h4 : Invariant R p4)
    (Q1 Q2 Q3 Q4 : Prop)
    (b1 : Q1 → Change R p1) (b2 : Q2 → Birth R p2)
    (b3 : Q3 → Death R p3) (b4 : Q4 → Relief R p4 a) :
    ¬ Q1 ∧ ¬ Q2 ∧ ¬ Q3 ∧ ¬ Q4 :=
  ⟨fun q => inv_no_change h1 (b1 q),
   fun q => inv_no_change h2 (birth_change (b2 q)),
   fun q => inv_no_change h3 (death_change (b3 q)),
   fun q => fixed_no_relief h4 (b4 q)⟩
theorem arrival_alone_not_change :
    Invariant NoStep id ∧ ∃ b, Path NoStep false b := ⟨no_step_invariant,false,.nil false⟩
theorem mixed_scope : (¬ ∀ b : Bool, b = true) ∧ ¬ (∀ b : Bool, b ≠ true) :=
  ⟨fun h => by have k := h false; contradiction, fun h => h true rfl⟩

def Successor (a b : Option Nat) : Prop := ∃ n, a = some n ∧ b = some (n+1)
def FinitePresent (a : Option Nat) : Bool := a.isSome
theorem successor_invariant : Invariant Successor FinitePresent := by
  rintro a b ⟨n,rfl,rfl⟩
  rfl
theorem finite_successor_present (n : Nat) : FinitePresent (some n) = true := rfl
theorem adjoined_endpoint_absent : FinitePresent none = false := rfl
theorem no_finite_path_to_adjoined (n : Nat) : ¬ Path Successor (some n) none := by
  intro r
  have h := path_inv successor_invariant r
  contradiction
theorem declared_limit_changes :
    (∀ n : Nat, FinitePresent (some n) = true) ∧ FinitePresent none = false :=
  ⟨finite_successor_present,rfl⟩
theorem adding_terminal_edge_breaks_invariance :
    ¬ Invariant (fun a b => Successor a b ∨ b = none) FinitePresent := by
  intro h
  have k := h (some 0) none (Or.inr rfl)
  contradiction
theorem missing_equal_not_equal_state :
    Report false true = Report false false ∧ true ≠ false := ⟨rfl,by decide⟩
theorem unobserved_edge_not_certified :
    Invariant NoStep id ∧ ¬ Invariant Flip id :=
  ⟨no_step_invariant,fun h => inv_no_change h (birth_change flip_birth)⟩
end Madhyamaka.Ch24V20
#print axioms Madhyamaka.Ch24V20.birth_change
#print axioms Madhyamaka.Ch24V20.death_change
#print axioms Madhyamaka.Ch24V20.change_directions
#print axioms Madhyamaka.Ch24V20.change_iff
#print axioms Madhyamaka.Ch24V20.inv_no_change
#print axioms Madhyamaka.Ch24V20.no_change_inv
#print axioms Madhyamaka.Ch24V20.invariant_iff_no_birth_death
#print axioms Madhyamaka.Ch24V20.path_inv
#print axioms Madhyamaka.Ch24V20.path_inv_iff
#print axioms Madhyamaka.Ch24V20.path_death
#print axioms Madhyamaka.Ch24V20.path_birth
#print axioms Madhyamaka.Ch24V20.path_birth_iff
#print axioms Madhyamaka.Ch24V20.path_death_iff
#print axioms Madhyamaka.Ch24V20.relief_death
#print axioms Madhyamaka.Ch24V20.fixed_no_relief
#print axioms Madhyamaka.Ch24V20.four_bridges
#print axioms Madhyamaka.Ch24V20.four_all_impossible
#print axioms Madhyamaka.Ch24V20.grow_birth
#print axioms Madhyamaka.Ch24V20.grow_no_death
#print axioms Madhyamaka.Ch24V20.drop_death
#print axioms Madhyamaka.Ch24V20.drop_no_birth
#print axioms Madhyamaka.Ch24V20.no_step_invariant
#print axioms Madhyamaka.Ch24V20.no_step_nonconstant
#print axioms Madhyamaka.Ch24V20.flip_birth
#print axioms Madhyamaka.Ch24V20.flip_death
#print axioms Madhyamaka.Ch24V20.flip_relief
#print axioms Madhyamaka.Ch24V20.grow_no_relief
#print axioms Madhyamaka.Ch24V20.change_not_enough_for_death
#print axioms Madhyamaka.Ch24V20.change_not_enough_for_birth
#print axioms Madhyamaka.Ch24V20.first_fixed
#print axioms Madhyamaka.Ch24V20.second_changes
#print axioms Madhyamaka.Ch24V20.first_fixed_not_whole_state
#print axioms Madhyamaka.Ch24V20.bridge_not_automatic
#print axioms Madhyamaka.Ch24V20.isolated_birth
#print axioms Madhyamaka.Ch24V20.isolated_death
#print axioms Madhyamaka.Ch24V20.isolated_tag
#print axioms Madhyamaka.Ch24V20.isolated_path_no_move
#print axioms Madhyamaka.Ch24V20.isolated_no_relief
#print axioms Madhyamaka.Ch24V20.both_directions_not_local_relief
#print axioms Madhyamaka.Ch24V20.exec_subset
#print axioms Madhyamaka.Ch24V20.invariant_exec
#print axioms Madhyamaka.Ch24V20.executed_death_allowed
#print axioms Madhyamaka.Ch24V20.allowed_death_not_executed
#print axioms Madhyamaka.Ch24V20.missing_true
#print axioms Madhyamaka.Ch24V20.missing_false
#print axioms Madhyamaka.Ch24V20.missing_not_negative
#print axioms Madhyamaka.Ch24V20.report_complete
#print axioms Madhyamaka.Ch24V20.missing_no_decoder
#print axioms Madhyamaka.Ch24V20.exec_path_allowed
#print axioms Madhyamaka.Ch24V20.exec_relief_allowed
#print axioms Madhyamaka.Ch24V20.fixed_no_executed_relief
#print axioms Madhyamaka.Ch24V20.actual_four_bridges
#print axioms Madhyamaka.Ch24V20.separate_observers
#print axioms Madhyamaka.Ch24V20.arrival_alone_not_change
#print axioms Madhyamaka.Ch24V20.mixed_scope
#print axioms Madhyamaka.Ch24V20.successor_invariant
#print axioms Madhyamaka.Ch24V20.finite_successor_present
#print axioms Madhyamaka.Ch24V20.adjoined_endpoint_absent
#print axioms Madhyamaka.Ch24V20.no_finite_path_to_adjoined
#print axioms Madhyamaka.Ch24V20.declared_limit_changes
#print axioms Madhyamaka.Ch24V20.adding_terminal_edge_breaks_invariance
#print axioms Madhyamaka.Ch24V20.missing_equal_not_equal_state
#print axioms Madhyamaka.Ch24V20.unobserved_edge_not_certified
