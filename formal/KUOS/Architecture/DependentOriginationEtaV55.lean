import KUOS.Architecture.DependentOriginationEtaV54

/-! Yoneda restriction on strong transformations and arbitrary modifications.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV55
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV5
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV43
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV50
open KUOS.Architecture.DependentOriginationEtaV52
open KUOS.Architecture.DependentOriginationEtaV53 (nerve extension HasWeights extensionUnit weightedUniversal)
open KUOS.Architecture.DependentOriginationEtaV54 (square paste start test reflect vertical leftPaste rightPaste assocPaste leftUnitPaste rightUnitPaste reverseSquare mappedStrong)
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u v w z



-- V7 transport and cancellation in an arbitrary target bicategory.
section Cells
variable {D : Type v} [Bicategory.{u,u} D] {E : Type w} [Bicategory.{u,u} E]
  {U V : Pseudofunctor D E} {α β : U ⟶ V}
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


variable {X Y Z : D}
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


end Cells

section Local
variable {I : Type u} [Category.{u} I] {D : Type v} [Bicategory.{u,u} D]
  {E : Type w} [Bicategory.{u,u} E]
  (K : Pseudofunctor (LocallyDiscrete Iᵒᵖ) D) (U V : Pseudofunctor D E)

def detect (X : D) (Y : E) := test (nerve (K.comp U)) (nativeLegs K U X) Y

variable {U V} {α β : U ⟶ V}
  (m : (probeRestriction K U V).obj α ⟶ (probeRestriction K U V).obj β)
  {b b' : LocallyDiscrete Iᵒᵖ} {X : D}

def legValue (p : K.obj b ⟶ X) : U.map p ≫ α.app X ⟶ U.map p ≫ β.app X :=
  (α.naturality p).hom ≫ m.as.app b ▷ V.map p ≫ (β.naturality p).inv

theorem legValue_square (p : K.obj b ⟶ X) :
    legValue K (α := α) (β := β) m p ≫ (β.naturality p).hom =
      (α.naturality p).hom ≫ m.as.app b ▷ V.map p := by
  unfold legValue
  rw [Category.assoc, Category.assoc, Iso.inv_hom_id, Category.comp_id]

/-- Naturality in the entire leg category, including noninvertible cells. -/
theorem legValue_cell {p q : K.obj b ⟶ X} (τ : p ⟶ q) :
    U.map₂ τ ▷ α.app X ≫ legValue K (α := α) (β := β) m q =
      legValue K (α := α) (β := β) m p ≫ U.map₂ τ ▷ β.app X := by
  have hx := Bicategory.whisker_exchange (show α.app (K.obj b) ⟶ β.app (K.obj b) from m.as.app b) (V.map₂ τ)
  have e : U.map₂ τ ▷ α.app X ≫ legValue K (α := α) (β := β) m q =
      legValue K (α := α) (β := β) m p ≫ U.map₂ τ ▷ β.app X := by
    apply (cancel_mono (β.naturality q).hom).mp
    rw [Category.assoc, Category.assoc, legValue_square K (α := α) (β := β) m q,
      β.naturality_naturality τ, ← Category.assoc (legValue K (α := α) (β := β) m p),
      legValue_square K (α := α) (β := β) m p, Category.assoc,
      ← hx, α.naturality_naturality_assoc τ]
  exact e

def legMap (X : D) : (detect K U X (V.obj X)).obj (α.app X) ⟶
    (detect K U X (V.obj X)).obj (β.app X) := by
  refine ⟨⟨fun a => NatTrans.toCatHom₂
    (show (U.mapFunctor (K.obj ⟨op a.as⟩) X ⋙ Bicategory.postcomp _ (α.app X)) ⟶
      (U.mapFunctor (K.obj ⟨op a.as⟩) X ⋙ Bicategory.postcomp _ (β.app X)) from
      { app := fun p => legValue K (α := α) (β := β) m (b := ⟨op a.as⟩) p
        naturality := fun {_ _} s => legValue_cell K (α := α) (β := β) m (b := ⟨op a.as⟩) s }), ?_⟩⟩
  intro a b f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext p
  let g := homOp f
  let r := K.map g
  let l := legValue K (α := α) (β := β) m (b := ⟨op b.as⟩) (r ≫ p)
  let t := legValue K (α := α) (β := β) m (b := ⟨op a.as⟩) p
  change l ≫ (𝟙 _ ≫ (U.mapComp r p).hom ▷ β.app X ≫ 𝟙 _ ≫
    (α_ (U.map r) (U.map p) (β.app X)).hom ≫ 𝟙 _) =
    (𝟙 _ ≫ (U.mapComp r p).hom ▷ α.app X ≫ 𝟙 _ ≫
      (α_ (U.map r) (U.map p) (α.app X)).hom ≫ 𝟙 _) ≫ U.map r ◁ t
  simp only [Category.id_comp, Category.comp_id, Category.assoc]
  exact (transportedPre (α := α) (β := β) r p
    (m.as.app ⟨op b.as⟩) (m.as.app ⟨op a.as⟩) t l (m.as.naturality g)
    (legValue_square K (α := α) (β := β) m (b := ⟨op a.as⟩) p)
    (legValue_square K (α := α) (β := β) m (b := ⟨op b.as⟩) (r ≫ p))).symm

variable (h : ∀ X Y, (detect K U X Y).IsEquivalence)
include h
theorem legExt {Y : E} {p q : U.obj X ⟶ Y} {f g : p ⟶ q}
    (e : ∀ (b : LocallyDiscrete Iᵒᵖ) (s : K.obj b ⟶ X), U.map s ◁ f = U.map s ◁ g) : f = g := by
  letI := h X Y
  apply (detect K U X Y).map_injective
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext s
  exact e ⟨op a.as⟩ s

theorem localLift (X : D) : ∃ t : α.app X ⟶ β.app X,
    ∀ (b : LocallyDiscrete Iᵒᵖ) (p : K.obj b ⟶ X), U.map p ◁ t =
      legValue K (α := α) (β := β) m p := by
  letI := h X (V.obj X)
  obtain ⟨t, e⟩ := (detect K U X (V.obj X)).map_surjective (X := α.app X) (Y := β.app X)
    (legMap K (α := α) (β := β) m X)
  refine ⟨t, ?_⟩
  intro b p
  exact congrArg (fun v : (detect K U X (V.obj X)).obj (α.app X) ⟶
    (detect K U X (V.obj X)).obj (β.app X) => (v.as.app ⟨b.as.unop⟩).toNatTrans.app p) e

theorem restrictionFaithful (V : Pseudofunctor D E) : (probeRestriction K U V).Faithful where
  map_injective {a b f g} e := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply legExt K h (X := X)
    intro i p
    have t : f.as.app (K.obj i) = g.as.app (K.obj i) :=
      congrArg (fun v : (probeRestriction K U V).obj a ⟶ (probeRestriction K U V).obj b => v.as.app i) e
    apply (cancel_mono (b.naturality p).hom).mp
    rw [f.as.naturality p, g.as.naturality p, t]

theorem modificationUnique : ∃! n : α ⟶ β, (probeRestriction K U V).map n = m := by
  choose t ht using localLift K (α := α) (β := β) m h
  have sq (X : D) (b : LocallyDiscrete Iᵒᵖ) (p : K.obj b ⟶ X) :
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


theorem restrictionFull (V : Pseudofunctor D E) : (probeRestriction K U V).Full where
  map_surjective {a b} m := (modificationUnique K (α := a) (β := b) m h).exists

end Local

section Lifting
variable {B : Type v} [Bicategory.{u,u} B] {E : Type w} [Bicategory.{u,u} E]
  {R : Type z} [Bicategory.{u,u} R] (H : Pseudofunctor R B)
  (N : Pseudofunctor E B) (P : Pseudofunctor R E)
  (U : Pseudofunctor.StrongTrans H (P.comp N))
  {A C D : R}

theorem arrowCell {p q : A ⟶ C} (m : p ⟶ q) :
    square N (U.naturality p).symm (U.naturality q).symm (P.map₂ m) (H.map₂ m) := by
  have h := U.naturality_naturality m
  change H.map₂ m ▷ U.app C ≫ (U.naturality q).hom =
    (U.naturality p).hom ≫ U.app A ◁ N.map₂ (P.map₂ m) at h
  change U.app A ◁ N.map₂ (P.map₂ m) ≫ (U.naturality q).inv =
    (U.naturality p).inv ≫ H.map₂ m ▷ U.app C
  apply (cancel_epi (U.naturality p).hom).mp
  rw [Iso.hom_inv_id_assoc, ← Category.assoc, ← h, Category.assoc, Iso.hom_inv_id, Category.comp_id]

theorem arrowId (A : R) :
    square N (U.naturality (𝟙 A)).symm (start N (U.app A)) (P.mapId A).hom ((H.mapId A).hom) := by
  have h := reverseUnit H (P.comp N) U A
  change (U.naturality (𝟙 A)).inv ≫ (H.mapId A).hom ▷ U.app A =
    U.app A ◁ (N.map₂ (P.mapId A).hom ≫ (N.mapId (P.obj A)).hom) ≫
      (ρ_ (U.app A)).hom ≫ (λ_ (U.app A)).inv at h
  change U.app A ◁ N.map₂ (P.mapId A).hom ≫ (start N (U.app A)).hom = _
  rw [whiskerLeft_comp, Category.assoc] at h
  exact h.symm

theorem arrowPair (p : A ⟶ C) (q : C ⟶ D) :
    square N (U.naturality (p ≫ q)).symm
      (paste N (U.naturality p).symm (U.naturality q).symm) (P.mapComp p q).hom ((H.mapComp p q).hom) := by
  have h := reversePair H (P.comp N) U p q
  change (U.naturality (p ≫ q)).inv ≫ (H.mapComp p q).hom ▷ U.app D =
    U.app A ◁ (N.map₂ (P.mapComp p q).hom ≫ (N.mapComp (P.map p) (P.map q)).hom) ≫
    (α_ (U.app A) (N.map (P.map p)) (N.map (P.map q))).inv ≫
    (U.naturality p).inv ▷ N.map (P.map q) ≫ (α_ (H.map p) (U.app C) (N.map (P.map q))).hom ≫
    H.map p ◁ (U.naturality q).inv ≫ (α_ (H.map p) (H.map q) (U.app D)).inv at h
  rw [whiskerLeft_comp, Category.assoc] at h
  exact h.symm

variable (Q : Pseudofunctor R E) (V : Pseudofunctor.StrongTrans H (Q.comp N))
  (hu : ∀ A Y, (test N (U.app A) Y).IsEquivalence)

def component (A : R) : P.obj A ⟶ Q.obj A := by
  letI := hu A (Q.obj A)
  exact (test N (U.app A) (Q.obj A)).asEquivalence.inverse.obj (V.app A)

local notation "fwd" => component H N P U Q V hu

def componentIso (A : R) : U.app A ≫ N.map (fwd A) ≅ V.app A := by
  letI := hu A (Q.obj A)
  exact (test N (U.app A) (Q.obj A)).asEquivalence.counitIso.app (V.app A)

def image (A : R) : U.app A ≫ N.map (fwd A) ≅ 𝟙 (H.obj A) ≫ V.app A :=
  componentIso H N P U Q V hu A ≪≫ (λ_ (V.app A)).symm

local notation "imLeg" => image H N P U Q V hu
local notation "model" => (𝟙 H : Pseudofunctor.StrongTrans _ _)

def liftCell (p : A ⟶ C) : P.map p ≫ fwd C ≅ fwd A ≫ Q.map p := by
  letI := hu A (Q.obj C)
  let i := paste N (U.naturality p).symm (imLeg C)
  let j := paste N (imLeg A) (V.naturality p).symm
  exact (test N (U.app A) (Q.obj C)).preimageIso
    (i ≪≫ whiskerRightIso ((model).naturality p) (V.app C) ≪≫ j.symm)

theorem liftSquare (p : A ⟶ C) :
    square N (paste N (U.naturality p).symm (imLeg C))
      (paste N (imLeg A) (V.naturality p).symm) (liftCell H N P U Q V hu p).hom
      ((model).naturality p).hom := by
  let F := test N (U.app A) (Q.obj C)
  letI : F.IsEquivalence := hu A (Q.obj C)
  let i := paste N (U.naturality p).symm (imLeg C)
  let j := paste N (imLeg A) (V.naturality p).symm
  let k := whiskerRightIso ((model).naturality p) (V.app C)
  have h := F.map_preimage (X := P.map p ≫ fwd C) (Y := fwd A ≫ Q.map p) (i ≪≫ k ≪≫ j.symm).hom
  change F.map (F.preimage (i ≪≫ k ≪≫ j.symm).hom) ≫ j.hom = i.hom ≫ k.hom
  rw [h]
  simp only [Iso.trans_hom, Iso.symm_hom, Category.assoc, Iso.inv_hom_id, Category.comp_id]

local notation "sq" => liftSquare H N P U Q V hu

def lifted : Pseudofunctor.StrongTrans P Q where
  app := fwd
  naturality p := liftCell H N P U Q V hu p
  naturality_naturality {A C p q} m := by
    exact reflect (hu A (Q.obj C))
      (vertical (rightPaste (N := N) (arrowCell H N P U m) (imLeg C)) (sq q))
      (vertical (sq p) (leftPaste (N := N) (imLeg A) (arrowCell H N Q V m)))
      ((model).naturality_naturality m)
  naturality_id A := by
    exact reflect (hu A (Q.obj A))
      (vertical (sq (𝟙 A)) (leftPaste (N := N) (imLeg A) (arrowId H N Q V A)))
      (vertical (rightPaste (N := N) (arrowId H N P U A) (imLeg A))
        (vertical (leftUnitPaste (N := N) (imLeg A))
          (reverseSquare (N := N) (ρ_ (fwd A)) (ρ_ (𝟙 (H.obj A))) (rightUnitPaste (N := N) (imLeg A)))))
      ((model).naturality_id A)
  naturality_comp {A C D} p q := by
    let i : U.app A ≫ N.map (P.map p) ≅ H.map p ≫ U.app C := (U.naturality p).symm
    let j : U.app C ≫ N.map (P.map q) ≅ H.map q ≫ U.app D := (U.naturality q).symm
    let k : V.app C ≫ N.map (Q.map q) ≅ H.map q ≫ V.app D := (V.naturality q).symm
    have mid := reverseSquare (N := N) (α_ (P.map p) (fwd C) (Q.map q)) (α_ (H.map p) (𝟙 (H.obj C)) (H.map q))
      (assocPaste (N := N) i (imLeg C) k)
    exact reflect (hu A (Q.obj D))
      (vertical (sq (p ≫ q)) (leftPaste (N := N) (imLeg A) (arrowPair H N Q V p q)))
      (vertical (rightPaste (N := N) (arrowPair H N P U p q) (imLeg D))
        (vertical (assocPaste (N := N) i j (imLeg D))
          (vertical (leftPaste (N := N) i (sq q))
            (vertical mid
              (vertical (rightPaste (N := N) (sq p) k)
                (assocPaste (N := N) (imLeg A) (V.naturality p).symm k))))))
      ((model).naturality_comp p q)

end Lifting


section Change
variable {I : Type u} [Category.{u} I] {E : Type w} [Bicategory.{u,u} E]
  (V W : Pseudofunctor (LocallyDiscrete Iᵒᵖ) E) (t : Pseudofunctor.StrongTrans V W) (Z : E)

def changeLegs : targetLegs W Z ⟶ targetLegs V Z where
  app a := (Bicategory.precomp Z (t.app ⟨op a.as⟩)).toCatHom
  naturality f := Cat.Hom.isoMk (bend V W t Z (homOp f))
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (targetLegs W Z).map₂_id,
      (targetLegs V Z).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    change (W.obj ⟨op a.as⟩ ⟶ Z) at S
    let i := LocallyDiscrete.mk (op a.as)
    let U := V
    let T := W
    let b := t
    let r := b.app i
    change ((α_ r (T.map (𝟙 i)) S).inv ≫ (b.naturality (𝟙 i)).inv ▷ S ≫
        (α_ (U.map (𝟙 i)) r S).hom) ≫ ((U.mapId i).hom ▷ (r ≫ S) ≫ (λ_ _).hom) =
      r ◁ ((T.mapId i).hom ▷ S ≫ (λ_ S).hom) ≫ 𝟙 _ ≫ 𝟙 _
    calc
      _ = (α_ r (T.map (𝟙 i)) S).inv ≫
          ((b.naturality (𝟙 i)).inv ≫ (U.mapId i).hom ▷ r) ▷ S ≫
          (α_ (𝟙 _) r S).hom ≫ (λ_ _).hom := by bicategory
      _ = _ := by
        dsimp only [r]
        rw [reverseUnit U T b i]
        bicategory
  naturality_comp {a d e} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    change (W.obj ⟨op a.as⟩ ⟶ Z) at S
    let U := V
    let T := W
    let b := t
    let p := homOp g
    let q := homOp f
    let r := b.app ⟨op e.as⟩
    let s := b.app ⟨op d.as⟩
    let u := b.app ⟨op a.as⟩
    change ((α_ r (T.map (p ≫ q)) S).inv ≫ (b.naturality (p ≫ q)).inv ▷ S ≫
        (α_ (U.map (p ≫ q)) u S).hom) ≫
        ((U.mapComp p q).hom ▷ (u ≫ S) ≫ (α_ (U.map p) (U.map q) (u ≫ S)).hom) =
      r ◁ ((T.mapComp p q).hom ▷ S ≫ (α_ (T.map p) (T.map q) S).hom) ≫ 𝟙 _ ≫
        ((α_ r (T.map p) (T.map q ≫ S)).inv ≫ (b.naturality p).inv ▷ (T.map q ≫ S) ≫
          (α_ (U.map p) s (T.map q ≫ S)).hom) ≫ 𝟙 _ ≫
        U.map p ◁ ((α_ s (T.map q) S).inv ≫ (b.naturality q).inv ▷ S ≫
          (α_ (U.map q) u S).hom) ≫ 𝟙 _
    calc
      _ = (α_ r (T.map (p ≫ q)) S).inv ≫
          ((b.naturality (p ≫ q)).inv ≫ (U.mapComp p q).hom ▷ u) ▷ S ≫
          (α_ (U.map p ≫ U.map q) u S).hom ≫ (α_ (U.map p) (U.map q) (u ≫ S)).hom := by
            bicategory
      _ = _ := by
        dsimp only [u, s, r]
        rw [reversePair U T b p q]
        bicategory


variable {Z}
def interchange {Y : E} (r : Z ⟶ Y) :
    (nerve W).map r ≫ changeLegs V W t Y ≅ changeLegs V W t Z ≫ (nerve V).map r := by
  refine Pseudofunctor.StrongTrans.isoMk (fun i => Cat.Hom.isoMk
    (NatIso.ofComponents (fun s => (α_ (t.app ⟨op i.as⟩) s r).symm)
      (fun {_ _} m => Bicategory.associator_inv_naturality_middle _ m _))) ?_
  intro i j f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext s
  change (W.obj ⟨op i.as⟩ ⟶ Z) at s
  let p := homOp f
  let a := t.app ⟨op j.as⟩
  let b := t.app ⟨op i.as⟩
  change (α_ a (W.map p ≫ s) r).inv ≫
    (𝟙 _ ≫ ((α_ a (W.map p) s).inv ≫ (t.naturality p).inv ▷ s ≫
      (α_ (V.map p) b s).hom) ▷ r ≫ 𝟙 _ ≫ (α_ (V.map p) (b ≫ s) r).hom ≫ 𝟙 _) =
    (𝟙 _ ≫ a ◁ (α_ (W.map p) s r).hom ≫ 𝟙 _ ≫
      ((α_ a (W.map p) (s ≫ r)).inv ≫ (t.naturality p).inv ▷ (s ≫ r) ≫
      (α_ (V.map p) b (s ≫ r)).hom) ≫ 𝟙 _) ≫ V.map p ◁ (α_ b s r).inv
  bicategory
end Change

section Input
variable {I : Type u} [Category.{u} I] {D : Type v} [Bicategory.{u,u} D]
  {E : Type w} [Bicategory.{u,u} E]
  (K : Pseudofunctor (LocallyDiscrete Iᵒᵖ) D) (P Q : Pseudofunctor D E)
  (γ : K.comp P ⟶ K.comp Q)

def input (X : D) := nativeLegs K Q X ≫ changeLegs (K.comp P) (K.comp Q) γ (Q.obj X)

def inputIso {X Y : D} (f : X ⟶ Y) :
    (nerve K).map f ≫ input K P Q γ Y ≅ input K P Q γ X ≫ (nerve (K.comp P)).map (Q.map f) :=
  (α_ _ _ _).symm ≪≫ whiskerRightIso (nativeSquare K Q X f) (changeLegs _ _ γ (Q.obj Y)) ≪≫
    (α_ _ _ _) ≪≫ whiskerLeftIso (nativeLegs K Q X) (interchange _ _ γ (Q.map f)) ≪≫ (α_ _ _ _).symm

def inputStrong : Pseudofunctor.StrongTrans (nerve K) (Q.comp (nerve (K.comp P))) where
  app := input K P Q γ
  naturality f := inputIso K P Q γ f
  naturality_naturality {X Y f g} m := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let a := γ.app ⟨op i.as⟩
    change a ◁ Q.map₂ (s ◁ m) ≫ (𝟙 _ ≫ a ◁ (Q.mapComp s g).hom ≫ 𝟙 _ ≫
        (α_ a (Q.map s) (Q.map g)).inv ≫ 𝟙 _) =
      (𝟙 _ ≫ a ◁ (Q.mapComp s f).hom ≫ 𝟙 _ ≫ (α_ a (Q.map s) (Q.map f)).inv ≫ 𝟙 _) ≫
        (a ≫ Q.map s) ◁ Q.map₂ m
    simp only [Category.id_comp, Category.comp_id]
    have z : Q.map₂ (s ◁ m) ≫ (Q.mapComp s g).hom =
        (Q.mapComp s f).hom ≫ Q.map s ◁ Q.map₂ m := Q.toOplax.mapComp_naturality_right s m
    rw [← Category.assoc, ← whiskerLeft_comp, z, whiskerLeft_comp]
    bicategory
  naturality_id X := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let a := γ.app ⟨op i.as⟩
    change (𝟙 _ ≫ a ◁ (Q.mapComp s (𝟙 X)).hom ≫ 𝟙 _ ≫ (α_ a (Q.map s) _).inv ≫ 𝟙 _) ≫
      ((a ≫ Q.map s) ◁ (Q.mapId X).hom ≫ ((ρ_ (a ≫ Q.map s)).hom ≫ 𝟙 _)) =
      a ◁ Q.map₂ ((ρ_ s).hom ≫ 𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id, Q.map₂_right_unitor]
    bicategory
  naturality_comp {X Y Z} f g := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let a := γ.app ⟨op i.as⟩
    change (𝟙 _ ≫ a ◁ (Q.mapComp s (f ≫ g)).hom ≫ 𝟙 _ ≫ (α_ a (Q.map s) _).inv ≫ 𝟙 _) ≫
      ((a ≫ Q.map s) ◁ (Q.mapComp f g).hom ≫ ((α_ (a ≫ Q.map s) (Q.map f) (Q.map g)).inv ≫ 𝟙 _)) =
      a ◁ Q.map₂ ((α_ s f g).inv ≫ 𝟙 _) ≫ 𝟙 _ ≫
        (𝟙 _ ≫ a ◁ (Q.mapComp (s ≫ f) g).hom ≫ 𝟙 _ ≫ (α_ a _ _).inv ≫ 𝟙 _) ≫ 𝟙 _ ≫
        (𝟙 _ ≫ a ◁ (Q.mapComp s f).hom ≫ 𝟙 _ ≫ (α_ a _ _).inv ≫ 𝟙 _) ▷ Q.map g ≫ 𝟙 _
    simp only [Category.comp_id, Category.id_comp]
    calc
      _ = a ◁ ((Q.mapComp s (f ≫ g)).hom ≫ Q.map s ◁ (Q.mapComp f g).hom) ≫
        a ◁ (α_ (Q.map s) (Q.map f) (Q.map g)).inv ≫
        (α_ a (Q.map s ≫ Q.map f) (Q.map g)).inv ≫ (α_ a (Q.map s) (Q.map f)).inv ▷ Q.map g := by bicategory
      _ = _ := by rw [Q.mapComp_assoc_right_hom]; bicategory

def outgoing : Pseudofunctor.StrongTrans (nerve K) (P.comp (nerve ((K).comp P))) where
  app X := nativeLegs K P X
  naturality {X Y} p := nativeSquare K P X p
  naturality_naturality {X Y p q} m := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    exact P.toOplax.mapComp_naturality_right t m
  naturality_id X := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let s : K.obj ⟨op a.as⟩ ⟶ X := t
    change (P.mapComp s (𝟙 X)).hom ≫ (P.map s ◁ (P.mapId X).hom ≫ ((ρ_ (P.map s)).hom ≫ 𝟙 _)) =
      P.map₂ ((ρ_ s).hom ≫ 𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id, P.map₂_right_unitor]
  naturality_comp {X Y Z} p q := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let s : K.obj ⟨op a.as⟩ ⟶ X := t
    change (P.mapComp s (p ≫ q)).hom ≫ (P.map s ◁ (P.mapComp p q).hom ≫ ((α_ (P.map s) (P.map p) (P.map q)).inv ≫ 𝟙 _)) =
      P.map₂ ((α_ s p q).inv ≫ 𝟙 _) ≫ 𝟙 _ ≫ (P.mapComp (s ≫ p) q).hom ≫ 𝟙 _ ≫
      (P.mapComp s p).hom ▷ P.map q ≫ 𝟙 _
    simp only [Category.comp_id, Category.id_comp]
    rw [← Category.assoc, P.mapComp_assoc_right_hom]
    simp only [Category.assoc, Iso.hom_inv_id, Category.comp_id]



variable (h : ∀ X Y, (detect K P X Y).IsEquivalence)
local notation "liftedData" => lifted (nerve K) (nerve (K.comp P)) P (outgoing K P) Q (inputStrong K P Q γ) h

def extendStrong : P ⟶ Q := liftedData

def witness (X : D) :
    nativeLegs K P X ≫ (nerve (K.comp P)).map ((extendStrong K P Q γ h).app X) ≅ input K P Q γ X :=
  componentIso (nerve K) (nerve (K.comp P)) P (outgoing K P) Q (inputStrong K P Q γ) h X

variable {a b : LocallyDiscrete Iᵒᵖ} {X Y : D}
local notation "realized" => extendStrong K P Q γ h

def link (a : LocallyDiscrete Iᵒᵖ) {X : D} (s : K.obj a ⟶ X) :
    P.map s ≫ (realized).app X ≅ γ.app a ≫ Q.map s :=
  (Cat.Hom.toNatIso (modificationAt (witness K P Q γ h X) ⟨a.as.unop⟩)).app s

local notation "legIsoAt" => link K P Q γ h

theorem linkCell {s r : K.obj a ⟶ X} (m : s ⟶ r) :
    P.map₂ m ▷ (realized).app X ≫ (legIsoAt a r).hom = (legIsoAt a s).hom ≫ γ.app a ◁ Q.map₂ m :=
  ((witness K P Q γ h X).hom.as.app ⟨a.as.unop⟩).toNatTrans.naturality m

theorem linkPre (p : a ⟶ b) (s : K.obj b ⟶ X) :
    (legIsoAt a (K.map p ≫ s)).hom ≫ γ.app a ◁ (Q.mapComp (K.map p) s).hom ≫
      (α_ (γ.app a) (Q.map (K.map p)) (Q.map s)).inv ≫
      (γ.naturality p).inv ▷ Q.map s ≫ (α_ (P.map (K.map p)) (γ.app b) (Q.map s)).hom =
    (P.mapComp (K.map p) s).hom ▷ (realized).app X ≫
      (α_ (P.map (K.map p)) (P.map s) ((realized).app X)).hom ≫ P.map (K.map p) ◁ (legIsoAt b s).hom := by
  let f : LocallyDiscrete.mk b.as.unop ⟶ LocallyDiscrete.mk a.as.unop := p.as.unop.toLoc
  have e := congrArg (fun v => v.toNatTrans.app s)
    ((witness K P Q γ h X).hom.as.naturality f)
  let r := K.map p
  change (legIsoAt a (r ≫ s)).hom ≫ (𝟙 _ ≫ γ.app a ◁ (Q.mapComp r s).hom ≫ 𝟙 _ ≫
      ((α_ (γ.app a) (Q.map r) (Q.map s)).inv ≫ (γ.naturality p).inv ▷ Q.map s ≫
        (α_ (P.map r) (γ.app b) (Q.map s)).hom) ≫ 𝟙 _) =
    (𝟙 _ ≫ (P.mapComp r s).hom ▷ (realized).app X ≫ 𝟙 _ ≫
      (α_ (P.map r) (P.map s) ((realized).app X)).hom ≫ 𝟙 _) ≫ P.map r ◁ (legIsoAt b s).hom at e
  simp only [Category.id_comp, Category.comp_id, Category.assoc] at e
  exact e

theorem linkPost (s : K.obj a ⟶ X) (f : X ⟶ Y) :
    P.map s ◁ ((realized).naturality f).hom ≫
      (α_ (P.map s) ((realized).app X) (Q.map f)).inv ≫ (legIsoAt a s).hom ▷ Q.map f ≫
      (α_ (γ.app a) (Q.map s) (Q.map f)).hom ≫ γ.app a ◁ (Q.mapComp s f).inv =
    (α_ (P.map s) (P.map f) ((realized).app Y)).inv ≫ (P.mapComp s f).inv ▷ (realized).app Y ≫
      (legIsoAt a (s ≫ f)).hom := by
  have d := liftSquare (nerve K) (nerve (K.comp P)) P (outgoing K P) Q (inputStrong K P Q γ) h f
  rw [DependentOriginationEtaV54.squareIff] at d
  have e := congrArg (fun v : nativeLegs K P X ≫ (nerve (K.comp P)).map (P.map f ≫ (realized).app Y) ⟶
      (𝟙 ((nerve K).obj X) ≫ (nerve K).map f) ≫ input K P Q γ Y =>
    (v.as.app ⟨a.as.unop⟩).toNatTrans.app s) d
  let u := (realized).app X
  let v := (realized).app Y
  let r := γ.app a
  change P.map s ◁ ((realized).naturality f).hom ≫
    (((α_ (P.map s) u (Q.map f)).inv ≫ 𝟙 _) ≫ 𝟙 _ ≫ ((legIsoAt a s).hom ≫ 𝟙 _) ▷ Q.map f ≫
      𝟙 _ ≫ ((((𝟙 _ ≫ (α_ r (Q.map s) (Q.map f)).hom) ≫ 𝟙 _) ≫ r ◁ (Q.mapComp s f).inv) ≫ 𝟙 _) ≫ 𝟙 _) =
    (((α_ (P.map s) (P.map f) v).inv ≫ 𝟙 _) ≫ 𝟙 _ ≫ (P.mapComp s f).inv ▷ v ≫
      𝟙 _ ≫ ((legIsoAt a (s ≫ f)).hom ≫ 𝟙 _) ≫ 𝟙 _) ≫ r ◁ Q.map₂ (𝟙 (s ≫ f) ≫ 𝟙 _) at e
  dsimp only [r] at e
  simp only [Category.comp_id, Category.id_comp, Q.map₂_id, whiskerLeft_id, Category.assoc] at e
  exact e

def recoveryAt (a : LocallyDiscrete Iᵒᵖ) : (realized).app (K.obj a) ≅ γ.app a :=
  (λ_ _).symm ≪≫ whiskerRightIso (P.mapId (K.obj a)).symm _ ≪≫
    legIsoAt a (𝟙 (K.obj a)) ≪≫ whiskerLeftIso _ (Q.mapId (K.obj a)) ≪≫ (ρ_ _)

theorem recoveryPost (f : K.obj a ⟶ Y) :
    ((realized).naturality f).hom ≫ (recoveryAt K P Q γ h a).hom ▷ Q.map f =
      (legIsoAt a f).hom := by
  let x := K.obj a
  let r := γ.app a
  let t := (realized).app Y
  let l := (realized).app x
  let d := (legIsoAt a (𝟙 x)).hom
  let n := ((realized).naturality f).hom
  let j := (α_ (P.map (𝟙 x)) (P.map f) t).inv ≫ (P.mapComp (𝟙 x) f).inv ▷ t
  apply (cancel_epi (j ≫ P.map₂ (λ_ f).hom ▷ t)).mp
  rw [Category.assoc j, Category.assoc j, linkCell K P Q γ h]
  conv_rhs =>
    rw [← Category.assoc j]
    lhs
    unfold j
    rw [Category.assoc, ← linkPost K P Q γ h (a := a) (𝟙 (K.obj a)) f]
  simp only [j, x, recoveryAt, Iso.trans_hom, Iso.symm_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    P.map₂_left_unitor, Q.map₂_left_unitor, Category.assoc,
    comp_whiskerRight, whiskerLeft_comp, inv_hom_whiskerRight_assoc, whiskerLeft_inv_hom_assoc]
  calc
    _ = (P.mapId x).hom ▷ (P.map f ≫ t) ≫ 𝟙 (P.obj x) ◁ n ≫
        (α_ (𝟙 (P.obj x)) l (Q.map f)).inv ≫ (P.mapId x).inv ▷ l ▷ Q.map f ≫
        d ▷ Q.map f ≫ (α_ r (Q.map (𝟙 x)) (Q.map f)).hom ≫
        r ◁ ((Q.mapId x).hom ▷ Q.map f) ≫ r ◁ (λ_ (Q.map f)).hom := by bicategory
    _ = P.map (𝟙 x) ◁ n ≫ (α_ (P.map (𝟙 x)) l (Q.map f)).inv ≫
        ((P.mapId x).hom ≫ (P.mapId x).inv) ▷ l ▷ Q.map f ≫
        d ▷ Q.map f ≫ (α_ r (Q.map (𝟙 x)) (Q.map f)).hom ≫
        r ◁ ((Q.mapId x).hom ▷ Q.map f) ≫ r ◁ (λ_ (Q.map f)).hom := by
      rw [← whisker_exchange_assoc (P.mapId x).hom n]
      bicategory
    _ = _ := by
      rw [Iso.hom_inv_id, id_whiskerRight, id_whiskerRight, Category.id_comp]

theorem recoveryPre (p : a ⟶ b) :
    P.map (K.map p) ◁ (recoveryAt K P Q γ h b).hom ≫ (γ.naturality p).hom =
      (legIsoAt a (K.map p)).hom := by
  let x := K.obj b
  let r := K.map p
  let t := (realized).app x
  let i := (γ.naturality p).inv
  let u := γ.app a
  let v := γ.app b
  apply (cancel_mono (γ.naturality p).inv).mp
  rw [Category.assoc, Iso.hom_inv_id, Category.comp_id]
  symm
  apply (cancel_epi (P.map₂ (ρ_ r).hom ▷ t)).mp
  rw [← Category.assoc, linkCell K P Q γ h]
  calc
    _ = ((legIsoAt a (r ≫ 𝟙 x)).hom ≫ u ◁ (Q.mapComp r (𝟙 x)).hom ≫
        (α_ u (Q.map r) (Q.map (𝟙 x))).inv ≫ i ▷ Q.map (𝟙 x) ≫
        (α_ (P.map r) v (Q.map (𝟙 x))).hom) ≫
        P.map r ◁ (v ◁ (Q.mapId x).hom ≫ (ρ_ v).hom) := by
      rw [Q.map₂_right_unitor]
      calc
        _ = (legIsoAt a (r ≫ 𝟙 x)).hom ≫ u ◁ (Q.mapComp r (𝟙 x)).hom ≫
            (α_ u (Q.map r) (Q.map (𝟙 x))).inv ≫
            (u ≫ Q.map r) ◁ (Q.mapId x).hom ≫ i ▷ 𝟙 (Q.obj x) ≫
            (ρ_ (P.map r ≫ v)).hom := by bicategory
        _ = _ := by
          erw [whisker_exchange_assoc i (Q.mapId x).hom]
          bicategory
    _ = _ := by
      dsimp only [i, u, v, r, x]
      rw [linkPre K P Q γ h p, P.map₂_right_unitor]
      simp only [recoveryAt, Iso.trans_hom, Iso.symm_hom, whiskerRightIso_hom, whiskerLeftIso_hom]
      calc
        _ = (P.mapComp (K.map p) (𝟙 (K.obj b))).hom ▷ t ≫
          (α_ (P.map (K.map p)) (P.map (𝟙 (K.obj b))) t).hom ≫
          P.map (K.map p) ◁ (((P.mapId (K.obj b)).hom ≫ (P.mapId (K.obj b)).inv) ▷ t ≫
            (legIsoAt b (𝟙 (K.obj b))).hom ≫ γ.app b ◁ (Q.mapId (K.obj b)).hom ≫
            (ρ_ (γ.app b)).hom) := by rw [Iso.hom_inv_id]; bicategory
        _ = _ := by bicategory

def recoverGlobal : (probeRestriction K P Q).obj (realized) ≅ γ := by
  refine Pseudofunctor.StrongTrans.isoMk (recoveryAt K P Q γ h) ?_
  intro a b p
  exact (recoveryPre K P Q γ h p).trans (recoveryPost K P Q γ h (a := a) (K.map p)).symm

include h in
theorem restrictionEquivalence : (probeRestriction K P Q).IsEquivalence where
  full := restrictionFull K h Q
  faithful := restrictionFaithful K h Q
  essSurj := ⟨fun g => ⟨extendStrong K P Q g h, ⟨recoverGlobal K P Q g h⟩⟩⟩

end Input

section Yoneda
variable {K : Type u} [Category.{u} K] {E : Type w} [Bicategory.{u,u} E]
  (P Q : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E)
local notation "yK" => diagram Kᵒᵖ

theorem denseComparison (hc : PresheafCocont P)
    (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (Y : E) :
    (detect yK P A Y).IsEquivalence := by
  let F := (yK).comp P
  let D := detect yK P A Y
  let R := Bicategory.precomp (targetLegs F Y) (universalLeg A)
  letI : R.IsEquivalence := (densityPre (DependentOriginationEtaV19.reverseAdjunction
    (DependentOriginationEtaV52.evaluationEquivalence A)) (targetLegs F Y)).isEquivalence_functor
  let e : phi P A Y ≅ D ⋙ R := CategoryTheory.Functor.isoWhiskerLeft
    (targetAction F (P.obj A) Y)
    (Bicategory.associatorNatIsoRight (universalLeg A) (nativeLegs yK P A) (targetLegs F Y))
  letI : (D ⋙ R).IsEquivalence := (CategoryTheory.Functor.isEquivalence_iff_of_iso e).mp (phiEquiv P A Y hc)
  exact CategoryTheory.Functor.isEquivalence_of_comp_right D R

theorem yonedaRestriction (hc : PresheafCocont P) : (probeRestriction yK P Q).IsEquivalence :=
  restrictionEquivalence yK P Q (denseComparison P hc)

def homEquivalence (hc : PresheafCocont P) : (P ⟶ Q) ≌ ((yK).comp P ⟶ (yK).comp Q) := by
  letI := yonedaRestriction P Q hc
  exact (probeRestriction yK P Q).asEquivalence

theorem homEquivalence_functor (hc : PresheafCocont P) :
    (homEquivalence P Q hc).functor = probeRestriction yK P Q := rfl

def restore (hc : PresheafCocont P) (γ : (yK).comp P ⟶ (yK).comp Q) : P ⟶ Q :=
  extendStrong yK P Q γ (denseComparison P hc)

def restoreIso (hc : PresheafCocont P) (γ : (yK).comp P ⟶ (yK).comp Q) :
    (probeRestriction yK P Q).obj (restore P Q hc γ) ≅ γ :=
  recoverGlobal yK P Q γ (denseComparison P hc)

theorem modifications (hc : PresheafCocont P) :
    (probeRestriction yK P Q).Full ∧ (probeRestriction yK P Q).Faithful := by
  letI := yonedaRestriction P Q hc
  exact ⟨inferInstance, inferInstance⟩

theorem uniqueModification (hc : PresheafCocont P) {α β : P ⟶ Q}
    (m : (probeRestriction yK P Q).obj α ⟶ (probeRestriction yK P Q).obj β) :
    ∃! n : α ⟶ β, (probeRestriction yK P Q).map n = m :=
  modificationUnique yK (α := α) (β := β) m (denseComparison P hc)

end Yoneda
end
#print axioms transportedPre
#print axioms legUnit
#print axioms cancelLeg
#print axioms detect
#print axioms legValue
#print axioms legValue_square
#print axioms legValue_cell
#print axioms legMap
#print axioms legExt
#print axioms localLift
#print axioms restrictionFaithful
#print axioms modificationUnique
#print axioms restrictionFull
#print axioms arrowCell
#print axioms arrowId
#print axioms arrowPair
#print axioms component
#print axioms componentIso
#print axioms image
#print axioms liftCell
#print axioms liftSquare
#print axioms lifted
#print axioms changeLegs
#print axioms interchange
#print axioms input
#print axioms inputIso
#print axioms inputStrong
#print axioms outgoing
#print axioms extendStrong
#print axioms witness
#print axioms link
#print axioms linkCell
#print axioms linkPre
#print axioms linkPost
#print axioms recoveryAt
#print axioms recoveryPost
#print axioms recoveryPre
#print axioms recoverGlobal
#print axioms restrictionEquivalence
#print axioms denseComparison
#print axioms yonedaRestriction
#print axioms homEquivalence
#print axioms homEquivalence_functor
#print axioms restore
#print axioms restoreIso
#print axioms modifications
#print axioms uniqueModification
end KUOS.Architecture.DependentOriginationEtaV55
