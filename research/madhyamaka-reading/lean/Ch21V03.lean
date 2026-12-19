namespace Ch21V03

structure Key where
  subject : Nat
  aspect : Nat
  deriving DecidableEq

abbrev Event := Key × Nat

def sameInstant (a b : Event) : Prop := a.1 = b.1 ∧ a.2 = b.2

def sameWindow (window : Nat → Nat) (a b : Event) : Prop :=
  a.1.1 = b.1.1 ∧ window a.2 = window b.2

theorem noExactCompanionship {Forms Breaks : Event → Prop}
    (exclusive : ∀ e, Forms e → ¬ Breaks e) {a b : Event}
    (ha : Forms a) (hb : Breaks b) : ¬ sameInstant a b := by
  intro h
  have e : a = b := Prod.ext h.1 h.2
  exact exclusive b (e ▸ ha) hb

def forms (e : Event) : Prop := e = (⟨0, 0⟩, 0)
def laterBreak (e : Event) : Prop := e = (⟨0, 0⟩, 1)
def otherAspectBreak (e : Event) : Prop := e = (⟨0, 1⟩, 0)
def coarse (_ : Nat) : Nat := 0

theorem laterExclusive : ∀ e, forms e → ¬ laterBreak e := by
  intro e he hb
  have h := he.symm.trans hb
  exact (by decide : (0 : Nat) ≠ 1) (congrArg Prod.snd h)

theorem otherAspectExclusive : ∀ e, forms e → ¬ otherAspectBreak e := by
  intro e he hb
  have h := he.symm.trans hb
  exact (by decide : (0 : Nat) ≠ 1) (congrArg (fun x : Event => x.1.2) h)

theorem coarseCollision : ∃ a b, forms a ∧ laterBreak b ∧
    a.1 = b.1 ∧ sameWindow coarse a b ∧ ¬ sameInstant a b :=
  ⟨(⟨0, 0⟩, 0), (⟨0, 0⟩, 1), rfl, rfl, rfl, ⟨rfl, rfl⟩,
    fun h => (by decide : (0 : Nat) ≠ 1) h.2⟩

theorem aspectCollision : ∃ a b, forms a ∧ otherAspectBreak b ∧
    a.2 = b.2 ∧ sameWindow id a b ∧ ¬ sameInstant a b :=
  ⟨(⟨0, 0⟩, 0), (⟨0, 1⟩, 0), rfl, rfl, rfl, ⟨rfl, rfl⟩,
    fun h => (by decide : (0 : Nat) ≠ 1) (congrArg Key.aspect h.1)⟩

theorem exactCoexistenceWithoutExclusivity : ∃ a b,
    forms a ∧ forms b ∧ sameInstant a b :=
  ⟨(⟨0, 0⟩, 0), (⟨0, 0⟩, 0), rfl, rfl, ⟨rfl, rfl⟩⟩

theorem coexistenceNeedNotSupplyLineage :
    ∃ (rel : Event → Event → Prop) (a b : Event),
      forms a ∧ otherAspectBreak b ∧ a.2 = b.2 ∧ ¬ rel a b :=
  ⟨fun _ _ => False, (⟨0, 0⟩, 0), (⟨0, 1⟩, 0), rfl, rfl, rfl, id⟩

#print axioms coexistenceNeedNotSupplyLineage
#print axioms noExactCompanionship
#print axioms laterExclusive
#print axioms otherAspectExclusive
#print axioms coarseCollision
#print axioms aspectCollision
#print axioms exactCoexistenceWithoutExclusivity

end Ch21V03
