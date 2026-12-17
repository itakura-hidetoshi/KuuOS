import R85BN
namespace R85BO
open R85BF
variable {X Z A Y N : Type} (T : A → X → X) (U : A → Z → Z)
  (O : X → Y) (P : Z → Y) (R : X → Z → Prop)

theorem transfer (obs : ∀ x z, R x z → O x = P z)
    (step : ∀ a x z, R x z → R (T a x) (U a z))
    (x : X) (z : Z) (e : R x z) (p : Test A Y) :
    trace T O x p = trace U P z p := by
  induction p generalizing x z with
  | stop => simp only [trace, obs x z e]
  | ask f k ih =>
    simp only [trace, obs x z e]
    exact congrArg (List.cons (P z)) (ih (P z) _ _ (step (f (P z)) x z e))

theorem characterization (x : X) (z : Z) :
    (∀ p : Test A Y, trace T O x p = trace U P z p) ↔
    ∃ S : X → Z → Prop, S x z ∧ (∀ u v, S u v → O u = P v) ∧
      (∀ a u v, S u v → S (T a u) (U a v)) := by
  constructor
  · intro h
    let S := fun u v => ∀ p : Test A Y, trace T O u p = trace U P v p
    refine ⟨S,h,?_,?_⟩
    · intro u v e
      have b := e .stop
      simp only [trace] at b
      exact (List.cons.inj b).1
    · intro a u v e p
      have b := e (.ask (fun _ => a) (fun _ => p))
      simp only [trace] at b
      exact (List.cons.inj b).2
  · rintro ⟨S,e,o,s⟩
    exact transfer T U O P S o s x z e

theorem immediate (x : X) (z : Z) (a : A) (bad : O (T a x) ≠ P (U a z)) :
    ¬ ∀ p : Test A Y, trace T O x p = trace U P z p := by
  intro h
  obtain ⟨S,e,o,s⟩ := (characterization T U O P x z).mp h
  exact bad (o _ _ (s a x z e))

def Fits (waits : N → Prop) := ∃ spare : Option N, ∀ x, waits x → spare = some x

theorem single (grant : N → Option N) (demand : N → Prop) (p : N) :
    Fits (fun x => demand x ∧ grant p = some x) :=
  ⟨grant p, fun _ h => h.2⟩

theorem overflow (w : N → Prop) (x y : N) (a : w x) (b : w y) (ne : x ≠ y) :
    ¬ Fits w := by
  rintro ⟨slot,h⟩
  exact ne (Option.some.inj ((h x a).symm.trans (h y b)))

theorem twoLosses (g : N → Option N) (p q x y : N)
    (a : g p = some x) (b : g q = some y) (ne : x ≠ y) :
    ¬ Fits (fun i => g p = some i ∨ g q = some i) :=
  overflow _ x y (Or.inl a) (Or.inr b) ne

end R85BO
#print axioms R85BO.transfer
#print axioms R85BO.characterization
#print axioms R85BO.immediate
#print axioms R85BO.single
#print axioms R85BO.overflow
#print axioms R85BO.twoLosses
