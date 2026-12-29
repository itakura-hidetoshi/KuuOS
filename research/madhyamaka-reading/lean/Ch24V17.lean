import Lean
namespace Madhyamaka.Ch24V17

-- A deliberately small governed production model, not a definition of svabhava.
inductive Kind where | make | remove | wait deriving DecidableEq
inductive Agent where | a | b deriving DecidableEq
inductive Instrument where | hand | wheel deriving DecidableEq
structure Gates where
  material : Bool
  agentReady : Bool
  toolReady : Bool
  authority : Bool
  attempt : Bool
  deriving DecidableEq
structure Event where
  kind : Kind
  who : Agent
  tool : Instrument
  gates : Gates
  deriving DecidableEq
def ready (k : Kind) (g : Gates) : Bool :=
  match k with
  | .make => g.material && g.agentReady && g.toolReady
  | .remove => g.agentReady && g.toolReady
  | .wait => false
def eligible (e : Event) : Bool := ready e.kind e.gates && e.gates.authority
def performed (e : Event) : Bool := eligible e && e.gates.attempt
def step (p : Bool) (e : Event) : Bool :=
  if performed e then
    match e.kind with
    | .make => true
    | .remove => false
    | .wait => p
  else p
def Birth (p : Bool) (e : Event) : Prop := p = false ∧ step p e = true
def Death (p : Bool) (e : Event) : Prop := p = true ∧ step p e = false
instance (p : Bool) (e : Event) : Decidable (Birth p e) := inferInstanceAs (Decidable (p = false ∧ step p e = true))
instance (p : Bool) (e : Event) : Decidable (Death p e) := inferInstanceAs (Decidable (p = true ∧ step p e = false))

theorem performed_requires_eligible (e : Event) :
    performed e = true → eligible e = true := by
  unfold performed
  cases eligible e <;> simp

theorem performed_requires_attempt (e : Event) :
    performed e = true → e.gates.attempt = true := by
  unfold performed
  cases eligible e <;> simp

theorem eligible_requires_authority (e : Event) :
    eligible e = true → e.gates.authority = true := by
  unfold eligible
  cases ready e.kind e.gates <;> simp

theorem eligible_requires_ready (e : Event) :
    eligible e = true → ready e.kind e.gates = true := by
  unfold eligible
  cases ready e.kind e.gates <;> simp

theorem make_needs_material (g : Gates) :
    ready .make g = true → g.material = true := by
  cases g with | mk m a t h r => cases m <;> simp [ready]

theorem make_needs_agent (g : Gates) :
    ready .make g = true → g.agentReady = true := by
  cases g with | mk m a t h r => cases m <;> cases a <;> simp [ready]

theorem make_needs_tool (g : Gates) :
    ready .make g = true → g.toolReady = true := by
  cases g with | mk m a t h r => cases m <;> cases a <;> cases t <;> simp [ready]

theorem not_performed_keeps (p : Bool) (e : Event) (h : performed e = false) :
    step p e = p := by simp [step,h]

theorem make_performed (p : Bool) (e : Event)
    (h : e.kind = .make) (a : performed e = true) : step p e = true := by
  simp [step,h,a]

theorem remove_performed (p : Bool) (e : Event)
    (h : e.kind = .remove) (a : performed e = true) : step p e = false := by
  simp [step,h,a]

theorem birth_iff (p : Bool) (e : Event) :
    Birth p e ↔ p = false ∧ e.kind = .make ∧ performed e = true := by
  constructor
  · rintro ⟨hp,h⟩
    cases he : performed e with
    | false => simp [step,he,hp] at h
    | true =>
      refine ⟨hp,?_,rfl⟩
      cases hk : e.kind <;> simp_all [step]
  · rintro ⟨hp,hk,h⟩
    exact ⟨hp,make_performed p e hk h⟩

theorem death_iff (p : Bool) (e : Event) :
    Death p e ↔ p = true ∧ e.kind = .remove ∧ performed e = true := by
  constructor
  · rintro ⟨hp,h⟩
    cases he : performed e with
    | false => simp [step,he,hp] at h
    | true =>
      refine ⟨hp,?_,rfl⟩
      cases hk : e.kind <;> simp_all [step]
  · rintro ⟨hp,hk,h⟩
    exact ⟨hp,remove_performed p e hk h⟩

theorem birth_needs_material (p : Bool) (e : Event) (h : Birth p e) :
    e.gates.material = true := by
  have ⟨_,k,a⟩ := (birth_iff p e).mp h
  have r := eligible_requires_ready e (performed_requires_eligible e a)
  rw [k] at r
  exact make_needs_material _ r

theorem birth_needs_agent (p : Bool) (e : Event) (h : Birth p e) :
    e.gates.agentReady = true := by
  have ⟨_,k,a⟩ := (birth_iff p e).mp h
  have r := eligible_requires_ready e (performed_requires_eligible e a)
  rw [k] at r
  exact make_needs_agent _ r

theorem birth_needs_tool (p : Bool) (e : Event) (h : Birth p e) :
    e.gates.toolReady = true := by
  have ⟨_,k,a⟩ := (birth_iff p e).mp h
  have r := eligible_requires_ready e (performed_requires_eligible e a)
  rw [k] at r
  exact make_needs_tool _ r

theorem birth_needs_authority (p : Bool) (e : Event) (h : Birth p e) :
    e.gates.authority = true :=
  eligible_requires_authority e (performed_requires_eligible e ((birth_iff p e).mp h).2.2)

theorem birth_needs_attempt (p : Bool) (e : Event) (h : Birth p e) :
    e.gates.attempt = true :=
  performed_requires_attempt e ((birth_iff p e).mp h).2.2

theorem birth_death_exclusive (p : Bool) (e : Event) :
    Birth p e → ¬ Death p e := by
  intro b d
  exact Bool.noConfusion (b.1.symm.trans d.1)

theorem changed_iff_birth_or_death (p : Bool) (e : Event) :
    step p e ≠ p ↔ Birth p e ∨ Death p e := by
  unfold Birth Death
  cases p <;> cases step false e <;> cases step true e <;> simp_all

theorem fixed_edge_excludes_birth (p : Bool) (e : Event) (h : step p e = p) :
    ¬ Birth p e := by
  intro b
  exact Bool.noConfusion (b.1.symm.trans (h.symm.trans b.2))

theorem fixed_edge_excludes_death (p : Bool) (e : Event) (h : step p e = p) :
    ¬ Death p e := by
  intro d
  exact Bool.noConfusion (d.1.symm.trans (h.symm.trans d.2))

def all : Gates := ⟨true,true,true,true,true⟩
def build : Event := ⟨.make,.a,.wheel,all⟩
def buildB : Event := ⟨.make,.b,.wheel,all⟩
def buildHand : Event := ⟨.make,.a,.hand,all⟩
def erase : Event := ⟨.remove,.a,.hand,⟨false,true,true,true,true⟩⟩
def noMaterial : Event := ⟨.make,.a,.wheel,{all with material := false}⟩
def noAgent : Event := ⟨.make,.a,.wheel,{all with agentReady := false}⟩
def noTool : Event := ⟨.make,.a,.wheel,{all with toolReady := false}⟩
def noAuthority : Event := ⟨.make,.a,.wheel,{all with authority := false}⟩
def noAttempt : Event := ⟨.make,.a,.wheel,{all with attempt := false}⟩
theorem build_birth : Birth false build := by decide
theorem erase_death : Death true erase := by decide
theorem no_material_changes_birth :
    step false build = true ∧ step false noMaterial = false := by decide
theorem no_agent_changes_birth :
    step false build = true ∧ step false noAgent = false := by decide
theorem no_tool_changes_birth :
    step false build = true ∧ step false noTool = false := by decide
theorem denied_though_physically_ready :
    ready noAuthority.kind noAuthority.gates = true ∧
    performed noAuthority = false ∧ step false noAuthority = false := by decide
theorem ready_not_actual :
    eligible noAttempt = true ∧ performed noAttempt = false ∧ step false noAttempt = false := by decide
theorem performed_not_birth : performed build = true ∧ ¬ Birth true build := by decide
theorem performed_not_death : performed erase = true ∧ ¬ Death false erase := by decide
theorem absent_material_not_destruction :
    noMaterial.gates.material = false ∧ step true noMaterial = true := by decide
theorem remove_without_material :
    erase.gates.material = false ∧ Death true erase := by decide
theorem make_noninjective :
    ∃ p q : Bool, p ≠ q ∧ step p build = step q build :=
  ⟨false,true,by decide,by decide⟩

theorem same_result_different_agent :
    step false build = step false buildB ∧ build.who ≠ buildB.who := by decide
theorem same_result_different_instrument :
    step false build = step false buildHand ∧ build.tool ≠ buildHand.tool := by decide
theorem no_agent_decoder :
    ¬ ∃ d : Bool → Agent, ∀ e, performed e = true → d (step false e) = e.who := by
  rintro ⟨d,h⟩
  have ha := h build (by decide)
  have hb := h buildB (by decide)
  have eq : Agent.a = Agent.b := ha.symm.trans hb
  exact Agent.noConfusion eq
theorem no_instrument_decoder :
    ¬ ∃ d : Bool → Instrument, ∀ e, performed e = true → d (step false e) = e.tool := by
  rintro ⟨d,h⟩
  have ha := h build (by decide)
  have hb := h buildHand (by decide)
  have eq : Instrument.wheel = Instrument.hand := ha.symm.trans hb
  exact Instrument.noConfusion eq

def run (p : Bool) : List Event → Bool
  | [] => p
  | e::es => run (step p e) es

theorem run_append (p : Bool) (xs ys : List Event) :
    run p (xs ++ ys) = run (run p xs) ys := by
  induction xs generalizing p with
  | nil => rfl
  | cons e es ih => exact ih (step p e)
theorem no_change_run (xs : List Event) (p : Bool)
    (h : ∀ q e, e ∈ xs → step q e = q) : run p xs = p := by
  induction xs generalizing p with
  | nil => rfl
  | cons e es ih =>
    change run (step p e) es = p
    rw [h p e (by simp)]
    exact ih p (fun q t ht => h q t (by simp [ht]))
theorem round_trip_same_state : run false [build,erase] = run false [] := by decide
theorem round_trip_not_empty_history : [build,erase] ≠ ([] : List Event) := by decide
theorem order_matters : run false [build,erase] ≠ run false [erase,build] := by decide
theorem no_history_decoder :
    ¬ ∃ d : Bool → List Event, ∀ l, d (run false l) = l := by
  rintro ⟨d,h⟩
  have eq : [build,erase] = [] := (h [build,erase]).symm.trans (h [])
  exact round_trip_not_empty_history eq
theorem no_nonempty_script_inverse (l : List Event) (h : l ≠ []) :
    ¬ ∃ r : List Event, l ++ r = [] := by
  rintro ⟨r,e⟩
  exact h (List.append_eq_nil_iff.mp e).1

-- Existence of a change excludes all-edge invariance, not all causal models.
theorem witness_excludes_invariant {S : Type} (R : S → S → Prop)
    (obs : S → Bool) (x y : S) (edge : R x y) (diff : obs x ≠ obs y) :
    ¬ ∀ a b, R a b → obs a = obs b := by
  intro h
  exact diff (h x y edge)

-- Keeping one invariant coordinate does not forbid other change.
def productStep (x : Bool × Nat) : Bool × Nat := (!x.1,x.2)
theorem invariant_coordinate (x : Bool × Nat) :
    (productStep x).2 = x.2 := rfl
theorem other_coordinate_changes (x : Bool × Nat) :
    (productStep x).1 ≠ x.1 := by
  cases x with | mk p k => cases p <;> simp [productStep]
theorem invariant_not_whole_state (x : Bool × Nat) :
    productStep x ≠ x := by
  intro h
  exact other_coordinate_changes x (congrArg Prod.fst h)

-- A record of an actual performed result rather than the target-state alone.
def resultReceipt (p : Bool) (e : Event) : Option Bool :=
  if performed e then some (step p e) else none
theorem receipt_exists_iff_performed (p : Bool) (e : Event) :
    (∃ v, resultReceipt p e = some v) ↔ performed e = true := by
  cases h : performed e <;> simp [resultReceipt,h]
theorem unchanged_state_not_same_receipt :
    step true build = step true noMaterial ∧
    resultReceipt true build ≠ resultReceipt true noMaterial := by decide
theorem receipt_absent_not_absent_object :
    resultReceipt true noMaterial = none ∧ step true noMaterial = true := by decide
theorem receipt_false_not_missing :
    resultReceipt true erase = some false ∧ resultReceipt true noMaterial = none := by decide
theorem authority_not_readiness :
    noMaterial.gates.authority = true ∧ ready noMaterial.kind noMaterial.gates = false := by decide
theorem full_comparison_not_singleton (f : Bool → Bool) (h : f false ≠ f true) :
    ¬ (∀ x y, f x = f y) := fun c => h (c false true)

#eval Lean.versionString
#print axioms performed_requires_eligible
#print axioms performed_requires_attempt
#print axioms eligible_requires_authority
#print axioms eligible_requires_ready
#print axioms make_needs_material
#print axioms make_needs_agent
#print axioms make_needs_tool
#print axioms not_performed_keeps
#print axioms make_performed
#print axioms remove_performed
#print axioms birth_iff
#print axioms death_iff
#print axioms birth_needs_material
#print axioms birth_needs_agent
#print axioms birth_needs_tool
#print axioms birth_needs_authority
#print axioms birth_needs_attempt
#print axioms birth_death_exclusive
#print axioms changed_iff_birth_or_death
#print axioms fixed_edge_excludes_birth
#print axioms fixed_edge_excludes_death
#print axioms build_birth
#print axioms erase_death
#print axioms no_material_changes_birth
#print axioms no_agent_changes_birth
#print axioms no_tool_changes_birth
#print axioms denied_though_physically_ready
#print axioms ready_not_actual
#print axioms performed_not_birth
#print axioms performed_not_death
#print axioms absent_material_not_destruction
#print axioms remove_without_material
#print axioms make_noninjective
#print axioms same_result_different_agent
#print axioms same_result_different_instrument
#print axioms no_agent_decoder
#print axioms no_instrument_decoder
#print axioms run_append
#print axioms no_change_run
#print axioms round_trip_same_state
#print axioms round_trip_not_empty_history
#print axioms order_matters
#print axioms no_history_decoder
#print axioms no_nonempty_script_inverse
#print axioms witness_excludes_invariant
#print axioms invariant_coordinate
#print axioms other_coordinate_changes
#print axioms invariant_not_whole_state
#print axioms receipt_exists_iff_performed
#print axioms unchanged_state_not_same_receipt
#print axioms receipt_absent_not_absent_object
#print axioms receipt_false_not_missing
#print axioms authority_not_readiness
#print axioms full_comparison_not_singleton
end Madhyamaka.Ch24V17
