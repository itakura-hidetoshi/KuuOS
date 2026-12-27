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

-- Count occurrences in the original proof term, without reducing it.
def k5Occurrences (R : NativeK5StructuralThirteenCell p U V) : Nat := by
  induction R with
  | core _ => exact 0
  | squareExchange _ => exact 1
  | symm _ ih => exact ih
  | trans _ _ ih1 ih2 => exact ih1 + ih2
  | twelveVerticalLeft _ _ ih => exact ih
  | twelveVerticalRight _ _ ih => exact ih
  | twelveSymmRespect _ ih => exact ih
  | elevenVerticalLeft _ _ ih => exact ih
  | elevenVerticalRight _ _ ih => exact ih
  | elevenSymmRespect _ ih => exact ih
  | tenVerticalLeft _ _ ih => exact ih
  | tenVerticalRight _ _ ih => exact ih
  | tenSymmRespect _ ih => exact ih
  | nineVerticalLeft _ _ ih => exact ih
  | nineVerticalRight _ _ ih => exact ih
  | nineSymmRespect _ ih => exact ih
  | eightVerticalLeft _ _ ih => exact ih
  | eightVerticalRight _ _ ih => exact ih
  | eightInverseRespect _ ih => exact ih

theorem k5Add {W : NativeK5StructuralTwelveCell p H K}
    (i : NativeK5StructuralThirteenCell p U V) (j : NativeK5StructuralThirteenCell p V W) :
    k5Occurrences (.trans i j) = k5Occurrences i + k5Occurrences j := rfl

def k5Echo (i : NativeK5StructuralThirteenCell p U V) : NativeK5StructuralThirteenCell p U V :=
  .trans (.trans i (.symm i)) i

theorem k5Triple (i : NativeK5StructuralThirteenCell p U V) :
    k5Occurrences (k5Echo i) = k5Occurrences i + k5Occurrences i + k5Occurrences i := rfl

theorem k5NoBoundaryOnly (i : NativeK5StructuralThirteenCell p U V)
    (h : 0 < k5Occurrences i) :
    ¬ ∃ c : Nat, ∀ j : NativeK5StructuralThirteenCell p U V, k5Occurrences j = c := by
  rintro ⟨c,hc⟩
  have e := (hc (k5Echo i)).trans (hc i).symm
  rw [k5Triple] at e
  omega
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




theorem k5One :
    k5Occurrences (nativeK5PentagonatorThirteenExchange t1 t2 t3 t4 t5) = 1 := rfl

theorem k5Three :
    k5Occurrences (k5Echo (nativeK5PentagonatorThirteenExchange t1 t2 t3 t4 t5)) = 3 := rfl

#print axioms k5Occurrences
#print axioms k5Add
#print axioms k5Triple
#print axioms k5NoBoundaryOnly
#print axioms k5One
#print axioms k5Three
end GenuineFiveStage
end
end Kuu.F112.Physical
