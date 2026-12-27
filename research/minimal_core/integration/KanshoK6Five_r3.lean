import K5Five
import KanshoK5
namespace Kuu.F112.Physical

open CategoryTheory
set_option autoImplicit false
open KanshoK4 KanshoK5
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


variable (env : KanshoK3.Env) (B : Bool → Prop) (rounds : Nat)

def k6Sense (path : KanshoK4.Paths env p) (w : NativeK5StructuralThirteenCell p U V) :=
  (KanshoK5.signal env p (KanshoK5.run (KanshoK5.revise env p) B (rounds+1)) path, k5Occurrences w)

def k6Record (path : KanshoK4.Paths env p) (w : NativeK5StructuralThirteenCell p U V) :=
  (path,w,k6Sense env B rounds path w)

theorem k6Decode (i j : KanshoK4.Paths env p)
    (c d' : NativeK5StructuralThirteenCell p U V)
    (eq : k6Sense env B rounds i c = k6Sense env B rounds j d') :
    localTag env p i = localTag env p j ∧ k5Occurrences c = k5Occurrences d' := by
  have pair := congrArg Prod.fst eq
  have count := congrArg Prod.snd eq
  have ph := congrArg Prod.fst pair
  have tags := congrArg Prod.snd pair
  refine ⟨readBack env p B rounds i j ph ?_,count⟩
  intro l hl
  exact congrFun tags ⟨l,hl⟩

theorem k6Need (i : KanshoK4.Paths env p) (w : NativeK5StructuralThirteenCell p U V)
    (hpos : 0 < k5Occurrences w) :
    k6Sense env B rounds i w ≠ k6Sense env B rounds i (k5Echo w) := by
  intro e
  have h := (k6Decode env B rounds i i w (k5Echo w) e).2
  rw [k5Triple] at h
  omega

theorem k6NoRead (i : KanshoK4.Paths env p) (w : NativeK5StructuralThirteenCell p U V)
    (hpos : 0 < k5Occurrences w) :
    ¬ ∃ d : KanshoK4.Paths env p → Nat, ∀ z : NativeK5StructuralThirteenCell p U V,
        d i = k5Occurrences z := by
  rintro ⟨d0,h0⟩
  exact k5NoBoundaryOnly w hpos ⟨d0 i,fun z => (h0 z).symm⟩
-- The count controls how far the local reader can inspect. No padding.
def k6Window (i : KanshoK4.Paths env p) (c : NativeK5StructuralThirteenCell p U V) :=
  (i.val.map (fun a => env.tag a.1)).take (k5Occurrences c)

theorem k6WindowIff (i : KanshoK4.Paths env p) (c : NativeK5StructuralThirteenCell p U V)
    (pos : 0 < k5Occurrences c) :
    k6Window env i c ≠ k6Window env i (k5Echo c) ↔ k5Occurrences c < i.val.length := by
  unfold k6Window
  rw [k5Triple]
  constructor
  · intro ne
    by_contra h
    apply ne
    have lo : (i.val.map (fun a => env.tag a.1)).length ≤ k5Occurrences c := by
      rw [List.length_map]
      omega
    have hi : (i.val.map (fun a => env.tag a.1)).length ≤ k5Occurrences c + k5Occurrences c + k5Occurrences c := by omega
    rw [List.take_of_length_le lo,List.take_of_length_le hi]
  · intro h eq
    have he := congrArg List.length eq
    simp only [List.length_take,List.length_map] at he
    omega

theorem k6Blind (i : KanshoK4.Paths env p) (c : NativeK5StructuralThirteenCell p U V)
    (pos : 0 < k5Occurrences c) (short : i.val.length ≤ k5Occurrences c) :
    ¬ ∃ d : List Bool → Nat, ∀ z : NativeK5StructuralThirteenCell p U V,
      d (k6Window env i z) = k5Occurrences z := by
  rintro ⟨dec, hdec⟩
  have same : k6Window env i c = k6Window env i (k5Echo c) := by
    by_contra ne
    exact (Nat.not_lt_of_ge short) ((k6WindowIff env i c pos).mp ne)
  have bad := congrArg dec same
  rw [hdec,hdec,k5Triple] at bad
  omega

end LocalThirteenCellQuotient
section GenuineFiveStage

variable {p : Polygon} {a b : D} {x y : E}
variable {rounds₁ rounds₂ rounds₃ rounds₄ rounds₅ m₁ m₂ m₃ m₄ m₅ : Nat}
variable {p₀ p₁ p₂ p₃ p₄ p₅ : KuuNativeBlocks a b}
variable {q₀ q₁ q₂ q₃ q₄ q₅ : KuuNativeBlocks x y}
variable
  (t1 : KuuNativeF45Tree p rounds₁ m₁ p₀ q₀ p₁ q₁)
  (t2 : KuuNativeF45Tree p rounds₂ m₂ p₁ q₁ p₂ q₂)
  (t3 : KuuNativeF45Tree p rounds₃ m₃ p₂ q₂ p₃ q₃)
  (t4 : KuuNativeF45Tree p rounds₄ m₄ p₃ q₃ p₄ q₄)
  (t5 : KuuNativeF45Tree p rounds₅ m₅ p₄ q₄ p₅ q₅)





theorem k6Actual (env : KanshoK3.Env) (B : Bool → Prop) (rounds : Nat) (i : KanshoK4.Paths env p) :
    k6Sense env B rounds i (nativeK5PentagonatorThirteenExchange t1 t2 t3 t4 t5) ≠
    k6Sense env B rounds i (k5Echo (nativeK5PentagonatorThirteenExchange t1 t2 t3 t4 t5)) := by
  apply k6Need
  exact Nat.zero_lt_one

theorem k6ExchangeWindow (env : KanshoK3.Env) (i : KanshoK4.Paths env p) :
    k6Window env i (nativeK5PentagonatorThirteenExchange t1 t2 t3 t4 t5) ≠
    k6Window env i (k5Echo (nativeK5PentagonatorThirteenExchange t1 t2 t3 t4 t5)) ↔
    1 < i.val.length := by
  exact k6WindowIff env i (nativeK5PentagonatorThirteenExchange t1 t2 t3 t4 t5) Nat.zero_lt_one

#print axioms k6Window
#print axioms k6WindowIff
#print axioms k6Blind
#print axioms k6ExchangeWindow
#print axioms k6Sense
#print axioms k6Record
#print axioms k6Decode
#print axioms k6Need
#print axioms k6NoRead
#print axioms k6Actual
end GenuineFiveStage
end
end Kuu.F112.Physical
