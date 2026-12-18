import KUOS.Architecture.DependentOriginationEtaV3
import KUOS.DependentOriginationHigherStackCarrierV2_9
import KUOS.DependentOriginationSourceComplementsGroupoidV3_57
import Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo
import Mathlib.CategoryTheory.Bicategory.Adjunction.Basic
import Mathlib.CategoryTheory.Bicategory.Yoneda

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
  map₂_whisker_left := by intros; apply repCellExt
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
  map₂_whisker_left := by intros; apply repCellExt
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

section EvaluationCoherence

universe uJ vJ
variable {L : Type uJ} [Category.{vJ} L] {x y z : L}
  (X : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{vJ,vJ})

/-- Identity coherence of the source comparison. The formula holds for
any supplied comparison modification, in particular for the unit constraint. -/
theorem repEvaluationPre_id (T : rep x ⟶ X)
    (u : repMap (𝟙 x) ⟶ 𝟙 (rep x)) :
    (repEvaluationPre X (𝟙 x)).hom.app T ≫
      (X.mapId ⟨op (op x)⟩).hom.toNatTrans.app ((repEvaluation x X).obj T) =
    (repEvaluation x X).map (u ▷ T) := by
  let a := LocallyDiscrete.mk (op (op x))
  let i : (rep x).obj a := Discrete.mk (𝟙 x)
  let s := (repArrowTransport (𝟙 x)).hom
  have h : s ≫ ((rep x).mapId a).hom.toNatTrans.app i =
      (u.as.app a).toNatTrans.app i := by
    exact (Discrete.instSubsingletonDiscreteHom (α := x ⟶ x) _ _).elim _ _
  have e := congrArg (fun t => t.toNatTrans.app i) (T.naturality_id a)
  change (T.naturality (𝟙 a)).hom.toNatTrans.app i ≫
      (X.mapId a).hom.toNatTrans.app ((T.app a).toFunctor.obj i) =
    (T.app a).toFunctor.map (((rep x).mapId a).hom.toNatTrans.app i) ≫ 𝟙 _ ≫ 𝟙 _ at e
  change ((T.app a).toFunctor.map s ≫ (T.naturality (𝟙 a)).hom.toNatTrans.app i) ≫
      (X.mapId a).hom.toNatTrans.app ((T.app a).toFunctor.obj i) =
    (T.app a).toFunctor.map ((u.as.app a).toNatTrans.app i)
  simp only [Category.comp_id] at e
  rw [Category.assoc, e, ← CategoryTheory.Functor.map_comp, h]

/-- Composition coherence at a transformation. Only the two paths inside
the original discrete representable are identified by thinness. -/
theorem repEvaluationPre_comp (g : z ⟶ y) (f : y ⟶ x) (T : rep z ⟶ X)
    (u : repMap (g ≫ f) ⟶ repMap f ≫ repMap g) :
    (repEvaluationPre X (g ≫ f)).hom.app T ≫
      (X.mapComp g.op.op.toLoc f.op.op.toLoc).hom.toNatTrans.app ((repEvaluation z X).obj T) =
    (repEvaluation x X).map (u ▷ T) ≫
      (repEvaluationPre X f).hom.app (repMap g ≫ T) ≫
      (X.map f.op.op.toLoc).toFunctor.map ((repEvaluationPre X g).hom.app T) := by
  let a := LocallyDiscrete.mk (op (op x))
  let b := LocallyDiscrete.mk (op (op y))
  let c := LocallyDiscrete.mk (op (op z))
  let p := g.op.op.toLoc
  let q := f.op.op.toLoc
  let i : (rep z).obj c := Discrete.mk (𝟙 z)
  let j : (rep y).obj b := Discrete.mk (𝟙 y)
  let k : (rep x).obj a := Discrete.mk (𝟙 x)
  let d := ((repMap g).app b).toFunctor.obj j
  let r := (repArrowTransport g).hom
  let s := (repArrowTransport (g ≫ f)).hom
  let v := (u.as.app a).toNatTrans.app k
  let w := ((repMap g).app a).toFunctor.map (repArrowTransport f).hom
  let t := ((repMap g).naturality q).hom.toNatTrans.app j
  have h : s ≫ ((rep z).mapComp p q).hom.toNatTrans.app i =
      v ≫ w ≫ t ≫ ((rep z).map q).toFunctor.map r := by
    exact (Discrete.instSubsingletonDiscreteHom (α := z ⟶ x) _ _).elim _ _
  have e := congrArg (fun cell => cell.toNatTrans.app i) (T.naturality_comp p q)
  change (T.naturality (p ≫ q)).hom.toNatTrans.app i ≫
      (X.mapComp p q).hom.toNatTrans.app ((T.app c).toFunctor.obj i) =
    (T.app a).toFunctor.map (((rep z).mapComp p q).hom.toNatTrans.app i) ≫ 𝟙 _ ≫
      (T.naturality q).hom.toNatTrans.app (((rep z).map p).toFunctor.obj i) ≫ 𝟙 _ ≫
      (X.map q).toFunctor.map ((T.naturality p).hom.toNatTrans.app i) ≫ 𝟙 _ at e
  have n := (T.naturality q).hom.toNatTrans.naturality r
  change (T.app a).toFunctor.map (((rep z).map q).toFunctor.map r) ≫
      (T.naturality q).hom.toNatTrans.app (((rep z).map p).toFunctor.obj i) =
    (T.naturality q).hom.toNatTrans.app d ≫
      (X.map q).toFunctor.map ((T.app b).toFunctor.map r) at n
  change ((T.app a).toFunctor.map s ≫ (T.naturality (p ≫ q)).hom.toNatTrans.app i) ≫
      (X.mapComp p q).hom.toNatTrans.app ((T.app c).toFunctor.obj i) =
    (T.app a).toFunctor.map v ≫
      ((T.app a).toFunctor.map w ≫ 𝟙 _ ≫ (T.app a).toFunctor.map t ≫ 𝟙 _ ≫
        (T.naturality q).hom.toNatTrans.app d ≫ 𝟙 _) ≫
      (X.map q).toFunctor.map
        ((T.app b).toFunctor.map r ≫ (T.naturality p).hom.toNatTrans.app i)
  simp only [Category.id_comp, Category.comp_id] at e
  rw [Category.assoc, e, ← CategoryTheory.Functor.map_comp_assoc, h]
  simp only [Category.id_comp, Category.comp_id, CategoryTheory.Functor.map_comp, Category.assoc]
  rw [← Category.assoc ((T.app a).toFunctor.map (((rep z).map q).toFunctor.map r)), n,
    Category.assoc]

/-- Mixed square for the two variables. The postcomposition comparisons are
the identity on each evaluated point. -/
theorem repEvaluation_interchange (f : y ⟶ x) (T : rep y ⟶ X)
    {Y : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{vJ,vJ}} (S : X ⟶ Y) :
    (repEvaluationPre Y f).hom.app (T ≫ S) =
    (S.app ⟨op (op x)⟩).toFunctor.map ((repEvaluationPre X f).hom.app T) ≫
    (S.naturality f.op.op.toLoc).hom.toNatTrans.app ((repEvaluation y X).obj T) := by
  let a := LocallyDiscrete.mk (op (op x))
  let b := LocallyDiscrete.mk (op (op y))
  let i : (rep y).obj b := Discrete.mk (𝟙 y)
  let p := f.op.op.toLoc
  let r := (repArrowTransport f).hom
  change (S.app a).toFunctor.map ((T.app a).toFunctor.map r) ≫ 𝟙 _ ≫
       (S.app a).toFunctor.map ((T.naturality p).hom.toNatTrans.app i) ≫ 𝟙 _ ≫
       (S.naturality p).hom.toNatTrans.app ((T.app b).toFunctor.obj i) ≫ 𝟙 _ =
    (S.app a).toFunctor.map
      ((T.app a).toFunctor.map r ≫ (T.naturality p).hom.toNatTrans.app i) ≫
      (S.naturality p).hom.toNatTrans.app ((T.app b).toFunctor.obj i)
  simp only [Category.id_comp, Category.comp_id, CategoryTheory.Functor.map_comp, Category.assoc]

theorem repEvaluationPost_modification (T : rep x ⟶ X)
    {Y : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{vJ,vJ}}
    {S S' : X ⟶ Y} (m : S ⟶ S') :
    (repEvaluation x Y).map (T ◁ m) =
      (m.as.app ⟨op (op x)⟩).toNatTrans.app ((repEvaluation x X).obj T) := rfl

theorem repEvaluationPost_id (T : rep x ⟶ X) :
    (repEvaluationPost X x (𝟙 X)).hom.app T =
      (repEvaluation x X).map (ρ_ T).hom := rfl

theorem repEvaluationPost_comp (T : rep x ⟶ X)
    {Y Z : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{vJ,vJ}}
    (S : X ⟶ Y) (R : Y ⟶ Z) :
    (repEvaluationPost X x (S ≫ R)).hom.app T =
      (repEvaluation x Z).map (α_ T S R).inv ≫
      (repEvaluationPost Y x R).hom.app (T ≫ S) ≫
      (R.app ⟨op (op x)⟩).toFunctor.map ((repEvaluationPost X x S).hom.app T) := by
  let a := LocallyDiscrete.mk (op (op x))
  let z := (S.app a).toFunctor.obj ((repEvaluation x X).obj T)
  change 𝟙 ((R.app a).toFunctor.obj z) = 𝟙 _ ≫ 𝟙 _ ≫ (R.app a).toFunctor.map (𝟙 z)
  simp only [CategoryTheory.Functor.map_id, Category.id_comp]

end EvaluationCoherence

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
  map₂_whisker_left := by intros; apply stackPointExt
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

section StackEvaluationComparisons

universe uN vN wN
variable {C : Type uN} [Category.{vN} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uN,max uN vN,wN} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))
  (X : DependentOriginationCompletion2.{uN,vN,wN,max uN vN,max uN vN} (W := W) A)

/-- The contravariant action on evaluation induced by a raw arrow is transport
by the inverse localized arrow. -/
def etaEvaluationPre {c d : C} (f : c ⟶ d) :
    Bicategory.precomp X ((eta W A hi hn).map f.toLoc) ⋙
      (etaEvaluation W A hi hn c X).functor ≅
    (etaEvaluation W A hi hn d X).functor ⋙
      ((higherStackObjectVal (W := W) A X).map
        (letI := hi (W.Q.map f); inv (W.Q.map f)).op.op.toLoc).toFunctor := by
  letI := hi (W.Q.map f)
  let F : ((eta W A hi hn).obj ⟨d⟩ ⟶ X) ⥤
      (rep (W.Q.obj d) ⟶ higherStackObjectVal (W := W) A X) :=
    (unwrapStackHom W A ((eta W A hi hn).obj ⟨d⟩) X).functor
  exact CategoryTheory.Functor.isoWhiskerLeft F
    (repEvaluationPre (higherStackObjectVal (W := W) A X) (inv (W.Q.map f)))

/-- Comparison for postcomposition by an actual morphism of stacks. -/
def etaEvaluationPost (c : C)
    {Y : DependentOriginationCompletion2.{uN,vN,wN,max uN vN,max uN vN} (W := W) A}
    (S : X ⟶ Y) :
    Bicategory.postcomp ((eta W A hi hn).obj ⟨c⟩) S ⋙
      (etaEvaluation W A hi hn c Y).functor ≅
    (etaEvaluation W A hi hn c X).functor ⋙
      (S.hom.app ⟨op (op (W.Q.obj c))⟩).toFunctor := by
  let F : ((eta W A hi hn).obj ⟨c⟩ ⟶ X) ⥤
      (rep (W.Q.obj c) ⟶ higherStackObjectVal (W := W) A X) :=
    (unwrapStackHom W A ((eta W A hi hn).obj ⟨c⟩) X).functor
  exact CategoryTheory.Functor.isoWhiskerLeft F
    (repEvaluationPost (higherStackObjectVal (W := W) A X) (W.Q.obj c)
      (Y := higherStackObjectVal (W := W) A Y) S.hom)

end StackEvaluationComparisons

section EvaluationTransport
universe uI vI
variable {L : Type uI} [Category.{vI} L] {x y z : L}
  (X : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{vI,vI})

/-- Permit a named representative of the identity. -/
theorem repEvaluationPre_idNamed (p : x ⟶ x) (hp : p = 𝟙 x) (T : rep x ⟶ X)
    (u : repMap p ⟶ 𝟙 (rep x)) :
    (repEvaluationPre X p).hom.app T ≫
      (X.mapId' p.op.op.toLoc (by subst p; rfl)).hom.toNatTrans.app
        ((repEvaluation x X).obj T) =
    (repEvaluation x X).map (u ▷ T) := by
  subst p
  change (repEvaluationPre X (𝟙 x)).hom.app T ≫
      (X.mapId' (𝟙 (LocallyDiscrete.mk (op (op x)))) rfl).hom.toNatTrans.app
        ((repEvaluation x X).obj T) = _
  rw [X.mapId'_eq_mapId]
  exact repEvaluationPre_id X T u

/-- Permit a named representative of the composite. -/
theorem repEvaluationPre_compNamed (g : z ⟶ y) (f : y ⟶ x)
    (p : z ⟶ x) (hp : g ≫ f = p) (T : rep z ⟶ X)
    (u : repMap p ⟶ repMap f ≫ repMap g) :
    (repEvaluationPre X p).hom.app T ≫
      (X.mapComp' g.op.op.toLoc f.op.op.toLoc p.op.op.toLoc
        (by subst p; rfl)).hom.toNatTrans.app ((repEvaluation z X).obj T) =
    (repEvaluation x X).map (u ▷ T) ≫
      (repEvaluationPre X f).hom.app (repMap g ≫ T) ≫
      (X.map f.op.op.toLoc).toFunctor.map ((repEvaluationPre X g).hom.app T) := by
  subst p
  change (repEvaluationPre X (g ≫ f)).hom.app T ≫
      (X.mapComp' g.op.op.toLoc f.op.op.toLoc (g.op.op.toLoc ≫ f.op.op.toLoc)
        rfl).hom.toNatTrans.app ((repEvaluation z X).obj T) = _
  rw [X.mapComp'_eq_mapComp]
  exact repEvaluationPre_comp X g f T u

end EvaluationTransport

section EtaCoherence
universe uZ vZ wZ
variable {C : Type uZ} [Category.{vZ} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uZ,max uZ vZ,wZ} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))
  (X : DependentOriginationCompletion2.{uZ,vZ,wZ,max uZ vZ,max uZ vZ} (W := W) A)

/-- The arrow whose action computes change of context on evaluations. -/
def etaInverse {c d : C} (f : c ⟶ d) : W.Q.obj d ⟶ W.Q.obj c :=
  ((W.Q ⋙ reverseFunctor hi).map f).unop

theorem etaInverse_id (c : C) : etaInverse W hi (𝟙 c) = 𝟙 (W.Q.obj c) :=
  congrArg Quiver.Hom.unop ((W.Q ⋙ reverseFunctor hi).map_id c)

theorem etaInverse_comp {c d e : C} (f : c ⟶ d) (g : d ⟶ e) :
    etaInverse W hi g ≫ etaInverse W hi f = etaInverse W hi (f ≫ g) :=
  congrArg Quiver.Hom.unop ((W.Q ⋙ reverseFunctor hi).map_comp f g).symm

/-- Identity constraint for evaluation with the actual unit of eta. -/
theorem etaEvaluationPre_id (c : C) (T : (eta W A hi hn).obj ⟨c⟩ ⟶ X) :
    (etaEvaluationPre W A hi hn X (𝟙 c)).hom.app T ≫
      ((higherStackObjectVal (W := W) A X).mapId' (etaInverse W hi (𝟙 c)).op.op.toLoc
        (by rewrite [etaInverse_id]; rfl)).hom.toNatTrans.app
          ((etaEvaluation W A hi hn c X).functor.obj T) =
    (etaEvaluation W A hi hn c X).functor.map
      (((eta W A hi hn).mapId ⟨c⟩).hom ▷ T) :=
  repEvaluationPre_idNamed (higherStackObjectVal (W := W) A X) _ (etaInverse_id W hi c)
    T.hom ((eta W A hi hn).mapId ⟨c⟩).hom.hom

/-- Composition constraint for evaluation with both pseudofunctor compositors. -/
theorem etaEvaluationPre_comp {c d e : C} (f : c ⟶ d) (g : d ⟶ e)
    (T : (eta W A hi hn).obj ⟨e⟩ ⟶ X) :
    (etaEvaluationPre W A hi hn X (f ≫ g)).hom.app T ≫
      ((higherStackObjectVal (W := W) A X).mapComp' (etaInverse W hi g).op.op.toLoc
        (etaInverse W hi f).op.op.toLoc (etaInverse W hi (f ≫ g)).op.op.toLoc
        (by rewrite [← etaInverse_comp]; rfl)).hom.toNatTrans.app
          ((etaEvaluation W A hi hn e X).functor.obj T) =
    (etaEvaluation W A hi hn c X).functor.map
      (((eta W A hi hn).mapComp f.toLoc g.toLoc).hom ▷ T) ≫
    (etaEvaluationPre W A hi hn X f).hom.app ((eta W A hi hn).map g.toLoc ≫ T) ≫
    ((higherStackObjectVal (W := W) A X).map (etaInverse W hi f).op.op.toLoc).toFunctor.map
      ((etaEvaluationPre W A hi hn X g).hom.app T) :=
  repEvaluationPre_compNamed (higherStackObjectVal (W := W) A X) _ _ _ (etaInverse_comp W hi f g)
    T.hom ((eta W A hi hn).mapComp f.toLoc g.toLoc).hom.hom

end EtaCoherence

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

section Detection
universe ud vd wd
variable {C : Type ud} [Category.{vd} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{ud,max ud vd,wd} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))

def flipHom {L : Type ud} [Category.{vd} L] (h : ∀ {x y : L} (f : x ⟶ y), IsIso f)
    (x y : L) : (y ⟶ x) ≃ (x ⟶ y) where
  toFun f := letI := h f; inv f
  invFun f := letI := h f; inv f
  left_inv f := by
    letI := h f
    exact IsIso.inv_inv
  right_inv f := by
    letI := h f
    exact IsIso.inv_inv

def etaLift {c d : C} (f : W.Q.obj c ⟶ W.Q.obj d) :
    (eta W A hi hn).obj ⟨c⟩ ⟶ (eta W A hi hn).obj ⟨d⟩ :=
  letI := hi f
  stackArrow W A (groupoidDescent W A hi hn) (inv f)

theorem etaLift_map {c d : C} (f : c ⟶ d) :
    etaLift W A hi hn (W.Q.map f) = (eta W A hi hn).map f.toLoc := rfl

/-- Inverting the evaluated arrow restores the original direction. -/
def etaHom (c d : C) :
    CategoryTheory.Equivalence ((eta W A hi hn).obj ⟨c⟩ ⟶ (eta W A hi hn).obj ⟨d⟩)
      (Discrete (W.Q.obj c ⟶ W.Q.obj d)) :=
  (etaEvaluation W A hi hn c ((eta W A hi hn).obj ⟨d⟩)).trans
    (Discrete.equivalence (flipHom hi (W.Q.obj c) (W.Q.obj d)))

theorem etaHom_lift {c d : C} (f : W.Q.obj c ⟶ W.Q.obj d) :
    (etaHom W A hi hn c d).functor.obj (etaLift W A hi hn f) = Discrete.mk f := by
  letI := hi f
  let e := flipHom hi (W.Q.obj c) (W.Q.obj d)
  change Discrete.mk (e (inv f ≫ 𝟙 _)) = Discrete.mk f
  rw [Category.comp_id]
  exact congrArg Discrete.mk (e.apply_symm_apply f)

theorem etaLiftIsoIff {c d : C} (f g : W.Q.obj c ⟶ W.Q.obj d) :
    Nonempty (etaLift W A hi hn f ≅ etaLift W A hi hn g) ↔ f = g := by
  constructor
  · rintro ⟨i⟩
    have e := obj_ext_of_isDiscrete ((etaHom W A hi hn c d).functor.mapIso i).hom
    rw [etaHom_lift, etaHom_lift] at e
    exact congrArg Discrete.as e
  · rintro rfl
    exact ⟨Iso.refl _⟩

end Detection

section ZigzagDetection
open Kuu.F112.Physical
universe zd ze
def physicalImage {s t : Site} (p : Kuu.F112.Physical.Zigzag s t) :
    physicalEta.obj ⟨s⟩ ⟶ physicalEta.obj ⟨t⟩ :=
  etaLift physicalMarks localizedFaceAtlas physicalIso physicalNonempty
    (c := s) (d := t) (zigzagToLocalization p)

theorem physicalImageIsoIff {s t : Site} (p q : Kuu.F112.Physical.Zigzag s t) :
    Nonempty (physicalImage p ≅ physicalImage q) ↔
      zigzagToLocalization p = zigzagToLocalization q :=
  etaLiftIsoIff physicalMarks localizedFaceAtlas physicalIso physicalNonempty
    (c := s) (d := t) _ _

theorem physicalFlagImage (e : Edge) (i j : Bool) :
    flagRawTwoStep e i j ≠ flagRawDiagonal e i j ∧
    Nonempty (physicalImage (flagRawTwoStep e i j) ≅ physicalImage (flagRawDiagonal e i j)) :=
  ⟨flagRawTwoStep_ne_diagonal e i j, (physicalImageIsoIff _ _).mpr
    (physicalFlagTwoStep_localized e i j)⟩

/-- The kernel in the exact presentation test can be read inside DO₂. -/
theorem physicalExactByEta
    (R : RawHigherContextualSystem.{0,0,zd,ze} (Context := Site))
    (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) R) :
    HasExactHigherDependentOriginationPresentation (W := physicalMarks) localizedFaceAtlas R ↔
      ∀ {s t : Site} (p q : Kuu.F112.Physical.Zigzag s t),
        Nonempty (physicalImage p ≅ physicalImage q) → uniquePhysicalComparison R D p q := by
  rw [physicalExactIff R D]
  exact ⟨fun h _ _ p q i => h p q ((physicalImageIsoIff p q).mp i),
    fun h _ _ p q e => h p q ((physicalImageIsoIff p q).mpr e)⟩

end ZigzagDetection

section RawRecovery
universe ur vr wr
variable {C : Type ur} [Category.{vr} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{ur,max ur vr,wr} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))
  (R : RawHigherContextualSystem.{ur,vr,max ur vr,max ur vr} (Context := C))

/-- Evaluate in the actual carrier, then use the given comparison back to the
raw system. The same presentation is used simultaneously at all contexts. -/
def recoverFibre (P : ExactHigherDependentOriginationPresentation (W := W) A R) (c : C) :
    CategoryTheory.Equivalence ((eta W A hi hn).obj ⟨c⟩ ⟶ P.carrier) (R.obj ⟨c⟩) := by
  letI := P.comparison_isEquivalence c
  exact (etaEvaluation W A hi hn c P.carrier).trans
    (P.comparison.app (.mk c)).toFunctor.asEquivalence

theorem recoverFibre_obj (P : ExactHigherDependentOriginationPresentation (W := W) A R)
    (c : C) (a : (eta W A hi hn).obj ⟨c⟩ ⟶ P.carrier) :
    (recoverFibre W A hi hn R P c).functor.obj a =
      (P.comparison.app (.mk c)).toFunctor.obj
        ((a.hom.app ⟨op (op (W.Q.obj c))⟩).toFunctor.obj (Discrete.mk (𝟙 (W.Q.obj c)))) :=
  rfl

theorem recoverFibre_map (P : ExactHigherDependentOriginationPresentation (W := W) A R)
    (c : C) {a b : (eta W A hi hn).obj ⟨c⟩ ⟶ P.carrier} (m : a ⟶ b) :
    (recoverFibre W A hi hn R P c).functor.map m =
      (P.comparison.app (.mk c)).toFunctor.map
        ((m.hom.as.app ⟨op (op (W.Q.obj c))⟩).toNatTrans.app (Discrete.mk (𝟙 (W.Q.obj c)))) :=
  rfl

/-- Retain the v3 representative-path lift itself. No choice of a new
presentation from an existence theorem is needed. -/
def liftPresentation (H : HigherLocalizationFactorization (W := W) R) :
    ExactHigherDependentOriginationPresentation (W := W) A R :=
  exactPresentationOfHigherStackLocalizationFactorization (W := W) A
    { toHigherLocalizationFactorization := H
      isStack := isStackOfGroupoid A hi hn H.lift }

variable (D : PointwiseWAdjointEquivalenceData (W := W) R)

def flatPresentation (t : GeneratedHolonomyTrivial W R D) :
    ExactHigherDependentOriginationPresentation (W := W) A R :=
  liftPresentation W A hi hn R (representativeLift W R D t)

def flatRecovery (t : GeneratedHolonomyTrivial W R D) (c : C) :
    CategoryTheory.Equivalence
      ((eta W A hi hn).obj ⟨c⟩ ⟶ (flatPresentation W A hi hn R D t).carrier)
      (R.obj ⟨c⟩) :=
  recoverFibre W A hi hn R (flatPresentation W A hi hn R D t) c

end RawRecovery

section PhysicalRecovery
open Kuu.F112.Physical
variable (R : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) R)

/-- A C60 kernel comparison witness supplies one stack for the entire site. -/
def physicalPresentation (k : physicalCondition R D) :
    ExactHigherDependentOriginationPresentation (W := physicalMarks) localizedFaceAtlas R :=
  liftPresentation physicalMarks localizedFaceAtlas physicalIso physicalNonempty R
    (physicalLift R D k)

def physicalRecovery (k : physicalCondition R D) (s : Site) :
    CategoryTheory.Equivalence (physicalEta.obj ⟨s⟩ ⟶ (physicalPresentation R D k).carrier)
      (R.obj ⟨s⟩) :=
  recoverFibre physicalMarks localizedFaceAtlas physicalIso physicalNonempty R
    (physicalPresentation R D k) s

end PhysicalRecovery

section RecoveryComparisons
universe urn vrn wrn
variable {C : Type urn} [Category.{vrn} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{urn,max urn vrn,wrn} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))
  (R : RawHigherContextualSystem.{urn,vrn,max urn vrn,max urn vrn} (Context := C))

/-- The inverse of the unit arrow uses the original localized arrow. -/
theorem etaEquivalence_inv {c d : C} (f : c ⟶ d) :
    (etaEquivalence W A hi hn f).inv =
      stackArrow W A (groupoidDescent W A hi hn) (W.Q.map f) := rfl

/-- Precomposition by this inverse recovers *covariant* transport in the
raw system, by the Yoneda and presentation comparison squares. -/
def recoverTransport (P : ExactHigherDependentOriginationPresentation (W := W) A R)
    {c d : C} (f : c ⟶ d) :
    Bicategory.precomp P.carrier (etaEquivalence W A hi hn f).inv ⋙
      (recoverFibre W A hi hn R P d).functor ≅
    (recoverFibre W A hi hn R P c).functor ⋙ (R.map f.toLoc).toFunctor := by
  let X := higherStackObjectVal (W := W) A P.carrier
  let F : ((eta W A hi hn).obj ⟨c⟩ ⟶ P.carrier) ⥤ (rep (W.Q.obj c) ⟶ X) :=
    (unwrapStackHom W A ((eta W A hi hn).obj ⟨c⟩) P.carrier).functor
  let j := CategoryTheory.Functor.isoWhiskerLeft F (repEvaluationPre X (W.Q.map f))
  let k := Cat.Hom.toNatIso (P.comparison.naturality f.toLoc)
  exact CategoryTheory.Functor.isoWhiskerRight j (P.comparison.app (.mk d)).toFunctor ≪≫
    CategoryTheory.Functor.isoWhiskerLeft (etaEvaluation W A hi hn c P.carrier).functor k

end RecoveryComparisons

section PhysicalTransport
open Kuu.F112.Physical
variable (R : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) R)

def physicalTransport (k : physicalCondition R D) {s t : Site} (f : s ⟶ t) :
    Bicategory.precomp (physicalPresentation R D k).carrier
      (etaEquivalence physicalMarks localizedFaceAtlas physicalIso physicalNonempty f).inv ⋙
        (physicalRecovery R D k t).functor ≅
    (physicalRecovery R D k s).functor ⋙ (R.map f.toLoc).toFunctor :=
  recoverTransport physicalMarks localizedFaceAtlas physicalIso physicalNonempty R
    (physicalPresentation R D k) f

end PhysicalTransport

section NerveEvaluation
universe uNe vNe wNe
variable {C : Type uNe} [Category.{vNe} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uNe,max uNe vNe,wNe} (LocalizedContext W))
  (h : RepresentablesDescend W A)

theorem indexCellExt {x y : LocalizedContext W}
    {a b : op (stackPoint W A h x) ⟶ op (stackPoint W A h y)} (m n : a ⟶ b) :
    m = n :=
  congrArg Bicategory.Opposite.op2
    (stackPointExt W A h (x := y) (y := x) m.unop2 n.unop2)

/-- The index for the nerve, with the opposite taken in the bicategorical sense. -/
def localizedIndex : Pseudofunctor (LocallyDiscrete ((HigherLocalizedSite W)ᵒᵖ))
    (DependentOriginationCompletion2.{uNe,vNe,wNe,max uNe vNe,max uNe vNe}
      (W := W) A)ᵒᵖ where
  obj t := op (stackPoint W A h t.as.unop.unop)
  map f := (stackArrow W A h f.as.unop.unop).op
  map₂ {a b f g} e := eqToHom (congrArg
    (fun k : a ⟶ b => (stackArrow W A h k.as.unop.unop).op) (LocallyDiscrete.eq_of_hom e))
  map₂_id _ := by apply indexCellExt
  map₂_comp _ _ := by apply indexCellExt
  mapId t := (stackArrowId W A h t.as.unop.unop).op2
  mapComp f g := (stackArrowComp W A h g.as.unop.unop f.as.unop.unop).op2
  map₂_whisker_left := by intros; apply indexCellExt
  map₂_whisker_right _ _ := by apply indexCellExt
  map₂_associator _ _ _ := by apply indexCellExt
  map₂_left_unitor _ := by apply indexCellExt
  map₂_right_unitor _ := by apply indexCellExt

variable (X : DependentOriginationCompletion2.{uNe,vNe,wNe,max uNe vNe,max uNe vNe} (W := W) A)

/-- The nerve is a pseudofunctor, with all unit and composition constraints
inherited from the bicategorical Yoneda construction. -/
def localizedNerve : HigherLocalizedDescentSystem.{uNe,vNe,max uNe vNe,max uNe vNe} (W := W) :=
  (localizedIndex W A h).comp (Bicategory.yoneda₀ X)

theorem localizedNerve_obj (x : LocalizedContext W) :
    (localizedNerve W A h X).obj ⟨op (op x)⟩ =
      Cat.of (stackPoint W A h x ⟶ X) := rfl

theorem localizedNerve_map {x y : LocalizedContext W} (f : x ⟶ y) :
    (localizedNerve W A h X).map f.op.op.toLoc =
      (Bicategory.precomp X (stackArrow W A h f)).toCatHom := rfl

def nerveSquare {a b : LocallyDiscrete ((HigherLocalizedSite W)ᵒᵖ)} (f : a ⟶ b) :
    (localizedNerve W A h X).map f ≫ (stackEvaluation W A h b.as.unop.unop X).functor.toCatHom ≅
      (stackEvaluation W A h a.as.unop.unop X).functor.toCatHom ≫
        (higherStackObjectVal (W := W) A X).map f := by
  let F : (stackPoint W A h a.as.unop.unop ⟶ X) ⥤
      (rep a.as.unop.unop ⟶ higherStackObjectVal (W := W) A X) :=
    (unwrapStackHom W A (stackPoint W A h a.as.unop.unop) X).functor
  let j := CategoryTheory.Functor.isoWhiskerLeft F
    (repEvaluationPre (higherStackObjectVal (W := W) A X) f.as.unop.unop)
  exact Cat.Hom.isoMk j

/-- The fibre equivalences assemble on the entire localized site.
The nontrivial constraints are the two source coherence formulas. -/
def nerveEvaluation :
    localizedNerve W A h X ⟶ higherStackObjectVal (W := W) A X where
  app a := (stackEvaluation W A h a.as.unop.unop X).functor.toCatHom
  naturality f := nerveSquare W A h X f
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (localizedNerve W A h X).map₂_id,
      (higherStackObjectVal (W := W) A X).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let x := a.as.unop.unop
    let T : stackPoint W A h x ⟶ X := t
    let Y := higherStackObjectVal (W := W) A X
    let u : repMap (𝟙 x) ⟶ 𝟙 (rep x) := (stackArrowId W A h x).hom.hom
    change (repEvaluationPre Y (𝟙 x)).hom.app T.hom ≫
      (Y.mapId ⟨op (op x)⟩).hom.toNatTrans.app ((repEvaluation x Y).obj T.hom) =
      ((repEvaluation x Y).map (u ▷ T.hom) ≫ 𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id]
    exact repEvaluationPre_id Y T.hom u
  naturality_comp {a b c} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let x := a.as.unop.unop
    let z := c.as.unop.unop
    let p := f.as.unop.unop
    let q := g.as.unop.unop
    let T : stackPoint W A h x ⟶ X := t
    let Y := higherStackObjectVal (W := W) A X
    let u : repMap (p ≫ q) ⟶ repMap q ≫ repMap p :=
      (stackArrowComp W A h q p).hom.hom
    change (repEvaluationPre Y (p ≫ q)).hom.app T.hom ≫
      (Y.mapComp p.op.op.toLoc q.op.op.toLoc).hom.toNatTrans.app
        ((repEvaluation x Y).obj T.hom) =
      ((repEvaluation z Y).map (u ▷ T.hom) ≫ 𝟙 _) ≫ 𝟙 _ ≫
        (repEvaluationPre Y q).hom.app (repMap p ≫ T.hom) ≫ 𝟙 _ ≫
        (Y.map q.op.op.toLoc).toFunctor.map ((repEvaluationPre Y p).hom.app T.hom) ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
    exact repEvaluationPre_comp Y p q T.hom u

theorem nerveEvaluation_isEquivalence (a : LocallyDiscrete ((HigherLocalizedSite W)ᵒᵖ)) :
    ((nerveEvaluation W A h X).app a).toFunctor.IsEquivalence := by
  change (stackEvaluation W A h a.as.unop.unop X).functor.IsEquivalence
  infer_instance

/-- Descent for the nerve is reflected from the original stack by the
pointwise-equivalence theorem of Eta v3. -/
theorem localizedNerve_isStack :
    (localizedNerve W A h X).IsStack A.generatedTopology :=
  stackOfPointwise (nerveEvaluation W A h X) (nerveEvaluation_isEquivalence W A h X)
    A.generatedTopology (completion2ObjectIsStack (W := W) A X)

def stackNerve :
    DependentOriginationCompletion2.{uNe,vNe,wNe,max uNe vNe,max uNe vNe} (W := W) A :=
  ⟨localizedNerve W A h X, localizedNerve_isStack W A h X⟩

def stackNerveCounit : stackNerve W A h X ⟶ X :=
  completion2MkHom (W := W) A (X := stackNerve W A h X) (Y := X)
    (nerveEvaluation W A h X)

end NerveEvaluation

section ExactNerve
open KUOS.DependentOriginationCoherentWeakHigherLocalizationV2_19
open KUOS.DependentOriginationPointwiseEquivalenceTransportV2_17
open KUOS.DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34
open KUOS.DependentOriginationExactUniversalTargetNaturalityV4_55

universe uN vN wN
variable {C : Type uN} [Category.{vN} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uN,max uN vN,wN} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (X : DependentOriginationCompletion2.{uN,vN,wN,max uN vN,max uN vN} (W := W) A)

def rawNerve : RawHigherContextualSystem.{uN,vN,max uN vN,max uN vN} (Context := C) :=
  restrictHigherLocalizedSystem W (localizedNerve W A h X)

def rawNerveComparison :
    HigherPointwiseEquivalenceComparison (rawNerve W A h X)
      (restrictHigherLocalizedSystem W (higherStackObjectVal (W := W) A X)) where
  comparison := restrictHigherLocalizedStrongTrans W (nerveEvaluation W A h X)
  comparison_isEquivalence c := nerveEvaluation_isEquivalence W A h X
    (.mk (op (op (W.Q.obj c))))

variable (R : RawHigherContextualSystem.{uN,vN,max uN vN,max uN vN} (Context := C))

/-- One stack, one strong comparison on the whole category, and its
coherent inverse. No prior presentation is required in this predicate. -/
def RepresentedByNerve : Prop :=
  ∃ Y : DependentOriginationCompletion2.{uN,vN,wN,max uN vN,max uN vN} (W := W) A,
    Nonempty (HigherRawSystemCoherentEquivalence (rawNerve W A h Y) R)

def presentationNerveComparison
    (P : ExactHigherDependentOriginationPresentation (W := W) A R) :
    HigherRawSystemCoherentEquivalence (rawNerve W A h P.carrier) R :=
  pointwiseComparisonToCoherentEquivalence
    (HigherPointwiseEquivalenceComparison.comp (rawNerveComparison W A h P.carrier)
      ⟨P.comparison, P.comparison_isEquivalence⟩)

theorem representedIffExact :
    RepresentedByNerve W A h R ↔
      HasExactHigherDependentOriginationPresentation (W := W) A R := by
  constructor
  · rintro ⟨Y, ⟨e⟩⟩
    exact ⟨{ carrier := stackNerve W A h Y
             comparison := e.forward.comparison
             comparison_isEquivalence := e.forward.comparison_isEquivalence }⟩
  · rintro ⟨P⟩
    exact ⟨P.carrier, ⟨presentationNerveComparison W A h R P⟩⟩

theorem representedCriterion :
    RepresentedByNerve W A h R ↔
      ∃ (a : IsHigherWAdmissible W R)
        (t : GeneratedHolonomyTrivial W R (pointwiseWAdjointEquivalenceDataOfAdmissible W a)),
        IsHigherGrothendieckDescentComplete W A
          (representativeLift W R (pointwiseWAdjointEquivalenceDataOfAdmissible W a) t).lift :=
  (representedIffExact W A h R).trans (exactPresentationCriterion W A R)

variable (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))

theorem rawNerve_obj (c : C) :
    (rawNerve W A (groupoidDescent W A hi hn) X).obj ⟨c⟩ =
      Cat.of ((eta W A hi hn).obj ⟨c⟩ ⟶ X) := rfl

theorem rawNerve_map {c d : C} (f : c ⟶ d) :
    ((rawNerve W A (groupoidDescent W A hi hn) X).map f.toLoc).toFunctor =
      Bicategory.precomp X (etaEquivalence W A hi hn f).inv := rfl

theorem etaRepresentationIffFlat (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    RepresentedByNerve W A (groupoidDescent W A hi hn) R ↔
      GeneratedHolonomyTrivial W R D :=
  (representedIffExact W A _ R).trans
    ((exactOnGroupoid W A hi hn R).trans (factorizationIffFlat W R D))

end ExactNerve

section PhysicalNerve
open Kuu.F112.Physical
variable (R : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) R)

theorem physicalRepresentationIff :
    RepresentedByNerve physicalMarks localizedFaceAtlas
        (groupoidDescent physicalMarks localizedFaceAtlas physicalIso physicalNonempty) R ↔
      ∀ {s t : Site} (p q : Kuu.F112.Physical.Zigzag s t),
        Nonempty (physicalImage p ≅ physicalImage q) → uniquePhysicalComparison R D p q :=
  (representedIffExact physicalMarks localizedFaceAtlas _ R).trans (physicalExactByEta R D)

end PhysicalNerve

section Orientation
universe uo vo wo
variable {C : Type uo} [Category.{vo} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uo,max uo vo,wo} (LocalizedContext W))

/-- Even agreement up to equivalence on objects would force a reverse
localized morphism for every original arrow. -/
theorem orientationObstruction (h : RepresentablesDescend W A)
    {c d : C} (f : c ⟶ d) (hn : ¬ Nonempty (W.Q.obj d ⟶ W.Q.obj c)) :
    ¬ ∃ F : Pseudofunctor (LocallyDiscrete C)
        (DependentOriginationCompletion2.{uo,vo,wo,max uo vo,max uo vo} (W := W) A),
      ∀ x : C, Nonempty (Bicategory.Equivalence (F.obj ⟨x⟩) (stackPoint W A h (W.Q.obj x))) := by
  rintro ⟨F, e⟩
  obtain ⟨i⟩ := e c
  obtain ⟨j⟩ := e d
  obtain ⟨g, _⟩ := uniqueStackArrow W A h (i.inv ≫ F.map f.toLoc ≫ j.hom)
  exact hn ⟨g⟩

def idAtlas (L : Type uo) [Category.{vo} L] : RefinementAtlas.{uo,vo,0} L where
  Index _ := Unit
  chart x _ := x
  toChart _ _ := 𝟙 _

theorem idAtlasDescend :
    RepresentablesDescend W (idAtlas (LocalizedContext W)) :=
  fun x => isStackOfRetracts _ (fun y => ⟨(), 𝟙 y, Category.id_comp _⟩) (rep x)

/-- The two-element chain with no marked arrows has trivial topology but
cannot carry a covariant pseudofunctor with the given representable objects. -/
theorem twoPointObstruction :
    let P : MorphismProperty (Fin 2) := ⊥
    let B := idAtlas (LocalizedContext P)
    ¬ ∃ F : Pseudofunctor (LocallyDiscrete (Fin 2))
        (DependentOriginationCompletion2.{0,0,0,0,0} (W := P) B),
      ∀ x : Fin 2, Nonempty (Bicategory.Equivalence (F.obj ⟨x⟩)
        (stackPoint P B (idAtlasDescend P) (P.Q.obj x))) := by
  intro P B
  apply orientationObstruction P B (idAtlasDescend P)
    (homOfLE (show (0 : Fin 2) ≤ 1 by decide))
  rintro ⟨g⟩
  have hi : P.IsInvertedBy (𝟭 (Fin 2)) := by
    intro x y f hf
    exact False.elim hf
  let L := Localization.Construction.lift (𝟭 (Fin 2)) hi
  have r : (1 : Fin 2) ⟶ 0 := L.map g
  exact (show ¬ (1 : Fin 2) ≤ 0 by decide) (leOfHom r)

end Orientation

section TransportAlongEquivalences
universe uht vht wht
variable {T : Type uht} [Bicategory.{wht,vht} T] {A A' B B' : T}

/-- Conjugate by adjoint equivalences of both endpoints, retaining all
2-cells. The forward functor sends k to (e.hom ≫ k) ≫ f.inv. -/
def homTransport (e : Bicategory.Equivalence A A') (f : Bicategory.Equivalence B B') :
    CategoryTheory.Equivalence (A' ⟶ B') (A ⟶ B) := by
  let L : CategoryTheory.Equivalence (A' ⟶ B') (A ⟶ B') :=
    CategoryTheory.Equivalence.mk (Bicategory.precomp B' e.hom) (Bicategory.precomp B' e.inv)
      ((Bicategory.leftUnitorNatIso A' B').symm ≪≫
        (Bicategory.precomposing A' A' B').mapIso e.counit.symm ≪≫
        Bicategory.associatorNatIsoRight e.inv e.hom B')
      ((Bicategory.associatorNatIsoRight e.hom e.inv B').symm ≪≫
        (Bicategory.precomposing A A B').mapIso e.unit.symm ≪≫
        Bicategory.leftUnitorNatIso A B')
  let R : CategoryTheory.Equivalence (A ⟶ B') (A ⟶ B) :=
    CategoryTheory.Equivalence.mk (Bicategory.postcomp A f.inv) (Bicategory.postcomp A f.hom)
      ((Bicategory.rightUnitorNatIso A B').symm ≪≫
        (Bicategory.postcomposing A B' B').mapIso f.counit.symm ≪≫
        (Bicategory.associatorNatIsoLeft A f.inv f.hom).symm)
      (Bicategory.associatorNatIsoLeft A f.hom f.inv ≪≫
        (Bicategory.postcomposing A B B).mapIso f.unit.symm ≪≫
        Bicategory.rightUnitorNatIso A B)
  exact L.trans R

theorem homTransport_obj (e : Bicategory.Equivalence A A') (f : Bicategory.Equivalence B B')
    (k : A' ⟶ B') :
    (homTransport e f).functor.obj k = (e.hom ≫ k) ≫ f.inv := rfl

theorem homTransport_map (e : Bicategory.Equivalence A A') (f : Bicategory.Equivalence B B')
    {k l : A' ⟶ B'} (m : k ⟶ l) :
    (homTransport e f).functor.map m = (e.hom ◁ m) ▷ f.inv := rfl

end TransportAlongEquivalences

section NerveLocal
open KUOS.DependentOriginationPointwiseEquivalenceTransportV2_17
open KUOS.DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34
open KUOS.DependentOriginationExactUniversalAmbientRestrictionHomEquivalenceV4_92
open KUOS.DependentOriginationExactUniversalAmbientCanonicalSourceV5_11

universe unv vnv wnv
variable {C : Type unv} [Category.{vnv} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{unv,max unv vnv,wnv} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (X : DependentOriginationCompletion2.{unv,vnv,wnv,max unv vnv,max unv vnv} (W := W) A)

def stackNerveEquivalence : Bicategory.Equivalence (stackNerve W A h X) X := by
  let e : HigherPointwiseEquivalenceComparison (Context := (HigherLocalizedSite W)ᵒᵖ)
      (localizedNerve W A h X) (higherStackObjectVal (W := W) A X) :=
    ⟨nerveEvaluation W A h X, fun t => nerveEvaluation_isEquivalence W A h X ⟨t⟩⟩
  let i := pointwiseComparisonToCoherentEquivalence e
  let g : X ⟶ stackNerve W A h X :=
    completion2MkHom (W := W) A (X := X) (Y := stackNerve W A h X) i.backward.comparison
  exact Bicategory.Equivalence.mkOfAdjointifyCounit
    (f := stackNerveCounit W A h X) (g := g)
    (InducedBicategory.isoMk i.unit) (InducedBicategory.isoMk i.counit)

theorem stackNerveEquivalence_hom :
    (stackNerveEquivalence W A h X).hom = stackNerveCounit W A h X := rfl

end NerveLocal

section NerveHomComparison
open KUOS.DependentOriginationExactUniversalAmbientRestrictionHomEquivalenceV4_92
open KUOS.DependentOriginationExactUniversalAmbientCanonicalSourceV5_11
universe uNH vNH
variable {C : Type uNH} [Category.{vNH} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uNH,max uNH vNH,max uNH vNH} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (X Y : DependentOriginationCompletion2.{uNH,vNH,max uNH vNH,max uNH vNH,max uNH vNH}
    (W := W) A)

/-- The same universe convention as v5.11. Transport between stack hom
categories and then use restriction on all strong transformations and
modifications. -/
def nerveHomEquivalence :
    CategoryTheory.Equivalence (X ⟶ Y) (rawNerve W A h X ⟶ rawNerve W A h Y) := by
  let R := higherLocalizedRestrictionHomFunctor (W := W)
    (localizedNerve W A h X) (localizedNerve W A h Y)
  letI : R.IsEquivalence :=
    exactUniversalAmbientRestrictionHomEquivalence_canonical.{uNH,vNH,max uNH vNH,max uNH vNH}
      (W := W) A (stackNerve W A h X) (stackNerve W A h Y)
  exact (homTransport (stackNerveEquivalence W A h X) (stackNerveEquivalence W A h Y)).trans
    ((unwrapStackHom W A (stackNerve W A h X) (stackNerve W A h Y)).trans R.asEquivalence)

end NerveHomComparison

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
#print axioms repEvaluationPre_id
#print axioms repEvaluationPre_comp
#print axioms repEvaluation_interchange
#print axioms repEvaluationPost_modification
#print axioms repEvaluationPost_id
#print axioms repEvaluationPost_comp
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
#print axioms etaEvaluationPre
#print axioms etaEvaluationPost
#print axioms repEvaluationPre_idNamed
#print axioms repEvaluationPre_compNamed
#print axioms etaInverse
#print axioms etaInverse_id
#print axioms etaInverse_comp
#print axioms etaEvaluationPre_id
#print axioms etaEvaluationPre_comp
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
#print axioms flipHom
#print axioms etaLift
#print axioms etaLift_map
#print axioms etaHom
#print axioms etaHom_lift
#print axioms etaLiftIsoIff
#print axioms physicalImage
#print axioms physicalImageIsoIff
#print axioms physicalFlagImage
#print axioms physicalExactByEta
#print axioms recoverFibre
#print axioms recoverFibre_obj
#print axioms recoverFibre_map
#print axioms liftPresentation
#print axioms flatPresentation
#print axioms flatRecovery
#print axioms physicalPresentation
#print axioms physicalRecovery
#print axioms etaEquivalence_inv
#print axioms recoverTransport
#print axioms physicalTransport
#print axioms indexCellExt
#print axioms localizedIndex
#print axioms localizedNerve
#print axioms localizedNerve_obj
#print axioms localizedNerve_map
#print axioms nerveSquare
#print axioms nerveEvaluation
#print axioms nerveEvaluation_isEquivalence
#print axioms localizedNerve_isStack
#print axioms stackNerve
#print axioms stackNerveCounit
#print axioms rawNerve
#print axioms rawNerveComparison
#print axioms RepresentedByNerve
#print axioms presentationNerveComparison
#print axioms representedIffExact
#print axioms representedCriterion
#print axioms rawNerve_obj
#print axioms rawNerve_map
#print axioms etaRepresentationIffFlat
#print axioms physicalRepresentationIff
#print axioms orientationObstruction
#print axioms idAtlas
#print axioms idAtlasDescend
#print axioms twoPointObstruction
#print axioms homTransport
#print axioms homTransport_obj
#print axioms homTransport_map
#print axioms stackNerveEquivalence
#print axioms stackNerveEquivalence_hom
#print axioms nerveHomEquivalence
end KUOS.Architecture.DependentOriginationEtaV4
