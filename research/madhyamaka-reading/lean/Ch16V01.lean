namespace MMK161

def Link (src dst : Nat) : Prop := src = 0 ∧ dst = 1

theorem lineage_without_identity : Link 0 1 ∧ (0 : Nat) ≠ 1 :=
  ⟨⟨rfl, rfl⟩, fun h => Nat.noConfusion h⟩

theorem difference_without_lineage : (0 : Nat) ≠ 2 ∧ ¬ Link 0 2 :=
  ⟨fun h => Nat.noConfusion h, fun h => Nat.noConfusion (congrArg Nat.pred h.2)⟩

theorem same_carrier_not_derived {a b : Nat} (different : a ≠ b) :
    ¬ (Link a b ∧ a = b) := fun h => different h.2

theorem no_reverse_link : ¬ Link 1 0 := fun h => Nat.noConfusion h.1

def Certified (observed : Option Bool) (src dst : Nat) : Prop :=
  observed = some true ∧ Link src dst

theorem earlier_without_link : 0 < 2 ∧ ¬ Link 0 2 :=
  ⟨by decide, difference_without_lineage.2⟩

theorem missing_blocks_certificate_not_link :
    ¬ Certified none 0 1 ∧ Link 0 1 :=
  ⟨fun h => Bool.noConfusion (congrArg Option.isSome h.1), lineage_without_identity.1⟩

end MMK161

#print axioms MMK161.lineage_without_identity
#print axioms MMK161.difference_without_lineage
#print axioms MMK161.same_carrier_not_derived
#print axioms MMK161.no_reverse_link
#print axioms MMK161.earlier_without_link
#print axioms MMK161.missing_blocks_certificate_not_link
