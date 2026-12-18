/- Synthetic model for MMK 19.4. Not a proof of the verse. -/
namespace Ch19V04
inductive TimeRole where | past | present | future
open TimeRole

def turn : TimeRole → TimeRole
  | past => present
  | present => future
  | future => past

theorem turn_three (r : TimeRole) : turn (turn (turn r)) = r := by cases r <;> rfl

structure Case where
  S : Prop
  D : Prop
  L : Prop

structure Laws (c : Case) : Prop where
  needs : c.S → c.D
  locate : c.S → c.D → c.L
  disjoint : c.S → ¬ c.L

theorem close (c : Case) (h : Laws c) : ¬ c.S :=
  fun s => h.disjoint s (h.locate s (h.needs s))

structure Preserves (a b : Case) : Prop where
  s : a.S ↔ b.S
  d : a.D ↔ b.D
  l : a.L ↔ b.L

theorem transport {a b : Case} (h : Preserves a b) (p : Laws a) : Laws b :=
  ⟨fun s => h.d.mp (p.needs (h.s.mpr s)),
   fun s d => h.l.mp (p.locate (h.s.mpr s) (h.d.mpr d)),
   fun s l => p.disjoint (h.s.mpr s) (h.l.mpr l)⟩

theorem two_turns (f : TimeRole → Case) (h : Laws (f past))
    (p : Preserves (f past) (f (turn past)))
    (q : Preserves (f (turn past)) (f (turn (turn past)))) :
    (¬ (f present).S) ∧ (¬ (f future).S) :=
  ⟨close _ (transport p h), close _ (transport q (transport p h))⟩

def asymmetric : TimeRole → Case
  | past => ⟨True, True, False⟩
  | present => ⟨True, False, True⟩
  | future => ⟨True, True, True⟩

theorem same_roles_and_S_not_preserves :
    ((asymmetric past).S ↔ (asymmetric (turn past)).S) ∧
    ¬ Preserves (asymmetric past) (asymmetric (turn past)) :=
  ⟨Iff.rfl, fun p => p.d.mp True.intro⟩

theorem location_not_preserved :
    ¬ ((asymmetric past).L ↔ (asymmetric (turn past)).L) :=
  fun h => h.mpr True.intro

theorem pairing_does_not_remove_component :
    ¬ (True ∧ False) ∧ True := ⟨fun h => h.2, True.intro⟩

theorem reflect_negative {A B : Prop} (back : B → A) (na : ¬ A) : ¬ B :=
  fun b => na (back b)

theorem forward_not_enough : (False → True) ∧ ¬ False ∧ True :=
  ⟨fun _ => True.intro, fun f => f, True.intro⟩

def laterThanPast : TimeRole → Prop
  | past => False
  | present => True
  | future => True

def laterThanPresent : TimeRole → Prop
  | past => False
  | present => False
  | future => True

def before : TimeRole → TimeRole → Prop
  | past => laterThanPast
  | present => laterThanPresent
  | future => fun _ => False

theorem rotation_not_order_iso :
    before past future ∧ ¬ before (turn past) (turn future) :=
  ⟨True.intro, fun h => h⟩

theorem same_index_type_not_enough :
    ∃ source target : TimeRole → Case,
      (∀ r, Laws (source r)) ∧ (target past).S :=
  ⟨fun _ => ⟨False, True, False⟩, fun _ => ⟨True, False, False⟩,
    ⟨fun _ => ⟨False.elim, fun h _ => h, fun h => False.elim h⟩, True.intro⟩⟩

theorem rotation_with_cross_domain_obstruction :
    ∃ f g : TimeRole → Case,
      Laws (f past) ∧ Preserves (f past) (f (turn past)) ∧
      Preserves (f (turn past)) (f (turn (turn past))) ∧
      (g past).S ∧ ¬ Preserves (f past) (g past) :=
  ⟨fun _ => ⟨False, True, False⟩, fun _ => ⟨True, False, False⟩,
    ⟨False.elim, fun s _ => s, fun s => False.elim s⟩,
    ⟨Iff.rfl, Iff.rfl, Iff.rfl⟩, ⟨Iff.rfl, Iff.rfl, Iff.rfl⟩,
    True.intro, fun p => p.s.mpr True.intro⟩

#print axioms rotation_with_cross_domain_obstruction
#print axioms reflect_negative
#print axioms forward_not_enough
#print axioms rotation_not_order_iso
#print axioms same_index_type_not_enough
#print axioms turn_three
#print axioms close
#print axioms transport
#print axioms two_turns
#print axioms same_roles_and_S_not_preserves
#print axioms location_not_preserved
#print axioms pairing_does_not_remove_component
end Ch19V04
