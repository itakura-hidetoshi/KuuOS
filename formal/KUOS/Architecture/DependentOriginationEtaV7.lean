import KUOS.Architecture.DependentOriginationEtaV6
import KUOS.Architecture.DependentOriginationEtaV5

/-!
# Lifting modifications from representables through the weighted extension
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

Transport each prescribed component to a leg of the nerve. The tensor
generators and co-Yoneda determine a transformation on each entire value.
The density comparison then gives all components, and joint detection
proves the modification law. Only the structural comparisons are inverted.
-/
namespace KUOS.Architecture.DependentOriginationEtaV7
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
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

section LegTransport
universe uLegB vLegB wLegB uLegD vLegD wLegD uLegT
variable {B : Type uLegB} [Bicategory.{wLegB,vLegB} B]
  {D : Type uLegD} [Bicategory.{wLegD,vLegD} D]
  (K : Pseudofunctor B D) {U V : Pseudofunctor D Cat.{uLegT,uLegT}}
  {α β : U ⟶ V}

/-- Transport a modification square along a composable pair. The second
leg and the composite each carry a prescribed two-cell; no component at
the final object is assumed to have been constructed yet. -/
theorem transportedPre {X Y Z : D} (p : X ⟶ Y) (q : Y ⟶ Z)
    (a : α.app X ⟶ β.app X) (b : α.app Y ⟶ β.app Y)
    (u : U.map q ≫ α.app Z ⟶ U.map q ≫ β.app Z)
    (v : U.map (p ≫ q) ≫ α.app Z ⟶ U.map (p ≫ q) ≫ β.app Z)
    (hp : U.map p ◁ b ≫ (β.naturality p).hom = (α.naturality p).hom ≫ a ▷ V.map p)
    (hq : u ≫ (β.naturality q).hom = (α.naturality q).hom ≫ b ▷ V.map q)
    (hc : v ≫ (β.naturality (p ≫ q)).hom = (α.naturality (p ≫ q)).hom ≫ a ▷ V.map (p ≫ q)) :
    (U.mapComp p q).hom ▷ α.app Z ≫ (α_ (U.map p) (U.map q) (α.app Z)).hom ≫ U.map p ◁ u =
      v ≫ (U.mapComp p q).hom ▷ β.app Z ≫ (α_ (U.map p) (U.map q) (β.app Z)).hom := by
  apply (cancel_mono (U.map p ◁ (β.naturality q).hom)).mp
  apply (cancel_mono (α_ (U.map p) (β.app Y) (V.map q)).inv).mp
  apply (cancel_mono ((β.naturality p).hom ▷ V.map q)).mp
  apply (cancel_mono (α_ (β.app X) (V.map p) (V.map q)).hom).mp
  simp only [Category.assoc]
  conv_rhs =>
    rw [← β.naturality_comp p q, ← Category.assoc, hc, Category.assoc,
      ← Bicategory.whisker_exchange a (V.mapComp p q).hom, ← Category.assoc,
      α.naturality_comp p q]
  conv_lhs =>
    rw [← Bicategory.whiskerLeft_comp_assoc (U.map p) u (β.naturality q).hom,
      hq, Bicategory.whiskerLeft_comp_assoc,
      Bicategory.associator_inv_naturality_middle_assoc,
      ← Bicategory.comp_whiskerRight_assoc (U.map p ◁ b) (β.naturality p).hom,
      hp, Bicategory.comp_whiskerRight_assoc, Bicategory.associator_naturality_left]
  simp only [Category.assoc]

variable (m : (probeRestriction K U V).obj α ⟶ (probeRestriction K U V).obj β)
  {b b' : B} {X : D}

/-- The value forced by a restricted modification on a leg. -/
def legValue (p : K.obj b ⟶ X) : U.map p ≫ α.app X ⟶ U.map p ≫ β.app X :=
  (α.naturality p).hom ≫ m.as.app b ▷ V.map p ≫ (β.naturality p).inv

theorem legValue_square (p : K.obj b ⟶ X) :
    legValue K (α := α) (β := β) m p ≫ (β.naturality p).hom =
      (α.naturality p).hom ≫ m.as.app b ▷ V.map p := by
  unfold legValue
  rw [Category.assoc, Category.assoc, Iso.inv_hom_id, Category.comp_id]

/-- Naturality in the entire leg category, including noninvertible cells. -/
theorem legValue_cell {p q : K.obj b ⟶ X} (τ : p ⟶ q) (y : U.obj (K.obj b)) :
    (α.app X).toFunctor.map ((U.map₂ τ).toNatTrans.app y) ≫
      (legValue K (α := α) (β := β) m q).toNatTrans.app y =
    (legValue K (α := α) (β := β) m p).toNatTrans.app y ≫
      (β.app X).toFunctor.map ((U.map₂ τ).toNatTrans.app y) := by
  have hx : α.app (K.obj b) ◁ V.map₂ τ ≫ m.as.app b ▷ V.map q =
      m.as.app b ▷ V.map p ≫ β.app (K.obj b) ◁ V.map₂ τ :=
    Bicategory.whisker_exchange (show α.app (K.obj b) ⟶ β.app (K.obj b) from m.as.app b) (V.map₂ τ)
  have e : U.map₂ τ ▷ α.app X ≫ legValue K (α := α) (β := β) m q =
      legValue K (α := α) (β := β) m p ≫ U.map₂ τ ▷ β.app X := by
    apply (cancel_mono (β.naturality q).hom).mp
    rw [Category.assoc, Category.assoc, legValue_square K (α := α) (β := β) m q,
      β.naturality_naturality τ, ← Category.assoc (legValue K (α := α) (β := β) m p),
      legValue_square K (α := α) (β := β) m p, Category.assoc,
      ← hx, α.naturality_naturality_assoc τ]
  exact congrArg (fun t : U.map p ≫ α.app X ⟶ U.map q ≫ β.app X => t.toNatTrans.app y) e

/-- Change of probe transports the value along the pseudofunctor compositor. -/
theorem legValue_pre (u : b' ⟶ b) (p : K.obj b ⟶ X) (y : U.obj (K.obj b')) :
    (α.app X).toFunctor.map ((U.mapComp (K.map u) p).hom.toNatTrans.app y) ≫
      (legValue K (α := α) (β := β) m p).toNatTrans.app ((U.map (K.map u)).toFunctor.obj y) =
    (legValue K (α := α) (β := β) m (K.map u ≫ p)).toNatTrans.app y ≫
      (β.app X).toFunctor.map ((U.mapComp (K.map u) p).hom.toNatTrans.app y) := by
  have h := transportedPre (α := α) (β := β) (K.map u) p
    (m.as.app b') (m.as.app b)
    (legValue K (α := α) (β := β) m p) (legValue K (α := α) (β := β) m (K.map u ≫ p))
    (m.as.naturality u) (legValue_square K (α := α) (β := β) m p)
    (legValue_square K (α := α) (β := β) m (K.map u ≫ p))
  have e := congrArg (fun t => t.toNatTrans.app y) h
  change (α.app X).toFunctor.map ((U.mapComp (K.map u) p).hom.toNatTrans.app y) ≫ 𝟙 _ ≫
      (legValue K (α := α) (β := β) m p).toNatTrans.app ((U.map (K.map u)).toFunctor.obj y) =
    (legValue K (α := α) (β := β) m (K.map u ≫ p)).toNatTrans.app y ≫
      (β.app X).toFunctor.map ((U.mapComp (K.map u) p).hom.toNatTrans.app y) ≫ 𝟙 _ at e
  simp only [Category.id_comp, Category.comp_id] at e
  exact e

end LegTransport

section LegPasting
universe uLeg vLeg wLeg tLeg
variable {D : Type uLeg} [Bicategory.{wLeg,vLeg} D]
  {U V : Pseudofunctor D Cat.{tLeg,tLeg}} {α β : U ⟶ V}
  {X Y Z : D}

/-- A square at an identity forces the proposed component to agree
with the given one. Only the unit constraints are cancelled. -/
theorem legUnit (a b : α.app X ⟶ β.app X)
    (h : U.map (𝟙 X) ◁ b ≫ (β.naturality (𝟙 X)).hom =
      (α.naturality (𝟙 X)).hom ≫ a ▷ V.map (𝟙 X)) : b = a := by
  have t : (U.map (𝟙 X) ◁ b ≫ (β.naturality (𝟙 X)).hom) ≫ β.app X ◁ (V.mapId X).hom =
      ((α.naturality (𝟙 X)).hom ≫ a ▷ V.map (𝟙 X)) ≫ β.app X ◁ (V.mapId X).hom := by
    rw [h]
  rw [Category.assoc, β.naturality_id X, Category.assoc (α.naturality (𝟙 X)).hom,
    ← Bicategory.whisker_exchange a (V.mapId X).hom,
    ← Category.assoc (α.naturality (𝟙 X)).hom, α.naturality_id X,
    Bicategory.whisker_exchange_assoc (U.mapId X).hom b,
    Bicategory.leftUnitor_naturality_assoc b] at t
  simp only [Category.assoc] at t
  rw [← Bicategory.rightUnitor_inv_naturality a,
    cancel_epi ((U.mapId X).hom ▷ α.app X),
    cancel_epi (λ_ (α.app X)).hom, cancel_mono (ρ_ (β.app X)).inv] at t
  exact t

/-- A modification square on a leg and one on its composite determine
the square on the second arrow after precomposition by that leg.
None of the proposed components needs to be invertible. -/
theorem cancelLeg (p : X ⟶ Y) (f : Y ⟶ Z)
    (a : α.app X ⟶ β.app X) (b : α.app Y ⟶ β.app Y) (c : α.app Z ⟶ β.app Z)
    (hp : U.map p ◁ b ≫ (β.naturality p).hom =
      (α.naturality p).hom ≫ a ▷ V.map p)
    (hpf : U.map (p ≫ f) ◁ c ≫ (β.naturality (p ≫ f)).hom =
      (α.naturality (p ≫ f)).hom ≫ a ▷ V.map (p ≫ f)) :
    U.map p ◁ (U.map f ◁ c ≫ (β.naturality f).hom) =
      U.map p ◁ ((α.naturality f).hom ≫ b ▷ V.map f) := by
  let u := (α.naturality f).hom ≫ b ▷ V.map f ≫ (β.naturality f).inv
  have hu : u ≫ (β.naturality f).hom = (α.naturality f).hom ≫ b ▷ V.map f := by
    unfold u
    rw [Category.assoc, Category.assoc, Iso.inv_hom_id, Category.comp_id]
  have t := transportedPre (α := α) (β := β) p f a b u (U.map (p ≫ f) ◁ c) hp hu hpf
  rw [Bicategory.whisker_exchange_assoc (U.mapComp p f).hom c,
    Bicategory.associator_naturality_right (U.map p) (U.map f) c,
    cancel_epi ((U.mapComp p f).hom ▷ α.app Z),
    cancel_epi (α_ (U.map p) (U.map f) (α.app Z)).hom] at t
  rw [← hu, Bicategory.whiskerLeft_comp, Bicategory.whiskerLeft_comp, t]

end LegPasting

section Assemble
universe uAs vAs wAs uDa vDa wDa uVa
variable {B : Type uAs} [Bicategory.{wAs,vAs} B]
  {D : Type uDa} [Bicategory.{wDa,vDa} D]
  (K : Pseudofunctor B D) {U V : Pseudofunctor D Cat.{uVa,uVa}}
  {α β : U ⟶ V}
  (m : (probeRestriction K U V).obj α ⟶ (probeRestriction K U V).obj β)

/-- A componentwise solution on all incoming legs suffices. Naturality
for a general arrow follows after testing it on each incoming leg. -/
theorem assembleModification (h : LegsCover K U)
    (localLift : ∀ X : D, ∃ t : α.app X ⟶ β.app X,
      ∀ (b : B) (p : K.obj b ⟶ X), U.map p ◁ t =
        legValue K (α := α) (β := β) m p) :
    ∃! n : α ⟶ β, (probeRestriction K U V).map n = m := by
  choose t ht using localLift
  have sq (X : D) (b : B) (p : K.obj b ⟶ X) :
      U.map p ◁ t X ≫ (β.naturality p).hom =
        (α.naturality p).hom ≫ m.as.app b ▷ V.map p := by
    rw [ht X b p]
    exact legValue_square K (α := α) (β := β) m p
  have nat : ∀ {X Z : D} (f : X ⟶ Z), U.map f ◁ t Z ≫ (β.naturality f).hom =
      (α.naturality f).hom ≫ t X ▷ V.map f := by
    intro X Z f
    apply legExt K h (X := X)
    intro b p
    exact cancelLeg (α := α) (β := β) p f (m.as.app b) (t X) (t Z)
      (sq X b p) (sq Z b (p ≫ f))
  let n : α ⟶ β := ⟨⟨t, @nat⟩⟩
  have image : (probeRestriction K U V).map n = m := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro b
    exact legUnit (α := α) (β := β) (X := K.obj b) (m.as.app b) (t (K.obj b))
      (sq (K.obj b) b (𝟙 _))
  refine ⟨n, image, ?_⟩
  intro n' e
  letI := restrictionFaithful K h V
  exact (probeRestriction K U V).map_injective (e.trans image.symm)

end Assemble

section TensorNaturality
universe uTN
variable {L : Type uTN} [Category.{uTN} L]
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{uTN,uTN})
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uTN,uTN})

/-- Three generator families suffice. The inverse square uses only
invertibility of the crossing and imposes no invertibility on m. -/
def tensorNatural {T : Cat.{uTN,uTN}} (F H : tensor X G ⥤ T)
    (m : ∀ (a : LocallyDiscrete L) (x : X.obj a) (y : G.obj ⟨op a.as⟩),
      F.obj (pt X G a x y) ⟶ H.obj (pt X G a x y))
    (left : ∀ (a : LocallyDiscrete L) {x x' : X.obj a} (k : x ⟶ x') y,
      F.map (leftLeg X G a k y) ≫ m a x' y = m a x y ≫ H.map (leftLeg X G a k y))
    (right : ∀ (a : LocallyDiscrete L) (x : X.obj a) {y y' : G.obj ⟨op a.as⟩} (k : y ⟶ y'),
      F.map (rightLeg X G a x k) ≫ m a x y' = m a x y ≫ H.map (rightLeg X G a x k))
    (cross : ∀ {a b : LocallyDiscrete L} (f : a ⟶ b) (x : X.obj a) (y : G.obj ⟨op b.as⟩),
      F.map (crossLeg X G f x y) ≫ m a x ((G.map f.as.op.toLoc).toFunctor.obj y) =
        m b ((X.map f).toFunctor.obj x) y ≫ H.map (crossLeg X G f x y)) :
    F ⟶ H := by
  let n : ∀ s : tensor X G, F.obj s ⟶ H.obj s := fun s =>
    let q : Point X G := s
    m q.a q.x q.y
  refine { app := n, naturality := ?_ }
  intro s t p
  refine tensor_induction (X := X) (G := G)
    (P := fun {i j} k => F.map k ≫ n j = n i ≫ H.map k) ?_ ?_ ?_ ?_ ?_ ?_ p
  · intro i
    rw [F.map_id, H.map_id, Category.id_comp, Category.comp_id]
  · intro a x x' k y
    exact left a k y
  · intro a x y y' k
    exact right a x k
  · intro a b f x y
    exact cross f x y
  · intro a b f x y
    let e := coneCross X G f x y
    let i := F.mapIso e
    let j := H.mapIso e
    let u := m b ((X.map f).toFunctor.obj x) y
    let v := m a x ((G.map f.as.op.toLoc).toFunctor.obj y)
    have h : i.hom ≫ v = u ≫ j.hom := cross f x y
    change i.inv ≫ u = v ≫ j.inv
    rw [← cancel_epi i.hom, Iso.hom_inv_id_assoc, ← Category.assoc, h,
      Category.assoc, Iso.hom_inv_id, Category.comp_id]
  · intro i j k r q hr hq
    rw [F.map_comp, H.map_comp, Category.assoc, hq, ← Category.assoc, hr, Category.assoc]

end TensorNaturality

section TensorExtension
universe uE wE
variable {C : Type uE} [Category.{uE} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uE,uE,wE} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uE,uE})

/-- At a tensor point the extension compositor acts by the identity.
The forgetful comparison still contributes a mapped identity. -/
theorem extensionCompAt {X Y Z : (DependentOriginationCompletion2.{uE,uE,wE,uE,uE} (W := W) A)}
    (p : X ⟶ Y) (q : Y ⟶ Z) (t : (stackExtension W A G).obj X) :
    ((stackExtension W A G).mapComp p q).hom.toNatTrans.app t = 𝟙 (((stackExtension W A G).map (p ≫ q)).toFunctor.obj t) := by
  let R := p.hom ≫ q.hom
  have eq : (tensorLeftCell G (𝟙 R)).app t = 𝟙 ((tensorLeftMap G R).obj t) :=
    congrArg (fun v => v.toNatTrans.app t) ((tensorLeft G).map₂_id R)
  change (tensorLeftCell G (𝟙 R)).app t ≫ 𝟙 _ = 𝟙 _
  exact (Category.comp_id _).trans eq

/-- Evaluation sends a crossing of the nerve to the co-Yoneda comparison
pushed along the leg. The transport of the represented identity matters. -/
theorem nerveCross (X : (DependentOriginationCompletion2.{uE,uE,wE,uE,uE} (W := W) A)) {z w : LocalizedContext W} (u : z ⟶ w)
    (p : stackPoint W A h z ⟶ X) (y : G.obj ⟨op (op (op w))⟩) :
    (tensorLeftMap G (nerveEvaluation W A h X)).map
      (crossLeg (localizedNerve W A h X) G u.op.op.toLoc p y) =
    (tensorLeftMap G p.hom).map ((repInclusionPre G u).hom.app y) := by
  let F := higherStackObjectVal (W := W) A X
  let a := LocallyDiscrete.mk (op (op z))
  let b := LocallyDiscrete.mk (op (op w))
  let r := (repArrowTransport u).hom
  let d : (rep z).obj a := Discrete.mk (𝟙 z)
  let f := u.op.op.toLoc
  rw [tensorLeftMap_cross]
  change leftLeg F G b ((p.hom.app b).toFunctor.map r ≫
      (p.hom.naturality f).hom.toNatTrans.app d) y ≫
      crossLeg F G f ((p.hom.app a).toFunctor.obj d) y =
    (tensorLeftMap G p.hom).map
      (leftLeg (rep z) G b r y ≫ crossLeg (rep z) G f d y)
  rw [(tensorLeftMap G p.hom).map_comp]
  let l := (p.hom.app b).toFunctor.map r
  let k := (p.hom.naturality f).hom.toNatTrans.app d
  let c := crossLeg F G f ((p.hom.app a).toFunctor.obj d) y
  have e : (tensorLeftMap G p.hom).map (crossLeg (rep z) G f d y) =
      leftLeg F G b k y ≫ c :=
    tensorLeftMap_cross G (X := rep z) (Y := F) p.hom f d y
  exact (congrArg (fun v => v ≫ c) (leftLeg_comp G (X := F) b l k y)).trans
    ((Category.assoc (leftLeg F G b l y) (leftLeg F G b k y) c).trans
      (congrArg (fun v => leftLeg F G b l y ≫ v) e.symm))

variable (V : Pseudofunctor (DependentOriginationCompletion2.{uE,uE,wE,uE,uE} (W := W) A) Cat.{uE,uE}) {α β : (stackExtension W A G) ⟶ V}
  (m : (probeRestriction (stackYoneda W A h) (stackExtension W A G) V).obj α ⟶
      (probeRestriction (stackYoneda W A h) (stackExtension W A G) V).obj β)
  (X : (DependentOriginationCompletion2.{uE,uE,wE,uE,uE} (W := W) A))

/-- The leg component on a composite needs no further conjugation at a
tensor point, by the pointwise computation of the compositor above. -/
theorem extensionLegPre {z w : LocalizedContext W} (u : z ⟶ w)
    (p : stackPoint W A h z ⟶ X) (t : (stackExtension W A G).obj (stackPoint W A h w)) :
    (legValue (stackYoneda W A h) (α := α) (β := β) m (b := ⟨op z⟩) p).toNatTrans.app
        (((stackExtension W A G).map (stackArrow W A h u)).toFunctor.obj t) =
      (legValue (stackYoneda W A h) (α := α) (β := β) m (b := ⟨op w⟩) (stackArrow W A h u ≫ p)).toNatTrans.app t := by
  have e := legValue_pre (stackYoneda W A h) (α := α) (β := β) m (b := ⟨op z⟩) (b' := ⟨op w⟩)
    u.op.toLoc p t
  rw [extensionCompAt W A G, (α.app X).toFunctor.map_id,
    (β.app X).toFunctor.map_id, Category.id_comp] at e
  exact e.trans (Category.comp_id
    ((legValue (stackYoneda W A h) (α := α) (β := β) m (b := ⟨op w⟩)
      (stackArrow W A h u ≫ p)).toNatTrans.app t))

/-- The change of index square is naturality on the original leg at
the co-Yoneda comparison. -/
theorem nerveLegCross {z w : LocalizedContext W} (u : z ⟶ w)
    (p : stackPoint W A h z ⟶ X) (y : G.obj ⟨op (op (op w))⟩) :
    (α.app X).toFunctor.map ((tensorLeftMap G (nerveEvaluation W A h X)).map
        (crossLeg (localizedNerve W A h X) G u.op.op.toLoc p y)) ≫
      (legValue (stackYoneda W A h) (α := α) (β := β) m (b := ⟨op z⟩) p).toNatTrans.app
        ((repInclusion z G).obj ((G.map u.op.op.op.toLoc).toFunctor.obj y)) =
    (legValue (stackYoneda W A h) (α := α) (β := β) m (b := ⟨op w⟩) (stackArrow W A h u ≫ p)).toNatTrans.app ((repInclusion w G).obj y) ≫
      (β.app X).toFunctor.map ((tensorLeftMap G (nerveEvaluation W A h X)).map
        (crossLeg (localizedNerve W A h X) G u.op.op.toLoc p y)) := by
  rw [nerveCross W A h G X u p y,
    ← extensionLegPre W A h G V (α := α) (β := β) m X u p ((repInclusion w G).obj y)]
  exact (legValue (stackYoneda W A h) (α := α) (β := β) m (b := ⟨op z⟩) p).toNatTrans.naturality ((repInclusionPre G u).hom.app y)

/-- Build the transformation on the tensor of the nerve, where every
object already contains its representing leg. -/
def nerveTransformation
    (m : (probeRestriction (stackYoneda W A h) (stackExtension W A G) V).obj α ⟶
      (probeRestriction (stackYoneda W A h) (stackExtension W A G) V).obj β)
    (X : (DependentOriginationCompletion2.{uE,uE,wE,uE,uE} (W := W) A)) :
    (stackExtensionAtNerve W A G h X).functor ⋙ (α.app X).toFunctor ⟶
    (stackExtensionAtNerve W A G h X).functor ⋙ (β.app X).toFunctor := by
  refine tensorNatural (localizedNerve W A h X) G (T := V.obj X) _ _
    (fun a p y => (legValue (stackYoneda W A h) (α := α) (β := β) m (b := ⟨a.as.unop⟩) (X := X) p).toNatTrans.app
      ((repInclusion a.as.unop.unop G).obj y)) ?_ ?_ ?_
  · intro a p q τ y
    exact legValue_cell (stackYoneda W A h) (α := α) (β := β) m (b := ⟨a.as.unop⟩) (X := X)
      (p := p) (q := q) τ ((repInclusion a.as.unop.unop G).obj y)
  · intro a p y y' k
    exact (legValue (stackYoneda W A h) (α := α) (β := β) m (b := ⟨a.as.unop⟩) (X := X) p).toNatTrans.naturality
      ((repInclusion a.as.unop.unop G).map k)
  · intro a b f p y
    exact nerveLegCross W A h G V (α := α) (β := β) m X f.as.unop.unop p y

/-- Descend through the nerve equivalence. To check the result on a
whole leg, test after the co-Yoneda equivalence at the foot of the leg. -/
theorem liftOneValue :
    ∃ t : α.app X ⟶ β.app X,
      ∀ (b : LocallyDiscrete (LocalizedContext W)ᵒᵖ) (p : (stackYoneda W A h).obj b ⟶ X),
        (stackExtension W A G).map p ◁ t = legValue (stackYoneda W A h) (α := α) (β := β) m (b := b) p := by
  let E := stackExtensionAtNerve W A G h X
  let R := (CategoryTheory.Functor.whiskeringLeft (tensor (localizedNerve W A h X) G)
    ((stackExtension W A G).obj X) (V.obj X)).obj E.functor
  let n := nerveTransformation W A h G V (α := α) (β := β) m X
  let t : (α.app X).toFunctor ⟶ (β.app X).toFunctor :=
    R.preimage (X := (α.app X).toFunctor) (Y := (β.app X).toFunctor) n
  have he : R.map t = n := R.map_preimage (X := (α.app X).toFunctor) (Y := (β.app X).toFunctor) n
  refine ⟨t.toCatHom₂, ?_⟩
  intro b p
  apply Cat.Hom₂.ext
  let L := (CategoryTheory.Functor.whiskeringLeft (G.obj ⟨op (op b.as)⟩)
    ((stackExtension W A G).obj ((stackYoneda W A h).obj b)) (V.obj X)).obj (repCoYoneda b.as.unop G).functor
  apply L.map_injective
  apply NatTrans.ext
  funext y
  exact NatTrans.congr_app he (pt (localizedNerve W A h X) G ⟨op b.as⟩ p y)

theorem stackModificationUnique :
    ∃! n : α ⟶ β, (probeRestriction (stackYoneda W A h) (stackExtension W A G) V).map n = m :=
  assembleModification (stackYoneda W A h) (α := α) (β := β) m (stackLegsCover W A h G)
    (fun Z => liftOneValue W A h G V (α := α) (β := β) m Z)

theorem stackRestrictionFull : (probeRestriction (stackYoneda W A h) (stackExtension W A G) V).Full where
  map_surjective {a b} t :=
    (stackModificationUnique W A h G V (α := a) (β := b) t).exists

end TensorExtension

section RawFullness
open KUOS.DependentOriginationCoherentWeakHigherLocalizationV2_19
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFullV4_94
universe uRf wRf uRfD vRfD wRfD
variable {C : Type uRf} [Category.{uRf} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uRf,uRf,wRf} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

/-- An arbitrary arrow of the opposite localization is the variance reversal
of an actual localized arrow. No surjectivity on raw arrows is assumed. -/
theorem reversalLift {x y : LocallyDiscrete (LocalizedContext W)ᵒᵖ} (f : x ⟶ y) :
    ∃ g : LocallyDiscrete.mk (op (op x.as.unop)) ⟶ LocallyDiscrete.mk (op (op y.as.unop)),
      (undoDoubleOpposite ⋙ reverseFunctor hi).toPseudofunctor.map g = f := by
  letI := hi f.as.unop
  refine ⟨(inv f.as.unop).op.op.toLoc, ?_⟩
  exact congrArg (fun k : y.as.unop ⟶ x.as.unop => k.op.toLoc)
    (show inv (inv f.as.unop) = f.as.unop from IsIso.inv_inv)

/-- Restricting further along Q followed by inversion preserves fullness
on modifications. First extend along Q by v4.94, then test the resulting
square on a lift of each arrow under inversion. -/
theorem reversalRestrictionFull {D : Type uRfD} [Bicategory.{wRfD,vRfD} D]
    (K : Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ) D)
    (U V : Pseudofunctor D Cat.{uRf,uRf}) (hf : (probeRestriction K U V).Full) :
    (probeRestriction ((W.Q ⋙ reverseFunctor hi).toPseudofunctor.comp K) U V).Full where
  map_surjective {α β} m := by
    let R := probeRestriction K U V
    letI : R.Full := hf
    let a := R.obj α
    let b := R.obj β
    let d := undoDoubleOpposite ⋙ reverseFunctor hi
    let da := preStrong d a
    let db := preStrong d b
    let γ : restrictHigherLocalizedStrongTrans W da ⟶
        restrictHigherLocalizedStrongTrans W db := by
      refine ⟨{ app := fun x => m.as.app x, naturality := ?_ }⟩
      intro x y f
      exact m.as.naturality f
    let t : da ⟶ db := higherLocalizedModificationExtension W (alpha := da) (beta := db) γ
    let s : a ⟶ b := by
      refine ⟨{ app := fun x => t.as.app ⟨op (op x.as.unop)⟩, naturality := ?_ }⟩
      intro x y f
      obtain ⟨g, hg⟩ := reversalLift W hi f
      rw [← hg]
      exact t.as.naturality g
    refine ⟨R.preimage (X := α) (Y := β) s, ?_⟩
    apply Pseudofunctor.StrongTrans.homCategory.ext
    rintro ⟨c⟩
    let i := LocallyDiscrete.mk (op (W.Q.obj c))
    have h := congrArg (fun n : a ⟶ b => n.as.app i)
      (R.map_preimage (X := α) (Y := β) s)
    exact h.trans (higherLocalizedModificationExtensionApp_presentation W
      (alpha := da) (beta := db) γ c)

theorem etaFullOfStackFull
    (hn : ∀ x, Nonempty (A.Index x))
    (U V : Pseudofunctor
      (DependentOriginationCompletion2.{uRf,uRf,wRf,uRf,uRf} (W := W) A) Cat.{uRf,uRf})
    (hf : (probeRestriction (stackYoneda W A (groupoidDescent W A hi hn)) U V).Full) :
    (probeRestriction (eta W A hi hn) U V).Full :=
  reversalRestrictionFull W hi (stackYoneda W A (groupoidDescent W A hi hn)) U V hf

end RawFullness

section ModificationEquivalence
universe uFn wFn
variable {C : Type uFn} [Category.{uFn} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uFn,uFn,wFn} (LocalizedContext W))
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uFn,uFn})
  (V : Pseudofunctor (DependentOriginationCompletion2.{uFn,uFn,wFn,uFn,uFn} (W := W) A)
    Cat.{uFn,uFn})
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))

theorem etaRestrictionFull :
    (probeRestriction (eta W A hi hn) (stackExtension W A G) V).Full :=
  etaFullOfStackFull W A hi hn (stackExtension W A G) V
    (stackRestrictionFull W A (groupoidDescent W A hi hn) G V)

theorem etaModificationUnique {α β : stackExtension W A G ⟶ V}
    (m : (probeRestriction (eta W A hi hn) (stackExtension W A G) V).obj α ⟶
         (probeRestriction (eta W A hi hn) (stackExtension W A G) V).obj β) :
    ∃! n : α ⟶ β, (probeRestriction (eta W A hi hn) (stackExtension W A G) V).map n = m := by
  let R := probeRestriction (eta W A hi hn) (stackExtension W A G) V
  letI : R.Full := etaRestrictionFull W A G V hi hn
  letI : R.Faithful := etaRestrictionFaithful W A G V hi hn
  obtain ⟨n, e⟩ := R.map_surjective (X := α) (Y := β) m
  exact ⟨n, e, fun _ h => R.map_injective (h.trans e.symm)⟩

end ModificationEquivalence

section PhysicalFullness
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)
  (V : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks)
    localizedFaceAtlas) Cat.{0,0})

theorem physicalRestrictionFull :
    (probeRestriction physicalEta (physicalExtension S D k) V).Full :=
  etaRestrictionFull physicalMarks localizedFaceAtlas
    ((undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S D k).lift) V physicalIso physicalNonempty

theorem physicalModificationUnique {α β : physicalExtension S D k ⟶ V}
    (m : (probeRestriction physicalEta (physicalExtension S D k) V).obj α ⟶
         (probeRestriction physicalEta (physicalExtension S D k) V).obj β) :
    ∃! n : α ⟶ β, (probeRestriction physicalEta (physicalExtension S D k) V).map n = m :=
  etaModificationUnique physicalMarks localizedFaceAtlas
    ((undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S D k).lift) V physicalIso physicalNonempty (α := α) (β := β) m

end PhysicalFullness

end
#print axioms transportedPre
#print axioms legValue
#print axioms legValue_square
#print axioms legValue_cell
#print axioms legValue_pre
#print axioms legUnit
#print axioms cancelLeg
#print axioms assembleModification
#print axioms tensorNatural
#print axioms extensionCompAt
#print axioms nerveCross
#print axioms extensionLegPre
#print axioms nerveLegCross
#print axioms nerveTransformation
#print axioms liftOneValue
#print axioms stackModificationUnique
#print axioms stackRestrictionFull
#print axioms reversalLift
#print axioms reversalRestrictionFull
#print axioms etaFullOfStackFull
#print axioms etaRestrictionFull
#print axioms etaModificationUnique
#print axioms physicalRestrictionFull
#print axioms physicalModificationUnique
end KUOS.Architecture.DependentOriginationEtaV7
