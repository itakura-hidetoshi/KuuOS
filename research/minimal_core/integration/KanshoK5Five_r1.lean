import K4Five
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

section LocalThirteenCellQuotient

variable {p : Polygon} {a b : D} {x y : E} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
variable {r s : KuuNativeF45Tree.DepthRotationRoute p first last}
variable {f g : NativeF55StructuralComparison p r s}
variable {alpha beta : NativeK5StructuralFourCell p f g}
variable {w z : NativeK5StructuralFiveCell p alpha beta}
variable {u v : NativeK5StructuralSixCell p w z}
variable {h k : NativeK5StructuralSevenCell p u v}
variable {e d : NativeK5StructuralEightCell p h k}
variable {q t : NativeK5StructuralNineCell p e d}
variable {P Q : NativeK5StructuralTenCell p q t}


variable {H K : NativeK5StructuralElevenCell p P Q}
variable {U V : NativeK5StructuralTwelveCell p H K}

def k5Observe (z : NativeK5StructuralThirteenCell p U V) :=
  (z, U.squareCount, V.squareCount, U.historyWord, V.historyWord)

theorem k5Balanced (z : NativeK5StructuralThirteenCell p U V) :
    (k5Observe z).2.1 = (k5Observe z).2.2.1 := z.squareCount_sound

theorem k5Faithful (i j : NativeK5StructuralThirteenCell p U V)
    (hij : k5Observe i = k5Observe j) : i = j :=
  congrArg Prod.fst hij
end LocalThirteenCellQuotient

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



def k5Original := k5Observe (nativeK5PentagonatorThirteenExchange t1 t2 t3 t4 t5)

theorem k5Difference :
    (k5Original t1 t2 t3 t4 t5).2.2.2.1 ≠ (k5Original t1 t2 t3 t4 t5).2.2.2.2 :=
  nativeK5PentagonatorThirteen_history_ne t1 t2 t3 t4 t5

theorem k5NoInteger :
    ¬ ∃ d : ℤ → NativeK5TwelveHistoryWord,
      d (k5Original t1 t2 t3 t4 t5).2.1 = (k5Original t1 t2 t3 t4 t5).2.2.2.1 ∧
      d (k5Original t1 t2 t3 t4 t5).2.2.1 = (k5Original t1 t2 t3 t4 t5).2.2.2.2 := by
  rintro ⟨d,l,r⟩
  exact k5Difference t1 t2 t3 t4 t5
    (l.symm.trans ((congrArg d (k5Balanced (nativeK5PentagonatorThirteenExchange t1 t2 t3 t4 t5))).trans r))

#print axioms k5Observe
#print axioms k5Balanced
#print axioms k5Faithful
#print axioms k5Original
#print axioms k5Difference
#print axioms k5NoInteger
end GenuineFiveStage
end
end Kuu.F112.Physical
