namespace Ch13V3ChangeAndGround

def Constant {A : Type} (readout : Bool → A) : Prop :=
  readout false = readout true

theorem change_refutes_constant_factor {A B : Type}
    (state : Bool → A) (readout : A → B)
    (change : readout (state false) ≠ readout (state true)) :
    ¬ Constant state :=
  fun h => change (congrArg readout h)

theorem change_coexists_with_same_label :
    ((false, ()) : Bool × Unit).1 ≠ (true, ()).1 ∧
    ((false, ()) : Bool × Unit).2 = (true, ()).2 :=
  ⟨Bool.noConfusion, rfl⟩

theorem distinct_states_may_look_the_same :
    false ≠ true ∧ (fun _ : Bool => ()) false = (fun _ : Bool => ()) true :=
  ⟨Bool.noConfusion, rfl⟩

theorem constant_state_with_changing_context :
    Constant (fun _ => ()) ∧
      (fun (context : Bool) (_ : Unit) => context) false () ≠
        (fun (context : Bool) (_ : Unit) => context) true () :=
  ⟨rfl, Bool.noConfusion⟩

#print axioms constant_state_with_changing_context
#print axioms change_refutes_constant_factor
#print axioms change_coexists_with_same_label
#print axioms distinct_states_may_look_the_same

end Ch13V3ChangeAndGround
