namespace Ch17V12

def Stable {A L : Type} (step : A → A → Prop) (label : A → L) : Prop :=
  ∀ a b, step a b → label a = label b

theorem transportWithEdgeLifts {A B L : Type}
    (s : A → A → Prop) (t : B → B → Prop)
    (f : A → B) (ls : A → L) (lt : B → L)
    (ss : Stable s ls) (labels : ∀ a, ls a = lt (f a))
    (lift : ∀ x y, t x y → ∃ a b, s a b ∧ f a = x ∧ f b = y) :
    Stable t lt := by
  intro x y e
  obtain ⟨a, b, hab, ha, hb⟩ := lift x y e
  rw [← ha, ← hb, ← labels a, ← labels b]
  exact ss a b hab

theorem forwardDoesNotTransferUniversalClassConstraint :
    ∃ (s t : Bool → Bool → Prop) (f : Bool → Bool),
      Stable s id ∧ (∀ a b, s a b → t (f a) (f b)) ∧
      (∀ a, id a = id (f a)) ∧ t false true ∧ ¬Stable t id := by
  exact ⟨Eq, fun _ _ => True, id, fun _ _ e => e,
    fun _ _ _ => True.intro, fun _ => rfl, True.intro,
    fun stable => Bool.noConfusion (stable false true True.intro)⟩

theorem noRequestedLiftYetTargetStep :
    (∃ x y : Bool, x ≠ y ∧ True) ∧
      ¬(∃ a b : Bool, a = b ∧ a = false ∧ b = true) := by
  refine ⟨⟨false, true, fun e => Bool.noConfusion e, True.intro⟩, ?_⟩
  rintro ⟨a, b, e, ea, eb⟩
  exact Bool.noConfusion (ea.symm.trans (e.trans eb))

inductive Time where | cause | later

theorem laterAbsenceCompatibleWithEarlierRole :
    ∃ (present : Time → Prop) (earlierRole laterEffect : Prop),
      (earlierRole → present .cause) ∧ earlierRole ∧
      ¬present .later ∧ laterEffect := by
  exact ⟨(fun t => match t with | .cause => True | .later => False),
    True, True, fun _ => True.intro, True.intro, fun e => e, True.intro⟩

theorem persistenceDoesNotForceLaterProduction :
    ∃ (present support output : Time → Prop),
      (∀ t, output t ↔ present t ∧ support t) ∧
      (∀ t, present t) ∧ output .cause ∧ ¬support .later ∧ ¬output .later := by
  let support : Time → Prop := fun t => match t with | .cause => True | .later => False
  exact ⟨fun _ => True, support, fun t => True ∧ support t, fun _ => Iff.rfl,
    fun _ => True.intro, ⟨True.intro, True.intro⟩, fun e => e, fun e => e.2⟩

end Ch17V12
#print axioms Ch17V12.transportWithEdgeLifts
#print axioms Ch17V12.forwardDoesNotTransferUniversalClassConstraint
#print axioms Ch17V12.noRequestedLiftYetTargetStep
#print axioms Ch17V12.laterAbsenceCompatibleWithEarlierRole
#print axioms Ch17V12.persistenceDoesNotForceLaterProduction
