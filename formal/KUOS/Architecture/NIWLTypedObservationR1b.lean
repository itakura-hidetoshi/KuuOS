import KUOS.Architecture.QiC60MixedBiadjunctionV7_90
import KUOS.Architecture.DependentOriginationEtaV107

/-!
NIWL R1b candidate: faithful typed C60 comparison and dependent-origination
memory layout for a NON-EFFECT observation packet. The packet retains the
original root label and the complete selected higher cell. This is a formal
interface only, not a Python refinement, runtime activation, or grant.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
namespace KUOS.Architecture.NIWLR1b
open CategoryTheory
open scoped CategoryTheory.Bicategory
open KUOS.Architecture.QiC60SharedEdgeV789
open KUOS.Architecture.QiC60SharedEdgeV790
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV104
open KUOS.Architecture.DependentOriginationEtaV105
open KUOS.Architecture.DependentOriginationEtaV107
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000

noncomputable section
universe u w v t r

variable {a b : Fin 9}
variable (P Q : SelectedV789Vertex a b)
variable (X Y : SelectedV789Hom P Q)

/-- The comparison is the actual fully faithful selected mixed-cell map.
No shadow, untyped path, or extra quotient is substituted for it. -/
def higherCellEquiv :
    (X ⟶ Y) ≃
      ((selectedV789Forget P Q).obj X ⟶ (selectedV789Forget P Q).obj Y) where
  toFun := (selectedV789Forget P Q).map
  invFun := selectedV789Cell P Q X Y
  left_inv _ := selectedV789Ext P Q rfl
  right_inv _ := rfl

theorem higherCellReflect (f g : X ⟶ Y)
    (h : (selectedV789Forget P Q).map f = (selectedV789Forget P Q).map g) :
    f = g := selectedV789Ext P Q h

variable {C : Type u} [Category.{u} C]
variable (W : MorphismProperty C)
variable (J : GrothendieckTopology (LocalizedContext W))
variable (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
variable (Root : Type r)

/-- Root labels, selected higher cells, and dependent signals are independent
fields. Root-label equality is not a source-authentication receipt. -/
abbrev ObservationPacket :=
  Root × ((X ⟶ Y) × Signal W J)

/-- Reversible recoding retains the full typed cell and root, while the
signal splits into kept, old loss and incremental loss. -/
def packetLayout (A B : List (GrothendieckTopology (LocalizedContext W))) :=
  Equiv.prodCongr (Equiv.refl Root)
    (Equiv.prodCongr (higherCellEquiv P Q X Y) (staged W J hi A B))

theorem packetRoundTrip (A B : List (GrothendieckTopology (LocalizedContext W)))
    (p : ObservationPacket P Q X Y W J Root) :
    (packetLayout P Q X Y W J hi Root A B).symm
      (packetLayout P Q X Y W J hi Root A B p) = p :=
  (packetLayout P Q X Y W J hi Root A B).symm_apply_apply p

theorem packetInjective (A B : List (GrothendieckTopology (LocalizedContext W)))
    (p q : ObservationPacket P Q X Y W J Root)
    (h : packetLayout P Q X Y W J hi Root A B p =
      packetLayout P Q X Y W J hi Root A B q) : p = q :=
  (packetLayout P Q X Y W J hi Root A B).injective h

theorem packetRootPreserved (A B : List (GrothendieckTopology (LocalizedContext W)))
    (p : ObservationPacket P Q X Y W J Root) :
    (packetLayout P Q X Y W J hi Root A B p).1 = p.1 := rfl

/-- A deliberately scoped forgetting candidate. The original cell and
root are unchanged; signal loss is precisely the existing Eta105 operation. -/
def packetForget (A B : List (GrothendieckTopology (LocalizedContext W)))
    (p : ObservationPacket P Q X Y W J Root) :
    ObservationPacket P Q X Y W J Root :=
  (p.1, p.2.1, forgetExtra W J hi A B p.2.2)

theorem packetForgetWitness
    (A B : List (GrothendieckTopology (LocalizedContext W)))
    (p : ObservationPacket P Q X Y W J Root) :
    (packetForget P Q X Y W J hi Root A B p).1 = p.1 ∧
    (packetForget P Q X Y W J hi Root A B p).2.1 = p.2.1 :=
  ⟨rfl, rfl⟩

/-- Under a fixed original root and cell, the observer-preserving forgetting
test is EXACTLY the existing eta condition. It is not authorization to erase. -/
theorem packetSafeForget (A B : List (GrothendieckTopology (LocalizedContext W)))
    {D : Type w} {O : D → Type t}
    (watch : Root → (X ⟶ Y) → ∀ i, Signal W J → O i)
    (root : Root) (cell : X ⟶ Y) :
    (∀ i s, watch root cell i (forgetExtra W J hi A B s) = watch root cell i s) ↔
      ∃ decode : ∀ i, Retained W J (A ++ B) → Lost W J A → O i,
        ∀ i s, decode i (keepPart W J hi (A ++ B) s) (memory W J hi A s) =
          watch root cell i s :=
  safeForget W J hi A B (watch root cell)

/-- Bounded reobservation on the actual typed packet; every response
branch is an obligation as in Eta107, not only a favorable trajectory. -/
theorem packetBoundedIff {Ask : Type w} {Reply : Ask → Type v} {D : Type t}
    (rel : ∀ q, ObservationPacket P Q X Y W J Root → Reply q → Prop)
    (goal : ObservationPacket P Q X Y W J Root → D)
    (n : ℕ) (S : ObservationPacket P Q X Y W J Root → Prop)
    (live : ∃ p, S p) :
    win rel goal n S ↔ ∃ p, within n p ∧ solves rel goal S p :=
  boundedIff rel goal n S live

/-- Irrecoverable common-response obstruction on distinctly demanded
typed packets. The theorem makes no inverse available by assumption. -/
theorem packetCommonObstruction {Ask : Type w} {Reply : Ask → Type v} {D : Type t}
    (rel : ∀ q, ObservationPacket P Q X Y W J Root → Reply q → Prop)
    (goal : ObservationPacket P Q X Y W J Root → D)
    (p q : ObservationPacket P Q X Y W J Root)
    (diff : goal p ≠ goal q)
    (shared : ∀ ask, ∃ reply, rel ask p reply ∧ rel ask q reply)
    (strategy : Plan Reply D) :
    correct rel goal strategy p → correct rel goal strategy q → False :=
  commonObstruction rel goal p q diff shared strategy

end
#print axioms higherCellEquiv
#print axioms higherCellReflect
#print axioms ObservationPacket
#print axioms packetLayout
#print axioms packetRoundTrip
#print axioms packetInjective
#print axioms packetRootPreserved
#print axioms packetForget
#print axioms packetForgetWitness
#print axioms packetSafeForget
#print axioms packetBoundedIff
#print axioms packetCommonObstruction
end KUOS.Architecture.NIWLR1b
