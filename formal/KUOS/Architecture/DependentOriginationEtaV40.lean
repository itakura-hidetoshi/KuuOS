import KUOS.Architecture.DependentOriginationEtaV39

/-! Fixed objects, essential image and empty-cover obstructions for stackification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV40
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV39

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 32000000
noncomputable section
universe u v a b
variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)
variable (F G : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})

def UnitFixed : Prop :=
  ∃ e : Bicategory.Equivalence F ((stackMonad J hi).data.T.obj F),
    e.hom = (stackMonad J hi).data.η.app F

theorem fixedPointwise :
    UnitFixed J hi F ↔ ∀ X, ((diagonal J F).app X).toFunctor.IsEquivalence :=
  promote_iff (diagonal J F)

theorem stackOfEquivalence (e : Bicategory.Equivalence F G) (h : G.IsStack J) :
    F.IsStack J :=
  stackOfPointwise e.hom (componentEquivalence e) J h

theorem stackIffFixed : F.IsStack J ↔ UnitFixed J hi F := by
  constructor
  · intro h
    exact ⟨fixed J F h, rfl⟩
  · rintro ⟨e, _⟩
    exact stackOfEquivalence J F (reflectSystem J F) e (stackResult J F hi)

theorem fixedIffEquivalent :
    UnitFixed J hi F ↔ Nonempty (Bicategory.Equivalence F (reflectSystem J F)) := by
  constructor
  · rintro ⟨e, _⟩
    exact ⟨e⟩
  · rintro ⟨e⟩
    exact (stackIffFixed J hi F).mp
      (stackOfEquivalence J F _ e (stackResult J F hi))

theorem fixedIffImage :
    UnitFixed J hi F ↔ ∃ A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b},
      Nonempty (Bicategory.Equivalence F ((stackMonad J hi).data.T.obj A)) := by
  constructor
  · intro h
    exact ⟨F, (fixedIffEquivalent J hi F).mp h⟩
  · rintro ⟨A, ⟨e⟩⟩
    exact (stackIffFixed J hi F).mp
      (stackOfEquivalence J F (reflectSystem J A) e (stackResult J A hi))

theorem reflectedFixed : UnitFixed J hi ((stackMonad J hi).data.T.obj F) :=
  (stackIffFixed J hi _).mp (stackResult J F hi)

theorem fixedIffEmpty :
    UnitFixed J hi F ↔ ∀ X : K, (⊥ : Sieve X) ∈ J X →
      Nonempty (F.obj (.mk (op X)) ≌ Discrete Unit) :=
  (stackIffFixed J hi F).symm.trans (groupoidStackTest F J hi)

theorem obstruction :
    ¬ UnitFixed J hi F ↔ ∃ X : K, (⊥ : Sieve X) ∈ J X ∧
      ¬ Nonempty (F.obj (.mk (op X)) ≌ Discrete Unit) := by
  rw [fixedIffEmpty]
  constructor
  · intro h
    obtain ⟨X, hx⟩ := not_forall.mp h
    obtain ⟨hc, hn⟩ := not_forall.mp hx
    exact ⟨X, hc, hn⟩
  · rintro ⟨X, hc, hn⟩ h
    exact hn (h X hc)

theorem failedComponent :
    ¬ UnitFixed J hi F ↔ ∃ X : LocallyDiscrete Kᵒᵖ,
      (⊥ : Sieve X.as.unop) ∈ J X.as.unop ∧
      ¬ ((diagonal J F).app X).toFunctor.IsEquivalence := by
  rw [fixedPointwise, not_forall]
  constructor
  · rintro ⟨X, h⟩
    refine ⟨X, ?_, h⟩
    by_contra hn
    exact h (liveEquivalence J F X ⟨hn⟩)
  · rintro ⟨X, _, h⟩
    exact ⟨X, h⟩

def fixedHom (h : UnitFixed J hi G) :
    (((stackMonad J hi).data.T.obj F) ⟶ G) ≌ (F ⟶ G) :=
  stackHomEquivalence J F G ((stackIffFixed J hi G).mpr h)

theorem fixedPrecomp (h : UnitFixed J hi G) :
    (Bicategory.precomp G ((stackMonad J hi).data.η.app F)).IsEquivalence :=
  (fixedHom J hi F G h).isEquivalence_functor

end
#print axioms UnitFixed
#print axioms fixedPointwise
#print axioms stackOfEquivalence
#print axioms stackIffFixed
#print axioms fixedIffEquivalent
#print axioms fixedIffImage
#print axioms reflectedFixed
#print axioms fixedIffEmpty
#print axioms obstruction
#print axioms failedComponent
#print axioms fixedHom
#print axioms fixedPrecomp
end KUOS.Architecture.DependentOriginationEtaV40
