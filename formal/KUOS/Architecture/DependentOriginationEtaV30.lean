import KUOS.Architecture.DependentOriginationEtaV29

/-! Empty descent and exact stack tests on groupoid sites.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV30
open CategoryTheory Opposite
open scoped CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV29
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationExactHigherAdmissibleV4_50

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u v w a b

section Site
variable {K : Type u} [Category.{v} K]
  (F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) (S : K)

theorem emptyDescent :
    Nonempty (F.DescentData (X := fun _ : Empty => S) (fun _ => 𝟙 S) ≌ Discrete Unit) := by
  let f : ∀ _ : Empty, S ⟶ S := fun _ => 𝟙 S
  let D : F.DescentData (X := fun _ : Empty => S) f :=
    { obj i := i.elim
      hom _ _ i _ _ _ _ _ := i.elim
      pullHom_hom _ _ _ _ _ _ i _ _ _ _ _ _ _ _ _ := i.elim
      hom_self _ _ i _ _ := i.elim
      hom_comp _ _ i _ _ _ _ _ _ _ _ := i.elim }
  let L := (Functor.const (F.DescentData (X := fun _ : Empty => S) f)).obj
    (Discrete.mk ())
  let R := (Functor.const (Discrete Unit)).obj D
  have uniq {X Y : F.DescentData (X := fun _ : Empty => S) f} (p q : X ⟶ Y) : p = q := by
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    exact i.elim
  let arrow := fun (X Y : F.DescentData (X := fun _ : Empty => S) f) =>
    (show X ⟶ Y from { hom := fun i => i.elim, comm := by intro _ _ i; exact i.elim })
  refine ⟨CategoryTheory.Equivalence.mk L R ?_ ?_⟩
  · exact NatIso.ofComponents (fun X =>
      { hom := arrow X D
        inv := arrow D X
        hom_inv_id := uniq _ _
        inv_hom_id := uniq _ _ }) (by intros; apply uniq)
  · exact NatIso.ofComponents (fun _ => Discrete.eqToIso (Subsingleton.elim _ _))
      (by intros; apply Subsingleton.elim)

theorem emptyComparison :
    (F.toDescentData (X := fun _ : Empty => S) (fun _ => 𝟙 S)).IsEquivalence ↔
      Nonempty (F.obj (.mk (op S)) ≌ Discrete Unit) := by
  let G := F.toDescentData (X := fun _ : Empty => S) (fun _ => 𝟙 S)
  obtain ⟨e⟩ := emptyDescent F S
  constructor
  · intro h
    letI : G.IsEquivalence := h
    exact ⟨G.asEquivalence.trans e⟩
  · rintro ⟨d⟩
    let t : d.functor ≅ G ⋙ e.functor :=
      NatIso.ofComponents (fun _ => Discrete.eqToIso (Subsingleton.elim _ _))
        (by intros; apply Subsingleton.elim)
    letI : (G ⋙ e.functor).IsEquivalence := Functor.isEquivalence_of_iso t
    exact cancelDescentPostcomp G e.functor

theorem emptySieveTest :
    F.IsStackFor (⊥ : Presieve S) ↔ Nonempty (F.obj (.mk (op S)) ≌ Discrete Unit) := by
  let f : ∀ _ : Empty, S ⟶ S := fun _ => 𝟙 S
  have h := F.isStackFor_ofArrows_iff (X := fun _ : Empty => S) f
  rw [Presieve.ofArrows_of_isEmpty] at h
  exact h.trans (emptyComparison F S)

variable (J : GrothendieckTopology K)

theorem forcedTerminal (h : F.IsStack J) (hc : (⊥ : Sieve S) ∈ J S) :
    Nonempty (F.obj (.mk (op S)) ≌ Discrete Unit) := by
  letI : F.IsStack J := h
  exact (emptySieveTest F S).mp (F.isStackFor' (⊥ : Sieve S) hc)

/-- Arbitrary topology on a groupoid, including the chaotic topology. -/
theorem groupoidStackTest (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g) :
    F.IsStack J ↔ ∀ X : K, (⊥ : Sieve X) ∈ J X →
      Nonempty (F.obj (.mk (op X)) ≌ Discrete Unit) := by
  refine ⟨fun h X => forcedTerminal F X J h, ?_⟩
  intro h
  apply Pseudofunctor.IsStack.of_isStackFor
  intro X R hR
  by_cases ht : R = ⊤
  · subst R
    letI : F.IsStack (⊥ : GrothendieckTopology K) := isStackBot F
    exact F.isStackFor' (⊤ : Sieve X) ((⊥ : GrothendieckTopology K).top_mem X)
  · have hb : R = ⊥ := by
      apply le_bot_iff.mp
      intro Y g hg
      letI := hi g
      exact (ht ((Sieve.generate_sieve R).symm.trans
        (Sieve.generate_of_contains_isSplitEpi (R := R.arrows) g hg))).elim
    subst R
    exact (emptySieveTest F X).mpr (h X hR)

end Site

section Atlas
variable {L : Type u} [Category.{v} L] (A : RefinementAtlas.{u,v,w} L)

/-- All pullbacks of empty charts, with the original covariant orientation. -/
theorem emptyCoverIff (hi : ∀ {X Y : L} (g : X ⟶ Y), IsIso g) (Y : L) :
    (⊥ : Sieve (op Y)) ∈ A.generatedTopology (op Y) ↔
      ∃ X : L, (¬ Nonempty (A.Index X)) ∧ Nonempty (X ⟶ Y) := by
  let P := fun Z : Lᵒᵖ => ∃ X : L, (¬ Nonempty (A.Index X)) ∧ Nonempty (X ⟶ unop Z)
  let J : GrothendieckTopology Lᵒᵖ :=
    { sieves := fun Z => {R | R = ⊤ ∨ P Z}
      top_mem' := fun _ => Or.inl rfl
      pullback_stable' := by
        intro X Z R g h
        rcases h with rfl | ⟨T, ht, ⟨k⟩⟩
        · exact Or.inl Sieve.pullback_top
        · exact Or.inr ⟨T, ht, ⟨k ≫ g.unop⟩⟩
      transitive' := by
        intro X R hr T h
        rcases hr with rfl | p
        · have a := h (Y := X) (f := 𝟙 X) (by trivial)
          rw [Sieve.pullback_id] at a
          exact a
        · exact Or.inr p }
  have le : A.generatedTopology ≤ J := by
    change A.precoverage.toGrothendieck ≤ J
    apply Precoverage.toGrothendieck_le_iff_le_toPrecoverage.mpr
    intro Z R hR
    change R = A.presieveAt Z at hR
    subst R
    rw [GrothendieckTopology.mem_toPrecoverage_iff]
    by_cases hx : Nonempty (A.Index (unop Z))
    · obtain ⟨i⟩ := hx
      letI := hi (A.toChart (unop Z) i)
      exact Or.inl (Sieve.generate_of_contains_isSplitEpi (R := A.presieveAt Z)
        (A.toChart (unop Z) i).op (Presieve.ofArrows.mk i))
    · exact Or.inr ⟨unop Z, hx, ⟨𝟙 _⟩⟩
  constructor
  · intro h
    have k : (⊥ : Sieve (op Y)) ∈ J (op Y) := le _ h
    exact Or.resolve_left k bot_ne_top
  · rintro ⟨X, hx, ⟨g⟩⟩
    letI : IsEmpty (A.Index X) := ⟨fun i => hx ⟨i⟩⟩
    have t := A.generate_presieveAt_mem_generatedTopology (op X)
    change Sieve.generate (Presieve.ofArrows (fun i : A.Index X => op (A.chart X i))
      (fun i => (A.toChart X i).op)) ∈ A.generatedTopology (op X) at t
    rw [Presieve.ofArrows_of_isEmpty, Sieve.generate_bot] at t
    simpa only [Sieve.pullback_bot] using A.generatedTopology.pullback_stable g.op t

theorem atlasStackTest (hi : ∀ {X Y : L} (g : X ⟶ Y), IsIso g)
    (F : Pseudofunctor (LocallyDiscrete ((Lᵒᵖ)ᵒᵖ)) Cat.{a,b}) :
    F.IsStack A.generatedTopology ↔
      ∀ X : L, (¬ Nonempty (A.Index X)) → ∀ Y : L, (X ⟶ Y) →
        Nonempty (F.obj (.mk (op (op Y))) ≌ Discrete Unit) := by
  have io : ∀ {X Y : Lᵒᵖ} (g : X ⟶ Y), IsIso g := by
    intro X Y g
    letI := hi g.unop
    exact inferInstanceAs (IsIso g.unop.op)
  rw [groupoidStackTest F A.generatedTopology io]
  constructor
  · intro h X hx Y g
    exact h (op Y) ((emptyCoverIff A hi Y).mpr ⟨X, hx, ⟨g⟩⟩)
  · intro h Z hz
    obtain ⟨X, hx, ⟨g⟩⟩ := (emptyCoverIff A hi (unop Z)).mp hz
    exact h X hx (unop Z) g
end Atlas

theorem admissibleFibreTest {C : Type u} [Category.{u} C] (W : MorphismProperty C)
    (A : RefinementAtlas.{u,u,u} (LocalizedContext W))
    (hi : ∀ {X Y : LocalizedContext W} (g : X ⟶ Y), IsIso g)
    (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))
    (H : HigherLocalizationFactorization (W := W) R) :
    IsHigherDependentOriginationAdmissible (W := W) A R ↔
      ∀ X : LocalizedContext W, (¬ Nonempty (A.Index X)) →
        ∀ Y : LocalizedContext W, (X ⟶ Y) →
          Nonempty (H.lift.obj (.mk (op (op Y))) ≌ Discrete Unit) :=
  (testLift W A R H).trans (atlasStackTest A hi H.lift)

end
#print axioms emptyDescent
#print axioms emptyComparison
#print axioms emptySieveTest
#print axioms forcedTerminal
#print axioms groupoidStackTest
#print axioms emptyCoverIff
#print axioms atlasStackTest
#print axioms admissibleFibreTest
end KUOS.Architecture.DependentOriginationEtaV30
