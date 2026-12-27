import R85BG

namespace R85BH
open R85BF
variable {X S V M D A Y : Type}
def Safe (s : X → S) (t : X → V) (m : X → M) : Prop :=
  R85AX.Identifies (fun x => (s x, m x)) t

abbrev Fiber (s : X → S) (t : X → V) (b : S) :=
  {v : V // ∃ x, s x = b ∧ t x = v}

def item (s : X → S) (t : X → V) (x : X) : Fiber s t (s x) :=
  ⟨t x, x, rfl, rfl⟩

theorem realized (s : X → S) (t : X → V) (m : X → M) :
    Safe s t m ↔ ∃ f : R85AX.Realized (fun x => (s x, m x)) → V,
      ∀ x, f (R85AX.record (fun z => (s z, m z)) x) = t x :=
  R85AX.realizedFactor _ _

theorem minimum (s : X → S) (t : X → V) :
    (∃ m : X → M, Safe s t m) ↔
    ∀ b, ∃ enc : Fiber s t b → M, ∀ u v, enc u = enc v → u = v := by
  constructor
  · rintro ⟨m,h⟩ b
    let rep := fun u : Fiber s t b => Classical.choose u.property
    have spec : ∀ u : Fiber s t b, s (rep u) = b ∧ t (rep u) = u.val :=
      fun u => Classical.choose_spec u.property
    refine ⟨fun u => m (rep u), ?_⟩
    intro u v e
    apply Subtype.ext
    exact (spec u).2.symm.trans ((h (rep u) (rep v)
      (Prod.ext ((spec u).1.trans (spec v).1.symm) e)).trans (spec v).2)
  · intro h
    let enc := fun b => Classical.choose (h b)
    have inj : ∀ b, ∀ u v, enc b u = enc b v → u = v :=
      fun b => Classical.choose_spec (h b)
    have aux : ∀ b c, b = c → ∀ (u : Fiber s t b) (v : Fiber s t c),
        enc b u = enc c v → u.val = v.val := by
      intro b c e
      subst c
      intro u v k
      exact congrArg Subtype.val (inj b u v k)
    refine ⟨fun x => enc (s x) (item s t x), ?_⟩
    intro x y e
    exact aux (s x) (s y) (congrArg Prod.fst e) (item s t x) (item s t y)
      (congrArg Prod.snd e)

theorem moreSide (s : X → S) (d : X → D) (t : X → V) (m : X → M)
    (f : ∀ x y, d x = d y → s x = s y) (h : Safe s t m) : Safe d t m := by
  intro x y e
  have left : d x = d y := congrArg (fun p : D × M => p.1) e
  have right : m x = m y := congrArg (fun p : D × M => p.2) e
  exact h x y (Prod.ext (f x y left) right)

theorem blind (s : X → S) (d : X → D) (t : X → V) (x y : X)
    (a : s x = s y) (b : d x = d y) (n : t x ≠ t y) :
    ¬ ∃ f : D → M, Safe s t (fun z => f (d z)) := by
  rintro ⟨f,h⟩
  exact n (h x y (Prod.ext a (congrArg f b)))

variable (T : A → X → X) (O : X → Y)
theorem adaptive (s : X → S) (m : X → M) :
    Safe s (Quotient.mk (Beh T O)) m ↔
    ∀ x y, (s x,m x) = (s y,m y) → ∀ p, trace T O x p = trace T O y p := by
  constructor
  · intro h x y e
    exact (adaptiveIff T O x y).mp (Quotient.exact (h x y e))
  · intro h x y e
    exact Quotient.sound ((adaptiveIff T O x y).mpr (h x y e))

theorem counterfactual (s : X → S) (m : X → M) :
    Safe s (Quotient.mk (Beh T O)) m ↔
    ∃ f : R85AX.Realized (fun x => (s x,m x)) → {_w : List A // True} → Y,
      ∀ x, f (R85AX.record (fun z => (s z,m z)) x) =
        R85BE.profile (out T O) (fun _ => True) x :=
  (adaptive T O s m).trans (memory T O (fun x => (s x,m x)))

end R85BH
#print axioms R85BH.realized
#print axioms R85BH.minimum
#print axioms R85BH.moreSide
#print axioms R85BH.blind
#print axioms R85BH.adaptive
#print axioms R85BH.counterfactual
