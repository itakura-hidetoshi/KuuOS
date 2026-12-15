namespace Ch15V10

def FixedPresent (v : Bool → Bool) : Prop := ∀ t, v t = true

def Cut (v : Bool → Bool) (Link : Prop) : Prop :=
  v false = true ∧ v true = false ∧ ¬ Link

theorem fixed_present_excludes_cut (v : Bool → Bool) (Link : Prop)
    (hf : FixedPresent v) (hc : Cut v Link) : False :=
  Bool.noConfusion ((hf true).symm.trans hc.2.1)

theorem current_absence_without_prior_presence :
    ∃ v : Bool → Bool, v true = false ∧ ¬ Cut v False := by
  refine ⟨fun _ => false, rfl, ?_⟩
  intro hc
  exact Bool.noConfusion hc.1

theorem local_presence_without_fixity :
    ∃ v : Bool → Bool, v false = true ∧ ¬ FixedPresent v := by
  refine ⟨fun t => !t, rfl, ?_⟩
  intro hf
  exact Bool.noConfusion (hf true)

theorem cessation_with_continuity_not_cut :
    ∃ v : Bool → Bool, v false = true ∧ v true = false ∧ ¬ Cut v True := by
  exact ⟨fun t => !t, rfl, rfl, fun hc => hc.2.2 True.intro⟩

inductive LinkObservation where
  | unknown | confirmed | ruledOut

def HasCutEvidence (v : Bool → Bool) (obs : LinkObservation) : Prop :=
  v false = true ∧ v true = false ∧ obs = .ruledOut

theorem unknown_cannot_certify_cut (v : Bool → Bool) :
    ¬ HasCutEvidence v .unknown :=
  fun h => LinkObservation.noConfusion h.2.2

end Ch15V10

#print axioms Ch15V10.fixed_present_excludes_cut
#print axioms Ch15V10.current_absence_without_prior_presence
#print axioms Ch15V10.local_presence_without_fixity
#print axioms Ch15V10.cessation_with_continuity_not_cut
#print axioms Ch15V10.unknown_cannot_certify_cut
