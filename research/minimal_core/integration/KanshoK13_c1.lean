import K5Five
import K12Site
namespace Kuu.F112.Physical

open CategoryTheory
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 8192
set_option maxHeartbeats 96000000
noncomputable section

variable {D E : Type} [Category.{0} D] [Category.{0} E]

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


open KanshoK4 K7Site
open KUOS.Architecture.DependentOriginationEtaV126 (observe)
variable (env : KanshoK3.Env)
section Encode
variable (r0 : Polygon) (T : Type)
def k13Write (i : T) :=
  (observe (generatedJ env r0) (K12Site.space T env r0)
    (Set.univ : Set (Paths env r0))).map (K12Site.write T env r0 i)
abbrev k13Image := Set.range (k13Write env r0 T)
def k13Encode (i : T) : k13Image env r0 T := ⟨k13Write env r0 T i,i,rfl⟩
def k13Read (m : k13Image env r0 T) : T := Classical.choose m.property

theorem k13Sound (m : k13Image env r0 T) :
    k13Encode env r0 T (k13Read env r0 T m) = m :=
  Subtype.ext (Classical.choose_spec m.property)

theorem k13Recover (path : Paths env r0) (i : T) :
    k13Read env r0 T (k13Encode env r0 T i) = i := by
  apply K12Site.retained T env r0 path
  exact congrArg Subtype.val (k13Sound env r0 T (k13Encode env r0 T i))

theorem k13Unique (path : Paths env r0) (m : k13Image env r0 T) :
    ∃! i, k13Write env r0 T i = m.val :=
  ⟨k13Read env r0 T m,Classical.choose_spec m.property,
    fun _ h0 => K12Site.retained T env r0 path (h0.trans (Classical.choose_spec m.property).symm)⟩
end Encode

variable {W : NativeK5StructuralTwelveCell p H K}
-- The operation is on the observed image. The middle boundary must match.
def k13Join (left : k13Image env p (NativeK5StructuralThirteenCell p U V)) (right : k13Image env p (NativeK5StructuralThirteenCell p V W)) :
    k13Image env p (NativeK5StructuralThirteenCell p U W) :=
  k13Encode env p (NativeK5StructuralThirteenCell p U W)
    (.trans (k13Read env p (NativeK5StructuralThirteenCell p U V) left) (k13Read env p (NativeK5StructuralThirteenCell p V W) right))

theorem k13Hom (path : Paths env p) (i : NativeK5StructuralThirteenCell p U V) (j : NativeK5StructuralThirteenCell p V W) :
    k13Join env (k13Encode env p (NativeK5StructuralThirteenCell p U V) i) (k13Encode env p (NativeK5StructuralThirteenCell p V W) j) =
      k13Encode env p (NativeK5StructuralThirteenCell p U W) (.trans i j) := by
  unfold k13Join
  rw [k13Recover env p _ path,k13Recover env p _ path]

theorem k13Reflect (path : Paths env p) (left : k13Image env p (NativeK5StructuralThirteenCell p U V))
    (right : k13Image env p (NativeK5StructuralThirteenCell p V W)) :
    k13Read env p (NativeK5StructuralThirteenCell p U W) (k13Join env left right) =
      .trans (k13Read env p (NativeK5StructuralThirteenCell p U V) left) (k13Read env p (NativeK5StructuralThirteenCell p V W) right) :=
  k13Recover env p _ path _

theorem k13Inject (path : Paths env p) :
    Function.Injective (k13Encode env p (NativeK5StructuralThirteenCell p U V)) := by
  intro i j eq
  exact (k13Recover env p _ path i).symm.trans
    ((congrArg (k13Read env p (NativeK5StructuralThirteenCell p U V)) eq).trans (k13Recover env p _ path j))
end LocalThirteenCellQuotient
end
end Kuu.F112.Physical

#print axioms Kuu.F112.Physical.k13Sound
#print axioms Kuu.F112.Physical.k13Recover
#print axioms Kuu.F112.Physical.k13Unique
#print axioms Kuu.F112.Physical.k13Hom
#print axioms Kuu.F112.Physical.k13Reflect
#print axioms Kuu.F112.Physical.k13Inject
