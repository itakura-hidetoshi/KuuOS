import KUOS.Architecture.TwoTruthsReobservationV1

/-! Reobservation v2. A lossless discrete stack for the six fields of an
aligned v7.10 projection presentation. No quotient on ambient stacks.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.TwoTruthsReobservationV2
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.TwoTruthsReobservationV1

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 12000000

structure Row where
  projection : String
  schema : String
  certificate : String
  state : String
  localDigest : String
  normalized : String

def observe (x : Row) : Option String :=
  if x.state = "observed" then some x.normalized else none

variable {n m : Nat} (old fresh : Fin (n+2) → Row)
  (claim : String) (rebuild : String → String) (carrier : String)

/-- The v1 numerical test is run after validation and ID alignment. -/
def packetGate : Bool :=
  gate (observe ∘ old) (observe ∘ fresh) claim rebuild carrier

theorem packetIff :
    packetGate old fresh claim rebuild carrier = true ↔
      (∀ i, observe (old i) = none ∨ observe (fresh i) = observe (old i)) ∧
      (∀ i, observe (fresh i) = some claim) ∧ rebuild claim = carrier :=
  gateIff (observe ∘ old) (observe ∘ fresh) claim rebuild carrier

theorem missingBlocks (i : Fin (n+2)) (h : (fresh i).state ≠ "observed") :
    packetGate old fresh claim rebuild carrier ≠ true := by
  apply noPromotion (observe ∘ old) (observe ∘ fresh) claim rebuild carrier
  exact Or.inl ⟨i, if_neg h⟩

noncomputable section
universe u v w a b

/-- Constant transport keeps the projection label, even under a change
of the ambient context. Only use this model for a fixed common schema. -/
def rowSystem (K : Type a) [Category.{b} K] :
    Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{max a b,max a b} where
  obj _ := Cat.of (Discrete (ULift.{max a b} Row))
  map _ := 𝟙 _
  map₂ _ := 𝟙 _
  map₂_id _ := by apply repCellExt
  map₂_comp _ _ := by apply repCellExt
  mapId _ := Iso.refl _
  mapComp _ _ := by
    apply repCatIso
    intro i
    rfl
  map₂_whisker_left := by intros; apply repCellExt
  map₂_whisker_right _ _ := by apply repCellExt
  map₂_associator _ _ _ := by apply repCellExt
  map₂_left_unitor _ := by apply repCellExt
  map₂_right_unitor _ := by apply repCellExt

variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x)) (c : C)

def rowStack :
    DependentOriginationCompletion2.{u,v,w,max u v,max u v} (W := W) A :=
  ⟨rowSystem (LocalizedContext W)ᵒᵖ, isStackOfGroupoid A hi hn (rowSystem (LocalizedContext W)ᵒᵖ)⟩

abbrev RowArrow := ((eta W A hi hn).obj ⟨c⟩ ⟶ rowStack W A hi hn)

def encode (x : Row) : RowArrow W A hi hn c :=
  (etaEvaluation W A hi hn c (rowStack W A hi hn)).inverse.obj
    (Discrete.mk (ULift.up x))

def decode (s : RowArrow W A hi hn c) : Row :=
  ((etaEvaluation W A hi hn c (rowStack W A hi hn)).functor.obj s).as.down

theorem decodeEncode (x : Row) : decode W A hi hn c (encode W A hi hn c x) = x := by
  let e := etaEvaluation W A hi hn c (rowStack W A hi hn)
  exact congrArg (fun y : ULift.{max u v} Row => y.down)
    (Discrete.eq_of_hom (α := ULift.{max u v} Row)
      (e.counitIso.app (Discrete.mk (ULift.up x))).hom)

def encodeDecode (s : RowArrow W A hi hn c) :
    encode W A hi hn c (decode W A hi hn c s) ≅ s :=
  (etaEvaluation W A hi hn c (rowStack W A hi hn)).unitIso.symm.app s

theorem arrowIsoIff (x y : Row) :
    Nonempty (encode W A hi hn c x ≅ encode W A hi hn c y) ↔ x = y := by
  constructor
  · rintro ⟨i⟩
    have h : decode W A hi hn c (encode W A hi hn c x) =
        decode W A hi hn c (encode W A hi hn c y) :=
      congrArg (fun z : ULift.{max u v} Row => z.down)
        (Discrete.eq_of_hom (α := ULift.{max u v} Row)
          ((etaEvaluation W A hi hn c (rowStack W A hi hn)).functor.map i.hom))
    simpa only [decodeEncode] using h
  · rintro rfl
    exact ⟨Iso.refl _⟩

def transported {I J : Type} (r : J → I) (p : I → Row) (j : J) : Row :=
  (((familyMap (A := Cat.of (RowArrow W A hi hn c))
    (B := Cat.of (Discrete (ULift.{max u v} Row))) r
    (etaEvaluation W A hi hn c (rowStack W A hi hn)).functor.toCatHom).toFunctor.obj
      (encode W A hi hn c ∘ p)) j).as.down

theorem transportRow {I J : Type} (r : J → I) (p : I → Row) (j : J) :
    transported W A hi hn c r p j = p (r j) :=
  decodeEncode W A hi hn c (p (r j))

/-- Both families are constructed, including the former observations.
The decoder forgets metadata only at the final comparison. -/
theorem packetEtaIff (r : Fin (m+2) → Fin (n+2)) (hr : Function.Surjective r) :
    packetGate (transported W A hi hn c r old) (transported W A hi hn c r fresh)
      claim rebuild carrier = true ↔ packetGate old fresh claim rebuild carrier = true := by
  have e : transported W A hi hn c r old = old ∘ r :=
    funext (transportRow W A hi hn c r old)
  rw [e]
  let readRow := fun x : Discrete (ULift.{max u v} Row) => observe x.as.down
  have t := etaGateIff (observe ∘ old) claim rebuild carrier W A hi hn c
    (rowStack W A hi hn) r hr (encode W A hi hn c ∘ fresh) readRow
  have f : (fun i => observe (decode W A hi hn c (encode W A hi hn c (fresh i)))) =
      observe ∘ fresh := by
    funext i
    exact congrArg observe (decodeEncode W A hi hn c (fresh i))
  exact t.trans (iff_of_eq (congrArg
    (fun rows => gate (observe ∘ old) rows claim rebuild carrier = true) f))

end
#print axioms Row
#print axioms observe
#print axioms packetGate
#print axioms packetIff
#print axioms missingBlocks
#print axioms rowSystem
#print axioms rowStack
#print axioms RowArrow
#print axioms encode
#print axioms decode
#print axioms decodeEncode
#print axioms encodeDecode
#print axioms arrowIsoIff
#print axioms transported
#print axioms transportRow
#print axioms packetEtaIff
end KUOS.Architecture.TwoTruthsReobservationV2
