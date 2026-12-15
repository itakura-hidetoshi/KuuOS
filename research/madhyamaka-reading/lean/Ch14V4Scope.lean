/- Synthetic model: scoped denial of a binary relation. -/
namespace Ch14V4Scope

def NoOn {X : Type} (S P : X × X → Prop) : Prop :=
  ∀ x, S x → ¬ P x

theorem narrow {X : Type} {S T P : X × X → Prop}
    (h : NoOn T P) (sub : ∀ x, S x → T x) : NoOn S P :=
  fun x hs => h x (sub x hs)

theorem extend_with_complement {X : Type} {S P : X × X → Prop}
    (inside : NoOn S P) (outside : NoOn (fun x => ¬ S x) P) :
    ∀ x, ¬ P x :=
  fun x hp => outside x (fun hs => inside x hs hp) hp

def Visible (p : Bool × Bool) : Prop := p.1 = false ∧ p.2 = false
def Boundary (p : Bool × Bool) : Prop := p.2 = true

theorem locally_absent_globally_possible :
    NoOn Visible Boundary ∧ Boundary (false, true) := by
  constructor
  · intro p h trueAtP
    have impossible : false = true := h.2.symm.trans trueAtP
    cases impossible
  · rfl

def IndependentDifference (_x _y : Bool) : Prop := False

theorem denial_not_identity :
    (∀ x y, ¬ IndependentDifference x y) ∧ false ≠ true := by
  refine ⟨(fun _ _ h => h), ?_⟩
  intro h
  cases h

#print axioms narrow
#print axioms extend_with_complement
#print axioms locally_absent_globally_possible
#print axioms denial_not_identity
end Ch14V4Scope
