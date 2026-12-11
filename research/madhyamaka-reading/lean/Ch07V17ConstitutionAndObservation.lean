/- A synthetic model of constitutive and observational variation. -/
namespace Ch07V17

inductive Context where
  | loose | woven

def material (_ : Context) : Bool := true

def clothRole (c : Context) : Bool :=
  match c with
  | .loose => false
  | .woven => true

def Stable {C : Type} (f : C → Bool) : Prop := ∀ x y, f x = f y

def readRole (visible : Bool) (c : Context) : Option Bool :=
  if visible then some (clothRole c) else none

theorem material_stays : Stable material := by
  intro x y
  rfl

theorem conventional_role_is_realized : clothRole .woven = true := rfl

theorem role_depends_in_this_model : ¬ Stable clothRole := by
  intro h
  have contra : false = true := h .loose .woven
  cases contra

theorem same_material_does_not_fix_role :
    material .loose = material .woven ∧ clothRole .loose ≠ clothRole .woven := by
  constructor
  · rfl
  · intro h
    cases h

theorem invisible_is_not_an_observed_negative :
    readRole false .woven = none ∧ readRole true .woven = some true :=
  ⟨rfl, rfl⟩

theorem same_missing_reading_allows_both_roles :
    readRole false .loose = readRole false .woven ∧
      clothRole .loose = false ∧ clothRole .woven = true :=
  ⟨rfl, rfl, rfl⟩

theorem variation_in_access_with_fixed_role :
    (¬ Stable (fun visible : Bool => (readRole visible .woven).isSome)) ∧
      Stable (fun _ : Bool => clothRole .woven) := by
  constructor
  · intro h
    have contra : false = true := h false true
    cases contra
  · intro x y
    rfl

end Ch07V17

#print axioms Ch07V17.material_stays
#print axioms Ch07V17.conventional_role_is_realized
#print axioms Ch07V17.role_depends_in_this_model
#print axioms Ch07V17.same_material_does_not_fix_role
#print axioms Ch07V17.invisible_is_not_an_observed_negative
#print axioms Ch07V17.same_missing_reading_allows_both_roles
#print axioms Ch07V17.variation_in_access_with_fixed_role
