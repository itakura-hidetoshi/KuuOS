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



universe w₁ w₂ w₃ w₄
def cxTransfer {E : Type w₁} {C : Type w₂} {F : Type w₃} {D' : Type w₄}
    (_h : Nonempty E ∧ ¬ Nonempty C) (newCell : F)
    (h' : Nonempty F ∧ ¬ Nonempty D') : (E → F) × (D' → C) :=
  (fun _ => newCell, fun x => False.elim (h'.2 ⟨x⟩))

theorem cxKeep {E : Type w₁} {F : Type w₂} (u : E → F) :
    Function.Injective (fun x => (x,u x)) := by
  intro x y h
  exact congrArg Prod.fst h

def cxFiveStep :=
  cxTransfer
    (nativeK5PentagonatorThirteen_relativeNecessity t1 t2 t3 t4 t5)
    (nativeK5PentagonatorFourteenExchange t1 t2 t3 t4 t5)
    (nativeK5PentagonatorFourteen_relativeNecessity t1 t2 t3 t4 t5)

def cxFiveAfter (Y Z : Type) (f : Bool → Y) (post : Y → Z) :=
  k4Detect (post ∘ f)
    (nativeK5PentagonatorFourteen_relativeNecessity t1 t2 t3 t4 t5)

#print axioms cxTransfer
#print axioms cxKeep
#print axioms cxFiveStep
#print axioms cxFiveAfter
end GenuineFiveStage
end
end Kuu.F112.Physical
