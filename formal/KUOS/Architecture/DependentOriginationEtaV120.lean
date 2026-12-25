import KUOS.Architecture.DependentOriginationEtaV119

/-! Base change, slice prestacks, cartesian charts and policy reductions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV120
open CategoryTheory CategoryTheory.Bicategory Opposite
open KUOS.Architecture.DependentOriginationEtaV22
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV115 (compareCover splitReflection)
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV118 (Arrows stackGen stackCriterionD stackToRaw stackToRawCriterion)
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w v t l


open KUOS.Architecture.DependentOriginationEtaV119
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV4 (isStackBot)

section BaseChange
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  {S T : C} (f : T ⟶ S) (P : (Over S)ᵒᵖ ⥤ Type u)

theorem sliceCover {U : Over T} {R : Sieve ((Over.map f).obj U)}
    (h : R ∈ (J.over S) ((Over.map f).obj U)) :
    R.functorPullback (Over.map f) ∈ (J.over T) U := by
  rw [J.mem_over_iff,Sieve.overEquiv_functorPullback_map]
  exact h

def pulledUnit := Functor.whiskerLeft (Over.map f).op ((J.over S).toSheafify P)

theorem pulledLocal : (J.over T).W (pulledUnit J f P) := by
  rw [(J.over T).W_iff_isLocallyBijective]
  constructor
  · constructor
    intro X a b h
    exact sliceCover J f (U := X.unop)
      (Presheaf.equalizerSieve_mem (J.over S) ((J.over S).toSheafify P)
        (X := (Over.map f).op.obj X) a b h)
  · constructor
    intro X a
    exact sliceCover J f (U := X)
      (Presheaf.imageSieve_mem (J.over S) ((J.over S).toSheafify P)
        (U := op ((Over.map f).obj X)) a)

theorem pulledSheaf : Presheaf.IsSheaf (J.over T) ((Over.map f).op ⋙ (J.over S).sheafify P) :=
  ((J.overMapPullback (Type u) f).obj ⟨_,(J.over S).sheafify_isSheaf P⟩).property

variable (Q : (Over T)ᵒᵖ ⥤ Type u) (e : (Over.map f).op ⋙ P ≅ Q)

def baseForward : (Over.map f).op ⋙ (J.over S).sheafify P ⟶ (J.over T).sheafify Q :=
  ((pulledLocal J f P _ ((J.over T).sheafify_isSheaf Q)).2
    (e.hom ≫ (J.over T).toSheafify Q)).choose

theorem baseEquation :
    pulledUnit J f P ≫ baseForward J f P Q e = e.hom ≫ (J.over T).toSheafify Q :=
  ((pulledLocal J f P _ ((J.over T).sheafify_isSheaf Q)).2
    (e.hom ≫ (J.over T).toSheafify Q)).choose_spec

def baseInverse := (J.over T).sheafifyLift (e.inv ≫ pulledUnit J f P) (pulledSheaf J f P)

theorem inverseEquation :
    (J.over T).toSheafify Q ≫ baseInverse J f P Q e = e.inv ≫ pulledUnit J f P :=
  (J.over T).toSheafify_sheafifyLift _ _

def baseIso : (Over.map f).op ⋙ (J.over S).sheafify P ≅ (J.over T).sheafify Q where
  hom := baseForward J f P Q e
  inv := baseInverse J f P Q e
  hom_inv_id := by
    apply (pulledLocal J f P _ (pulledSheaf J f P)).1
    change pulledUnit J f P ≫ _ ≫ _ = pulledUnit J f P ≫ 𝟙 _
    rw [← Category.assoc,baseEquation,Category.assoc,inverseEquation,Iso.hom_inv_id_assoc,
      Category.comp_id]
  inv_hom_id := by
    apply (J.over T).sheafify_hom_ext _ _ ((J.over T).sheafify_isSheaf Q)
    rw [← Category.assoc,inverseEquation,Category.assoc,baseEquation,Iso.inv_hom_id_assoc,
      Category.comp_id]

variable (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) (A B : F.obj ⟨op S⟩)

def homBase : (Over.map f).op ⋙ sections J F A B ≅
    sections J F ((F.map f.op.toLoc).toFunctor.obj A) ((F.map f.op.toLoc).toFunctor.obj B) :=
  baseIso J f _ _ (F.overMapCompPresheafHomIso A B f)

theorem homBaseUnit :
    pulledUnit J f (F.presheafHom A B) ≫ (homBase J f F A B).hom =
      (F.overMapCompPresheafHomIso A B f).hom ≫ insertHom J F _ _ :=
  baseEquation J f _ _ _

theorem homBaseUnique (a : (Over.map f).op ⋙ sections J F A B ⟶
    sections J F ((F.map f.op.toLoc).toFunctor.obj A) ((F.map f.op.toLoc).toFunctor.obj B))
    (h : pulledUnit J f (F.presheafHom A B) ≫ a =
      (F.overMapCompPresheafHomIso A B f).hom ≫ insertHom J F _ _) :
    a = (homBase J f F A B).hom :=
  (pulledLocal J f (F.presheafHom A B) _ (homSheaf J F _ _)).1
    (h.trans (homBaseUnit J f F A B).symm)
end BaseChange


section Slice
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) {S : C}

structure Label (J : GrothendieckTopology C)
    (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) {S : C} (X : (Over S)ᵒᵖ) where
  val : F.obj ⟨op S⟩

instance labelCategory (X : (Over S)ᵒᵖ) : Category.{u} (Label J F X) where
  Hom A B := (sections J F A.val B.val).obj X
  id A := sectionId J F A.val X
  comp {A B D} := KUOS.Architecture.DependentOriginationEtaV119.seq J F A.val B.val D.val X
  id_comp {A B} := seqLeft J F A.val B.val X
  comp_id {A B} := seqRight J F A.val B.val X
  assoc {A B D E} := seqAssoc J F A.val B.val D.val E.val X

variable {X Y Z : (Over S)ᵒᵖ}

def restrictLabel (p : X ⟶ Y) : Label J F X ⥤ Label J F Y where
  obj A := ⟨A.val⟩
  map {A B} a := (sections J F A.val B.val).map p a
  map_id A := idMap J F A.val p
  map_comp {A B D} a b := seqMap J F A.val B.val D.val p a b

def labelCell {p q : X ⟶ Y} (h : p = q) :
    (restrictLabel J F p).toCatHom ⟶ (restrictLabel J F q).toCatHom :=
  NatTrans.toCatHom₂ {
    app A := 𝟙 ((restrictLabel J F p).obj A)
    naturality := by subst q; intros; simp }

def labelId (X : (Over S)ᵒᵖ) : (restrictLabel J F (𝟙 X)).toCatHom ≅ 𝟙 (Cat.of (Label J F X)) :=
  Cat.Hom.isoMk (NatIso.ofComponents (fun A => Iso.refl A) (by
    intro A B a
    change (restrictLabel J F (𝟙 X)).map a ≫ 𝟙 B = 𝟙 A ≫ a
    exact (Category.comp_id _).trans (Eq.trans (by
      exact ConcreteCategory.congr_hom ((sections J F A.val B.val).map_id X) a) (Category.id_comp a).symm)))

def labelComp (p : X ⟶ Y) (q : Y ⟶ Z) : (restrictLabel J F (p ≫ q)).toCatHom ≅
    (restrictLabel J F p).toCatHom ≫ (restrictLabel J F q).toCatHom :=
  Cat.Hom.isoMk (NatIso.ofComponents (fun A => Iso.refl ((restrictLabel J F (p ≫ q)).obj A)) (by
    intro A B a
    rw [Iso.refl_hom,Iso.refl_hom,Category.comp_id,Category.id_comp]
    exact ConcreteCategory.congr_hom ((sections J F A.val B.val).map_comp p q) a))

def sliceSystem (S : C) : Pseudofunctor (LocallyDiscrete (Over S)ᵒᵖ) Cat.{u,u} where
  obj X := Cat.of (Label J F X.as)
  map p := (restrictLabel J F p.as).toCatHom
  map₂ {X Y p q} m := labelCell J F (congrArg (fun a : X ⟶ Y => a.as) (LocallyDiscrete.eq_of_hom m))
  mapId X := labelId J F X.as
  mapComp p q := labelComp J F p.as q.as
  map₂_id _ := rfl
  map₂_comp _ _ := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    exact (Category.id_comp (𝟙 _)).symm
  map₂_whisker_left {X Y Z} f {g h} m := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    let y := (restrictLabel J F (f ≫ g).as).obj x
    change 𝟙 y = 𝟙 y ≫ 𝟙 y ≫ 𝟙 y
    simp
  map₂_whisker_right {X Y Z f g} m h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    let y := (restrictLabel J F f.as).obj x
    change 𝟙 _ = 𝟙 _ ≫ (restrictLabel J F h.as).map (𝟙 y) ≫ 𝟙 _
    simp
  map₂_associator f g h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    let y := (restrictLabel J F (f ≫ g).as).obj x
    change 𝟙 _ = 𝟙 _ ≫ (restrictLabel J F h.as).map (𝟙 y) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp
  map₂_left_unitor f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    change 𝟙 _ = 𝟙 _ ≫ (restrictLabel J F f.as).map (𝟙 x) ≫ 𝟙 _
    simp
  map₂_right_unitor f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    let y := (restrictLabel J F f.as).obj x
    change 𝟙 y = 𝟙 y ≫ 𝟙 y ≫ 𝟙 y
    simp

def sliceHom (X : Over S) (A B : Label J F (op X)) :
    (sliceSystem J F S).presheafHom (S := X) A B ≅
      (Over.forget X).op ⋙ sections J F A.val B.val := by
  refine NatIso.ofComponents (fun _ => Iso.refl _) ?_
  intro U V p
  rw [Iso.refl_hom,Iso.refl_hom,Category.comp_id,Category.id_comp]
  ext a
  let u : Label J F (op U.unop.left) := ⟨A.val⟩
  let v : Label J F (op U.unop.left) := ⟨B.val⟩
  let c := (restrictLabel J F p.unop.left.op).map (show u ⟶ v from a)
  change (𝟙 _ ≫ 𝟙 _) ≫ c ≫ (𝟙 _ ≫ 𝟙 _) = c
  simp

theorem slicePrestack (S : C) : (sliceSystem J F S).IsPrestack (J.over S) where
  isSheaf {X} A B := by
    let a : Label J F (op X) := A
    let b : Label J F (op X) := B
    exact (Presheaf.isSheaf_of_iso_iff (sliceHom J F X a b)).mpr
      (((J.over S).overPullback (Type u) X).obj ⟨_,homSheaf J F a.val b.val⟩).property
end Slice


section Root
variable {C : Type u} [Category.{u} C]

/-- No bound on the number or shape of intermediate covering sieves. -/
structure Root (J : GrothendieckTopology C) where
  root : C
  leg (x : C) : root ⟶ x
  unique (x : C) (a : root ⟶ x) : a = leg x
  mono (x : C) : Mono (leg x)
  covers (x : C) : Sieve.generate (Presieve.ofArrows (fun _ : Unit => root)
    (fun _ => leg x)) ∈ J x
  hit (x : C) (R : Sieve x) : R ∈ J x → R (leg x)

variable {J : GrothendieckTopology C} (b : Root J)
  (F G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})

include b in
theorem rootTest (h : F.IsStack J) (x : C) :
    (F.map (b.leg x).op.toLoc).toFunctor.IsEquivalence := by
  letI := b.mono x
  exact (monoTest F (b.leg x)).mp (F.isStackFor' _ (b.covers x))

section Constant
variable (A : Cat.{u,u}) {x : C} {ι : Type u} {U : ι → C} (f : ∀ i, U i ⟶ x)

def transition (D : (fixedDiagram (C := C) A).DescentData f) (i j : ι) : D.obj i ≅ D.obj j :=
  D.iso (b.leg x) (b.leg (U i)) (b.leg (U j)) (b.unique _ _) (b.unique _ _)

theorem transitionComp (D : (fixedDiagram (C := C) A).DescentData f) (i j k : ι) :
    (transition b A f D i j).hom ≫ (transition b A f D j k).hom =
      (transition b A f D i k).hom :=
  D.hom_comp (b.leg x) (b.leg (U i)) (b.leg (U j)) (b.leg (U k))
    (b.unique _ _) (b.unique _ _) (b.unique _ _)

theorem transitionAt (D : (fixedDiagram (C := C) A).DescentData f) {Y : C} (q : Y ⟶ x)
    {i j : ι} (p : Y ⟶ U i) (r : Y ⟶ U j) (hp : p ≫ f i = q) (hr : r ≫ f j = q) :
    D.hom q p r hp hr = (transition b A f D i j).hom := by
  have k := D.pullHom_hom (b.leg Y) q (b.leg x) (b.unique _ _) p r hp hr
    (b.leg (U i)) (b.leg (U j)) (b.unique _ _) (b.unique _ _)
  let a := D.hom q p r hp hr
  change (𝟙 _ ≫ 𝟙 _) ≫ a ≫ (𝟙 _ ≫ 𝟙 _) = (transition b A f D i j).hom at k
  simpa only [Category.id_comp,Category.comp_id] using k

theorem constantOverlap (M : A) {Y : C} (q : Y ⟶ x) {i j : ι}
    (p : Y ⟶ U i) (r : Y ⟶ U j) (hp : p ≫ f i = q) (hr : r ≫ f j = q) :
    (((fixedDiagram (C := C) A).toDescentData f).obj M).hom q p r hp hr = 𝟙 M := by
  change (𝟙 M ≫ 𝟙 M) ≫ (𝟙 M ≫ 𝟙 M) = 𝟙 M
  simp

def fromRoot (D : (fixedDiagram (C := C) A).DescentData f) (i : ι) :
    ((fixedDiagram (C := C) A).toDescentData f).obj (D.obj i) ≅ D := by
  refine Pseudofunctor.DescentData.isoMk (fun j => transition b A f D i j) ?_
  intro Y q j k p r hp hr
  rw [constantOverlap A f _ q p r hp hr,transitionAt b A f D q p r hp hr]
  change (transition b A f D i j).hom ≫ (transition b A f D j k).hom =
    𝟙 _ ≫ (transition b A f D i k).hom
  rw [Category.id_comp,transitionComp]

include b in
theorem constantEffective (i : ι) : ((fixedDiagram (C := C) A).toDescentData f).IsEquivalence := by
  apply (KUOS.Architecture.DependentOriginationEtaV115.comparisonIff _).mpr
  refine ⟨⟨fun D => ⟨D.obj i,⟨fromRoot b A f D i⟩⟩⟩,?_⟩
  intro M N m
  refine ⟨m.hom i,?_,?_⟩
  · apply Pseudofunctor.DescentData.hom_ext
    intro j
    have k := m.comm (b.leg x) (b.leg (U i)) (b.leg (U j)) (b.unique _ _) (b.unique _ _)
    rw [constantOverlap,constantOverlap] at k
    change m.hom i ≫ 𝟙 _ = 𝟙 _ ≫ m.hom j at k
    rw [Category.id_comp,Category.comp_id] at k
    exact k
  · intro a e
    exact congrArg (fun z => Pseudofunctor.DescentData.Hom.hom z i) e

include b in
theorem constantStack : (fixedDiagram (C := C) A).IsStack J := by
  apply Pseudofunctor.IsStack.of_isStackFor
  intro x R h
  rw [Pseudofunctor.isStackFor_iff]
  exact constantEffective b A _ ⟨Over.mk (b.leg x),b.hit x R h⟩
end Constant

abbrev flat := fixedDiagram (C := C) (F.obj ⟨op b.root⟩)

abbrev legAt (X : LocallyDiscrete Cᵒᵖ) : X ⟶ LocallyDiscrete.mk (op b.root) :=
  (b.leg X.as.unop).op.toLoc

theorem legComp {X Y : LocallyDiscrete Cᵒᵖ} (f : X ⟶ Y) :
    f ≫ legAt b Y = legAt b X :=
  congrArg (fun a : b.root ⟶ X.as.unop => a.op.toLoc)
    (b.unique _ (b.leg Y.as.unop ≫ f.as.unop))

def restrictUnit : F ⟶ flat b F where
  app X := F.map (legAt b X)
  naturality {X Y} f := (F.mapComp' f (legAt b Y) (legAt b X) (legComp b f)).symm
  naturality_naturality {X Y f g} m := by
    have e := LocallyDiscrete.eq_of_hom m
    subst g
    have k : m = 𝟙 f := Subsingleton.elim _ _
    subst m
    simp
  naturality_id X := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    change (F.mapComp' (𝟙 X) (legAt b X) (legAt b X) (Category.id_comp _)).inv.toNatTrans.app x ≫ 𝟙 _ =
      (F.map (legAt b X)).toFunctor.map ((F.mapId X).hom.toNatTrans.app x) ≫ 𝟙 _ ≫ 𝟙 _
    rw [F.mapComp'_id_comp_inv]
    simp
  naturality_comp {X Y Z} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    have e := congrArg (fun m => m.toNatTrans.app x)
      (F.mapComp'₀₂₃_inv f g (legAt b Z) (f ≫ g) (legAt b Y) (legAt b X)
        rfl (legComp b g) (legComp b (f ≫ g)))
    rw [F.mapComp'_eq_mapComp] at e
    simpa [flat,fixedDiagram] using e

def repeatAt (p : F ⟶ G) : flat b F ⟶ flat b G where
  app _ := p.app ⟨op b.root⟩
  naturality _ := Iso.refl _
  naturality_naturality := by intros; simp [fixedDiagram]
  naturality_id := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]
  naturality_comp := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]

def repeatHom : (F ⟶ G) ⥤ (flat b F ⟶ flat b G) where
  obj := repeatAt b F G
  map m := { as := {
    app := fun _ => m.as.app ⟨op b.root⟩
    naturality := by
      intro X Y f
      apply Cat.Hom₂.ext
      apply NatTrans.ext
      funext x
      change (m.as.app ⟨op b.root⟩).toNatTrans.app x ≫ 𝟙 _ =
        𝟙 _ ≫ (m.as.app ⟨op b.root⟩).toNatTrans.app x
      rw [Category.id_comp,Category.comp_id] } }
  map_id _ := by apply Pseudofunctor.StrongTrans.homCategory.ext; intro X; rfl
  map_comp _ _ := by apply Pseudofunctor.StrongTrans.homCategory.ext; intro X; rfl

def unitSquareAt (p : F ⟶ G) : restrictUnit b F ≫ repeatAt b F G p ≅ p ≫ restrictUnit b G := by
  refine Pseudofunctor.StrongTrans.isoMk (fun X => p.naturality (legAt b X)) ?_
  intro X Y f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  let k := f.as.unop
  let a := b.leg Y.as.unop
  let d := b.leg X.as.unop
  have h : a ≫ k = d := b.unique _ _
  let A := (p.app ⟨op b.root⟩).toFunctor
  let B := (G.map a.op.toLoc).toFunctor
  let r := (F.map k.op.toLoc).toFunctor.obj x
  let s := (p.app X).toFunctor.obj x
  let i := (Cat.Hom.toNatIso (F.mapComp' k.op.toLoc a.op.toLoc d.op.toLoc (legComp b f))).app x
  let j := (Cat.Hom.toNatIso (G.mapComp' k.op.toLoc a.op.toLoc d.op.toLoc (legComp b f))).app s
  have e : (rho p d x).hom ≫ j.hom =
      A.map i.hom ≫ (rho p a r).hom ≫ B.map (rho p k x).hom := rho_comp p k a d h x
  change (rho p a r).hom ≫ (𝟙 _ ≫ B.map (rho p k x).hom ≫ 𝟙 _ ≫ j.inv ≫ 𝟙 _) =
    (𝟙 _ ≫ A.map i.inv ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫ (rho p d x).hom
  simp only [Category.id_comp,Category.comp_id]
  apply (cancel_mono j.hom).mp
  simp only [Category.assoc,Iso.inv_hom_id,Category.comp_id,e,← Functor.map_comp_assoc]
  erw [A.map_id ((F.map k.op.toLoc ≫ F.map a.op.toLoc).toFunctor.obj x)]
  rw [Category.id_comp]

def compareUnit : repeatHom b F G ⋙ Bicategory.precomp (flat b G) (restrictUnit b F) ≅
    Bicategory.postcomp F (restrictUnit b G) := by
  refine NatIso.ofComponents (unitSquareAt b F G) ?_
  intro p q m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  exact m.as.naturality (legAt b X)

def rootIso : (restrictUnit b F).app ⟨op b.root⟩ ≅ 𝟙 _ := by
  change F.map (b.leg b.root).op.toLoc ≅ 𝟙 _
  rw [← b.unique b.root (𝟙 _)]
  exact F.mapId _

def secondSquare (p : flat b F ⟶ G) :
    repeatAt b F G (restrictUnit b F ≫ p) ≅
      restrictUnit b (flat b F) ≫ repeatAt b (flat b F) G p := by
  refine Pseudofunctor.StrongTrans.isoMk
    (fun _ => Bicategory.whiskerRightIso (rootIso b F) (p.app ⟨op b.root⟩)) ?_
  intro X Y f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  let A := (p.app ⟨op b.root⟩).toFunctor
  let m := A.map ((rootIso b F).hom.toNatTrans.app x)
  change m ≫ (𝟙 _ ≫ A.map (((restrictUnit b (flat b F)).naturality f).hom.toNatTrans.app x) ≫
    𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) = 𝟙 _ ≫ m
  have e : ((restrictUnit b (flat b F)).naturality f).hom.toNatTrans.app x = 𝟙 x := by
    change ((flat b F).mapComp' f (legAt b Y) (legAt b X) (legComp b f)).inv.toNatTrans.app x = 𝟙 x
    have aux : ∀ (q : X ⟶ LocallyDiscrete.mk (op b.root)) (h : f ≫ legAt b Y = q),
        ((flat b F).mapComp' f (legAt b Y) q h).inv.toNatTrans.app x = 𝟙 x := by
      intro q h
      subst q
      rw [Pseudofunctor.mapComp'_eq_mapComp]
      rfl
    exact aux _ (legComp b f)
  rw [e]
  erw [A.map_id x]
  simp only [Category.id_comp,Category.comp_id]
  exact Category.comp_id m

def compareTwice : Bicategory.precomp G (restrictUnit b F) ⋙ repeatHom b F G ≅
    Bicategory.postcomp (flat b F) (restrictUnit b G) := by
  refine Iso.trans ?_ (compareUnit b (flat b F) G)
  refine NatIso.ofComponents (secondSquare b F G) ?_
  intro p q m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  exact ((m.as.app ⟨op b.root⟩).toNatTrans.naturality
    ((rootIso b F).hom.toNatTrans.app x)).symm

theorem postUnit (h : G.IsStack J) : (Bicategory.postcomp F (restrictUnit b G)).IsEquivalence := by
  let e := KUOS.Architecture.DependentOriginationEtaV11.promote (restrictUnit b G) (fun X => rootTest b G h X.as.unop)
  let E := CategoryTheory.Equivalence.mk (Bicategory.postcomp F e.inv)
    (Bicategory.postcomp F e.hom)
    ((Bicategory.rightUnitorNatIso F _).symm ≪≫
      (Bicategory.postcomposing F _ _).mapIso e.counit.symm ≪≫
      (Bicategory.associatorNatIsoLeft F e.inv e.hom).symm)
    (Bicategory.associatorNatIsoLeft F e.hom e.inv ≪≫
      (Bicategory.postcomposing F _ _).mapIso e.unit.symm ≪≫
      Bicategory.rightUnitorNatIso F _)
  exact E.isEquivalence_inverse


theorem homUniversal (h : G.IsStack J) : (Bicategory.precomp G (restrictUnit b F)).IsEquivalence := by
  letI := postUnit b F G h
  letI := postUnit b (flat b F) G h
  letI : (Bicategory.precomp G (restrictUnit b F) ⋙ repeatHom b F G).IsEquivalence :=
    Functor.isEquivalence_of_iso (compareTwice b F G).symm
  letI : (repeatHom b F G ⋙ Bicategory.precomp (flat b G) (restrictUnit b F)).IsEquivalence :=
    Functor.isEquivalence_of_iso (compareUnit b F G).symm
  exact cancelPair (Bicategory.precomp G (restrictUnit b F)) (repeatHom b F G)
    (Bicategory.precomp (flat b G) (restrictUnit b F))


def rootArrows (b : Root J) : Arrows J where
  out F := ⟨flat b F,constantStack b _⟩
  edge F := restrictUnit b F
  test F Z := homUniversal b F Z.val Z.property

def rootCoherent (b : Root J) (E : Type w) [Bicategory.{u,u} E] :=
  KUOS.Architecture.DependentOriginationEtaV118.stackDCoherent J (rootArrows b) E

theorem rootUniversal (b : Root J) (E : Type w) [Bicategory.{u,u} E] :
    LocalAndEssential (stackGen J (rootArrows b) E) :=
  (KUOS.Architecture.DependentOriginationEtaV118.stackDUniversal J (rootArrows b) E).1

open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
theorem localizedUniversal (W : MorphismProperty C) {T : GrothendieckTopology (LocalizedContext W)}
    (a : Root T) : LocalAndEssential (stackToRaw W T (rootArrows a)) :=
  stackToRawCriterion W T _

def rootTopology (o : C) (l : ∀ x : C, o ⟶ x) (k : ∀ x (p : o ⟶ x), p = l x) :
    GrothendieckTopology C where
  sieves x := {R | R (l x)}
  top_mem' _ := trivial
  pullback_stable' X Y R f h := by
    change R (l Y ≫ f)
    rw [k X (l Y ≫ f)]
    exact h
  transitive' X _ h R a := by
    have z := @a o (l X) h
    change R (l o ≫ l X) at z
    rw [k X (l o ≫ l X)] at z
    exact z

def generatedRoot (o : C) (l : ∀ x : C, o ⟶ x) (k : ∀ x (p : o ⟶ x), p = l x)
    (m : ∀ x, Mono (l x)) : Root (rootTopology o l k) where
  root := o
  leg := l
  unique := k
  mono := m
  covers _ := Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ())
  hit _ _ h := h
end Root


section Patches
open Pseudofunctor.DescentData
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) {X Y : C}

abbrev legsOf (R : Sieve X) (i : R.arrows.category) : i.obj.left ⟶ X := i.obj.hom

structure Chart (X : C) where
  sieve : Sieve X
  covers : sieve ∈ J X
  datum : F.DescentData (legsOf sieve)

def chartIndex (R : Sieve X) (f : Y ⟶ X) (i : (R.pullback f).arrows.category) :
    R.arrows.category := ⟨Over.mk (i.obj.hom ≫ f), i.property⟩

def chartPull (R : Sieve X) (f : Y ⟶ X) :
    F.DescentData (legsOf R) ⥤ F.DescentData (legsOf (R.pullback f)) :=
  pullFunctor F (p := f) (α := chartIndex R f) (p' := fun _ => 𝟙 _)
    (fun _ => Category.id_comp _)

def pullChart (D : Chart J F X) (f : Y ⟶ X) : Chart J F Y :=
  ⟨_, J.pullback_stable f D.covers, (chartPull F D.sieve f).obj D.datum⟩

def finer {R S : Sieve X} (h : S ≤ R) :
    F.DescentData (legsOf R) ⥤ F.DescentData (legsOf S) :=
  pullFunctor F (p := 𝟙 X) (α := fun i => ⟨i.obj,h _ i.property⟩)
    (p' := fun _ => 𝟙 _) (fun _ => (Category.id_comp _).trans (Category.comp_id _).symm)

def finerIso {R S : Sieve X} (h : S ≤ R) :
    compareCover F R ⋙ finer F h ≅ compareCover F S :=
  toDescentDataCompPullFunctorIso F (f := legsOf R) (f' := legsOf S)
      (p := 𝟙 X) (α := fun i => ⟨i.obj,h _ i.property⟩) (p' := fun _ => 𝟙 _)
      (fun _ => (Category.id_comp _).trans (Category.comp_id _).symm) ≪≫
    Functor.isoWhiskerRight (Cat.Hom.toNatIso (F.mapId ⟨op X⟩)) (compareCover F S) ≪≫
    Functor.leftUnitor _

theorem coverEquiv [F.IsStack J] (R : Sieve X) (h : R ∈ J X) :
    (compareCover F R).IsEquivalence :=
  (Pseudofunctor.isStackFor_iff _ _).mp (F.isStackFor' R h)

variable (D E : Chart J F X)

def realize [F.IsStack J] : F.obj ⟨op X⟩ := by
  letI := coverEquiv J F D.sieve D.covers
  exact (compareCover F D.sieve).objPreimage D.datum

def realizes [F.IsStack J] :
    (compareCover F D.sieve).obj (realize J F D) ≅ D.datum := by
  letI := coverEquiv J F D.sieve D.covers
  exact (compareCover F D.sieve).objObjPreimageIso D.datum

def onFiner [F.IsStack J] {S : Sieve X} (h : S ≤ D.sieve) :
    (compareCover F S).obj (realize J F D) ≅ (finer F h).obj D.datum :=
  ((finerIso F h).app _).symm ≪≫ (finer F h).mapIso (realizes J F D)

def commonComparison [F.IsStack J] {S : Sieve X} (hs : S ∈ J X)
    (a : S ≤ D.sieve) (b : S ≤ E.sieve) :
    (realize J F D ⟶ realize J F E) ≃
      ((finer F a).obj D.datum ⟶ (finer F b).obj E.datum) := by
  letI := coverEquiv J F S hs
  let L := compareCover F S
  let k : (realize J F D ⟶ realize J F E) ≃
      (L.obj (realize J F D) ⟶ L.obj (realize J F E)) :=
    ⟨L.map,L.preimage,fun _ => L.map_injective (L.map_preimage _),fun _ => L.map_preimage _⟩
  exact k.trans
    (Iso.homCongr (onFiner J F D a) (onFiner J F E b))

theorem compareUnique [F.IsStack J]
    (m : (finer F (show D.sieve ⊓ E.sieve ≤ D.sieve from inf_le_left)).obj D.datum ⟶
      (finer F (show D.sieve ⊓ E.sieve ≤ E.sieve from inf_le_right)).obj E.datum) :
    ∃! t : realize J F D ⟶ realize J F E,
      commonComparison J F D E (J.intersection_covering D.covers E.covers)
        inf_le_left inf_le_right t = m := by
  let e := commonComparison J F D E (J.intersection_covering D.covers E.covers)
    inf_le_left inf_le_right
  exact ⟨e.symm m,e.apply_symm_apply m,fun t h => e.injective (h.trans (e.apply_symm_apply m).symm)⟩

def glueIso [F.IsStack J] {S : Sieve X} (hs : S ∈ J X)
    (a : S ≤ D.sieve) (b : S ≤ E.sieve)
    (i : (finer F a).obj D.datum ≅ (finer F b).obj E.datum) :
    realize J F D ≅ realize J F E := by
  letI := coverEquiv J F S hs
  exact (compareCover F S).preimageIso (onFiner J F D a ≪≫ i ≪≫ (onFiner J F E b).symm)

def imageChart {G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}}
    (p : F ⟶ G) : Chart J G X :=
  ⟨D.sieve,D.covers,(descMap p (legsOf D.sieve)).obj D.datum⟩

def restrictedRealization [F.IsStack J] (p : Y ⟶ X) :
    realize J F (pullChart J F D p) ≅ (F.map p.op.toLoc).toFunctor.obj (realize J F D) := by
  letI := coverEquiv J F _ (J.pullback_stable p D.covers)
  apply (compareCover F (D.sieve.pullback p)).preimageIso
  exact realizes J F (pullChart J F D p) ≪≫
    (chartPull F D.sieve p).mapIso (realizes J F D).symm ≪≫
    (toDescentDataCompPullFunctorIso F (f := legsOf D.sieve)
      (f' := legsOf (D.sieve.pullback p)) (p := p) (α := chartIndex D.sieve p)
      (p' := fun _ => 𝟙 _) (fun _ => Category.id_comp _)).app _

def recoverOnRefinement {S : Sieve X} (a : S ≤ D.sieve)
    [(finer F a).Full] [(finer F a).Faithful] (M : F.obj ⟨op X⟩)
    (k : (compareCover F S).obj M ≅ (finer F a).obj D.datum) :
    (compareCover F D.sieve).obj M ≅ D.datum :=
  (finer F a).preimageIso ((finerIso F a).app M ≪≫ k)

theorem effectiveOnRefinement [F.IsPrestack J]
    (h : ∀ (X : C) (D : Chart J F X), ∃ (S : Sieve X) (a : S ≤ D.sieve),
      S ∈ J X ∧ (finer F a).Full ∧ (finer F a).Faithful ∧
      ∃ M : F.obj ⟨op X⟩, Nonempty ((compareCover F S).obj M ≅ (finer F a).obj D.datum)) :
    F.IsStack J where
  essSurj_of_sieve {X} R hR := by
    constructor
    intro d
    let D : Chart J F X := ⟨R,hR,d⟩
    obtain ⟨S,a,_,hf,hg,M,⟨k⟩⟩ := h X D
    exact ⟨M,⟨recoverOnRefinement J F D a M k⟩⟩
end Patches


section Higher
open KUOS.Architecture.DependentOriginationEtaV112
open KUOS.Architecture.DependentOriginationEtaV117
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V : Port.{u,w,v,t,l} step g} {p q r : U ⟶ V}

inductive Move : {p q : U ⟶ V} → Trail p q → Trail p q → Type (max u w v t l) where
  | atom {p q : U ⟶ V} {x y : Trail p q} (a : Contraction x y) : Move x y
  | before {p q r : U ⟶ V} (z : Trail p q) {x y : Trail q r} (a : Move x y) :
      Move (follow z x) (follow z y)
  | after {p q r : U ⟶ V} {x y : Trail p q} (a : Move x y) (z : Trail q r) :
      Move (follow x z) (follow y z)

theorem moveSound {x y : Trail p q} (a : Move x y) :
    total x = total y ∧ (bill y).length ≤ (bill x).length := by
  induction a with
  | atom a => exact contractionSound a
  | before z a ih =>
    rw [followTotal,followTotal,ih.1,followBill,followBill,List.length_append,List.length_append]
    exact ⟨rfl,Nat.add_le_add_left ih.2 _⟩
  | after a z ih =>
    rw [followTotal,followTotal,ih.1,followBill,followBill,List.length_append,List.length_append]
    exact ⟨rfl,Nat.add_le_add_right ih.2 _⟩

inductive Reduction : Trail p q → Trail p q → Type (max u w v t l) where
  | stop (x : Trail p q) : Reduction x x
  | next {x y z : Trail p q} (a : Move x y) (b : Reduction y z) : Reduction x z

variable {x y z w' : Trail p q}
def joinRed {x y : Trail p q} : Reduction x y → Reduction y z → Reduction x z
  | .stop _, b => b
  | .next a c, b => .next a (joinRed c b)

theorem joinStop (a : Reduction x y) : joinRed a (.stop _) = a := by
  induction a with
  | stop => rfl
  | next a b ih => exact congrArg (Reduction.next a) ih

theorem joinAssoc (a : Reduction x y) (b : Reduction y z) (c : Reduction z w') :
    joinRed (joinRed a b) c = joinRed a (joinRed b c) := by
  induction a with
  | stop => rfl
  | next a d ih => exact congrArg (Reduction.next a) (ih b)

scoped instance reductionCategory (p q : U ⟶ V) : Category (Trail p q) where
  Hom := Reduction
  id := Reduction.stop
  comp := joinRed
  id_comp _ := rfl
  comp_id := joinStop
  assoc := joinAssoc

theorem reductionSound (a : Reduction x y) :
    total x = total y ∧ (bill y).length ≤ (bill x).length := by
  induction a with
  | stop => exact ⟨rfl,le_rfl⟩
  | next a b ih => exact ⟨(moveSound a).1.trans ih.1,le_trans ih.2 (moveSound a).2⟩

def beforeRed (h : Trail p q) {x y : Trail q r} :
    Reduction x y → Reduction (follow h x) (follow h y)
  | .stop _ => .stop _
  | .next a b => .next (.before h a) (beforeRed h b)

theorem beforeJoin (h : Trail p q) {x y z : Trail q r} (a : Reduction x y) (b : Reduction y z) :
    beforeRed h (joinRed a b) = joinRed (beforeRed h a) (beforeRed h b) := by
  induction a with
  | stop => rfl
  | next a c ih => exact congrArg (Reduction.next (.before h a)) (ih b)

def beforeFunctor (h : Trail p q) : Trail q r ⥤ Trail p r where
  obj x := follow h x
  map a := beforeRed h a
  map_id _ := rfl
  map_comp a b := beforeJoin h a b

def afterRed (h : Trail q r) {x y : Trail p q} :
    Reduction x y → Reduction (follow x h) (follow y h)
  | .stop _ => .stop _
  | .next a b => .next (.after a h) (afterRed h b)

theorem afterJoin (h : Trail q r) {x y z : Trail p q} (a : Reduction x y) (b : Reduction y z) :
    afterRed h (joinRed a b) = joinRed (afterRed h a) (afterRed h b) := by
  induction a with
  | stop => rfl
  | next a c ih => exact congrArg (Reduction.next (.after a h)) (ih b)

def afterFunctor (h : Trail q r) : Trail p q ⥤ Trail p r where
  obj x := follow x h
  map a := afterRed h a
  map_id _ := rfl
  map_comp a b := afterJoin h a b

theorem distinguish (x : Trail p q) :
    (Reduction.stop x) ≠ Reduction.next (.atom (.refl x)) (.stop x) := by
  intro h
  cases h

theorem noExpansion :
    ¬ Nonempty (Reduction (singleStep (total (firstLeft readA readB))) (firstLeft readA readB)) := by
  rintro ⟨a⟩
  exact (show ¬ (2 ≤ (1 : ℕ)) by decide) (reductionSound a).2
end Higher
end
#print axioms sliceCover
#print axioms pulledUnit
#print axioms pulledLocal
#print axioms pulledSheaf
#print axioms baseForward
#print axioms baseEquation
#print axioms baseInverse
#print axioms inverseEquation
#print axioms baseIso
#print axioms homBase
#print axioms homBaseUnit
#print axioms homBaseUnique
#print axioms Label
#print axioms labelCategory
#print axioms restrictLabel
#print axioms labelCell
#print axioms labelId
#print axioms labelComp
#print axioms sliceSystem
#print axioms sliceHom
#print axioms slicePrestack
#print axioms Root
#print axioms rootTest
#print axioms transition
#print axioms transitionComp
#print axioms transitionAt
#print axioms constantOverlap
#print axioms fromRoot
#print axioms constantEffective
#print axioms constantStack
#print axioms flat
#print axioms legAt
#print axioms legComp
#print axioms restrictUnit
#print axioms repeatAt
#print axioms repeatHom
#print axioms unitSquareAt
#print axioms compareUnit
#print axioms rootIso
#print axioms secondSquare
#print axioms compareTwice
#print axioms postUnit
#print axioms homUniversal
#print axioms rootArrows
#print axioms rootCoherent
#print axioms rootUniversal
#print axioms localizedUniversal
#print axioms rootTopology
#print axioms generatedRoot
#print axioms legsOf
#print axioms Chart
#print axioms chartIndex
#print axioms chartPull
#print axioms pullChart
#print axioms finer
#print axioms finerIso
#print axioms coverEquiv
#print axioms realize
#print axioms realizes
#print axioms onFiner
#print axioms commonComparison
#print axioms compareUnique
#print axioms glueIso
#print axioms imageChart
#print axioms restrictedRealization
#print axioms recoverOnRefinement
#print axioms effectiveOnRefinement
#print axioms moveSound
#print axioms joinRed
#print axioms joinStop
#print axioms joinAssoc
#print axioms reductionCategory
#print axioms reductionSound
#print axioms beforeRed
#print axioms beforeJoin
#print axioms beforeFunctor
#print axioms afterRed
#print axioms afterJoin
#print axioms afterFunctor
#print axioms distinguish
#print axioms noExpansion
end KUOS.Architecture.DependentOriginationEtaV120
