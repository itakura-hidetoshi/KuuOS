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
theorem cxJoint {P Q R T : Prop} (h : P ∧ ¬ Q) (k : R ∧ ¬ T)
    {Y : Type} (f : Bool → Y) :
    (∃ d : Y → Prop, ∀ b : Bool,
      d (f b) = (if b then P else Q) ∧ d (f b) = (if b then R else T)) ↔
    f false ≠ f true := by
  have same : ∀ b : Bool, (if b then P else Q) = (if b then R else T) := by
    intro b
    cases b
    · exact propext ⟨fun q => (h.2 q).elim, fun t => (k.2 t).elim⟩
    · exact propext ⟨fun _ => k.1, fun _ => h.1⟩
  constructor
  · rintro ⟨d, hd⟩
    exact (k4Detect f h).mp ⟨d, fun b => (hd b).1⟩
  · intro n
    obtain ⟨d, hd⟩ := (k4Detect f h).mpr n
    exact ⟨d, fun b => ⟨hd b, (hd b).trans (same b)⟩⟩

theorem cxKeep {E : Type w₁} {F : Type w₂} (u : E → F) :
    Function.Injective (fun x => (x,u x)) := by
  intro x y h
  exact congrArg Prod.fst h

def cxFiveJoint (Y : Type) (f : Bool → Y) :=
  cxJoint
    (nativeK5PentagonatorThirteen_relativeNecessity t1 t2 t3 t4 t5)
    (nativeK5PentagonatorFourteen_relativeNecessity t1 t2 t3 t4 t5) f

def cxFiveAfter (Y Z : Type) (f : Bool → Y) (post : Y → Z) :=
  k4Detect (post ∘ f)
    (nativeK5PentagonatorFourteen_relativeNecessity t1 t2 t3 t4 t5)

#print axioms cxJoint
#print axioms cxKeep
#print axioms cxFiveJoint
#print axioms cxFiveAfter
end GenuineFiveStage
end
end Kuu.F112.Physical
