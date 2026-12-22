import KUOS.Architecture.DependentOriginationEtaV51

/-! Generator test for stackification units. Copyright Hidetoshi Itakura / 板倉英俊.
Apache-2.0. The V4 evaluation and V19 density arguments below are transported
to a direct index L, so no choice of atlas or descent of representables is needed. -/
namespace KUOS.Architecture.DependentOriginationEtaV52
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV4 (repCellExt repCatIso)
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV39
open KUOS.Architecture.DependentOriginationEtaV40
open KUOS.Architecture.DependentOriginationEtaV41
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV43
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV51
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
section Representables
universe uR vR
variable {L : Type uR} [Category.{vR} L]

/-- Postcomposition along an arrow of the double opposite. -/
def repPost (x : L) {t s : LocallyDiscrete L} (f : t ⟶ s) :
    Cat.of (Discrete (x ⟶ t.as)) ⟶ Cat.of (Discrete (x ⟶ s.as)) :=
  (Discrete.functor (fun g : x ⟶ t.as => Discrete.mk (g ≫ f.as))).toCatHom

/-- The covariant hom functor in the test variable, with discrete fibres. -/
def rep (x : L) : Pseudofunctor (LocallyDiscrete L) Cat.{vR,vR} where
  obj t := Cat.of (Discrete (x ⟶ t.as))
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
    exact congrArg Discrete.mk (Category.assoc h f.as g.as).symm
  map₂_whisker_left := by intros; apply repCellExt
  map₂_whisker_right _ _ := by apply repCellExt
  map₂_associator _ _ _ := by apply repCellExt
  map₂_left_unitor _ := by apply repCellExt
  map₂_right_unitor _ := by apply repCellExt

/-- Precomposition reverses the representing argument. -/
def repMap {x y : L} (f : y ⟶ x) : rep x ⟶ rep y where
  app t := (Discrete.functor
    (fun g : x ⟶ t.as => Discrete.mk (f ≫ g))).toCatHom
  naturality g := by
    apply repCatIso
    intro h
    exact congrArg Discrete.mk (Category.assoc f h g.as).symm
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
    (h : ∀ (t : LocallyDiscrete L) (g : x ⟶ t.as),
      (a.app t).toFunctor.obj (Discrete.mk g) = (b.app t).toFunctor.obj (Discrete.mk g)) :
    a ≅ b := by
  refine Pseudofunctor.StrongTrans.isoMk
    (fun t => repCatIso (F := a.app t) (G := b.app t) (h t)) ?_
  intro t s f
  apply repCellExt

end Representables
section EvaluatingTheRepresentable

universe uy vy
variable {L : Type uy} [Category.{vy} L] (x : L)
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{vy,vy})

/-- Evaluation at the identity remembers modifications, not just objects. -/
def repEvaluation : (rep x ⟶ X) ⥤ X.obj ⟨x⟩ where
  obj T := (T.app ⟨x⟩).toFunctor.obj (Discrete.mk (𝟙 x))
  map m := (m.as.app ⟨x⟩).toNatTrans.app (Discrete.mk (𝟙 x))
  map_id _ := rfl
  map_comp _ _ := rfl

/-- Reinsert a point of the representable into the domain of the pseudofunctor. -/
def repArrows (a : LocallyDiscrete L) :
    (rep x).obj a ⥤ (LocallyDiscrete.mk (x) ⟶ a) :=
  Discrete.functor (fun g : x ⟶ a.as => Discrete.mk g)

/-- The action on one fibre, including the action on transport morphisms. -/
def repAction (z : X.obj ⟨x⟩) (a : LocallyDiscrete L) :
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
def repActionSquare (z : X.obj ⟨x⟩)
    {a b : LocallyDiscrete L} (f : a ⟶ b) :
    (rep x).map f ≫ (repAction x X z b).toCatHom ≅
    (repAction x X z a).toCatHom ≫ X.map f :=
  Cat.Hom.isoMk (Discrete.natIso (I := x ⟶ a.as)
    (F := ((rep x).map f).toFunctor ⋙ repAction x X z b)
    (G := repAction x X z a ⋙ (X.map f).toFunctor)
    (fun d => (Cat.Hom.toNatIso (X.mapComp ((repArrows x a).obj d) f)).app z))

/-- The action of a point on all arrows from the representing object. -/
def repElement (z : X.obj ⟨x⟩) : rep x ⟶ X where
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
def repElementMap {z w : X.obj ⟨x⟩} (k : z ⟶ w) :
    repElement x X z ⟶ repElement x X w where
  as := {
    app a := NatTrans.toCatHom₂ (Discrete.natTrans (I := x ⟶ a.as)
      (F := repAction x X z a) (G := repAction x X w a)
      (fun d => (X.map ((repArrows x a).obj d)).toFunctor.map k))
    naturality {a b} f := by
      apply Cat.Hom₂.ext
      apply NatTrans.ext
      funext d
      exact (X.mapComp ((repArrows x a).obj d) f).hom.toNatTrans.naturality k }

/-- Inverse candidate to evaluation. -/
def repExtension : X.obj ⟨x⟩ ⥤ (rep x ⟶ X) where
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
  NatIso.ofComponents (fun z => (Cat.Hom.toNatIso (X.mapId ⟨x⟩)).app z)
    (fun k => (X.mapId ⟨x⟩).hom.toNatTrans.naturality k)

/-- The canonical transport from an arrow to the result of acting on the identity. -/
def repStart (a : LocallyDiscrete L) (d : (rep x).obj a) :
    d ≅ ((rep x).map ((repArrows x a).obj d)).toFunctor.obj (Discrete.mk (𝟙 x)) :=
  eqToIso (congrArg Discrete.mk (Category.id_comp (@Discrete.as (x ⟶ a.as) d)).symm)

/-- The unit at each test object uses both the identity transport and the original
strong naturality constraint. -/
def repUnitFibre (T : rep x ⟶ X) (a : LocallyDiscrete L) :
    T.app a ≅ ((repExtension x X).obj ((repEvaluation x X).obj T)).app a :=
  Cat.Hom.isoMk (Discrete.natIso (I := x ⟶ a.as)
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
  let i : (rep x).obj ⟨x⟩ := Discrete.mk (𝟙 x)
  let r := (repStart x a d).hom
  let s := (repStart x b (((rep x).map f).toFunctor.obj d)).hom
  have h : s ≫ ((rep x).mapComp p f).hom.toNatTrans.app i =
      ((rep x).map f).toFunctor.map r := by
    exact (Discrete.instSubsingletonDiscreteHom (α := x ⟶ b.as) _ _).elim _ _
  have e := congrArg (fun t => t.toNatTrans.app i) (T.naturality_comp p f)
  change (T.naturality (p ≫ f)).hom.toNatTrans.app i ≫
      (X.mapComp p f).hom.toNatTrans.app ((T.app ⟨x⟩).toFunctor.obj i) =
    (T.app b).toFunctor.map (((rep x).mapComp p f).hom.toNatTrans.app i) ≫ 𝟙 _ ≫
      (T.naturality f).hom.toNatTrans.app (((rep x).map p).toFunctor.obj i) ≫ 𝟙 _ ≫
      (X.map f).toFunctor.map ((T.naturality p).hom.toNatTrans.app i) ≫ 𝟙 _ at e
  have n := (T.naturality f).hom.toNatTrans.naturality r
  change (T.app b).toFunctor.map (((rep x).map f).toFunctor.map r) ≫
      (T.naturality f).hom.toNatTrans.app (((rep x).map p).toFunctor.obj i) =
    (T.naturality f).hom.toNatTrans.app d ≫
      (X.map f).toFunctor.map ((T.app a).toFunctor.map r) at n
  change ((T.app b).toFunctor.map s ≫ (T.naturality (p ≫ f)).hom.toNatTrans.app i) ≫
      (X.mapComp p f).hom.toNatTrans.app ((T.app ⟨x⟩).toFunctor.obj i) =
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
  let i : (rep x).obj ⟨x⟩ := Discrete.mk (𝟙 x)
  let r := (repStart x a d).hom
  have e := congrArg (fun t => t.toNatTrans.app i) (m.as.naturality p)
  change (m.as.app a).toNatTrans.app (((rep x).map p).toFunctor.obj i) ≫
      (U.naturality p).hom.toNatTrans.app i =
    (T.naturality p).hom.toNatTrans.app i ≫
      (X.map p).toFunctor.map ((m.as.app ⟨x⟩).toNatTrans.app i) at e
  have n := (m.as.app a).toNatTrans.naturality r
  change (T.app a).toFunctor.map r ≫
      (m.as.app a).toNatTrans.app (((rep x).map p).toFunctor.obj i) =
    (m.as.app a).toNatTrans.app d ≫ (U.app a).toFunctor.map r at n
  change (m.as.app a).toNatTrans.app d ≫
      (U.app a).toFunctor.map r ≫ (U.naturality p).hom.toNatTrans.app i =
    ((T.app a).toFunctor.map r ≫ (T.naturality p).hom.toNatTrans.app i) ≫
      (X.map p).toFunctor.map ((m.as.app ⟨x⟩).toNatTrans.app i)
  rw [← Category.assoc, ← n, Category.assoc, e, Category.assoc]

/-- Bicategorical Yoneda for these discrete representables, with no groupoid or
stack hypothesis on the target. -/
def repEquivalence : CategoryTheory.Equivalence (rep x ⟶ X) (X.obj ⟨x⟩) :=
  CategoryTheory.Equivalence.mk (repEvaluation x X) (repExtension x X)
    (repUnit x X) (repCounit x X)

end EvaluatingTheRepresentable
section EvaluationComparisons

universe ue ve
variable {L : Type ue} [Category.{ve} L] {x y : L}
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{ve,ve})

/-- At an arrow, the source comparison needs both ordinary unit laws. -/
def repArrowTransport (f : y ⟶ x) :
    ((repMap f).app ⟨x⟩).toFunctor.obj (Discrete.mk (𝟙 x)) ≅
    ((rep y).map f.toLoc).toFunctor.obj (Discrete.mk (𝟙 y)) :=
  eqToIso (congrArg Discrete.mk ((Category.comp_id f).trans (Category.id_comp f).symm))

/-- Precomposition by a represented arrow acts on the evaluated point by the
corresponding functor of the target. -/
def repEvaluationPre (f : y ⟶ x) :
    Bicategory.precomp X (repMap f) ⋙ repEvaluation x X ≅
      repEvaluation y X ⋙ (X.map f.toLoc).toFunctor := by
  refine NatIso.ofComponents (fun T =>
    (T.app ⟨x⟩).toFunctor.mapIso (repArrowTransport f) ≪≫
    (Cat.Hom.toNatIso (T.naturality f.toLoc)).app (Discrete.mk (𝟙 y))) ?_
  intro T U m
  let i : (rep y).obj ⟨y⟩ := Discrete.mk (𝟙 y)
  let j : (rep y).obj ⟨x⟩ := Discrete.mk (f ≫ 𝟙 x)
  let r := (repArrowTransport f).hom
  let p := f.toLoc
  have e := congrArg (fun t => t.toNatTrans.app i) (m.as.naturality p)
  change (m.as.app ⟨x⟩).toNatTrans.app (((rep y).map p).toFunctor.obj i) ≫
      (U.naturality p).hom.toNatTrans.app i =
    (T.naturality p).hom.toNatTrans.app i ≫
      (X.map p).toFunctor.map ((m.as.app ⟨y⟩).toNatTrans.app i) at e
  have n := (m.as.app ⟨x⟩).toNatTrans.naturality r
  change (T.app ⟨x⟩).toFunctor.map r ≫
      (m.as.app ⟨x⟩).toNatTrans.app (((rep y).map p).toFunctor.obj i) =
    (m.as.app ⟨x⟩).toNatTrans.app j ≫ (U.app ⟨x⟩).toFunctor.map r at n
  change (m.as.app ⟨x⟩).toNatTrans.app j ≫
      (U.app ⟨x⟩).toFunctor.map r ≫ (U.naturality p).hom.toNatTrans.app i =
    ((T.app ⟨x⟩).toFunctor.map r ≫ (T.naturality p).hom.toNatTrans.app i) ≫
      (X.map p).toFunctor.map ((m.as.app ⟨y⟩).toNatTrans.app i)
  rw [← Category.assoc, ← n, Category.assoc, e, Category.assoc]


end EvaluationComparisons
section EvaluationCoherence
universe uJ vJ
variable {L : Type uJ} [Category.{vJ} L] {x y z : L}
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{vJ,vJ})
theorem repEvaluationPre_id (T : rep x ⟶ X)
    (u : repMap (𝟙 x) ⟶ 𝟙 (rep x)) :
    (repEvaluationPre X (𝟙 x)).hom.app T ≫
      (X.mapId ⟨x⟩).hom.toNatTrans.app ((repEvaluation x X).obj T) =
    (repEvaluation x X).map (u ▷ T) := by
  let a := LocallyDiscrete.mk (x)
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
      (X.mapComp g.toLoc f.toLoc).hom.toNatTrans.app ((repEvaluation z X).obj T) =
    (repEvaluation x X).map (u ▷ T) ≫
      (repEvaluationPre X f).hom.app (repMap g ≫ T) ≫
      (X.map f.toLoc).toFunctor.map ((repEvaluationPre X g).hom.app T) := by
  let a := LocallyDiscrete.mk (x)
  let b := LocallyDiscrete.mk (y)
  let c := LocallyDiscrete.mk (z)
  let p := g.toLoc
  let q := f.toLoc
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
    {Y : Pseudofunctor (LocallyDiscrete L) Cat.{vJ,vJ}} (S : X ⟶ Y) :
    (repEvaluationPre Y f).hom.app (T ≫ S) =
    (S.app ⟨x⟩).toFunctor.map ((repEvaluationPre X f).hom.app T) ≫
    (S.naturality f.toLoc).hom.toNatTrans.app ((repEvaluation y X).obj T) := by
  let a := LocallyDiscrete.mk (x)
  let b := LocallyDiscrete.mk (y)
  let i : (rep y).obj b := Discrete.mk (𝟙 y)
  let p := f.toLoc
  let r := (repArrowTransport f).hom
  change (S.app a).toFunctor.map ((T.app a).toFunctor.map r) ≫ 𝟙 _ ≫
       (S.app a).toFunctor.map ((T.naturality p).hom.toNatTrans.app i) ≫ 𝟙 _ ≫
       (S.naturality p).hom.toNatTrans.app ((T.app b).toFunctor.obj i) ≫ 𝟙 _ =
    (S.app a).toFunctor.map
      ((T.app a).toFunctor.map r ≫ (T.naturality p).hom.toNatTrans.app i) ≫
      (S.naturality p).hom.toNatTrans.app ((T.app b).toFunctor.obj i)
  simp only [Category.id_comp, Category.comp_id, CategoryTheory.Functor.map_comp, Category.assoc]
end EvaluationCoherence

universe u w
variable {L : Type u} [Category.{u} L]
def directArrowId (x : L) :
    repMap (𝟙 x) ≅ 𝟙 (rep x) := by
  refine repModIso (x := x) (y := x) ?_
  intro t g
  exact congrArg Discrete.mk (Category.id_comp g)

def directArrowComp {x y z : L} (f : y ⟶ x) (g : z ⟶ y) :
    repMap (g ≫ f) ≅ repMap f ≫ repMap g := by
  refine repModIso (x := x) (y := z) ?_
  intro t k
  exact congrArg Discrete.mk (Category.assoc g f k)

def diagram (L : Type u) [Category.{u} L] : Pseudofunctor (LocallyDiscrete Lᵒᵖ)
    (Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) where
  obj t := rep t.as.unop
  map f := repMap f.as.unop
  map₂ {a b f g} e := eqToHom (congrArg
    (fun k : a ⟶ b => repMap k.as.unop) (LocallyDiscrete.eq_of_hom e))
  map₂_id _ := by apply repModExt
  map₂_comp _ _ := by apply repModExt
  mapId t := directArrowId t.as.unop
  mapComp f g := directArrowComp f.as.unop g.as.unop
  map₂_whisker_left := by intros; apply repModExt
  map₂_whisker_right _ _ := by apply repModExt
  map₂_associator _ _ _ := by apply repModExt
  map₂_left_unitor _ := by apply repModExt
  map₂_right_unitor _ := by apply repModExt

variable (X Z : Pseudofunctor (LocallyDiscrete L) Cat.{u,u})
def evaluate : legs (diagram L) X ⟶ X where
  app a := (repEvaluation a.as X).toCatHom
  naturality f := Cat.Hom.isoMk (repEvaluationPre X f.as)
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (legs (diagram L) X).map₂_id,
      X.map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let x := a.as
    let T : rep x ⟶ X := t
    let Y := X
    let u : repMap (𝟙 x) ⟶ 𝟙 (rep x) := ((diagram L).mapId ⟨op (x)⟩).hom
    change (repEvaluationPre Y (𝟙 x)).hom.app T ≫
      (Y.mapId ⟨x⟩).hom.toNatTrans.app ((repEvaluation x Y).obj T) =
      ((repEvaluation x Y).map (u ▷ T) ≫ 𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id]
    exact repEvaluationPre_id Y T u
  naturality_comp {a b c} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let x := a.as
    let z := c.as
    let p := f.as
    let q := g.as
    let T : rep x ⟶ X := t
    let Y := X
    let u : repMap (p ≫ q) ⟶ repMap q ≫ repMap p :=
      ((diagram L).mapComp q.op.toLoc p.op.toLoc).hom
    change (repEvaluationPre Y (p ≫ q)).hom.app T ≫
      (Y.mapComp p.toLoc q.toLoc).hom.toNatTrans.app
        ((repEvaluation x Y).obj T) =
      ((repEvaluation z Y).map (u ▷ T) ≫ 𝟙 _) ≫ 𝟙 _ ≫
        (repEvaluationPre Y q).hom.app (repMap p ≫ T) ≫ 𝟙 _ ≫
        (Y.map q.toLoc).toFunctor.map ((repEvaluationPre Y p).hom.app T) ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
    exact repEvaluationPre_comp Y p q T u

def evaluationEquivalence : Bicategory.Equivalence (legs (diagram L) X) X :=
  promote (evaluate X) (fun a => (repEquivalence a.as X).isEquivalence_functor)

def evaluationSquareAt (f : X ⟶ Z) :
    (action (diagram L) X Z).obj f ≫ evaluate Z ≅
      evaluate X ≫ f := by
  refine Pseudofunctor.StrongTrans.isoMk
    (fun a => Iso.refl ((evaluate X).app a ≫ f.app a)) ?_
  intro a b g
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext t
  let x := a.as
  let p := g.as
  let T : rep x ⟶ X := t
  let U := X
  let V := Z
  change 𝟙 _ ≫ 𝟙 _ ≫
    (f.app b).toFunctor.map ((repEvaluationPre U p).hom.app T) ≫ 𝟙 _ ≫
    (f.naturality g).hom.toNatTrans.app ((repEvaluation x U).obj T) ≫ 𝟙 _ =
      (𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ (repEvaluationPre V p).hom.app (T ≫ f) ≫ 𝟙 _) ≫
        (V.map g).toFunctor.map (𝟙 ((f.app a).toFunctor.obj ((repEvaluation x U).obj T)))
  simp only [Category.id_comp, Category.comp_id]
  let z := (f.app a).toFunctor.obj ((repEvaluation x U).obj T)
  let k := (repEvaluationPre V p).hom.app (T ≫ f)
  refine (repEvaluation_interchange U p T f).symm.trans ?_
  exact (Category.comp_id k).symm.trans
    (congrArg (fun v => k ≫ v) ((V.map g).toFunctor.map_id z).symm)

/-- The mixed square is natural in all modifications. -/
def evaluationSquare :
    action (diagram L) X Z ⋙ Bicategory.postcomp (legs (diagram L) X)
      (evaluate Z) ≅
    Bicategory.precomp Z
      (evaluate X) := by
  refine NatIso.ofComponents (evaluationSquareAt X Z) ?_
  intro f g m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext t
  let k := (m.as.app a).toNatTrans.app ((repEvaluation a.as X).obj t)
  change k ≫ 𝟙 _ = 𝟙 _ ≫ k
  rw [Category.comp_id, Category.id_comp]

theorem denseAction : (action (diagram L) X Z).IsEquivalence := by
  let D := action (diagram L) X Z
  let R := Bicategory.postcomp (legs (diagram L) X) (evaluate Z)
  letI : R.IsEquivalence :=
    (densityPost (legs (diagram L) X) (evaluationEquivalence Z)).isEquivalence_inverse
  letI : (D ⋙ R).IsEquivalence :=
    (CategoryTheory.Functor.isEquivalence_iff_of_iso (evaluationSquare X Z)).mpr
      (densityPre (evaluationEquivalence X) Z).isEquivalence_functor
  exact CategoryTheory.Functor.isEquivalence_of_comp_right D R


def universalLeg := (evaluationEquivalence X).inv

theorem universalTest : (internalComparison (diagram L) X (universalLeg X) Z).IsEquivalence := by
  letI := denseAction X Z
  letI := (densityPre (KUOS.Architecture.DependentOriginationEtaV19.reverseAdjunction
    (evaluationEquivalence X)) (legs (diagram L) Z)).isEquivalence_functor
  exact (inferInstanceAs ((action (diagram L) X Z ⋙
    (densityPre (KUOS.Architecture.DependentOriginationEtaV19.reverseAdjunction
      (evaluationEquivalence X)) (legs (diagram L) Z)).functor).IsEquivalence))

def universalSquare (r : X ⟶ Z) :
    universalLeg X ≫ (action (diagram L) X Z).obj r ≅ r ≫ universalLeg Z := by
  let e := evaluationEquivalence X
  let d := evaluationEquivalence Z
  let t := (action (diagram L) X Z).obj r
  exact (ρ_ (e.inv ≫ t)).symm ≪≫
    Bicategory.whiskerLeftIso _ d.unit ≪≫
    (α_ (e.inv ≫ t) d.hom d.inv).symm ≪≫
    Bicategory.whiskerRightIso ((α_ e.inv t d.hom) ≪≫
      Bicategory.whiskerLeftIso e.inv (evaluationSquareAt X Z r) ≪≫
      (α_ e.inv e.hom r).symm ≪≫ Bicategory.whiskerRightIso e.counit r ≪≫ (λ_ r)) d.inv

variable {K : Type u} [Category.{u} K] {E : Type w} [Bicategory.{u,u} E]
  (P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E)
  (A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (Y : E)

def generatorNerve := targetLegs ((diagram Kᵒᵖ).comp P) Y

def phi := imageComparison (diagram Kᵒᵖ) A P A (universalLeg A) Y

theorem phiEquiv (hc : PresheafCocont P) : (phi P A Y).IsEquivalence :=
  hc Kᵒᵖ (diagram Kᵒᵖ) A A
    (universalLeg A) (universalTest A) Y

def mappedConeSquare (r : A ⟶ B) :
    imageCone (diagram Kᵒᵖ) A P A (universalLeg A) ≫
      (targetAction ((diagram Kᵒᵖ).comp P) (P.obj A) (P.obj B)).obj (P.map r) ≅
    r ≫ imageCone (diagram Kᵒᵖ) B P B (universalLeg B) :=
  imageTransport (diagram Kᵒᵖ) A P A (universalLeg A) r (r ≫ universalLeg B)
    (universalSquare A B r) ≪≫ (α_ r (universalLeg B) (mappedLegs (diagram Kᵒᵖ) P B))

def phiSquare (r : A ⟶ B) :
    Bicategory.precomp Y (P.map r) ⋙ phi P A Y ≅
      phi P B Y ⋙ Bicategory.precomp (generatorNerve P Y) r := by
  let F := (diagram Kᵒᵖ).comp P
  let b := imageCone (diagram Kᵒᵖ) A P A (universalLeg A)
  let c := imageCone (diagram Kᵒᵖ) B P B (universalLeg B)
  let t := (targetAction F (P.obj A) (P.obj B)).obj (P.map r)
  let D := targetAction F (P.obj B) Y
  let U := generatorNerve P Y
  exact CategoryTheory.Functor.isoWhiskerRight
      (targetComposition F (P.obj B) Y (P.map r)) (Bicategory.precomp U b) ≪≫
    CategoryTheory.Functor.isoWhiskerLeft D (Bicategory.associatorNatIsoRight b t U).symm ≪≫
    CategoryTheory.Functor.isoWhiskerLeft D
      ((Bicategory.precomposing A (targetLegs F (P.obj B)) U).mapIso (mappedConeSquare P A B r)) ≪≫
    CategoryTheory.Functor.isoWhiskerLeft D (Bicategory.associatorNatIsoRight r c U)

theorem phiTest (hc : PresheafCocont P) (r : A ⟶ B) :
    (Bicategory.precomp Y (P.map r)).IsEquivalence ↔
      (Bicategory.precomp (generatorNerve P Y) r).IsEquivalence := by
  letI := phiEquiv P A Y hc
  letI := phiEquiv P B Y hc
  let s := phiSquare P A B Y r
  constructor
  · intro h
    letI := h
    letI : (phi P B Y ⋙ Bicategory.precomp (generatorNerve P Y) r).IsEquivalence :=
      Functor.isEquivalence_of_iso s
    exact Functor.isEquivalence_of_comp_left (phi P B Y) _
  · intro h
    letI := h
    letI : (Bicategory.precomp Y (P.map r) ⋙ phi P A Y).IsEquivalence :=
      Functor.isEquivalence_of_iso s.symm
    exact Functor.isEquivalence_of_comp_right _ (phi P A Y)

variable (J : GrothendieckTopology K) (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)

theorem unitsIffNerves (hc : PresheafCocont P) :
    InvertsUnits J hi P ↔ ∀ Y : E, (generatorNerve P Y).IsStack J := by
  constructor
  · intro hu y
    apply (stackIffUniversal J hi _).mpr
    intro a
    exact (phiTest P a _ y hc ((stackMonad J hi).data.η.app a)).mp
      (precompOfInverse _ (hu a) y)
  · intro h a
    let r := (stackMonad J hi).data.η.app a
    have t (y : E) := (phiTest P a _ y hc r).mpr
      ((stackIffUniversal J hi _).mp (h y) a)
    exact (twoTargets (P.map r)).mpr ⟨t _, t _⟩

theorem emptyGeneratorTest (hc : PresheafCocont P) :
    InvertsUnits J hi P ↔ ∀ y : E, ∀ x : K, (⊥ : Sieve x) ∈ J x →
      Nonempty ((P.obj (rep (op x)) ⟶ y) ≌ Discrete Unit) := by
  rw [unitsIffNerves P J hi hc]
  apply forall_congr'
  intro y
  exact (stackIffFixed J hi (generatorNerve P y)).trans (fixedIffEmpty J hi _)

theorem generatorObstruction (hc : PresheafCocont P) :
    ¬ InvertsUnits J hi P ↔ ∃ y : E, ∃ x : K, (⊥ : Sieve x) ∈ J x ∧
      ¬ Nonempty ((P.obj (rep (op x)) ⟶ y) ≌ Discrete Unit) := by
  rw [emptyGeneratorTest P J hi hc]
  constructor
  · intro h
    obtain ⟨y, hy⟩ := not_forall.mp h
    obtain ⟨x, hx⟩ := not_forall.mp hy
    obtain ⟨hc', hn⟩ := not_forall.mp hx
    exact ⟨y, x, hc', hn⟩
  · rintro ⟨y, x, he, hn⟩ h
    exact hn (h y x he)

theorem generatorFactorIff :
    ((∀ y : E, (generatorNerve P y).IsStack J) ∧ PresheafCocont P) ↔
      ∃ T : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E, NativeCocont T ∧
        Nonempty (Bicategory.Equivalence P ((reflector.{u,u,u,u} J hi).comp T)) := by
  rw [← cocontFactorIff J hi P]
  exact ⟨fun h => ⟨(unitsIffNerves P J hi h.2).mpr h.1, h.2⟩,
    fun h => ⟨(unitsIffNerves P J hi h.2).mp h.1, h.2⟩⟩

end
#print axioms repPost
#print axioms rep
#print axioms repMap
#print axioms repModExt
#print axioms repModIso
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
#print axioms repArrowTransport
#print axioms repEvaluationPre
#print axioms repEvaluationPre_id
#print axioms repEvaluationPre_comp
#print axioms repEvaluation_interchange
#print axioms directArrowId
#print axioms directArrowComp
#print axioms diagram
#print axioms evaluate
#print axioms evaluationEquivalence
#print axioms evaluationSquareAt
#print axioms evaluationSquare
#print axioms denseAction
#print axioms universalLeg
#print axioms universalTest
#print axioms universalSquare
#print axioms generatorNerve
#print axioms phi
#print axioms phiEquiv
#print axioms mappedConeSquare
#print axioms phiSquare
#print axioms phiTest
#print axioms unitsIffNerves
#print axioms emptyGeneratorTest
#print axioms generatorObstruction
#print axioms generatorFactorIff
end KUOS.Architecture.DependentOriginationEtaV52
