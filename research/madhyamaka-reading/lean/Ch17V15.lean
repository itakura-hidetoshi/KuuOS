namespace Madhyamaka.Ch17V15

inductive Stage where
  | cessation | seeing | cultivation | crossing

structure State where
  act : Prop
  mediator : Prop

structure Policy where
  cultivationCuts : Prop
  crossingCuts : Prop

def step (p : Policy) (s : State) : Stage → State
  | .cessation => ⟨False, s.mediator⟩
  | .seeing => ⟨False, s.mediator⟩
  | .cultivation => ⟨s.act, s.mediator ∧ ¬ p.cultivationCuts⟩
  | .crossing => ⟨s.act, s.mediator ∧ ¬ p.crossingCuts⟩

theorem survives_cessation (p : Policy) (s : State) (m : s.mediator) :
    ¬ (step p s .cessation).act ∧ (step p s .cessation).mediator :=
  ⟨fun e => e, m⟩

theorem survives_seeing (p : Policy) (s : State) (m : s.mediator) :
    ¬ (step p s .seeing).act ∧ (step p s .seeing).mediator :=
  ⟨fun e => e, m⟩

theorem cultivation_does_not_require_crossing (s : State) (m : s.mediator) :
    ¬ (step ⟨True, False⟩ s .cultivation).mediator ∧
    (step ⟨True, False⟩ s .crossing).mediator :=
  ⟨fun e => e.2 True.intro, ⟨m, fun e => e⟩⟩

theorem crossing_does_not_require_cultivation (s : State) (m : s.mediator) :
    (step ⟨False, True⟩ s .cultivation).mediator ∧
    ¬ (step ⟨False, True⟩ s .crossing).mediator :=
  ⟨⟨m, fun e => e⟩, fun e => e.2 True.intro⟩

def Supported (s : State) (origin target : Nat) (ready : Prop) : Prop :=
  s.mediator ∧ origin = target ∧ ready

theorem persists_without_support :
    (⟨False, True⟩ : State).mediator ∧ ¬ Supported ⟨False, True⟩ 1 1 False :=
  ⟨True.intro, fun e => e.2.2⟩

theorem fruit_with_bridge (s : State) (origin target : Nat) (ready fruit : Prop)
    (e : Supported s origin target ready)
    (bridge : s.mediator → origin = target → ready → fruit) : fruit :=
  bridge e.1 e.2.1 e.2.2

def Qualified (s : State) (origin target : Nat) (ready spent : Prop) : Prop :=
  Supported s origin target ready ∧ ¬ spent

theorem spent_blocks (s : State) (origin target : Nat) (ready spent : Prop)
    (done : spent) : ¬ Qualified s origin target ready spent :=
  fun e => e.2 done

theorem no_condition_no_scoped_fruit (s : State) (origin target : Nat)
    (ready spent fruit : Prop) (missing : ¬ ready)
    (throughMediator : fruit → Qualified s origin target ready spent) : ¬ fruit :=
  fun e => missing (throughMediator e).1.2.2

theorem classified_without_completed_cut (s : State) (m : s.mediator) :
    ∃ p : Policy, p.cultivationCuts ∧ (step p s .seeing).mediator :=
  ⟨⟨True, False⟩, True.intro, m⟩

theorem qualified_fruit (s : State) (origin target : Nat) (ready spent fruit : Prop)
    (q : Qualified s origin target ready spent)
    (bridge : Qualified s origin target ready spent → fruit) : fruit :=
  bridge q

#print axioms spent_blocks
#print axioms no_condition_no_scoped_fruit
#print axioms classified_without_completed_cut
#print axioms qualified_fruit
#print axioms survives_cessation
#print axioms survives_seeing
#print axioms cultivation_does_not_require_crossing
#print axioms crossing_does_not_require_cultivation
#print axioms persists_without_support
#print axioms fruit_with_bridge

end Madhyamaka.Ch17V15
