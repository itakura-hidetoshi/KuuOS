/- Synthetic coverage examples for MMK 10.3, not a proof of the text. -/
namespace Ch10V03

def Covers {C S : Type} (step : S → S → Prop) (lit : S → Prop)
    (cause : C → S → S → Prop) : Prop :=
  ∀ a b, step a b → lit a → ¬ lit b → ∃ c, cause c a b

theorem preserveWhenCovered {C S : Type} (step : S → S → Prop) (lit : S → Prop)
    (cause : C → S → S → Prop) (cover : Covers step lit cause)
    {a b : S} (edge : step a b) (start : lit a)
    (absent : ∀ c, ¬ cause c a b) (check : Decidable (lit b)) : lit b := by
  cases check with
  | isTrue h => exact h
  | isFalse h =>
    obtain ⟨c, hc⟩ := cover a b edge start h
    exact False.elim (absent c hc)

theorem emptyReportMayMiss :
    ∃ (observed actual : Bool → Prop),
      (∀ c, ¬ observed c) ∧ (∃ c, actual c) :=
  ⟨(fun _ => False), (fun c => c = true), (fun _ h => h), ⟨true, rfl⟩⟩

def next (_fuel : Bool) (otherStop : Bool) : Bool := !otherStop

theorem fuelFreeMayExtinguish :
    (∀ f g o, next f o = next g o) ∧ next false false = true ∧ next false true = false :=
  ⟨(fun _ _ _ => rfl), rfl, rfl⟩

def Dep (provider recipient : Bool) : Prop := provider = false ∧ recipient = true

theorem differenceNotIndependence : false ≠ true ∧ Dep false true :=
  ⟨(by decide), rfl, rfl⟩

theorem noObjectNoPairedRole {A B : Type} (role : A → Prop)
    (patient : A → B → Prop) (requires : ∀ a, role a → ∃ b, patient a b)
    {a : A} (none : ∀ b, ¬ patient a b) : ¬ role a := by
  intro ha
  obtain ⟨b, hb⟩ := requires a ha
  exact none b hb

theorem carrierWithoutPairedRole :
    ∃ (role : Unit → Prop) (a : Unit), ¬ role a :=
  ⟨(fun _ => False), (), (fun h => h)⟩

end Ch10V03

#print axioms Ch10V03.preserveWhenCovered
#print axioms Ch10V03.emptyReportMayMiss
#print axioms Ch10V03.fuelFreeMayExtinguish
#print axioms Ch10V03.differenceNotIndependence
#print axioms Ch10V03.noObjectNoPairedRole
#print axioms Ch10V03.carrierWithoutPairedRole
