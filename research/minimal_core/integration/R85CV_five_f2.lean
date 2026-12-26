import Kuu.F112.PolygonNativeF55P94DK5PentagonatorThirteenCellNecessity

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


theorem cvNoRecovery (Y : Type) (f : Bool → Y) (eq : f false = f true) :
    ¬ ∃ d : Y → Prop, ∀ b : Bool, d (f b) =
      (if b then Nonempty (NativeK5StructuralThirteenCell p
        (nativeK5PentagonatorThirteenLeftFirst t1 t2 t3 t4 t5)
        (nativeK5PentagonatorThirteenRightFirst t1 t2 t3 t4 t5))
      else Nonempty (NativeK5CoreThirteenCell p
        (nativeK5PentagonatorThirteenLeftFirst t1 t2 t3 t4 t5)
        (nativeK5PentagonatorThirteenRightFirst t1 t2 t3 t4 t5))) := by
  obtain ⟨extWitness,noCore⟩ := nativeK5PentagonatorThirteen_relativeNecessity t1 t2 t3 t4 t5
  rintro ⟨d,h⟩
  exact noCore (((h false).symm.trans ((congrArg d eq).trans (h true))).mpr extWitness)

#print axioms cvNoRecovery
end GenuineFiveStage
end
end Kuu.F112.Physical
