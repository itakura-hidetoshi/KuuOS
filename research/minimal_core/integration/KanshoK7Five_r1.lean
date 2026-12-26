import K6Window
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


variable (env : KanshoK3.Env)
def k7Repeat (l : List KanshoK3.Step) : Nat → List KanshoK3.Step
  | 0 => []
  | j+1 => l ++ k7Repeat l j

theorem k7Size (l : List KanshoK3.Step) (j : Nat) :
    (k7Repeat l j).length = l.length * j := by
  induction j with
  | zero => simp [k7Repeat]
  | succ j ih => rw [k7Repeat,List.length_append,ih,Nat.mul_succ,Nat.add_comm]

theorem k7Loop (l : List KanshoK3.Step) (ok : joins p l p) (on : up env l = true)
    (j : Nat) : joins p (k7Repeat l j) p ∧ up env (k7Repeat l j) = true := by
  induction j with
  | zero => exact ⟨rfl,rfl⟩
  | succ j ih =>
    rw [k7Repeat]
    refine ⟨joinAppend p p p _ _ ok ih.1,?_⟩
    change up env (l ++ k7Repeat l j) = true
    have h := ih.2
    unfold up at on h ⊢
    simp only [List.all_append,on,h,Bool.true_and]

def k7Routes (c : NativeK5StructuralThirteenCell p U V) :=
  if k5Occurrences c = 0 then ([] : List (List KanshoK3.Step)) else
    (Replay.activeRoutes env p).map fun a => k7Repeat (three a) (k5Occurrences c)

theorem k7Valid (c : NativeK5StructuralThirteenCell p U V) (l : List KanshoK3.Step)
    (mem : l ∈ k7Routes env c) :
    (eligible p l ∧ up env l = true) ∧ l.length = 3 * k5Occurrences c := by
  unfold k7Routes at mem
  split at mem
  · simp at mem
  · rename_i pos
    obtain ⟨a,ha,rfl⟩ := List.mem_map.mp mem
    have h := triangleValid env p ⟨a,(Replay.complete env p a).mp ha⟩
    have z := k7Loop env (three a) h.1.2 h.2 (k5Occurrences c)
    have len : (k7Repeat (three a) (k5Occurrences c)).length = 3 * k5Occurrences c := by
      rw [k7Size]; rfl
    refine ⟨⟨⟨?_,z.1⟩,z.2⟩,len⟩
    intro e0
    rw [e0,List.length_nil] at len
    omega

theorem k7Exists (c : NativeK5StructuralThirteenCell p U V) :
    (∃ l, l ∈ k7Routes env c) ↔ k5Occurrences c ≠ 0 ∧ Nonempty (KanshoK3.Paths env p) := by
  unfold k7Routes
  split
  · rename_i h0
    simp [h0]
  · rename_i h0
    constructor
    · rintro ⟨l,hl⟩
      obtain ⟨a,ha,_⟩ := List.mem_map.mp hl
      exact ⟨h0,⟨⟨a,(Replay.complete env p a).mp ha⟩⟩⟩
    · rintro ⟨_,⟨⟨a,ha⟩⟩⟩
      exact ⟨_,List.mem_map.mpr ⟨a,(Replay.complete env p a).mpr ha,rfl⟩⟩

theorem k7Gauge (c : NativeK5StructuralThirteenCell p U V) (l : List KanshoK3.Step)
    (mem : l ∈ k7Routes env c) (g : Polygon → ZMod 5) :
    mark (KanshoK3.rebase env g) l = mark env l :=
  reframe env g p l (k7Valid env c l mem).1.1.2

theorem k7Disjoint (c : NativeK5StructuralThirteenCell p U V) (l : List KanshoK3.Step)
    (mem : l ∈ k7Routes env c) : l ∉ k7Routes env (k5Echo c) := by
  intro hm
  have one := (k7Valid env c l mem).2
  have threeH := (k7Valid env (k5Echo c) l hm).2
  have pos := ((k7Exists env c).mp ⟨l,mem⟩).1
  rw [k5Triple] at threeH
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





theorem k7Exchange (env : KanshoK3.Env) :
    k7Routes env (nativeK5PentagonatorThirteenExchange t1 t2 t3 t4 t5) =
      (Replay.activeRoutes env p).map three := by
  unfold k7Routes
  simp [k5One,k7Repeat]
end GenuineFiveStage
end
end Kuu.F112.Physical
#print axioms Kuu.F112.Physical.k7Repeat
#print axioms Kuu.F112.Physical.k7Size
#print axioms Kuu.F112.Physical.k7Loop
#print axioms Kuu.F112.Physical.k7Routes
#print axioms Kuu.F112.Physical.k7Valid
#print axioms Kuu.F112.Physical.k7Exists
#print axioms Kuu.F112.Physical.k7Gauge
#print axioms Kuu.F112.Physical.k7Disjoint
#print axioms Kuu.F112.Physical.k7Exchange
