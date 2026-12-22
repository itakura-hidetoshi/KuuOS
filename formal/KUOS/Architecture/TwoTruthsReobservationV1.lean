import KUOS.Architecture.DependentOriginationEtaV31

/-! Two truths v7.11, finite reobservation after validation of the chart table.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Rows are aligned by projection ID. None denotes absence of observed evidence.
The normalized value, carrier reconstruction and claim are separate inputs.
No injectivity of reconstruction, equality of local representatives, or
identification of higher arrows is required. -/
namespace KUOS.Architecture.TwoTruthsReobservationV1
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV31

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 8000000

variable {n : Nat} (old fresh : Fin (n+2) → Option String)
  (claim : String) (rebuild : String → String) (carrier : String)

/-- Executable comparison on validated endpoints claiming stable status. -/
def gate : Bool :=
  decide ((∀ i, old i = none ∨ fresh i = old i) ∧
    (∀ i, fresh i = some claim) ∧ rebuild claim = carrier)

theorem gateIff :
    gate old fresh claim rebuild carrier = true ↔
      (∀ i, old i = none ∨ fresh i = old i) ∧
      (∀ i, fresh i = some claim) ∧ rebuild claim = carrier := by
  unfold gate
  simp only [decide_eq_true_eq]

/-- The pairwise test and reconstruction at any anchor are equivalent
to the diagonal test. The anchor may be chosen after reading the table. -/
theorem anchorIff (a : Fin (n+2)) :
    gate old fresh claim rebuild carrier = true ↔
      (∀ i, old i = none ∨ fresh i = old i) ∧
      (∀ i j, fresh i = fresh j) ∧ fresh a = some claim ∧
      rebuild claim = carrier := by
  rw [gateIff]
  constructor
  · rintro ⟨t, h, r⟩
    exact ⟨t, fun i j => (h i).trans (h j).symm, h a, r⟩
  · rintro ⟨t, h, e, r⟩
    exact ⟨t, fun i => (h i a).trans e, r⟩

theorem uniqueGluing (h : gate old fresh claim rebuild carrier = true) :
    ∃! d : String, (∀ i, fresh i = some d) ∧
      (∀ i, old i = none ∨ old i = some d) ∧ rebuild d = carrier := by
  obtain ⟨t, e, r⟩ := (gateIff old fresh claim rebuild carrier).mp h
  refine ⟨claim, ⟨e, fun i => (t i).imp_right (fun p => p.symm.trans (e i)), r⟩, ?_⟩
  intro d hd
  exact Option.some.inj ((hd.1 0).symm.trans (e 0))

theorem noPromotion (h : (∃ i, fresh i = none) ∨
    (∃ i j, fresh i ≠ fresh j) ∨
    (∃ i d, old i = some d ∧ fresh i ≠ some d)) :
    gate old fresh claim rebuild carrier ≠ true := by
  intro ok
  obtain ⟨t, e, _⟩ := (gateIff old fresh claim rebuild carrier).mp ok
  rcases h with ⟨i, hi⟩ | ⟨i, j, hij⟩ | ⟨i, d, ho, hn⟩
  · cases hi.symm.trans (e i)
  · exact hij ((e i).trans (e j).symm)
  · rcases t i with ht | ht
    · cases ht.symm.trans ho
    · exact hn (ht.trans ho)

/-- v31 reindexing by a surjective family preserves and reflects the gate.
Repetition and reordering cannot hide an incompatible projection. -/
theorem refinementIff {m : Nat} (r : Fin (m+2) → Fin (n+2)) (hr : Function.Surjective r) :
    gate (old ∘ r) (fresh ∘ r) claim rebuild carrier = true ↔
      gate old fresh claim rebuild carrier = true := by
  rw [gateIff, gateIff]
  constructor
  · rintro ⟨t, e, k⟩
    refine ⟨?_, ?_, k⟩
    · intro i
      obtain ⟨j, rfl⟩ := hr i
      exact t j
    · intro i
      obtain ⟨j, rfl⟩ := hr i
      exact e j
  · rintro ⟨t, e, k⟩
    exact ⟨fun j => t (r j), fun j => e (r j), k⟩

noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x)) (c : C)
  (X : DependentOriginationCompletion2.{u,v,w,max u v,max u v} (W := W) A)

/-- Actual v31 family transport along the v4 evaluation functor computes
identity-chart readout. The decoder is supplied by the representation. -/
theorem etaReadout {I J : Type} (r : J → I) (s : I → ((eta W A hi hn).obj ⟨c⟩ ⟶ X)) (j : J) :
    ((familyMap (A := Cat.of ((eta W A hi hn).obj ⟨c⟩ ⟶ X)) (B := ((higherStackObjectVal (W := W) A X).obj ⟨op (op (W.Q.obj c))⟩)) r
      (etaEvaluation W A hi hn c X).functor.toCatHom).toFunctor.obj s) j =
      ((s (r j)).hom.app ⟨op (op (W.Q.obj c))⟩).toFunctor.obj
        (Discrete.mk (𝟙 (W.Q.obj c))) :=
  etaEvaluation_obj W A hi hn c X (s (r j))

theorem etaGateIff {m : Nat} (r : Fin (m+2) → Fin (n+2)) (hr : Function.Surjective r)
    (s : Fin (n+2) → ((eta W A hi hn).obj ⟨c⟩ ⟶ X)) (readout : ((higherStackObjectVal (W := W) A X).obj ⟨op (op (W.Q.obj c))⟩) → Option String) :
    gate (old ∘ r)
      (fun j => readout (((familyMap (A := Cat.of ((eta W A hi hn).obj ⟨c⟩ ⟶ X)) (B := ((higherStackObjectVal (W := W) A X).obj ⟨op (op (W.Q.obj c))⟩)) r
        (etaEvaluation W A hi hn c X).functor.toCatHom).toFunctor.obj s) j))
      claim rebuild carrier = true ↔
    gate old (fun i => readout (((s i).hom.app ⟨op (op (W.Q.obj c))⟩).toFunctor.obj
      (Discrete.mk (𝟙 (W.Q.obj c))))) claim rebuild carrier = true := by
  let f := fun i : Fin (n+2) => readout (((s i).hom.app ⟨op (op (W.Q.obj c))⟩).toFunctor.obj
    (Discrete.mk (𝟙 (W.Q.obj c))))
  refine Iff.trans ?_ (refinementIff old f claim rebuild carrier r hr)
  have e : (fun j => readout (((familyMap
      (A := Cat.of ((eta W A hi hn).obj ⟨c⟩ ⟶ X))
      (B := (higherStackObjectVal (W := W) A X).obj ⟨op (op (W.Q.obj c))⟩) r
      (etaEvaluation W A hi hn c X).functor.toCatHom).toFunctor.obj s) j)) = f ∘ r := by
    funext j
    exact congrArg readout (etaReadout W A hi hn c X r s j)
  rw [e]

end
#print axioms gate
#print axioms gateIff
#print axioms anchorIff
#print axioms uniqueGluing
#print axioms noPromotion
#print axioms refinementIff
#print axioms etaReadout
#print axioms etaGateIff
end KUOS.Architecture.TwoTruthsReobservationV1
