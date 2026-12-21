import KUOS.Architecture.C60PolarDoubleCover
import Mathlib.GroupTheory.SemidirectProduct

/-! The signed polar group as the five phases acted on by the four images.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The split projection to order four differs from the non-split map to D5. -/
namespace KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60StrictPolarReal
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.WuxingCyclicPaths
open Multiplicative
set_option autoImplicit false
set_option maxHeartbeats 8000000
set_option maxRecDepth 16000
noncomputable section

abbrev Five := Multiplicative (ZMod 5)
abbrev Four := Multiplicative (ZMod 4)

def odd (j : ZMod 4) : Bool := decide (j = 1 ∨ j = 3)
def high (j : ZMod 4) : Bool := decide (j = 2 ∨ j = 3)
def index (g : Cover) : ZMod 4 :=
  if g.neg then (if g.base.b then 3 else 2) else (if g.base.b then 1 else 0)

theorem indexBits : ∀ g : Cover, odd (index g) = g.base.b ∧
    high (index g) = g.neg := by decide

theorem indexAdd : ∀ g h : Cover, index (g*h) = index g + index h := by decide

theorem phaseLaw (g h : Cover) :
    (g*h).base.a = g.base.a + signAct (odd (index g)) h.base.a := by
  rw [(indexBits g).1]
  rfl

def automorphism (j : ZMod 4) : MulAut Five where
  toFun x := ofAdd (signAct (odd j) x.toAdd)
  invFun x := ofAdd (signAct (odd j) x.toAdd)
  left_inv x := by
    change ofAdd (signAct (odd j) (signAct (odd j) x.toAdd)) = x
    cases odd j <;> simp [signAct]
  right_inv x := by
    change ofAdd (signAct (odd j) (signAct (odd j) x.toAdd)) = x
    cases odd j <;> simp [signAct]
  map_mul' x y := by
    change ofAdd (signAct (odd j) (x.toAdd + y.toAdd)) =
      ofAdd (signAct (odd j) x.toAdd + signAct (odd j) y.toAdd)
    cases odd j <;> simp [signAct, add_comm]

theorem composeSigns : ∀ (j k : ZMod 4) (a : FivePhase),
    signAct (odd (j+k)) a = signAct (odd j) (signAct (odd k) a) := by decide

def phi : Four →* MulAut Five where
  toFun j := automorphism j.toAdd
  map_one' := by
    apply MulEquiv.ext
    intro x
    rfl
  map_mul' j k := by
    apply MulEquiv.ext
    intro x
    exact congrArg ofAdd (composeSigns j.toAdd k.toAdd x.toAdd)

abbrev Product54 := SemidirectProduct Five Four phi

theorem inversion (x : Five) : phi (ofAdd 1) x = x⁻¹ := by rfl

theorem actionKernel (j : ZMod 4) :
    phi (ofAdd j) = 1 ↔ j = 0 ∨ j = 2 := by
  constructor
  · intro h
    have test : signAct (odd j) 1 = 1 := congrArg
      (fun f : MulAut Five => (f (ofAdd 1)).toAdd) h
    exact (show ∀ k : ZMod 4, signAct (odd k) 1 = 1 → k = 0 ∨ k = 2 by decide) j test
  · rintro (rfl | rfl) <;> apply MulEquiv.ext <;> intro x <;> rfl

def pack (a : FivePhase) (j : ZMod 4) : Cover :=
  ⟨⟨a, odd j⟩, high j⟩

theorem unpack : ∀ (a : FivePhase) (j : ZMod 4), index (pack a j) = j := by decide

theorem packIndex : ∀ g : Cover, pack g.base.a (index g) = g := by decide

def coordinates : Cover ≃* Product54 where
  toFun g := ⟨ofAdd g.base.a, ofAdd (index g)⟩
  invFun u := pack u.left.toAdd u.right.toAdd
  left_inv g := packIndex g
  right_inv := by
    rintro ⟨a,j⟩
    change (⟨a, ofAdd (index (pack a.toAdd j.toAdd))⟩ : Product54) = ⟨a,j⟩
    rw [unpack]
    rfl
  map_mul' g h := by
    apply SemidirectProduct.ext
    · exact congrArg ofAdd (phaseLaw g h)
    · exact congrArg ofAdd (indexAdd g h)

theorem factors : coordinates step = (⟨ofAdd 1,1⟩ : Product54) ∧
    coordinates turn = (⟨1,ofAdd 1⟩ : Product54) ∧
    coordinates central = (⟨1,ofAdd 2⟩ : Product54) := by
  exact ⟨rfl,rfl,rfl⟩

theorem powers : ∀ (i : Fin 5) (j : Fin 4),
    pack (i.val : ZMod 5) (j.val : ZMod 4) = step^i.val * turn^j.val := by decide

theorem uniqueNormal (g : Cover) : ∃! ij : Fin 5 × Fin 4,
    g = step^ij.1.val * turn^ij.2.val := by
  obtain ⟨i,j,h⟩ := normal g
  refine ⟨(i,j),h,?_⟩
  rintro ⟨a,b⟩ hab
  have same := hab.symm.trans h
  exact (show ∀ (a : Fin 5) (b : Fin 4) (i : Fin 5) (j : Fin 4),
    step^a.val * turn^b.val = step^i.val * turn^j.val → (a,b) = (i,j) by decide) a b i j same

def fourProjection : Cover →* Four :=
  SemidirectProduct.rightHom.comp coordinates.toMonoidHom

def fourSection : Four →* Cover :=
  coordinates.symm.toMonoidHom.comp SemidirectProduct.inr

theorem splitting (j : Four) : fourProjection (fourSection j) = j := by
  change (coordinates (coordinates.symm (SemidirectProduct.inr j))).right = j
  rw [coordinates.apply_symm_apply]
  rfl

theorem distinctExtensions :
    (∃ s : Four →* Cover, ∀ j, fourProjection (s j) = j) ∧
    ¬ ∃ s : D5 →* Cover, ∀ g, down (s g) = g :=
  ⟨⟨fourSection,splitting⟩,nonsplit⟩

theorem forgetSign (g : Cover) :
    down g = ⟨(coordinates g).left.toAdd, odd (fourProjection g).toAdd⟩ := by
  change g.base = ⟨g.base.a,odd (index g)⟩
  rw [(indexBits g).1]

def positions : ZMod 4 ≃ C60FourImage where
  toFun j := imageOf (pack 0 j)
  invFun i := index (rep i)
  left_inv := by
    change ∀ j : ZMod 4, index (rep (imageOf (pack 0 j))) = j
    decide
  right_inv := by
    change ∀ i, imageOf (pack 0 (index (rep i))) = i
    decide

theorem readImage (g : Cover) : positions (fourProjection g).toAdd = imageOf g := by
  change imageOf (pack 0 (index g)) = imageOf g
  exact (imageFibres _ _).mpr ⟨(indexBits g).2,(indexBits g).1⟩

theorem imageTranslation (g : Cover) (j : ZMod 4) :
    rotate g (positions j) = positions ((fourProjection g).toAdd + j) := by
  change rotate g (imageOf (pack 0 j)) = positions (index g + j)
  rw [← imageEquivariant, ← readImage]
  change positions (index (g * pack 0 j)) = _
  rw [indexAdd, unpack]

theorem phaseKernel (g : Cover) :
    fourProjection g = 1 ↔ ∃ i : Fin 5, g = step^i.val := by
  rw [← imageKernel]
  constructor
  · intro h i
    obtain ⟨j,rfl⟩ := positions.surjective i
    rw [imageTranslation,h]
    change positions (0+j) = positions j
    rw [zero_add]
  · intro h
    have e := h (positions 0)
    rw [imageTranslation, add_zero] at e
    exact congrArg ofAdd (positions.injective e)

theorem signedReturn (c : Bool) (u : KUOS.Architecture.C60PolarEquivariance.State) :
    run c (fourSection (ofAdd 2)) u = (u.1,u.2.1,-u.2.2) :=
  signAction c u

#print axioms indexBits
#print axioms indexAdd
#print axioms phaseLaw
#print axioms composeSigns
#print axioms inversion
#print axioms actionKernel
#print axioms unpack
#print axioms packIndex
#print axioms factors
#print axioms powers
#print axioms uniqueNormal
#print axioms splitting
#print axioms distinctExtensions
#print axioms forgetSign
#print axioms readImage
#print axioms imageTranslation
#print axioms phaseKernel
#print axioms signedReturn

end
end KUOS.Architecture.C60PolarSemidirect
