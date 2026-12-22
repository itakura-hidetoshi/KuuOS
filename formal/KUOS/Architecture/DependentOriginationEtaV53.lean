import KUOS.Architecture.DependentOriginationEtaV52

/-! Free cocontinuous extension from weighted bicolimits.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV53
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
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u v w z

section Lift
variable {B : Type v} [Bicategory.{u,u} B] {E : Type w} [Bicategory.{u,u} E]
  (N : Pseudofunctor E B) (O : B → E) (d : ∀ A, A ⟶ N.obj (O A))

def comparison (A : B) (Y : E) := N.mapFunctor (O A) Y ⋙ Bicategory.precomp (N.obj Y) (d A)
variable (h : ∀ A Y, (comparison N O d A Y).IsEquivalence)

def adj (A : B) (Y : E) : (O A ⟶ Y) ≌ (A ⟶ N.obj Y) := by
  letI := h A Y
  exact (comparison N O d A Y).asEquivalence

def liftAction : PrelaxFunctor B E :=
  PrelaxFunctor.mkOfHomFunctors O fun A C =>
    Bicategory.postcomp A (d C) ⋙ (adj N O d h A (O C)).inverse

variable {A C D T : B}
def edge (p : A ⟶ C) : d A ≫ N.map ((liftAction N O d h).map p) ≅ p ≫ d C :=
  (adj N O d h A (O C)).counitIso.app (p ≫ d C)

variable {N O d}
def paste {p : A ⟶ C} {q : C ⟶ D} {x : O A ⟶ O C} {y : O C ⟶ O D}
    (i : d A ≫ N.map x ≅ p ≫ d C) (j : d C ≫ N.map y ≅ q ≫ d D) :
    d A ≫ N.map (x ≫ y) ≅ (p ≫ q) ≫ d D :=
  whiskerLeftIso (d A) (N.mapComp x y) ≪≫ (α_ _ _ _).symm ≪≫
    whiskerRightIso i (N.map y) ≪≫ (α_ _ _ _) ≪≫ whiskerLeftIso p j ≪≫ (α_ _ _ _).symm

def start (N : Pseudofunctor E B) (O : B → E) (d : ∀ A, A ⟶ N.obj (O A)) (A : B) :
    d A ≫ N.map (𝟙 (O A)) ≅ 𝟙 A ≫ d A :=
  whiskerLeftIso _ (N.mapId _) ≪≫ (ρ_ _) ≪≫ (λ_ _).symm

variable {p p' p'' : A ⟶ C} {q q' : C ⟶ D} {r : D ⟶ T}
  {x x' x'' : O A ⟶ O C} {y y' : O C ⟶ O D} {s : O D ⟶ O T}

def square (i : d A ≫ N.map x ≅ p ≫ d C) (j : d A ≫ N.map x' ≅ p' ≫ d C)
    (m : x ⟶ x') (n : p ⟶ p') : Prop :=
  (comparison N O d A (O C)).map m ≫ j.hom = i.hom ≫ n ▷ d C

theorem squareIff (i : d A ≫ N.map x ≅ p ≫ d C) (j : d A ≫ N.map x' ≅ p' ≫ d C)
    (m : x ⟶ x') (n : p ⟶ p') :
    square i j m n ↔ d A ◁ N.map₂ m ≫ j.hom = i.hom ≫ n ▷ d C := Iff.rfl

theorem slide (i : d A ≫ N.map x ≅ p ≫ d C) {U : B} {g k : N.obj (O C) ⟶ U} (m : g ⟶ k) :
    d A ◁ N.map x ◁ m ≫ (α_ (d A) (N.map x) k).inv ≫ i.hom ▷ k ≫ (α_ p (d C) k).hom =
      (α_ (d A) (N.map x) g).inv ≫ i.hom ▷ g ≫ (α_ p (d C) g).hom ≫ p ◁ d C ◁ m := by
  rw [← Category.assoc (d A ◁ N.map x ◁ m), associator_inv_naturality_right,
    Category.assoc, whisker_exchange_assoc i.hom m]
  bicategory

theorem vertical {i : d A ≫ N.map x ≅ p ≫ d C} {j : d A ≫ N.map x' ≅ p' ≫ d C}
    {k : d A ≫ N.map x'' ≅ p'' ≫ d C} {m : x ⟶ x'} {n : p ⟶ p'}
    {m' : x' ⟶ x''} {n' : p' ⟶ p''} (a : square i j m n) (b : square j k m' n') :
    square i k (m ≫ m') (n ≫ n') := by
  simp only [squareIff] at *
  rw [N.map₂_comp, whiskerLeft_comp, comp_whiskerRight, Category.assoc, b,
    ← Category.assoc, a, Category.assoc]

theorem leftPaste (i : d A ≫ N.map x ≅ p ≫ d C) {j : d C ≫ N.map y ≅ q ≫ d D}
    {k : d C ≫ N.map y' ≅ q' ≫ d D} {m : y ⟶ y'} {n : q ⟶ q'} (a : square j k m n) :
    square (paste i j) (paste i k) (x ◁ m) (p ◁ n) := by
  simp only [squareIff] at *
  simp only [paste, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom, Iso.symm_hom,
    N.map₂_whisker_left, whiskerLeft_comp, Category.assoc, whiskerLeft_inv_hom_assoc]
  have e := slide i (N.map₂ m)
  calc
    _ = d A ◁ (N.mapComp x y).hom ≫
        (d A ◁ N.map x ◁ N.map₂ m ≫ (α_ _ _ _).inv ≫ i.hom ▷ N.map y' ≫
        (α_ p (d C) (N.map y')).hom) ≫ p ◁ k.hom ≫ (α_ _ _ _).inv := by bicategory
    _ = d A ◁ (N.mapComp x y).hom ≫ (α_ _ _ _).inv ≫ i.hom ▷ N.map y ≫ (α_ _ _ _).hom ≫
        p ◁ (d C ◁ N.map₂ m ≫ k.hom) ≫ (α_ _ _ _).inv := by rw [e]; bicategory
    _ = _ := by rw [a]; bicategory

theorem rightPaste {i : d A ≫ N.map x ≅ p ≫ d C} {j : d A ≫ N.map x' ≅ p' ≫ d C}
    {m : x ⟶ x'} {n : p ⟶ p'} (a : square i j m n) (k : d C ≫ N.map y ≅ q ≫ d D) :
    square (paste i k) (paste j k) (m ▷ y) (n ▷ q) := by
  simp only [squareIff] at *
  simp only [paste, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom, Iso.symm_hom,
    N.map₂_whisker_right, whiskerLeft_comp, Category.assoc, whiskerLeft_inv_hom_assoc]
  calc
    _ = d A ◁ (N.mapComp x y).hom ≫ (α_ _ _ _).inv ≫
        (d A ◁ N.map₂ m ≫ j.hom) ▷ N.map y ≫ (α_ _ _ _).hom ≫
        p' ◁ k.hom ≫ (α_ _ _ _).inv := by bicategory
    _ = d A ◁ (N.mapComp x y).hom ≫ (α_ _ _ _).inv ≫ i.hom ▷ N.map y ≫
        (α_ p (d C) (N.map y)).hom ≫ n ▷ (d C ≫ N.map y) ≫ p' ◁ k.hom ≫
        (α_ _ _ _).inv := by rw [a]; bicategory
    _ = _ := by rw [← whisker_exchange_assoc n k.hom]; bicategory

theorem assocPaste (i : d A ≫ N.map x ≅ p ≫ d C) (j : d C ≫ N.map y ≅ q ≫ d D)
    (k : d D ≫ N.map s ≅ r ≫ d T) :
    square (paste (paste i j) k) (paste i (paste j k)) (α_ x y s).hom (α_ p q r).hom := by
  rw [squareIff]
  simp only [paste, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom, Iso.symm_hom,
    N.map₂_associator, whiskerLeft_comp, comp_whiskerRight, Category.assoc,
    whiskerLeft_inv_hom_assoc]
  have e := slide i (N.mapComp y s).inv
  rw [← Category.assoc (i.hom ▷ N.map (y ≫ s)),
    ← Category.assoc (α_ (d A) (N.map x) (N.map (y ≫ s))).inv,
    ← Category.assoc (d A ◁ N.map x ◁ (N.mapComp y s).inv), e]
  simp only [Category.assoc]
  rw [← Category.assoc (p ◁ d C ◁ (N.mapComp y s).inv), ← whiskerLeft_comp,
    whiskerLeft_inv_hom, whiskerLeft_id, Category.id_comp]
  bicategory

theorem leftUnitPaste (i : d A ≫ N.map x ≅ p ≫ d C) :
    square (paste (start N O d A) i) i (λ_ x).hom (λ_ p).hom := by
  rw [squareIff]
  simp only [paste, start, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    Iso.symm_hom, N.map₂_left_unitor]
  bicategory

theorem rightUnitPaste (i : d A ≫ N.map x ≅ p ≫ d C) :
    square (paste i (start N O d C)) i (ρ_ x).hom (ρ_ p).hom := by
  rw [squareIff]
  simp only [paste, start, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    Iso.symm_hom, N.map₂_right_unitor]
  calc
    _ = d A ◁ (N.mapComp x (𝟙 (O C))).hom ≫
        (d A ◁ N.map x ◁ (N.mapId (O C)).hom ≫ (α_ _ _ _).inv ≫ i.hom ▷ 𝟙 _ ≫
          (α_ p (d C) (𝟙 _)).hom) ≫ p ◁ (ρ_ (d C)).hom := by bicategory
    _ = _ := by rw [slide i (N.mapId (O C)).hom]; bicategory

variable (N O d)
def liftId (A : B) : (liftAction N O d h).map (𝟙 A) ≅ 𝟙 (O A) := by
  letI := h A (O A)
  exact (comparison N O d A (O A)).preimageIso
    (edge N O d h (𝟙 A) ≪≫ (start N O d A).symm)

def liftComp (p : A ⟶ C) (q : C ⟶ D) :
    (liftAction N O d h).map (p ≫ q) ≅ (liftAction N O d h).map p ≫ (liftAction N O d h).map q := by
  letI := h A (O D)
  exact (comparison N O d A (O D)).preimageIso
    (edge N O d h (p ≫ q) ≪≫ (paste (edge N O d h p) (edge N O d h q)).symm)

theorem cellSquare {p q : A ⟶ C} (m : p ⟶ q) :
    square (edge N O d h p) (edge N O d h q) ((liftAction N O d h).map₂ m) m :=
  (adj N O d h A (O C)).counitIso.hom.naturality (m ▷ d C)

theorem idSquare (A : B) :
    square (edge N O d h (𝟙 A)) (start N O d A) (liftId N O d h A).hom (𝟙 (𝟙 A)) := by
  letI := h A (O A)
  let F := comparison N O d A (O A)
  let i := edge N O d h (𝟙 A)
  let j := start N O d A
  change F.map (F.preimage (i ≪≫ j.symm).hom) ≫ j.hom = i.hom ≫ 𝟙 (𝟙 A) ▷ d A
  rw [F.map_preimage]
  simp only [Iso.trans_hom, Iso.symm_hom, Category.assoc, Iso.inv_hom_id, id_whiskerRight]

theorem compSquare (p : A ⟶ C) (q : C ⟶ D) :
    square (edge N O d h (p ≫ q)) (paste (edge N O d h p) (edge N O d h q))
      (liftComp N O d h p q).hom (𝟙 (p ≫ q)) := by
  letI := h A (O D)
  let F := comparison N O d A (O D)
  let i := edge N O d h (p ≫ q)
  let j := paste (edge N O d h p) (edge N O d h q)
  change F.map (F.preimage (i ≪≫ j.symm).hom) ≫ j.hom = i.hom ≫ 𝟙 (p ≫ q) ▷ d D
  rw [F.map_preimage]
  simp only [Iso.trans_hom, Iso.symm_hom, Category.assoc, Iso.inv_hom_id, id_whiskerRight]

include h in
theorem reflectSquare {i : d A ≫ N.map x ≅ p ≫ d C} {j : d A ≫ N.map x' ≅ p' ≫ d C}
    {m m' : x ⟶ x'} {n n' : p ⟶ p'} (a : square i j m n) (b : square i j m' n')
    (e : n = n') : m = m' := by
  letI := h A (O C)
  apply (comparison N O d A (O C)).map_injective
  apply (cancel_mono j.hom).mp
  subst n'
  exact a.trans b.symm

def liftOplax : OplaxFunctor B E where
  toPrelaxFunctor := liftAction N O d h
  mapId X := (liftId N O d h X).hom
  mapComp p q := (liftComp N O d h p q).hom
  mapComp_naturality_left := by
    intro X Y Z p p' m q
    exact reflectSquare N O d h
      (vertical (cellSquare N O d h (m ▷ q)) (compSquare N O d h p' q))
      (vertical (compSquare N O d h p q) (rightPaste (cellSquare N O d h m) (edge N O d h q)))
      ((Pseudofunctor.id B).toOplax.mapComp_naturality_left m q)
  mapComp_naturality_right := by
    intro X Y Z p q q' m
    exact reflectSquare N O d h
      (vertical (cellSquare N O d h (p ◁ m)) (compSquare N O d h p q'))
      (vertical (compSquare N O d h p q) (leftPaste (edge N O d h p) (cellSquare N O d h m)))
      ((Pseudofunctor.id B).toOplax.mapComp_naturality_right p m)
  map₂_associator := by
    intro X Y Z T p q r
    exact reflectSquare N O d h
      (vertical (cellSquare N O d h (α_ p q r).hom)
        (vertical (compSquare N O d h p (q ≫ r)) (leftPaste (edge N O d h p) (compSquare N O d h q r))))
      (vertical (compSquare N O d h (p ≫ q) r)
        (vertical (rightPaste (compSquare N O d h p q) (edge N O d h r))
          (assocPaste (edge N O d h p) (edge N O d h q) (edge N O d h r))))
      ((Pseudofunctor.id B).toOplax.map₂_associator p q r)
  map₂_leftUnitor := by
    intro X Y p
    exact reflectSquare N O d h (cellSquare N O d h (λ_ p).hom)
      (vertical (compSquare N O d h (𝟙 X) p)
        (vertical (rightPaste (idSquare N O d h X) (edge N O d h p)) (leftUnitPaste (edge N O d h p))))
      ((Pseudofunctor.id B).toOplax.map₂_leftUnitor p)
  map₂_rightUnitor := by
    intro X Y p
    exact reflectSquare N O d h (cellSquare N O d h (ρ_ p).hom)
      (vertical (compSquare N O d h p (𝟙 Y))
        (vertical (leftPaste (edge N O d h p) (idSquare N O d h Y)) (rightUnitPaste (edge N O d h p))))
      ((Pseudofunctor.id B).toOplax.map₂_rightUnitor p)

def leftLift : Pseudofunctor B E :=
  Pseudofunctor.mkOfOplax (liftOplax N O d h)
    { mapIdIso := liftId N O d h
      mapCompIso := liftComp N O d h
      mapIdIso_hom := by intro X; rfl
      mapCompIso_hom := by intro X Y Z p q; rfl }


def liftUnit : Pseudofunctor.StrongTrans (Pseudofunctor.id B) ((leftLift N O d h).comp N) where
  app := d
  naturality p := (edge N O d h p).symm
  naturality_naturality {A C p q} m := by
    have a := cellSquare N O d h m
    rw [squareIff] at a
    change m ▷ d C ≫ (edge N O d h q).inv =
      (edge N O d h p).inv ≫ d A ◁ N.map₂ ((liftAction N O d h).map₂ m)
    apply (cancel_epi (edge N O d h p).hom).mp
    rw [Iso.hom_inv_id_assoc, ← Category.assoc, ← a, Category.assoc, Iso.hom_inv_id, Category.comp_id]
  naturality_id A := by
    have a := idSquare N O d h A
    rw [squareIff] at a
    apply (cancel_epi (edge N O d h (𝟙 A)).hom).mp
    simp only [start, Iso.trans_hom, Iso.symm_hom, whiskerLeftIso_hom, id_whiskerRight,
      Category.comp_id] at a
    change (edge N O d h (𝟙 A)).hom ≫ (edge N O d h (𝟙 A)).inv ≫
        d A ◁ (N.map₂ (liftId N O d h A).hom ≫ (N.mapId _).hom) =
      (edge N O d h (𝟙 A)).hom ≫ 𝟙 (𝟙 A) ▷ d A ≫ (λ_ _).hom ≫ (ρ_ _).inv
    rw [Iso.hom_inv_id_assoc, ← a]
    simp only [whiskerLeft_comp, id_whiskerRight, Category.assoc, Category.id_comp,
      Iso.inv_hom_id_assoc, Iso.hom_inv_id, Category.comp_id]
  naturality_comp {A C D} p q := by
    have a := compSquare N O d h p q
    rw [squareIff] at a
    rw [id_whiskerRight, Category.comp_id] at a
    let x := (liftAction N O d h).map p
    let y := (liftAction N O d h).map q
    let i := edge N O d h p
    let j := edge N O d h q
    change (edge N O d h (p ≫ q)).inv ≫
        d A ◁ (N.map₂ (liftComp N O d h p q).hom ≫ (N.mapComp x y).hom) =
      𝟙 (p ≫ q) ▷ d D ≫ (α_ p q (d D)).hom ≫ p ◁ j.inv ≫
        (α_ p (d C) (N.map y)).inv ≫ i.inv ▷ N.map y ≫ (α_ _ _ _).hom
    apply (cancel_epi (edge N O d h (p ≫ q)).hom).mp
    rw [Iso.hom_inv_id_assoc, ← a]
    dsimp only [x, y, i, j]
    simp only [paste, Iso.trans_hom, Iso.symm_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
      Category.assoc, Iso.inv_hom_id_assoc, Iso.hom_inv_id_assoc, Iso.inv_hom_id,
      Category.comp_id, whiskerLeft_hom_inv_assoc, hom_inv_whiskerRight_assoc, id_whiskerRight, Category.id_comp, whiskerLeft_comp]
end Lift

section Weights
variable {L : Type u} [Category.{u} L] {E : Type w} [Bicategory.{u,u} E]
  (F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) E)

def restriction : Pseudofunctor (Pseudofunctor Eᵒᵖ Cat.{u,u}) (Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) where
  obj X := (targetProbes F).comp X
  map {X Y} := (probeRestriction (targetProbes F) X Y).obj
  map₂ {X Y} := (probeRestriction (targetProbes F) X Y).map
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := rfl
  map₂_whisker_left _ _ := by
    intro h' η
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_whisker_right _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_associator _ _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Bicategory.id_whiskerRight, Category.id_comp]
    erw [Bicategory.whiskerLeft_id, Category.id_comp, Category.comp_id]
    rfl
  map₂_left_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.id_whiskerRight, Category.id_comp]
    rfl
  map₂_right_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.whiskerLeft_id, Category.id_comp]
    rfl


def nerve : Pseudofunctor E (Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) :=
  Bicategory.yoneda.comp (restriction F)

def HasWeights : Prop :=
  ∀ A : Pseudofunctor (LocallyDiscrete L) Cat.{u,u},
    ∃ X : E, ∃ c : A ⟶ targetLegs F X, NativeUniversal F A X c

variable (hw : HasWeights F)
def weighted (A : Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) := Classical.choose (hw A)

def injections (A : Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) :
    A ⟶ (nerve F).obj (weighted F hw A) :=
  Classical.choose (Classical.choose_spec (hw A))

theorem weightedUniversal (A : Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) (Y : E) :
    (comparison (nerve F) (weighted F hw) (injections F hw) A Y).IsEquivalence :=
  Classical.choose_spec (Classical.choose_spec (hw A)) Y

def extension := leftLift (nerve F) (weighted F hw) (injections F hw) (weightedUniversal F hw)
def extensionUnit := liftUnit (nerve F) (weighted F hw) (injections F hw) (weightedUniversal F hw)

def recoverAt (x : L) : F.obj ⟨op x⟩ ⟶ (extension F hw).obj (rep x) :=
  (repEvaluation x _).obj (injections F hw (rep x))

theorem recoveryTest (x : L) (Y : E) :
    (Bicategory.precomp Y (recoverAt F hw x)).IsEquivalence := by
  letI := weightedUniversal F hw (rep x) Y
  letI := (repEquivalence x (targetLegs F Y)).isEquivalence_functor
  exact (inferInstanceAs ((comparison (nerve F) (weighted F hw) (injections F hw) (rep x) Y ⋙
    (repEquivalence x (targetLegs F Y)).functor).IsEquivalence))

theorem recoverInvertible (x : L) : InvertibleArrow (recoverAt F hw x) :=
  (twoTargets _).mpr ⟨recoveryTest F hw x _, recoveryTest F hw x _⟩

end Weights

section Preservation
variable {B : Type v} [Bicategory.{u,u} B] {E : Type w} [Bicategory.{u,u} E]
  {I : Type u} [Category.{u} I] (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) B)
  (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}) (X : B) (c : P ⟶ targetLegs F X)

theorem changePost {D D' : Pseudofunctor (LocallyDiscrete Iᵒᵖ) B} (e : D = D')
    (T Y : B) (a : targetLegs F X ⟶ targetLegs D T) (b : targetLegs F X ⟶ targetLegs D' T)
    (ha : HEq a.app b.app) (hn : HEq (@a.naturality) (@b.naturality))
    {U : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}} (r : targetLegs D Y ⟶ U)
    {Q : Type u} [Category.{u} Q] (H : Q ⥤ (T ⟶ Y))
    (h : (H ⋙ coneTest D P T (c ≫ a) Y ⋙ Bicategory.postcomp P r).IsEquivalence) :
    ∃ s : targetLegs D' Y ⟶ U, HEq r.app s.app ∧
      (H ⋙ coneTest D' P T (c ≫ b) Y ⋙ Bicategory.postcomp P s).IsEquivalence := by
  subst D'
  have extData (p q : Pseudofunctor.StrongTrans (targetLegs F X) (targetLegs D T))
      (i : HEq p.app q.app) (j : HEq (@p.naturality) (@q.naturality)) : p = q := by
    rcases p with ⟨x, f, _, _, _⟩
    rcases q with ⟨y, g, _, _, _⟩
    change HEq x y at i
    have hi := eq_of_heq i
    subst y
    change HEq (@f) (@g) at j
    have hj := eq_of_heq j
    subst g
    rfl
  have he := extData a b ha hn
  subst b
  exact ⟨r, HEq.rfl, h⟩

variable (V : Pseudofunctor B E) (G : Pseudofunctor E B)
  (t : Pseudofunctor.StrongTrans (Pseudofunctor.id B) (V.comp G))
  (ht : ∀ A Y, (G.mapFunctor (V.obj A) Y ⋙ Bicategory.precomp (G.obj Y) (t.app A)).IsEquivalence)

include ht in
theorem leftPreserves (hc : NativeUniversal F P X c) (Z : E) :
    (coneTest (F.comp V) P (V.obj X) (c ≫ nativeLegs F V X) Z).IsEquivalence := by
  let W := V.comp G
  let Y := G.obj Z
  let H := G.mapFunctor (V.obj X) Z
  let r := restrictLegs F (Pseudofunctor.id B) W t Y
  let R := Bicategory.precomp Y (t.app X)
  let D := coneTest (F.comp (Pseudofunctor.id B)) P X
    (c ≫ nativeLegs F (Pseudofunctor.id B) X) Y
  letI : D.IsEquivalence :=
    (localTestIff F P (Pseudofunctor.id B) X c
      (fun A C => (inferInstanceAs (𝟭 (A ⟶ C)).IsEquivalence)) Y).mp (hc Y)
  letI : (H ⋙ R).IsEquivalence := ht X Z
  have k : (H ⋙ coneTest (F.comp W) P (W.obj X) (c ≫ nativeLegs F W X) Y ⋙
      Bicategory.postcomp P r).IsEquivalence :=
    (CategoryTheory.Functor.isEquivalence_iff_of_iso
      (CategoryTheory.Functor.isoWhiskerLeft H
        (moveSquare F P (Pseudofunctor.id B) X c W t Y))).mpr
      (inferInstanceAs ((H ⋙ R) ⋙ D).IsEquivalence)
  let a := nativeLegs F V X
  let b := nativeLegs (F.comp V) G (V.obj X)
  have hn : HEq (@(nativeLegs F (V.comp G) X).naturality) (@(a ≫ b).naturality) := by
    apply heq_of_eq
    funext i j f
    apply Iso.ext
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let p := F.map (homOp f)
    change G.map₂ (V.mapComp p s).hom ≫ (G.mapComp (V.map p) (V.map s)).hom =
      𝟙 _ ≫ G.map₂ (V.mapComp p s).hom ≫ 𝟙 _ ≫ (G.mapComp (V.map p) (V.map s)).hom ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
  obtain ⟨s, hs, hk⟩ := changePost F P X c (pseudoAssocEq F V G).symm
    (G.obj (V.obj X)) Y (nativeLegs F W X) (a ≫ b) HEq.rfl hn r H k
  let M := nativeLegs (F.comp V) G Z
  have hm : ∀ i, ((M ≫ s).app i).toFunctor.IsEquivalence := by
    intro i
    have er : r.app = s.app := eq_of_heq hs
    change ((M.app i ≫ s.app i).toFunctor).IsEquivalence
    rw [← er]
    exact ht (F.obj ⟨op i.as⟩) Z
  letI : (Bicategory.postcomp P (M ≫ s)).IsEquivalence :=
    (densityPost P (promote (M ≫ s) hm)).isEquivalence_inverse
  let C := coneTest (F.comp V) P (V.obj X) (c ≫ a) Z
  let U := targetLegs ((F.comp V).comp G) Y
  let A := targetAction ((F.comp V).comp G) (G.obj (V.obj X)) Y
  let iso : C ⋙ Bicategory.postcomp P (M ≫ s) ≅
      H ⋙ coneTest ((F.comp V).comp G) P (G.obj (V.obj X)) (c ≫ (a ≫ b)) Y ⋙
        Bicategory.postcomp P s :=
    CategoryTheory.Functor.isoWhiskerLeft C (Bicategory.associatorNatIsoLeft P M s).symm ≪≫
    CategoryTheory.Functor.isoWhiskerRight
      (localSquare (F.comp V) P G (V.obj X) (c ≫ a) Z) (Bicategory.postcomp P s) ≪≫
    CategoryTheory.Functor.isoWhiskerRight
      (CategoryTheory.Functor.isoWhiskerLeft (H ⋙ A)
        ((Bicategory.precomposing P _ U).mapIso (α_ c a b))) (Bicategory.postcomp P s)
  letI : (C ⋙ Bicategory.postcomp P (M ≫ s)).IsEquivalence :=
    (CategoryTheory.Functor.isEquivalence_iff_of_iso iso).mpr hk
  exact Functor.isEquivalence_of_comp_right C (Bicategory.postcomp P (M ≫ s))

include ht in
theorem leftCocont : NativeCocont V := by
  intro J _ D Q A d hd Z
  exact leftPreserves D Q A d V G t ht hd Z

end Preservation

section Recovery
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
variable {L : Type u} [Category.{u} L] {E : Type w} [Bicategory.{u,u} E]
  (F G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) E)
  (t : Pseudofunctor.StrongTrans (diagram L) (G.comp (nerve F)))
  {a b c : LocallyDiscrete Lᵒᵖ}

def value (a : LocallyDiscrete Lᵒᵖ) : F.obj a ⟶ G.obj a :=
  (repEvaluation a.as.unop _).obj (t.app a)

def across (p : a ⟶ b) : value F G t a ≫ G.map p ≅ F.map p ≫ value F G t b :=
  (repEvaluation a.as.unop (targetLegs F (G.obj b))).mapIso (t.naturality p).symm ≪≫
    (repEvaluationPre (targetLegs F (G.obj b)) p.as.unop).app (t.app b)

theorem acrossId (a : LocallyDiscrete Lᵒᵖ) :
    (across F G t (𝟙 a)).hom ≫ (F.mapId a).hom ▷ value F G t a =
      value F G t a ◁ (G.mapId a).hom ≫ (ρ_ _).hom ≫ (λ_ _).inv := by
  let x := a.as.unop
  let U := targetLegs F (G.obj a)
  let e := repEvaluation x U
  let k := value F G t a
  have h := congrArg (fun m => e.map m) (reverseUnit (diagram L) (G.comp (nerve F)) t a)
  simp only [CategoryTheory.Functor.map_comp] at h
  change e.map (t.naturality (𝟙 a)).inv ≫ e.map (((diagram L).mapId a).hom ▷ t.app a) =
    (k ◁ (G.mapId a).hom ≫ ((ρ_ k).hom ≫ 𝟙 _)) ≫ 𝟙 _ ≫ 𝟙 _ at h
  have u := repEvaluationPre_id U (t.app a) ((diagram L).mapId a).hom
  change (repEvaluationPre U (𝟙 x)).hom.app (t.app a) ≫
    ((F.mapId a).hom ▷ k ≫ (λ_ k).hom) = e.map (((diagram L).mapId a).hom ▷ t.app a) at u
  change (e.map (t.naturality (𝟙 a)).inv ≫ (repEvaluationPre U (𝟙 x)).hom.app (t.app a)) ≫
    (F.mapId a).hom ▷ k = _
  apply (cancel_mono (λ_ k).hom).mp
  simp only [Category.assoc]
  rw [u, h]
  simp only [Iso.inv_hom_id, Category.comp_id, k]

theorem acrossPair (p : a ⟶ b) (q : b ⟶ c) :
    (across F G t (p ≫ q)).hom ≫ (F.mapComp p q).hom ▷ value F G t c =
      value F G t a ◁ (G.mapComp p q).hom ≫ (α_ _ _ _).inv ≫
        (across F G t p).hom ▷ G.map q ≫ (α_ _ _ _).hom ≫
        F.map p ◁ (across F G t q).hom ≫ (α_ _ _ _).inv := by
  let U := targetLegs F (G.obj c)
  let V := targetLegs F (G.obj b)
  let x := a.as.unop
  let y := b.as.unop
  let e := repEvaluation x U
  let d := repEvaluation y U
  let l := repEvaluation x V
  let i := (t.naturality p).inv
  let j := (t.naturality q).inv
  let r := (t.naturality (p ≫ q)).inv
  let m := ((diagram L).mapComp p q).hom
  let S := (nerve F).map (G.map q)
  let k := value F G t a
  let w := value F G t b
  let v := value F G t c
  let f := p.as.unop
  let g := q.as.unop
  let u := (repEvaluationPre V f).hom.app (t.app b)
  let z := (repEvaluationPre U g).hom.app (t.app c)
  let R := (repEvaluationPre U f).hom
  have h := congrArg (fun m => e.map m) (reversePair (diagram L) (G.comp (nerve F)) t p q)
  simp only [CategoryTheory.Functor.map_comp] at h
  change e.map r ≫ e.map (m ▷ t.app c) =
    (k ◁ (G.mapComp p q).hom ≫ ((α_ k (G.map p) (G.map q)).inv ≫ 𝟙 _)) ≫
      𝟙 _ ≫ l.map i ▷ G.map q ≫ 𝟙 _ ≫ e.map (repMap f ◁ j) ≫ 𝟙 _ at h
  simp only [Category.id_comp, Category.comp_id, Category.assoc] at h
  have a₁ := repEvaluationPre_comp U g f (t.app c) m
  change (repEvaluationPre U (g ≫ f)).hom.app (t.app c) ≫
      ((F.mapComp p q).hom ▷ v ≫ (α_ (F.map p) (F.map q) v).hom) =
    e.map (m ▷ t.app c) ≫ R.app (repMap g ≫ t.app c) ≫ F.map p ◁ z at a₁
  have a₂ := R.naturality j
  change e.map (repMap f ◁ j) ≫ R.app (repMap g ≫ t.app c) =
    R.app (t.app b ≫ S) ≫ F.map p ◁ d.map j at a₂
  have a₃ := repEvaluation_interchange V f (t.app b) S
  change R.app (t.app b ≫ S) = u ▷ G.map q ≫ (α_ (F.map p) w (G.map q)).hom at a₃
  change (e.map r ≫ (repEvaluationPre U (g ≫ f)).hom.app (t.app c)) ≫
      (F.mapComp p q).hom ▷ v =
    k ◁ (G.mapComp p q).hom ≫ (α_ k (G.map p) (G.map q)).inv ≫
      (l.map i ≫ u) ▷ G.map q ≫ (α_ (F.map p) w (G.map q)).hom ≫
      F.map p ◁ (d.map j ≫ z) ≫ (α_ (F.map p) (F.map q) v).inv
  apply (cancel_mono (α_ (F.map p) (F.map q) v).hom).mp
  simp only [Category.assoc]
  rw [a₁, ← Category.assoc (e.map r), h]
  simp only [Category.assoc, comp_whiskerRight, whiskerLeft_comp, Iso.inv_hom_id, Category.comp_id]
  rw [← Category.assoc (e.map (repMap f ◁ j)), a₂, a₃]
  simp only [Category.assoc]

def recoverStrong : Pseudofunctor.StrongTrans F G where
  app := value F G t
  naturality p := (across F G t p).symm
  naturality_naturality {a b p q} m := by
    obtain rfl := LocallyDiscrete.eq_of_hom m
    rw [show m = 𝟙 p from Subsingleton.elim _ _, F.map₂_id, G.map₂_id]
    simp
  naturality_id a := by
    apply (cancel_epi (across F G t (𝟙 a)).hom).mp
    simp only [Iso.symm_hom, Iso.hom_inv_id_assoc]
    rw [← Category.assoc, acrossId]
    simp only [Category.assoc, Iso.inv_hom_id_assoc, Iso.hom_inv_id, Category.comp_id]
  naturality_comp p q := by
    apply (cancel_epi (across F G t (p ≫ q)).hom).mp
    simp only [Iso.symm_hom, Iso.hom_inv_id_assoc]
    rw [← Category.assoc, acrossPair]
    simp only [Category.assoc, Iso.inv_hom_id_assoc, Iso.hom_inv_id_assoc,
      hom_inv_whiskerRight_assoc, whiskerLeft_hom_inv_assoc, Iso.inv_hom_id, Category.comp_id]

variable (hw : HasWeights F)

def restrictedUnit : Pseudofunctor.StrongTrans (diagram L) (((diagram L).comp (extension F hw)).comp (nerve F)) where
  app a := (extensionUnit F hw).app ((diagram L).obj a)
  naturality p := (extensionUnit F hw).naturality ((diagram L).map p)
  naturality_naturality m := (extensionUnit F hw).naturality_naturality ((diagram L).map₂ m)
  naturality_id a := by
    have h := (StrongTransPrecomposition.strongTrans (diagram L) (extensionUnit F hw)).naturality_id a
    have e : (((diagram L).comp (Pseudofunctor.id _)).mapId a).hom =
        ((diagram L).mapId a).hom := Category.comp_id _
    rw [e] at h
    rw [TripleComparison.mapId_hom (diagram L) (extension F hw) (nerve F) a]
    exact h
  naturality_comp p q := by
    have h := (StrongTransPrecomposition.strongTrans (diagram L) (extensionUnit F hw)).naturality_comp p q
    have e : (((diagram L).comp (Pseudofunctor.id _)).mapComp p q).hom =
        ((diagram L).mapComp p q).hom := Category.comp_id _
    rw [e] at h
    rw [TripleComparison.mapComp_hom (diagram L) (extension F hw) (nerve F) p q]
    exact h

def yonedaRecovery : Bicategory.Equivalence F ((diagram L).comp (extension F hw)) :=
  assemble (recoverStrong F _ (restrictedUnit F hw))
    (fun a => recoverInvertible F hw a.as.unop)

theorem extensionCocont : NativeCocont (extension F hw) :=
  leftCocont (extension F hw) (nerve F) (extensionUnit F hw) (weightedUniversal F hw)
end Recovery

section Site
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV51
variable {K : Type u} [Category.{u} K] {E : Type w} [Bicategory.{u,u} E]
  (F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E) (hw : HasWeights F)
  (J : GrothendieckTopology K) (hi : ∀ {X Y : K} (p : X ⟶ Y), IsIso p)

def admissible : Prop := ∀ Y : E, (targetLegs F Y).IsStack J

theorem extensionPreserves : PresheafCocont (extension F hw) :=
  extensionCocont F hw

theorem admissibleIff : admissible F J ↔ InvertsUnits J hi (extension F hw) := by
  rw [emptyGeneratorTest _ J hi (extensionPreserves F hw)]
  apply forall_congr'
  intro Y
  rw [groupoidStackTest _ J hi]
  apply forall_congr'
  intro x
  apply forall_congr'
  intro _
  let e := densityPre (atObject (yonedaRecovery F hw) ⟨op (op x)⟩) Y
  exact ⟨fun ⟨i⟩ => ⟨e.trans i⟩, fun ⟨i⟩ => ⟨e.symm.trans i⟩⟩

theorem stackExtensionExists (ha : admissible F J) :
    ∃ T : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E,
      NativeCocont T ∧ Nonempty (Bicategory.Equivalence (extension F hw)
        ((reflector.{u,u,u,u} J hi).comp T)) :=
  (cocontFactorIff J hi E _).mp ⟨(admissibleIff F hw J hi).mp ha, extensionPreserves F hw⟩

end Site
end
#print axioms comparison
#print axioms adj
#print axioms liftAction
#print axioms edge
#print axioms paste
#print axioms start
#print axioms square
#print axioms squareIff
#print axioms slide
#print axioms vertical
#print axioms leftPaste
#print axioms rightPaste
#print axioms assocPaste
#print axioms leftUnitPaste
#print axioms rightUnitPaste
#print axioms liftId
#print axioms liftComp
#print axioms cellSquare
#print axioms idSquare
#print axioms compSquare
#print axioms reflectSquare
#print axioms liftOplax
#print axioms leftLift
#print axioms liftUnit
#print axioms restriction
#print axioms nerve
#print axioms HasWeights
#print axioms weighted
#print axioms injections
#print axioms weightedUniversal
#print axioms extension
#print axioms extensionUnit
#print axioms recoverAt
#print axioms recoveryTest
#print axioms recoverInvertible
#print axioms changePost
#print axioms leftPreserves
#print axioms leftCocont
#print axioms value
#print axioms across
#print axioms acrossId
#print axioms acrossPair
#print axioms recoverStrong
#print axioms restrictedUnit
#print axioms yonedaRecovery
#print axioms extensionCocont
#print axioms admissible
#print axioms extensionPreserves
#print axioms admissibleIff
#print axioms stackExtensionExists
end KUOS.Architecture.DependentOriginationEtaV53
