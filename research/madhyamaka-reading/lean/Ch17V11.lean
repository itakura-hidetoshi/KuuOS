namespace Ch17V11
inductive Stage where | doing | fulfilled
inductive Scope where | here | later

structure Report where
  action : Nat
  stage : Stage

theorem sameActionDifferentStages (a : Nat) :
    (Report.mk a .doing).action = (Report.mk a .fulfilled).action ∧
    Report.mk a .doing ≠ Report.mk a .fulfilled := by
  refine ⟨rfl, ?_⟩
  intro eq
  cases congrArg Report.stage eq

structure Model where
  classified : Prop
  fulfilled : Prop
  seen : Scope → Prop
  attributed : Scope → Prop

theorem withBothBridges (m : Model) (s : Scope)
    (realize : m.classified → m.fulfilled)
    (link : m.fulfilled → m.seen s → m.attributed s)
    (k : m.classified) (obs : m.seen s) : m.attributed s :=
  link (realize k) obs

theorem classificationNotCompletion :
    ∃ m : Model, m.classified ∧ ¬m.fulfilled :=
  ⟨⟨True, False, fun _ => False, fun _ => False⟩, True.intro, fun x => x⟩

theorem presentObservationNotLater :
    ∃ m : Model, m.classified ∧ m.fulfilled ∧ m.seen .here ∧ ¬m.seen .later := by
  exact ⟨⟨True, True, fun s => match s with | .here => True | .later => False,
    fun _ => False⟩, True.intro, True.intro, True.intro, fun x => x⟩

theorem completionAndObservationNotAttribution :
    ∃ m : Model, m.fulfilled ∧ m.seen .here ∧ ¬m.attributed .here :=
  ⟨⟨True, True, fun _ => True, fun _ => False⟩, True.intro, True.intro, fun x => x⟩

structure Case where
  classified : Nat → Prop
  fulfilled : Nat → Prop
  fruit : Scope → Prop
  seen : Scope → Prop
  comesFrom : Nat → Scope → Prop

def exampleCase : Case :=
  ⟨fun _ => True, fun a => a = 0, fun _ => True,
    fun s => match s with | .here => True | .later => False,
    fun a _ => a = 0⟩

theorem sameClassDifferentFulfillment :
    exampleCase.classified 0 ∧ exampleCase.classified 1 ∧
    exampleCase.fulfilled 0 ∧ ¬exampleCase.fulfilled 1 := by
  exact ⟨True.intro, True.intro, rfl, fun e => Nat.noConfusion e⟩

theorem fulfillmentNotFruit :
    ∃ a b : Case, a.fulfilled 0 ∧ b.fulfilled 0 ∧ a.fruit .here ∧ ¬b.fruit .here :=
  ⟨exampleCase, { exampleCase with fruit := fun _ => False },
    rfl, rfl, True.intro, fun e => e⟩

theorem sameObservedFruitDifferentSource :
    ∃ a b : Case, a.seen .here ∧ b.seen .here ∧ a.fruit .here ∧ b.fruit .here ∧
      a.comesFrom 0 .here ∧ ¬b.comesFrom 0 .here ∧ b.comesFrom 1 .here := by
  exact ⟨exampleCase, { exampleCase with comesFrom := fun n _ => n = 1 },
    True.intro, True.intro, True.intro, True.intro, rfl, fun e => Nat.noConfusion e, rfl⟩

theorem lackOfObservationCompatibleWithFruit :
    exampleCase.fulfilled 0 ∧ exampleCase.fruit .later ∧ ¬exampleCase.seen .later :=
  ⟨rfl, True.intro, fun e => e⟩

end Ch17V11
#print axioms Ch17V11.sameActionDifferentStages
#print axioms Ch17V11.withBothBridges
#print axioms Ch17V11.classificationNotCompletion
#print axioms Ch17V11.presentObservationNotLater
#print axioms Ch17V11.completionAndObservationNotAttribution
#print axioms Ch17V11.sameClassDifferentFulfillment
#print axioms Ch17V11.fulfillmentNotFruit
#print axioms Ch17V11.sameObservedFruitDifferentSource
#print axioms Ch17V11.lackOfObservationCompatibleWithFruit
