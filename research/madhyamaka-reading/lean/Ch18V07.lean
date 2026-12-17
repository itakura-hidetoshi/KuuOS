namespace MMK18V07

structure TokenCase where
  heard : Prop
  reifiesObject : Prop
  evidence : Prop
  repeatsOthers : Prop
  fact : Prop

def warranted (x : TokenCase) : Prop := x.heard ∧ x.evidence

theorem hearing_does_not_force_reification :
    ∃ x : TokenCase, x.heard ∧ ¬ x.reifiesObject :=
  ⟨⟨True, False, True, False, True⟩, True.intro, id⟩

structure Report where
  wording : Nat
  target : Nat
  route : Nat
  caseData : TokenCase

def Report.claim (r : Report) : Prop := r.caseData.fact

theorem same_wording_and_true_claim_allow_different_warrant :
    ∃ a b : Report, a.wording = b.wording ∧ a.target = b.target ∧ a.claim = b.claim ∧ a.claim ∧
      a.route ≠ b.route ∧ warranted a.caseData ∧ ¬ warranted b.caseData :=
  ⟨⟨1, 7, 0, ⟨True, False, True, False, True⟩⟩,
   ⟨1, 7, 1, ⟨True, False, False, True, True⟩⟩,
   rfl, rfl, rfl, True.intro, Nat.noConfusion, ⟨True.intro, True.intro⟩, fun h => h.2⟩

theorem matched_wording_need_not_match_claim :
    ∃ a b : Report, a.wording = b.wording ∧ a.claim ∧ ¬ b.claim :=
  ⟨⟨1, 7, 0, ⟨True, False, True, False, True⟩⟩,
   ⟨1, 7, 0, ⟨True, False, True, False, False⟩⟩, rfl, True.intro, id⟩

theorem evidence_flag_does_not_certify_truth :
    ∃ x : TokenCase, warranted x ∧ ¬ x.fact :=
  ⟨⟨True, False, True, False, False⟩, ⟨True.intro, True.intro⟩, id⟩

theorem warrant_requires_more_than_hearing (x : TokenCase)
    (missing : ¬ x.evidence) : ¬ warranted x :=
  fun h => missing h.2

theorem repeated_need_not_mean_false :
    ∃ x : TokenCase, x.repeatsOthers ∧ x.fact :=
  ⟨⟨True, False, False, True, True⟩, True.intro, True.intro⟩

theorem analogous_property_does_not_imply_identity :
    ∃ mark : Nat → Prop, ∃ a b : Nat, mark a ∧ mark b ∧ a ≠ b :=
  ⟨fun _ => True, 0, 1, True.intro, True.intro, Nat.noConfusion⟩

structure Communication where
  produced : Prop
  received : Prop

theorem production_need_not_be_received :
    ∃ c : Communication, c.produced ∧ ¬ c.received :=
  ⟨⟨True, False⟩, True.intro, id⟩

theorem truth_under_local_evidence_soundness (x : TokenCase)
    (w : warranted x) (sound : x.evidence → x.fact) : x.fact :=
  sound w.2

theorem relayed_claim_can_have_evidence :
    ∃ x : TokenCase, x.repeatsOthers ∧ warranted x ∧ x.fact :=
  ⟨⟨True, False, True, True, True⟩, True.intro, ⟨True.intro, True.intro⟩, True.intro⟩

#print axioms relayed_claim_can_have_evidence
#print axioms production_need_not_be_received
#print axioms truth_under_local_evidence_soundness
#print axioms hearing_does_not_force_reification
#print axioms same_wording_and_true_claim_allow_different_warrant
#print axioms matched_wording_need_not_match_claim
#print axioms evidence_flag_does_not_certify_truth
#print axioms warrant_requires_more_than_hearing
#print axioms repeated_need_not_mean_false
#print axioms analogous_property_does_not_imply_identity
end MMK18V07
