import K4Five
import K12Site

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


open KUOS.Architecture.DependentOriginationEtaV126 (observe)
variable (env : KanshoK3.Env)

def k12Flag (b : Bool) :=
  (observe (K7Site.generatedJ env p) (K12Site.space Bool env p)
    (Set.univ : Set (KanshoK4.Paths env p))).map (K12Site.write Bool env p b)

def k12Fill (b : Bool) : Prop :=
  if b then Nonempty (NativeK5StructuralThirteenCell p
      (nativeK5PentagonatorThirteenLeftFirst t1 t2 t3 t4 t5)
      (nativeK5PentagonatorThirteenRightFirst t1 t2 t3 t4 t5))
  else Nonempty (NativeK5CoreThirteenCell p
      (nativeK5PentagonatorThirteenLeftFirst t1 t2 t3 t4 t5)
      (nativeK5PentagonatorThirteenRightFirst t1 t2 t3 t4 t5))

theorem k12FillIff (b : Bool) : k12Fill t1 t2 t3 t4 t5 b ↔ b = true := by
  have h0 := nativeK5PentagonatorThirteen_relativeNecessity t1 t2 t3 t4 t5
  cases b
  · exact ⟨fun h => False.elim (h0.2 h),fun e => by cases e⟩
  · exact ⟨fun _ => rfl,fun _ => h0.1⟩

-- The image consists precisely of flags admitting an actual filler.
theorem k12Image (path : KanshoK4.Paths env p) (b : Bool) :
    (∃ j, k12Fill t1 t2 t3 t4 t5 j ∧ k12Flag (p := p) env j = k12Flag (p := p) env b) ↔
      b = true := by
  constructor
  · rintro ⟨j,hj,e⟩
    have eq : j = b := K12Site.retained Bool env p path e
    exact eq.symm.trans ((k12FillIff t1 t2 t3 t4 t5 j).mp hj)
  · intro h
    exact ⟨b,(k12FillIff t1 t2 t3 t4 t5 b).mpr h,rfl⟩

theorem k12DetectFill (path : KanshoK4.Paths env p) :
    ∃ d : _ → Prop, ∀ b, d (k12Flag (p := p) env b) = k12Fill t1 t2 t3 t4 t5 b := by
  apply (k4Detect (k12Flag (p := p) env)
    (nativeK5PentagonatorThirteen_relativeNecessity t1 t2 t3 t4 t5)).mpr
  intro eq
  have bad : false = true := K12Site.retained Bool env p path eq
  cases bad

end GenuineFiveStage
end
end Kuu.F112.Physical

#print axioms Kuu.F112.Physical.k12FillIff
#print axioms Kuu.F112.Physical.k12Image
#print axioms Kuu.F112.Physical.k12DetectFill
