namespace MadhyamakaReading.Ch09V03

universe u

def Designated {A : Type u} (present basis : A → Prop) (a : A) : Prop :=
  present a ∧ basis a

theorem noBasisRulesOutDesignation {A : Type u} {present basis : A → Prop}
    {a : A} (missing : ¬ basis a) : ¬ Designated present basis a :=
  fun h => missing h.2

theorem presentWithoutDesignation :
    (fun _ : Unit => True) () ∧
      ¬ Designated (fun _ : Unit => True) (fun _ => False) () :=
  ⟨True.intro, noBasisRulesOutDesignation (fun h => h)⟩

theorem predictionRefutesExactHypothesis {hypothesis prediction : Prop}
    (entails : hypothesis → prediction) (refuted : ¬ prediction) : ¬ hypothesis :=
  fun h => refuted (entails h)

theorem noEvidenceDoesNotRefuteExistence :
    ¬ (¬ (∃ _ : Unit, False) → ¬ (∃ _ : Unit, True)) := by
  intro infer
  exact infer (fun h => h.elim (fun _ v => v)) ⟨(), True.intro⟩

theorem alternativeBasisSurvives :
    ¬ (fun _ : Unit => False) () ∧
      Designated (fun _ : Unit => True)
        (fun _ => False ∨ True) () :=
  ⟨fun h => h, True.intro, Or.inr True.intro⟩

theorem scopedRefutationLeavesOtherHypothesis :
    ¬ (True ∧ False) ∧ True :=
  ⟨predictionRefutesExactHypothesis (fun h => h.2) (fun h => h), True.intro⟩

#print axioms alternativeBasisSurvives
#print axioms scopedRefutationLeavesOtherHypothesis
#print axioms noBasisRulesOutDesignation
#print axioms presentWithoutDesignation
#print axioms predictionRefutesExactHypothesis
#print axioms noEvidenceDoesNotRefuteExistence

end MadhyamakaReading.Ch09V03
