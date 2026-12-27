import R85CP
import R85COSite
open R85CI R85CL R85CM R85CN R85CO
namespace R85CP
variable {X A Y I : Type} {R S T U : X → A → Y}
variable (p : Stage R I) (q : Stage S I) (r : Stage T I) (s : Stage U I)
variable (H : Sections p → Type) (K : Sections q → Type) (L : Sections r → Type)
variable (M : Sections s → Type)

theorem triple (f : Sections p → Sections q) (g : Sections q → Sections r)
    (h : Sections r → Sections s)
    (a : ∀ x, H x → K (f x)) (b : ∀ y, K y → L (g y)) (c : ∀ z, L z → M (h z))
    (x : Sections p) (z : Rep p H x) :
    transport r s L M h c _ (transport q r K L g b _ (transport p q H K f a x z)) =
    transport p s H M (h ∘ g ∘ f) (fun u v => c _ (b _ (a u v))) x z := by
  exact (congrArg (transport r s L M h c (g (f x))) (horizontal p q r H K L f g a b x z)).trans
    (horizontal p r s H L M (g ∘ f) h (fun u v => b _ (a u v)) c x z)

theorem square (H' : Sections p → Type) (K' : Sections q → Type)
    (f : Sections p → Sections q)
    (a : ∀ x, H x → K (f x)) (b : ∀ x, H' x → K' (f x))
    (u : ∀ x, H x → H' x) (v : ∀ y, K y → K' y) :
    (∀ x z, transport q q K K' id v (f x) (transport p q H K f a x z) =
      transport p q H' K' f b x (transport p p H H' id u x z)) ↔
      ∀ x z, v (f x) (a x z) = b x (u x z) := by
  constructor
  · intro e x z
    have d := e x (representation p H x z)
    simp only [natural,id_eq] at d
    exact (representation q K' (f x)).injective d
  · intro e x z
    obtain ⟨w,rfl⟩ := (representation p H x).surjective z
    simp only [natural,id_eq]
    exact congrArg (representation q K' (f x)) (e x w)

theorem tripleShip (f : Link p q) (g : Link q r) (h : Link r s) :
    ship r s h ∘ (ship q r g ∘ ship p q f) =
      ship p s (fun x y e => h x y (g x y (f x y e))) := by
  rw [dynamicComp,dynamicComp]

theorem obstruct (f : Link p q) (g : Link q r) (h : Link r s)
    (a : Function.Injective (ship p q f)) (b : Function.Injective (ship q r g))
    (c : Function.Injective (ship r s h)) (x : Sections p) (e : IsEmpty (H x)) :
    IsEmpty (Fill s (pushFace p s (fun i j d => h i j (g i j (f i j d))) (boundary p H))
      (ship p s (fun i j d => h i j (g i j (f i j d))) x)) := by
  have inj := c.comp (b.comp a)
  rw [tripleShip p q r s f g h] at inj
  exact (universalEmpty p s _).mpr inj H x e

theorem ticketBudget (ps : List (List A)) (m : Nat) (h : ∀ l ∈ ps, l.length ≤ m)
    (tickets : Finset Nat) (label : Fin ps.length → Nat)
    (distinct : Function.Injective label) (locality : ∀ i, label i ∈ tickets) :
    bill ps ≤ (m+1)*tickets.card := by
  have le := Fintype.card_le_of_injective (fun i => (⟨label i,locality i⟩ : ↥tickets))
    (fun i j e => distinct (congrArg Subtype.val e))
  simp only [Fintype.card_fin,Fintype.card_coe] at le
  exact (billBound ps m h).trans (Nat.mul_le_mul_left _ le)

theorem excludeDepth (step : X → A → X) (out : X → Bool) (x y : X)
    (agree : Agree step out 17 x y) (split : ¬ Agree step out 18 x y)
    (n : Nat) (le : n ≤ 17) :
    ¬ (∀ u v, Agree step out n u v → Agree step out (n+1) u v) := by
  intro closed
  have h := stabilizes step out n closed x y (fun w l => agree w (l.trans le))
  exact split (fun w _ => (stateIff step out x y).mp h w)

#print axioms triple
#print axioms square
#print axioms tripleShip
#print axioms obstruct
#print axioms ticketBudget
#print axioms excludeDepth
end R85CP
