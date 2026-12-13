/- Synthetic scope model; not a formalization of MMK 10.16. -/
namespace Ch10V16ContextLabels

universe u v
variable {C : Type u} {X : Type v}

def Agrees (f : C → X → Bool) : Prop := ∀ c d x, f c x = f d x

def Descends (f : C → X → Bool) : Prop :=
  ∃ global : X → Bool, ∀ c x, global x = f c x

theorem descentIffAgreement (c0 : C) (f : C → X → Bool) :
    Descends f ↔ Agrees f := by
  constructor
  · intro h c d x
    obtain ⟨g, hg⟩ := h
    exact (hg c x).symm.trans (hg d x)
  · intro h
    exact ⟨f c0, fun c x => h c0 c x⟩

theorem incompatibleLocalValues (f : C → X → Bool) (c d : C) (x : X)
    (h : f c x ≠ f d x) : ¬ Descends f :=
  fun hd => h ((descentIffAgreement c f).mp hd c d x)

def split (c : Bool) (_ : Unit) : Bool := c

theorem splitHasLocalLabels : ∀ c : Bool, ∃ label : Bool, label = split c () :=
  fun c => ⟨c, rfl⟩

theorem splitHasNoSharedLabel : ¬ Descends split :=
  incompatibleLocalValues split false true () Bool.noConfusion

theorem contextualFamilyCanAgree : Descends (fun (_ : Bool) (x : Bool) => x) :=
  ⟨fun x => x, fun _ _ => rfl⟩

#print axioms descentIffAgreement
#print axioms incompatibleLocalValues
#print axioms splitHasLocalLabels
#print axioms splitHasNoSharedLabel
#print axioms contextualFamilyCanAgree

end Ch10V16ContextLabels
