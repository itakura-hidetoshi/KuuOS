import KUOS.Architecture.DependentOriginationEtaV3
import KUOS.DependentOriginationHigherStackCarrierV2_9
import KUOS.DependentOriginationSourceComplementsGroupoidV3_57
import Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo
import Mathlib.CategoryTheory.Bicategory.Adjunction.Basic

/-!
# The covariant representable unit of the localized stack bicategory

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

The represented variable is contravariant. The test variable is covariant.
We keep the variance change separate from descent and from the comparison
of raw zigzags. Every stack morphism below is an actual strong transformation
with its modifications, wrapped in the induced bicategory of v2.9.
-/

namespace KUOS.Architecture.DependentOriginationEtaV4
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactHigherPresentationSectorV4_50
open KUOS.Architecture.DependentOriginationEtaV3

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

section Representables
universe uR vR

/-- Parallel natural transformations into a discrete fibre agree. -/
theorem repCellExt {I J : Type vR}
    {F G : Cat.of (Discrete I) ⟶ Cat.of (Discrete J)} (m n : F ⟶ G) :
    m = n := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext i
  exact @Subsingleton.elim _ (Discrete.instSubsingletonDiscreteHom (α := J)
    (F.toFunctor.obj i) (G.toFunctor.obj i)) _ _

/-- An objectwise equality gives the corresponding invertible 2-cell. -/
def repCatIso {I J : Type vR}
    {F G : Cat.of (Discrete I) ⟶ Cat.of (Discrete J)}
    (h : ∀ i : I, F.toFunctor.obj (Discrete.mk i) = G.toFunctor.obj (Discrete.mk i)) :
    F ≅ G :=
  Cat.Hom.isoMk (Discrete.natIso (I := I) (F := F.toFunctor) (G := G.toFunctor)
    (fun i => eqToIso (h i.as)))

variable {L : Type uR} [Category.{vR} L]

/-- Postcomposition along an arrow of the double opposite. -/
def repPost (x : L) {t s : LocallyDiscrete (Lᵒᵖ)ᵒᵖ} (f : t ⟶ s) :
    Cat.of (Discrete (x ⟶ t.as.unop.unop)) ⟶ Cat.of (Discrete (x ⟶ s.as.unop.unop)) :=
  (Discrete.functor (fun g : x ⟶ t.as.unop.unop => Discrete.mk (g ≫ f.as.unop.unop))).toCatHom

/-- The covariant hom functor in the test variable, with discrete fibres. -/
def rep (x : L) : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{vR,vR} where
  obj t := Cat.of (Discrete (x ⟶ t.as.unop.unop))
  map f := repPost x f
  map₂ {a b f g} e := eqToHom (congrArg (fun h : a ⟶ b => repPost x h)
    (LocallyDiscrete.eq_of_hom e))
  map₂_id _ := by apply repCellExt
  map₂_comp _ _ := by apply repCellExt
  mapId t := by
    apply repCatIso
    intro g
    exact congrArg Discrete.mk (Category.comp_id g)
  mapComp f g := by
    apply repCatIso
    intro h
    exact congrArg Discrete.mk (Category.assoc h f.as.unop.unop g.as.unop.unop).symm
  map₂_whisker_left _ _ := by apply repCellExt
  map₂_whisker_right _ _ := by apply repCellExt
  map₂_associator _ _ _ := by apply repCellExt
  map₂_left_unitor _ := by apply repCellExt
  map₂_right_unitor _ := by apply repCellExt

/-- Precomposition reverses the representing argument. -/
def repMap {x y : L} (f : y ⟶ x) : rep x ⟶ rep y where
  app t := (Discrete.functor
    (fun g : x ⟶ t.as.unop.unop => Discrete.mk (f ≫ g))).toCatHom
  naturality g := by
    apply repCatIso
    intro h
    exact congrArg Discrete.mk (Category.assoc f h g.as.unop.unop).symm
  naturality_naturality _ := by apply repCellExt
  naturality_id _ := by apply repCellExt
  naturality_comp _ _ := by apply repCellExt

/-- Thinness is derived only for modifications between representables. -/
theorem repModExt {x y : L} {a b : rep x ⟶ rep y} (m n : a ⟶ b) :
    m = n := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro t
  apply repCellExt

/-- Componentwise equality suffices to construct a modification isomorphism. -/
def repModIso {x y : L} {a b : rep x ⟶ rep y}
    (h : ∀ (t : LocallyDiscrete (Lᵒᵖ)ᵒᵖ) (g : x ⟶ t.as.unop.unop),
      (a.app t).toFunctor.obj (Discrete.mk g) = (b.app t).toFunctor.obj (Discrete.mk g)) :
    a ≅ b := by
  refine Pseudofunctor.StrongTrans.isoMk
    (fun t => repCatIso (F := a.app t) (G := b.app t) (h t)) ?_
  intro t s f
  apply repCellExt

end Representables

section IdentityDescent
open KUOS.Architecture.DependentOriginationEtaV3
universe uS vS uD vD
variable {K : Type uS} [Category.{vS} K]
  (F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{vD,uD}) (S : K)

/-- Evaluation at the unique chart of the identity cover. -/
def identityChartEval :
    F.DescentData (X := fun _ : Unit => S) (fun _ => 𝟙 S) ⥤ F.obj (.mk (op S)) where
  obj D := D.obj ()
  map φ := φ.hom ()
  map_id _ := rfl
  map_comp _ _ := rfl

theorem identityChartEvalFaithful : (identityChartEval F S).Faithful where
  map_injective {D E φ ψ} h := by
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    cases i
    exact h

/-- A map at the unique chart respects every overlap. Both legs over a
given base arrow coincide, so the descent self-identity applies. -/
theorem identityChartEvalFull : (identityChartEval F S).Full where
  map_surjective {D E} φ := by
    refine ⟨{ hom := fun _ => φ, comm := ?_ }, rfl⟩
    intro Y q i j a b ha hb
    cases i
    cases j
    change a ≫ 𝟙 S = q at ha
    change b ≫ 𝟙 S = q at hb
    have hab : a = b :=
      (Category.comp_id a).symm.trans (ha.trans (hb.symm.trans (Category.comp_id b)))
    subst b
    rw [D.hom_self q (i := ()) a ha, E.hom_self q (i := ()) a ha,
      Category.comp_id, Category.id_comp]

/-- Descent for the identity cover in an arbitrary Cat-valued pseudofunctor.
After fully faithful evaluation the comparison is the pseudofunctor unit. -/
theorem identityChartEquivalence :
    (F.toDescentData (X := fun _ : Unit => S) (fun _ => 𝟙 S)).IsEquivalence := by
  letI := identityChartEvalFull F S
  letI := identityChartEvalFaithful F S
  let e : F.toDescentData (X := fun _ : Unit => S) (fun _ => 𝟙 S) ⋙
      identityChartEval F S ≅ 𝟭 (F.obj (.mk (op S))) :=
    Cat.Hom.toNatIso (F.mapId (.mk (op S)))
  letI : (F.toDescentData (X := fun _ : Unit => S) (fun _ => 𝟙 S) ⋙
      identityChartEval F S).IsEquivalence := Functor.isEquivalence_of_iso e.symm
  exact cancelDescentPostcomp _ (identityChartEval F S)

/-- The only covering sieve for the bottom topology is maximal. Its
descent condition can be tested on the singleton identity family. -/
theorem isStackBot : F.IsStack (⊥ : GrothendieckTopology K) := by
  apply Pseudofunctor.IsStack.of_isStackFor
  intro X R hR
  rw [GrothendieckTopology.bot_covering] at hR
  subst R
  let f : ∀ _ : Unit, X ⟶ X := fun _ => 𝟙 X
  have he : Sieve.generate (⊤ : Sieve X).arrows =
      Sieve.generate (Presieve.ofArrows (fun _ : Unit => X) f) := by
    rw [Sieve.generate_sieve]
    exact (Sieve.generate_of_contains_isSplitEpi (R := Presieve.ofArrows
      (fun _ : Unit => X) f) (𝟙 X) (Presieve.ofArrows.mk ())).symm
  exact (F.isStackFor_iff_of_sieve_eq he).mpr
    ((F.isStackFor_ofArrows_iff (X := fun _ : Unit => X) f).mpr (identityChartEquivalence F X))

end IdentityDescent

section AtlasTopology
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
universe ua va wa uD vD
variable {L : Type ua} [Category.{va} L] (A : RefinementAtlas.{ua,va,wa} L)

/-- Sharp criterion on the original covariant atlas. A maximal generated
sieve means that the identity factors through a single chart on the opposite
site, hence some covariant chart has a retraction. -/
theorem generatedTopologyBotIffRetract :
    A.generatedTopology = ⊥ ↔
      ∀ X, ∃ (i : A.Index X) (p : A.chart X i ⟶ X), A.toChart X i ≫ p = 𝟙 X := by
  constructor
  · intro h X
    have hX := A.generate_presieveAt_mem_generatedTopology (op X)
    rw [h, GrothendieckTopology.bot_covering, ← Sieve.id_mem_iff_eq_top] at hX
    obtain ⟨_, p, _, ⟨i⟩, e⟩ := hX
    refine ⟨i, p.unop, ?_⟩
    simpa using congrArg Quiver.Hom.unop e
  · intro h
    refine le_antisymm ?_ bot_le
    change A.precoverage.toGrothendieck ≤ ⊥
    apply Precoverage.toGrothendieck_le_iff_le_toPrecoverage.mpr
    intro X R hR
    change R = A.presieveAt X at hR
    subst R
    rw [GrothendieckTopology.mem_toPrecoverage_iff, GrothendieckTopology.bot_covering,
      ← Sieve.id_mem_iff_eq_top]
    obtain ⟨i, p, e⟩ := h (unop X)
    refine ⟨_, p.op, (A.toChart (unop X) i).op, Presieve.ofArrows.mk i, ?_⟩
    apply Quiver.Hom.unop_inj
    simpa using e

theorem generatedTopologyBotIffNonempty
    (hiso : ∀ {X Y : L} (f : X ⟶ Y), IsIso f) :
    A.generatedTopology = ⊥ ↔ ∀ X, Nonempty (A.Index X) := by
  rw [generatedTopologyBotIffRetract]
  constructor
  · intro h X
    obtain ⟨i, _, _⟩ := h X
    exact ⟨i⟩
  · intro h X
    obtain ⟨i⟩ := h X
    letI := hiso (A.toChart X i)
    exact ⟨i, inv (A.toChart X i), IsIso.hom_inv_id _⟩

theorem isStackOfRetracts
    (h : ∀ X, ∃ (i : A.Index X) (p : A.chart X i ⟶ X), A.toChart X i ≫ p = 𝟙 X)
    (F : Pseudofunctor (LocallyDiscrete ((Lᵒᵖ)ᵒᵖ)) Cat.{vD,uD}) :
    F.IsStack A.generatedTopology := by
  rw [(generatedTopologyBotIffRetract A).mpr h]
  exact isStackBot F

theorem isStackOfGroupoid
    (hiso : ∀ {X Y : L} (f : X ⟶ Y), IsIso f)
    (hne : ∀ X, Nonempty (A.Index X))
    (F : Pseudofunctor (LocallyDiscrete ((Lᵒᵖ)ᵒᵖ)) Cat.{vD,uD}) :
    F.IsStack A.generatedTopology := by
  rw [(generatedTopologyBotIffNonempty A hiso).mpr hne]
  exact isStackBot F

end AtlasTopology

section EmptyTest
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
universe ue ve we de
variable {L : Type ue} [Category.{ve} L] (A : RefinementAtlas.{ue,ve,we} L)

/-- A single test system for the necessity of nonempty covering families. -/
def emptySystem (K : Type ue) [Category.{ve} K] :
    Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{de,de} where
  obj _ := Cat.of (Discrete (ULift.{de} Empty))
  map _ := 𝟙 _
  map₂ _ := 𝟙 _
  map₂_id _ := by apply repCellExt
  map₂_comp _ _ := by apply repCellExt
  mapId _ := Iso.refl _
  mapComp _ _ := by
    apply repCatIso
    intro i
    rfl
  map₂_whisker_left _ _ := by apply repCellExt
  map₂_whisker_right _ _ := by apply repCellExt
  map₂_associator _ _ _ := by apply repCellExt
  map₂_left_unitor _ := by apply repCellExt
  map₂_right_unitor _ := by apply repCellExt

/-- An empty family always carries a descent datum. Effectiveness therefore
forces an object in the root fibre, even before assuming invertible arrows. -/
theorem rootOfEmptyChart
    (F : Pseudofunctor (LocallyDiscrete ((Lᵒᵖ)ᵒᵖ)) Cat.{de,de})
    (h : F.IsStack A.generatedTopology) (X : L) (he : ¬ Nonempty (A.Index X)) :
    Nonempty (F.obj (.mk (op (op X)))) := by
  let U := fun i : A.Index X => op (A.chart X i)
  let f : ∀ i, U i ⟶ op X := fun i => (A.toChart X i).op
  let D : F.DescentData f :=
    { obj i := (he ⟨i⟩).elim
      hom _ _ i _ _ _ _ _ := (he ⟨i⟩).elim
      pullHom_hom _ _ _ _ _ _ i _ _ _ _ _ _ _ _ _ := (he ⟨i⟩).elim
      hom_self _ _ i _ _ := (he ⟨i⟩).elim
      hom_comp _ _ i _ _ _ _ _ _ _ _ := (he ⟨i⟩).elim }
  letI : F.IsStack A.generatedTopology := h
  letI : (F.toDescentData f).IsEquivalence :=
    F.isEquivalence_toDescentData f (A.generate_presieveAt_mem_generatedTopology (op X))
  exact ⟨(F.toDescentData f).objPreimage D⟩

/-- Exact scope of automatic stackness. This tests all systems of the
indicated size, without asserting necessity for an individual representable. -/
theorem allStacksIffNonempty (hiso : ∀ {X Y : L} (f : X ⟶ Y), IsIso f) :
    (∀ F : Pseudofunctor (LocallyDiscrete ((Lᵒᵖ)ᵒᵖ)) Cat.{de,de},
      F.IsStack A.generatedTopology) ↔ ∀ X, Nonempty (A.Index X) := by
  refine ⟨?_, fun h F => isStackOfGroupoid A hiso h F⟩
  intro h X
  by_contra he
  let F : Pseudofunctor (LocallyDiscrete ((Lᵒᵖ)ᵒᵖ)) Cat.{de,de} := emptySystem (Lᵒᵖ)
  obtain ⟨x⟩ := rootOfEmptyChart A F (h F) X he
  change Discrete (ULift.{de} Empty) at x
  exact x.as.down.elim

end EmptyTest

section RepresentableHom
universe uRH vRH
variable {L : Type uRH} [Category.{vRH} L] {x y : L}

/-- Every 2-cell into a discrete fibre induces objectwise equality. -/
theorem repCellObjEq {I J : Type vRH}
    {F G : Cat.of (Discrete I) ⟶ Cat.of (Discrete J)} (m : F ⟶ G) (i : I) :
    F.toFunctor.obj (Discrete.mk i) = G.toFunctor.obj (Discrete.mk i) :=
  Discrete.ext (Discrete.eq_of_hom (α := J) (m.toNatTrans.app (Discrete.mk i)))

/-- A map of representables determines an arrow by evaluation at the identity. -/
def repAtId (a : rep x ⟶ rep y) : y ⟶ x :=
  @Discrete.as (y ⟶ x)
    ((a.app (.mk (op (op x)))).toFunctor.obj (Discrete.mk (𝟙 x)))

theorem repAtIdMap (f : y ⟶ x) : repAtId (repMap f) = f :=
  Category.comp_id f

theorem repAtIdEq {a b : rep x ⟶ rep y} (m : a ⟶ b) : repAtId a = repAtId b :=
  congrArg (@Discrete.as (y ⟶ x)) (repCellObjEq (m.as.app (.mk (op (op x)))) (𝟙 x))

/-- Strong naturality at the test arrow recovers every component. -/
def repAtIso (a : rep x ⟶ rep y) : repMap (repAtId a) ≅ a := by
  apply repModIso
  intro t g
  let q : LocallyDiscrete.mk (op (op x)) ⟶ t := ⟨g.op.op⟩
  have h := repCellObjEq (a.naturality q).inv (𝟙 x)
  change Discrete.mk (repAtId a ≫ g) =
    (a.app t).toFunctor.obj (Discrete.mk (𝟙 x ≫ g)) at h
  rw [Category.id_comp] at h
  exact h

theorem repMapUnique (a : rep x ⟶ rep y) : ∃! f : y ⟶ x, Nonempty (repMap f ≅ a) := by
  refine ⟨repAtId a, ⟨repAtIso a⟩, ?_⟩
  rintro f ⟨e⟩
  exact (repAtIdMap f).symm.trans (repAtIdEq e.hom)

def repHomEval (x y : L) : (rep x ⟶ rep y) ⥤ Discrete (y ⟶ x) where
  obj a := Discrete.mk (repAtId a)
  map m := Discrete.eqToHom' (repAtIdEq m)
  map_id _ := Subsingleton.elim _ _
  map_comp _ _ := Subsingleton.elim _ _

/-- The equivalence acts by the same precomposition used for the unit. -/
def repHomEquiv (x y : L) : CategoryTheory.Equivalence (Discrete (y ⟶ x)) (rep x ⟶ rep y) := by
  refine CategoryTheory.Equivalence.mk
    (Discrete.functor (fun f : y ⟶ x => repMap f)) (repHomEval x y) ?_ ?_
  · apply Discrete.natIso
    intro f
    exact Discrete.eqToIso' (repAtIdMap f.as).symm
  · refine NatIso.ofComponents (fun a => repAtIso a) ?_
    intro a b m
    apply repModExt

end RepresentableHom

section EvaluatingTheRepresentable

universe uy vy
variable {L : Type uy} [Category.{vy} L] (x : L)
  (X : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{vy,vy})

/-- Evaluation at the identity remembers modifications, not just objects. -/
def repEvaluation : (rep x ⟶ X) ⥤ X.obj ⟨op (op x)⟩ where
  obj T := (T.app ⟨op (op x)⟩).toFunctor.obj (Discrete.mk (𝟙 x))
  map m := (m.as.app ⟨op (op x)⟩).toNatTrans.app (Discrete.mk (𝟙 x))
  map_id _ := rfl
  map_comp _ _ := rfl

/-- Reinsert a point of the representable into the domain of the pseudofunctor. -/
def repArrows (a : LocallyDiscrete (Lᵒᵖ)ᵒᵖ) :
    (rep x).obj a ⥤ (LocallyDiscrete.mk (op (op x)) ⟶ a) :=
  Discrete.functor (fun g : x ⟶ a.as.unop.unop => Discrete.mk g.op.op)

/-- The action on one fibre, including the action on transport morphisms. -/
def repAction (z : X.obj ⟨op (op x)⟩) (a : LocallyDiscrete (Lᵒᵖ)ᵒᵖ) :
    (rep x).obj a ⥤ X.obj a where
  obj d := (X.map ((repArrows x a).obj d)).toFunctor.obj z
  map k := (X.map₂ ((repArrows x a).map k)).toNatTrans.app z
  map_id d := by
    rewrite [CategoryTheory.Functor.map_id, X.map₂_id]
    rfl
  map_comp k l := by
    rewrite [CategoryTheory.Functor.map_comp, X.map₂_comp]
    rfl

/-- The structure square of the transformation represented by a point. -/
def repActionSquare (z : X.obj ⟨op (op x)⟩)
    {a b : LocallyDiscrete (Lᵒᵖ)ᵒᵖ} (f : a ⟶ b) :
    (rep x).map f ≫ (repAction x X z b).toCatHom ≅
    (repAction x X z a).toCatHom ≫ X.map f :=
  Cat.Hom.isoMk (Discrete.natIso (I := x ⟶ a.as.unop.unop)
    (F := ((rep x).map f).toFunctor ⋙ repAction x X z b)
    (G := repAction x X z a ⋙ (X.map f).toFunctor)
    (fun d => (Cat.Hom.toNatIso (X.mapComp ((repArrows x a).obj d) f)).app z))

/-- The action of a point on all arrows from the representing object. -/
def repElement (z : X.obj ⟨op (op x)⟩) : rep x ⟶ X where
  app a := (repAction x X z a).toCatHom
  naturality f := repActionSquare x X z f
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (rep x).map₂_id, X.map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext d
    let p := (repArrows x a).obj d
    have e := congrArg (fun t => t.toNatTrans.app z) (X.map₂_right_unitor p)
    change (X.map₂ (ρ_ p).hom).toNatTrans.app z =
      (X.mapComp p (𝟙 a)).hom.toNatTrans.app z ≫
      (X.mapId a).hom.toNatTrans.app ((X.map p).toFunctor.obj z) ≫ 𝟙 _ at e
    have h : (repArrows x a).map (((rep x).mapId a).hom.toNatTrans.app d) =
        (ρ_ p).hom := Subsingleton.elim _ _
    change (X.mapComp p (𝟙 a)).hom.toNatTrans.app z ≫
      (X.mapId a).hom.toNatTrans.app ((X.map p).toFunctor.obj z) =
      (X.map₂ ((repArrows x a).map (((rep x).mapId a).hom.toNatTrans.app d))).toNatTrans.app z ≫
        𝟙 _ ≫ 𝟙 _
    rw [h, e]
    simp only [Category.comp_id]
  naturality_comp {a b c} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext d
    let p := (repArrows x a).obj d
    have e := congrArg (fun t => t.toNatTrans.app z) (X.mapComp_assoc_right_hom p f g)
    change (X.mapComp p (f ≫ g)).hom.toNatTrans.app z ≫
        (X.mapComp f g).hom.toNatTrans.app ((X.map p).toFunctor.obj z) =
      (X.map₂ (α_ p f g).inv).toNatTrans.app z ≫
        (X.mapComp (p ≫ f) g).hom.toNatTrans.app z ≫
        (X.map g).toFunctor.map ((X.mapComp p f).hom.toNatTrans.app z) ≫ 𝟙 _ at e
    have h : (repArrows x c).map (((rep x).mapComp f g).hom.toNatTrans.app d) =
        (α_ p f g).inv := Subsingleton.elim _ _
    change (X.mapComp p (f ≫ g)).hom.toNatTrans.app z ≫
        (X.mapComp f g).hom.toNatTrans.app ((X.map p).toFunctor.obj z) =
      (X.map₂ ((repArrows x c).map
        (((rep x).mapComp f g).hom.toNatTrans.app d))).toNatTrans.app z ≫ 𝟙 _ ≫
      (X.mapComp (p ≫ f) g).hom.toNatTrans.app z ≫ 𝟙 _ ≫
      (X.map g).toFunctor.map ((X.mapComp p f).hom.toNatTrans.app z) ≫ 𝟙 _
    rewrite [h, Category.id_comp, Category.id_comp]
    exact e

/-- Maps of points induce modifications by the ordinary naturality of the compositors. -/
def repElementMap {z w : X.obj ⟨op (op x)⟩} (k : z ⟶ w) :
    repElement x X z ⟶ repElement x X w where
  as := {
    app a := NatTrans.toCatHom₂ (Discrete.natTrans (I := x ⟶ a.as.unop.unop)
      (F := repAction x X z a) (G := repAction x X w a)
      (fun d => (X.map ((repArrows x a).obj d)).toFunctor.map k))
    naturality {a b} f := by
      apply Cat.Hom₂.ext
      apply NatTrans.ext
      funext d
      exact (X.mapComp ((repArrows x a).obj d) f).hom.toNatTrans.naturality k }

/-- Inverse candidate to evaluation. -/
def repExtension : X.obj ⟨op (op x)⟩ ⥤ (rep x ⟶ X) where
  obj := repElement x X
  map k := repElementMap x X k
  map_id z := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext d
    exact (X.map ((repArrows x a).obj d)).toFunctor.map_id z
  map_comp k l := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext d
    exact (X.map ((repArrows x a).obj d)).toFunctor.map_comp k l

/-- Evaluating the extension at the identity acts by the unit of the target pseudofunctor. -/
def repCounit : repExtension x X ⋙ repEvaluation x X ≅ 𝟭 _ :=
  NatIso.ofComponents (fun z => (Cat.Hom.toNatIso (X.mapId ⟨op (op x)⟩)).app z)
    (fun k => (X.mapId ⟨op (op x)⟩).hom.toNatTrans.naturality k)

/-- The canonical transport from an arrow to the result of acting on the identity. -/
def repStart (a : LocallyDiscrete (Lᵒᵖ)ᵒᵖ) (d : (rep x).obj a) :
    d ≅ ((rep x).map ((repArrows x a).obj d)).toFunctor.obj (Discrete.mk (𝟙 x)) :=
  eqToIso (congrArg Discrete.mk (Category.id_comp (@Discrete.as (x ⟶ a.as.unop.unop) d)).symm)

/-- The unit at each test object uses both the identity transport and the original
strong naturality constraint. -/
def repUnitFibre (T : rep x ⟶ X) (a : LocallyDiscrete (Lᵒᵖ)ᵒᵖ) :
    T.app a ≅ ((repExtension x X).obj ((repEvaluation x X).obj T)).app a :=
  Cat.Hom.isoMk (Discrete.natIso (I := x ⟶ a.as.unop.unop)
    (F := (T.app a).toFunctor) (G := repAction x X ((repEvaluation x X).obj T) a)
    (fun d => (T.app a).toFunctor.mapIso (repStart x a d) ≪≫
      (Cat.Hom.toNatIso (T.naturality ((repArrows x a).obj d))).app (Discrete.mk (𝟙 x))))

/-- The component isomorphisms fit together as a modification. -/
def repUnitAt (T : rep x ⟶ X) : T ≅ (repExtension x X).obj ((repEvaluation x X).obj T) := by
  refine Pseudofunctor.StrongTrans.isoMk (repUnitFibre x X T) ?_
  intro a b f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext d
  let p := (repArrows x a).obj d
  let i : (rep x).obj ⟨op (op x)⟩ := Discrete.mk (𝟙 x)
  let r := (repStart x a d).hom
  let s := (repStart x b (((rep x).map f).toFunctor.obj d)).hom
  have h : s ≫ ((rep x).mapComp p f).hom.toNatTrans.app i =
      ((rep x).map f).toFunctor.map r := by
    exact (Discrete.instSubsingletonDiscreteHom (α := x ⟶ b.as.unop.unop) _ _).elim _ _
  have e := congrArg (fun t => t.toNatTrans.app i) (T.naturality_comp p f)
  change (T.naturality (p ≫ f)).hom.toNatTrans.app i ≫
      (X.mapComp p f).hom.toNatTrans.app ((T.app ⟨op (op x)⟩).toFunctor.obj i) =
    (T.app b).toFunctor.map (((rep x).mapComp p f).hom.toNatTrans.app i) ≫ 𝟙 _ ≫
      (T.naturality f).hom.toNatTrans.app (((rep x).map p).toFunctor.obj i) ≫ 𝟙 _ ≫
      (X.map f).toFunctor.map ((T.naturality p).hom.toNatTrans.app i) ≫ 𝟙 _ at e
  have n := (T.naturality f).hom.toNatTrans.naturality r
  change (T.app b).toFunctor.map (((rep x).map f).toFunctor.map r) ≫
      (T.naturality f).hom.toNatTrans.app (((rep x).map p).toFunctor.obj i) =
    (T.naturality f).hom.toNatTrans.app d ≫
      (X.map f).toFunctor.map ((T.app a).toFunctor.map r) at n
  change ((T.app b).toFunctor.map s ≫ (T.naturality (p ≫ f)).hom.toNatTrans.app i) ≫
      (X.mapComp p f).hom.toNatTrans.app ((T.app ⟨op (op x)⟩).toFunctor.obj i) =
    (T.naturality f).hom.toNatTrans.app d ≫
      (X.map f).toFunctor.map
        ((T.app a).toFunctor.map r ≫ (T.naturality p).hom.toNatTrans.app i)
  simp only [Category.id_comp, Category.comp_id] at e
  rw [Category.assoc, e, ← CategoryTheory.Functor.map_comp_assoc, h, ← Category.assoc, n,
    Category.assoc, CategoryTheory.Functor.map_comp]

/-- The unit is natural in the strong transformation, including all non-invertible
modifications. -/
def repUnit : 𝟭 (rep x ⟶ X) ≅ repEvaluation x X ⋙ repExtension x X := by
  refine NatIso.ofComponents (repUnitAt x X) ?_
  intro T U m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext d
  let p := (repArrows x a).obj d
  let i : (rep x).obj ⟨op (op x)⟩ := Discrete.mk (𝟙 x)
  let r := (repStart x a d).hom
  have e := congrArg (fun t => t.toNatTrans.app i) (m.as.naturality p)
  change (m.as.app a).toNatTrans.app (((rep x).map p).toFunctor.obj i) ≫
      (U.naturality p).hom.toNatTrans.app i =
    (T.naturality p).hom.toNatTrans.app i ≫
      (X.map p).toFunctor.map ((m.as.app ⟨op (op x)⟩).toNatTrans.app i) at e
  have n := (m.as.app a).toNatTrans.naturality r
  change (T.app a).toFunctor.map r ≫
      (m.as.app a).toNatTrans.app (((rep x).map p).toFunctor.obj i) =
    (m.as.app a).toNatTrans.app d ≫ (U.app a).toFunctor.map r at n
  change (m.as.app a).toNatTrans.app d ≫
      (U.app a).toFunctor.map r ≫ (U.naturality p).hom.toNatTrans.app i =
    ((T.app a).toFunctor.map r ≫ (T.naturality p).hom.toNatTrans.app i) ≫
      (X.map p).toFunctor.map ((m.as.app ⟨op (op x)⟩).toNatTrans.app i)
  rw [← Category.assoc, ← n, Category.assoc, e, Category.assoc]

/-- Bicategorical Yoneda for these discrete representables, with no groupoid or
stack hypothesis on the target. -/
def repEquivalence : CategoryTheory.Equivalence (rep x ⟶ X) (X.obj ⟨op (op x)⟩) :=
  CategoryTheory.Equivalence.mk (repEvaluation x X) (repExtension x X)
    (repUnit x X) (repCounit x X)

theorem repEquivalence_obj (T : rep x ⟶ X) :
    (repEquivalence x X).functor.obj T =
      (T.app ⟨op (op x)⟩).toFunctor.obj (Discrete.mk (𝟙 x)) := rfl

theorem repEquivalence_map {T U : rep x ⟶ X} (m : T ⟶ U) :
    (repEquivalence x X).functor.map m =
      (m.as.app ⟨op (op x)⟩).toNatTrans.app (Discrete.mk (𝟙 x)) := rfl

end EvaluatingTheRepresentable

section EvaluationComparisons

universe ue ve
variable {L : Type ue} [Category.{ve} L] {x y : L}
  (X : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{ve,ve})

/-- At an arrow, the source comparison needs both ordinary unit laws. -/
def repArrowTransport (f : y ⟶ x) :
    ((repMap f).app ⟨op (op x)⟩).toFunctor.obj (Discrete.mk (𝟙 x)) ≅
    ((rep y).map f.op.op.toLoc).toFunctor.obj (Discrete.mk (𝟙 y)) :=
  eqToIso (congrArg Discrete.mk ((Category.comp_id f).trans (Category.id_comp f).symm))

/-- Precomposition by a represented arrow acts on the evaluated point by the
corresponding functor of the target. -/
def repEvaluationPre (f : y ⟶ x) :
    Bicategory.precomp X (repMap f) ⋙ repEvaluation x X ≅
      repEvaluation y X ⋙ (X.map f.op.op.toLoc).toFunctor := by
  refine NatIso.ofComponents (fun T =>
    (T.app ⟨op (op x)⟩).toFunctor.mapIso (repArrowTransport f) ≪≫
    (Cat.Hom.toNatIso (T.naturality f.op.op.toLoc)).app (Discrete.mk (𝟙 y))) ?_
  intro T U m
  let i : (rep y).obj ⟨op (op y)⟩ := Discrete.mk (𝟙 y)
  let j : (rep y).obj ⟨op (op x)⟩ := Discrete.mk (f ≫ 𝟙 x)
  let r := (repArrowTransport f).hom
  let p := f.op.op.toLoc
  have e := congrArg (fun t => t.toNatTrans.app i) (m.as.naturality p)
  change (m.as.app ⟨op (op x)⟩).toNatTrans.app (((rep y).map p).toFunctor.obj i) ≫
      (U.naturality p).hom.toNatTrans.app i =
    (T.naturality p).hom.toNatTrans.app i ≫
      (X.map p).toFunctor.map ((m.as.app ⟨op (op y)⟩).toNatTrans.app i) at e
  have n := (m.as.app ⟨op (op x)⟩).toNatTrans.naturality r
  change (T.app ⟨op (op x)⟩).toFunctor.map r ≫
      (m.as.app ⟨op (op x)⟩).toNatTrans.app (((rep y).map p).toFunctor.obj i) =
    (m.as.app ⟨op (op x)⟩).toNatTrans.app j ≫ (U.app ⟨op (op x)⟩).toFunctor.map r at n
  change (m.as.app ⟨op (op x)⟩).toNatTrans.app j ≫
      (U.app ⟨op (op x)⟩).toFunctor.map r ≫ (U.naturality p).hom.toNatTrans.app i =
    ((T.app ⟨op (op x)⟩).toFunctor.map r ≫ (T.naturality p).hom.toNatTrans.app i) ≫
      (X.map p).toFunctor.map ((m.as.app ⟨op (op y)⟩).toNatTrans.app i)
  rw [← Category.assoc, ← n, Category.assoc, e, Category.assoc]

/-- Postcomposition by a strong transformation acts by its component on the
representing fibre, including on morphisms of that fibre. -/
def repEvaluationPost (x : L) {Y : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{ve,ve}}
    (S : X ⟶ Y) :
    Bicategory.postcomp (rep x) S ⋙ repEvaluation x Y ≅
      repEvaluation x X ⋙ (S.app ⟨op (op x)⟩).toFunctor := by
  refine NatIso.ofComponents (fun T => Iso.refl
    ((S.app ⟨op (op x)⟩).toFunctor.obj ((repEvaluation x X).obj T))) ?_
  intro T U m
  change (S.app ⟨op (op x)⟩).toFunctor.map ((repEvaluation x X).map m) ≫ 𝟙 _ =
    𝟙 _ ≫ (S.app ⟨op (op x)⟩).toFunctor.map ((repEvaluation x X).map m)
  rw [Category.comp_id, Category.id_comp]

end EvaluationComparisons

section StackYoneda
universe uc vc wc
variable {C : Type uc} [Category.{vc} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uc,max uc vc,wc} (LocalizedContext W))

/-- Only stackness of the representables is needed for this embedding. -/
def RepresentablesDescend : Prop :=
  ∀ x : LocalizedContext W, (rep x).IsStack A.generatedTopology

variable (h : RepresentablesDescend W A)

def stackPoint (x : LocalizedContext W) :
    DependentOriginationCompletion2.{uc,vc,wc,max uc vc,max uc vc} (W := W) A :=
  ⟨rep x, h x⟩

def stackArrow {x y : LocalizedContext W} (f : y ⟶ x) :
    stackPoint W A h x ⟶ stackPoint W A h y :=
  completion2MkHom (W := W) A (X := stackPoint W A h x) (Y := stackPoint W A h y) (repMap f)

theorem stackPointExt {x y : LocalizedContext W}
    {a b : stackPoint W A h x ⟶ stackPoint W A h y} (m n : a ⟶ b) : m = n := by
  apply InducedBicategory.hom₂_ext
  exact repModExt (x := x) (y := y) m.hom n.hom

def stackArrowId (x : LocalizedContext W) :
    stackArrow W A h (𝟙 x) ≅ 𝟙 (stackPoint W A h x) := by
  apply InducedBicategory.isoMk
  refine repModIso (x := x) (y := x) ?_
  intro t g
  exact congrArg Discrete.mk (Category.id_comp g)

def stackArrowComp {x y z : LocalizedContext W} (f : y ⟶ x) (g : z ⟶ y) :
    stackArrow W A h (g ≫ f) ≅ stackArrow W A h f ≫ stackArrow W A h g := by
  apply InducedBicategory.isoMk
  refine repModIso (x := x) (y := z) ?_
  intro t k
  exact congrArg Discrete.mk (Category.assoc g f k)

/-- The native Yoneda pseudofunctor goes out of the opposite localization.
No invertibility hypothesis is needed here. -/
def stackYoneda : Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ)
    (DependentOriginationCompletion2.{uc,vc,wc,max uc vc,max uc vc} (W := W) A) where
  obj t := stackPoint W A h t.as.unop
  map f := stackArrow W A h f.as.unop
  map₂ {a b f g} e := eqToHom (congrArg
    (fun k : a ⟶ b => stackArrow W A h k.as.unop) (LocallyDiscrete.eq_of_hom e))
  map₂_id _ := by apply stackPointExt
  map₂_comp _ _ := by apply stackPointExt
  mapId t := stackArrowId W A h t.as.unop
  mapComp f g := stackArrowComp W A h f.as.unop g.as.unop
  map₂_whisker_left _ _ := by apply stackPointExt
  map₂_whisker_right _ _ := by apply stackPointExt
  map₂_associator _ _ _ := by apply stackPointExt
  map₂_left_unitor _ := by apply stackPointExt
  map₂_right_unitor _ := by apply stackPointExt

/-- Precomposition with an isomorphism is an adjoint equivalence in DO₂. -/
def stackArrowEquivalence {x y : LocalizedContext W} (f : y ≅ x) :
    Bicategory.Equivalence (stackPoint W A h x) (stackPoint W A h y) :=
  Bicategory.Equivalence.mkOfAdjointifyCounit
    (f := stackArrow W A h f.hom) (g := stackArrow W A h f.inv)
    ((stackArrowId W A h x).symm ≪≫
      eqToIso (congrArg (fun k : x ⟶ x => stackArrow W A h k) f.inv_hom_id.symm) ≪≫
      stackArrowComp W A h f.hom f.inv)
    ((stackArrowComp W A h f.inv f.hom).symm ≪≫
      eqToIso (congrArg (fun k : y ⟶ y => stackArrow W A h k) f.hom_inv_id) ≪≫
      stackArrowId W A h y)

/-- Any specified variance reversal can be used, even for a non-groupoid. -/
def etaWith (d : LocalizedContext W ⥤ (LocalizedContext W)ᵒᵖ) :
    Pseudofunctor (LocallyDiscrete C)
      (DependentOriginationCompletion2.{uc,vc,wc,max uc vc,max uc vc} (W := W) A) :=
  (W.Q ⋙ d).toPseudofunctor.comp (stackYoneda W A h)

theorem etaWith_inverts (d : LocalizedContext W ⥤ (LocalizedContext W)ᵒᵖ)
    {x y : C} (f : x ⟶ y) (hf : W f) :
    ∃ e : Bicategory.Equivalence ((etaWith W A h d).obj ⟨x⟩) ((etaWith W A h d).obj ⟨y⟩),
      e.hom = (etaWith W A h d).map f.toLoc := by
  let i := Localization.Construction.wIso f hf
  exact ⟨stackArrowEquivalence W A h (d.mapIso i).unop, rfl⟩

end StackYoneda

section GroupoidUnit
universe ug vg wg ou ov

/-- Inversion, with codomain the opposite category. -/
def reverseFunctor {L : Type ug} [Category.{vg} L]
    (hi : ∀ {x y : L} (f : x ⟶ y), IsIso f) : L ⥤ Lᵒᵖ where
  obj x := op x
  map f := (letI := hi f; inv f).op
  map_id x := by
    change (inv (𝟙 x)).op = (𝟙 x).op
    simp
  map_comp f g := by
    letI := hi f
    letI := hi g
    change (inv (f ≫ g)).op = (inv f).op ≫ (inv g).op
    rw [IsIso.inv_comp]
    rfl

variable {C : Type ug} [Category.{vg} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{ug,max ug vg,wg} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))

include hi hn in
theorem groupoidDescent : RepresentablesDescend W A :=
  fun x => isStackOfGroupoid A hi hn (rep x)

/-- The covariant unit on raw contexts. Its object and arrow formulas
are given by etaObject and etaMap below. -/
def eta : Pseudofunctor (LocallyDiscrete C)
    (DependentOriginationCompletion2.{ug,vg,wg,max ug vg,max ug vg} (W := W) A) :=
  etaWith W A (groupoidDescent W A hi hn) (reverseFunctor hi)

theorem etaObject (c : C) (t : LocalizedContext W) :
    (higherStackObjectVal (W := W) A ((eta W A hi hn).obj ⟨c⟩)).obj ⟨op (op t)⟩ =
      Cat.of (Discrete (W.Q.obj c ⟶ t)) := rfl

theorem etaMap {c d : C} (f : c ⟶ d) {t : LocalizedContext W} (u : W.Q.obj c ⟶ t) :
    (((eta W A hi hn).map f.toLoc).hom.app ⟨op (op t)⟩).toFunctor.obj (Discrete.mk u) =
      Discrete.mk ((letI := hi (W.Q.map f); inv (W.Q.map f)) ≫ u) := rfl

def etaEquivalence {c d : C} (f : c ⟶ d) :
    Bicategory.Equivalence ((eta W A hi hn).obj ⟨c⟩) ((eta W A hi hn).obj ⟨d⟩) :=
  letI := hi (W.Q.map f)
  stackArrowEquivalence W A (groupoidDescent W A hi hn) (asIso (W.Q.map f)).symm

theorem etaEquivalence_hom {c d : C} (f : c ⟶ d) :
    (etaEquivalence W A hi hn f).hom = (eta W A hi hn).map f.toLoc := rfl

variable (R : RawHigherContextualSystem.{ug,vg,ou,ov} (Context := C))

/-- On this topology the lift test disappears. The original generated
2-loops still have to be evaluated. -/
theorem exactOnRetracts
    (hr : ∀ X, ∃ (i : A.Index X) (p : A.chart X i ⟶ X), A.toChart X i ≫ p = 𝟙 X) :
    HasExactHigherDependentOriginationPresentation (W := W) A R ↔
      ∃ h : IsHigherWAdmissible W R,
        GeneratedHolonomyTrivial W R (pointwiseWAdjointEquivalenceDataOfAdmissible W h) := by
  rw [exactPresentationCriterion]
  constructor
  · rintro ⟨h, t, _⟩
    exact ⟨h, t⟩
  · rintro ⟨h, t⟩
    exact ⟨h, t, isStackOfRetracts A hr _⟩

include hi hn in
theorem exactOnGroupoid :
    HasExactHigherDependentOriginationPresentation (W := W) A R ↔
      HasHigherLocalizationFactorization (W := W) R :=
  (exactOnRetracts W A R ((generatedTopologyBotIffRetract A).mp
    ((generatedTopologyBotIffNonempty A hi).mpr hn))).trans (factorizationCriterion W R).symm

end GroupoidUnit

section Evaluation
universe uE vE wE
variable {C : Type uE} [Category.{vE} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uE,max uE vE,wE} (LocalizedContext W))

/-- The induced hom category unwraps on 1-cells and 2-cells, as in Eta v2.
Here the atlas universe is independent of the discrete hom universe. -/
def unwrapStackHom
    (X Y : DependentOriginationCompletion2.{uE,vE,wE,max uE vE,max uE vE} (W := W) A) :
    CategoryTheory.Equivalence (X ⟶ Y)
      (higherStackObjectVal (W := W) A X ⟶ higherStackObjectVal (W := W) A Y) := by
  let F : (X ⟶ Y) ⥤ (higherStackObjectVal (W := W) A X ⟶
      higherStackObjectVal (W := W) A Y) :=
    { obj := fun f => f.hom
      map := fun m => m.hom
      map_id := fun _ => rfl
      map_comp := fun _ _ => rfl }
  let ff : F.FullyFaithful :=
    { preimage := fun m => ⟨m⟩
      map_preimage := fun _ => rfl
      preimage_map := fun _ => rfl }
  letI : F.Full := ff.full
  letI : F.Faithful := ff.faithful
  letI : F.EssSurj := by
    constructor
    intro f
    exact ⟨completion2MkHom (W := W) A (X := X) (Y := Y) f, ⟨Iso.refl f⟩⟩
  letI : F.IsEquivalence := {}
  exact F.asEquivalence

def stackEvaluation (h : RepresentablesDescend W A) (x : LocalizedContext W)
    (X : DependentOriginationCompletion2.{uE,vE,wE,max uE vE,max uE vE} (W := W) A) :
    CategoryTheory.Equivalence (stackPoint W A h x ⟶ X)
      ((higherStackObjectVal (W := W) A X).obj ⟨op (op x)⟩) :=
  (unwrapStackHom W A (stackPoint W A h x) X).trans
    (repEquivalence x (higherStackObjectVal (W := W) A X))

/-- An actual arrow of DO₂ between two representables determines a
unique localized arrow, with comparison in the induced hom category. -/
theorem uniqueStackArrow (h : RepresentablesDescend W A) {x y : LocalizedContext W}
    (a : stackPoint W A h x ⟶ stackPoint W A h y) :
    ∃! f : y ⟶ x, Nonempty (stackArrow W A h f ≅ a) := by
  obtain ⟨f, ⟨e⟩, hf⟩ := repMapUnique (x := x) (y := y) a.hom
  refine ⟨f, ⟨InducedBicategory.isoMk e⟩, ?_⟩
  rintro g ⟨i⟩
  exact hf g ⟨(unwrapStackHom W A _ _).functor.mapIso i⟩

variable (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x)) (c : C)
  (X : DependentOriginationCompletion2.{uE,vE,wE,max uE vE,max uE vE} (W := W) A)

def etaEvaluation :
    CategoryTheory.Equivalence ((eta W A hi hn).obj ⟨c⟩ ⟶ X)
      ((higherStackObjectVal (W := W) A X).obj ⟨op (op (W.Q.obj c))⟩) :=
  stackEvaluation W A (groupoidDescent W A hi hn) (W.Q.obj c) X

theorem etaEvaluation_obj (a : (eta W A hi hn).obj ⟨c⟩ ⟶ X) :
    (etaEvaluation W A hi hn c X).functor.obj a =
      (a.hom.app ⟨op (op (W.Q.obj c))⟩).toFunctor.obj (Discrete.mk (𝟙 (W.Q.obj c))) := rfl

theorem etaEvaluation_map {a b : (eta W A hi hn).obj ⟨c⟩ ⟶ X} (m : a ⟶ b) :
    (etaEvaluation W A hi hn c X).functor.map m =
      (m.hom.as.app ⟨op (op (W.Q.obj c))⟩).toNatTrans.app (Discrete.mk (𝟙 (W.Q.obj c))) := rfl

end Evaluation

section Physical
open Kuu.F112.Physical
open KUOS.DependentOriginationSourceComplementsGroupoidV3_57
universe up vp wp ip jp

/-- Send the specified chart legs into the localization before generating
a topology. The inverse on objects uses the actual construction of Q. -/
def localizedAtlas {C : Type up} [Category.{vp} C] (W : MorphismProperty C)
    (A : RefinementAtlas.{up,vp,wp} C) : RefinementAtlas.{up,max up vp,wp} (LocalizedContext W) where
  Index x := A.Index ((Localization.Construction.objEquiv W).symm x)
  chart x i := W.Q.obj (A.chart ((Localization.Construction.objEquiv W).symm x) i)
  toChart x i := W.Q.map (A.toChart ((Localization.Construction.objEquiv W).symm x) i)

/-- The two physical charts of Eta v1, now on the localized site.
The old raw topology remains unchanged. -/
def localizedFaceAtlas : RefinementAtlas.{0,0,0} (LocalizedContext physicalMarks) :=
  localizedAtlas physicalMarks
    { Index := fun _ => Bool
      chart := fun s k => match s with
        | .edge e => .face (faceAt e k)
        | t => t
      toChart := by
        intro s k
        cases s with
        | vertex d => exact 𝟙 _
        | face p => exact 𝟙 _
        | edge e => exact homOfLE (show Site.edge e ≤ Site.face (faceAt e k)
            from each_edge_on_faces e k) }

theorem localizedFaceChart (e : Edge) (k : Bool) :
    localizedFaceAtlas.toChart (siteLocalizationQ.obj (.edge e)) k =
      siteLocalizationQ.map (homOfLE (each_edge_on_faces e k)) := rfl

theorem physicalIso :
    ∀ {x y : LocalizedContext physicalMarks} (f : x ⟶ y), IsIso f := by
  apply allLocalizationArrows_isIso_of_sourceComplements physicalMarks
  · intro x y f
    exact ⟨_, 𝟙 _, trivial⟩
  · intro x y f
    exact ⟨_, 𝟙 _, trivial⟩

theorem physicalNonempty (x : LocalizedContext physicalMarks) :
    Nonempty (localizedFaceAtlas.Index x) := ⟨false⟩

theorem physicalTopology : localizedFaceAtlas.generatedTopology = ⊥ :=
  (generatedTopologyBotIffNonempty localizedFaceAtlas physicalIso).mpr physicalNonempty

def physicalEta : Pseudofunctor (LocallyDiscrete Site)
    (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas) :=
  eta physicalMarks localizedFaceAtlas physicalIso physicalNonempty

def physicalEvaluation (s : Site)
    (X : DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas) :
    CategoryTheory.Equivalence (physicalEta.obj ⟨s⟩ ⟶ X)
      ((higherStackObjectVal (W := physicalMarks) localizedFaceAtlas X).obj
        ⟨op (op (siteLocalizationQ.obj s))⟩) :=
  etaEvaluation physicalMarks localizedFaceAtlas physicalIso physicalNonempty s X

variable (R : RawHigherContextualSystem.{0,0,ip,jp} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) R)

/-- Exact v3 kernel test for this actual two-chart atlas, with no further
stack or lift hypothesis on the right hand side. -/
theorem physicalExactIff :
    HasExactHigherDependentOriginationPresentation (W := physicalMarks) localizedFaceAtlas R ↔
      physicalCondition R D := by
  rw [physicalExactPresentation localizedFaceAtlas R D]
  exact ⟨fun ⟨k,_⟩ => k, fun k => ⟨k,
    isStackOfGroupoid localizedFaceAtlas physicalIso physicalNonempty (physicalLift R D k).lift⟩⟩

theorem physicalExactFlag
    (h : HasExactHigherDependentOriginationPresentation (W := physicalMarks) localizedFaceAtlas R)
    (e : Edge) (i j : Bool) :
    flagRawTwoStep e i j ≠ flagRawDiagonal e i j ∧
      uniquePhysicalComparison R D (flagRawTwoStep e i j) (flagRawDiagonal e i j) :=
  physicalFlagComparison R D
    ((physicalKernelCriterion R D).mpr ((physicalExactIff R D).mp h)) e i j

end Physical

end
#print axioms repCellExt
#print axioms repCatIso
#print axioms repPost
#print axioms rep
#print axioms repMap
#print axioms repModExt
#print axioms repModIso
#print axioms identityChartEval
#print axioms identityChartEvalFaithful
#print axioms identityChartEvalFull
#print axioms identityChartEquivalence
#print axioms isStackBot
#print axioms generatedTopologyBotIffRetract
#print axioms generatedTopologyBotIffNonempty
#print axioms isStackOfRetracts
#print axioms isStackOfGroupoid
#print axioms emptySystem
#print axioms rootOfEmptyChart
#print axioms allStacksIffNonempty
#print axioms repCellObjEq
#print axioms repAtId
#print axioms repAtIdMap
#print axioms repAtIdEq
#print axioms repAtIso
#print axioms repMapUnique
#print axioms repHomEval
#print axioms repHomEquiv
#print axioms repEvaluation
#print axioms repArrows
#print axioms repAction
#print axioms repActionSquare
#print axioms repElement
#print axioms repElementMap
#print axioms repExtension
#print axioms repCounit
#print axioms repStart
#print axioms repUnitFibre
#print axioms repUnitAt
#print axioms repUnit
#print axioms repEquivalence
#print axioms repEquivalence_obj
#print axioms repEquivalence_map
#print axioms repArrowTransport
#print axioms repEvaluationPre
#print axioms repEvaluationPost
#print axioms RepresentablesDescend
#print axioms stackPoint
#print axioms stackArrow
#print axioms stackPointExt
#print axioms stackArrowId
#print axioms stackArrowComp
#print axioms stackYoneda
#print axioms stackArrowEquivalence
#print axioms etaWith
#print axioms etaWith_inverts
#print axioms reverseFunctor
#print axioms groupoidDescent
#print axioms eta
#print axioms etaObject
#print axioms etaMap
#print axioms etaEquivalence
#print axioms etaEquivalence_hom
#print axioms exactOnRetracts
#print axioms exactOnGroupoid
#print axioms unwrapStackHom
#print axioms stackEvaluation
#print axioms uniqueStackArrow
#print axioms etaEvaluation
#print axioms etaEvaluation_obj
#print axioms etaEvaluation_map
#print axioms localizedAtlas
#print axioms localizedFaceAtlas
#print axioms localizedFaceChart
#print axioms physicalIso
#print axioms physicalNonempty
#print axioms physicalTopology
#print axioms physicalEta
#print axioms physicalEvaluation
#print axioms physicalExactIff
#print axioms physicalExactFlag
end KUOS.Architecture.DependentOriginationEtaV4
