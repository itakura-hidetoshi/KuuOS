namespace Ch13V4V5ContextChange

def Changes {S : Type} {P : Type} (trace : Bool → S) (aspect : S → P) : Prop :=
  aspect (trace false) ≠ aspect (trace true)

theorem incompatible_aspect_change {S P : Type}
    (trace : Bool → S) (aspect : S → P)
    (fixed : aspect (trace false) = aspect (trace true)) :
    ¬ Changes trace aspect :=
  fun h => h fixed

theorem invariant_label_with_changing_aspect :
    (fun _ : Bool => ()) false = (fun _ : Bool => ()) true ∧
    Changes (fun t : Bool => t) (fun t : Bool => t) :=
  ⟨rfl, Bool.noConfusion⟩

structure ReadingModel where
  readings : Bool × Bool
  linkFlag : Bool

theorem equal_readings_allow_distinct_link_flags :
    ∃ a b : ReadingModel, a.readings = b.readings ∧ a.linkFlag ≠ b.linkFlag :=
  ⟨⟨(false, true), true⟩, ⟨(false, true), false⟩, rfl, Bool.noConfusion⟩

def supportedReadout (_time : Bool) (support : Bool) : Bool := support

theorem time_invariance_allows_support_dependence :
    (∀ support, supportedReadout false support = supportedReadout true support) ∧
    supportedReadout false false ≠ supportedReadout false true :=
  ⟨(fun _ => rfl), Bool.noConfusion⟩

#print axioms time_invariance_allows_support_dependence
#print axioms incompatible_aspect_change
#print axioms invariant_label_with_changing_aspect
#print axioms equal_readings_allow_distinct_link_flags

end Ch13V4V5ContextChange
