/- Synthetic role and action dependency; not an exegesis theorem. -/
namespace Ch02V09

def Role (isPerson doesAct : Prop) : Prop := isPerson ∧ doesAct

theorem no_act_no_role {p a : Prop} (hn : ¬ a) : ¬ Role p a :=
  fun h => hn h.2

theorem person_can_remain : True ∧ ¬ Role True False :=
  ⟨trivial, no_act_no_role (fun h => h)⟩

theorem dependency_alone_prescribes_no_strict_order :
    ∃ tRole tAct : Nat, Role True True ∧
      ¬ (tRole < tAct) ∧ ¬ (tAct < tRole) :=
  ⟨0, 0, ⟨trivial, trivial⟩, Nat.lt_irrefl 0, Nat.lt_irrefl 0⟩

theorem role_and_use_need_not_have_distinct_events :
    ∃ establishes uses : Unit, establishes = uses :=
  ⟨(), (), rfl⟩

theorem named_role_cannot_supply_its_missing_ground {p a : Prop}
    (claimRole : Role p a) (missing : ¬ a) : False :=
  missing claimRole.2

def Candidate (actAtSource independentPermission : Prop) : Prop :=
  actAtSource ∧ independentPermission

theorem an_established_role_is_not_independent_permission :
    Role True True ∧ ¬ Candidate True False :=
  ⟨⟨trivial, trivial⟩, fun h => h.2⟩

inductive Window where
  | origin | target

def ActionAt (w : Window) : Prop := w = .origin

theorem role_does_not_transport_without_new_ground :
    Role True (ActionAt .origin) ∧ ¬ Role True (ActionAt .target) :=
  ⟨⟨trivial, rfl⟩, no_act_no_role (fun h => Window.noConfusion h)⟩

end Ch02V09

#print axioms Ch02V09.no_act_no_role
#print axioms Ch02V09.person_can_remain
#print axioms Ch02V09.dependency_alone_prescribes_no_strict_order
#print axioms Ch02V09.role_and_use_need_not_have_distinct_events
#print axioms Ch02V09.named_role_cannot_supply_its_missing_ground
#print axioms Ch02V09.an_established_role_is_not_independent_permission
#print axioms Ch02V09.role_does_not_transport_without_new_ground
