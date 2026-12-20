/- MMK 22.4: a scoped synthetic model, not a proof of the verse. -/
namespace KuuMadhyamaka.Ch22V04

structure Frame where
  ownBasis : Bool
  material : Bool
  contrast : Bool
  strongOther : Bool
  fit : Bool

def Own (s : Frame) : Prop := s.ownBasis = true
def Available (s : Frame) : Prop := s.material = true
def OrdinaryContrast (s : Frame) : Prop := Available s ∧ s.contrast = true
def StrongOther (s : Frame) : Prop := s.strongOther = true
def Named (s : Frame) : Prop := Available s ∧ s.fit = true

def OtherRequiresOwn (s : Frame) : Prop := StrongOther s → Own s
def Covers (s : Frame) (claim : Prop) : Prop := claim → Own s ∨ StrongOther s

theorem no_other_if_anchored (s : Frame) (hb : OtherRequiresOwn s)
    (hn : ¬ Own s) : ¬ StrongOther s := fun h => hn (hb h)

theorem reject_only_with_coverage (s : Frame) (claim : Prop)
    (hc : Covers s claim) (hn : ¬ Own s) (ho : ¬ StrongOther s) : ¬ claim := by
  intro h
  cases hc h with
  | inl hOwn => exact hn hOwn
  | inr hOther => exact ho hOther

def ordinary : Frame := ⟨false, true, true, false, true⟩
def bridgeMissing : Frame := ⟨false, true, true, true, true⟩
def unfitted : Frame := ⟨false, true, true, false, false⟩
def unlinked : Frame := ⟨true, true, false, false, true⟩

theorem no_own_ordinary : ¬ Own ordinary := fun h => Bool.noConfusion h

theorem no_other_ordinary : ¬ StrongOther ordinary := fun h => Bool.noConfusion h

theorem material_and_contrast_survive :
    OrdinaryContrast ordinary ∧ ¬ Own ordinary ∧ ¬ StrongOther ordinary :=
  ⟨⟨rfl, rfl⟩, no_own_ordinary, no_other_ordinary⟩

theorem no_anchor_alone_does_not_block_other :
    ¬ Own bridgeMissing ∧ StrongOther bridgeMissing ∧ ¬ OtherRequiresOwn bridgeMissing := by
  have hn : ¬ Own bridgeMissing := fun h => Bool.noConfusion h
  exact ⟨hn, rfl, fun hb => hn (hb rfl)⟩

theorem conditional_name_survives_both_denials :
    Named ordinary ∧ ¬ Own ordinary ∧ ¬ StrongOther ordinary :=
  ⟨⟨rfl, rfl⟩, no_own_ordinary, no_other_ordinary⟩

theorem naming_not_covered : ¬ Covers ordinary (Named ordinary) := by
  intro hc
  exact reject_only_with_coverage ordinary (Named ordinary) hc
    no_own_ordinary no_other_ordinary conditional_name_survives_both_denials.1

theorem same_material_different_fit :
    ordinary.material = unfitted.material ∧ Named ordinary ∧ ¬ Named unfitted := by
  refine ⟨rfl, ⟨rfl, rfl⟩, ?_⟩
  intro h
  exact Bool.noConfusion h.2

theorem own_basis_alone_is_not_enough : Own unlinked ∧ ¬ StrongOther unlinked :=
  ⟨rfl, fun h => Bool.noConfusion h⟩

#print axioms no_other_if_anchored
#print axioms reject_only_with_coverage
#print axioms no_own_ordinary
#print axioms no_other_ordinary
#print axioms material_and_contrast_survive
#print axioms no_anchor_alone_does_not_block_other
#print axioms conditional_name_survives_both_denials
#print axioms naming_not_covered
#print axioms same_material_different_fit
#print axioms own_basis_alone_is_not_enough

end KuuMadhyamaka.Ch22V04
