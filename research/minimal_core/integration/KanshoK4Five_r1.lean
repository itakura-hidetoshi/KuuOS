import CVFive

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


theorem k4Detect {P Q : Prop} {Y : Type} (f : Bool → Y) (h : P ∧ ¬ Q) :
    (∃ d : Y → Prop, ∀ b : Bool, d (f b) = (if b then P else Q)) ↔
    f false ≠ f true := by
  classical
  constructor
  · exact fun dec e => cvNoRecovery f e h dec
  · intro n
    refine ⟨fun y => if y = f true then P else Q,?_⟩
    intro b
    cases b
    · simp [n]
    · simp

-- No assumption of injectivity on the rest of the target.
def k4FiveAfter (Y Z : Type) (f : Bool → Y) (post : Y → Z) :=
  k4Detect (post ∘ f)
    (nativeK5PentagonatorThirteen_relativeNecessity t1 t2 t3 t4 t5)

#print axioms k4Detect
#print axioms k4FiveAfter
end GenuineFiveStage
end
end Kuu.F112.Physical
