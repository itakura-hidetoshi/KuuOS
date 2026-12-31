import Lean
namespace Madhyamaka.Ch26V02Candidate01
-- NOT RUN: operational models, not definitions of vijñāna/nāmarūpa.
structure Episode (W A E H : Type) where
  world : W
  act : A
  env : E
  history : H
def state {W A E H : Type} (T : W → A → E → W) (p : Episode W A E H) :=
  T p.world p.act p.env
def signal {W A E H O : Type} (T : W → A → E → W) (obs : W → O) (p : Episode W A E H) :=
  obs (state T p)
def recognize {W A E H O R : Type} (T : W → A → E → W) (obs : W → O)
    (R' : H → O → R) (p : Episode W A E H) :=
  R' p.history (signal T obs p)
def represent {W A E H O R N : Type} (T : W → A → E → W) (obs : W → O)
    (R' : H → O → R) (N' : R → N) (p : Episode W A E H) :=
  N' (recognize T obs R' p)
theorem state_equal_signal {W A E H O : Type} (T : W → A → E → W) (obs : W → O)
    (p q : Episode W A E H) (h : state T p = state T q) :
    signal T obs p = signal T obs q := congrArg obs h
theorem signal_history_equal_recognize {W A E H O R : Type} (T : W → A → E → W)
    (obs : W → O) (recognizer : H → O → R) (p q : Episode W A E H)
    (h : p.history = q.history) (e : signal T obs p = signal T obs q) :
    recognize T obs recognizer p = recognize T obs recognizer q := by unfold recognize; rw [h,e]
theorem recognize_equal_represent {W A E H O R N : Type} (T : W → A → E → W)
    (obs : W → O) (recognizer : H → O → R) (name : R → N) (p q : Episode W A E H)
    (e : recognize T obs recognizer p = recognize T obs recognizer q) :
    represent T obs recognizer name p = represent T obs recognizer name q := congrArg name e
theorem distinct_recognitions_need_context_or_signal {W A E H O R : Type}
    (T : W → A → E → W) (obs : W → O) (recognizer : H → O → R) (p q : Episode W A E H)
    (h : p.history = q.history)
    (ne : recognize T obs recognizer p ≠ recognize T obs recognizer q) :
    signal T obs p ≠ signal T obs q :=
  fun e => ne (signal_history_equal_recognize T obs recognizer p q h e)
def Injective {A B : Type} (f : A → B) := ∀ x y, f x = f y → x = y
theorem signal_reflect_state {W A E H O : Type} (T : W → A → E → W) (obs : W → O)
    (inj : Injective obs) (p q : Episode W A E H) (h : signal T obs p = signal T obs q) :
    state T p = state T q := inj _ _ h
theorem represent_reflect_recognize {W A E H O R N : Type} (T : W → A → E → W)
    (obs : W → O) (recognizer : H → O → R) (name : R → N) (inj : Injective name)
    (p q : Episode W A E H) (h : represent T obs recognizer name p = represent T obs recognizer name q) :
    recognize T obs recognizer p = recognize T obs recognizer q := inj _ _ h
def Factors {X Y Z : Type} (f : X → Y) (g : X → Z) :=
  ∃ h : Y → Z, ∀ x, g x = h (f x)
theorem factor_constant_on_fibre {X Y Z : Type} (f : X → Y) (g : X → Z)
    (fac : Factors f g) (x y : X) (eq : f x = f y) : g x = g y := by
  obtain ⟨h,hh⟩ := fac; rw [hh x,hh y,eq]
theorem fibre_obstruction {X Y Z : Type} (f : X → Y) (g : X → Z)
    (x y : X) (eq : f x = f y) (ne : g x ≠ g y) : ¬ Factors f g :=
  fun fac => ne (factor_constant_on_fibre f g fac x y eq)
theorem fixed_context_action_factor {W A E H O R : Type}
    (T : W → A → E → W) (obs : W → O) (recognizer : H → O → R)
    (w : W) (e : E) (h : H) :
    Factors (fun a : A => a) (fun a => recognize T obs recognizer ⟨w,a,e,h⟩) :=
  ⟨fun a => recognize T obs recognizer ⟨w,a,e,h⟩,fun _ => rfl⟩
theorem full_context_signal_factor {W A E H O R : Type}
    (T : W → A → E → W) (obs : W → O) (recognizer : H → O → R) :
    Factors (fun p : Episode W A E H => (p.history, signal T obs p))
      (recognize T obs recognizer) := ⟨fun p => recognizer p.1 p.2,fun _ => rfl⟩
def Toy := Episode Bool Bool Bool Bool
def xor3 (w a e : Bool) := (w != a) != e
def readObs (w : Bool) := w
def useHistory (h o : Bool) := h != o
def world0 : Toy := ⟨false,false,false,false⟩
def world1 : Toy := ⟨true,false,false,false⟩
def otherAct : Toy := ⟨true,true,false,false⟩
def otherHistory : Toy := ⟨false,false,false,true⟩
theorem same_act_diff_recognition :
    world0.act = world1.act ∧
    recognize xor3 readObs useHistory world0 ≠ recognize xor3 readObs useHistory world1 := by
  exact ⟨rfl, by decide⟩
theorem no_action_only_factor :
    ¬ Factors (fun p : Toy => p.act) (recognize xor3 readObs useHistory) :=
  fibre_obstruction _ _ world0 world1 same_act_diff_recognition.1 same_act_diff_recognition.2
theorem history_changes_recognition :
    signal xor3 readObs world0 = signal xor3 readObs otherHistory ∧
    recognize xor3 readObs useHistory world0 ≠ recognize xor3 readObs useHistory otherHistory := by
  exact ⟨rfl,by decide⟩
theorem no_signal_only_factor :
    ¬ Factors (signal xor3 readObs) (recognize xor3 readObs useHistory) :=
  fibre_obstruction _ _ world0 otherHistory history_changes_recognition.1 history_changes_recognition.2
theorem different_acts_same_signal :
    world0.act ≠ otherAct.act ∧ signal xor3 readObs world0 = signal xor3 readObs otherAct := by
  exact ⟨by decide,rfl⟩
theorem state_same_not_provenance :
    state xor3 world0 = state xor3 otherAct ∧ world0 ≠ otherAct := by
  refine ⟨rfl, ?_⟩
  intro h; exact different_acts_same_signal.1 (congrArg Episode.act h)
theorem constant_sensor_hides_state :
    signal xor3 (fun _ => false) world0 = signal xor3 (fun _ => false) world1 ∧
    state xor3 world0 ≠ state xor3 world1 := by exact ⟨rfl,by decide⟩
theorem constant_name_hides_recognition :
    represent xor3 readObs useHistory (fun _ => ()) world0 =
      represent xor3 readObs useHistory (fun _ => ()) world1 ∧
    recognize xor3 readObs useHistory world0 ≠ recognize xor3 readObs useHistory world1 :=
  ⟨rfl,same_act_diff_recognition.2⟩
theorem extra_probe_preserves {X O P : Type} (old : X → O) (extra : X → P) (x y : X) :
    (old x,extra x) = (old y,extra y) → old x = old y := fun h => congrArg Prod.fst h
theorem extra_probe_can_split :
    (signal xor3 readObs world0,world0.act) ≠ (signal xor3 readObs otherAct,otherAct.act) :=
  fun h => different_acts_same_signal.1 (congrArg Prod.snd h)
-- Same observed data under two distinct structural equations.
def dependentPair (u : Bool) : Bool × Bool := (u,u)
def commonCausePair (u : Bool) : Bool × Bool := (u,u)
def interveneDependent (_u x : Bool) : Bool × Bool := (x,x)
def interveneCommonCause (u x : Bool) : Bool × Bool := (x,u)
theorem observational_equal (u : Bool) : dependentPair u = commonCausePair u := rfl
theorem intervention_distinguishes :
    interveneDependent false true ≠ interveneCommonCause false true := by decide
theorem same_time_not_direction :
    (∀ u, dependentPair u = commonCausePair u) ∧
      interveneDependent false true ≠ interveneCommonCause false true :=
  ⟨observational_equal,intervention_distinguishes⟩
-- Image resemblance does not imply transfer of a persisting carrier.
def image (tag : Bool) (x : Bool) : Bool × Bool := (tag,x)
theorem image_value_preserved (t x : Bool) : (image t x).2 = x := rfl
theorem copied_value_distinct_carrier (x : Bool) :
    (image false x).2 = (image true x).2 ∧ image false x ≠ image true x := by
  refine ⟨rfl,?_⟩
  intro e; exact Bool.noConfusion (congrArg Prod.fst e)
theorem image_data_not_ontology (x : Bool) :
    ∃ a b : Bool × Bool, a.2 = x ∧ b.2 = x ∧ a ≠ b :=
  ⟨image false x,image true x,rfl,rfl,(copied_value_distinct_carrier x).2⟩
-- An explicit section supplies a representative of each fibre (not a hidden choice).
theorem factor_iff_with_section {X Y Z : Type} (f : X → Y) (g : X → Z)
    (pick : Y → X) (rightInv : ∀ y, f (pick y) = y) :
    Factors f g ↔ ∀ x y, f x = f y → g x = g y := by
  constructor
  · intro h x y eq; exact factor_constant_on_fibre f g h x y eq
  · intro h; refine ⟨fun y => g (pick y), ?_⟩
    intro x; exact h x (pick (f x)) (rightInv (f x)).symm
theorem reachable_state_separation {W A E H O : Type} (T : W → A → E → W) (obs : W → O)
    (P : W → Prop) (sep : ∀ x y, P x → P y → obs x = obs y → x = y)
    (p q : Episode W A E H) (hp : P (state T p)) (hq : P (state T q))
    (h : signal T obs p = signal T obs q) :
    state T p = state T q := sep _ _ hp hq h
def joint {I W O : Type} (probes : I → W → O) (x y : W) :=
  ∀ i, probes i x = probes i y
theorem joint_refines {I J W O : Type} (selectProbe : I → J) (probes : J → W → O)
    (x y : W) (h : joint probes x y) : joint (fun i => probes (selectProbe i)) x y :=
  fun i => h (selectProbe i)
def stageNext (old : Bool) (observed : Bool) := old != observed
theorem formed_structure_affects_later :
    stageNext (useHistory false true) false ≠ stageNext (useHistory true true) false := by decide
#eval Lean.versionString
#print axioms state_equal_signal
#print axioms signal_history_equal_recognize
#print axioms recognize_equal_represent
#print axioms distinct_recognitions_need_context_or_signal
#print axioms signal_reflect_state
#print axioms represent_reflect_recognize
#print axioms factor_constant_on_fibre
#print axioms fibre_obstruction
#print axioms fixed_context_action_factor
#print axioms full_context_signal_factor
#print axioms same_act_diff_recognition
#print axioms no_action_only_factor
#print axioms history_changes_recognition
#print axioms no_signal_only_factor
#print axioms different_acts_same_signal
#print axioms state_same_not_provenance
#print axioms constant_sensor_hides_state
#print axioms constant_name_hides_recognition
#print axioms extra_probe_preserves
#print axioms extra_probe_can_split
#print axioms observational_equal
#print axioms intervention_distinguishes
#print axioms same_time_not_direction
#print axioms image_value_preserved
#print axioms copied_value_distinct_carrier
#print axioms image_data_not_ontology
#print axioms factor_iff_with_section
#print axioms reachable_state_separation
#print axioms joint_refines
#print axioms formed_structure_affects_later
end Madhyamaka.Ch26V02Candidate01
