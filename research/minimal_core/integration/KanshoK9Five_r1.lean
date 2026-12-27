import K8Routes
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



open KanshoK3 (Walk Step)
variable (env : KanshoK3.Env)

def k9Lift (R : NativeK5StructuralThirteenCell p U V) :=
  (k8Branches env p (k8Plan R)).map fun l => (R,l)

theorem k9Exact (R S : NativeK5StructuralThirteenCell p U V) (l : List Step) :
    (S,l) ∈ k9Lift env R ↔ S = R ∧ l ∈ k8Branches env p (k8Plan R) := by
  constructor
  · intro h0
    obtain ⟨z0,hz0,he⟩ := List.mem_map.mp h0
    cases he
    exact ⟨rfl,hz0⟩
  · rintro ⟨rfl,hl⟩
    exact List.mem_map.mpr ⟨l,hl,rfl⟩

theorem k9Separate (R S : NativeK5StructuralThirteenCell p U V) (ne : R ≠ S)
    (z0 : NativeK5StructuralThirteenCell p U V × List Step)
    (hr : z0 ∈ k9Lift env R) : z0 ∉ k9Lift env S := by
  rcases z0 with ⟨T,l⟩
  intro hs
  exact ne (((k9Exact env R T l).mp hr).1.symm.trans ((k9Exact env S T l).mp hs).1)

theorem k9Valid (R : NativeK5StructuralThirteenCell p U V) (pos : 0 < k5Occurrences R)
    (l : List Step) (hl : (R,l) ∈ k9Lift env R) :
    (eligible p l ∧ up env l = true) ∧ l.length = 3 * k5Occurrences R :=
  k8Actual env R pos l ((k9Exact env R R l).mp hl).2

def k9Decode : List Bool → List Step → List Bool
  | b0::bs, _::j::_::rest => (b0 == j.2) :: k9Decode bs rest
  | _, _ => []

theorem k9Block (a0 : Walk) (dir : Bool) (bs : List Bool) (l : List Step) :
    k9Decode (a0.2.1.2 :: bs) (k8Read dir a0 ++ l) = dir :: k9Decode bs l := by
  rcases a0 with ⟨i,⟨j,c⟩,k0⟩
  cases dir <;> cases c <;> rfl

theorem k9Side (bs : List Bool) (l : List Step) (hl : l ∈ k8Branches env p bs) :
    ∃ marks : List Bool, marks.length = bs.length ∧ k9Decode marks l = bs := by
  induction bs generalizing l with
  | nil =>
    exact ⟨[],rfl,rfl⟩
  | cons b0 bs ih =>
    rw [k8Branches] at hl
    obtain ⟨a0,_,h0⟩ := List.mem_flatMap.mp hl
    obtain ⟨l0,hm,rfl⟩ := List.mem_map.mp h0
    obtain ⟨ms,hlen,hd⟩ := ih l0 hm
    exact ⟨a0.2.1.2 :: ms,congrArg Nat.succ hlen,by rw [k9Block,hd]⟩

theorem k9Recover (R : NativeK5StructuralThirteenCell p U V) (l : List Step)
    (hl : (R,l) ∈ k9Lift env R) :
    ∃ marks : List Bool, marks.length = k5Occurrences R ∧ k9Decode marks l = k8Plan R := by
  rw [← k8Length R]
  exact k9Side env _ _ ((k9Exact env R R l).mp hl).2

end LocalThirteenCellQuotient
end
end Kuu.F112.Physical
#print axioms Kuu.F112.Physical.k9Exact
#print axioms Kuu.F112.Physical.k9Separate
#print axioms Kuu.F112.Physical.k9Valid
#print axioms Kuu.F112.Physical.k9Block
#print axioms Kuu.F112.Physical.k9Side
#print axioms Kuu.F112.Physical.k9Recover
