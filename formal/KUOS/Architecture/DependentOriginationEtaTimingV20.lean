import KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV18
open KUOS.Architecture.DependentOriginationEtaV17
open KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV15

/-! Transport of actual weighted comparisons along adjoint equivalences.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaTimingV20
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
set_option maxHeartbeats 12000000
noncomputable section

universe u w
variable {C I : Type u} [Category.{u} C] [Category.{u} I]
  (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (J : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A))
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{u,u})
  (V : Pseudofunctor (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A) Cat.{u,u})
  (B : DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A)
  (e : stackExtension W A G ⟶ V)
  (Z : Cat.{u,u})
def wrap (X Y : DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A) :
    (higherStackObjectVal (W := W) A X ⟶ higherStackObjectVal (W := W) A Y) ⥤ (X ⟶ Y) where
  obj p := completion2MkHom (W := W) A p
  map m := ⟨m⟩
  map_id _ := rfl
  map_comp _ _ := rfl

def actualLegs : legs (J.comp (completion2Forget (W := W) A).toPseudofunctor) (higherStackObjectVal (W := W) A B) ⟶ homDiagram (J.comp V) (V.obj B) where
  app a := (wrap W A (J.obj ⟨op a.as⟩) B ⋙
    legAction J (J.comp V) V (𝟙 _) B ⟨op a.as⟩).toCatHom
  naturality {a c} f := Cat.Hom.isoMk
    (CategoryTheory.Functor.isoWhiskerLeft (wrap W A (J.obj ⟨op a.as⟩) B)
      (legSquare J (J.comp V) V (𝟙 _) B (homOp f)))
  naturality_naturality {a c f g} τ := by
    obtain rfl := LocallyDiscrete.eq_of_hom τ
    rw [show τ = 𝟙 f from Subsingleton.elim _ _, (legs (J.comp (completion2Forget (W := W) A).toPseudofunctor) (higherStackObjectVal (W := W) A B)).map₂_id,
      (homDiagram (J.comp V) (V.obj B)).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    apply NatTrans.ext
    funext y
    let Y := J
    let U := J.comp V
    let b := 𝟙 U
    let i := LocallyDiscrete.mk (op a.as)
    let q : Y.obj i ⟶ B := (wrap W A (Y.obj i) B).obj p
    let t : U.obj ⟨op a.as⟩ := y
    have e := legConeUnit Y (J.comp V) V (𝟙 _) B i q t
    have h : ((Y.mapId i).hom ≫ 𝟙 _) = (Y.mapId i).hom := Category.comp_id _
    change (legChange Y (J.comp V) V (𝟙 _) B (𝟙 i) q).hom.app t ≫
        (V.map q).toFunctor.map ((b.app i).toFunctor.map
          ((U.mapId ⟨op a.as⟩).hom.toNatTrans.app t)) =
      (V.map₂ (((Y.mapId i).hom ≫ 𝟙 _) ▷ q ≫ (λ_ q).hom)).toNatTrans.app ((b.app i).toFunctor.obj t) ≫
        𝟙 _ ≫ 𝟙 _
    rw [h]
    simp only [Category.comp_id]
    exact e
  naturality_comp {a c d} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    apply NatTrans.ext
    funext y
    let Y := J
    let U := J.comp V
    let b := 𝟙 U

    let i := LocallyDiscrete.mk (op d.as)
    let k := LocallyDiscrete.mk (op a.as)
    let u := (homOp g)
    let v := (homOp f)
    let q : Y.obj k ⟶ B := (wrap W A (Y.obj k) B).obj p
    let t : U.obj ⟨op d.as⟩ := y
    have e := legConeComp Y (J.comp V) V (𝟙 _) B u v q t
    have h : ((Y.mapComp u v).hom ≫ 𝟙 _) = (Y.mapComp u v).hom := Category.comp_id _
    change (legChange Y U V b B (u ≫ v) q).hom.app t ≫
        (V.map q).toFunctor.map ((b.app k).toFunctor.map
          ((U.mapComp (homOp g) (homOp f)).hom.toNatTrans.app t)) =
      (V.map₂ (((Y.mapComp u v).hom ≫ 𝟙 _) ▷ q ≫ (α_ (Y.map u) (Y.map v) q).hom)).toNatTrans.app
        ((b.app i).toFunctor.obj t) ≫ 𝟙 _ ≫
      (legChange Y U V b B u (Y.map v ≫ q)).hom.app t ≫ 𝟙 _ ≫
        (legChange Y U V b B v q).hom.app ((U.map u).toFunctor.obj t) ≫ 𝟙 _
    rw [h]
    simp only [Category.id_comp, Category.comp_id]
    exact e

def along : J.comp (stackExtension W A G) ⟶ J.comp V :=
  KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61.StrongTransPrecomposition.strongTrans J e

theorem assocUnit (i : LocallyDiscrete Iᵒᵖ) :
    (((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)).mapId i).hom = ((J.comp (stackExtension W A G)).mapId i).hom := by
  let Q := (completion2Forget (W := W) A).toPseudofunctor
  let H := tensorLeft G
  change H.map₂ (Q.map₂ (J.mapId i).hom ≫ (Q.mapId (J.obj i)).hom) ≫
    (H.mapId _).hom = H.map₂ (Q.map₂ (J.mapId i).hom) ≫ H.map₂ (Q.mapId (J.obj i)).hom ≫ (H.mapId _).hom
  rw [H.map₂_comp, Category.assoc]

theorem assocPair {i j k : LocallyDiscrete Iᵒᵖ} (f : i ⟶ j) (g : j ⟶ k) :
    (((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)).mapComp f g).hom = ((J.comp (stackExtension W A G)).mapComp f g).hom := by
  let Q := (completion2Forget (W := W) A).toPseudofunctor
  let H := tensorLeft G
  change H.map₂ (Q.map₂ (J.mapComp f g).hom ≫ (Q.mapComp (J.map f) (J.map g)).hom) ≫
    (H.mapComp _ _).hom = H.map₂ (Q.map₂ (J.mapComp f g).hom) ≫
      H.map₂ (Q.mapComp (J.map f) (J.map g)).hom ≫ (H.mapComp _ _).hom
  rw [H.map₂_comp, Category.assoc]

def sourceChange : homDiagram (J.comp V) Z ⟶ homDiagram ((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)) Z where
  app a := homPre Z (e.app (J.obj ⟨op a.as⟩))
  naturality f := homPreIso Z (e.naturality (J.map (homOp f))).symm
  naturality_naturality {a c f g} τ := by
    obtain rfl := LocallyDiscrete.eq_of_hom τ
    rw [show τ = 𝟙 f from Subsingleton.elim _ _, (homDiagram (J.comp V) Z).map₂_id,
      (homDiagram ((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)) Z).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    apply NatTrans.ext
    funext y
    let i := LocallyDiscrete.mk (op a.as)
    let T : (J.comp V).obj i ⥤ Z := S
    let b := along W A J G V e
    let t : (J.comp (stackExtension W A G)).obj i := y
    have h := legInputUnit J (J.comp (stackExtension W A G)) V b i t
    have d := congrArg (fun m => m.toNatTrans.app t) (assocUnit W A J G i)
    change T.map ((b.naturality (𝟙 i)).inv.toNatTrans.app t) ≫
      T.map ((b.app i).toFunctor.map ((((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)).mapId i).hom.toNatTrans.app t)) =
      T.map (((J.comp V).mapId i).hom.toNatTrans.app ((b.app i).toFunctor.obj t)) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id, ← CategoryTheory.Functor.map_comp]
    exact congrArg T.map ((congrArg (fun m => (b.naturality (𝟙 i)).inv.toNatTrans.app t ≫
      (b.app i).toFunctor.map m) d).trans h)
  naturality_comp {a c d} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    apply NatTrans.ext
    funext y
    let i := LocallyDiscrete.mk (op d.as)
    let k := LocallyDiscrete.mk (op a.as)
    let T : (J.comp V).obj k ⥤ Z := S
    let b := along W A J G V e
    let t : (J.comp (stackExtension W A G)).obj i := y
    let u := homOp g
    let v := homOp f
    have h := legInputComp J (J.comp (stackExtension W A G)) V b u v t
    have z := congrArg (fun m => m.toNatTrans.app t) (assocPair W A J G u v)
    change T.map ((b.naturality (u ≫ v)).inv.toNatTrans.app t) ≫
      T.map ((b.app k).toFunctor.map ((((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)).mapComp u v).hom.toNatTrans.app t)) =
      T.map (((J.comp V).mapComp u v).hom.toNatTrans.app ((b.app i).toFunctor.obj t)) ≫ 𝟙 _ ≫
      T.map ((V.map (J.map v)).toFunctor.map ((b.naturality u).inv.toNatTrans.app t)) ≫ 𝟙 _ ≫
      T.map ((b.naturality v).inv.toNatTrans.app (((J.comp (stackExtension W A G)).map u).toFunctor.obj t)) ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id, ← CategoryTheory.Functor.map_comp]
    exact congrArg T.map ((congrArg (fun m => (b.naturality (u ≫ v)).inv.toNatTrans.app t ≫
      (b.app k).toFunctor.map m) z).trans h)

theorem preEquiv {X Y : Cat.{u,u}} (p : X ⟶ Y) (hp : p.toFunctor.IsEquivalence) :
    (homPre Z p).toFunctor.IsEquivalence := by
  letI := hp
  exact (p.toFunctor.asEquivalence.congrLeft (E := Z)).isEquivalence_inverse

variable (E : Bicategory.Equivalence (stackExtension W A G) V)

def sourceEquivalence : Bicategory.Equivalence (homDiagram (J.comp V) Z) (homDiagram ((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)) Z) :=
  promote (sourceChange W A J G V E.hom Z)
    (fun i => preEquiv Z _ (componentEquivalence E (J.obj ⟨op i.as⟩)))

theorem mixed {X Y : DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A}
    (g : X ⟶ Y) (p : Y ⟶ B) (y : (stackExtension W A G).obj X) :
    (e.naturality (g ≫ p)).hom.toNatTrans.app y ≫
      (V.mapComp g p).hom.toNatTrans.app ((e.app X).toFunctor.obj y) ≫
      (V.map p).toFunctor.map ((e.naturality g).inv.toNatTrans.app y) =
    (e.naturality p).hom.toNatTrans.app (((stackExtension W A G).map g).toFunctor.obj y) := by
  let d := (V.map p).toFunctor.mapIso ((Cat.Hom.toNatIso (e.naturality g)).app y)
  have h := congrArg (fun m => m.toNatTrans.app y) (e.naturality_comp g p)
  change (e.naturality (g ≫ p)).hom.toNatTrans.app y ≫
      (V.mapComp g p).hom.toNatTrans.app ((e.app X).toFunctor.obj y) =
    (e.app B).toFunctor.map (((stackExtension W A G).mapComp g p).hom.toNatTrans.app y) ≫ 𝟙 _ ≫
      (e.naturality p).hom.toNatTrans.app (((stackExtension W A G).map g).toFunctor.obj y) ≫ 𝟙 _ ≫ d.hom ≫ 𝟙 _ at h
  rw [extensionCompAt W A G g p y, CategoryTheory.Functor.map_id] at h
  simp only [Category.comp_id, Category.id_comp] at h
  rw [← Category.assoc, h, Category.assoc]
  exact (congrArg (fun m => (e.naturality p).hom.toNatTrans.app (((stackExtension W A G).map g).toFunctor.obj y) ≫ m)
    d.hom_inv_id).trans (Category.comp_id _)

def fibreSquare (S : V.obj B ⥤ Z) (i : LocallyDiscrete I) :
    ((imageLegs (J.comp (completion2Forget (W := W) A).toPseudofunctor) G (higherStackObjectVal (W := W) A B) ≫ postDiagram ((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)) ((e.app B).toFunctor ⋙ S)).app i) ≅
    (((actualLegs W A J V B ≫ postDiagram (J.comp V) S) ≫ sourceChange W A J G V e Z).app i) := by
  let X := J.obj ⟨op i.as⟩
  refine Cat.Hom.isoMk ?_
  refine NatIso.ofComponents (fun p => CategoryTheory.Functor.isoWhiskerRight
    (Cat.Hom.toNatIso (e.naturality ((wrap W A X B).obj p))) S) ?_
  intro p q m
  apply NatTrans.ext
  funext y
  let n := (wrap W A X B).map m
  let t : (stackExtension W A G).obj X := y
  have h := congrArg (fun v => v.toNatTrans.app t) (e.naturality_naturality n)
  change S.map ((e.app B).toFunctor.map (((stackExtension W A G).map₂ n).toNatTrans.app t)) ≫
    S.map ((e.naturality ((wrap W A X B).obj q)).hom.toNatTrans.app t) =
    S.map ((e.naturality ((wrap W A X B).obj p)).hom.toNatTrans.app t) ≫
      S.map ((V.map₂ n).toNatTrans.app ((e.app X).toFunctor.obj t))
  rw [← S.map_comp, ← S.map_comp]
  exact congrArg S.map h

def legTransport (S : V.obj B ⥤ Z) :
    imageLegs (J.comp (completion2Forget (W := W) A).toPseudofunctor) G (higherStackObjectVal (W := W) A B) ≫ postDiagram ((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)) ((e.app B).toFunctor ⋙ S) ≅
    (actualLegs W A J V B ≫ postDiagram (J.comp V) S) ≫ sourceChange W A J G V e Z := by
  refine Pseudofunctor.StrongTrans.isoMk (fibreSquare W A J G V B e Z S) ?_
  intro a b f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext p
  apply NatTrans.ext
  funext y
  let X := J.obj ⟨op b.as⟩
  let Y := J.obj ⟨op a.as⟩
  let q := (wrap W A Y B).obj p
  let g := J.map (homOp f)
  let t : (stackExtension W A G).obj X := y
  let z := (e.app X).toFunctor.obj t
  let H := ((stackExtension W A G).map q).toFunctor
  let R := (e.app B).toFunctor ⋙ S
  change S.map ((e.naturality (g ≫ q)).hom.toNatTrans.app t) ≫
    𝟙 _ ≫ (𝟙 _ ≫ S.map ((V.mapComp g q).hom.toNatTrans.app z ≫
      (V.map q).toFunctor.map (𝟙 _ ≫ 𝟙 _)) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫ 𝟙 _ ≫
      S.map ((V.map q).toFunctor.map ((e.naturality g).inv.toNatTrans.app t)) ≫ 𝟙 _ =
    (𝟙 _ ≫ R.map (𝟙 _ ≫ H.map (𝟙 _ ≫ 𝟙 _)) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫
      S.map ((e.naturality q).hom.toNatTrans.app (((stackExtension W A G).map g).toFunctor.obj t))
  simp only [Category.comp_id, Category.id_comp, CategoryTheory.Functor.map_id]
  let c := (V.mapComp g q).hom.toNatTrans.app z
  let d := (V.map q).toFunctor.map ((e.naturality g).inv.toNatTrans.app t)
  let k := (e.naturality (g ≫ q)).hom.toNatTrans.app t
  refine Eq.trans (b := S.map k ≫ S.map c ≫ S.map d) ?_ ?_
  · exact congrArg (fun m => S.map k ≫ S.map m ≫ S.map d) (Category.comp_id c)
  · exact (by simpa only [CategoryTheory.Functor.map_comp] using
      congrArg S.map (mixed W A G V B e g q t))

variable (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}) (a : P ⟶ legs (J.comp (completion2Forget (W := W) A).toPseudofunctor) (higherStackObjectVal (W := W) A B))

def transportSquare :
    (homPre Z (e.app B)).toFunctor ⋙ coneComparison P ((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)) (a ≫ imageLegs (J.comp (completion2Forget (W := W) A).toPseudofunctor) G (higherStackObjectVal (W := W) A B)) Z ≅
    coneComparison P (J.comp V) (a ≫ actualLegs W A J V B) Z ⋙
      Bicategory.postcomp P (sourceChange W A J G V e Z) := by
  let T := actualLegs W A J V B
  let D := sourceChange W A J G V e Z
  refine NatIso.ofComponents (fun S =>
    (α_ a (imageLegs (J.comp (completion2Forget (W := W) A).toPseudofunctor) G (higherStackObjectVal (W := W) A B)) (postDiagram ((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)) ((e.app B).toFunctor ⋙ S))) ≪≫
      Bicategory.whiskerLeftIso a (legTransport W A J G V B e Z S) ≪≫
      (α_ a (T ≫ postDiagram (J.comp V) S) D).symm ≪≫
      Bicategory.whiskerRightIso (α_ a T (postDiagram (J.comp V) S)).symm D) ?_
  intro S H m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro i
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let X := J.obj ⟨op i.as⟩
  let p := (wrap W A X B).obj ((a.app i).toFunctor.obj x)
  let k := (e.naturality p).hom.toNatTrans.app y
  change m.app _ ≫ (𝟙 _ ≫ H.map k ≫ 𝟙 _ ≫ 𝟙 _) =
    (𝟙 _ ≫ S.map k ≫ 𝟙 _ ≫ 𝟙 _) ≫ m.app _
  simp only [Category.id_comp, Category.comp_id]
  exact (m.naturality k).symm

include E in
theorem transport_iff :
    (realize (a ≫ imageLegs (J.comp (completion2Forget (W := W) A).toPseudofunctor) G (higherStackObjectVal (W := W) A B))).IsEquivalence ↔
    (realize (a ≫ actualLegs W A J V B)).IsEquivalence := by
  rw [realization_iff, realization_iff]
  apply forall_congr'
  intro D
  let R := (homPre D (E.hom.app B)).toFunctor
  let T := Bicategory.postcomp P (sourceChange W A J G V E.hom D)
  let F := coneComparison P ((J.comp (completion2Forget (W := W) A).toPseudofunctor).comp (tensorLeft G)) (a ≫ imageLegs (J.comp (completion2Forget (W := W) A).toPseudofunctor) G (higherStackObjectVal (W := W) A B)) D
  let H := coneComparison P (J.comp V) (a ≫ actualLegs W A J V B) D
  letI : R.IsEquivalence := preEquiv D _ (componentEquivalence E B)
  letI : T.IsEquivalence := (densityPost P (sourceEquivalence W A J G V D E)).isEquivalence_inverse
  have h : (R ⋙ F).IsEquivalence ↔ (H ⋙ T).IsEquivalence :=
    CategoryTheory.Functor.isEquivalence_iff_of_iso (transportSquare W A J G V B E.hom D P a)
  constructor
  · intro hf
    letI : F.IsEquivalence := hf
    letI := h.mp (by infer_instance)
    exact CategoryTheory.Functor.isEquivalence_of_comp_right H T
  · intro hh
    letI : H.IsEquivalence := hh
    letI := h.mpr (by infer_instance)
    exact CategoryTheory.Functor.isEquivalence_of_comp_left R F

def PreservesAllInternal : Prop :=
  ∀ (I : Type u) [Category.{u} I] (J : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A))
    (B : (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A)) (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u})
    (a : P ⟶ legs (J.comp (completion2Forget (W := W) A).toPseudofunctor)
      (higherStackObjectVal (W := W) A B)),
    InternalUniversal W A J B a →
    (realize (a ≫ actualLegs W A J V B)).IsEquivalence

include E in
theorem allTransport : AllInternal W A G ↔ PreservesAllInternal W A V := by
  constructor
  · intro h I _ J B P a ha
    exact (transport_iff W A J G V B E P a).mp (h I J B P a ha)
  · intro h I _ J B P a ha
    exact (transport_iff W A J G V B E P a).mpr (h I J B P a ha)

variable (h : RepresentablesDescend W A)

include E in
theorem densityTransport : PreservesAllInternal W A V ↔ AllDensity W A h G :=
  (allTransport W A G V E).symm.trans (allInternal_iff_density W A h G)

theorem presentationTransport
    (γ : (stackYoneda W A h).comp (stackExtension W A G) ⟶ (stackYoneda W A h).comp V)
    (hp : PreservesPresentation W A h G V γ) (hd : AllDensity W A h G) :
    PreservesAllInternal W A V := by
  obtain ⟨D, _⟩ := (densityPromotion_iff W A h G V γ).mpr hp
  exact (densityTransport W A G V D h).mpr hd

include E in
theorem groupoidTransport (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
    (hn : ∀ x, Nonempty (A.Index x)) : PreservesAllInternal W A V :=
  (allTransport W A G V E).mp (groupoidAll W A G hi hn)

section Physical
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56

theorem physicalTransport (H : PhysicalDiagram)
    (R : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0}
      (W := physicalMarks) localizedFaceAtlas) Cat.{0,0})
    (D : Bicategory.Equivalence (stackExtension physicalMarks localizedFaceAtlas H) R) :
    PreservesAllInternal physicalMarks localizedFaceAtlas R :=
  (allTransport physicalMarks localizedFaceAtlas H R D).mp (physicalAll H)

variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)

theorem physicalPresentation
    (R : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0}
      (W := physicalMarks) localizedFaceAtlas) Cat.{0,0}) :
    let H := (undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S D k).lift
    let h := groupoidDescent physicalMarks localizedFaceAtlas physicalIso physicalNonempty
    (∃ δ : (stackYoneda physicalMarks localizedFaceAtlas h).comp
        (stackExtension physicalMarks localizedFaceAtlas H) ⟶
        (stackYoneda physicalMarks localizedFaceAtlas h).comp R,
        PreservesPresentation physicalMarks localizedFaceAtlas h H R δ) →
      PreservesAllInternal physicalMarks localizedFaceAtlas R := by
  intro H h hp
  obtain ⟨d⟩ := (physicalExtensionImage S D k R).mpr hp
  exact physicalTransport H R d

end Physical
end
#print axioms wrap
#print axioms actualLegs
#print axioms along
#print axioms assocUnit
#print axioms assocPair
#print axioms sourceChange
#print axioms preEquiv
#print axioms sourceEquivalence
#print axioms mixed
#print axioms fibreSquare
#print axioms legTransport
#print axioms transportSquare
#print axioms transport_iff
#print axioms PreservesAllInternal
#print axioms allTransport
#print axioms densityTransport
#print axioms presentationTransport
#print axioms groupoidTransport
#print axioms physicalTransport
#print axioms physicalPresentation
end KUOS.Architecture.DependentOriginationEtaTimingV20
