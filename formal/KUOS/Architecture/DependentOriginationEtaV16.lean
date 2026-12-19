import KUOS.Architecture.DependentOriginationEtaV15
open KUOS.Architecture.DependentOriginationEtaV15

/-! Assembly of the pointwise weighted tensor over the base.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV13
open KUOS.Architecture.DependentOriginationEtaV12
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV10
open KUOS.DependentOriginationPointwiseInverseNaturalityV4_81
open KUOS.DependentOriginationPointwiseInverseCoherenceV4_82
open KUOS.Architecture.DependentOriginationEtaV9
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV5

open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV7
open KUOS.Architecture.DependentOriginationEtaV8
open KUOS.DependentOriginationPointwiseEquivalenceTransportV2_17
open KUOS.DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section

universe u w
variable {I L : Type u} [Category.{u} I] [Category.{u} L]
  (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (Pseudofunctor (LocallyDiscrete L) Cat.{u,u}))
  (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u})
  {l m n : LocallyDiscrete L}

def fibre (l : LocallyDiscrete L) := F.comp (atPoint l)

/-- Base change in the Hom target uses the original square of F.map. -/
def pullTarget (f : l ⟶ m) (B : Cat.{u,u}) :
    homDiagram (fibre F m) B ⟶ homDiagram (fibre F l) B where
  app a := homPre B ((F.obj ⟨op a.as⟩).map f)
  naturality u := homPreIso B ((F.map (homOp u)).naturality f)
  naturality_naturality {a b u v} t := by
    obtain rfl := LocallyDiscrete.eq_of_hom t
    rw [show t = 𝟙 u from Subsingleton.elim _ _, (homDiagram (fibre F m) B).map₂_id,
      (homDiagram (fibre F l) B).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext T
    apply NatTrans.ext
    funext y
    let i := LocallyDiscrete.mk (op a.as)
    let R := (F.obj i).map f
    let e := (F.mapId i).hom
    let t := ((F.map (𝟙 i)).naturality f).hom.toNatTrans.app y
    have h := congrArg (fun k => k.toNatTrans.app y) (e.as.naturality f)
    change (e.as.app m).toNatTrans.app (R.toFunctor.obj y) ≫ (𝟙 _ ≫ 𝟙 _) =
      t ≫ R.toFunctor.map ((e.as.app l).toNatTrans.app y) at h
    change T.map t ≫ T.map (R.toFunctor.map ((e.as.app l).toNatTrans.app y ≫ 𝟙 _)) =
      T.map ((e.as.app m).toNatTrans.app (R.toFunctor.obj y) ≫ 𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id] at h ⊢
    rw [← CategoryTheory.Functor.map_comp, ← h]
  naturality_comp {a b c} u v := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext T
    apply NatTrans.ext
    funext y
    let i := LocallyDiscrete.mk (op a.as)
    let R := (F.obj i).map f
    let U := (F.obj ⟨op c.as⟩).map f
    let A := F.map (homOp v)
    let D := F.map (homOp u)
    let e := (F.mapComp (homOp v) (homOp u)).hom
    let t := ((F.map (homOp v ≫ homOp u)).naturality f).hom.toNatTrans.app y
    let p := (D.app m).toFunctor.map ((A.naturality f).hom.toNatTrans.app y)
    let q := (D.naturality f).hom.toNatTrans.app ((A.app l).toFunctor.obj y)
    have h := congrArg (fun k => k.toNatTrans.app y) (e.as.naturality f)
    change (e.as.app m).toNatTrans.app (U.toFunctor.obj y) ≫
        (𝟙 _ ≫ p ≫ 𝟙 _ ≫ q ≫ 𝟙 _) =
      t ≫ R.toFunctor.map ((e.as.app l).toNatTrans.app y) at h
    change T.map t ≫ T.map (R.toFunctor.map ((e.as.app l).toNatTrans.app y ≫ 𝟙 _)) =
      T.map ((e.as.app m).toNatTrans.app (U.toFunctor.obj y) ≫ 𝟙 _) ≫ 𝟙 _ ≫
        T.map p ≫ 𝟙 _ ≫ T.map q ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id] at h ⊢
    rw [← CategoryTheory.Functor.map_comp, ← h]
    simp only [CategoryTheory.Functor.map_comp]

def baseMap (f : l ⟶ m) : tensor P (fibre F l) ⥤ tensor P (fibre F m) :=
  realize (universalCone P (fibre F m) ≫ pullTarget F f (tensor P (fibre F m)))

theorem baseRight (f : l ⟶ m) (a : LocallyDiscrete I) (x : P.obj a)
    {y z : (fibre F l).obj ⟨op a.as⟩} (k : y ⟶ z) :
    (baseMap F P f).map (rightLeg P (fibre F l) a x k) =
      rightLeg P (fibre F m) a x (((F.obj ⟨op a.as⟩).map f).toFunctor.map k) := rfl

theorem baseCross (f : l ⟶ m) {a b : LocallyDiscrete I} (u : a ⟶ b)
    (x : P.obj a) (y : (fibre F l).obj ⟨op b.as⟩) :
    (baseMap F P f).map (crossLeg P (fibre F l) u x y) =
      crossLeg P (fibre F m) u x (((F.obj ⟨op b.as⟩).map f).toFunctor.obj y) ≫
      rightLeg P (fibre F m) a x (((F.map (homOp u)).naturality f).hom.toNatTrans.app y) := by
  change 𝟙 _ ≫ crossLeg P (fibre F m) u x (((F.obj ⟨op b.as⟩).map f).toFunctor.obj y) ≫
    𝟙 _ ≫ rightLeg P (fibre F m) a x (((F.map (homOp u)).naturality f).hom.toNatTrans.app y) ≫ 𝟙 _ = _
  simp only [Category.id_comp, Category.comp_id]

theorem rightId (l : LocallyDiscrete L) (a : LocallyDiscrete I) (x : P.obj a)
    (y : (fibre F l).obj ⟨op a.as⟩) :
    rightLeg P (fibre F l) a x (𝟙 y) = 𝟙 (pt P (fibre F l) a x y) :=
  (coneRight P (fibre F l) a x).map_id y

theorem rightComp (l : LocallyDiscrete L) (a : LocallyDiscrete I) (x : P.obj a)
    {y z t : (fibre F l).obj ⟨op a.as⟩} (k : y ⟶ z) (h : z ⟶ t) :
    rightLeg P (fibre F l) a x (k ≫ h) =
      rightLeg P (fibre F l) a x k ≫ rightLeg P (fibre F l) a x h :=
  (coneRight P (fibre F l) a x).map_comp k h

theorem slide {a b : LocallyDiscrete I} (u : a ⟶ b) (x : P.obj a)
    {y z : (fibre F l).obj ⟨op b.as⟩} (k : y ⟶ z) :
    rightLeg P (fibre F l) b ((P.map u).toFunctor.obj x) k ≫ crossLeg P (fibre F l) u x z =
      crossLeg P (fibre F l) u x y ≫
        rightLeg P (fibre F l) a x (((F.map (homOp u)).app l).toFunctor.map k) :=
  (coneCrossRight P (fibre F l) u x).hom.naturality k

/-- A fibrewise isomorphism gives a tensor isomorphism once its crossing is checked. -/
def assembleIso (R S : tensor P (fibre F l) ⥤ tensor P (fibre F m))
    (d : ∀ (a : LocallyDiscrete I) (x : P.obj a) (y : (fibre F l).obj ⟨op a.as⟩),
      R.obj (pt P (fibre F l) a x y) ≅ S.obj (pt P (fibre F l) a x y))
    (hl : ∀ (a : LocallyDiscrete I) {x x' : P.obj a} (k : x ⟶ x') y,
      R.map (leftLeg P (fibre F l) a k y) ≫ (d a x' y).hom =
        (d a x y).hom ≫ S.map (leftLeg P (fibre F l) a k y))
    (hr : ∀ (a : LocallyDiscrete I) (x : P.obj a) {y z : (fibre F l).obj ⟨op a.as⟩} (k : y ⟶ z),
      R.map (rightLeg P (fibre F l) a x k) ≫ (d a x z).hom =
        (d a x y).hom ≫ S.map (rightLeg P (fibre F l) a x k))
    (hc : ∀ {a b : LocallyDiscrete I} (u : a ⟶ b) (x : P.obj a) (y : (fibre F l).obj ⟨op b.as⟩),
      R.map (crossLeg P (fibre F l) u x y) ≫ (d a x (((F.map (homOp u)).app l).toFunctor.obj y)).hom =
        (d b ((P.map u).toFunctor.obj x) y).hom ≫ S.map (crossLeg P (fibre F l) u x y)) :
    R ≅ S := by
  let t := tensorNatural P (fibre F l) R S (fun a x y => (d a x y).hom) hl hr hc
  exact NatIso.ofComponents (fun s =>
    let q : Point P (fibre F l) := s
    d q.a q.x q.y) (fun k => t.naturality k)

def baseId (l : LocallyDiscrete L) : baseMap F P (𝟙 l) ≅ 𝟭 (tensor P (fibre F l)) := by
  refine assembleIso F P (l := l) (m := l) _ _ (fun a x y =>
    (coneRight P (fibre F l) a x).mapIso
      ((Cat.Hom.toNatIso ((F.obj ⟨op a.as⟩).mapId l)).app y)) ?_ ?_ ?_
  · intro a x x' k y
    exact ((coneLeft P (fibre F l) a k).naturality
      (((F.obj ⟨op a.as⟩).mapId l).hom.toNatTrans.app y)).symm
  · intro a x y z k
    exact (CategoryTheory.Functor.map_comp (coneRight P (fibre F l) a x) _ _).symm.trans
      ((congrArg (coneRight P (fibre F l) a x).map
        (((F.obj ⟨op a.as⟩).mapId l).hom.toNatTrans.naturality k)).trans
        ((coneRight P (fibre F l) a x).map_comp _ _))
  · intro a b u x y
    let A := F.obj ⟨op a.as⟩
    let B := F.obj ⟨op b.as⟩
    let D := F.map (homOp u)
    let k := (B.mapId l).hom.toNatTrans.app y
    let t := (A.mapId l).hom.toNatTrans.app ((D.app l).toFunctor.obj y)
    let v := (D.naturality (𝟙 l)).hom.toNatTrans.app y
    have e := congrArg (fun r => r.toNatTrans.app y) (D.naturality_id l)
    change v ≫ t = (D.app l).toFunctor.map k ≫ 𝟙 _ ≫ 𝟙 _ at e
    simp only [Category.comp_id] at e
    change (baseMap F P (𝟙 l)).map (crossLeg P (fibre F l) u x y) ≫ rightLeg P (fibre F l) a x t =
      rightLeg P (fibre F l) b ((P.map u).toFunctor.obj x) k ≫ crossLeg P (fibre F l) u x y
    rw [baseCross, Category.assoc, ← rightComp]
    refine Eq.trans ?_ (slide F P (l := l) u x k).symm
    exact congrArg (fun r => crossLeg P (fibre F l) u x ((B.map (𝟙 l)).toFunctor.obj y) ≫
      rightLeg P (fibre F l) a x r) e

def baseComp (f : l ⟶ m) (g : m ⟶ n) :
    baseMap F P (f ≫ g) ≅ baseMap F P f ⋙ baseMap F P g := by
  refine assembleIso F P (l := l) (m := n) _ _ (fun a x y =>
    (coneRight P (fibre F n) a x).mapIso
      ((Cat.Hom.toNatIso ((F.obj ⟨op a.as⟩).mapComp f g)).app y)) ?_ ?_ ?_
  · intro a x x' k y
    exact ((coneLeft P (fibre F n) a k).naturality
      (((F.obj ⟨op a.as⟩).mapComp f g).hom.toNatTrans.app y)).symm
  · intro a x y z k
    exact (CategoryTheory.Functor.map_comp (coneRight P (fibre F n) a x) _ _).symm.trans
      ((congrArg (coneRight P (fibre F n) a x).map
        (((F.obj ⟨op a.as⟩).mapComp f g).hom.toNatTrans.naturality k)).trans
        ((coneRight P (fibre F n) a x).map_comp _ _))
  · intro a b u x y
    let A := F.obj ⟨op a.as⟩
    let B := F.obj ⟨op b.as⟩
    let D := F.map (homOp u)
    let k := (B.mapComp f g).hom.toNatTrans.app y
    let t := (A.mapComp f g).hom.toNatTrans.app ((D.app l).toFunctor.obj y)
    let v := (D.naturality (f ≫ g)).hom.toNatTrans.app y
    let p := (D.naturality g).hom.toNatTrans.app ((B.map f).toFunctor.obj y)
    let q := (A.map g).toFunctor.map ((D.naturality f).hom.toNatTrans.app y)
    have e := congrArg (fun r => r.toNatTrans.app y) (D.naturality_comp f g)
    change v ≫ t = (D.app n).toFunctor.map k ≫ 𝟙 _ ≫ p ≫ 𝟙 _ ≫ q ≫ 𝟙 _ at e
    simp only [Category.id_comp, Category.comp_id] at e
    change (baseMap F P (f ≫ g)).map (crossLeg P (fibre F l) u x y) ≫ rightLeg P (fibre F n) a x t =
      rightLeg P (fibre F n) b ((P.map u).toFunctor.obj x) k ≫
        (baseMap F P g).map ((baseMap F P f).map (crossLeg P (fibre F l) u x y))
    rw [baseCross, baseCross, (baseMap F P g).map_comp, baseCross, baseRight,
      Category.assoc, ← rightComp, ← Category.assoc (rightLeg P (fibre F n) b _ k),
      ← Category.assoc (rightLeg P (fibre F n) b _ k)]
    erw [slide F P (l := n) u x k, Category.assoc, Category.assoc,
      ← rightComp F P n a x p q, ← rightComp F P n a x ((D.app n).toFunctor.map k) (p ≫ q)]
    exact congrArg (fun r => crossLeg P (fibre F n) u x ((B.map (f ≫ g)).toFunctor.obj y) ≫
      rightLeg P (fibre F n) a x r) e

theorem cellIdAt (f : l ⟶ m) (a : LocallyDiscrete I) (x : P.obj a)
    (y : (fibre F l).obj ⟨op a.as⟩) :
    rightLeg P (fibre F m) a x (((F.obj ⟨op a.as⟩).map₂ (𝟙 f)).toNatTrans.app y) =
      𝟙 ((baseMap F P f).obj (pt P (fibre F l) a x y)) := by
  rw [(F.obj ⟨op a.as⟩).map₂_id]
  exact rightId F P m a x (((F.obj ⟨op a.as⟩).map f).toFunctor.obj y)

def baseCell {f g : l ⟶ m} (e : f ⟶ g) : baseMap F P f ⟶ baseMap F P g := by
  refine tensorNatural P (fibre F l) _ _ (fun a x y =>
    rightLeg P (fibre F m) a x (((F.obj ⟨op a.as⟩).map₂ e).toNatTrans.app y)) ?_ ?_ ?_
  all_goals
    obtain rfl := LocallyDiscrete.eq_of_hom e
    rw [show e = 𝟙 f from Subsingleton.elim _ _]
    intros
    simp only [cellIdAt, Category.id_comp, Category.comp_id]

def vertex : Pseudofunctor (LocallyDiscrete L) Cat.{u,u} where
  obj i := tensor P (fibre F i)
  map f := (baseMap F P f).toCatHom
  map₂ e := (baseCell F P e).toCatHom₂
  mapId i := Cat.Hom.isoMk (baseId F P i)
  mapComp f g := Cat.Hom.isoMk (baseComp F P f g)
  map₂_id {l m} f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let q : Point P (fibre F l) := s
    let A := F.obj ⟨op q.a.as⟩
    let y := q.y
    have d := congrArg (fun z => z.toNatTrans.app y) (A.map₂_id f)
    change (A.map₂ (𝟙 f)).toNatTrans.app y =
      𝟙 ((A.map f).toFunctor.obj y) at d
    change rightLeg P (fibre F m) q.a q.x ((A.map₂ (𝟙 f)).toNatTrans.app y) =
      𝟙 _
    rw [d, rightId]
  map₂_comp {l m f g h} e t := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let q : Point P (fibre F l) := s
    let A := F.obj ⟨op q.a.as⟩
    let y := q.y
    have d := congrArg (fun z => z.toNatTrans.app y) (A.map₂_comp e t)
    change (A.map₂ (e ≫ t)).toNatTrans.app y =
      (A.map₂ e).toNatTrans.app y ≫ (A.map₂ t).toNatTrans.app y at d
    change rightLeg P (fibre F m) q.a q.x ((A.map₂ (e ≫ t)).toNatTrans.app y) =
      rightLeg P (fibre F m) q.a q.x ((A.map₂ e).toNatTrans.app y) ≫
        rightLeg P (fibre F m) q.a q.x ((A.map₂ t).toNatTrans.app y)
    rw [d, rightComp]
  map₂_whisker_left {l m n} f {g h} e := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let q : Point P (fibre F l) := s
    let A := F.obj ⟨op q.a.as⟩
    let y := q.y
    have d := congrArg (fun z => z.toNatTrans.app y) (A.map₂_whisker_left f e)
    change (A.map₂ (f ◁ e)).toNatTrans.app y =
      (A.mapComp f g).hom.toNatTrans.app y ≫ (A.map₂ e).toNatTrans.app ((A.map f).toFunctor.obj y) ≫ (A.mapComp f h).inv.toNatTrans.app y at d
    change rightLeg P (fibre F n) q.a q.x ((A.map₂ (f ◁ e)).toNatTrans.app y) =
      rightLeg P (fibre F n) q.a q.x ((A.mapComp f g).hom.toNatTrans.app y) ≫
        rightLeg P (fibre F n) q.a q.x ((A.map₂ e).toNatTrans.app ((A.map f).toFunctor.obj y)) ≫
        rightLeg P (fibre F n) q.a q.x ((A.mapComp f h).inv.toNatTrans.app y)
    rw [d, rightComp]
    erw [rightComp F P n q.a q.x]
  map₂_whisker_right {l m n f g} e h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let q : Point P (fibre F l) := s
    let A := F.obj ⟨op q.a.as⟩
    let y := q.y
    have d := congrArg (fun z => z.toNatTrans.app y) (A.map₂_whisker_right e h)
    change (A.map₂ (e ▷ h)).toNatTrans.app y =
      (A.mapComp f h).hom.toNatTrans.app y ≫ (A.map h).toFunctor.map ((A.map₂ e).toNatTrans.app y) ≫ (A.mapComp g h).inv.toNatTrans.app y at d
    change rightLeg P (fibre F n) q.a q.x ((A.map₂ (e ▷ h)).toNatTrans.app y) =
      rightLeg P (fibre F n) q.a q.x ((A.mapComp f h).hom.toNatTrans.app y) ≫
        rightLeg P (fibre F n) q.a q.x ((A.map h).toFunctor.map ((A.map₂ e).toNatTrans.app y)) ≫
        rightLeg P (fibre F n) q.a q.x ((A.mapComp g h).inv.toNatTrans.app y)
    rw [d, rightComp]
    erw [rightComp F P n q.a q.x]
  map₂_associator {l m n o} f g h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let q : Point P (fibre F l) := s
    let A := F.obj ⟨op q.a.as⟩
    let y := q.y
    have d := congrArg (fun z => z.toNatTrans.app y) (A.map₂_associator f g h)
    change (A.map₂ ((α_ f g h).hom)).toNatTrans.app y =
      (A.mapComp (f ≫ g) h).hom.toNatTrans.app y ≫ (A.map h).toFunctor.map ((A.mapComp f g).hom.toNatTrans.app y) ≫ 𝟙 _ ≫ (A.mapComp g h).inv.toNatTrans.app ((A.map f).toFunctor.obj y) ≫ (A.mapComp f (g ≫ h)).inv.toNatTrans.app y at d
    change rightLeg P (fibre F o) q.a q.x ((A.map₂ ((α_ f g h).hom)).toNatTrans.app y) =
      rightLeg P (fibre F o) q.a q.x ((A.mapComp (f ≫ g) h).hom.toNatTrans.app y) ≫
        rightLeg P (fibre F o) q.a q.x ((A.map h).toFunctor.map ((A.mapComp f g).hom.toNatTrans.app y)) ≫
        𝟙 _ ≫
        rightLeg P (fibre F o) q.a q.x ((A.mapComp g h).inv.toNatTrans.app ((A.map f).toFunctor.obj y)) ≫
        rightLeg P (fibre F o) q.a q.x ((A.mapComp f (g ≫ h)).inv.toNatTrans.app y)
    rw [d, rightComp]
    erw [rightComp F P o q.a q.x, rightComp F P o q.a q.x, rightComp F P o q.a q.x, rightId F P o q.a q.x]
  map₂_left_unitor {l m} f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let q : Point P (fibre F l) := s
    let A := F.obj ⟨op q.a.as⟩
    let y := q.y
    have d := congrArg (fun z => z.toNatTrans.app y) (A.map₂_left_unitor f)
    change (A.map₂ ((λ_ f).hom)).toNatTrans.app y =
      (A.mapComp (𝟙 l) f).hom.toNatTrans.app y ≫ (A.map f).toFunctor.map ((A.mapId l).hom.toNatTrans.app y) ≫ 𝟙 _ at d
    change rightLeg P (fibre F m) q.a q.x ((A.map₂ ((λ_ f).hom)).toNatTrans.app y) =
      rightLeg P (fibre F m) q.a q.x ((A.mapComp (𝟙 l) f).hom.toNatTrans.app y) ≫
        rightLeg P (fibre F m) q.a q.x ((A.map f).toFunctor.map ((A.mapId l).hom.toNatTrans.app y)) ≫
        𝟙 _
    rw [d, rightComp]
    erw [rightComp F P m q.a q.x, rightId F P m q.a q.x]
  map₂_right_unitor {l m} f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let q : Point P (fibre F l) := s
    let A := F.obj ⟨op q.a.as⟩
    let y := q.y
    have d := congrArg (fun z => z.toNatTrans.app y) (A.map₂_right_unitor f)
    change (A.map₂ ((ρ_ f).hom)).toNatTrans.app y =
      (A.mapComp f (𝟙 m)).hom.toNatTrans.app y ≫ (A.mapId m).hom.toNatTrans.app ((A.map f).toFunctor.obj y) ≫ 𝟙 _ at d
    change rightLeg P (fibre F m) q.a q.x ((A.map₂ ((ρ_ f).hom)).toNatTrans.app y) =
      rightLeg P (fibre F m) q.a q.x ((A.mapComp f (𝟙 m)).hom.toNatTrans.app y) ≫
        rightLeg P (fibre F m) q.a q.x ((A.mapId m).hom.toNatTrans.app ((A.map f).toFunctor.obj y)) ≫
        𝟙 _
    rw [d, rightComp]
    erw [rightComp F P m q.a q.x, rightId F P m q.a q.x]

def injection (a : LocallyDiscrete I) (x : P.obj a) : F.obj ⟨op a.as⟩ ⟶ vertex F P where
  app i := (coneRight P (fibre F i) a x).toCatHom
  naturality _ := Iso.refl _
  naturality_naturality {i j f g} e := by
    obtain rfl := LocallyDiscrete.eq_of_hom e
    rw [show e = 𝟙 f from Subsingleton.elim _ _, (vertex F P).map₂_id, (F.obj ⟨op a.as⟩).map₂_id]
    simp
  naturality_id i := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let k := rightLeg P (fibre F i) a x (((F.obj ⟨op a.as⟩).mapId i).hom.toNatTrans.app y)
    change 𝟙 _ ≫ k = k ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
  naturality_comp {i j k} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let A := F.obj ⟨op a.as⟩
    let t := rightLeg P (fibre F k) a x ((A.mapComp f g).hom.toNatTrans.app y)
    change 𝟙 _ ≫ t = t ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫
      (baseMap F P g).map (𝟙 (pt P (fibre F j) a x ((A.map f).toFunctor.obj y))) ≫ 𝟙 _
    simp only [CategoryTheory.Functor.map_id, Category.id_comp, Category.comp_id]
    exact (Category.comp_id t).symm

def injectCell (a : LocallyDiscrete I) {x z : P.obj a} (k : x ⟶ z) :
    injection F P a x ⟶ injection F P a z where
  as := {
    app i := (coneLeft P (fibre F i) a k).toCatHom₂
    naturality {i j} f := by
      apply Cat.Hom₂.ext
      apply NatTrans.ext
      funext y
      let t := leftLeg P (fibre F j) a k (((F.obj ⟨op a.as⟩).map f).toFunctor.obj y)
      change t ≫ 𝟙 _ = 𝟙 _ ≫ t
      rw [Category.comp_id, Category.id_comp] }

def injections (a : LocallyDiscrete I) : P.obj a ⥤ (F.obj ⟨op a.as⟩ ⟶ vertex F P) where
  obj := injection F P a
  map k := injectCell F P a k
  map_id x := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    exact (coneFibre P (fibre F i) a).map_id x
  map_comp k t := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    exact (coneFibre P (fibre F i) a).map_comp k t

def balance {a b : LocallyDiscrete I} (u : a ⟶ b) (x : P.obj a) :
    injection F P b ((P.map u).toFunctor.obj x) ≅
      F.map (homOp u) ≫ injection F P a x := by
  refine Pseudofunctor.StrongTrans.isoMk
    (fun i => Cat.Hom.isoMk (coneCrossRight P (fibre F i) u x)) ?_
  intro i j f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  let v := ((F.map (homOp u)).naturality f).hom.toNatTrans.app y
  let t := crossLeg P (fibre F j) u x (((F.obj ⟨op b.as⟩).map f).toFunctor.obj y)
  change t ≫ (𝟙 _ ≫ rightLeg P (fibre F j) a x v ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) =
    𝟙 _ ≫ (baseMap F P f).map (crossLeg P (fibre F i) u x y)
  simp only [Category.id_comp, Category.comp_id]
  exact (baseCross F P f u x y).symm

def balanceIso {a b : LocallyDiscrete I} (u : a ⟶ b) :
    (P.map u).toFunctor ⋙ injections F P b ≅
      injections F P a ⋙ Bicategory.precomp (vertex F P) (F.map (homOp u)) := by
  refine NatIso.ofComponents (balance F P u) ?_
  intro x z k
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro i
  apply Cat.Hom₂.ext
  exact (coneCrossLeft P (fibre F i) u).hom.naturality k

def assembledCone : P ⟶ legs F (vertex F P) where
  app a := (injections F P a).toCatHom
  naturality u := Cat.Hom.isoMk (balanceIso F P u)
  naturality_naturality {a b u v} e := by
    obtain rfl := LocallyDiscrete.eq_of_hom e
    rw [show e = 𝟙 u from Subsingleton.elim _ _, P.map₂_id, (legs F (vertex F P)).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let t := ((F.mapId ⟨op a.as⟩).hom.as.app i).toNatTrans.app y
    change crossLeg P (fibre F i) (𝟙 a) x y ≫ (rightLeg P (fibre F i) a x t ≫ 𝟙 _) =
      leftLeg P (fibre F i) a ((P.mapId a).hom.toNatTrans.app x) y ≫ 𝟙 _ ≫ 𝟙 _
    have e := tensor_unit P (fibre F i) a x y
    change crossLeg P (fibre F i) (𝟙 a) x y ≫ rightLeg P (fibre F i) a x (t ≫ 𝟙 _) =
      leftLeg P (fibre F i) a ((P.mapId a).hom.toNatTrans.app x) y at e
    simp only [Category.comp_id] at e ⊢
    exact e
  naturality_comp {a b c} u v := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let t := ((F.mapComp (homOp v) (homOp u)).hom.as.app i).toNatTrans.app y
    let r := crossLeg P (fibre F i) v ((P.map u).toFunctor.obj x) y
    let s := crossLeg P (fibre F i) u x (((F.map (homOp v)).app i).toFunctor.obj y)
    let k := leftLeg P (fibre F i) c ((P.mapComp u v).hom.toNatTrans.app x) y
    change crossLeg P (fibre F i) (u ≫ v) x y ≫ (rightLeg P (fibre F i) a x t ≫ 𝟙 _) =
      k ≫ 𝟙 _ ≫ r ≫ 𝟙 _ ≫ s ≫ 𝟙 _
    have e := tensor_compositor P (fibre F i) u v x y
    change crossLeg P (fibre F i) (u ≫ v) x y ≫ rightLeg P (fibre F i) a x (t ≫ 𝟙 _) =
      k ≫ r ≫ s at e
    simp only [Category.id_comp, Category.comp_id] at e ⊢
    exact e

def evaluatedCone (i : LocallyDiscrete L) :
    assembledCone F P ≫ testLegs F (vertex F P) (atPoint i) ≅ universalCone P (fibre F i) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun a => Iso.refl (coneApp P (fibre F i) a)) ?_
  intro a b u
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let t := crossLeg P (fibre F i) u x y
  let z : (fibre F i).obj ⟨op a.as⟩ := ((F.map (homOp u)).app i).toFunctor.obj y
  change 𝟙 _ ≫ t = (𝟙 _ ≫ t ≫ 𝟙 _ ≫
    (𝟙 _ ≫ rightLeg P (fibre F i) a x (𝟙 z ≫ 𝟙 _)) ≫ 𝟙 _) ≫ 𝟙 _
  simp only [Category.id_comp, Category.comp_id]
  rw [rightId F P i a x z]
  exact (Category.comp_id t).symm

def pointUnit (i : LocallyDiscrete L) :
    pointComparison F (vertex F P) (assembledCone F P) i ≅ 𝟭 (tensor P (fibre F i)) :=
  (realizeFunctor P (fibre F i) (tensor P (fibre F i))).mapIso
    (evaluatedCone F P i ≪≫ (conePostUnit P (fibre F i) (universalCone P (fibre F i))).symm) ≪≫
    (weightUnitAt P (fibre F i) (tensor P (fibre F i)) (𝟭 _)).symm

theorem pointUniversal (i : LocallyDiscrete L) :
    (pointComparison F (vertex F P) (assembledCone F P) i).IsEquivalence :=
  (CategoryTheory.Functor.isEquivalence_iff_of_iso (pointUnit F P i)).mpr
    (CategoryTheory.Equivalence.refl : CategoryTheory.Equivalence (tensor P (fibre F i))
      (tensor P (fibre F i))).isEquivalence_functor

section Descent
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (J : Pseudofunctor (LocallyDiscrete Iᵒᵖ)
    (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A))

def stackVertex (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
    (hn : ∀ x, Nonempty (A.Index x)) :
    DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A :=
  ⟨vertex (J.comp (completion2Forget (W := W) A).toPseudofunctor) P,
    isStackOfGroupoid A hi hn _⟩

open Kuu.F112.Physical
theorem physicalAssembly {M : Type} [Category.{0} M]
    (Q : Pseudofunctor (LocallyDiscrete M) Cat.{0,0})
    (D : Pseudofunctor (LocallyDiscrete Mᵒᵖ)
      (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)) :
    let K := D.comp (completion2Forget (W := physicalMarks) localizedFaceAtlas).toPseudofunctor
    ∃ (B : DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)
      (a : Q ⟶ legs K (higherStackObjectVal (W := physicalMarks) localizedFaceAtlas B)),
      ∀ i, (pointComparison K (higherStackObjectVal (W := physicalMarks) localizedFaceAtlas B) a i).IsEquivalence := by
  intro K
  exact ⟨stackVertex Q physicalMarks localizedFaceAtlas D physicalIso physicalNonempty,
    assembledCone K Q, pointUniversal K Q⟩
end Descent
end
#print axioms fibre
#print axioms pullTarget
#print axioms baseMap
#print axioms baseRight
#print axioms baseCross
#print axioms rightId
#print axioms rightComp
#print axioms slide
#print axioms assembleIso
#print axioms baseId
#print axioms baseComp
#print axioms cellIdAt
#print axioms baseCell
#print axioms vertex
#print axioms injection
#print axioms injectCell
#print axioms injections
#print axioms balance
#print axioms balanceIso
#print axioms assembledCone
#print axioms evaluatedCone
#print axioms pointUnit
#print axioms pointUniversal
#print axioms stackVertex
#print axioms physicalAssembly
end KUOS.Architecture.DependentOriginationEtaV16
