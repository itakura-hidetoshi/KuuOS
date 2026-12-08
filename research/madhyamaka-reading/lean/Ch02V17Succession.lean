namespace KuuOS.Madhyamaka.Ch02V17

structure Edge where
  source : Nat
  target : Nat
  series : Nat
  trace : Nat

-- verified is supplied evidence, not inferred from numbers or order.
def Supported (verified : Edge → Edge → Prop) (a b : Edge) : Prop :=
  a.target = b.source ∧ a.series = b.series ∧ verified a b

def endpoints (a b : Edge) : Nat × Nat := (a.source, b.target)

theorem support_needs_handoff {v : Edge → Edge → Prop} {a b : Edge}
    (h : Supported v a b) : v a b := h.2.2

theorem break_blocks_this_chain {v : Edge → Edge → Prop} {a b : Edge}
    (cut : ¬ v a b) : ¬ Supported v a b :=
  fun h => cut (support_needs_handoff h)

def a : Edge := ⟨0, 1, 0, 0⟩
def b : Edge := ⟨1, 2, 0, 1⟩
def c : Edge := ⟨0, 1, 1, 2⟩
def d : Edge := ⟨1, 2, 1, 3⟩

def full (x y : Edge) : Prop :=
  (x.trace = 0 ∧ y.trace = 1) ∨ (x.trace = 2 ∧ y.trace = 3)

def alternateOnly (x y : Edge) : Prop := x.trace = 2 ∧ y.trace = 3

theorem same_pair_in_two_worlds :
    Supported full a b ∧ ¬ Supported alternateOnly a b := by
  constructor
  · exact ⟨rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩
  · apply break_blocks_this_chain
    intro h
    cases h.1

theorem same_endpoints_alternate_survives :
    endpoints a b = endpoints c d ∧ ¬ Supported alternateOnly a b ∧
    Supported alternateOnly c d := by
  exact ⟨rfl, same_pair_in_two_worlds.2, rfl, rfl, rfl, rfl⟩

inductive HandoffReport where
  | unobserved | observedCut | observedLink

def recordsCut (r : HandoffReport) : Prop := r = .observedCut

theorem missing_is_not_recorded_cut :
    ¬ recordsCut .unobserved ∧ recordsCut .observedCut := by
  exact ⟨fun h => HandoffReport.noConfusion h, rfl⟩

theorem all_admissible_links_cut_blocks_all
    {domain : Edge → Edge → Prop} {v : Edge → Edge → Prop}
    (cuts : ∀ x y, domain x y → ¬ v x y) :
    ¬ ∃ x y, domain x y ∧ Supported v x y := by
  intro h
  obtain ⟨x, y, hXY, linked⟩ := h
  exact break_blocks_this_chain (cuts x y hXY) linked

-- Coverage and unusability are hypotheses of this finite or abstract model.
theorem hitting_cut_blocks_complete_route_model {Route Fragment : Type}
    {allowed : Route → Prop} {uses : Route → Fragment → Prop}
    {cut usable : Fragment → Prop}
    (hits : ∀ r, allowed r → ∃ f, uses r f ∧ cut f)
    (unusable : ∀ f, cut f → ¬ usable f) :
    ¬ ∃ r, allowed r ∧ (∀ f, uses r f → usable f) := by
  intro active
  obtain ⟨r, listed, ready⟩ := active
  obtain ⟨f, used, blocked⟩ := hits r listed
  exact unusable f blocked (ready f used)

#print axioms hitting_cut_blocks_complete_route_model
#print axioms support_needs_handoff
#print axioms break_blocks_this_chain
#print axioms same_pair_in_two_worlds
#print axioms same_endpoints_alternate_survives
#print axioms missing_is_not_recorded_cut
#print axioms all_admissible_links_cut_blocks_all

end KuuOS.Madhyamaka.Ch02V17
