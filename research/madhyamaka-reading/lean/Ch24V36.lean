import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch24V36

structure Protocol (S A : Type) where
  ready : S → A → Prop
  authority : S → A → Prop
  step : S → A → Option S

def Allowed {S A : Type} (P : Protocol S A) (s : S) (a : A) :=
  P.ready s a ∧ P.authority s a

def Move {S A : Type} (P : Protocol S A) (s : S) (a : A) (t : S) :=
  Allowed P s a ∧ P.step s a = some t

def Executable {S A : Type} (P : Protocol S A) (s : S) (a : A) :=
  ∃ t, Move P s a t

inductive Run {S A : Type} (P : Protocol S A) : S → List A → S → Prop
  | nil (s : S) : Run P s [] s
  | cons {s t u : S} {a : A} {as : List A} :
      Move P s a t → Run P t as u → Run P s (a :: as) u

def Sim {S T A : Type} (P : Protocol S A) (Q : Protocol T A) (R : S → T → Prop) :=
  ∀ s t a u, R s t → Move P s a u → ∃ v, Move Q t a v ∧ R u v

theorem move_ready {S A : Type} {P : Protocol S A} {s a t} (h : Move P s a t) : P.ready s a := h.1.1
theorem move_authority {S A : Type} {P : Protocol S A} {s a t} (h : Move P s a t) : P.authority s a := h.1.2
theorem move_step {S A : Type} {P : Protocol S A} {s a t} (h : Move P s a t) : P.step s a = some t := h.2
theorem move_functional {S A : Type} {P : Protocol S A} {s a t u} (h : Move P s a t) (g : Move P s a u) : t = u := by
  exact Option.some.inj (h.2.symm.trans g.2)

theorem ready_authority_result {S A : Type} {P : Protocol S A} {s a t}
    (hr : P.ready s a) (ha : P.authority s a) (hs : P.step s a = some t) : Move P s a t :=
  ⟨⟨hr, ha⟩, hs⟩

theorem executable_iff {S A : Type} (P : Protocol S A) (s : S) (a : A) :
    Executable P s a ↔ Allowed P s a ∧ ∃ t, P.step s a = some t := by
  constructor
  · rintro ⟨t, h⟩
    exact ⟨h.1, t, h.2⟩
  · rintro ⟨ha, t, hs⟩
    exact ⟨t, ha, hs⟩

theorem no_ready_no_execute {S A : Type} {P : Protocol S A} {s a} (h : ¬ P.ready s a) : ¬ Executable P s a :=
  fun ⟨_, hm⟩ => h hm.1.1
theorem no_authority_no_execute {S A : Type} {P : Protocol S A} {s a} (h : ¬ P.authority s a) : ¬ Executable P s a :=
  fun ⟨_, hm⟩ => h hm.1.2
theorem no_result_no_execute {S A : Type} {P : Protocol S A} {s a} (h : P.step s a = none) : ¬ Executable P s a := by
  rintro ⟨t, ht⟩
  have he := ht.2
  rw [h] at he
  contradiction

theorem run_nil_iff {S A : Type} (P : Protocol S A) (s t : S) : Run P s [] t ↔ s = t := by
  constructor
  · intro h
    cases h
    rfl
  · intro h
    subst t
    exact .nil s

theorem run_one_iff {S A : Type} (P : Protocol S A) (s t : S) (a : A) :
    Run P s [a] t ↔ Move P s a t := by
  constructor
  · intro h
    cases h with
    | cons h hr =>
      cases hr
      exact h
  · intro h
    exact .cons h (.nil t)

theorem run_two_iff {S A : Type} (P : Protocol S A) (s u : S) (a b : A) :
    Run P s [a,b] u ↔ ∃ t, Move P s a t ∧ Move P t b u := by
  constructor
  · intro h
    cases h with
    | cons h hr => exact ⟨_, h, (run_one_iff _ _ _ _).1 hr⟩
  · rintro ⟨t, h, g⟩
    exact .cons h (.cons g (.nil u))

theorem run_append {S A : Type} {P : Protocol S A} {s t u : S} {xs ys : List A}
    (h : Run P s xs t) (g : Run P t ys u) : Run P s (xs++ys) u := by
  induction h with
  | nil => exact g
  | cons h _ ih => exact .cons h (ih g)

theorem run_split {S A : Type} {P : Protocol S A} {s u : S} {xs ys : List A}
    (h : Run P s (xs++ys) u) : ∃ t, Run P s xs t ∧ Run P t ys u := by
  induction xs generalizing s with
  | nil => exact ⟨s, .nil s, h⟩
  | cons a xs ih =>
    cases h with
    | cons h hr =>
      obtain ⟨t, h1, h2⟩ := ih hr
      exact ⟨t, .cons h h1, h2⟩

theorem run_append_iff {S A : Type} {P : Protocol S A} {s u : S} {xs ys : List A} :
    Run P s (xs++ys) u ↔ ∃ t, Run P s xs t ∧ Run P t ys u :=
  ⟨run_split, fun ⟨_, h, g⟩ => run_append h g⟩

theorem sim_refl {S A : Type} (P : Protocol S A) : Sim P P Eq := by
  intro s t a u h hm
  subst t
  exact ⟨u, hm, rfl⟩

theorem sim_comp {S T U A : Type} {P : Protocol S A} {Q : Protocol T A} {V : Protocol U A}
    {R : S → T → Prop} {W : T → U → Prop}
    (h : Sim P Q R) (g : Sim Q V W) :
    Sim P V (fun s u => ∃ t, R s t ∧ W t u) := by
  intro s u a s' hu hm
  obtain ⟨t, hr, hw⟩ := hu
  obtain ⟨t', ht, hr'⟩ := h s t a s' hr hm
  obtain ⟨u', hu', hw'⟩ := g t u a t' hw ht
  exact ⟨u', hu', t', hr', hw'⟩

theorem sim_executable {S T A : Type} {P : Protocol S A} {Q : Protocol T A}
    {R : S → T → Prop} (h : Sim P Q R) {s t a} (hr : R s t)
    (he : Executable P s a) : Executable Q t a := by
  obtain ⟨u, hm⟩ := he
  obtain ⟨v, hv, _⟩ := h s t a u hr hm
  exact ⟨v, hv⟩

theorem sim_run {S T A : Type} {P : Protocol S A} {Q : Protocol T A}
    {R : S → T → Prop} (h : Sim P Q R) {s u : S} {t : T} {xs : List A}
    (hr : R s t) (hp : Run P s xs u) : ∃ v, Run Q t xs v ∧ R u v := by
  induction hp generalizing t with
  | nil => exact ⟨t, .nil t, hr⟩
  | cons hm hrest ih =>
    obtain ⟨t', ht', hr'⟩ := h _ _ _ _ hr hm
    obtain ⟨v, hv, hv'⟩ := ih hr'
    exact ⟨v, .cons ht' hv, hv'⟩

theorem sim_goal {S T A : Type} {P : Protocol S A} {Q : Protocol T A}
    {R : S → T → Prop} {G : S → Prop} {H : T → Prop}
    (hs : Sim P Q R) (hg : ∀ u v, R u v → G u → H v)
    {s u : S} {t : T} {xs : List A} (hr : R s t)
    (hp : Run P s xs u) (hu : G u) : ∃ v, Run Q t xs v ∧ H v := by
  obtain ⟨v, hv, hrel⟩ := sim_run hs hr hp
  exact ⟨v, hv, hg u v hrel hu⟩

def seqBad : Protocol Bool Bool :=
  ⟨fun s _ => s = false, fun _ _ => True, fun _ _ => some true⟩

def seqGood : Protocol Bool Bool :=
  ⟨fun _ _ => True, fun _ _ => True, fun _ _ => some true⟩

def denied : Protocol Bool Bool :=
  ⟨fun _ _ => True, fun _ _ => False, fun _ _ => some true⟩

def absent : Protocol Bool Bool :=
  ⟨fun _ _ => True, fun _ _ => True, fun _ _ => none⟩

def dead : Protocol Bool Bool :=
  ⟨fun _ _ => False, fun _ _ => True, fun _ _ => some true⟩

theorem bad_first : Move seqBad false false true := ⟨⟨rfl, trivial⟩, rfl⟩
theorem bad_other_at_start : Move seqBad false true true := ⟨⟨rfl, trivial⟩, rfl⟩
theorem bad_blocked_after (a : Bool) : ¬ Executable seqBad true a := by
  apply no_ready_no_execute
  intro h
  cases h

theorem individual_not_serial : Executable seqBad false false ∧ Executable seqBad false true ∧
    ¬ ∃ t, Run seqBad false [false,true] t := by
  refine ⟨⟨true, bad_first⟩, ⟨true,bad_other_at_start⟩, ?_⟩
  rintro ⟨t, ht⟩
  obtain ⟨m, hm, hlast⟩ := (run_two_iff _ _ _ _ _).1 ht
  have he := move_functional hm bad_first
  subst m
  exact bad_blocked_after true ⟨t, hlast⟩

theorem good_move (s a : Bool) : Move seqGood s a true := ⟨⟨trivial,trivial⟩,rfl⟩
theorem good_serial : Run seqGood false [false,true] true :=
  .cons (good_move _ _) (.cons (good_move _ _) (.nil _))

theorem same_direct_result_all (s a : Bool) : seqBad.step s a = seqGood.step s a := rfl
theorem denied_ready (s a : Bool) : denied.ready s a := trivial
theorem denied_possible_output (s a : Bool) : denied.step s a = some true := rfl
theorem denied_no_execute (s a : Bool) : ¬ Executable denied s a :=
  no_authority_no_execute (fun h => h)

theorem allowed_no_result (s a : Bool) : Allowed absent s a ∧ ¬ Executable absent s a :=
  ⟨⟨trivial,trivial⟩, no_result_no_execute rfl⟩

theorem dead_has_authority (s a : Bool) : dead.authority s a := trivial
theorem dead_no_execute (s a : Bool) : ¬ Executable dead s a :=
  no_ready_no_execute (fun h => h)

theorem bad_to_good_sim : Sim seqBad seqGood Eq := by
  intro s t a u h hm
  subst t
  have he : true = u := Option.some.inj hm.2
  subst u
  exact ⟨true, good_move _ _, rfl⟩

theorem good_not_bad_sim : ¬ Sim seqGood seqBad Eq := by
  intro h
  obtain ⟨v, hv, _⟩ := h true true false true rfl (good_move _ _)
  exact bad_blocked_after false ⟨v, hv⟩

def Snapshot (P Q : Protocol Bool Bool) :=
  ∀ a t, Move P false a t ↔ Move Q false a t

theorem start_snapshot_same : Snapshot seqBad seqGood := by
  intro a t
  constructor
  · intro h
    exact ⟨⟨trivial,trivial⟩,h.2⟩
  · intro h
    exact ⟨⟨rfl,trivial⟩,h.2⟩

theorem snapshot_no_serial_classifier :
    ¬ ∃ D : Protocol Bool Bool → Bool,
      (∀ P Q, Snapshot P Q → D P = D Q) ∧
      (∀ P, D P = true ↔ ∃ t, Run P false [false,true] t) := by
  rintro ⟨D, hs, hc⟩
  have hd := (hc seqGood).2 ⟨true,good_serial⟩
  exact individual_not_serial.2.2 ((hc seqBad).1 ((hs _ _ start_snapshot_same).trans hd))

structure Receipt (S A : Type) where
  before : S
  act : A
  after : S
  performed : Bool

def Confirm {S A : Type} (P : Protocol S A) (r : Receipt S A) :=
  r.performed = true ∧ Move P r.before r.act r.after

theorem confirm_move {S A : Type} {P : Protocol S A} {r : Receipt S A}
    (h : Confirm P r) : Move P r.before r.act r.after := h.2
theorem confirm_performed_flag {S A : Type} {P : Protocol S A} {r : Receipt S A}
    (h : Confirm P r) : r.performed = true := h.1
theorem confirm_not_unperformed {S A : Type} {P : Protocol S A} {r : Receipt S A}
    (h : r.performed = false) : ¬ Confirm P r := by
  intro hc
  have he := hc.1
  rw [h] at he
  contradiction

theorem feasible_not_receipt :
    Move seqGood false false true ∧ ¬ Confirm seqGood ⟨false,false,true,false⟩ :=
  ⟨good_move _ _, confirm_not_unperformed rfl⟩

theorem receipt_flags_not_authority :
    (Receipt.mk false false true true).performed = true ∧
    ¬ Confirm denied ⟨false,false,true,true⟩ := by
  refine ⟨rfl, ?_⟩
  intro h
  exact denied_no_execute false false ⟨true,h.2⟩

theorem same_endpoints_different_actions :
    Move seqGood false false true ∧ Move seqGood false true true ∧
    (false : Bool) ≠ true :=
  ⟨good_move _ _,good_move _ _,by decide⟩

theorem no_goal_transfer_without_related_goal :
    Sim seqGood seqGood Eq ∧ Run seqGood false [false] true ∧
    ¬ ∃ t, Run seqGood false [false] t ∧ (t = false) := by
  refine ⟨sim_refl _, (run_one_iff _ _ _ _).2 (good_move _ _), ?_⟩
  rintro ⟨t,ht,he⟩
  subst t
  have h := move_functional ((run_one_iff _ _ _ _).1 ht) (good_move false false)
  contradiction

theorem run_unique {S A : Type} {P : Protocol S A} {s t : S} {xs : List A}
    (h : Run P s xs t) : ∀ u, Run P s xs u → u = t := by
  induction h with
  | nil s =>
    intro u hu
    cases hu
    rfl
  | cons hm hr ih =>
    intro u hu
    cases hu with
    | cons hm2 hr2 =>
      have he := move_functional hm2 hm
      subst he
      exact ih u hr2

theorem empty_relation_sim {S T A : Type} (P : Protocol S A) (Q : Protocol T A) :
    Sim P Q (fun _ _ => False) := by
  intro s t a u h hm
  exact False.elim h

theorem empty_relation_no_start {S T : Type} (s : S) : ¬ ∃ t : T, (fun (_ : S) (_ : T) => False) s t := by
  rintro ⟨_, h⟩
  exact h

theorem reciprocal_executability {S T A : Type} {P : Protocol S A} {Q : Protocol T A}
    {R : S → T → Prop} (h : Sim P Q R) (g : Sim Q P (fun t s => R s t))
    {s t a} (hr : R s t) : Executable P s a ↔ Executable Q t a :=
  ⟨sim_executable h hr, sim_executable g hr⟩

def observeStep {S A : Type} (P : Protocol S A) (seen : Bool) (s : S) (a : A) :
    Option (Option S) := if seen then some (P.step s a) else none

theorem unobserved_not_observed_failure {S A : Type} (P : Protocol S A) (s : S) (a : A) :
    observeStep P false s a ≠ some none := by
  unfold observeStep
  simp

theorem observed_absence : observeStep absent true false false = some none := rfl
theorem unobserved_models_agree : observeStep absent false false false =
    observeStep seqGood false false false := rfl

theorem observed_model_difference : observeStep absent true false false ≠
    observeStep seqGood true false false := by decide

theorem hidden_context_no_go {C V S A : Type} (F : C → Protocol S A) (O : C → V)
    (c d : C) (s : S) (a : A) (ho : O c = O d)
    (hc : Executable (F c) s a) (hd : ¬ Executable (F d) s a) :
    ¬ ∃ D : V → S → A → Bool,
      ∀ k x b, D (O k) x b = true ↔ Executable (F k) x b := by
  rintro ⟨D, h⟩
  have he := (h c s a).2 hc
  rw [ho] at he
  exact hd ((h d s a).1 he)

def ctxProtocol (c : Bool) : Protocol Bool Bool := if c then seqGood else denied

theorem hidden_authority_witness :
    Executable (ctxProtocol true) false false ∧
    ¬ Executable (ctxProtocol false) false false :=
  ⟨⟨true,good_move _ _⟩, denied_no_execute _ _⟩

theorem hidden_authority_no_go :
    ¬ ∃ D : Unit → Bool → Bool → Bool,
      ∀ c s a, D () s a = true ↔ Executable (ctxProtocol c) s a :=
  hidden_context_no_go ctxProtocol (fun _ => ()) true false false false rfl
    hidden_authority_witness.1 hidden_authority_witness.2

def SoundReceipt {S A : Type} (P : Protocol S A) (Actual : Receipt S A → Prop) :=
  ∀ r, Confirm P r → Actual r

theorem authenticated_receipt_actual {S A : Type} {P : Protocol S A}
    {Actual : Receipt S A → Prop} (h : SoundReceipt P Actual) (r : Receipt S A)
    (hc : Confirm P r) : Actual r := h r hc

theorem flag_not_independent_authentication :
    ∃ Actual : Receipt Bool Bool → Prop, ∃ r, Confirm seqGood r ∧ ¬ Actual r :=
  ⟨fun _ => False, ⟨false,false,true,true⟩, ⟨rfl,good_move _ _⟩, fun h => h⟩

end Madhyamaka.Ch24V36
#print axioms Madhyamaka.Ch24V36.move_ready
#print axioms Madhyamaka.Ch24V36.move_authority
#print axioms Madhyamaka.Ch24V36.move_step
#print axioms Madhyamaka.Ch24V36.move_functional
#print axioms Madhyamaka.Ch24V36.ready_authority_result
#print axioms Madhyamaka.Ch24V36.executable_iff
#print axioms Madhyamaka.Ch24V36.no_ready_no_execute
#print axioms Madhyamaka.Ch24V36.no_authority_no_execute
#print axioms Madhyamaka.Ch24V36.no_result_no_execute
#print axioms Madhyamaka.Ch24V36.run_nil_iff
#print axioms Madhyamaka.Ch24V36.run_one_iff
#print axioms Madhyamaka.Ch24V36.run_two_iff
#print axioms Madhyamaka.Ch24V36.run_append
#print axioms Madhyamaka.Ch24V36.run_split
#print axioms Madhyamaka.Ch24V36.run_append_iff
#print axioms Madhyamaka.Ch24V36.sim_refl
#print axioms Madhyamaka.Ch24V36.sim_comp
#print axioms Madhyamaka.Ch24V36.sim_executable
#print axioms Madhyamaka.Ch24V36.sim_run
#print axioms Madhyamaka.Ch24V36.sim_goal
#print axioms Madhyamaka.Ch24V36.bad_first
#print axioms Madhyamaka.Ch24V36.bad_other_at_start
#print axioms Madhyamaka.Ch24V36.bad_blocked_after
#print axioms Madhyamaka.Ch24V36.individual_not_serial
#print axioms Madhyamaka.Ch24V36.good_move
#print axioms Madhyamaka.Ch24V36.good_serial
#print axioms Madhyamaka.Ch24V36.same_direct_result_all
#print axioms Madhyamaka.Ch24V36.denied_ready
#print axioms Madhyamaka.Ch24V36.denied_possible_output
#print axioms Madhyamaka.Ch24V36.denied_no_execute
#print axioms Madhyamaka.Ch24V36.allowed_no_result
#print axioms Madhyamaka.Ch24V36.dead_has_authority
#print axioms Madhyamaka.Ch24V36.dead_no_execute
#print axioms Madhyamaka.Ch24V36.bad_to_good_sim
#print axioms Madhyamaka.Ch24V36.good_not_bad_sim
#print axioms Madhyamaka.Ch24V36.start_snapshot_same
#print axioms Madhyamaka.Ch24V36.snapshot_no_serial_classifier
#print axioms Madhyamaka.Ch24V36.confirm_move
#print axioms Madhyamaka.Ch24V36.confirm_performed_flag
#print axioms Madhyamaka.Ch24V36.confirm_not_unperformed
#print axioms Madhyamaka.Ch24V36.feasible_not_receipt
#print axioms Madhyamaka.Ch24V36.receipt_flags_not_authority
#print axioms Madhyamaka.Ch24V36.same_endpoints_different_actions
#print axioms Madhyamaka.Ch24V36.no_goal_transfer_without_related_goal
#print axioms Madhyamaka.Ch24V36.run_unique
#print axioms Madhyamaka.Ch24V36.empty_relation_sim
#print axioms Madhyamaka.Ch24V36.empty_relation_no_start
#print axioms Madhyamaka.Ch24V36.reciprocal_executability
#print axioms Madhyamaka.Ch24V36.unobserved_not_observed_failure
#print axioms Madhyamaka.Ch24V36.observed_absence
#print axioms Madhyamaka.Ch24V36.unobserved_models_agree
#print axioms Madhyamaka.Ch24V36.observed_model_difference
#print axioms Madhyamaka.Ch24V36.hidden_context_no_go
#print axioms Madhyamaka.Ch24V36.hidden_authority_witness
#print axioms Madhyamaka.Ch24V36.hidden_authority_no_go
#print axioms Madhyamaka.Ch24V36.authenticated_receipt_actual
#print axioms Madhyamaka.Ch24V36.flag_not_independent_authentication
