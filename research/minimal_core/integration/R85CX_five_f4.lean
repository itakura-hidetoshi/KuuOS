import K4Five
import Kuu.F112.PolygonNativeF55P94DK5PentagonatorFourteenCellNecessity

namespace Kuu.F112.Physical

open CategoryTheory
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section

universe uD vD uE vE
variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]

section GenuineFiveStage

variable {p : Polygon} {a b : D} {x y : E}
variable {n₁ n₂ n₃ n₄ n₅ m₁ m₂ m₃ m₄ m₅ : Nat}
variable {p₀ p₁ p₂ p₃ p₄ p₅ : KuuNativeBlocks a b}
variable {q₀ q₁ q₂ q₃ q₄ q₅ : KuuNativeBlocks x y}
variable
  (t1 : KuuNativeF45Tree p n₁ m₁ p₀ q₀ p₁ q₁)
  (t2 : KuuNativeF45Tree p n₂ m₂ p₁ q₁ p₂ q₂)
  (t3 : KuuNativeF45Tree p n₃ m₃ p₂ q₂ p₃ q₃)
  (t4 : KuuNativeF45Tree p n₄ m₄ p₃ q₃ p₄ q₄)
  (t5 : KuuNativeF45Tree p n₅ m₅ p₄ q₄ p₅ q₅)



universe w₁ w₂ w₃
theorem cxSide {Q : Type w₁} {W : Type w₂} {q r : Q} {a b : W}
    (eq : q = r) (ne : a ≠ b) (S : Type w₃) (sensor : W → S) :
    (∃ d : Q × S → W, d (q, sensor a) = a ∧ d (r, sensor b) = b) ↔
    sensor a ≠ sensor b := by
  classical
  subst r
  constructor
  · rintro ⟨d, ha, hb⟩ e
    rw [e] at ha
    exact ne (ha.symm.trans hb)
  · intro h
    exact ⟨fun t => if t.2 = sensor b then b else a, by simp [h]⟩

theorem cxOneBit {Q : Type w₁} {W : Type w₂} {q r : Q} {a b : W}
    (eq : q = r) (ne : a ≠ b) :
    (¬ ∃ d : Q → W, d q = a ∧ d r = b) ∧
    ∃ sensor : W → Bool, ∃ d : Q × Bool → W,
      d (q, sensor a) = a ∧ d (r, sensor b) = b := by
  classical
  constructor
  · rintro ⟨d, ha, hb⟩
    exact ne (ha.symm.trans ((congrArg d eq).trans hb))
  · refine ⟨fun x => decide (x = b), (cxSide eq ne Bool (fun x => decide (x = b))).mpr ?_⟩
    simp [ne]

def cxGenuineSide :=
  cxSide (nativeK5PentagonatorFourteen_quotient_eq t1 t2 t3 t4 t5)
    (nativeK5PentagonatorFourteen_history_ne t1 t2 t3 t4 t5)

def cxGenuineBit :=
  cxOneBit (nativeK5PentagonatorFourteen_quotient_eq t1 t2 t3 t4 t5)
    (nativeK5PentagonatorFourteen_history_ne t1 t2 t3 t4 t5)

#print axioms cxSide
#print axioms cxOneBit
#print axioms cxGenuineSide
#print axioms cxGenuineBit
end GenuineFiveStage
end
end Kuu.F112.Physical
