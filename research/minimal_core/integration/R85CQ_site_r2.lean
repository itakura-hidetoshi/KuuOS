import R85CQ
import R85CPSite
open R85CI R85CL R85CM R85CN R85CO R85CP
namespace R85CQ
variable {X A Y I : Type} {R S : X → A → Y}
variable (p : Stage R I) (H : Sections p → Type)

inductive Chain (p : Stage R I) (H : Sections p → Type) :
    {T : X → A → Y} → (q : Stage T I) → (K : Sections q → Type) →
    (f : Sections p → Sections q) → (∀ x, H x → K (f x)) →
    (∀ x, Rep p H x → Rep q K (f x)) → Prop where
  | start : Chain p H p H id (fun _ z => z) (fun _ z => z)
  | step {T U : X → A → Y} {q : Stage T I} {r : Stage U I}
      {K : Sections q → Type} {L : Sections r → Type}
      {f : Sections p → Sections q} {a : ∀ x, H x → K (f x)}
      {b : ∀ x, Rep p H x → Rep q K (f x)}
      (h : Link q r) (inj : Function.Injective (ship q r h))
      (c : ∀ y, K y → L (ship q r h y)) (prev : Chain p H q K f a b) :
      Chain p H r L (ship q r h ∘ f) (fun x z => c _ (a x z))
        (fun x z => transport q r K L (ship q r h) c _ (b x z))

variable (q : Stage S I) (K : Sections q → Type)
variable {f : Sections p → Sections q} {a : ∀ x, H x → K (f x)}
variable {b : ∀ x, Rep p H x → Rep q K (f x)}

theorem chainLaw (e : Chain p H q K f a b) :
    Route p q f ∧ Function.Injective f ∧ ∀ x z, b x z = transport p q H K f a x z := by
  induction e with
  | start => exact ⟨Route.start,fun _ _ h => h,fun x z => (R85CO.identity p H x z).symm⟩
  | @step T U v w J L g u vmap h inj c _ ih =>
    refine ⟨Route.extend h ih.1,inj.comp ih.2.1,?_⟩
    intro x z
    exact (congrArg (transport v w J L (ship v w h) c (g x)) (ih.2.2 x z)).trans
      (horizontal p v w H J L g (ship v w h) u c x z)

theorem chainEmpty (e : Chain p H q K f a b) :
    ∃ h : Link p q, f = ship p q h ∧ ∀ x, IsEmpty (H x) →
      IsEmpty (Fill q (pushFace p q h (boundary p H)) (ship p q h x)) := by
  obtain ⟨path,inj,_⟩ := chainLaw p H q K e
  obtain ⟨h,eq⟩ := collapse p q path
  rw [eq] at inj
  exact ⟨h,eq,(universalEmpty p q h).mpr inj H⟩

theorem modification (u v : ∀ x, H x → H x)
    (m n : ∀ x, H x → H x) :
    (∀ x z, transport p p H H id m x (transport p p H H id u x z) =
      transport p p H H id v x (transport p p H H id n x z)) ↔
    ∀ x z, m x (u x z) = v x (n x z) :=
  R85CP.square p p H H H H id u v n m

theorem budget (ps : List (List A)) (small : ∀ l ∈ ps, l.length ≤ 4)
    (time : Fin ps.length → Fin (1032+32*65537)) (unique : Function.Injective time) :
    bill ps ≤ 5*(1032+32*65537) := by
  have h := Fintype.card_le_of_injective time unique
  simp only [Fintype.card_fin] at h
  exact (billBound ps 4 small).trans (Nat.mul_le_mul_left 5 h)

-- Integer upper envelopes in millionths. The caller supplies the one-step estimate.
def env (shock : Nat → Nat) (rounding : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => (21 * env shock rounding n + 21) / 22 + rounding + shock n

theorem envelope (d shock : Nat → Nat) (r : Nat) (init : d 0 = 0)
    (step : ∀ n, 22*d (n+1) ≤ 21*d n + 22*(r+shock n)) (n : Nat) :
    d n ≤ env shock r n := by
  induction n with
  | zero => exact Nat.le_of_eq init
  | succ n ih =>
    rw [env]
    have h := step n
    omega

theorem steady (r n : Nat) : env (fun _ => 0) r n ≤ 22*r := by
  induction n with
  | zero => exact Nat.zero_le _
  | succ n ih =>
    rw [env]
    omega

theorem margin (s t : Nat) (lo : s ≤ t+12100) (hi : t ≤ s+12100)
    (far : t < 583000 ∨ 617000 < t) :
    (600000 ≤ s ↔ 600000 ≤ t) := by omega

theorem splitChain (step : X → A → X) (out : X → Bool) (x y : X) (d : Nat)
    (agree : Agree step out d x y) (split : ¬ Agree step out (d+1) x y)
    (n : Nat) (le : n ≤ d) :
    ∃ u v, Agree step out n u v ∧ ¬ Agree step out (n+1) u v := by
  by_contra fail
  have closed (u v : X) (h : Agree step out n u v) : Agree step out (n+1) u v := by
    by_contra bad
    exact fail ⟨u,v,h,bad⟩
  have e := stabilizes step out n closed x y (fun w l => agree w (l.trans le))
  exact split (fun w _ => (stateIff step out x y).mp e w)

#print axioms chainLaw
#print axioms chainEmpty
#print axioms modification
#print axioms budget
#print axioms envelope
#print axioms steady
#print axioms margin
#print axioms splitChain
end R85CQ
