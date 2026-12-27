import K10Routes
import K11Site
import Mathlib.Data.Fintype.EquivFin
open CategoryTheory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
namespace Kuu.F112.Physical

open CategoryTheory
set_option autoImplicit false
open KanshoK4 KanshoK5
set_option maxRecDepth 8192
set_option maxHeartbeats 96000000
set_option backward.isDefEq.respectTransparency false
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


variable {T : Type} (rules : T → NativeK5StructuralThirteenCell p U V → Prop) (l : List Step)

-- Include the dictionary choice itself, even for identical observed paths.
abbrev k11Joint := Σ j : T, k10Fiber env (rules j) l
section Index
variable [Fintype (k11Joint env rules l)]

def k11Index := Fintype.equivFin (k11Joint env rules l)

theorem k11JointCost (bits : Nat) :
    (∃ enc : k11Joint env rules l → Fin (2^bits),
      ∃ dec : Fin (2^bits) → Option (k11Joint env rules l),
        ∀ i, dec (enc i) = some i) ↔ Fintype.card (k11Joint env rules l) ≤ 2^bits := by
  constructor
  · rintro ⟨enc,dec,h0⟩
    have inj : Function.Injective enc := by
      intro i j eq
      exact Option.some.inj ((h0 i).symm.trans ((congrArg dec eq).trans (h0 j)))
    have bound := Fintype.card_le_of_injective enc inj
    rw [Fintype.card_fin] at bound
    exact bound
  · intro bound
    let N := Fintype.card (k11Joint env rules l)
    let idx := k11Index env rules l
    let enc : k11Joint env rules l → Fin (2^bits) :=
      fun i => ⟨(idx i).val,Nat.lt_of_lt_of_le (idx i).isLt bound⟩
    let dec : Fin (2^bits) → Option (k11Joint env rules l) :=
      fun j => if hj : j.val < N then some (idx.symm ⟨j.val,hj⟩) else none
    refine ⟨enc,dec,?_⟩
    intro i
    have small : (enc i).val < N := (idx i).isLt
    unfold dec
    rw [dif_pos small]
    change some (idx.symm (idx i)) = some i
    rw [idx.symm_apply_apply]

theorem k11Read (i : k11Joint env rules l) :
    let idx := k11Index env rules l
    let out := idx.symm (idx i)
    out = i ∧ rules out.1 out.2.val ∧ l ∈ k8Branches env p (k8Plan out.2.val) := by
  dsimp only
  rw [Equiv.symm_apply_apply]
  exact ⟨rfl,(k10Admits env (rules i.1) l i.2.val).mp i.2.property⟩

theorem k11Distinct (i j : k11Joint env rules l) (ne : i.1 ≠ j.1 ∨ i.2.val ≠ j.2.val) :
    k11Index env rules l i ≠ k11Index env rules l j := by
  intro eq
  have same := (k11Index env rules l).injective eq
  subst j
  exact ne.elim (fun bad => bad rfl) (fun bad => bad rfl)

abbrev k11Alphabet := Fin (Fintype.card (k11Joint env rules l))

theorem k11FiberDescent (B : Set (KanshoK4.Paths env p)) :
    Presieve.IsSheaf ((K7Site.generatedJ env p).over B)
      (K9Site.raw (K7Site.demand env p) B (fun _ => k11Alphabet env rules l)) ∧
      ∀ i : k11Joint env rules l,
        (k11Index env rules l).symm (k11Index env rules l i) = i := by
  refine ⟨K11Site.typedDescent env p B (fun _ => k11Alphabet env rules l),?_⟩
  intro i
  exact (k11Read env rules l i).1

theorem k11Observed
    (A : Pseudofunctor (LocallyDiscrete (Set (KanshoK4.Paths env p))ᵒᵖ) Cat.{0,0})
    (charts : K9Site.Charted env p A)
    {a0 b0 : A.obj ⟨op (Set.univ : Set (KanshoK4.Paths env p))⟩}
    (write : k11Alphabet env rules l → (a0 ⟶ b0)) (faith : Function.Injective write) :
    Function.Injective (fun i : k11Joint env rules l =>
      (KUOS.Architecture.DependentOriginationEtaV126.observe
        (K7Site.generatedJ env p) A (Set.univ : Set (KanshoK4.Paths env p))).map
          (write (k11Index env rules l i))) := by
  intro i j eq
  exact (k11Index env rules l).injective ((K11Site.retain env p A write charts faith) eq)
end Index

-- Witness-valued sections over arbitrary covered coordinates.
theorem k11Glue {I X : Type} (cover : I → X → Prop) (all : ∀ x, ∃ i, cover i x)
    (piece : ∀ i x, cover i x → k11Joint env rules l)
    (agree : ∀ i j x (a0 : cover i x) (b0 : cover j x), piece i x a0 = piece j x b0) :
    ∃! sectionData : X → k11Joint env rules l,
      ∀ i x (hx : cover i x), sectionData x = piece i x hx := by
  let choose := fun x => Classical.choose (all x)
  have hit : ∀ x, cover (choose x) x := fun x => Classical.choose_spec (all x)
  refine ⟨fun x => piece (choose x) x (hit x),?_,?_⟩
  · intro i x hx
    exact agree (choose x) i x (hit x) hx
  · intro other ho
    funext x
    exact ho (choose x) x (hit x)

end LocalThirteenCellQuotient
end
end Kuu.F112.Physical

#print axioms Kuu.F112.Physical.k11JointCost
#print axioms Kuu.F112.Physical.k11Read
#print axioms Kuu.F112.Physical.k11Distinct
#print axioms Kuu.F112.Physical.k11FiberDescent
#print axioms Kuu.F112.Physical.k11Observed
#print axioms Kuu.F112.Physical.k11Glue
