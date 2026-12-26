import R85CS
import R85CRSite
open R85CI R85CL R85CM R85CN R85CO R85CP
namespace R85CS
variable {X A Y I : Type} {R S T : X → A → Y}

theorem invariantTail (F : X → X) (P : X → Prop) (stay : ∀ x, P x → P (F x))
    (x : X) (hx : P x) (n : Nat) : P (F^[n] x) := by
  induction n with
  | zero => exact hx
  | succ n ih => rw [Function.iterate_succ_apply']; exact stay _ ih

theorem obstruction (step : X → A → X) (out : X → Bool)
    (F : Y → Y) (P : Y → Prop) (stay : ∀ y, P y → P (F y))
    (a b : Y → X) (w : List A)
    (diff : ∀ y, P y → trace step out (a y) w ≠ trace step out (b y) w)
    (y : Y) (hy : P y) (n : Nat) :
    ¬ Agree step out w.length (a (F^[n] y)) (b (F^[n] y)) :=
  fun e => diff _ (invariantTail F P stay y hy n) (e w (Nat.le_refl _))

theorem liftSplits (step : X → A → X) (out : X → Bool)
    (initial : ∃ x y, Agree step out 0 x y ∧ ¬ Agree step out 1 x y)
    (lift : ∀ n x y, Agree step out n x y → ¬ Agree step out (n+1) x y →
      ∃ u v, Agree step out (n+1) u v ∧ ¬ Agree step out (n+2) u v) :
    ¬ Finite (States step out) := by
  apply infiniteBySplits step out
  intro n
  induction n with
  | zero => exact initial
  | succ n ih =>
    obtain ⟨x,y,a,b⟩ := ih
    exact lift n x y a b

-- Reachable codes carry an explicit enumeration, including the precision tag.
theorem exactBits {Z : Type} (n b : Nat) (e : Z ≃ Fin n) :
    (∃ f : Z → Fin (2^b), Function.Injective f) ↔ n ≤ 2^b := by
  constructor
  · rintro ⟨f,h⟩
    simpa only [Fintype.card_fin] using
      Fintype.card_le_of_injective (f ∘ e.symm) (h.comp e.symm.injective)
  · intro h
    refine ⟨fun x => ⟨(e x).val,Nat.lt_of_lt_of_le (e x).isLt h⟩,?_⟩
    intro x y he
    exact e.injective (Fin.ext (congrArg (fun z : Fin (2^b) => z.val) he))

variable (p : Stage R I) (q : Stage S I) (r : Stage T I)
variable (H H' : Sections p → Type) (K K' : Sections q → Type) (L L' : Sections r → Type)

theorem paste (f : Sections p → Sections q) (g : Sections q → Sections r)
    (a : ∀ x, H x → K (f x)) (a' : ∀ x, H' x → K' (f x))
    (b : ∀ y, K y → L (g y)) (b' : ∀ y, K' y → L' (g y))
    (u : ∀ x, H x → H' x) (v : ∀ y, K y → K' y) (w : ∀ z, L z → L' z)
    (left : ∀ x z, v (f x) (a x z) = a' x (u x z))
    (right : ∀ y z, w (g y) (b y z) = b' y (v y z)) :
    ∀ x z, transport r r L L' id w (g (f x))
       (transport q r K L g b (f x) (transport p q H K f a x z)) =
       transport q r K' L' g b' (f x)
       (transport p q H' K' f a' x (transport p p H H' id u x z)) := by
  intro x z
  have l := (square p q H K H' K' f a a' u v).mpr left
  have t := (square q r K L K' L' g b b' v w).mpr right
  exact (t (f x) (transport p q H K f a x z)).trans
    (congrArg (transport q r K' L' g b' (f x)) (l x z))

theorem collapseSquare (f : Sections p → Sections q) (g : Sections q → Sections r)
    (a : ∀ x, H x → K (f x)) (a' : ∀ x, H' x → K' (f x))
    (b : ∀ y, K y → L (g y)) (b' : ∀ y, K' y → L' (g y))
    (u : ∀ x, H x → H' x) (v : ∀ y, K y → K' y) (w : ∀ z, L z → L' z)
    (left : ∀ x z, v (f x) (a x z) = a' x (u x z))
    (right : ∀ y z, w (g y) (b y z) = b' y (v y z)) (x : Sections p) (z : Rep p H x) :
    transport r r L L' id w (g (f x))
      (transport p r H L (g ∘ f) (fun i j => b _ (a i j)) x z) =
    transport p r H' L' (g ∘ f) (fun i j => b' _ (a' i j)) x
      (transport p p H H' id u x z) := by
  have h := paste p q r H H' K K' L L' f g a a' b b' u v w left right x z
  rw [horizontal p q r H K L, horizontal p q r H' K' L'] at h
  exact h

noncomputable def envelope (shock : Nat → ℝ) (d : ℝ) : Nat → ℝ
  | 0 => d
  | n+1 => 21/22 * envelope shock d n + shock n

theorem closedLoop (D shock : Nat → ℝ)
    (step : ∀ n, D (n+1) ≤ 21/22*D n + shock n) (n : Nat) :
    D n ≤ envelope shock (D 0) n := by
  induction n with
  | zero => exact le_rfl
  | succ n ih =>
    rw [envelope]
    linarith [step n]

theorem score (x y e s t : ℝ) (hx : 0 < x) (hy : 0 < y)
    (h : s-t ≤ e + (-x*Real.log x - -y*Real.log y)) :
    s-t ≤ e + (-(x-y)*(Real.log y + 1) + (x-y)^2/y) := by
  linarith [R85CR.entropyTerm x y hx hy]

theorem decision (s t e : ℝ) (a : s-t ≤ e) (b : t-s ≤ e)
    (far : t < 3/5-e ∨ 3/5+e < t) : (3/5 ≤ s ↔ 3/5 ≤ t) := by
  rcases far with h|h <;> constructor <;> intro hh <;> linarith
theorem outerMinimum (b : Nat) :
    (∃ f : (Fin 3168 × Fin 327680) → Fin (2^b), Function.Injective f) ↔ 30 ≤ b := by
  rw [exactBits _ b (Fintype.equivFin (Fin 3168 × Fin 327680))]
  simp only [Fintype.card_prod,Fintype.card_fin]
  constructor
  · intro h
    by_contra bad
    have t : 2^b ≤ (2:Nat)^29 := Nat.pow_le_pow_right (by decide) (by omega)
    omega
  · intro h
    exact Nat.le_trans (by decide : 3168 * 327680 ≤ (2:Nat)^30)
      (Nat.pow_le_pow_right (by decide) h)
theorem logMix (x y : ℝ) (hx : 0 < x) (hy : 0 < y) (unit : x ≤ 1)
    (order : y ≤ x) :
    Real.log (21*x+1) - Real.log (21*y+1) ≤ 21/22*(Real.log x - Real.log y) := by
  let u := 21*x+1
  let v := 21*y+1
  have hu : 0 < u := by unfold u; linarith
  have hv : 0 < v := by unfold v; linarith
  have a := R85CR.logRatio (y*u) (x*v) (mul_pos hy hu) (mul_pos hx hv)
  rw [Real.log_mul hy.ne' hu.ne',Real.log_mul hx.ne' hv.ne'] at a
  have m := mul_le_mul_of_nonneg_left a (show 0 ≤ 21*x by linarith)
  have cancel : 21*x*(y*u/(x*v)-1)+(u/v-1) = 0 := by
    field_simp
    unfold u v
    ring
  have h : u*(Real.log u-Real.log v) ≤ 21*x*(Real.log x-Real.log y) := by
    have b := R85CR.logRatio u v hu hv
    have eq : u = 21*x+1 := rfl
    calc
      _ = (21*x+1)*(Real.log u-Real.log v) := congrArg (fun t => t*(Real.log u-Real.log v)) eq
      _ ≤ _ := by linarith only [m,b,cancel]
  have g := mul_nonneg (sub_nonneg.mpr unit) (sub_nonneg.mpr (Real.log_le_log hy order))
  change Real.log u - Real.log v ≤ 21/22*(Real.log x - Real.log y)
  apply le_of_mul_le_mul_left _ hu
  apply h.trans
  unfold u
  linarith only [g]

theorem belowBreakEven (n : Nat) :
    44352 + n*30 < n*31 ↔ 44352 < n := by omega
#print axioms invariantTail
#print axioms obstruction
#print axioms liftSplits
#print axioms exactBits
#print axioms paste
#print axioms collapseSquare
#print axioms closedLoop
#print axioms score
#print axioms decision
#print axioms outerMinimum
#print axioms logMix
#print axioms belowBreakEven
end R85CS
