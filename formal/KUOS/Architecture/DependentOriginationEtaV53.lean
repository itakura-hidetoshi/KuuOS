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
  d A ◁ N.map₂ m ≫ j.hom = i.hom ≫ n ▷ d C

theorem vertical {i : d A ≫ N.map x ≅ p ≫ d C} {j : d A ≫ N.map x' ≅ p' ≫ d C}
    {k : d A ≫ N.map x'' ≅ p'' ≫ d C} {m : x ⟶ x'} {n : p ⟶ p'}
    {m' : x' ⟶ x''} {n' : p' ⟶ p''} (a : square i j m n) (b : square j k m' n') :
    square i k (m ≫ m') (n ≫ n') := by
  unfold square at *
  rw [N.map₂_comp, whiskerLeft_comp, comp_whiskerRight, Category.assoc, b,
    ← Category.assoc, a, Category.assoc]

theorem leftPaste (i : d A ≫ N.map x ≅ p ≫ d C) {j : d C ≫ N.map y ≅ q ≫ d D}
    {k : d C ≫ N.map y' ≅ q' ≫ d D} {m : y ⟶ y'} {n : q ⟶ q'} (a : square j k m n) :
    square (paste i j) (paste i k) (x ◁ m) (p ◁ n) := by
  unfold square at *
  simp only [paste, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom, Iso.symm_hom,
    N.map₂_whisker_left, whiskerLeft_comp, Category.assoc, whiskerLeft_inv_hom_assoc]
  calc
    _ = d A ◁ (N.mapComp x y).hom ≫ (α_ _ _ _).inv ≫ i.hom ▷ N.map y ≫ (α_ _ _ _).hom ≫
        p ◁ (d C ◁ N.map₂ m ≫ k.hom) ≫ (α_ _ _ _).inv := by bicategory
    _ = _ := by rw [a]; bicategory

theorem rightPaste {i : d A ≫ N.map x ≅ p ≫ d C} {j : d A ≫ N.map x' ≅ p' ≫ d C}
    {m : x ⟶ x'} {n : p ⟶ p'} (a : square i j m n) (k : d C ≫ N.map y ≅ q ≫ d D) :
    square (paste i k) (paste j k) (m ▷ y) (n ▷ q) := by
  unfold square at *
  simp only [paste, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom, Iso.symm_hom,
    N.map₂_whisker_right, whiskerLeft_comp, Category.assoc, whiskerLeft_inv_hom_assoc]
  calc
    _ = d A ◁ (N.mapComp x y).hom ≫ (α_ _ _ _).inv ≫
        (d A ◁ N.map₂ m ≫ j.hom) ▷ N.map y ≫ (α_ _ _ _).hom ≫
        p' ◁ k.hom ≫ (α_ _ _ _).inv := by bicategory
    _ = _ := by rw [a]; bicategory

theorem assocPaste (i : d A ≫ N.map x ≅ p ≫ d C) (j : d C ≫ N.map y ≅ q ≫ d D)
    (k : d D ≫ N.map s ≅ r ≫ d T) :
    square (paste (paste i j) k) (paste i (paste j k)) (α_ x y s).hom (α_ p q r).hom := by
  unfold square
  simp only [paste, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom, Iso.symm_hom,
    N.map₂_associator, whiskerLeft_comp, comp_whiskerRight, Category.assoc,
    whiskerLeft_inv_hom_assoc, Iso.inv_hom_id_assoc]
  bicategory

theorem leftUnitPaste (i : d A ≫ N.map x ≅ p ≫ d C) :
    square (paste (start N O d A) i) i (λ_ x).hom (λ_ p).hom := by
  unfold square
  simp only [paste, start, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    Iso.symm_hom, N.map₂_left_unitor]
  bicategory

theorem rightUnitPaste (i : d A ≫ N.map x ≅ p ≫ d C) :
    square (paste i (start N O d C)) i (ρ_ x).hom (ρ_ p).hom := by
  unfold square
  simp only [paste, start, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    Iso.symm_hom, N.map₂_right_unitor]
  bicategory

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
    unfold square at a
    change m ▷ d C ≫ (edge N O d h q).inv =
      (edge N O d h p).inv ≫ d A ◁ N.map₂ ((liftAction N O d h).map₂ m)
    apply (cancel_epi (edge N O d h p).hom).mp
    rw [Iso.hom_inv_id_assoc, ← Category.assoc, ← a, Category.assoc, Iso.hom_inv_id, Category.comp_id]
  naturality_id A := by
    have a := idSquare N O d h A
    unfold square at a
    apply (cancel_epi (edge N O d h (𝟙 A)).hom).mp
    simp only [start, Iso.trans_hom, Iso.symm_hom, whiskerLeftIso_hom, id_whiskerRight,
      Category.assoc, Category.comp_id] at a
    change (edge N O d h (𝟙 A)).hom ≫ (edge N O d h (𝟙 A)).inv ≫
        d A ◁ (N.map₂ (liftId N O d h A).hom ≫ (N.mapId _).hom) =
      (edge N O d h (𝟙 A)).hom ≫ 𝟙 (𝟙 A) ▷ d A ≫ (λ_ _).hom ≫ (ρ_ _).inv
    rw [Iso.hom_inv_id_assoc, ← a]
    simp only [whiskerLeft_comp, id_whiskerRight, Category.assoc, Category.id_comp,
      Iso.inv_hom_id_assoc, Iso.hom_inv_id, Category.comp_id]
  naturality_comp {A C D} p q := by
    have a := compSquare N O d h p q
    unfold square at a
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
    simp only [paste, Iso.trans_hom, Iso.symm_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
      Category.assoc, Iso.inv_hom_id_assoc, whiskerLeft_hom_inv_assoc,
      hom_inv_whiskerRight_assoc, id_whiskerRight, Category.id_comp, whiskerLeft_comp]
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
end
#print axioms comparison
#print axioms adj
#print axioms liftAction
#print axioms edge
#print axioms paste
#print axioms start
#print axioms square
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
end KUOS.Architecture.DependentOriginationEtaV53
