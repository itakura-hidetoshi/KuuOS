import R85BK
namespace R85BL
open R85BC

variable {N I X : Type} (grant : N → Option N)

def Sleep (x : N) := grant x = none ∧ ∃ p, grant p = some x

theorem awake (x p : N) (h : grant p = some x) : ¬ Sleep grant p := by
  intro t
  have e := t.1
  rw [h] at e
  cases e

theorem exclusive (x y p : N) (a : grant p = some x) (b : grant p = some y) :
    x = y := Option.some.inj (a.symm.trans b)

abbrev Client := {x : N // Sleep grant x}

theorem reserved (ok : N → N → Prop)
    (valid : ∀ p x, grant p = some x → ok x p) :
    ∃ f : Client grant → N,
      (∀ x, ok x.val (f x) ∧ ¬ Sleep grant (f x)) ∧
      (∀ x y, f x = f y → x = y) := by
  let f := fun x : Client grant => Classical.choose x.property.2
  have h : ∀ x : Client grant, grant (f x) = some x.val :=
    fun x => Classical.choose_spec x.property.2
  refine ⟨f, fun x => ⟨valid _ _ (h x), awake grant _ _ (h x)⟩, ?_⟩
  intro x y e
  apply Subtype.ext
  exact exclusive grant _ _ (f y) (by rw [← e]; exact h x) (h y)

theorem localPlan (U : I → X → Prop) (s : I → X → N)
    (cover : ∀ x, ∃ i, U i x) (agree : Agrees U s)
    (owner : X → N) (inj : ∀ x y, owner x = owner y → x = y)
    (ack : ∀ i x, U i x → grant (s i x) = some (owner x)) :
    ∃ g, Restricts U s g ∧ (∀ x, ¬ Sleep grant (g x)) ∧
      (∀ x y, g x = g y → x = y) := by
  have cap : Exclusive U s := by
    intro i j x y a b e
    exact inj x y (exclusive grant _ _ (s j y) (by rw [← e]; exact ack i x a) (ack j y b))
  exact (protectedPlan U s cover (fun _ p => ¬ Sleep grant p)
    (fun i x h => awake grant _ _ (ack i x h))).mp ⟨agree,cap⟩

def covered (up : Bool → Prop) (x : Bool) := up (!x)

theorem mutualSleep :
    (∀ x : Bool, covered (fun p => p ≠ x) x) ∧
    ¬ (∀ x : Bool, covered (fun _ => False) x) := by
  constructor
  · intro x
    cases x <;> unfold covered <;> decide
  · exact fun h => h true

theorem remote {V A Q M : Type} (step : V → A → Q → Q)
    (enc : V → A → Q → M) (peer scan : V → A → Q → M → Q)
    (h : ∀ v a q, peer v a (step v a q) (enc v a q) = q)
    (s : ∀ v a q, scan v a (step v a q) (enc v a q) = q)
    (v : V) (ready : Bool) (a : A) (q : Q) :
    R85BK.choose peer scan (v,ready) a (step v a q) (enc v a q) = q :=
  R85BK.switchExact step enc peer scan h s (v,ready) a q

end R85BL
#print axioms R85BL.awake
#print axioms R85BL.exclusive
#print axioms R85BL.reserved
#print axioms R85BL.localPlan
#print axioms R85BL.mutualSleep
#print axioms R85BL.remote
