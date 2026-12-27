import K11Joint
import K12Site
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


open KUOS.Architecture.DependentOriginationEtaV126 (observe)
variable [Fintype (k11Joint env rules l)]

def k12Path (i : k11Joint env rules l) (pos : 0 < k5Occurrences i.2.val) :
    KanshoK4.Paths env p := ⟨l,(k10Live env (rules i.1) l i.2 pos).1⟩

def k12Arrow (i : k11Joint env rules l) :=
  (observe (K7Site.generatedJ env p) (K12Site.space (k11Alphabet env rules l) env p)
    (Set.univ : Set (KanshoK4.Paths env p))).map
      (K12Site.write (k11Alphabet env rules l) env p (k11Index env rules l i))

theorem k12Faith (path : KanshoK4.Paths env p) :
    Function.Injective (k12Arrow env rules l) :=
  k11Observed env rules l (K12Site.space (k11Alphabet env rules l) env p) (K12Site.charted (k11Alphabet env rules l) env p)
    (a0 := K12Site.topPoint (k11Alphabet env rules l) env p) (b0 := K12Site.topPoint (k11Alphabet env rules l) env p)
    (K12Site.write (k11Alphabet env rules l) env p) (K12Site.faithful (k11Alphabet env rules l) env p path)

theorem k12Internal (i : k11Joint env rules l) (pos : 0 < k5Occurrences i.2.val) :
    Function.Injective (k12Arrow env rules l) ∧ ¬ IsIso (k12Arrow env rules l i) := by
  let path := k12Path env rules l i pos
  exact ⟨k12Faith env rules l path,
    K12Site.irreversible (k11Alphabet env rules l) env p path (k11Index env rules l i)⟩

theorem k12Decode (path : KanshoK4.Paths env p) (i : k11Joint env rules l) :
    Option.map (k11Index env rules l).symm
      (K12Site.read (k11Alphabet env rules l) env p path (K12Site.write (k11Alphabet env rules l) env p (k11Index env rules l i))) =
        some i := by
  rw [K12Site.recover,Option.map_some,Equiv.symm_apply_apply]

theorem k12Missing (path : KanshoK4.Paths env p) (i : k11Joint env rules l)
    (available : k11Joint env rules l → Prop) :
    (∃ j, available j ∧ k12Arrow env rules l j = k12Arrow env rules l i) ↔ available i := by
  constructor
  · rintro ⟨j,hj,eq⟩
    exact (k12Faith env rules l path eq) ▸ hj
  · exact fun h0 => ⟨i,h0,rfl⟩

end LocalThirteenCellQuotient
end
end Kuu.F112.Physical

#print axioms Kuu.F112.Physical.k12Faith
#print axioms Kuu.F112.Physical.k12Internal
#print axioms Kuu.F112.Physical.k12Decode
#print axioms Kuu.F112.Physical.k12Missing
