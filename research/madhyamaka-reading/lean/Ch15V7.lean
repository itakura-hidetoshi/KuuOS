namespace Ch15V7

inductive Report where
  | present | absent | unknown
  deriving DecidableEq

inductive Scope where
  | unbounded | atContext : Bool → Scope

def Admit (obs : Bool → Report) (r : Report) : Scope → Prop
  | .unbounded => False
  | .atContext c => obs c = r

theorem rejects_both_unbounded (obs : Bool → Report) :
    ¬ Admit obs .present .unbounded ∧ ¬ Admit obs .absent .unbounded :=
  ⟨id, id⟩

theorem opposite_scoped_reports_can_coexist :
    ∃ obs : Bool → Report,
      Admit obs .present (.atContext true) ∧ Admit obs .absent (.atContext false) :=
  ⟨fun c => if c then .present else .absent, rfl, rfl⟩

theorem unknown_cannot_certify_absence (obs : Bool → Report) (c : Bool)
    (h : obs c = .unknown) : ¬ Admit obs .absent (.atContext c) := by
  intro a
  exact Report.noConfusion (h.symm.trans a)

-- The report does not establish a fact without a soundness bridge.
theorem same_report_allows_different_worlds :
    ∃ obs : Bool → Report, ∃ w₁ w₂ : Bool → Bool,
      Admit obs .present (.atContext true) ∧ w₁ true = true ∧ w₂ true = false :=
  ⟨fun _ => .present, fun _ => true, fun _ => false, rfl, rfl, rfl⟩

theorem same_context_opposites_incompatible (obs : Bool → Report) (c : Bool)
    (hp : Admit obs .present (.atContext c))
    (ha : Admit obs .absent (.atContext c)) : False :=
  Report.noConfusion (hp.symm.trans ha)

theorem all_contexts_not_unbounded :
    ∃ obs : Bool → Report,
      (∀ c, Admit obs .present (.atContext c)) ∧ ¬ Admit obs .present .unbounded :=
  ⟨fun _ => .present, fun _ => rfl, id⟩

end Ch15V7
#print axioms Ch15V7.rejects_both_unbounded
#print axioms Ch15V7.opposite_scoped_reports_can_coexist
#print axioms Ch15V7.unknown_cannot_certify_absence
#print axioms Ch15V7.same_report_allows_different_worlds
#print axioms Ch15V7.same_context_opposites_incompatible
#print axioms Ch15V7.all_contexts_not_unbounded
