namespace KuuOS.Madhyamaka.Ch02V19

inductive Role where
  | author | action

structure Entry where
  owner : Nat
  role : Role

def author : Entry := ⟨3, .author⟩
def action : Entry := ⟨3, .action⟩

def Performs (a b : Entry) : Prop :=
  a.owner = b.owner ∧ a.role = .author ∧ b.role = .action

theorem same_owner_distinct_related_entries :
    author.owner = action.owner ∧ author ≠ action ∧ Performs author action := by
  refine ⟨rfl, ?_, rfl, rfl, rfl⟩
  intro h
  exact Role.noConfusion (congrArg Entry.role h)

theorem role_relation_has_no_diagonal (e : Entry) : ¬ Performs e e := by
  intro h
  exact Role.noConfusion (h.2.1.symm.trans h.2.2)

theorem equality_only_blocks_irreflexive_relation {α : Type} (R : α → α → Prop)
    (nonLoop : ∀ a, ¬ R a a) {a b : α} (same : a = b) : ¬ R a b := by
  cases same
  exact nonLoop a

theorem equality_can_keep_a_loop :
    ∃ (R : Nat → Nat → Prop) (a b : Nat), a = b ∧ R a b :=
  ⟨Eq, 3, 3, rfl, rfl⟩

theorem owner_only_cannot_recover_role :
    ¬ ∃ readRole : Nat → Role, ∀ e : Entry, readRole e.owner = e.role := by
  intro h
  obtain ⟨readRole, reads⟩ := h
  have ha : readRole 3 = Role.author := reads author
  have hb : readRole 3 = Role.action := reads action
  exact Role.noConfusion (ha.symm.trans hb)

theorem same_scope_opposes_predicate {α : Type} (P : α → Nat → Prop)
    {a b : α} {t : Nat} (same : a = b) (yes : P a t) (no : ¬ P b t) : False := by
  cases same
  exact no yes

theorem distinct_scopes_can_differ :
    ∃ P : Nat → Nat → Prop, P 3 0 ∧ ¬ P 3 1 := by
  refine ⟨fun _ t => t = 0, rfl, ?_⟩
  intro h
  cases h

#print axioms same_owner_distinct_related_entries
#print axioms role_relation_has_no_diagonal
#print axioms equality_only_blocks_irreflexive_relation
#print axioms equality_can_keep_a_loop
#print axioms owner_only_cannot_recover_role
#print axioms same_scope_opposes_predicate
#print axioms distinct_scopes_can_differ

end KuuOS.Madhyamaka.Ch02V19
