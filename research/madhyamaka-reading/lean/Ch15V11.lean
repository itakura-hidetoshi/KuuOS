namespace Ch15V11

def Cessation (Past Now : Prop) : Prop := Past ∧ ¬ Now

def WithdrawalCut (PriorIntrinsicCommitment Past Now : Prop) : Prop :=
  PriorIntrinsicCommitment ∧ Cessation Past Now

theorem stable_basis_excludes_cessation (Basis Past Now : Prop)
    (basis : Basis) (retains : Basis → Now) : ¬ Cessation Past Now :=
  fun e => e.2 (retains basis)

theorem cessation_without_withdrawal :
    Cessation True False ∧ ¬ WithdrawalCut False True False :=
  ⟨⟨True.intro, fun n => n⟩, fun d => d.1⟩

theorem noncommitment_not_current_absence :
    ∃ Intrinsic Now : Prop, (¬ Intrinsic) ∧ Now :=
  ⟨False, True, fun f => f, True.intro⟩

theorem same_cessation_distinct_commitments :
    WithdrawalCut True True False ∧ ¬ WithdrawalCut False True False :=
  ⟨⟨True.intro, True.intro, fun n => n⟩, fun d => d.1⟩

theorem correction_without_world_cessation :
    ∃ AcceptedBefore AcceptedNow WorldBefore WorldNow : Prop,
      Cessation AcceptedBefore AcceptedNow ∧
        (WorldBefore ↔ WorldNow) ∧ ¬ Cessation WorldBefore WorldNow :=
  ⟨True, False, False, False, ⟨True.intro, fun n => n⟩, Iff.rfl, fun h => h.1⟩

structure History where
  reports : Bool × Bool
  states : Bool × Bool

theorem same_reports_distinct_states :
    ∃ x y : History, x.reports = y.reports ∧ x.states ≠ y.states := by
  refine ⟨⟨(true, false), (true, false)⟩, ⟨(true, false), (false, false)⟩, rfl, ?_⟩
  intro h
  exact Bool.noConfusion (congrArg Prod.fst h)

end Ch15V11

#print axioms Ch15V11.stable_basis_excludes_cessation
#print axioms Ch15V11.cessation_without_withdrawal
#print axioms Ch15V11.noncommitment_not_current_absence
#print axioms Ch15V11.same_cessation_distinct_commitments
#print axioms Ch15V11.correction_without_world_cessation
#print axioms Ch15V11.same_reports_distinct_states
