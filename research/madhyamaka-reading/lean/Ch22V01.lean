namespace KuuOS.Madhyamaka.Ch22V01

inductive Mode where
  | identity | separate | inBearer | inBasis | possesses

structure Inquiry (Candidate : Type) where
  branch : Candidate → Mode → Prop
  designation : Candidate → Prop

def Covered {C : Type} (q : Inquiry C) (c : C) : Prop :=
  ∃ m, q.branch c m

theorem covered_refuted {C : Type} (q : Inquiry C) (c : C)
    (h : ∀ m, ¬ q.branch c m) : ¬ Covered q c := by
  intro w
  exact w.elim fun m hm => h m hm

theorem scoped_claim_refuted {C : Type} (q : Inquiry C) (c : C)
    (claim : Prop) (coverage : claim → Covered q c)
    (noId : ¬ q.branch c .identity) (noSep : ¬ q.branch c .separate)
    (noInBearer : ¬ q.branch c .inBearer) (noInBasis : ¬ q.branch c .inBasis)
    (noOwn : ¬ q.branch c .possesses) : ¬ claim := by
  intro hc
  apply covered_refuted q c _ (coverage hc)
  intro m
  cases m
  · exact noId
  · exact noSep
  · exact noInBearer
  · exact noInBasis
  · exact noOwn

def toy (basis : Bool) : Inquiry Bool :=
  ⟨fun _ _ => False, fun x => x = true ∧ basis = true⟩

theorem designation_survives : (toy true).designation true ∧ ¬ Covered (toy true) true :=
  ⟨⟨rfl, rfl⟩, covered_refuted (toy true) true fun _ h => h⟩

theorem designation_fails_without_basis : ¬ (toy false).designation true :=
  fun h => Bool.noConfusion h.2

theorem no_observed_mode_does_not_refute_candidate :
    (∀ _ : Mode, ¬ False) ∧ Covered (⟨fun _ _ => True, fun _ => False⟩ : Inquiry Unit) () :=
  ⟨fun _ h => h, ⟨.identity, True.intro⟩⟩

def included (x y : Bool) : Prop := x = false ∧ y = true

theorem inclusion_directed : included false true ∧ ¬ included true false :=
  ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

def owns (x y : Bool) : Prop := x = true ∧ y = false

theorem possession_distinct :
    (owns true false ∧ ¬ included true false) ∧
    (included false true ∧ ¬ owns false true) :=
  ⟨⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩,
   ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩⟩

def restsOn (bearer basis : Bool) : Prop := bearer = true ∧ basis = false

theorem nonidentical_yet_dependent :
    true ≠ false ∧ restsOn true false :=
  ⟨fun h => Bool.noConfusion h, ⟨rfl, rfl⟩⟩

theorem two_branches_cover_only_with_bridges (q : Mode → Prop)
    (b₁ : q .inBearer → q .separate) (b₂ : q .inBasis → q .separate)
    (b₃ : q .possesses → q .identity ∨ q .separate)
    (m : Mode) (h : q m) : q .identity ∨ q .separate := by
  cases m
  · exact Or.inl h
  · exact Or.inr h
  · exact Or.inr (b₁ h)
  · exact Or.inr (b₂ h)
  · exact b₃ h

#print axioms covered_refuted
#print axioms scoped_claim_refuted
#print axioms designation_survives
#print axioms designation_fails_without_basis
#print axioms no_observed_mode_does_not_refute_candidate
#print axioms inclusion_directed
#print axioms possession_distinct
#print axioms nonidentical_yet_dependent
#print axioms two_branches_cover_only_with_bridges

end KuuOS.Madhyamaka.Ch22V01
