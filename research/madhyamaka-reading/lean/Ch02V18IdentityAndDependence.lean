namespace KuuOS.Madhyamaka.Ch02V18

inductive Item where
  | process | participant

structure World where
  visibleMotion : Bool
  bridge : Bool

-- Both arguments use one carrier; we do not infer dependence from their tags.
def Linked (w : World) (p q : Item) : Prop :=
  w.bridge = true ∧ p = .process ∧ q = .participant

def Qualified (w : World) (q : Item) : Prop := ∃ p, Linked w p q

def confirmed : World := ⟨true, true⟩
def unsupported : World := ⟨true, false⟩

theorem distinct_items_can_be_linked :
    Item.process ≠ Item.participant ∧ Linked confirmed .process .participant := by
  exact ⟨fun h => Item.noConfusion h, rfl, rfl, rfl⟩

theorem candidate_survives_without_qualification :
    ¬ Qualified unsupported .participant := by
  intro h
  obtain ⟨_, linked⟩ := h
  have impossible : false = true := linked.1
  cases impossible

theorem confirmed_participant_qualifies : Qualified confirmed .participant :=
  ⟨.process, distinct_items_can_be_linked.2⟩

theorem same_visible_motion_opposite_qualification :
    confirmed.visibleMotion = unsupported.visibleMotion ∧
    Qualified confirmed .participant ∧ ¬ Qualified unsupported .participant :=
  ⟨rfl, confirmed_participant_qualifies, candidate_survives_without_qualification⟩

theorem no_visible_only_role_classifier :
    ¬ ∃ c : Bool → Prop, ∀ w, c w.visibleMotion ↔ Qualified w .participant := by
  intro h
  obtain ⟨c, spec⟩ := h
  have seen : c confirmed.visibleMotion := (spec confirmed).2 confirmed_participant_qualifies
  exact candidate_survives_without_qualification ((spec unsupported).1 seen)

theorem cannot_deny_both_same_and_not_same {α : Type} {a b : α}
    (notSame : a ≠ b) (notNotSame : ¬ (a ≠ b)) : False := notNotSame notSame

-- Compare admissible profiles without making either role a defined synonym of evidence.
structure Profile where
  movingRole : Bool
  moverRole : Bool

def coPresent : Profile := ⟨true, true⟩
def onlyMover : Profile := ⟨false, true⟩
def coupled (p : Profile) : Prop := p.movingRole = p.moverRole
def openPolicy (_ : Profile) : Prop := True

theorem co_presence_does_not_settle_unilateral_admissibility :
    coupled coPresent ∧ openPolicy coPresent ∧
    ¬ coupled onlyMover ∧ openPolicy onlyMover := by
  refine ⟨rfl, True.intro, ?_, True.intro⟩
  intro h
  have impossible : false = true := h
  cases impossible

structure Review where
  world : World
  report : Option Bool

theorem unreported_can_hide_a_real_link :
    ∃ yes no : Review, yes.report = none ∧ no.report = none ∧
      Linked yes.world .process .participant ∧ ¬ Linked no.world .process .participant := by
  refine ⟨⟨confirmed, none⟩, ⟨unsupported, none⟩, rfl, rfl,
    distinct_items_can_be_linked.2, ?_⟩
  intro link
  exact candidate_survives_without_qualification ⟨.process, link⟩

#print axioms co_presence_does_not_settle_unilateral_admissibility
#print axioms unreported_can_hide_a_real_link
#print axioms distinct_items_can_be_linked
#print axioms candidate_survives_without_qualification
#print axioms confirmed_participant_qualifies
#print axioms same_visible_motion_opposite_qualification
#print axioms no_visible_only_role_classifier
#print axioms cannot_deny_both_same_and_not_same

end KuuOS.Madhyamaka.Ch02V18
