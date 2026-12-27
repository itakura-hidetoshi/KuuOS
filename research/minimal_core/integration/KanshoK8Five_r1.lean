import K7Routes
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


def k8Dual (bs : List Bool) := bs.reverse.map Bool.not
def k8Plan (R : NativeK5StructuralThirteenCell p U V) : List Bool := by
  induction R with
  | core _ => exact []
  | squareExchange _ => exact [true]
  | symm _ ih => exact k8Dual ih
  | trans _ _ ih1 ih2 => exact ih1 ++ ih2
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


theorem k8Length (R : NativeK5StructuralThirteenCell p U V) :
    (k8Plan R).length = k5Occurrences R := by
  induction R with
  | core _ => rfl
  | squareExchange _ => rfl
  | symm i ih =>
    change (k8Dual (k8Plan i)).length = k5Occurrences i
    simp only [k8Dual,List.length_map,List.length_reverse,ih]
  | trans i j hi hj =>
    change (k8Plan i ++ k8Plan j).length = k5Occurrences i + k5Occurrences j
    rw [List.length_append,hi,hj]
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


theorem k8EchoPlan (R : NativeK5StructuralThirteenCell p U V) :
    k8Plan (k5Echo R) = (k8Plan R ++ k8Dual (k8Plan R)) ++ k8Plan R := rfl

open KanshoK3 (Step Walk src dst)
def k8Flip (i : Step) : Step := (i.1,!i.2)
def k8Read (dir : Bool) (a : Walk) :=
  if dir then three a else [k8Flip a.2.2,k8Flip a.2.1,k8Flip a.1]

theorem k8Reverse (i : Step) : src (k8Flip i) = dst i ∧ dst (k8Flip i) = src i := by
  rcases i with ⟨a,b⟩
  cases b <;> exact ⟨rfl,rfl⟩

variable (env : KanshoK3.Env)
theorem k8Triangle (dir : Bool) (a : Walk) (ha : a ∈ Replay.activeRoutes env p) :
    joins p (k8Read dir a) p ∧ up env (k8Read dir a) = true ∧
    (k8Read dir a).length = 3 := by
  have ok := (Replay.complete env p a).mp ha
  cases dir with
  | true =>
    have h0 := triangleValid env p ⟨a,ok⟩
    exact ⟨h0.1.2,h0.2,rfl⟩
  | false =>
    have h0 := ok.1
    simp only [KanshoK3.closed,decide_eq_true_eq] at h0
    refine ⟨?_,?_,rfl⟩
    · change src (k8Flip a.2.2) = p ∧ src (k8Flip a.2.1) = dst (k8Flip a.2.2) ∧
        src (k8Flip a.1) = dst (k8Flip a.2.1) ∧ dst (k8Flip a.1) = p
      rw [(k8Reverse a.2.2).1,(k8Reverse a.2.1).1,(k8Reverse a.1).1,
        (k8Reverse a.2.2).2,(k8Reverse a.2.1).2,(k8Reverse a.1).2]
      exact ⟨h0.2.2.2.1,h0.2.2.1,h0.2.1,h0.1⟩
    · simpa [up,k8Read,k8Flip,KanshoK3.enabled,and_assoc,and_comm,and_left_comm] using ok.2

def k8Branches (p : Polygon) : List Bool → List (List Step)
  | [] => [[]]
  | b::bs => (Replay.activeRoutes env p).flatMap fun a =>
      (k8Branches p bs).map fun l => k8Read b a ++ l

theorem k8Sound (bs : List Bool) (l : List Step) (hl : l ∈ k8Branches env p bs) :
    joins p l p ∧ up env l = true ∧ l.length = 3 * bs.length := by
  induction bs generalizing l with
  | nil =>
    have h0 : l = [] := List.mem_singleton.mp hl
    subst l
    exact ⟨rfl,rfl,rfl⟩
  | cons b bs ih =>
    rw [k8Branches] at hl
    obtain ⟨a,ha,h0⟩ := List.mem_flatMap.mp hl
    obtain ⟨m,hm,rfl⟩ := List.mem_map.mp h0
    obtain ⟨j,u,d0⟩ := k8Triangle env b a ha
    obtain ⟨j',u',d'⟩ := ih m hm
    refine ⟨joinAppend p p p _ _ j j',?_,?_⟩
    · unfold up at u u' ⊢
      simp only [List.all_append,u,u',Bool.true_and]
    · rw [List.length_append,d0,d',List.length_cons]
      omega

theorem k8Actual (R : NativeK5StructuralThirteenCell p U V) (pos : 0 < k5Occurrences R)
    (l : List Step) (hl : l ∈ k8Branches env p (k8Plan R)) :
    (eligible p l ∧ up env l = true) ∧ l.length = 3 * k5Occurrences R := by
  obtain ⟨j,u,d0⟩ := k8Sound env _ l hl
  rw [k8Length] at d0
  refine ⟨⟨⟨?_,j⟩,u⟩,d0⟩
  intro e0
  rw [e0,List.length_nil] at d0
  omega

theorem k8Choices (b : Bool) (bs : List Bool) (a : Walk) (l : List Step)
    (ha : a ∈ Replay.activeRoutes env p) (hl : l ∈ k8Branches env p bs) :
    k8Read b a ++ l ∈ k8Branches env p (b::bs) := by
  rw [k8Branches]
  exact List.mem_flatMap.mpr ⟨a,ha,List.mem_map.mpr ⟨l,hl,rfl⟩⟩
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





theorem k8Primitive :
    k8Plan (k5Echo (nativeK5PentagonatorThirteenExchange t1 t2 t3 t4 t5)) =
      [true,false,true] := rfl
end GenuineFiveStage
end
end Kuu.F112.Physical
#print axioms Kuu.F112.Physical.k8Dual
#print axioms Kuu.F112.Physical.k8Plan
#print axioms Kuu.F112.Physical.k8Length
#print axioms Kuu.F112.Physical.k8EchoPlan
#print axioms Kuu.F112.Physical.k8Flip
#print axioms Kuu.F112.Physical.k8Read
#print axioms Kuu.F112.Physical.k8Reverse
#print axioms Kuu.F112.Physical.k8Triangle
#print axioms Kuu.F112.Physical.k8Branches
#print axioms Kuu.F112.Physical.k8Sound
#print axioms Kuu.F112.Physical.k8Actual
#print axioms Kuu.F112.Physical.k8Choices
#print axioms Kuu.F112.Physical.k8Primitive
