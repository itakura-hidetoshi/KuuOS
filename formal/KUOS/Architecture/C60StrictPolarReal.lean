import KUOS.Architecture.C60PoleExchange
import KUOS.Architecture.QiProcessTensorLocalRealYinYangGeometryV2_4

/-! Strict C60 realization of the v5.170 polar and four-image statements.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The sign is relative to a chart. The four flags are incidences, not square faces.
The two real structures are conjugate-linear involutions, not both field maps. -/
namespace KUOS.Architecture.C60StrictPolarReal
open Kuu.F112.Physical
open KUOS.Architecture.C60PoleExchange
set_option autoImplicit false
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section

inductive C60PolarEnd | north | south
  deriving DecidableEq, Repr, Fintype

def c60PolarOpposite : C60PolarEnd → C60PolarEnd
  | .north => .south
  | .south => .north

theorem c60PolarOpposite_involutive :
    Function.Involutive c60PolarOpposite := by
  intro p
  cases p <;> rfl

def center : C60PolarEnd → Vertex
  | .north => .north
  | .south => .south

def c60PolarPentagon (p : C60PolarEnd) : Polygon := .pentagon (center p)

theorem center_exchange (p : C60PolarEnd) :
    center (c60PolarOpposite p) = pole (center p) := by cases p <;> rfl

theorem c60PolarPentagons_distinct :
    c60PolarPentagon .north ≠ c60PolarPentagon .south := by decide

theorem polarDart (p : C60PolarEnd) (d : Dart) :
    dartOnFace (flipDart d) (c60PolarPentagon (c60PolarOpposite p)) ↔
      dartOnFace d (c60PolarPentagon p) := by
  change (flipDart d).endpoint = center (c60PolarOpposite p) ↔ d.endpoint = center p
  rw [endpoint, center_exchange, poleTwice.injective.eq_iff]

/-- κ₊(z)=conj(z), κ₋(z)=−conj(z), chosen relationally
at the two real poles. In particular this is NOT z↦±z
and does not assert poles have absolute intrinsic polarity. -/
def c60PolarComplexConjugation
    (chart : Bool) (pole : C60PolarEnd) (z : ℂ) : ℂ :=
  if chart == (pole == .north) then star z
  else -star z

/-- Both local complex conjugations square to identity;
a polar frame can be reversed without altering involutivity. -/
theorem c60PolarComplexConjugation_involutive
    (chart : Bool) (pole : C60PolarEnd) :
    Function.Involutive (c60PolarComplexConjugation chart pole) := by
  intro z
  cases chart <;> cases pole <;>
    simp [c60PolarComplexConjugation]

/-- The exact ORIGINAL KuuOS v2.4 LocalRealFrame interface,
now instantiated on the physical north/south C60 pentagons
with an honest complex conjugate-involutive structure. -/
def c60PolarLocalRealFrame
    (chart : Bool) (pole : C60PolarEnd) : LocalRealFrame ℂ where
  conjugation := c60PolarComplexConjugation chart pole
  involutive := c60PolarComplexConjugation_involutive chart pole

/-- Flipping the chosen C60 pole swaps local complex real
structures by a MINUS SIGN. This is a comparison between
frames, not a fixed intrinsic Yin/Yang material assignment. -/
theorem c60PolarFlip_changesConjugation
    (chart : Bool) (pole : C60PolarEnd) (z : ℂ) :
    c60PolarComplexConjugation chart (c60PolarOpposite pole) z =
      -c60PolarComplexConjugation chart pole z := by
  cases chart <;> cases pole <;>
    simp [c60PolarComplexConjugation, c60PolarOpposite]

/-- Original KuuOS v2.4 Yang/Yin ±1 projection formula
relative to the CHOSEN local real involution. -/
def c60PolarYangProjection
    (chart : Bool) (pole : C60PolarEnd) (z : ℂ) : ℂ :=
  (z + c60PolarComplexConjugation chart pole z) / 2

def c60PolarYinProjection
    (chart : Bool) (pole : C60PolarEnd) (z : ℂ) : ℂ :=
  (z - c60PolarComplexConjugation chart pole z) / 2

theorem c60PolarProjections_reconstruct
    (chart : Bool) (pole : C60PolarEnd) (z : ℂ) :
    c60PolarYangProjection chart pole z +
      c60PolarYinProjection chart pole z = z := by
  unfold c60PolarYangProjection c60PolarYinProjection
  ring

/-- Swap North/South and the two original Yin/Yang projector
roles EXCHANGE, without asserting any pole is forever Yin or Yang. -/
theorem c60PolarFlip_exchangesProjections
    (chart : Bool) (pole : C60PolarEnd) (z : ℂ) :
    c60PolarYangProjection chart (c60PolarOpposite pole) z =
      c60PolarYinProjection chart pole z := by
  rw [c60PolarYangProjection, c60PolarYinProjection,
    c60PolarFlip_changesConjugation]
  ring

theorem c60PolarFlip_exchangesOtherProjection
    (chart : Bool) (pole : C60PolarEnd) (z : ℂ) :
    c60PolarYinProjection chart (c60PolarOpposite pole) z =
      c60PolarYangProjection chart pole z := by
  rw [c60PolarYinProjection, c60PolarYangProjection,
    c60PolarFlip_changesConjugation]
  ring

theorem chartAndPole (c : Bool) (p : C60PolarEnd) (z : ℂ) :
    c60PolarComplexConjugation (!c) (c60PolarOpposite p) z =
      c60PolarComplexConjugation c p z := by cases c <;> cases p <;> rfl

theorem conjugateScalar (c : Bool) (p : C60PolarEnd) (a z : ℂ) :
    c60PolarComplexConjugation c p (a*z) =
      star a * c60PolarComplexConjugation c p z := by
  unfold c60PolarComplexConjugation
  split <;> simp [star_mul, mul_comm]

theorem conjugationAdd (c : Bool) (p : C60PolarEnd) (a z : ℂ) :
    c60PolarComplexConjugation c p (a+z) =
      c60PolarComplexConjugation c p a + c60PolarComplexConjugation c p z := by
  unfold c60PolarComplexConjugation
  split <;> simp [add_comm]

theorem polarEigen (c : Bool) (p : C60PolarEnd) (z : ℂ) :
    c60PolarComplexConjugation c p (c60PolarYangProjection c p z) =
      c60PolarYangProjection c p z ∧
    c60PolarComplexConjugation c p (c60PolarYinProjection c p z) =
      -c60PolarYinProjection c p z := by
  let k := c60PolarComplexConjugation c p
  let a := c60PolarYangProjection c p z
  let b := c60PolarYinProjection c p z
  have ha : a+a = z+k z := by unfold a c60PolarYangProjection k; ring
  have hb : b+b = z+(-k z) := by unfold b c60PolarYinProjection k; ring
  have h₁ := congrArg k ha
  have h₂ := congrArg k hb
  have hn : k (-k z) = -z := by
    unfold k
    cases c <;> cases p <;> simp [c60PolarComplexConjugation]
  have add : ∀ u v, k (u+v) = k u+k v := conjugationAdd c p
  have inv : k (k z) = z := c60PolarComplexConjugation_involutive c p z
  rw [add, add, inv] at h₁
  rw [add, add, hn] at h₂
  change k a = a ∧ k b = -b
  constructor
  · apply mul_left_cancel₀ (show (2 : ℂ) ≠ 0 by norm_num)
    linear_combination h₁ - ha
  · apply mul_left_cancel₀ (show (2 : ℂ) ≠ 0 by norm_num)
    linear_combination h₂ + hb

theorem polarIdempotents (c : Bool) (p : C60PolarEnd) (z : ℂ) :
    let a := c60PolarYangProjection c p z
    let b := c60PolarYinProjection c p z
    c60PolarYangProjection c p a = a ∧ c60PolarYinProjection c p b = b ∧
    c60PolarYangProjection c p b = 0 ∧ c60PolarYinProjection c p a = 0 := by
  obtain ⟨ha,hb⟩ := polarEigen c p z
  dsimp only
  unfold c60PolarYangProjection c60PolarYinProjection at *
  rw [ha,hb]
  exact ⟨by ring, by ring, by ring, by ring⟩

/-- 四象: the two-step differentiation of a local Yin/Yang
distinction, one bit for source endpoint, one for incident face. -/
inductive C60FourImage
  | taiyin | shaoyin | shaoyang | taiyang
  deriving DecidableEq, Repr, Fintype

def c60FourImageOfFlags : Bool × Bool → C60FourImage
  | (false,false) => .taiyin
  | (false,true)  => .shaoyin
  | (true,false)  => .shaoyang
  | (true,true)   => .taiyang

theorem c60FourImageOfFlags_bijective :
    Function.Bijective c60FourImageOfFlags := by decide

def corner (e : Edge) (ij : Bool × Bool) : Dart × Polygon :=
  (if ij.1 then (edgeEndpoints e).2 else (edgeEndpoints e).1, faceAt e ij.2)

theorem corner_incident (e : Edge) (ij : Bool × Bool) :
    dartOnFace (corner e ij).1 (corner e ij).2 := by
  obtain ⟨i,j⟩ := ij
  have h := edgeFace_endpoints e _ (each_edge_on_faces e j)
  cases i
  · exact h.1
  · exact h.2

theorem corner_injective : ∀ (e : Edge) (a b : Bool × Bool),
    corner e a = corner e b → a = b := by decide

def flagsEquiv : (Bool × Bool) ≃ C60FourImage :=
  Equiv.ofBijective c60FourImageOfFlags c60FourImageOfFlags_bijective

def c60FourImageActualFlag (e : Edge) (image : C60FourImage) : Dart × Polygon :=
  corner e (flagsEquiv.symm image)

theorem c60FourImageActualFlag_incident (e : Edge) (image : C60FourImage) :
    dartOnFace (c60FourImageActualFlag e image).1 (c60FourImageActualFlag e image).2 :=
  corner_incident e _

theorem c60FourImageActualFlag_injective (e : Edge) :
    Function.Injective (c60FourImageActualFlag e) :=
  fun _ _ h => flagsEquiv.symm.injective (corner_injective e _ _ h)

theorem c60FourImage_card : Fintype.card C60FourImage = 4 := by decide

theorem physicalCount : Fintype.card (Edge × C60FourImage) = 360 := by
  rw [Fintype.card_prod, edge_card, c60FourImage_card]

#print axioms c60PolarOpposite_involutive
#print axioms center_exchange
#print axioms c60PolarPentagons_distinct
#print axioms polarDart
#print axioms c60PolarComplexConjugation_involutive
#print axioms c60PolarFlip_changesConjugation
#print axioms c60PolarProjections_reconstruct
#print axioms c60PolarFlip_exchangesProjections
#print axioms c60PolarFlip_exchangesOtherProjection
#print axioms chartAndPole
#print axioms conjugateScalar
#print axioms conjugationAdd
#print axioms polarEigen
#print axioms polarIdempotents
#print axioms c60FourImageOfFlags_bijective
#print axioms corner_incident
#print axioms corner_injective
#print axioms c60FourImageActualFlag_incident
#print axioms c60FourImageActualFlag_injective
#print axioms c60FourImage_card
#print axioms physicalCount

end
end KUOS.Architecture.C60StrictPolarReal
