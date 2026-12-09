/- MMK 3.2: synthetic relations, not a theorem about sight or emptiness. -/
set_option autoImplicit false
set_option warningAsError true

namespace Madhyamaka.Ch03V02

inductive Node where
  | eye | color | image | second

inductive Edge : Node → Node → Prop where
  | firstColor : Edge .eye .color
  | firstImage : Edge .eye .image
  | secondEye : Edge .second .eye

theorem other_without_self : (∃ b, Edge .eye b) ∧ ¬ Edge .eye .eye := by
  refine ⟨⟨.color, Edge.firstColor⟩, ?_⟩
  intro h
  cases h

theorem proxy_and_second_do_not_restore_self :
    Edge .eye .image ∧ Edge .second .eye ∧ ¬ Edge .eye .eye :=
  ⟨Edge.firstImage, Edge.secondEye, other_without_self.2⟩

def Uniform {O T : Type} (R : O → T → Prop)
    (Eligible : O → T → Prop) (o : O) : Prop :=
  (∃ t, R o t) → ∀ t, Eligible o t → R o t

theorem conditional_reductio {O T : Type} {R : O → T → Prop}
    {Eligible : O → T → Prop} {o : O} {s : T}
    (hs : Eligible o s) (hu : Uniform R Eligible o) (hn : ¬ R o s) :
    ¬ ∃ t, R o t := by
  intro ht
  exact hn (hu ht s hs)

def EligibleColor (_ : Node) (t : Node) : Prop := t = .color

theorem uniform_on_color_without_self_eligibility :
    Uniform Edge EligibleColor .eye ∧ ¬ EligibleColor .eye .eye := by
  constructor
  · intro _ t ht
    change t = .color at ht
    subst t
    exact Edge.firstColor
  · intro h
    change Node.eye = Node.color at h
    cases h

theorem self_eligible_without_uniformity :
    True ∧ ¬ Uniform Edge (fun _ _ => True) .eye := by
  refine ⟨True.intro, ?_⟩
  intro hu
  exact other_without_self.2 (hu other_without_self.1 .eye True.intro)

inductive Observer where | camera
inductive Target where | pattern | reflectedImage

inductive ImageSeen : Observer → Target → Prop where
  | outward : ImageSeen .camera .pattern

theorem distinct_domains_allow_outward : ∃ t, ImageSeen .camera t :=
  ⟨.pattern, ImageSeen.outward⟩
-- ImageSeen .camera .camera is not a statement here. A map Observer → Target
-- could identify a representation, but that is separate model data.

#print axioms other_without_self
#print axioms proxy_and_second_do_not_restore_self
#print axioms conditional_reductio
#print axioms uniform_on_color_without_self_eligibility
#print axioms self_eligible_without_uniformity
#print axioms distinct_domains_allow_outward
#eval "EOF Ch03V02"

end Madhyamaka.Ch03V02
