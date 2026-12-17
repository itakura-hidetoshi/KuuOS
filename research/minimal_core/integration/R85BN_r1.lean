import R85BM
namespace R85BN
open R85BF
variable {X A Y : Type} (T : A → X → X) (O : X → Y) (E : X → X)

def Stable := ∀ a x, E (T a (E x)) = E (T a x)

theorem fromReset (h : ∀ a x, T a (E x) = T a x) : Stable T E := by
  intro a x
  exact congrArg E (h a x)

theorem nextKernel (s : Stable T E) (a : A) (x y : X) (e : E x = E y) :
    E (T a x) = E (T a y) := by
  rw [← s a x, ← s a y, e]

theorem kernel (o : ∀ x, O (E x) = O x) (s : Stable T E)
    (x y : X) (e : E x = E y) : (Beh T O).r x y := by
  let S : Setoid X := ⟨fun u v => E u = E v,
    ⟨fun _ => rfl, fun h => Eq.symm h, fun h k => Eq.trans h k⟩⟩
  refine greatest T O S ?_ ?_ x y e
  · intro u v h
    exact (o u).symm.trans ((congrArg O (show E u = E v from h)).trans (o v))
  · exact fun a u v h => nextKernel T E s a u v h

theorem adaptive (o : ∀ x, O (E x) = O x) (s : Stable T E)
    (idem : ∀ x, E (E x) = E x) (x : X) (p : Test A Y) :
    trace T O (E x) p = trace T O x p :=
  feedback T O _ _ (kernel T O E o s _ _ (idem x)) p

theorem repeated (o : ∀ x, O (E x) = O x) (s : Stable T E)
    (x : X) (p : Test A Y) :
    trace (fun a u => E (T a u)) O (E x) p = trace T O x p := by
  induction p generalizing x with
  | stop => simp only [trace, o]
  | ask f k ih =>
    simp only [trace, o, show ∀ a u, E (T a (E u)) = E (T a u) from s]
    exact congrArg (List.cons (O x)) (ih (O x) (T (f (O x)) x))

theorem obstruction (a : A) (x : X) (bad : O (T a (E x)) ≠ O (T a x)) :
    ¬ (∀ p : Test A Y, trace T O (E x) p = trace T O x p) := by
  intro h
  exact bad (((adaptiveIff T O (E x) x).mpr h) [a] trivial)

end R85BN
#print axioms R85BN.fromReset
#print axioms R85BN.nextKernel
#print axioms R85BN.kernel
#print axioms R85BN.adaptive
#print axioms R85BN.repeated
#print axioms R85BN.obstruction
