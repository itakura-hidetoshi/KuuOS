namespace MMK22_10

structure Setting where
  intrinsic : Bool → Bool
  available : Bool → Bool → Bool
  links : Bool → Bool → Bool → Bool

def NoIntrinsic (s : Setting) : Prop := ∀ x, s.intrinsic x = false

def Via (s : Setting) (x b c : Bool) : Prop :=
  s.available b c = true ∧ s.links x b c = true

def Designated (s : Setting) (x c : Bool) : Prop := ∃ b, Via s x b c

theorem noRouteWhenUnavailable (s : Setting) (x b c : Bool)
    (absent : s.available b c = false) : ¬ Via s x b c :=
  fun h => Bool.noConfusion (absent.symm.trans h.1)

def working : Setting :=
  ⟨fun _ => false, fun b c => b && c, fun x b c => x && b && c⟩

def unlinked : Setting :=
  ⟨fun _ => false, fun b c => b && c, fun _ _ _ => false⟩

theorem ordinaryUse : NoIntrinsic working ∧ Designated working true true :=
  ⟨fun _ => rfl, ⟨true, rfl, rfl⟩⟩

theorem emptyNotArbitrary :
    NoIntrinsic unlinked ∧ unlinked.available true true = true ∧
    ¬ Designated unlinked true true :=
  ⟨fun _ => rfl, rfl, fun ⟨_, h⟩ => Bool.noConfusion h.2⟩

theorem anotherRoute : ¬ Via working true false true ∧ Designated working true true :=
  ⟨noRouteWhenUnavailable working true false true rfl, ordinaryUse.2⟩

theorem linkNotTransferred :
    Via working true true true ∧ ¬ Via working false true true :=
  ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩

theorem sameScopeRequired :
    Designated working true true ∧ ¬ Designated working true false := by
  refine ⟨ordinaryUse.2, ?_⟩
  rintro ⟨b, h⟩
  cases b <;> exact Bool.noConfusion h.1

theorem noDesignationWhenAllUnavailable (s : Setting) (x c : Bool)
    (absent : ∀ b, s.available b c = false) : ¬ Designated s x c :=
  fun ⟨b, h⟩ => noRouteWhenUnavailable s x b c (absent b) h

#print axioms noDesignationWhenAllUnavailable
#print axioms noRouteWhenUnavailable
#print axioms ordinaryUse
#print axioms emptyNotArbitrary
#print axioms anotherRoute
#print axioms linkNotTransferred
#print axioms sameScopeRequired

end MMK22_10
