/- Synthetic model: analogical transport of a negative judgment. -/
namespace Ch14V2Analogy

structure Triple (A : Type) where
  first : A
  second : A
  third : A

def remap {A B : Type} (f : A → B) (x : Triple A) : Triple B :=
  ⟨f x.first, f x.second, f x.third⟩

theorem absence_via_reflection {A B : Type} (f : A → B)
    (S : Triple A → Prop) (T : Triple B → Prop)
    (reflect : ∀ x, T (remap f x) → S x) {x : Triple A}
    (absent : ¬ S x) : ¬ T (remap f x) :=
  fun ht => absent (reflect x ht)

def exampleTriple : Triple Unit := ⟨(), (), ()⟩

theorem forward_only_counterexample :
    (∀ _x : Triple Unit, False → True) ∧
    (¬ (fun _ : Triple Unit => False) exampleTriple) ∧
    (fun _ : Triple Unit => True) (remap id exampleTriple) :=
  ⟨fun _ h => False.elim h, fun h => h, True.intro⟩

theorem outside_image_uncontrolled :
    (∀ x : Triple Unit, (remap (fun _ : Unit => false) x).first = true → False) ∧
    (⟨true, true, true⟩ : Triple Bool).first = true := by
  constructor
  · intro x h
    change false = true at h
    cases h
  · rfl

#print axioms absence_via_reflection
#print axioms forward_only_counterexample
#print axioms outside_image_uncontrolled
end Ch14V2Analogy
