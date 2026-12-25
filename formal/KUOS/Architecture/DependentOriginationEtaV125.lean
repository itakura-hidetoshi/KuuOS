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
  (Over.homMk (𝟙 X.unop.left) (by change 𝟙 _ ≫ X.unop.hom = X.unop.hom ≫ 𝟙 S; simp)).op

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
  rw [pullHom_id,F.mapComp'_id_comp_inv,F.mapComp'_id_comp_hom]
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
  rw [changeMap,seqMap,seqMap,constantMap,constantMap]
  have e := congrArg (sections J F A B).map (padSquare p.op)
  rw [CategoryTheory.Functor.map_comp,CategoryTheory.Functor.map_comp] at e
  have d := ConcreteCategory.congr_hom e s
  change (sections J F A B).map _ ((sections J F A B).map (pad X) s) =
    (sections J F A B).map (pad (op Y)) ((sections J F A B).map p.op s) at d
  erw [d,← hx]
  unfold constantLeg
  rw [seqInsert,seqInsert,← NatTrans.naturality_apply,changeRaw,rawId]

def idIso (S : C) : (reindex J F (𝟙 S)).toCatHom ≅ 𝟙 (Cat.of (Label J F (tip S))) :=
  Cat.Hom.isoMk (NatIso.ofComponents
    (fun a => (firstAt J F S).mapIso (objectUnit F a.val)) (by
      intro a b m
      let u := (firstAt J F S).mapIso (objectUnit F a.val)
      let v := (firstAt J F S).mapIso (objectUnit F b.val)
      have t : tipArrow (𝟙 S) = pad (tip S) := by
        apply Quiver.Hom.unop_inj
        apply Over.OverMorphism.ext
        exact Category.id_comp _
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
  naturality f := unitSquare J F f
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
    change 𝟙 _ ≫ (firstAt J F Z.as.unop).map ((F.mapComp f g).hom.toNatTrans.app a) =
      (pairIso J F f g).hom.toNatTrans.app ((firstAt J F X.as.unop).obj a) ≫ 𝟙 _ ≫
      (reindex J F g.as.unop).map (𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    rw [pairAt]
    simp
end Global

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
