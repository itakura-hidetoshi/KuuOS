/- Synthetic actor and role models for MMK 2.6; no claim about textual identity. -/
namespace Ch02V06

universe u v
variable {Act : Type u} {Actor : Type v}

def TotalUnique (r : Act → Actor → Prop) : Prop :=
  ∀ a, ∃ p, r a p ∧ ∀ q, r a q → q = p

def Separates (r : Act → Actor → Prop) : Prop :=
  ∀ {a b p}, r a p → r b p → a = b

theorem distinct_actors_of_separation {r : Act → Actor → Prop}
    (sep : Separates r) {a b : Act} {p q : Actor}
    (ha : r a p) (hb : r b q) (different : a ≠ b) : p ≠ q := by
  intro eq
  subst q
  exact different (sep ha hb)

def SingletonOwner (_ : Bool) (_ : Unit) : Prop := True

theorem each_act_has_unique_owner : TotalUnique SingletonOwner := by
  intro _
  refine ⟨(), trivial, ?_⟩
  intro q _
  cases q
  rfl

theorem unique_owners_do_not_separate : ¬ Separates SingletonOwner := by
  intro sep
  have h : false = true := sep (a := false) (b := true) (p := ()) trivial trivial
  cases h

def Role (owner : Act → Actor) := {s : Act × Actor // owner s.1 = s.2}

def roleOf (owner : Act → Actor) (a : Act) : Role owner := ⟨(a, owner a), rfl⟩

theorem role_unique_for_act (owner : Act → Actor) (r : Role owner) :
    roleOf owner r.val.1 = r := by
  apply Subtype.ext
  exact Prod.ext rfl r.property

theorem distinct_acts_distinct_roles (owner : Act → Actor) {a b : Act}
    (h : a ≠ b) : roleOf owner a ≠ roleOf owner b := by
  intro eq
  exact h (congrArg (fun r : Role owner => r.val.1) eq)

theorem distinct_roles_share_actor :
    ∃ r s : Role (fun _ : Bool => ()), r ≠ s ∧ r.val.2 = s.val.2 := by
  refine ⟨roleOf (fun _ : Bool => ()) false, roleOf (fun _ : Bool => ()) true, ?_, rfl⟩
  exact distinct_acts_distinct_roles _ Bool.noConfusion

theorem attributed_without_permission :
    ∃ owns allowed : Bool → Unit → Prop,
      TotalUnique owns ∧ owns false () ∧ ¬ allowed false () :=
  ⟨SingletonOwner, fun _ _ => False, each_act_has_unique_owner, trivial, fun h => h⟩

#print axioms distinct_actors_of_separation
#print axioms each_act_has_unique_owner
#print axioms unique_owners_do_not_separate
#print axioms role_unique_for_act
#print axioms distinct_acts_distinct_roles
#print axioms distinct_roles_share_actor
#print axioms attributed_without_permission

end Ch02V06
