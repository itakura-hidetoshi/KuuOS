/- Synthetic transition model; no claim about karma. -/
namespace Madhyamaka.Ch17V19

inductive Event where
  | ripens | crosses | dies

inductive Life where
  | common | trainee | adept

def accepts (l : Life) (e : Event) : Bool :=
  match e with
  | .ripens => false
  | .crosses => match l with
    | .common => false
    | .trainee => true
    | .adept => false
  | .dies => match l with
    | .common => true
    | .trainee => false
    | .adept => true

def ends (rule : Event → Bool) : Option Event → Option Bool
  | none => none
  | some e => some (rule e)

theorem unknown_not_negative (rule : Event → Bool) :
    ends rule none ≠ some false := by
  intro h
  cases h

theorem ripening_not_termination (l : Life) : accepts l .ripens = false := by
  cases l <;> rfl

theorem same_event_different_context :
    accepts .trainee .crosses = true ∧ accepts .common .crosses = false := ⟨rfl, rfl⟩

structure Boundary where
  oldActive : Bool
  newId : Option Nat

def death (s : Boundary) : Boundary := { s with oldActive := false }

theorem death_preserves_new_slot (s : Boundary) : (death s).newId = s.newId := rfl

theorem death_does_not_supply_new_id :
    ∃ s : Boundary, (death s).oldActive = false ∧ (death s).newId = none :=
  ⟨⟨true, none⟩, rfl, rfl⟩

structure Tags where
  neutral : Bool
  tainted : Bool

theorem neutral_does_not_decide_taint :
    ∃ a b : Tags, a.neutral = true ∧ b.neutral = true ∧
      a.tainted = true ∧ b.tainted = false :=
  ⟨⟨true, true⟩, ⟨true, false⟩, rfl, rfl, rfl, rfl⟩

structure Carrier where
  live : Bool
  used : Bool

def receive (c : Carrier) : Carrier := { c with used := true }

def eligible (c : Carrier) : Bool := c.live && !c.used

theorem used_but_live :
    (receive ⟨true, false⟩).live = true ∧ eligible (receive ⟨true, false⟩) = false :=
  ⟨rfl, rfl⟩

def report (l : Life) (e : Event) : Bool := !(accepts l e)

theorem same_cessation_report :
    report .trainee .crosses = false ∧ report .common .dies = false := ⟨rfl, rfl⟩

def linked (edges : Nat → Nat → Prop) (oldId newId : Nat) : Prop := edges oldId newId

theorem link_does_not_identify : ∃ oldId newId : Nat,
    linked (fun a b => a + 1 = b) oldId newId ∧ oldId ≠ newId := by
  refine ⟨0, 1, rfl, ?_⟩
  intro h
  cases h

def classify (originTainted : Bool) : Tags := ⟨true, originTainted⟩

theorem classify_tracks_origin (b : Bool) : (classify b).tainted = b := rfl

#print axioms same_cessation_report
#print axioms link_does_not_identify
#print axioms classify_tracks_origin
#print axioms used_but_live
#print axioms unknown_not_negative
#print axioms ripening_not_termination
#print axioms same_event_different_context
#print axioms death_preserves_new_slot
#print axioms death_does_not_supply_new_id
#print axioms neutral_does_not_decide_taint

end Madhyamaka.Ch17V19
