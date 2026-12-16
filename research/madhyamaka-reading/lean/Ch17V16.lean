namespace Ch17V16

inductive RemovalMode where
  | sight
  | transfer

inductive CausalRoute where
  | mediated
  | independent

structure Causality (Act Fruit : Type) where
  performed : Act → Prop
  causes : CausalRoute → Act → Fruit → Prop
  observed : Fruit → Prop
  attributed : Act → Fruit → Prop

theorem unperformed_cause_requires_causal_witness {Act Fruit : Type}
    (m : Causality Act Fruit) (f : Fruit)
    (w : ∃ r a, m.causes r a f)
    (excluded : ∀ r a, m.causes r a f → ¬ m.performed a) :
    ∃ r a, m.causes r a f ∧ ¬ m.performed a := by
  obtain ⟨r, a, x⟩ := w
  exact ⟨r, a, x, excluded r a x⟩

def observationOnly : Causality Unit Unit :=
  ⟨fun _ => False, fun _ _ _ => False, fun _ => True, fun _ _ => True⟩

theorem attributed_observation_not_cause : observationOnly.observed () ∧
    observationOnly.attributed () () ∧ ¬ (∃ r a, observationOnly.causes r a ()) := by
  refine ⟨True.intro, True.intro, ?_⟩
  intro h
  obtain ⟨_, _, e⟩ := h
  exact e

def otherPerformed : Causality Bool Unit :=
  ⟨fun a => a = true, fun r a _ => r = .independent ∧ a = true,
    fun _ => True, fun _ _ => False⟩

theorem performed_other_cause_without_prior (r : CausalRoute) :
    ¬ otherPerformed.causes r false () ∧
    otherPerformed.performed true ∧ otherPerformed.causes .independent true () := by
  refine ⟨?_, rfl, rfl, rfl⟩
  intro h
  cases h.2

structure Case where
  route : RemovalMode
  hypothetical : Prop
  removed : Prop
  observed : Prop
  performed : Prop
  mediatedLink : Prop
  independentPriorLink : Prop
  otherOriginLink : Prop
  attributedToTarget : Prop

def Mediated (c : Case) : Prop := c.observed ∧ c.performed ∧ c.mediatedLink ∧ ¬ c.removed
def IndependentPrior (c : Case) : Prop := c.observed ∧ c.performed ∧ c.independentPriorLink
def Prior (c : Case) : Prop := Mediated c ∨ IndependentPrior c
def OtherOrigin (c : Case) : Prop := c.observed ∧ c.otherOriginLink
def Misassigned (c : Case) : Prop := c.observed ∧ c.attributedToTarget ∧ ¬ c.performed

theorem removal_blocks_mediated (c : Case) (h : c.removed) : ¬ Mediated c :=
  fun a => a.2.2.2 h

theorem no_prior_without_other_bridge (c : Case) (r : c.removed)
    (b : ¬ c.independentPriorLink) : ¬ Prior c := by
  intro p
  cases p with
  | inl x => exact removal_blocks_mediated c r x
  | inr x => exact b x.2.2

theorem independent_prior_survives (c : Case) (o : c.observed) (p : c.performed)
    (b : c.independentPriorLink) (_ : c.removed) : Prior c :=
  Or.inr ⟨o, p, b⟩

theorem unperformed_alone_not_attribution (c : Case) (h : ¬ c.performed) :
    Misassigned c ↔ c.observed ∧ c.attributedToTarget :=
  ⟨fun m => ⟨m.1, m.2.1⟩, fun m => ⟨m.1, m.2, h⟩⟩

def sightCase : Case := ⟨.sight, True, False, True, True, True, False, False, False⟩
def transferCase : Case := ⟨.transfer, True, True, True, True, True, False, True, False⟩

theorem hypothesis_not_removal : sightCase.hypothetical ∧ ¬ sightCase.removed :=
  ⟨True.intro, fun h => h⟩

theorem other_origin_without_prior : OtherOrigin transferCase ∧ ¬ Prior transferCase :=
  ⟨⟨True.intro, True.intro⟩, no_prior_without_other_bridge _ True.intro (fun h => h)⟩

theorem routes_not_identical : sightCase.route ≠ transferCase.route := by
  intro h
  cases h

#print axioms unperformed_cause_requires_causal_witness
#print axioms attributed_observation_not_cause
#print axioms performed_other_cause_without_prior
#print axioms removal_blocks_mediated
#print axioms no_prior_without_other_bridge
#print axioms independent_prior_survives
#print axioms unperformed_alone_not_attribution
#print axioms hypothesis_not_removal
#print axioms other_origin_without_prior
#print axioms routes_not_identical

end Ch17V16
