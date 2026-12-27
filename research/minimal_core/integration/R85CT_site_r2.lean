import R85CT
import R85CSSite
open R85CI R85CL R85CM R85CN R85CO R85CP
namespace R85CT
variable {X A Y I : Type} {R S T : X → A → Y}
variable (p : Stage R I) (q : Stage S I) (r : Stage T I)

theorem noGoDescent (h : Link p q) (H : Sections p → Type) :
    (∃ detect : Sections q → Prop, ∀ x, detect (ship p q h x) = IsEmpty (H x)) ↔
    ∀ x, IsEmpty (H x) → IsEmpty (Fill q (pushFace p q h (boundary p H)) (ship p q h x)) := by
  rw [R85CR.supportCriterion p q H h]
  rw [descends (ship p q h) (fun x => IsEmpty (H x)) False]
  exact ⟨fun k x y e => Iff.of_eq (k x y e), fun k x y e => propext (k x y e)⟩

theorem noGoRoute (h : Link p q) (k : Link q r) (H : Sections p → Type)
    (x y : Sections p) (same : ship p q h x = ship p q h y)
    (empty : IsEmpty (H x)) (filled : H y) :
    ¬ ∃ test : Sections r → Prop, ∀ t, test (ship q r k (ship p q h t)) = IsEmpty (H t) := by
  refine noGo (ship p q h) (fun t => IsEmpty (H t)) x y same ?_ (ship q r k)
  intro e
  exact (Eq.mp e empty).false filled

theorem evidenceLoss (H : Sections p → Type) (K : Sections q → Type)
    (f : Sections p → Sections q) (a : ∀ x, H x → K (f x))
    (x : Sections p) (s t : H x) (different : s ≠ t) (same : a x s = a x t)
    {Z : Type} (g : Rep q K (f x) → Z) :
    ¬ ∃ d : Z → H x, ∀ u, d (g (transport p q H K f a x (representation p H x u))) = u := by
  simp only [R85CO.natural]
  exact noInverse (a x) s t same different (fun u => g (representation q K (f x) u))

-- Four pointwise squares on a three-by-three grid of dependent fibres.
variable (H₀ H₁ H₂ : Sections p → Type) (K₀ K₁ K₂ : Sections q → Type)
  (L₀ L₁ L₂ : Sections r → Type)
theorem interchange (f : Sections p → Sections q) (g : Sections q → Sections r)
    (a₀ : ∀ x, H₀ x → K₀ (f x)) (a₁ : ∀ x, H₁ x → K₁ (f x)) (a₂ : ∀ x, H₂ x → K₂ (f x))
    (b₀ : ∀ y, K₀ y → L₀ (g y)) (b₁ : ∀ y, K₁ y → L₁ (g y)) (b₂ : ∀ y, K₂ y → L₂ (g y))
    (u : ∀ x, H₀ x → H₁ x) (u' : ∀ x, H₁ x → H₂ x)
    (v : ∀ y, K₀ y → K₁ y) (v' : ∀ y, K₁ y → K₂ y)
    (w : ∀ z, L₀ z → L₁ z) (w' : ∀ z, L₁ z → L₂ z)
    (nw : ∀ x t, v (f x) (a₀ x t) = a₁ x (u x t))
    (ne : ∀ y t, w (g y) (b₀ y t) = b₁ y (v y t))
    (sw : ∀ x t, v' (f x) (a₁ x t) = a₂ x (u' x t))
    (se : ∀ y t, w' (g y) (b₁ y t) = b₂ y (v' y t))
    (x : Sections p) (z : Rep p H₀ x) :
    transport r r L₁ L₂ id w' (g (f x)) (transport r r L₀ L₁ id w (g (f x))
      (transport p r H₀ L₀ (g ∘ f) (fun i j => b₀ _ (a₀ i j)) x z)) =
    transport p r H₂ L₂ (g ∘ f) (fun i j => b₂ _ (a₂ i j)) x
      (transport p p H₁ H₂ id u' x (transport p p H₀ H₁ id u x z)) := by
  rw [R85CS.collapseSquare p q r H₀ H₁ K₀ K₁ L₀ L₁ f g a₀ a₁ b₀ b₁ u v w nw ne]
  exact R85CS.collapseSquare p q r H₁ H₂ K₁ K₂ L₁ L₂ f g a₁ a₂ b₁ b₂ u' v' w' sw se x _

theorem predecessor (step : X → A → X) (out : X → Bool)
    (x y : X) (d : Nat) (b : A)
    (root : out x = out y)
    (all : ∀ a, Agree step out d (step x a) (step y a))
    (split : ¬ Agree step out (d+1) (step x b) (step y b)) :
    Agree step out (d+1) x y ∧ ¬ Agree step out (d+2) x y := by
  constructor
  · intro w h
    cases w with
    | nil => exact root
    | cons a w => exact all a w (Nat.le_of_succ_le_succ h)
  · intro h
    exact split (fun w e => h (b::w) (Nat.succ_le_succ e))

theorem spread (x y z t : ℝ) (hx : 0 < x) (hy : 0 < y) (hz : 0 < z) (ht : 0 < t)
    (bx : x ≤ 1) (bt : t ≤ 1) (xy : y ≤ x) (zt : z ≤ t) :
    (Real.log (21*x+1)-Real.log (21*y+1)) - (Real.log (21*z+1)-Real.log (21*t+1)) ≤
     21/22*((Real.log x-Real.log y)-(Real.log z-Real.log t)) := by
  linarith [R85CS.logMix x y hx hy bx xy,R85CS.logMix t z ht hz bt zt]

noncomputable def term (x : ℝ) := -x * Real.log x
noncomputable def err (x y : ℝ) := -(x-y)*(Real.log y+1)+(x-y)^2/y
noncomputable def binary (x : ℝ) := term x + term (1-x)

theorem binaryError (x y : ℝ) (hx : 0 < x) (hy : 0 < y) (xx : x < 1) (yy : y < 1) :
    binary x - binary y ≤ err x y + err (1-x) (1-y) := by
  unfold binary term err
  linarith [R85CR.entropyTerm x y hx hy,
    R85CR.entropyTerm (1-x) (1-y) (by linarith) (by linarith)]

theorem shockEnvelope (D B U : Nat → ℝ) (miss : Nat → ℝ)
    (mix : ∀ n, B n ≤ 21/22*(D n+miss n))
    (u : ∀ n, 24 < U n)
    (rounding : ∀ n, D (n+1) ≤ B n+(Real.log (U n+24)-Real.log (U n-24))) (n : Nat) :
    D n ≤ R85CS.envelope (fun i => 21/22*miss i+48/(U i-24)) (D 0) n := by
  apply R85CS.closedLoop
  intro i
  linarith [mix i,rounding i,R85CR.rounding (U i) (u i)]
#print axioms noGoDescent
#print axioms noGoRoute
#print axioms evidenceLoss
#print axioms interchange
#print axioms predecessor
#print axioms spread
#print axioms binaryError
#print axioms shockEnvelope
end R85CT
