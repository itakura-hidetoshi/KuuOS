import Std
theorem compose10 (A B C : Prop) (a : A) (b : A → B) (c : B → C) : C := by
  exact (c (b a))
#print axioms compose10
