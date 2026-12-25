import KUOS.Architecture.DependentOriginationEtaV124

/-! Descent of pullback comparisons and directed six-cells.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV125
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


open KUOS.Architecture.DependentOriginationEtaV120
open Pseudofunctor.DescentData Pseudofunctor.LocallyDiscreteOpToCat


open KUOS.Architecture.DependentOriginationEtaV121


open KUOS.Architecture.DependentOriginationEtaV122

open KUOS.Architecture.DependentOriginationEtaV123

open KUOS.Architecture.DependentOriginationEtaV124
open KUOS.Architecture.DependentOriginationEtaV119 (seq)

section Sections
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  {S T U : C} (f : T ⟶ S) (g : U ⟶ T)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
  {M N : F.obj ⟨op U⟩}

def constantLeg (m : M ⟶ N) (X : (Over U)ᵒᵖ) :=
  (insertHom J F M N).app X ((F.map X.unop.hom.op.toLoc).toFunctor.map m)

theorem constantMap (m : M ⟶ N) {X Y : (Over U)ᵒᵖ} (p : X ⟶ Y) :
    (sections J F M N).map p (constantLeg J F m X) = constantLeg J F m Y := by
  unfold constantLeg
  rw [← NatTrans.naturality_apply]
  exact congrArg ((insertHom J F M N).app Y)
    (pullMap (F := F) m X.unop.hom p.unop.left Y.unop.hom (Over.w p.unop))

variable (A B : F.obj ⟨op S⟩)

theorem allSections (X : (Over U)ᵒᵖ)
    (s : (sections J F ((F.map (g ≫ f).op.toLoc).toFunctor.obj A)
      ((F.map (g ≫ f).op.toLoc).toFunctor.obj B)).obj X) :
    (comparisonHom J f g F A B).hom.app X s =
      seq J F _ _ _ X (constantLeg J F (baseObject f g F A).inv X)
        (seq J F _ _ _ X s (constantLeg J F (baseObject f g F B).hom X)) := by
  apply localExt (J.over U) _ (Presheaf.imageSieve_mem (J.over U) (insertHom J F _ _) s)
  rintro Y p ⟨x,hx⟩
  rw [← NatTrans.naturality_apply,seqMap,seqMap,constantMap,constantMap]
  erw [← hx]
  unfold constantLeg
  rw [seqInsert,seqInsert]
  let e := F.overMapCompPresheafHomIso A B (g ≫ f)
  have h := comparisonUnit J f g F A B (op Y) (e.inv.app (op Y) x)
  erw [Iso.inv_hom_id_app_apply] at h
  exact h

def turn (X : (Over U)ᵒᵖ) :=
  (NatIso.op (Over.mapComp g f).symm).hom.app X

theorem twoSteps (X : (Over U)ᵒᵖ)
    (s : (sections J F A B).obj ((Over.map (g ≫ f)).op.obj X)) :
    (homBase J g F ((F.map f.op.toLoc).toFunctor.obj A)
      ((F.map f.op.toLoc).toFunctor.obj B)).hom.app X
      ((homBase J f F A B).hom.app ((Over.map g).op.obj X)
        ((sections J F A B).map (turn f g X) s)) =
    (comparisonHom J f g F A B).hom.app X ((homBase J (g ≫ f) F A B).hom.app X s) := by
  have e := congrArg (fun a => a.hom.app X) (comparisonCoherent J f g F A B)
  exact (ConcreteCategory.congr_hom e s).symm

theorem tipPath :
    tipArrow f ≫ (Over.map f).op.map (tipArrow g) =
      tipArrow (g ≫ f) ≫ turn f g (tip U) := by
  apply Quiver.Hom.unop_inj
  apply Over.OverMorphism.ext
  change (𝟙 U ≫ g) ≫ 𝟙 T ≫ f = 𝟙 U ≫ 𝟙 U ≫ g ≫ f
  simp

theorem tipComparison (m : (sections J F A B).obj (tip S)) :
    (reindex J F g).map ((reindex J F f).map (X := ⟨A⟩) (Y := ⟨B⟩) m) =
    (comparisonHom J f g F A B).hom.app (tip U)
      ((reindex J F (g ≫ f)).map (X := ⟨A⟩) (Y := ⟨B⟩) m) := by
  let P := sections J F A B
  have e : P.map ((Over.map f).op.map (tipArrow g)) (P.map (tipArrow f) m) =
      P.map (turn f g (tip U)) (P.map (tipArrow (g ≫ f)) m) := by
    have h := congrArg P.map (tipPath f g)
    rw [P.map_comp,P.map_comp] at h
    exact ConcreteCategory.congr_hom h m
  change (homBase J g F _ _).hom.app (tip U)
    ((sections J F _ _).map (tipArrow g) ((homBase J f F A B).hom.app (tip T)
      (P.map (tipArrow f) m))) = _
  rw [changeMap,e]
  exact twoSteps J f g F A B _ _

def compIso : (reindex J F (g ≫ f)).toCatHom ≅
    (reindex J F f).toCatHom ≫ (reindex J F g).toCatHom :=
  Cat.Hom.isoMk (NatIso.ofComponents
    (fun a => (firstAt J F U).mapIso (baseObject f g F a.val)) (by
      intro a b m
      let u := (firstAt J F U).mapIso (baseObject f g F a.val)
      let v := (firstAt J F U).mapIso (baseObject f g F b.val)
      let n := (reindex J F (g ≫ f)).map m
      have e : (reindex J F g).map ((reindex J F f).map m) = u.inv ≫ n ≫ v.hom :=
        (tipComparison J f g F a.val b.val m).trans (allSections J f g F a.val b.val _ _)
      change n ≫ v.hom = u.hom ≫ (reindex J F g).map ((reindex J F f).map m)
      rw [e,Iso.hom_inv_id_assoc]))


def objectUnit (A : F.obj ⟨op S⟩) :=
  (Cat.Hom.toNatIso (F.mapId ⟨op S⟩)).app A

def pad (X : (Over S)ᵒᵖ) : X ⟶ (Over.map (𝟙 S)).op.obj X :=
  (Over.homMk (𝟙 X.unop.left) (by change 𝟙 _ ≫ X.unop.hom = X.unop.hom ≫ 𝟙 S; simp) : (Over.map (𝟙 S)).obj X.unop ⟶ X.unop).op

theorem rawIdAux (p q : T ⟶ S) (h : p ≫ 𝟙 S = q) (k : 𝟙 T ≫ p = q)
    (m : (F.map p.op.toLoc).toFunctor.obj A ⟶ (F.map p.op.toLoc).toFunctor.obj B) :
    let e := Cat.Hom.toNatIso (F.mapComp' (𝟙 (LocallyDiscrete.mk (op S))) p.op.toLoc q.op.toLoc
      (by change (p ≫ 𝟙 S).op.toLoc = _; rw [h]))
    ((e.app A).inv ≫ pullHom (F := F) (M₁ := A) (M₂ := B) (f₁ := p) (f₂ := p)
      m (𝟙 T) q q k k) ≫ (e.app B).hom =
    (F.map p.op.toLoc).toFunctor.map (objectUnit F A).hom ≫ m ≫
      (F.map p.op.toLoc).toFunctor.map (objectUnit F B).inv := by
  have t : p = q := (Category.id_comp p).symm.trans k
  cases t
  dsimp only [Cat.Hom.toNatIso,objectUnit]
  rw [pullHom_id]
  change ((F.mapComp' (𝟙 (LocallyDiscrete.mk (op S))) p.op.toLoc p.op.toLoc (Category.id_comp _)).inv.toNatTrans.app A ≫ m) ≫
    (F.mapComp' (𝟙 (LocallyDiscrete.mk (op S))) p.op.toLoc p.op.toLoc (Category.id_comp _)).hom.toNatTrans.app B = _
  rw [F.mapComp'_id_comp_inv,F.mapComp'_id_comp_hom]
  simp

theorem rawId (X : (Over S)ᵒᵖ) (m : (F.presheafHom A B).obj X) :
    (F.overMapCompPresheafHomIso A B (𝟙 S)).hom.app X
      ((F.presheafHom A B).map (pad X) m) =
    (F.map X.unop.hom.op.toLoc).toFunctor.map (objectUnit F A).hom ≫ m ≫
      (F.map X.unop.hom.op.toLoc).toFunctor.map (objectUnit F B).inv :=
  rawIdAux F A B X.unop.hom _ rfl ((Category.id_comp _).trans (Category.comp_id _).symm) m

theorem padSquare {X Y : (Over S)ᵒᵖ} (p : X ⟶ Y) :
    pad X ≫ (Over.map (𝟙 S)).op.map p = p ≫ pad Y := by
  apply Quiver.Hom.unop_inj
  apply Over.OverMorphism.ext
  exact (Category.comp_id p.unop.left).trans (Category.id_comp _).symm

theorem idSections (X : (Over S)ᵒᵖ) (s : (sections J F A B).obj X) :
    (homBase J (𝟙 S) F A B).hom.app X ((sections J F A B).map (pad X) s) =
    seq J F _ _ _ X (constantLeg J F (objectUnit F A).hom X)
      (seq J F _ _ _ X s (constantLeg J F (objectUnit F B).inv X)) := by
  apply localExt (J.over S) _ (Presheaf.imageSieve_mem (J.over S) (insertHom J F A B) s)
  rintro Y p ⟨x,hx⟩
  erw [changeMap,seqMap,seqMap,constantMap,constantMap]
  have e := congrArg (sections J F A B).map (padSquare p.op)
  rw [CategoryTheory.Functor.map_comp,CategoryTheory.Functor.map_comp] at e
  have d := ConcreteCategory.congr_hom e s
  change (sections J F A B).map _ ((sections J F A B).map (pad X) s) =
    (sections J F A B).map (pad (op Y)) ((sections J F A B).map p.op s) at d
  erw [d,← hx]
  unfold constantLeg
  erw [seqInsert,seqInsert,← NatTrans.naturality_apply,changeRaw,rawId]

def idIso (S : C) : (reindex J F (𝟙 S)).toCatHom ≅ 𝟙 (Cat.of (Label J F (tip S))) :=
  Cat.Hom.isoMk (NatIso.ofComponents
    (fun a => (firstAt J F S).mapIso (objectUnit F a.val)) (by
      intro a b m
      let u := (firstAt J F S).mapIso (objectUnit F a.val)
      let v := (firstAt J F S).mapIso (objectUnit F b.val)
      have t : tipArrow (𝟙 S) = pad (tip S) := by
        apply Quiver.Hom.unop_inj
        apply Over.OverMorphism.ext
        exact Category.id_comp (𝟙 S)
      have e : (reindex J F (𝟙 S)).map m = u.hom ≫ m ≫ v.inv := by
        change (homBase J (𝟙 S) F a.val b.val).hom.app (tip S)
          ((sections J F a.val b.val).map (tipArrow (𝟙 S)) m) = _
        rw [t]
        exact idSections J F a.val b.val _ _
      change (reindex J F (𝟙 S)).map m ≫ v.hom = u.hom ≫ m
      rw [e,Category.assoc,Category.assoc,Iso.inv_hom_id,Category.comp_id]))
end Sections

section Global
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
    (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
    {X Y Z : LocallyDiscrete Cᵒᵖ}

def arrow {X Y : LocallyDiscrete Cᵒᵖ} (f : X ⟶ Y) :=
  (reindex J F f.as.unop).toCatHom

def cell {f g : X ⟶ Y} (k : f ⟶ g) : arrow J F f ⟶ arrow J F g :=
  eqToHom (congrArg (fun t : X ⟶ Y => arrow J F t) (LocallyDiscrete.eq_of_hom k))

theorem cellAt {f g : X ⟶ Y} (k : f ⟶ g) (a : Label J F (tip X.as.unop)) :
    (cell J F k).toNatTrans.app a =
    (firstAt J F Y.as.unop).map ((F.map₂ k).toNatTrans.app a.val) := by
  have t := LocallyDiscrete.eq_of_hom k
  subst g
  have h : k = 𝟙 f := Subsingleton.elim _ _
  subst k
  rw [F.map₂_id]
  exact ((firstAt J F Y.as.unop).map_id _).symm

def pairIso (f : X ⟶ Y) (g : Y ⟶ Z) :
    arrow J F (f ≫ g) ≅ arrow J F f ≫ arrow J F g :=
  compIso J f.as.unop g.as.unop F

theorem pairAt (f : X ⟶ Y) (g : Y ⟶ Z) (a : Label J F (tip X.as.unop)) :
    (pairIso J F f g).hom.toNatTrans.app a =
      (firstAt J F Z.as.unop).map ((F.mapComp f g).hom.toNatTrans.app a.val) := by
  change (firstAt J F Z.as.unop).map ((F.mapComp' f g (f ≫ g) rfl).hom.toNatTrans.app a.val) = _
  rw [F.mapComp'_eq_mapComp]

theorem pairInvAt (f : X ⟶ Y) (g : Y ⟶ Z) (a : Label J F (tip X.as.unop)) :
    (pairIso J F f g).inv.toNatTrans.app a =
      (firstAt J F Z.as.unop).map ((F.mapComp f g).inv.toNatTrans.app a.val) := by
  change (firstAt J F Z.as.unop).map ((F.mapComp' f g (f ≫ g) rfl).inv.toNatTrans.app a.val) = _
  rw [F.mapComp'_eq_mapComp]

def globalSystem : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u} where
  obj X := Cat.of (Label J F (tip X.as.unop))
  map f := arrow J F f
  map₂ k := cell J F k
  mapId X := idIso J F X.as.unop
  mapComp f g := pairIso J F f g
  map₂_id f := rfl
  map₂_comp {X Y f g h} k l := by
    have a := LocallyDiscrete.eq_of_hom k
    have b := LocallyDiscrete.eq_of_hom l
    subst h
    subst g
    exact (Category.id_comp (𝟙 _)).symm
  map₂_whisker_left {X Y Z} f {g h} k := by
    have e := LocallyDiscrete.eq_of_hom k
    subst h
    change 𝟙 _ = (pairIso J F f g).hom ≫ arrow J F f ◁ 𝟙 (arrow J F g) ≫ (pairIso J F f g).inv
    simp
  map₂_whisker_right {X Y Z f g} k h := by
    have e := LocallyDiscrete.eq_of_hom k
    subst g
    change 𝟙 _ = (pairIso J F f h).hom ≫ 𝟙 (arrow J F f) ▷ arrow J F h ≫ (pairIso J F f h).inv
    simp
  map₂_associator {X Y Z W} f g h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    change (cell J F (α_ f g h).hom).toNatTrans.app a =
      (pairIso J F (f ≫ g) h).hom.toNatTrans.app a ≫
      (reindex J F h.as.unop).map ((pairIso J F f g).hom.toNatTrans.app a) ≫ 𝟙 _ ≫
      (pairIso J F g h).inv.toNatTrans.app ((reindex J F f.as.unop).obj a) ≫
      (pairIso J F f (g ≫ h)).inv.toNatTrans.app a
    rw [cellAt,pairAt,pairAt,pairInvAt,pairInvAt,reindexUnit,F.map₂_associator]
    simp only [Cat.Hom₂.comp_app,CategoryTheory.Functor.map_comp]
    erw [CategoryTheory.Functor.map_id]
    rfl
  map₂_left_unitor {X Y} f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    change (cell J F (λ_ f).hom).toNatTrans.app a =
      (pairIso J F (𝟙 X) f).hom.toNatTrans.app a ≫
      (reindex J F f.as.unop).map ((firstAt J F X.as.unop).map ((F.mapId X).hom.toNatTrans.app a.val)) ≫ 𝟙 _
    rw [cellAt,pairAt,reindexUnit,F.map₂_left_unitor]
    simp only [Cat.Hom₂.comp_app,CategoryTheory.Functor.map_comp]
    erw [CategoryTheory.Functor.map_id]
    rfl
  map₂_right_unitor {X Y} f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    change (cell J F (ρ_ f).hom).toNatTrans.app a =
      (pairIso J F f (𝟙 Y)).hom.toNatTrans.app a ≫
      (firstAt J F Y.as.unop).map ((F.mapId Y).hom.toNatTrans.app ((F.map f).toFunctor.obj a.val)) ≫ 𝟙 _
    rw [cellAt,pairAt,F.map₂_right_unitor]
    simp only [Cat.Hom₂.comp_app,CategoryTheory.Functor.map_comp]
    erw [CategoryTheory.Functor.map_id]
    rfl

def unitSquare (f : X ⟶ Y) :
    (firstAt J F X.as.unop).toCatHom ≫ arrow J F f ≅
      F.map f ≫ (firstAt J F Y.as.unop).toCatHom :=
  Cat.Hom.isoMk (NatIso.ofComponents (fun a => Iso.refl _) (by
    intro a b m
    rw [Iso.refl_hom,Iso.refl_hom,Category.comp_id,Category.id_comp]
    exact reindexUnit J F f.as.unop a b m))

def firstUnit : F ⟶ globalSystem J F where
  app X := (firstAt J F X.as.unop).toCatHom
  naturality f := (unitSquare J F f).symm
  naturality_naturality {X Y f g} k := by
    have t := LocallyDiscrete.eq_of_hom k
    subst g
    have e : k = 𝟙 f := Subsingleton.elim _ _
    subst k
    simp
  naturality_id X := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    let m := (firstAt J F X.as.unop).map ((F.mapId X).hom.toNatTrans.app a)
    change 𝟙 _ ≫ m = m ≫ 𝟙 _ ≫ 𝟙 _
    simp
  naturality_comp {X Y Z} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    simp only [Cat.Hom₂.comp_app]
    change 𝟙 _ ≫ (pairIso J F f g).hom.toNatTrans.app ((firstAt J F X.as.unop).obj a) =
      (firstAt J F Z.as.unop).map ((F.mapComp f g).hom.toNatTrans.app a) ≫ 𝟙 _ ≫
      𝟙 _ ≫ 𝟙 _ ≫ (reindex J F g.as.unop).map (𝟙 _) ≫ 𝟙 _
    rw [pairAt]
    simp
    exact (Category.comp_id _).symm
end Global


section Hom
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
    {S T U : C} (f : T ⟶ S) (g : U ⟶ T)
    (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) (A B : F.obj ⟨op S⟩)

def anchor : op (Over.mk f) ≅ (Over.map f).op.obj (tip T) :=
  Iso.op (Over.isoMk (Iso.refl T) (by change 𝟙 T ≫ f = 𝟙 T ≫ f; rfl))

def evaluateAt :=
  (sections J F A B).mapIso (anchor f) ≪≫ (homBase J f F A B).app (tip T)

theorem legPath :
    (anchor f).hom ≫ (Over.map f).op.map (tipArrow g) =
    (Over.homMk g (show g ≫ f = g ≫ f from rfl) : Over.mk (g ≫ f) ⟶ Over.mk f).op ≫
      (anchor (g ≫ f)).hom ≫ turn f g (tip U) := by
  apply Quiver.Hom.unop_inj
  apply Over.OverMorphism.ext
  change (𝟙 U ≫ g) ≫ 𝟙 T = (𝟙 U ≫ 𝟙 U) ≫ g
  simp

theorem evaluated (m : (sections J F A B).obj (op (Over.mk f))) :
    (reindex J F g).map
      (X := (reindex J F f).obj ⟨A⟩) (Y := (reindex J F f).obj ⟨B⟩)
      ((evaluateAt J f F A B).hom m) =
    (comparisonHom J f g F A B).hom.app (tip U)
      ((evaluateAt J (g ≫ f) F A B).hom
        ((sections J F A B).map
          (Over.homMk g rfl : Over.mk (g ≫ f) ⟶ Over.mk f).op m)) := by
  let P := sections J F A B
  let d := (Over.homMk g rfl : Over.mk (g ≫ f) ⟶ Over.mk f).op
  have h := congrArg P.map (legPath f g)
  rw [P.map_comp,P.map_comp,P.map_comp] at h
  have e := ConcreteCategory.congr_hom h m
  change P.map ((Over.map f).op.map (tipArrow g)) (P.map (anchor f).hom m) =
    P.map (turn f g (tip U)) (P.map (anchor (g ≫ f)).hom (P.map d m)) at e
  change (homBase J g F ((F.map f.op.toLoc).toFunctor.obj A)
    ((F.map f.op.toLoc).toFunctor.obj B)).hom.app (tip U)
    ((sections J F _ _).map (tipArrow g) ((homBase J f F A B).hom.app (tip T)
      (P.map (anchor f).hom m))) = _
  rw [changeMap,e]
  exact twoSteps J f g F A B _ _

theorem pullEval (q : U ⟶ S) (e : g ≫ f = q)
    (m : (sections J F A B).obj (op (Over.mk f))) :
    pullHom (F := globalSystem J F) (M₁ := ⟨A⟩) (M₂ := ⟨B⟩) (f₁ := f) (f₂ := f)
      ((evaluateAt J f F A B).hom m) g q q e e =
    (evaluateAt J q F A B).hom ((sections J F A B).map
      (Over.homMk g e : Over.mk q ⟶ Over.mk f).op m) := by
  subst q
  let a := (firstAt J F U).mapIso (baseObject f g F A)
  let b := (firstAt J F U).mapIso (baseObject f g F B)
  let n : (reindex J F (g ≫ f)).obj ⟨A⟩ ⟶ (reindex J F (g ≫ f)).obj ⟨B⟩ := (evaluateAt J (g ≫ f) F A B).hom
    ((sections J F A B).map (Over.homMk g rfl : Over.mk (g ≫ f) ⟶ Over.mk f).op m)
  unfold pullHom
  erw [(globalSystem J F).mapComp'_eq_mapComp f.op.toLoc g.op.toLoc]
  change a.hom ≫ (reindex J F g).map (X := (reindex J F f).obj ⟨A⟩)
    (Y := (reindex J F f).obj ⟨B⟩) ((evaluateAt J f F A B).hom m) ≫ b.inv = n
  have t : (reindex J F g).map (X := (reindex J F f).obj ⟨A⟩)
    (Y := (reindex J F f).obj ⟨B⟩) ((evaluateAt J f F A B).hom m) =
    a.inv ≫ n ≫ b.hom := (evaluated J f g F A B m).trans (allSections J f g F A B _ _)
  simp only [t,Category.assoc,Iso.hom_inv_id,Iso.hom_inv_id_assoc,Category.comp_id]

def homIso : sections J F A B ≅ (globalSystem J F).presheafHom (S := S) ⟨A⟩ ⟨B⟩ := by
  refine NatIso.ofComponents (fun X => evaluateAt J X.unop.hom F A B) ?_
  intro X Y p
  ext x
  exact (pullEval J X.unop.hom p.unop.left F A B Y.unop.hom (Over.w p.unop) x).symm

theorem globalPrestack : (globalSystem J F).IsPrestack J where
  isSheaf {X} a b := by
    let u : Label J F (tip X) := a
    let v : Label J F (tip X) := b
    exact (Presheaf.isSheaf_of_iso_iff (homIso J F u.val v.val)).mp (homSheaf J F u.val v.val)
end Hom

section Second
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  {S T U : C} (f : T ⟶ S) (g : U ⟶ T)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) [F.IsPrestack J]
  (A : F.obj ⟨op S⟩)

def secondData :
    shifted (along f) ((compareCover F ⊤).obj A) ≅
      (compareCover F (⊤ : Sieve T)).obj ((F.map f.op.toLoc).toFunctor.obj A) := by
  refine Pseudofunctor.DescentData.isoMk (fun i => baseObject f i.obj.hom F A) ?_
  intro Y q i j p r h k
  let a := i.obj.hom
  let b := j.obj.hom
  have u : p ≫ a ≫ f = q ≫ f := (Category.assoc _ _ _).symm.trans (congrArg (· ≫ f) h)
  have v : r ≫ b ≫ f = q ≫ f := (Category.assoc _ _ _).symm.trans (congrArg (· ≫ f) k)
  have c : a.op.toLoc ≫ p.op.toLoc = q.op.toLoc := by change (p ≫ a).op.toLoc = _; rw [show p ≫ a = q from h]
  have d : b.op.toLoc ≫ r.op.toLoc = q.op.toLoc := by change (r ≫ b).op.toLoc = _; rw [show r ≫ b = q from k]
  have l : (a ≫ f).op.toLoc ≫ p.op.toLoc = (q ≫ f).op.toLoc := by change (p ≫ a ≫ f).op.toLoc = _; rw [u]
  have t : (b ≫ f).op.toLoc ≫ r.op.toLoc = (q ≫ f).op.toLoc := by change (r ≫ b ≫ f).op.toLoc = _; rw [v]
  change (F.map p.op.toLoc).toFunctor.map
      ((F.mapComp' f.op.toLoc a.op.toLoc (a ≫ f).op.toLoc rfl).hom.toNatTrans.app A) ≫
    (F.mapComp' a.op.toLoc p.op.toLoc q.op.toLoc c).inv.toNatTrans.app _ ≫
      (F.mapComp' b.op.toLoc r.op.toLoc q.op.toLoc d).hom.toNatTrans.app _ =
    ((F.mapComp' (a ≫ f).op.toLoc p.op.toLoc (q ≫ f).op.toLoc l).inv.toNatTrans.app A ≫
      (F.mapComp' (b ≫ f).op.toLoc r.op.toLoc (q ≫ f).op.toLoc t).hom.toNatTrans.app A) ≫
    (F.map r.op.toLoc).toFunctor.map
      ((F.mapComp' f.op.toLoc b.op.toLoc (b ≫ f).op.toLoc rfl).hom.toNatTrans.app A)
  rw [Category.assoc,
    F.mapComp'₀₂₃_hom_comp_mapComp'_hom_whiskerRight_app f.op.toLoc b.op.toLoc r.op.toLoc
      (b ≫ f).op.toLoc q.op.toLoc (q ≫ f).op.toLoc rfl d t,
    F.mapComp'₀₂₃_inv_comp_mapComp'₀₁₃_hom_app_assoc f.op.toLoc a.op.toLoc p.op.toLoc
      (a ≫ f).op.toLoc q.op.toLoc (q ≫ f).op.toLoc rfl c l]

def secondComponent :
    shiftedChart (along f) ((secondAt J F S).obj A) ≅
      (secondAt J F T).obj ((F.map f.op.toLoc).toFunctor.obj A) :=
  (embedCover J F ⊤ (J.top_mem T)).mapIso (secondData f F A)

theorem pointwise {D E H : Chart J F T} (m : D ⟶ E) (n : E ⟶ H)
    (p : U ⟶ T) (hd : D.sieve p) (he : E.sieve p) (hh : H.sieve p) :
    (show chartHom D H from chartSeq D E H m n).hom (ix p ⟨hd,hh⟩) =
      (show chartHom D E from m).hom (ix p ⟨hd,he⟩) ≫
      (show chartHom E H from n).hom (ix p ⟨he,hh⟩) :=
  (componentSeq D E H (a := same T) (b := same T) (c := same T)
    m n p p p p hd he hh rfl rfl rfl).symm

def secondSquare :
    (secondAt J F S).toCatHom ≫ (chartSystem J F).map f.op.toLoc ≅
    F.map f.op.toLoc ≫ (secondAt J F T).toCatHom :=
  Cat.Hom.isoMk (NatIso.ofComponents (secondComponent J f F) (by
    intro a b m
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    obtain ⟨⟨Y₀,⟨⟨⟩⟩,p₀⟩,hp₀⟩ := i
    let x := (secondAt J F S).obj a
    let y := (secondAt J F S).obj b
    let z := (secondAt J F T).obj ((F.map f.op.toLoc).toFunctor.obj a)
    let w := (secondAt J F T).obj ((F.map f.op.toLoc).toFunctor.obj b)
    let u : shiftedChart (along f) x ⟶ shiftedChart (along f) y :=
      chartMap (along f) ((secondAt J F S).map m)
    let v : z ⟶ w := (secondAt J F T).map ((F.map f.op.toLoc).toFunctor.map m)
    exact (pointwise (J := J) F u (secondComponent J f F b).hom p₀ trivial trivial trivial).trans
      (((F.mapComp' f.op.toLoc p₀.op.toLoc (p₀ ≫ f).op.toLoc rfl).hom.toNatTrans.naturality m).trans
        (pointwise (J := J) F (secondComponent J f F a).hom v p₀ trivial trivial trivial).symm)))

theorem transported (a : Change S T) (h : along f = a)
    (k : (chartFunctor J F (along f)).toCatHom = (chartFunctor J F a).toCatHom)
    (p : U ⟶ T) (e : f.op.toLoc ≫ p.op.toLoc = (a.act p).op.toLoc) :
    (chartSeq ((secondAt J F T).obj ((F.map f.op.toLoc).toFunctor.obj A))
      (shiftedChart (along f) ((secondAt J F S).obj A))
      (shiftedChart a ((secondAt J F S).obj A))
       (secondComponent J f F A).inv ((eqToIso k).hom.toNatTrans.app ((secondAt J F S).obj A))).hom
      (ix p ⟨trivial,trivial⟩) =
      (F.mapComp' f.op.toLoc p.op.toLoc (a.act p).op.toLoc e).inv.toNatTrans.app A := by
  subst a
  exact (pointwise J F (secondComponent J f F A).inv (𝟙 _) p trivial trivial trivial).trans
    (Category.comp_id _)

theorem secondId (S : C) (x : F.obj ⟨op S⟩) :
    (secondComponent J (𝟙 S) F x).inv ≫
      ((chartSystem J F).mapId ⟨op S⟩).hom.toNatTrans.app ((secondAt J F S).obj x) =
    (secondAt J F S).map ((F.mapId ⟨op S⟩).hom.toNatTrans.app x) := by
  have k := congrArg (fun a : Change S S => (chartFunctor J F a).toCatHom) changeId
  apply Pseudofunctor.DescentData.hom_ext
  intro i
  obtain ⟨⟨Y₀,⟨⟨⟩⟩,p₀⟩,hp₀⟩ := i
  have t := transported J (𝟙 S) F x (same S) changeId k p₀ (Category.id_comp _)
  change _ = (F.mapComp' (𝟙 (LocallyDiscrete.mk (op S))) p₀.op.toLoc p₀.op.toLoc
    (Category.id_comp _)).inv.toNatTrans.app x at t
  rw [F.mapComp'_id_comp_inv] at t
  exact t.trans (Category.comp_id _)

theorem secondComp :
    (secondComponent J (g ≫ f) F A).inv ≫
      ((chartSystem J F).mapComp f.op.toLoc g.op.toLoc).hom.toNatTrans.app ((secondAt J F S).obj A) =
    (secondAt J F U).map ((F.mapComp f.op.toLoc g.op.toLoc).hom.toNatTrans.app A) ≫
      (secondComponent J g F ((F.map f.op.toLoc).toFunctor.obj A)).inv ≫
      (chartFunctor J F (along g)).map (secondComponent J f F A).inv := by
  let a := chainChange (along f) (along g)
  have k := congrArg (fun z : Change S U => (chartFunctor J F z).toCatHom) (changeChain f g)
  let m := (secondAt J F U).map ((F.mapComp f.op.toLoc g.op.toLoc).hom.toNatTrans.app A)
  let n := (secondComponent J g F ((F.map f.op.toLoc).toFunctor.obj A)).inv
  let l := (chartFunctor J F (along g)).map (secondComponent J f F A).inv
  apply Pseudofunctor.DescentData.hom_ext
  intro i
  obtain ⟨⟨Y₀,⟨⟨⟩⟩,p₀⟩,hp₀⟩ := i
  let p := p₀
  have e : (g ≫ f).op.toLoc ≫ p.op.toLoc = (a.act p).op.toLoc := by
    change (p ≫ g ≫ f).op.toLoc = ((p ≫ g) ≫ f).op.toLoc
    rw [Category.assoc]
  refine (transported J (g ≫ f) F A a (changeChain f g) k p e).trans ?_
  refine Eq.trans ?_ (pointwise J F m (n ≫ l) p trivial trivial trivial).symm
  erw [pointwise J F n l p trivial trivial trivial]
  have t := F.mapComp'₀₂₃_inv_app f.op.toLoc g.op.toLoc p.op.toLoc
    (g ≫ f).op.toLoc (p ≫ g).op.toLoc (a.act p).op.toLoc rfl rfl e A
  erw [F.mapComp'_eq_mapComp f.op.toLoc g.op.toLoc] at t
  exact t

def secondUnit : F ⟶ chartSystem J F where
  app X := (secondAt J F X.as.unop).toCatHom
  naturality f := (secondSquare J f.as.unop F).symm
  naturality_naturality {X Y f g} k := by
    have t := LocallyDiscrete.eq_of_hom k
    subst g
    have e : k = 𝟙 f := Subsingleton.elim _ _
    subst k
    simp
  naturality_id X := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    let m := (secondAt J F X.as.unop).map ((F.mapId X).hom.toNatTrans.app a)
    refine (secondId J F X.as.unop a).trans ?_
    exact (show m ≫ 𝟙 _ ≫ 𝟙 _ = m by simp).symm
  naturality_comp {X Y Z} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    refine (secondComp J f.as.unop g.as.unop F a).trans ?_
    let m := (secondAt J F Z.as.unop).map ((F.mapComp f g).hom.toNatTrans.app a)
    let n := (secondComponent J g.as.unop F ((F.map f).toFunctor.obj a)).inv
    let l := (chartFunctor J F (along g.as.unop)).map (secondComponent J f.as.unop F a).inv
    change m ≫ n ≫ l = m ≫ 𝟙 _ ≫ n ≫ 𝟙 _ ≫ l ≫ 𝟙 _
    simp

end Second


section Recover
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  (F G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
  {S T : C} (h : F ⟶ G)

def onHom (A B : F.obj ⟨op S⟩) :
    F.presheafHom A B ⟶ G.presheafHom ((h.app ⟨op S⟩).toFunctor.obj A)
      ((h.app ⟨op S⟩).toFunctor.obj B) where
  app X := TypeCat.ofHom (fun m => (rho h X.unop.hom A).inv ≫
    (h.app ⟨op X.unop.left⟩).toFunctor.map m ≫ (rho h X.unop.hom B).hom)
  naturality X Y p := by
    ext x
    exact (rho_pullHom h x p.unop.left Y.unop.hom Y.unop.hom
      (Over.w p.unop) (Over.w p.unop)).symm

theorem onHomComp (A B D : F.obj ⟨op S⟩) (X : (Over S)ᵒᵖ)
    (m : (F.presheafHom A B).obj X) (n : (F.presheafHom B D).obj X) :
    (onHom F G h A D).app X (m ≫ n) =
      (onHom F G h A B).app X m ≫ (onHom F G h B D).app X n := by
  change (rho h X.unop.hom A).inv ≫ (h.app ⟨op X.unop.left⟩).toFunctor.map (m ≫ n) ≫
    (rho h X.unop.hom D).hom =
    ((rho h X.unop.hom A).inv ≫ (h.app ⟨op X.unop.left⟩).toFunctor.map m ≫ (rho h X.unop.hom B).hom) ≫
    (rho h X.unop.hom B).inv ≫ (h.app ⟨op X.unop.left⟩).toFunctor.map n ≫ (rho h X.unop.hom D).hom
  simp

theorem onHomMap (A B : F.obj ⟨op S⟩) (f : T ⟶ S) (m : A ⟶ B) :
    (onHom F G h A B).app (op (Over.mk f)) ((F.map f.op.toLoc).toFunctor.map m) =
      (G.map f.op.toLoc).toFunctor.map ((h.app ⟨op S⟩).toFunctor.map m) := by
  change (rho h f A).inv ≫ (h.app ⟨op T⟩).toFunctor.map ((F.map f.op.toLoc).toFunctor.map m) ≫
    (rho h f B).hom = _
  rw [rho_naturality,Iso.inv_hom_id_assoc]

theorem modifyAt {L M : F ⟶ G} (s : L ⟶ M) (f : T ⟶ S) (A : F.obj ⟨op S⟩) :
    (rho L f A).hom ≫ (G.map f.op.toLoc).toFunctor.map ((s.as.app ⟨op S⟩).toNatTrans.app A) =
    (s.as.app ⟨op T⟩).toNatTrans.app ((F.map f.op.toLoc).toFunctor.obj A) ≫ (rho M f A).hom :=
  (congrArg (fun k => k.toNatTrans.app A) (s.as.naturality f.op.toLoc)).symm

theorem onHomMod {L M : F ⟶ G} (s : L ⟶ M)
    (A B : F.obj ⟨op S⟩) (X : (Over S)ᵒᵖ) (m : (F.presheafHom A B).obj X) :
    (onHom F G L A B).app X m ≫ (G.map X.unop.hom.op.toLoc).toFunctor.map
      ((s.as.app ⟨op S⟩).toNatTrans.app B) =
    (G.map X.unop.hom.op.toLoc).toFunctor.map ((s.as.app ⟨op S⟩).toNatTrans.app A) ≫
      (onHom F G M A B).app X m := by
  let f := X.unop.hom
  apply (cancel_epi (rho L f A).hom).mp
  change (rho L f A).hom ≫ ((rho L f A).inv ≫ (L.app ⟨op X.unop.left⟩).toFunctor.map m ≫
    (rho L f B).hom) ≫ _ =
    (rho L f A).hom ≫ _ ≫ (rho M f A).inv ≫ (M.app ⟨op X.unop.left⟩).toFunctor.map m ≫ (rho M f B).hom
  simp only [Category.assoc,Iso.hom_inv_id_assoc]
  rw [modifyAt,← Category.assoc (rho L f A).hom,modifyAt,Category.assoc,Iso.hom_inv_id_assoc,
    ← Category.assoc,(s.as.app ⟨op X.unop.left⟩).toNatTrans.naturality,Category.assoc]

variable [G.IsPrestack J]

theorem extendedModification {L M : F ⟶ G} (s : L ⟶ M) (A B : F.obj ⟨op S⟩)
    (X : (Over S)ᵒᵖ) (m : (sections J F A B).obj X) :
    (prolong J F G (onHom F G L A B)).app X m ≫ (G.map X.unop.hom.op.toLoc).toFunctor.map
      ((s.as.app ⟨op S⟩).toNatTrans.app B) =
    (G.map X.unop.hom.op.toLoc).toFunctor.map ((s.as.app ⟨op S⟩).toNatTrans.app A) ≫
      (prolong J F G (onHom F G M A B)).app X m :=
  prolongSquare J F G _ _ _ _ (onHomMod F G s A B) X m

omit [G.IsPrestack J] in
theorem firstFaithful : (Bicategory.precomp G (firstUnit J F)).Faithful where
  map_injective {L M} {s t} e := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    let x : Label J F (tip X.as.unop) := a
    exact congrArg (fun u => (u.as.app X).toNatTrans.app x.val) e

theorem secondFaithful [F.IsPrestack J] : (Bicategory.precomp G (secondUnit J F)).Faithful where
  map_injective {L M} {s t} e := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    let D : Chart J F X.as.unop := a
    let K := compareCover G D.sieve
    letI : K.Faithful := (G.isPrestackFor' _ D.covers).fullyFaithful.faithful
    apply K.map_injective
    apply Pseudofunctor.DescentData.hom_ext
    intro i
    let f := i.obj.hom
    apply (cancel_epi (rho L f D).hom).mp
    change (rho L f D).hom ≫ (G.map f.op.toLoc).toFunctor.map ((s.as.app X).toNatTrans.app a) =
      (rho L f D).hom ≫ (G.map f.op.toLoc).toFunctor.map ((t.as.app X).toNatTrans.app a)
    erw [modifyAt,modifyAt]
    obtain ⟨b,⟨u⟩⟩ := secondLocal J F D f i.property
    have v : (s.as.app ⟨op i.obj.left⟩).toNatTrans.app ((secondAt J F _).obj b) =
        (t.as.app ⟨op i.obj.left⟩).toNatTrans.app ((secondAt J F _).obj b) :=
      congrArg (fun z => (z.as.app ⟨op i.obj.left⟩).toNatTrans.app b) e
    apply congrArg (· ≫ _)
    apply (cancel_epi ((L.app ⟨op i.obj.left⟩).toFunctor.map u.hom)).mp
    rw [(s.as.app ⟨op i.obj.left⟩).toNatTrans.naturality,
      (t.as.app ⟨op i.obj.left⟩).toNatTrans.naturality,v]
end Recover


section Act
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) {X Y : C}

theorem firstFixed [F.IsPrestack J] (X : C) : (firstAt J F X).IsEquivalence := by
  let ff := ((Functor.FullyFaithful.nonempty_iff_map_bijective (firstAt J F X)).mpr
    (firstBijective J F)).some
  letI := ff.full
  letI := ff.faithful
  letI : (firstAt J F X).EssSurj := ⟨fun a => ⟨a.val,⟨Iso.refl _⟩⟩⟩
  exact {}

def secondRealizes [F.IsStack J] (D : Chart J F X) :
    (secondAt J F X).obj (realize J F D) ≅ D where
  hom := (trim F (show (⊤ : Sieve X) ⊓ D.sieve ≤ D.sieve from inf_le_right)).map (realizes J F D).hom
  inv := (trim F (show D.sieve ⊓ (⊤ : Sieve X) ≤ D.sieve from inf_le_left)).map (realizes J F D).inv
  hom_inv_id := by
    let A := (secondAt J F X).obj (realize J F D)
    apply seeFaithful A A D.covers le_top le_top
    refine (seeSeq A D A le_top le_rfl le_top _ _).trans ?_
    exact (realizes J F D).hom_inv_id
  inv_hom_id := by
    let A := (secondAt J F X).obj (realize J F D)
    apply seeFaithful D D D.covers le_rfl le_rfl
    refine (seeSeq D A D le_rfl le_top le_rfl _ _).trans ?_
    exact (realizes J F D).inv_hom_id

theorem secondFixed [F.IsStack J] (X : C) : (secondAt J F X).IsEquivalence := by
  let ff := secondFullyFaithful J F X
  letI := ff.full
  letI := ff.faithful
  letI : (secondAt J F X).EssSurj := ⟨fun D => ⟨realize J F D,⟨secondRealizes J F D⟩⟩⟩
  exact {}

variable (G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) [F.IsPrestack J] [G.IsPrestack J]
  (h : F ⟶ G)

def actAt (X : C) : Chart J F X ⥤ Chart J G X where
  obj D := imageChart J F D h
  map {D E} m := (descMap h (legsOf (D.sieve ⊓ E.sieve))).map
    (X := cut F (show D.sieve ⊓ E.sieve ≤ D.sieve from inf_le_left) D.datum)
    (Y := cut F (show D.sieve ⊓ E.sieve ≤ E.sieve from inf_le_right) E.datum) m
  map_id D := (descMap h (legsOf (D.sieve ⊓ D.sieve))).map_id
    (cut F (show D.sieve ⊓ D.sieve ≤ D.sieve from inf_le_left) D.datum)
  map_comp {A B D} m n := by
    let T := (A.sieve ⊓ B.sieve) ⊓ D.sieve
    have ha : T ≤ A.sieve := le_trans inf_le_left inf_le_left
    have hb : T ≤ B.sieve := le_trans inf_le_left inf_le_right
    have hd : T ≤ D.sieve := inf_le_right
    have ht := J.intersection_covering (J.intersection_covering A.covers B.covers) D.covers
    let P := imageChart J F A h
    let Q := imageChart J F B h
    let R := imageChart J F D h
    apply seeFaithful P R ht ha hd
    refine Eq.trans ?_ (seeSeq P Q R ha hb hd _ _).symm
    exact (congrArg (fun z => (descMap h (legsOf T)).map
      (X := cut F ha A.datum) (Y := cut F hd D.datum) z) (seeSeq A B D ha hb hd m n)).trans
      ((descMap h (legsOf T)).map_comp (see A B ha hb m) (see B D hb hd n))

theorem actMove {a b : Change X Y} (e : a = b)
    (k : (chartFunctor J F a).toCatHom = (chartFunctor J F b).toCatHom)
    (l : (chartFunctor J G a).toCatHom = (chartFunctor J G b).toCatHom)
    (D : Chart J F X) :
    (eqToIso l).hom.toNatTrans.app (imageChart J F D h) =
      (actAt J F G h Y).map ((eqToIso k).hom.toNatTrans.app D) := by
  subst b
  exact ((actAt J F G h Y).map_id (shiftedChart a D)).symm

set_option maxHeartbeats 5500000

def actSquare (a : Change X Y) :
    (chartFunctor J F a).toCatHom ≫ (actAt J F G h Y).toCatHom ≅
    (actAt J F G h X).toCatHom ≫ (chartFunctor J G a).toCatHom :=
  Cat.Hom.isoMk (NatIso.ofComponents (fun D => Iso.refl (imageChart J F (shiftedChart a D) h)) (by
    intro D E m
    let n := (actAt J F G h Y).map ((chartFunctor J F a).map m)
    exact (Category.comp_id n).trans (Category.id_comp n).symm))

theorem moveEq {D E : Type*} [Category D] [Category E] (H : D ⥤ E) (x : D)
    {y : E} (m n : y ⟶ H.obj x) (e : m = n) :
    𝟙 _ ≫ m = n ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ H.map (𝟙 x) ≫ 𝟙 _ := by
  simp [e]

def act : chartSystem J F ⟶ chartSystem J G where
  app X := (actAt J F G h X.as.unop).toCatHom
  naturality f := actSquare J F G h (along f.as.unop)
  naturality_naturality {X Y f g} k := by
    have t := LocallyDiscrete.eq_of_hom k
    subst g
    have e : k = 𝟙 f := Subsingleton.elim _ _
    subst k
    simp
  naturality_id X := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext D
    let k := congrArg (fun z : Change X.as.unop X.as.unop => (chartFunctor J F z).toCatHom) changeId
    let l := congrArg (fun z : Change X.as.unop X.as.unop => (chartFunctor J G z).toCatHom) changeId
    have e := actMove J F G h changeId k l D
    let m := (actAt J F G h X.as.unop).map ((eqToIso k).hom.toNatTrans.app D)
    change 𝟙 _ ≫ (eqToIso l).hom.toNatTrans.app (imageChart J F D h) = m ≫ 𝟙 _ ≫ 𝟙 _
    rw [e]
    simp only [m,Category.id_comp,Category.comp_id]
  naturality_comp {X Y Z} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext D
    let k := congrArg (fun z => (chartFunctor J F z).toCatHom) (changeChain f.as.unop g.as.unop)
    let l := congrArg (fun z => (chartFunctor J G z).toCatHom) (changeChain f.as.unop g.as.unop)
    have e := actMove J F G h (changeChain f.as.unop g.as.unop) k l D
    let m := (actAt J F G h Z.as.unop).map ((eqToIso k).hom.toNatTrans.app D)
    exact moveEq (chartFunctor J G (along g.as.unop))
      (shiftedChart (along f.as.unop) (imageChart J F D h))
      ((eqToIso l).hom.toNatTrans.app (imageChart J F D h)) m e

def actCompare (X : C) :
    (secondAt J F X).toCatHom ≫ (actAt J F G h X).toCatHom ≅
      h.app ⟨op X⟩ ≫ (secondAt J G X).toCatHom :=
  Cat.Hom.isoMk (Functor.isoWhiskerRight (descIso h (legsOf (⊤ : Sieve X)))
    (embedCover J G ⊤ (J.top_mem X)))

theorem actEquation (f : Y ⟶ X) (x : F.obj ⟨op X⟩) :
    (actCompare J F G h Y).hom.toNatTrans.app ((F.map f.op.toLoc).toFunctor.obj x) ≫
      (secondAt J G Y).map (rho h f x).hom ≫
      (secondComponent J f G ((h.app ⟨op X⟩).toFunctor.obj x)).inv =
    (actAt J F G h Y).map (secondComponent J f F x).inv ≫
      (chartFunctor J G (along f)).map ((actCompare J F G h X).hom.toNatTrans.app x) := by
  let r := (F.map f.op.toLoc).toFunctor.obj x
  let s := (h.app ⟨op X⟩).toFunctor.obj x
  let l := (actCompare J F G h Y).hom.toNatTrans.app r
  let m := (secondAt J G Y).map (rho h f x).hom
  let n := (secondComponent J f G s).inv
  let a := (actAt J F G h Y).map (secondComponent J f F x).inv
  let b := (chartFunctor J G (along f)).map ((actCompare J F G h X).hom.toNatTrans.app x)
  apply Pseudofunctor.DescentData.hom_ext
  rintro ⟨⟨Z,⟨⟨⟩⟩,p⟩,hp⟩
  refine (pointwise J G l (m ≫ n) p trivial trivial trivial).trans
    (Eq.trans ?_ (pointwise J G a b p trivial trivial trivial).symm)
  erw [pointwise J G m n p trivial trivial trivial]
  let A := (h.app ⟨op Z⟩).toFunctor
  let B := (G.map p.op.toLoc).toFunctor
  let i := baseObject f p F x
  let j := baseObject f p G s
  have e : (rho h (p ≫ f) x).hom ≫ j.hom =
      A.map i.hom ≫ (rho h p r).hom ≫ B.map (rho h f x).hom := rho_comp h f p _ rfl x
  change (rho h p r).hom ≫ B.map (rho h f x).hom ≫ j.inv =
    A.map i.inv ≫ (rho h (p ≫ f) x).hom
  apply (cancel_mono j.hom).mp
  simp only [Category.assoc,Iso.inv_hom_id,Category.comp_id,e,← Functor.map_comp_assoc]
  rw [CategoryTheory.Functor.map_id,Category.id_comp]

def actIso : secondUnit J F ≫ act J F G h ≅ h ≫ secondUnit J G := by
  refine Pseudofunctor.StrongTrans.isoMk (fun X => actCompare J F G h X.as.unop) ?_
  intro X Y f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  let k := f.as.unop
  let r := (F.map f).toFunctor.obj x
  let s := (h.app X).toFunctor.obj x
  let l := (actCompare J F G h Y.as.unop).hom.toNatTrans.app r
  let m := (secondAt J G Y.as.unop).map (rho h k x).hom
  let n := (secondComponent J k G s).inv
  let a := (actAt J F G h Y.as.unop).map (secondComponent J k F x).inv
  let b := (chartFunctor J G (along k)).map ((actCompare J F G h X.as.unop).hom.toNatTrans.app x)
  change l ≫ (𝟙 _ ≫ m ≫ 𝟙 _ ≫ n ≫ 𝟙 _) = (𝟙 _ ≫ a ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫ b
  simp only [Category.id_comp,Category.comp_id]
  exact actEquation J F G h k x

omit [G.IsPrestack J] in
theorem secondEssential [G.IsStack J] : (Bicategory.precomp G (secondUnit J F)).EssSurj := by
  let e := KUOS.Architecture.DependentOriginationEtaV11.promote (secondUnit J G)
    (fun X => secondFixed J G X.as.unop)
  constructor
  intro t
  refine ⟨act J F G t ≫ e.inv, ⟨?_⟩⟩
  exact (α_ _ _ _).symm ≪≫ Bicategory.whiskerRightIso (actIso J F G t) e.inv ≪≫
    (α_ t e.hom e.inv) ≪≫ Bicategory.whiskerLeftIso t e.unit.symm ≪≫ ρ_ t

end Act

set_option maxHeartbeats 3800000

section Local
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) {S : C}

theorem localLift (A B : Label J F (tip S)) (m : A ⟶ B) :
    ∃ R : Sieve S, R ∈ J S ∧ ∀ (Y : C) (f : Y ⟶ S), R f →
      ∃ x : (F.map f.op.toLoc).toFunctor.obj A.val ⟶ (F.map f.op.toLoc).toFunctor.obj B.val,
        (firstAt J F Y).map x = (reindex J F f).map m := by
  let Q := Presheaf.imageSieve (insertHom J F A.val B.val) (U := (tip S).unop) m
  let R := Sieve.overEquiv (tip S).unop Q
  refine ⟨R,(J.mem_over_iff Q).mp (Presheaf.imageSieve_mem (J.over S) (insertHom J F A.val B.val) (U := tip S) m),?_⟩
  intro Y f hf
  have a : Q (tipArrow f).unop := by
    rw [show Q = (Sieve.overEquiv (tip S).unop).symm R from
      ((Sieve.overEquiv (tip S).unop).symm_apply_apply Q).symm]
    change R (𝟙 Y ≫ f)
    rw [Category.id_comp]
    exact hf
  obtain ⟨v,hv⟩ := a
  let u := (F.overMapCompPresheafHomIso A.val B.val f).hom.app (tip Y) v
  let L : (F.map (𝟙 Y).op.toLoc).toFunctor ≅ 𝟭 (F.obj ⟨op Y⟩) :=
    Cat.Hom.toNatIso (F.mapId ⟨op Y⟩)
  let e := (Functor.FullyFaithful.id _).ofIso L.symm
  refine ⟨e.preimage u,?_⟩
  change (insertHom J F _ _).app (tip Y) ((F.map (𝟙 Y).op.toLoc).toFunctor.map (e.preimage u)) =
    (homBase J f F A.val B.val).hom.app (tip Y)
      ((sections J F A.val B.val).map (tipArrow f) m)
  erw [e.map_preimage,← hv,changeRaw]

variable (G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
  {L M : globalSystem J F ⟶ G}
  (s : firstUnit J F ≫ L ⟶ firstUnit J F ≫ M)

def value (A : Label J F (tip S)) :=
  (s.as.app ⟨op S⟩).toNatTrans.app A.val

theorem valuePull {T : C} (f : T ⟶ S) (A : Label J F (tip S)) :
    (rho L f A).hom ≫ (G.map f.op.toLoc).toFunctor.map (value J F G s A) =
      value J F G s ((reindex J F f).obj A) ≫ (rho M f A).hom := by
  have t := modifyAt F G s f A.val
  let a := (L.app ⟨op T⟩).toFunctor
  let b := (M.app ⟨op T⟩).toFunctor
  change (𝟙 _ ≫ a.map (𝟙 _) ≫ 𝟙 _ ≫ (rho L f A).hom ≫ 𝟙 _) ≫
    (G.map f.op.toLoc).toFunctor.map (value J F G s A) =
      value J F G s ((reindex J F f).obj A) ≫ 𝟙 _ ≫ b.map (𝟙 _) ≫ 𝟙 _ ≫ (rho M f A).hom ≫ 𝟙 _ at t
  simp only [CategoryTheory.Functor.map_id,Category.id_comp,Category.comp_id] at t
  erw [Category.id_comp] at t
  exact t

variable [G.IsPrestack J]

theorem valueNatural (A B : Label J F (tip S)) (m : A ⟶ B) :
    (L.app ⟨op S⟩).toFunctor.map m ≫ value J F G s B =
      value J F G s A ≫ (M.app ⟨op S⟩).toFunctor.map m := by
  obtain ⟨R,h,k⟩ := localLift J F A B m
  let K := compareCover G R
  letI : K.Faithful := (G.isPrestackFor' _ h).fullyFaithful.faithful
  apply K.map_injective
  apply Pseudofunctor.DescentData.hom_ext
  intro i
  let f := i.obj.hom
  let P := (G.map f.op.toLoc).toFunctor
  change P.map (_ ≫ _) = P.map (_ ≫ _)
  apply (cancel_epi (rho L f A).hom).mp
  rw [P.map_comp,P.map_comp,← Category.assoc,← rho_naturality,Category.assoc,
    valuePull,← Category.assoc (rho L f A).hom,valuePull,Category.assoc,← rho_naturality]
  obtain ⟨x,e⟩ := k _ f i.property
  have z := (s.as.app ⟨op i.obj.left⟩).toNatTrans.naturality x
  change (L.app ⟨op i.obj.left⟩).toFunctor.map ((firstAt J F _).map x) ≫
    value J F G s ((reindex J F f).obj B) = value J F G s ((reindex J F f).obj A) ≫
    (M.app ⟨op i.obj.left⟩).toFunctor.map ((firstAt J F _).map x) at z
  rw [e] at z
  erw [← Category.assoc,z,Category.assoc]
  rfl

def liftModification : L ⟶ M where
  as := {
    app := fun X => NatTrans.toCatHom₂ {
      app := fun a => value J F G s (S := X.as.unop) a
      naturality := fun a b m => valueNatural J F G s (S := X.as.unop) a b m }
    naturality := by
      intro X Y f
      apply Cat.Hom₂.ext
      apply NatTrans.ext
      funext a
      exact (valuePull J F G s f.as.unop a).symm }

theorem firstFull : (Bicategory.precomp G (firstUnit J F)).Full where
  map_surjective {L M} s := by
    refine ⟨liftModification J F G s,?_⟩
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    rfl
end Local

section Extension
variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)
  (F G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) (h : F ⟶ G)
  {S T : C} (f : T ⟶ S) (A B : F.obj ⟨op S⟩)

theorem rawSquare {D E : Type u} [Category.{u} D] [Category.{u} E]
    (H : D ⥤ E) {x y a b : D} {s t l m r w : E}
    (p : x ≅ a) (q : y ≅ b) (i : H.obj x ≅ s) (j : H.obj y ≅ t)
    (k : H.obj a ≅ l) (z : H.obj b ≅ m) (v : s ≅ r) (u : t ≅ w)
    (c : l ⟶ r) (d : m ⟶ w)
    (e : i.hom ≫ v.hom = H.map p.hom ≫ k.hom ≫ c)
    (e' : j.hom ≫ u.hom = H.map q.hom ≫ z.hom ≫ d) (n : x ⟶ y) :
    (k.inv ≫ H.map ((p.inv ≫ n) ≫ q.hom) ≫ z.hom) ≫ d =
      c ≫ (v.inv ≫ i.inv ≫ H.map n ≫ j.hom) ≫ u.hom := by
  apply (cancel_epi k.hom).mp
  apply (cancel_epi (H.map p.hom)).mp
  have t := congrArg (fun a => a ≫ v.inv ≫ i.inv ≫ H.map n ≫ j.hom ≫ u.hom) e
  simp only [Category.assoc,Iso.hom_inv_id_assoc] at t
  simp only [Category.assoc,Iso.hom_inv_id_assoc,CategoryTheory.Functor.map_comp,
    Iso.map_hom_inv_id_assoc]
  rw [← t,e']

theorem rawTransport (X : (Over T)ᵒᵖ)
    (x : (F.presheafHom A B).obj ((Over.map f).op.obj X)) :
    (onHom F G h ((F.map f.op.toLoc).toFunctor.obj A)
        ((F.map f.op.toLoc).toFunctor.obj B)).app X
        ((F.overMapCompPresheafHomIso A B f).hom.app X x) ≫
      (G.map X.unop.hom.op.toLoc).toFunctor.map (rho h f B).hom =
    (G.map X.unop.hom.op.toLoc).toFunctor.map (rho h f A).hom ≫
      (G.overMapCompPresheafHomIso ((h.app ⟨op S⟩).toFunctor.obj A)
        ((h.app ⟨op S⟩).toFunctor.obj B) f).hom.app X
        ((onHom F G h A B).app ((Over.map f).op.obj X) x) := by
  let g := X.unop.hom
  exact rawSquare (h.app ⟨op X.unop.left⟩).toFunctor (baseObject f g F A) (baseObject f g F B)
    (rho h (g ≫ f) A) (rho h (g ≫ f) B)
    (rho h g ((F.map f.op.toLoc).toFunctor.obj A)) (rho h g ((F.map f.op.toLoc).toFunctor.obj B))
    (baseObject f g G ((h.app ⟨op S⟩).toFunctor.obj A))
    (baseObject f g G ((h.app ⟨op S⟩).toFunctor.obj B))
    _ _ (rho_comp h f g _ rfl A) (rho_comp h f g _ rfl B) x

def postRaw {U V W : G.obj ⟨op S⟩} (m : V ⟶ W) : G.presheafHom U V ⟶ G.presheafHom U W where
  app X := TypeCat.ofHom (fun x => x ≫ (G.map X.unop.hom.op.toLoc).toFunctor.map m)
  naturality X Y p := by
    ext x
    change pullHom x p.unop.left Y.unop.hom Y.unop.hom ≫
      (G.map Y.unop.hom.op.toLoc).toFunctor.map m =
      pullHom (x ≫ (G.map X.unop.hom.op.toLoc).toFunctor.map m) p.unop.left Y.unop.hom Y.unop.hom
    rw [pullSeq _ _ _ _ Y.unop.hom _ (Over.w p.unop) (Over.w p.unop) (Over.w p.unop),pullMap]

def preRaw {U V W : G.obj ⟨op S⟩} (m : U ⟶ V) : G.presheafHom V W ⟶ G.presheafHom U W where
  app X := TypeCat.ofHom (fun x => (G.map X.unop.hom.op.toLoc).toFunctor.map m ≫ x)
  naturality X Y p := by
    ext x
    change (G.map Y.unop.hom.op.toLoc).toFunctor.map m ≫ pullHom x p.unop.left Y.unop.hom Y.unop.hom =
      pullHom ((G.map X.unop.hom.op.toLoc).toFunctor.map m ≫ x) p.unop.left Y.unop.hom Y.unop.hom
    rw [pullSeq _ _ _ _ Y.unop.hom _ (Over.w p.unop) (Over.w p.unop) (Over.w p.unop),pullMap]

variable [G.IsPrestack J]
def lifted := prolong J F G (onHom F G h A B)

theorem transportedSections :
    (homBase J f F A B).hom ≫
      lifted J F G h ((F.map f.op.toLoc).toFunctor.obj A) ((F.map f.op.toLoc).toFunctor.obj B) ≫
        postRaw G (rho h f B).hom =
    Functor.whiskerLeft (Over.map f).op (lifted J F G h A B) ≫
      (G.overMapCompPresheafHomIso ((h.app ⟨op S⟩).toFunctor.obj A)
        ((h.app ⟨op S⟩).toFunctor.obj B) f).hom ≫ preRaw G (rho h f A).hom := by
  apply (pulledLocal J f (F.presheafHom A B) _ (Pseudofunctor.IsPrestack.isSheaf J _ _)).1
  ext X x
  let Y := (Over.map f).op.obj X
  let a := (F.map f.op.toLoc).toFunctor.obj A
  let b := (F.map f.op.toLoc).toFunctor.obj B
  change (prolong J F G (onHom F G h a b)).app X
      ((homBase J f F A B).hom.app X ((insertHom J F A B).app Y x)) ≫
      (G.map X.unop.hom.op.toLoc).toFunctor.map (rho h f B).hom =
    (G.map X.unop.hom.op.toLoc).toFunctor.map (rho h f A).hom ≫
      (G.overMapCompPresheafHomIso _ _ f).hom.app X
        ((prolong J F G (onHom F G h A B)).app Y ((insertHom J F A B).app Y x))
  erw [changeRaw,prolongRaw,prolongRaw]
  exact rawTransport F G h f A B X x

omit [G.IsPrestack J] in
def idFF (S : C) : (G.map (𝟙 S).op.toLoc).toFunctor.FullyFaithful :=
  (Functor.FullyFaithful.id _).ofIso (Cat.Hom.toNatIso (G.mapId ⟨op S⟩)).symm

def prolongAt (S : C) : Label J F (tip S) ⥤ G.obj ⟨op S⟩ where
  obj a := (h.app ⟨op S⟩).toFunctor.obj a.val
  map {a b} m := (idFF G S).preimage ((lifted J F G h a.val b.val).app (tip S) m)
  map_id a := by
    apply (idFF G S).map_injective
    rw [Functor.FullyFaithful.map_preimage,CategoryTheory.Functor.map_id]
    change (prolong J F G (onHom F G h a.val a.val)).app (tip S)
      ((insertHom J F a.val a.val).app (tip S) (𝟙 _)) = _
    rw [prolongRaw]
    change (rho h (𝟙 S) a.val).inv ≫ (h.app ⟨op S⟩).toFunctor.map (𝟙 _) ≫
      (rho h (𝟙 S) a.val).hom = _
    rw [CategoryTheory.Functor.map_id,Category.id_comp,Iso.inv_hom_id]
  map_comp {a b c} m n := by
    apply (idFF G S).map_injective
    rw [CategoryTheory.Functor.map_comp,Functor.FullyFaithful.map_preimage,
      Functor.FullyFaithful.map_preimage,Functor.FullyFaithful.map_preimage]
    exact prolongSeq J F G _ _ _ (onHomComp F G h a.val b.val c.val) (tip S) m n

theorem prolongUnit (m : A ⟶ B) :
    (prolongAt J F G h S).map ((firstAt J F S).map m) = (h.app ⟨op S⟩).toFunctor.map m := by
  apply (idFF G S).map_injective
  change (G.map (𝟙 S).op.toLoc).toFunctor.map ((idFF G S).preimage
      ((prolong J F G (onHom F G h A B)).app (tip S)
        ((insertHom J F A B).app (tip S) ((F.map (𝟙 S).op.toLoc).toFunctor.map m)))) = _
  rw [Functor.FullyFaithful.map_preimage,prolongRaw]
  exact onHomMap F G h A B (𝟙 S) m

theorem prolongedAtLeg (m : (sections J F A B).obj (tip S)) (X : (Over S)ᵒᵖ)
    (k : tip S ⟶ X) :
    (lifted J F G h A B).app X ((sections J F A B).map k m) =
      (G.map X.unop.hom.op.toLoc).toFunctor.map
        ((prolongAt J F G h S).map (X := ⟨A⟩) (Y := ⟨B⟩) m) := by
  rw [NatTrans.naturality_apply]
  let n := (prolongAt J F G h S).map (X := ⟨A⟩) (Y := ⟨B⟩) m
  have t : (G.map (𝟙 S).op.toLoc).toFunctor.map n =
      (lifted J F G h A B).app (tip S) m := (idFF G S).map_preimage _
  rw [← t]
  exact pullMap (F := G) n (𝟙 S) k.unop.left X.unop.hom (Over.w k.unop)

theorem prolongChange (a b : Label J F (tip S)) (m : a ⟶ b) :
    (prolongAt J F G h T).map ((reindex J F f).map m) ≫ (rho h f b.val).hom =
    (rho h f a.val).hom ≫ (G.map f.op.toLoc).toFunctor.map ((prolongAt J F G h S).map m) := by
  apply (idFF G T).map_injective
  rw [CategoryTheory.Functor.map_comp,CategoryTheory.Functor.map_comp]
  have e := congrArg (fun z => z.app (tip T)) (transportedSections J F G h f a.val b.val)
  have w := ConcreteCategory.congr_hom e ((sections J F a.val b.val).map (tipArrow f) m)
  let r := (F.map f.op.toLoc).toFunctor.obj a.val
  let s := (F.map f.op.toLoc).toFunctor.obj b.val
  let n := (prolongAt J F G h S).map m
  let K := (G.map (𝟙 T).op.toLoc).toFunctor
  let v := G.overMapCompPresheafHomIso ((h.app ⟨op S⟩).toFunctor.obj a.val)
    ((h.app ⟨op S⟩).toFunctor.obj b.val) f
  change (lifted J F G h r s).app (tip T) ((reindex J F f).map m) ≫ K.map (rho h f b.val).hom =
    K.map (rho h f a.val).hom ≫ v.hom.app (tip T)
      ((lifted J F G h a.val b.val).app _ ((sections J F a.val b.val).map (tipArrow f) m)) at w
  rw [prolongedAtLeg] at w
  have d : K.map ((prolongAt J F G h T).map ((reindex J F f).map m)) =
      (lifted J F G h r s).app (tip T) ((reindex J F f).map m) := (idFF G T).map_preimage _
  refine (congrArg (· ≫ K.map (rho h f b.val).hom) d).trans (w.trans ?_)
  apply congrArg (K.map (rho h f a.val).hom ≫ ·)
  let z := Cat.Hom.toNatIso (G.mapComp' f.op.toLoc (𝟙 T).op.toLoc (𝟙 T ≫ f).op.toLoc rfl)
  change ((z.app _).inv ≫ (G.map (𝟙 T ≫ f).op.toLoc).toFunctor.map n) ≫ (z.app _).hom = _
  rw [Category.assoc]
  exact (congrArg ((z.app _).inv ≫ ·) (z.hom.naturality n)).trans (Iso.inv_hom_id_assoc _ _)

def extension : globalSystem J F ⟶ G where
  app X := (prolongAt J F G h X.as.unop).toCatHom
  naturality {X Y} k := Cat.Hom.isoMk (NatIso.ofComponents
    (fun x => rho h k.as.unop x.val) (fun {a b} m => prolongChange J F G h k.as.unop a b m))
  naturality_naturality {X Y f g} k := by
    have t := LocallyDiscrete.eq_of_hom k
    subst g
    have e : k = 𝟙 f := Subsingleton.elim _ _
    subst k
    simp
  naturality_id X := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    have e := congrArg (fun z => z.toNatTrans.app a.val) (h.naturality_id X)
    change (h.naturality (𝟙 X)).hom.toNatTrans.app a.val ≫
      (G.mapId X).hom.toNatTrans.app ((h.app X).toFunctor.obj a.val) =
      (prolongAt J F G h X.as.unop).map
        ((firstAt J F X.as.unop).map ((F.mapId X).hom.toNatTrans.app a.val)) ≫ 𝟙 _ ≫ 𝟙 _
    rw [prolongUnit]
    exact e
  naturality_comp {X Y Z} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    have e := congrArg (fun z => z.toNatTrans.app a.val) (h.naturality_comp f g)
    simp only [Cat.Hom₂.comp_app]
    change (h.naturality (f ≫ g)).hom.toNatTrans.app a.val ≫
      (G.mapComp f g).hom.toNatTrans.app ((h.app X).toFunctor.obj a.val) =
      (prolongAt J F G h Z.as.unop).map ((pairIso J F f g).hom.toNatTrans.app a) ≫ 𝟙 _ ≫
      (h.naturality g).hom.toNatTrans.app ((F.map f).toFunctor.obj a.val) ≫ 𝟙 _ ≫
      (G.map g).toFunctor.map ((h.naturality f).hom.toNatTrans.app a.val) ≫ 𝟙 _
    rw [pairAt,prolongUnit]
    exact e

def extensionIso : firstUnit J F ≫ extension J F G h ≅ h := by
  refine Pseudofunctor.StrongTrans.isoMk (fun X => Cat.Hom.isoMk (NatIso.ofComponents
    (fun _ => Iso.refl _) ?_)) ?_
  · intro a b m
    rw [Iso.refl_hom,Iso.refl_hom,Category.comp_id,Category.id_comp]
    exact prolongUnit J F G h a b m
  · intro X Y f
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    let m := (h.naturality f).hom.toNatTrans.app a
    change 𝟙 _ ≫ m = (𝟙 _ ≫ (prolongAt J F G h Y.as.unop).map (𝟙 _) ≫ 𝟙 _ ≫ m ≫ 𝟙 _) ≫
      (G.map f).toFunctor.map (𝟙 _)
    simp

theorem firstUniversal : (Bicategory.precomp G (firstUnit J F)).IsEquivalence := by
  letI := firstFaithful J F G
  letI := firstFull J F G
  letI : (Bicategory.precomp G (firstUnit J F)).EssSurj :=
    ⟨fun t => ⟨extension J F G t,⟨extensionIso J F G t⟩⟩⟩
  exact {}
end Extension


section Density
variable {C : Type u} [Category.{u} C]
    {F K G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}}
    (v : F ⟶ K) {X Y Z : C}
    {L M : K ⟶ G} (s : v ≫ L ⟶ v ≫ M)

def comparisonAt (P : K ⟶ G) {D : K.obj ⟨op X⟩} (f : Y ⟶ X)
    {A : F.obj ⟨op Y⟩} (e : (v.app ⟨op Y⟩).toFunctor.obj A ≅ (K.map f.op.toLoc).toFunctor.obj D) :=
  (P.app ⟨op Y⟩).toFunctor.mapIso e ≪≫ rho P f D

def sectionValue {D : K.obj ⟨op X⟩} (f : Y ⟶ X) {A : F.obj ⟨op Y⟩}
    (e : (v.app ⟨op Y⟩).toFunctor.obj A ≅ (K.map f.op.toLoc).toFunctor.obj D) :=
  (comparisonAt v L f e).inv ≫ (s.as.app ⟨op Y⟩).toNatTrans.app A ≫ (comparisonAt v M f e).hom

variable (full : ∀ X, (v.app X).toFunctor.Full)

include full in
theorem sectionNatural {D E : K.obj ⟨op X⟩} (f : Y ⟶ X) {A B : F.obj ⟨op Y⟩}
    (e : (v.app ⟨op Y⟩).toFunctor.obj A ≅ (K.map f.op.toLoc).toFunctor.obj D)
    (d : (v.app ⟨op Y⟩).toFunctor.obj B ≅ (K.map f.op.toLoc).toFunctor.obj E)
    (m : D ⟶ E) :
    (G.map f.op.toLoc).toFunctor.map ((L.app ⟨op X⟩).toFunctor.map m) ≫ sectionValue v s f d =
    sectionValue v s f e ≫ (G.map f.op.toLoc).toFunctor.map ((M.app ⟨op X⟩).toFunctor.map m) := by
  letI := full ⟨op Y⟩
  obtain ⟨a,ha⟩ := (v.app ⟨op Y⟩).toFunctor.map_surjective
    (e.hom ≫ (K.map f.op.toLoc).toFunctor.map m ≫ d.inv)
  have t (P : K ⟶ G) :
      (comparisonAt v P f e).hom ≫ (G.map f.op.toLoc).toFunctor.map ((P.app ⟨op X⟩).toFunctor.map m) =
      ((v ≫ P).app ⟨op Y⟩).toFunctor.map a ≫ (comparisonAt v P f d).hom := by
    change ((P.app ⟨op Y⟩).toFunctor.map e.hom ≫ (rho P f D).hom) ≫ _ =
      (P.app ⟨op Y⟩).toFunctor.map ((v.app ⟨op Y⟩).toFunctor.map a) ≫
      (P.app ⟨op Y⟩).toFunctor.map d.hom ≫ (rho P f E).hom
    rw [Category.assoc,← rho_naturality,ha]
    simp
  apply (cancel_epi (comparisonAt v L f e).hom).mp
  unfold sectionValue
  rw [← Category.assoc,t]
  simp only [Category.assoc,Iso.hom_inv_id_assoc]
  rw [t M,← Category.assoc,(s.as.app ⟨op Y⟩).toNatTrans.naturality,Category.assoc]

include full in
theorem sectionIndependent {D : K.obj ⟨op X⟩} (f : Y ⟶ X) {A B : F.obj ⟨op Y⟩}
    (e : (v.app ⟨op Y⟩).toFunctor.obj A ≅ (K.map f.op.toLoc).toFunctor.obj D)
    (d : (v.app ⟨op Y⟩).toFunctor.obj B ≅ (K.map f.op.toLoc).toFunctor.obj D) :
    sectionValue v s f e = sectionValue v s f d := by
  simpa using sectionNatural v s full f d e (𝟙 D)

def pasted {D : K.obj ⟨op X⟩} (f : Y ⟶ X) {A : F.obj ⟨op Y⟩}
    (e : (v.app ⟨op Y⟩).toFunctor.obj A ≅ (K.map f.op.toLoc).toFunctor.obj D)
    (g : Z ⟶ Y) (q : Z ⟶ X) (b : g ≫ f = q) :=
  rho v g A ≪≫ (K.map g.op.toLoc).toFunctor.mapIso e ≪≫
    ((Cat.Hom.toNatIso (K.mapComp' f.op.toLoc g.op.toLoc q.op.toLoc
      (by change (g ≫ f).op.toLoc = _; rw [b]))).app D).symm

theorem pasting (P : K ⟶ G) {D : K.obj ⟨op X⟩} (f : Y ⟶ X) {A : F.obj ⟨op Y⟩}
    (e : (v.app ⟨op Y⟩).toFunctor.obj A ≅ (K.map f.op.toLoc).toFunctor.obj D)
    (g : Z ⟶ Y) (q : Z ⟶ X) (b : g ≫ f = q) :
    (comparisonAt v P q (pasted v f e g q b)).hom ≫
      (G.mapComp' f.op.toLoc g.op.toLoc q.op.toLoc
        (by change (g ≫ f).op.toLoc = _; rw [b])).hom.toNatTrans.app ((P.app ⟨op X⟩).toFunctor.obj D) =
    (rho (v ≫ P) g A).hom ≫ (G.map g.op.toLoc).toFunctor.map (comparisonAt v P f e).hom := by
  subst q
  let i := baseObject f g K D
  let H := (P.app ⟨op Z⟩).toFunctor
  let B := (G.map g.op.toLoc).toFunctor
  let u := (v.app ⟨op Y⟩).toFunctor.obj A
  change (H.map ((rho v g A).hom ≫ (K.map g.op.toLoc).toFunctor.map e.hom ≫ i.inv) ≫
    (rho P (g ≫ f) D).hom) ≫ _ =
    (𝟙 _ ≫ H.map (rho v g A).hom ≫ 𝟙 _ ≫ (rho P g u).hom ≫ 𝟙 _) ≫
      B.map ((P.app ⟨op Y⟩).toFunctor.map e.hom ≫ (rho P f D).hom)
  rw [Category.assoc,rho_comp P f g _ rfl D]
  simp only [CategoryTheory.Functor.map_comp,Category.id_comp,Category.comp_id,Category.assoc]
  have c : H.map i.inv ≫ H.map i.hom = 𝟙 _ := by
    rw [← H.map_comp,Iso.inv_hom_id,H.map_id]
  erw [← Category.assoc (H.map i.inv),c,Category.id_comp]
  erw [← Category.assoc (H.map ((K.map g.op.toLoc).toFunctor.map e.hom)),rho_naturality,Category.assoc]
  rfl

include full in
theorem sectionPull {D : K.obj ⟨op X⟩} (f : Y ⟶ X) {A : F.obj ⟨op Y⟩}
    (e : (v.app ⟨op Y⟩).toFunctor.obj A ≅ (K.map f.op.toLoc).toFunctor.obj D)
    (g : Z ⟶ Y) (q : Z ⟶ X) (b : g ≫ f = q) {B : F.obj ⟨op Z⟩}
    (d : (v.app ⟨op Z⟩).toFunctor.obj B ≅ (K.map q.op.toLoc).toFunctor.obj D) :
    pullHom (sectionValue v s f e) g q q b b = sectionValue v s q d := by
  rw [sectionIndependent v s full q d (pasted v f e g q b)]
  apply (cancel_epi (comparisonAt v L q (pasted v f e g q b)).hom).mp
  unfold pullHom sectionValue
  rw [← Category.assoc,pasting,Category.assoc,Iso.hom_inv_id_assoc]
  let P := (G.map g.op.toLoc).toFunctor
  rw [← P.map_comp_assoc,Iso.hom_inv_id_assoc,P.map_comp]
  simp only [Category.assoc]
  erw [← Category.assoc (rho (v ≫ L) g A).hom,modifyAt,Category.assoc,
    ← Category.assoc (rho (v ≫ M) g A).hom,← pasting v M f e g q b]
  simp

variable (J : GrothendieckTopology C) [G.IsPrestack J]
  (R : ∀ ⦃X : C⦄, K.obj ⟨op X⟩ → Sieve X)
  (cov : ∀ ⦃X : C⦄ (D : K.obj ⟨op X⟩), R D ∈ J X)
  (loc : ∀ ⦃X : C⦄ (D : K.obj ⟨op X⟩) ⦃Y : C⦄ (f : Y ⟶ X), R D f →
    ∃ A, Nonempty ((v.app ⟨op Y⟩).toFunctor.obj A ≅ (K.map f.op.toLoc).toFunctor.obj D))

include full cov loc in
theorem assembleValue (D : K.obj ⟨op X⟩) :
    ∃ m : (L.app ⟨op X⟩).toFunctor.obj D ⟶ (M.app ⟨op X⟩).toFunctor.obj D,
      ∀ (Y : C) (f : Y ⟶ X), R D f → ∀ (A : F.obj ⟨op Y⟩)
      (e : (v.app ⟨op Y⟩).toFunctor.obj A ≅ (K.map f.op.toLoc).toFunctor.obj D),
      (G.map f.op.toLoc).toFunctor.map m = sectionValue v s f e := by
  let P := compareCover G (R D)
  letI : P.Full := (G.isPrestackFor' _ (cov D)).fullyFaithful.full
  let a (i : (R D).arrows.category) := (loc D i.obj.hom i.property).choose
  let e (i : (R D).arrows.category) :
      (v.app ⟨op i.obj.left⟩).toFunctor.obj (a i) ≅ (K.map i.obj.hom.op.toLoc).toFunctor.obj D :=
    (loc D i.obj.hom i.property).choose_spec.some
  let z (i : (R D).arrows.category) := sectionValue v s i.obj.hom (e i)
  have comm : ∀ (Y : C) (q : Y ⟶ X) (i j : (R D).arrows.category)
      (p : Y ⟶ i.obj.left) (r : Y ⟶ j.obj.left) (b : p ≫ i.obj.hom = q) (d : r ≫ j.obj.hom = q),
      (G.map p.op.toLoc).toFunctor.map (z i) ≫
        (P.obj ((M.app ⟨op X⟩).toFunctor.obj D)).hom q (i₁ := i) (i₂ := j) p r b d =
      (P.obj ((L.app ⟨op X⟩).toFunctor.obj D)).hom q (i₁ := i) (i₂ := j) p r b d ≫
        (G.map r.op.toLoc).toFunctor.map (z j) := by
    intro Y q i j p r b d
    have hq : R D q := b ▸ (R D).downward_closed i.property p
    let k := ix q hq
    rw [map_eq_pullHom (z i) p q q b b,map_eq_pullHom (z j) r q q d d]
    erw [sectionPull v s full i.obj.hom (e i) p q b (e k),
      sectionPull v s full j.obj.hom (e j) r q d (e k)]
    dsimp only [P,compareCover,Pseudofunctor.toDescentData,ofObj]
    simp only [Category.assoc,Cat.Hom.hom_inv_id_toNatTrans_app_assoc]
  let t : P.obj ((L.app ⟨op X⟩).toFunctor.obj D) ⟶ P.obj ((M.app ⟨op X⟩).toFunctor.obj D) :=
    { hom := z
      comm := fun {Y} q {i j} p r b d => comm Y q i j p r b d }
  refine ⟨P.preimage t,?_⟩
  intro Y f hf A u
  exact (congrArg (fun k => k.hom (ix f hf)) (P.map_preimage t)).trans
    (sectionIndependent v s full f (e (ix f hf)) u)

def gluedValue (D : K.obj ⟨op X⟩) := (assembleValue v s full J R cov loc D).choose

theorem gluedSpec (D : K.obj ⟨op X⟩) (f : Y ⟶ X) (b : R D f) {A : F.obj ⟨op Y⟩}
    (e : (v.app ⟨op Y⟩).toFunctor.obj A ≅ (K.map f.op.toLoc).toFunctor.obj D) :
    (G.map f.op.toLoc).toFunctor.map (gluedValue v s full J R cov loc D) = sectionValue v s f e :=
  (assembleValue v s full J R cov loc D).choose_spec _ f b A e

theorem gluedNaturality (D E : K.obj ⟨op X⟩) (m : D ⟶ E) :
    (L.app ⟨op X⟩).toFunctor.map m ≫ gluedValue v s full J R cov loc E =
    gluedValue v s full J R cov loc D ≫ (M.app ⟨op X⟩).toFunctor.map m := by
  let P := compareCover G (R D ⊓ R E)
  letI : P.Faithful := (G.isPrestackFor' _ (J.intersection_covering (cov D) (cov E))).fullyFaithful.faithful
  apply P.map_injective
  apply Pseudofunctor.DescentData.hom_ext
  intro i
  obtain ⟨A,⟨e⟩⟩ := loc D i.obj.hom i.property.1
  obtain ⟨B,⟨d⟩⟩ := loc E i.obj.hom i.property.2
  change (G.map i.obj.hom.op.toLoc).toFunctor.map (_ ≫ _) = (G.map i.obj.hom.op.toLoc).toFunctor.map (_ ≫ _)
  rw [CategoryTheory.Functor.map_comp,CategoryTheory.Functor.map_comp,
    gluedSpec v s full J R cov loc D _ i.property.1 e,gluedSpec v s full J R cov loc E _ i.property.2 d]
  exact sectionNatural v s full _ e d m

theorem splitLeg (P : K ⟶ G) (D : K.obj ⟨op X⟩) (f : Y ⟶ X) (g : Z ⟶ Y)
    {A : F.obj ⟨op Z⟩} (e : (v.app ⟨op Z⟩).toFunctor.obj A ≅
      (K.map g.op.toLoc).toFunctor.obj ((K.map f.op.toLoc).toFunctor.obj D)) :
    (comparisonAt v P g e).hom ≫ (G.map g.op.toLoc).toFunctor.map (rho P f D).hom =
    (comparisonAt v P (g ≫ f) (e ≪≫ (baseObject f g K D).symm)).hom ≫
      (baseObject f g G ((P.app ⟨op X⟩).toFunctor.obj D)).hom := by
  let H := (P.app ⟨op Z⟩).toFunctor
  let i := baseObject f g K D
  change (H.map e.hom ≫ (rho P g _).hom) ≫ _ =
    (H.map (e.hom ≫ i.inv) ≫ (rho P (g ≫ f) D).hom) ≫ _
  have t := rho_comp P f g _ rfl D
  have c : H.map i.inv ≫ H.map i.hom = 𝟙 _ := by
    rw [← H.map_comp,Iso.inv_hom_id,H.map_id]
  erw [Category.assoc,Category.assoc (H.map _),t,H.map_comp,Category.assoc,
    ← Category.assoc (H.map i.inv),c,Category.id_comp]

theorem gluedPull (D : K.obj ⟨op X⟩) (f : Y ⟶ X) :
    gluedValue v s full J R cov loc ((K.map f.op.toLoc).toFunctor.obj D) ≫ (rho M f D).hom =
    (rho L f D).hom ≫ (G.map f.op.toLoc).toFunctor.map (gluedValue v s full J R cov loc D) := by
  let E := (K.map f.op.toLoc).toFunctor.obj D
  let P := compareCover G (R E ⊓ (R D).pullback f)
  letI : P.Faithful := (G.isPrestackFor' _
    (J.intersection_covering (cov E) (J.pullback_stable f (cov D)))).fullyFaithful.faithful
  apply P.map_injective
  apply Pseudofunctor.DescentData.hom_ext
  intro i
  let g := i.obj.hom
  obtain ⟨A,⟨e⟩⟩ := loc E g i.property.1
  let d := e ≪≫ (baseObject f g K D).symm
  let H := (G.map g.op.toLoc).toFunctor
  change H.map (gluedValue v s full J R cov loc E ≫ _) =
    H.map ((rho L f D).hom ≫ (G.map f.op.toLoc).toFunctor.map (gluedValue v s full J R cov loc D))
  let m := gluedValue v s full J R cov loc D
  have z : (G.map (g ≫ f).op.toLoc).toFunctor.map m ≫
      (baseObject f g G ((M.app ⟨op X⟩).toFunctor.obj D)).hom =
      (baseObject f g G ((L.app ⟨op X⟩).toFunctor.obj D)).hom ≫ H.map ((G.map f.op.toLoc).toFunctor.map m) :=
    (G.mapComp' f.op.toLoc g.op.toLoc (g ≫ f).op.toLoc rfl).hom.toNatTrans.naturality m
  rw [gluedSpec v s full J R cov loc D _ i.property.2 d] at z
  apply (cancel_epi (comparisonAt v L g e).hom).mp
  rw [H.map_comp,H.map_comp,gluedSpec v s full J R cov loc E g i.property.1 e,
    ← Category.assoc (comparisonAt v L g e).hom _ (H.map _),← Category.assoc]
  unfold sectionValue at z ⊢
  rw [Iso.hom_inv_id_assoc,Category.assoc,splitLeg v M D f g e,splitLeg v L D f g e,Category.assoc,← z]
  simp [d,Category.assoc]
  rfl

def glueModification : L ⟶ M where
  as := {
    app X := NatTrans.toCatHom₂ {
      app a := gluedValue v s full J R cov loc (X := X.as.unop) a
      naturality := fun {a b} m => gluedNaturality v s full J R cov loc (X := X.as.unop) a b m }
    naturality := by
      intro X Y f
      apply Cat.Hom₂.ext
      apply NatTrans.ext
      funext D
      exact gluedPull v s full J R cov loc D f.as.unop }

theorem glueRestrict (A : F.obj ⟨op X⟩) :
    gluedValue v s full J R cov loc ((v.app ⟨op X⟩).toFunctor.obj A) = (s.as.app ⟨op X⟩).toNatTrans.app A := by
  let D := (v.app ⟨op X⟩).toFunctor.obj A
  let P := compareCover G (R D)
  letI : P.Faithful := (G.isPrestackFor' _ (cov D)).fullyFaithful.faithful
  apply P.map_injective
  apply Pseudofunctor.DescentData.hom_ext
  intro i
  let f := i.obj.hom
  refine (gluedSpec v s full J R cov loc D f i.property (rho v f A)).trans ?_
  have q (N : K ⟶ G) : (rho (v ≫ N) f A).hom = (comparisonAt v N f (rho v f A)).hom := by
    let m := (N.app ⟨op i.obj.left⟩).toFunctor.map (rho v f A).hom
    change 𝟙 _ ≫ m ≫ 𝟙 _ ≫ (rho N f D).hom ≫ 𝟙 _ = m ≫ (rho N f D).hom
    simp
  have t := modifyAt F G s f A
  rw [q,q] at t
  unfold sectionValue
  rw [← t,Iso.inv_hom_id_assoc]
  rfl

include full cov loc in
theorem densityFull : (Bicategory.precomp G v).Full where
  map_surjective {L M} s := by
    refine ⟨glueModification v s full J R cov loc,?_⟩
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext A
    exact glueRestrict v s full J R cov loc (X := X.as.unop) A
end Density

section Assemble


open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.Architecture.DependentOriginationEtaV118
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68

variable {C : Type u} [Category.{u} C] (J : GrothendieckTopology C)


theorem secondFull (F G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
    [F.IsPrestack J] [G.IsPrestack J] : (Bicategory.precomp G (secondUnit J F)).Full := by
  exact densityFull (G := G) (secondUnit J F)
    (fun X => (secondFullyFaithful J F X.as.unop).full) J
    (fun {_} D => Chart.sieve D) (fun {_} D => Chart.covers D)
    (fun {_} D {_} f e => secondLocal J F D f e)

theorem secondUniversal (F G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
    [F.IsPrestack J] [G.IsStack J] : (Bicategory.precomp G (secondUnit J F)).IsEquivalence := by
  letI := secondFull J F G
  letI := secondFaithful J F G
  letI := secondEssential J F G
  exact {}

def units : KUOS.Architecture.DependentOriginationEtaV124.Units J where
  first := globalSystem J
  prestack := globalPrestack J
  unit₁ := firstUnit J
  unit₂ F := by
    letI := globalPrestack J F
    exact secondUnit J (globalSystem J F)
  extend₁ F Z := by
    letI := Z.property
    exact firstUniversal J F Z.val
  extend₂ F Z := by
    letI := Z.property
    letI := globalPrestack J F
    exact secondUniversal J (globalSystem J F) Z.val

def constructed : Arrows J := fromStages J (finish J (units J))

def universalHom (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) (Z : StackObjects J) :=
  compositeHom J (units J) F Z

theorem arbitrarySite (E : Type w) [Bicategory.{u,u} E] :
    LocalAndEssential (stackGen J (constructed J) E) ∧
      LocalAndEssential (stackDReverse J (constructed J) E) :=
  generators J (units J) E

theorem arbitraryRaw (W : MorphismProperty C) (K : GrothendieckTopology (LocalizedContext W)) :
    LocalAndEssential (stackToRaw W K (constructed K)) :=
  toRaw W K (units K)
end Assemble

section Sixth




open KUOS.Architecture.DependentOriginationEtaV112
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V : Port.{u,w,v,t,l} step g} {p q r : U ⟶ V}
  {x y z : Trail p q} {s t' u' : Trail q r}




variable {a b c : Reduction x y} {d e : Reduction y z}


inductive Six : {x y : Trail p q} → {a b : Reduction x y} → {h i : Four a b} →
    Five h i → Five h i → Type (max u w v t l) where
  | unit {x y : Trail p q} {a b : Reduction x y} {h i : Four a b} (s : Five h i) : Six s s
  | exchange {x y : Trail p q} {a b c : Reduction x y} {h i j : Four a b} {m n o : Four b c}
      (s : Five h i) (t : Five i j) (u : Five m n) (v : Five n o) :
      Six (.context (.chain s t) (.chain u v)) (.chain (.context s u) (.context t v))
  | chain {x y : Trail p q} {a b : Reduction x y} {h i : Four a b} {s t u : Five h i}
      (k : Six s t) (l : Six t u) : Six s u
  | vertical {x y : Trail p q} {a b : Reduction x y} {h i j : Four a b}
      {s t : Five h i} {u v : Five i j} (k : Six s t) (l : Six u v) :
      Six (.chain s u) (.chain t v)
  | context {x y : Trail p q} {a b c : Reduction x y} {h i : Four a b} {m n : Four b c}
      {s t : Five h i} {u v : Five m n} (k : Six s t) (l : Six u v) :
      Six (.context s u) (.context t v)

variable {h i j : Four a b} {m n o : Four b c}

def forks {a b : Reduction x y} {h i : Four a b} : Five h i → ℕ
  | .unit _ => 0
  | .square _ _ _ _ => 0
  | .chain s t => forks s + forks t
  | .context s t => forks s + forks t + 1

def lengthSix {a b : Reduction x y} {h i : Four a b} {s t : Five h i} : Six s t → ℕ
  | .unit _ => 0
  | .exchange _ _ _ _ => 1
  | .chain k l => lengthSix k + lengthSix l
  | .vertical k l => lengthSix k + lengthSix l
  | .context k l => lengthSix k + lengthSix l

theorem costSix {s t : Five h i} (k : Six s t) : weightFive s = weightFive t := by
  induction k with
  | unit => rfl
  | exchange s t u v => exact exchangeCost s t u v
  | chain _ _ i j => exact i.trans j
  | vertical _ _ i j => simp only [weightFive,i,j]
  | context _ _ i j => simp only [weightFive,i,j]

theorem balance {s t : Five h i} (k : Six s t) : forks t = forks s + lengthSix k := by
  induction k <;> simp only [forks,lengthSix] <;> omega

theorem zeroSix {s t : Five h i} (k : Six s t) : lengthSix k = 0 → s = t := by
  induction k with
  | unit => exact fun _ => rfl
  | exchange => exact fun h => (Nat.one_ne_zero h).elim
  | chain _ _ i j =>
    simp only [lengthSix,Nat.add_eq_zero_iff]
    exact fun h => (i h.1).trans (j h.2)
  | vertical _ _ i j =>
    simp only [lengthSix,Nat.add_eq_zero_iff]
    exact fun h => congrArg₂ Five.chain (i h.1) (j h.2)
  | context _ _ i j =>
    simp only [lengthSix,Nat.add_eq_zero_iff]
    exact fun h => congrArg₂ Five.context (i h.1) (j h.2)

theorem fixedLength {s t : Five h i} (k l : Six s t) : lengthSix k = lengthSix l :=
  Nat.add_left_cancel ((balance k).symm.trans (balance l))

theorem mutualSix {s t : Five h i} : Nonempty (Six s t) ∧ Nonempty (Six t s) ↔ s = t := by
  constructor
  · rintro ⟨⟨k⟩,⟨l⟩⟩
    apply zeroSix k
    have u := balance k
    have v := balance l
    omega
  · rintro rfl
    exact ⟨⟨.unit _⟩,⟨.unit _⟩⟩

theorem exchangeObstruction (s : Five h i) (t : Five i j) (u : Five m n) (v : Five n o) :
    ¬ Nonempty (Six (.chain (.context s u) (.context t v)) (.context (.chain s t) (.chain u v))) :=
  fun r => distinctPastes s t u v (mutualSix.mp ⟨⟨.exchange s t u v⟩,r⟩)
end Sixth
end

#print axioms constantLeg
#print axioms constantMap
#print axioms allSections
#print axioms turn
#print axioms twoSteps
#print axioms tipPath
#print axioms tipComparison
#print axioms compIso
#print axioms objectUnit
#print axioms pad
#print axioms rawIdAux
#print axioms rawId
#print axioms padSquare
#print axioms idSections
#print axioms idIso
#print axioms arrow
#print axioms cell
#print axioms cellAt
#print axioms pairIso
#print axioms pairAt
#print axioms pairInvAt
#print axioms globalSystem
#print axioms unitSquare
#print axioms firstUnit
#print axioms anchor
#print axioms evaluateAt
#print axioms legPath
#print axioms evaluated
#print axioms pullEval
#print axioms homIso
#print axioms globalPrestack
#print axioms secondData
#print axioms secondComponent
#print axioms pointwise
#print axioms secondSquare
#print axioms transported
#print axioms secondId
#print axioms secondComp
#print axioms secondUnit
#print axioms onHom
#print axioms onHomComp
#print axioms onHomMap
#print axioms modifyAt
#print axioms onHomMod
#print axioms extendedModification
#print axioms firstFaithful
#print axioms secondFaithful
#print axioms firstFixed
#print axioms secondRealizes
#print axioms secondFixed
#print axioms actAt
#print axioms actMove
#print axioms actSquare
#print axioms moveEq
#print axioms act
#print axioms actCompare
#print axioms actEquation
#print axioms actIso
#print axioms secondEssential
#print axioms localLift
#print axioms value
#print axioms valuePull
#print axioms valueNatural
#print axioms liftModification
#print axioms firstFull
#print axioms rawSquare
#print axioms rawTransport
#print axioms postRaw
#print axioms preRaw
#print axioms lifted
#print axioms transportedSections
#print axioms idFF
#print axioms prolongAt
#print axioms prolongUnit
#print axioms prolongedAtLeg
#print axioms prolongChange
#print axioms extension
#print axioms extensionIso
#print axioms firstUniversal
#print axioms comparisonAt
#print axioms sectionValue
#print axioms sectionNatural
#print axioms sectionIndependent
#print axioms pasted
#print axioms pasting
#print axioms sectionPull
#print axioms assembleValue
#print axioms gluedValue
#print axioms gluedSpec
#print axioms gluedNaturality
#print axioms splitLeg
#print axioms gluedPull
#print axioms glueModification
#print axioms glueRestrict
#print axioms densityFull
#print axioms secondFull
#print axioms secondUniversal
#print axioms units
#print axioms constructed
#print axioms universalHom
#print axioms arbitrarySite
#print axioms arbitraryRaw
#print axioms Six
#print axioms forks
#print axioms lengthSix
#print axioms costSix
#print axioms balance
#print axioms zeroSix
#print axioms fixedLength
#print axioms mutualSix
#print axioms exchangeObstruction
end KUOS.Architecture.DependentOriginationEtaV125
