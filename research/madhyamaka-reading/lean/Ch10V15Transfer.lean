/- Synthetic model for MMK 10.15. Not a formalization of the verse. -/
namespace Ch10V15Transfer

inductive Branch where
  | identity | separate | possession | inSubject | inSupport

universe u v
variable {S : Branch → Type u} {T : Branch → Type v}

-- On each covered branch, a target witness can be read as a source witness.
def CoveredBridge (C : Branch → Prop) (S : Branch → Type u)
    (T : Branch → Type v) := ∀ b, C b → T b → S b

theorem coveredRefutation {C : Branch → Prop} (f : CoveredBridge C S T)
    (refute : ∀ b, S b → False) : ∀ b, C b → T b → False :=
  fun b hb t => refute b (f b hb t)

theorem allRefutation {C : Branch → Prop} (f : CoveredBridge C S T)
    (refute : ∀ b, S b → False) (cover : ∀ b, C b) : ∀ b, T b → False :=
  fun b => coveredRefutation f refute b (cover b)

def Partial : Branch → Prop
  | .inSupport => False
  | _ => True

def Target : Branch → Type
  | .inSupport => Unit
  | _ => Empty

theorem partialCanLeaveWitness :
    (∀ _ : Branch, Empty → False) ∧
    Nonempty (CoveredBridge Partial (fun _ => Empty) Target) ∧
    Nonempty (Target .inSupport) := by
  refine ⟨(fun _ e => Empty.elim e), ⟨?_⟩, ⟨()⟩⟩
  intro b hb t
  cases b with
  | identity => exact t
  | separate => exact t
  | possession => exact t
  | inSubject => exact t
  | inSupport => exact False.elim hb

theorem partialCannotExtend :
    ¬ Nonempty (CoveredBridge (fun _ => True) (fun _ => Empty) Target) :=
  fun h => Nonempty.elim h (fun f => Empty.elim (f .inSupport True.intro ()))

#print axioms coveredRefutation
#print axioms allRefutation
#print axioms partialCanLeaveWitness
#print axioms partialCannotExtend

end Ch10V15Transfer
