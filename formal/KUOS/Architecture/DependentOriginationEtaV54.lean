import KUOS.Architecture.DependentOriginationEtaV53

/-! Recovery of a cocontinuous pseudofunctor from its Yoneda restriction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV54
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
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u v w z


section Mixed
variable {B : Type v} [Bicategory.{u,u} B] {E : Type w} [Bicategory.{u,u} E]
  (N : Pseudofunctor E B)

-- Transport the V53 pasting laws to legs with independent representing objects.
variable {A C D T : B} {X Y Z W : E} {a : A ⟶ N.obj X} {b : C ⟶ N.obj Y}
  {c : D ⟶ N.obj Z} {d : T ⟶ N.obj W}
  {p p' p'' : A ⟶ C} {q q' : C ⟶ D} {r : D ⟶ T}
  {x x' x'' : X ⟶ Y} {y y' : Y ⟶ Z} {s : Z ⟶ W}

def paste (i : a ≫ N.map x ≅ p ≫ b) (j : b ≫ N.map y ≅ q ≫ c) :
    a ≫ N.map (x ≫ y) ≅ (p ≫ q) ≫ c :=
  whiskerLeftIso a (N.mapComp x y) ≪≫ (α_ _ _ _).symm ≪≫
    whiskerRightIso i (N.map y) ≪≫ (α_ _ _ _) ≪≫ whiskerLeftIso p j ≪≫ (α_ _ _ _).symm

def start (a : A ⟶ N.obj X) : a ≫ N.map (𝟙 X) ≅ 𝟙 A ≫ a :=
  whiskerLeftIso _ (N.mapId _) ≪≫ (ρ_ _) ≪≫ (λ_ _).symm

def test (a : A ⟶ N.obj X) (Y : E) := N.mapFunctor X Y ⋙ Bicategory.precomp (N.obj Y) a

def square (i : a ≫ N.map x ≅ p ≫ b) (j : a ≫ N.map x' ≅ p' ≫ b)
    (m : x ⟶ x') (n : p ⟶ p') : Prop :=
  (test N a Y).map m ≫ j.hom = i.hom ≫ n ▷ b

variable {N}

theorem squareIff (i : a ≫ N.map x ≅ p ≫ b) (j : a ≫ N.map x' ≅ p' ≫ b)
    (m : x ⟶ x') (n : p ⟶ p') :
    square N i j m n ↔ a ◁ N.map₂ m ≫ j.hom = i.hom ≫ n ▷ b := Iff.rfl

theorem slide (i : a ≫ N.map x ≅ p ≫ b) {U : B} {g k : N.obj Y ⟶ U} (m : g ⟶ k) :
    a ◁ N.map x ◁ m ≫ (α_ a (N.map x) k).inv ≫ i.hom ▷ k ≫ (α_ p b k).hom =
      (α_ a (N.map x) g).inv ≫ i.hom ▷ g ≫ (α_ p b g).hom ≫ p ◁ b ◁ m := by
  rw [← Category.assoc (a ◁ N.map x ◁ m), associator_inv_naturality_right,
    Category.assoc, whisker_exchange_assoc i.hom m]
  bicategory

theorem vertical {i : a ≫ N.map x ≅ p ≫ b} {j : a ≫ N.map x' ≅ p' ≫ b}
    {k : a ≫ N.map x'' ≅ p'' ≫ b} {m : x ⟶ x'} {n : p ⟶ p'}
    {m' : x' ⟶ x''} {n' : p' ⟶ p''} (h₁ : square N i j m n) (h₂ : square N j k m' n') :
    square N i k (m ≫ m') (n ≫ n') := by
  simp only [squareIff] at *
  rw [N.map₂_comp, whiskerLeft_comp, comp_whiskerRight, Category.assoc, h₂,
    ← Category.assoc, h₁, Category.assoc]

theorem leftPaste (i : a ≫ N.map x ≅ p ≫ b) {j : b ≫ N.map y ≅ q ≫ c}
    {k : b ≫ N.map y' ≅ q' ≫ c} {m : y ⟶ y'} {n : q ⟶ q'} (h₁ : square N j k m n) :
    square N (paste N i j) (paste N i k) (x ◁ m) (p ◁ n) := by
  simp only [squareIff] at *
  simp only [paste, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom, Iso.symm_hom,
    N.map₂_whisker_left, whiskerLeft_comp, Category.assoc, whiskerLeft_inv_hom_assoc]
  have e := slide (N := N) i (N.map₂ m)
  calc
    _ = a ◁ (N.mapComp x y).hom ≫
        (a ◁ N.map x ◁ N.map₂ m ≫ (α_ _ _ _).inv ≫ i.hom ▷ N.map y' ≫
        (α_ p b (N.map y')).hom) ≫ p ◁ k.hom ≫ (α_ _ _ _).inv := by bicategory
    _ = a ◁ (N.mapComp x y).hom ≫ (α_ _ _ _).inv ≫ i.hom ▷ N.map y ≫ (α_ _ _ _).hom ≫
        p ◁ (b ◁ N.map₂ m ≫ k.hom) ≫ (α_ _ _ _).inv := by rw [e]; bicategory
    _ = _ := by rw [h₁]; bicategory

theorem rightPaste {i : a ≫ N.map x ≅ p ≫ b} {j : a ≫ N.map x' ≅ p' ≫ b}
    {m : x ⟶ x'} {n : p ⟶ p'} (h₁ : square N i j m n) (k : b ≫ N.map y ≅ q ≫ c) :
    square N (paste N i k) (paste N j k) (m ▷ y) (n ▷ q) := by
  simp only [squareIff] at *
  simp only [paste, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom, Iso.symm_hom,
    N.map₂_whisker_right, whiskerLeft_comp, Category.assoc, whiskerLeft_inv_hom_assoc]
  calc
    _ = a ◁ (N.mapComp x y).hom ≫ (α_ _ _ _).inv ≫
        (a ◁ N.map₂ m ≫ j.hom) ▷ N.map y ≫ (α_ _ _ _).hom ≫
        p' ◁ k.hom ≫ (α_ _ _ _).inv := by bicategory
    _ = a ◁ (N.mapComp x y).hom ≫ (α_ _ _ _).inv ≫ i.hom ▷ N.map y ≫
        (α_ p b (N.map y)).hom ≫ n ▷ (b ≫ N.map y) ≫ p' ◁ k.hom ≫
        (α_ _ _ _).inv := by rw [h₁]; bicategory
    _ = _ := by rw [← whisker_exchange_assoc n k.hom]; bicategory

theorem assocPaste (i : a ≫ N.map x ≅ p ≫ b) (j : b ≫ N.map y ≅ q ≫ c)
    (k : c ≫ N.map s ≅ r ≫ d) :
    square N (paste N (paste N i j) k) (paste N i (paste N j k)) (α_ x y s).hom (α_ p q r).hom := by
  rw [squareIff]
  simp only [paste, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom, Iso.symm_hom,
    N.map₂_associator, whiskerLeft_comp, comp_whiskerRight, Category.assoc,
    whiskerLeft_inv_hom_assoc]
  have e := slide (N := N) i (N.mapComp y s).inv
  rw [← Category.assoc (i.hom ▷ N.map (y ≫ s)),
    ← Category.assoc (α_ a (N.map x) (N.map (y ≫ s))).inv,
    ← Category.assoc (a ◁ N.map x ◁ (N.mapComp y s).inv), e]
  simp only [Category.assoc]
  rw [← Category.assoc (p ◁ b ◁ (N.mapComp y s).inv), ← whiskerLeft_comp,
    whiskerLeft_inv_hom, whiskerLeft_id, Category.id_comp]
  bicategory

theorem leftUnitPaste (i : a ≫ N.map x ≅ p ≫ b) :
    square N (paste N (start N a) i) i (λ_ x).hom (λ_ p).hom := by
  rw [squareIff]
  simp only [paste, start, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    Iso.symm_hom, N.map₂_left_unitor]
  bicategory

theorem rightUnitPaste (i : a ≫ N.map x ≅ p ≫ b) :
    square N (paste N i (start N b)) i (ρ_ x).hom (ρ_ p).hom := by
  rw [squareIff]
  simp only [paste, start, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    Iso.symm_hom, N.map₂_right_unitor]
  calc
    _ = a ◁ (N.mapComp x (𝟙 Y)).hom ≫
        (a ◁ N.map x ◁ (N.mapId Y).hom ≫ (α_ _ _ _).inv ≫ i.hom ▷ 𝟙 _ ≫
          (α_ p b (𝟙 _)).hom) ≫ p ◁ (ρ_ b).hom := by bicategory
    _ = _ := by rw [slide (N := N) i (N.mapId Y).hom]; bicategory

theorem reverseSquare {i : a ≫ N.map x ≅ p ≫ b} {j : a ≫ N.map x' ≅ p' ≫ b}
    (m : x ≅ x') (n : p ≅ p') (h : square N i j m.hom n.hom) :
    square N j i m.inv n.inv := by
  unfold square at *
  let R := test N a Y
  apply (cancel_epi (R.mapIso m).hom).mp
  change R.map m.hom ≫ R.map m.inv ≫ i.hom = R.map m.hom ≫ j.hom ≫ n.inv ▷ b
  rw [← Category.assoc, ← R.map_comp, m.hom_inv_id, R.map_id, Category.id_comp,
    ← Category.assoc, h, Category.assoc, ← comp_whiskerRight, n.hom_inv_id,
    id_whiskerRight, Category.comp_id]

theorem reflect {i : a ≫ N.map x ≅ p ≫ b} {j : a ≫ N.map x' ≅ p' ≫ b}
    {m m' : x ⟶ x'} {n n' : p ⟶ p'} (faith : (test N a Y).IsEquivalence)
    (h : square N i j m n) (l : square N i j m' n') (e : n = n') : m = m' := by
  letI := faith
  apply (test N a Y).map_injective
  apply (cancel_mono j.hom).mp
  subst n'
  exact h.trans l.symm
end Mixed

section Compare
variable {B : Type v} [Bicategory.{u,u} B] {E : Type w} [Bicategory.{u,u} E]
  (N : Pseudofunctor E B) (P : Pseudofunctor B E)
  (U : Pseudofunctor.StrongTrans (Pseudofunctor.id B) (P.comp N))
  {A C D : B}

theorem arrowCell {p q : A ⟶ C} (m : p ⟶ q) :
    square N (U.naturality p).symm (U.naturality q).symm (P.map₂ m) m := by
  have h := U.naturality_naturality m
  change m ▷ U.app C ≫ (U.naturality q).hom =
    (U.naturality p).hom ≫ U.app A ◁ N.map₂ (P.map₂ m) at h
  change U.app A ◁ N.map₂ (P.map₂ m) ≫ (U.naturality q).inv =
    (U.naturality p).inv ≫ m ▷ U.app C
  apply (cancel_epi (U.naturality p).hom).mp
  rw [Iso.hom_inv_id_assoc, ← Category.assoc, ← h, Category.assoc, Iso.hom_inv_id, Category.comp_id]

theorem arrowId (A : B) :
    square N (U.naturality (𝟙 A)).symm (start N (U.app A)) (P.mapId A).hom (𝟙 (𝟙 A)) := by
  have h := reverseUnit (Pseudofunctor.id B) (P.comp N) U A
  change (U.naturality (𝟙 A)).inv ≫ 𝟙 (𝟙 A) ▷ U.app A =
    U.app A ◁ (N.map₂ (P.mapId A).hom ≫ (N.mapId (P.obj A)).hom) ≫
      (ρ_ (U.app A)).hom ≫ (λ_ (U.app A)).inv at h
  change U.app A ◁ N.map₂ (P.mapId A).hom ≫ (start N (U.app A)).hom = _
  rw [whiskerLeft_comp, Category.assoc] at h
  exact h.symm

theorem arrowPair (p : A ⟶ C) (q : C ⟶ D) :
    square N (U.naturality (p ≫ q)).symm
      (paste N (U.naturality p).symm (U.naturality q).symm) (P.mapComp p q).hom (𝟙 (p ≫ q)) := by
  have h := reversePair (Pseudofunctor.id B) (P.comp N) U p q
  change (U.naturality (p ≫ q)).inv ≫ 𝟙 (p ≫ q) ▷ U.app D =
    U.app A ◁ (N.map₂ (P.mapComp p q).hom ≫ (N.mapComp (P.map p) (P.map q)).hom) ≫
    (α_ (U.app A) (N.map (P.map p)) (N.map (P.map q))).inv ≫
    (U.naturality p).inv ▷ N.map (P.map q) ≫ (α_ p (U.app C) (N.map (P.map q))).hom ≫
    p ◁ (U.naturality q).inv ≫ (α_ p q (U.app D)).inv at h
  rw [whiskerLeft_comp, Category.assoc] at h
  exact h.symm

variable (Q : Pseudofunctor B E) (V : Pseudofunctor.StrongTrans (Pseudofunctor.id B) (Q.comp N))
  (hu : ∀ A Y, (test N (U.app A) Y).IsEquivalence)

def component (A : B) : P.obj A ⟶ Q.obj A := by
  letI := hu A (Q.obj A)
  exact (test N (U.app A) (Q.obj A)).asEquivalence.inverse.obj (V.app A)

local notation "fwd" => component N P U Q V hu

def componentIso (A : B) : U.app A ≫ N.map (fwd A) ≅ V.app A := by
  letI := hu A (Q.obj A)
  exact (test N (U.app A) (Q.obj A)).asEquivalence.counitIso.app (V.app A)

def image (A : B) : U.app A ≫ N.map (fwd A) ≅ 𝟙 A ≫ V.app A :=
  componentIso N P U Q V hu A ≪≫ (λ_ (V.app A)).symm

local notation "imLeg" => image N P U Q V hu
local notation "model" => (𝟙 (Pseudofunctor.id B) : Pseudofunctor.StrongTrans _ _)

def liftCell (p : A ⟶ C) : P.map p ≫ fwd C ≅ fwd A ≫ Q.map p := by
  letI := hu A (Q.obj C)
  let i := paste N (U.naturality p).symm (imLeg C)
  let j := paste N (imLeg A) (V.naturality p).symm
  exact (test N (U.app A) (Q.obj C)).preimageIso
    (i ≪≫ whiskerRightIso ((model).naturality p) (V.app C) ≪≫ j.symm)

theorem liftSquare (p : A ⟶ C) :
    square N (paste N (U.naturality p).symm (imLeg C))
      (paste N (imLeg A) (V.naturality p).symm) (liftCell N P U Q V hu p).hom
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

local notation "sq" => liftSquare N P U Q V hu

def lifted : Pseudofunctor.StrongTrans P Q where
  app := fwd
  naturality p := liftCell N P U Q V hu p
  naturality_naturality {A C p q} m := by
    exact reflect (hu A (Q.obj C))
      (vertical (rightPaste (N := N) (arrowCell N P U m) (imLeg C)) (sq q))
      (vertical (sq p) (leftPaste (N := N) (imLeg A) (arrowCell N Q V m)))
      ((model).naturality_naturality m)
  naturality_id A := by
    exact reflect (hu A (Q.obj A))
      (vertical (sq (𝟙 A)) (leftPaste (N := N) (imLeg A) (arrowId N Q V A)))
      (vertical (rightPaste (N := N) (arrowId N P U A) (imLeg A))
        (vertical (leftUnitPaste (N := N) (imLeg A))
          (reverseSquare (N := N) (ρ_ (fwd A)) (ρ_ (𝟙 A)) (rightUnitPaste (N := N) (imLeg A)))))
      ((model).naturality_id A)
  naturality_comp {A C D} p q := by
    let i : U.app A ≫ N.map (P.map p) ≅ p ≫ U.app C := (U.naturality p).symm
    let j : U.app C ≫ N.map (P.map q) ≅ q ≫ U.app D := (U.naturality q).symm
    let k : V.app C ≫ N.map (Q.map q) ≅ q ≫ V.app D := (V.naturality q).symm
    have mid := reverseSquare (N := N) (α_ (P.map p) (fwd C) (Q.map q)) (α_ p (𝟙 C) q)
      (assocPaste (N := N) i (imLeg C) k)
    exact reflect (hu A (Q.obj D))
      (vertical (sq (p ≫ q)) (leftPaste (N := N) (imLeg A) (arrowPair N Q V p q)))
      (vertical (rightPaste (N := N) (arrowPair N P U p q) (imLeg D))
        (vertical (assocPaste (N := N) i j (imLeg D))
          (vertical (leftPaste (N := N) i (sq q))
            (vertical mid
              (vertical (rightPaste (N := N) (sq p) k)
                (assocPaste (N := N) (imLeg A) (V.naturality p).symm k))))))
      ((model).naturality_comp p q)

def componentSquare (A : B) (Y : E) :
    Bicategory.precomp Y (fwd A) ⋙ test N (U.app A) Y ≅ test N (V.app A) Y :=
  CategoryTheory.Functor.isoWhiskerRight (nativeChange N Y (fwd A)) (Bicategory.precomp (N.obj Y) (U.app A)) ≪≫
  CategoryTheory.Functor.isoWhiskerLeft (N.mapFunctor (Q.obj A) Y)
    (Bicategory.associatorNatIsoRight (U.app A) (N.map (fwd A)) (N.obj Y)).symm ≪≫
  CategoryTheory.Functor.isoWhiskerLeft (N.mapFunctor (Q.obj A) Y)
    ((Bicategory.precomposing A (N.obj (Q.obj A)) (N.obj Y)).mapIso (componentIso N P U Q V hu A))

variable (hv : ∀ A Y, (test N (V.app A) Y).IsEquivalence)
include hv in
theorem componentTest (A : B) (Y : E) : (Bicategory.precomp Y (fwd A)).IsEquivalence := by
  letI := hu A Y
  letI := (CategoryTheory.Functor.isEquivalence_iff_of_iso (componentSquare N P U Q V hu A Y)).mpr (hv A Y)
  exact CategoryTheory.Functor.isEquivalence_of_comp_right (Bicategory.precomp Y (fwd A)) (test N (U.app A) Y)

def uniqueLeft (h : ∀ A Y, (test N (V.app A) Y).IsEquivalence) : Bicategory.Equivalence P Q :=
  assemble (lifted N P U Q V hu) (fun A =>
    (twoTargets (fwd A)).mpr ⟨componentTest N P U Q V hu h A _, componentTest N P U Q V hu h A _⟩)
end Compare

section Density
open KUOS.Architecture.DependentOriginationEtaV51
variable (K : Type u) [Category.{u} K] {E : Type w} [Bicategory.{u,u} E]
local notation "yon" => diagram Kᵒᵖ

def evaluationStrong : Pseudofunctor.StrongTrans (nerve yon) (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) where
  app X := evaluate X
  naturality {X Z} f := evaluationSquareAt X Z f
  naturality_naturality {X Z p q} m := (evaluationSquare X Z).hom.naturality m
  naturality_id X := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let z := (repEvaluation a.as X).obj t
    change 𝟙 z ≫ 𝟙 z = (𝟙 z ≫ 𝟙 z) ≫ 𝟙 z ≫ 𝟙 z
    simp
  naturality_comp {X Y Z} p q := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let y := (p.app a).toFunctor.obj ((repEvaluation a.as X).obj t)
    let z := (q.app a).toFunctor.obj y
    change 𝟙 z ≫ 𝟙 z = (𝟙 z ≫ 𝟙 z) ≫ 𝟙 z ≫ 𝟙 z ≫ 𝟙 z ≫
      (q.app a).toFunctor.map (𝟙 y) ≫ 𝟙 z
    simp [z]

def evaluationEquiv : Bicategory.Equivalence (nerve yon) (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) :=
  assemble (evaluationStrong K) (fun X => ⟨evaluationEquivalence X, rfl⟩)

variable {K} (P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E)

def mappedStrong : Pseudofunctor.StrongTrans (nerve yon) (P.comp (nerve ((yon).comp P))) where
  app X := mappedLegs yon P X
  naturality {X Y} p := mappedSquare yon P X p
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
    let s : rep a.as ⟶ X := t
    change (P.mapComp s (𝟙 X)).hom ≫ (P.map s ◁ (P.mapId X).hom ≫ ((ρ_ (P.map s)).hom ≫ 𝟙 _)) =
      P.map₂ ((ρ_ s).hom ≫ 𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id, P.map₂_right_unitor]
  naturality_comp {X Y Z} p q := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let s : rep a.as ⟶ X := t
    change (P.mapComp s (p ≫ q)).hom ≫ (P.map s ◁ (P.mapComp p q).hom ≫ ((α_ (P.map s) (P.map p) (P.map q)).inv ≫ 𝟙 _)) =
      P.map₂ ((α_ s p q).inv ≫ 𝟙 _) ≫ 𝟙 _ ≫ (P.mapComp (s ≫ p) q).hom ≫ 𝟙 _ ≫
      (P.mapComp s p).hom ▷ P.map q ≫ 𝟙 _
    simp only [Category.comp_id, Category.id_comp]
    rw [← Category.assoc, P.mapComp_assoc_right_hom]
    simp only [Category.assoc, Iso.hom_inv_id, Category.comp_id]

def canonicalUnit : Pseudofunctor.StrongTrans (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) (P.comp (nerve ((yon).comp P))) :=
  (evaluationEquiv K).inv ≫ mappedStrong P

theorem canonicalUniversal (hc : PresheafCocont P) (A : (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) (Y : E) :
    (test (nerve ((yon).comp P)) ((canonicalUnit P).app A) Y).IsEquivalence := by
  let e := atObject (evaluationEquiv K) A
  apply hc Kᵒᵖ yon A A e.inv _ Y
  intro Z
  letI := denseAction A Z
  letI := (densityPre (DependentOriginationEtaV19.reverseAdjunction e) (legs yon Z)).isEquivalence_functor
  exact (inferInstanceAs ((action yon A Z ⋙
    (densityPre (DependentOriginationEtaV19.reverseAdjunction e) (legs yon Z)).functor).IsEquivalence))

theorem restrictedHasWeights (hc : PresheafCocont P) : HasWeights ((yon).comp P) :=
  fun A => ⟨P.obj A, imageCone yon A P A (universalLeg A), fun Y => phiEquiv P A Y hc⟩

def recovery (hw : HasWeights ((yon).comp P)) (hc : PresheafCocont P) :
    Bicategory.Equivalence (extension ((yon).comp P) hw) P :=
  uniqueLeft (nerve ((yon).comp P)) (extension ((yon).comp P) hw) (extensionUnit ((yon).comp P) hw)
    P (canonicalUnit P) (weightedUniversal ((yon).comp P) hw) (canonicalUniversal P hc)

def reextension (hc : PresheafCocont P) :
    Bicategory.Equivalence (extension ((yon).comp P) (restrictedHasWeights P hc)) P :=
  recovery P (restrictedHasWeights P hc) hc

end Density
end
#print axioms paste
#print axioms start
#print axioms test
#print axioms square
#print axioms squareIff
#print axioms slide
#print axioms vertical
#print axioms leftPaste
#print axioms rightPaste
#print axioms assocPaste
#print axioms leftUnitPaste
#print axioms rightUnitPaste
#print axioms reverseSquare
#print axioms reflect
#print axioms arrowCell
#print axioms arrowId
#print axioms arrowPair
#print axioms component
#print axioms componentIso
#print axioms image
#print axioms liftCell
#print axioms liftSquare
#print axioms lifted
#print axioms componentSquare
#print axioms componentTest
#print axioms uniqueLeft
#print axioms evaluationStrong
#print axioms evaluationEquiv
#print axioms mappedStrong
#print axioms canonicalUnit
#print axioms canonicalUniversal
#print axioms restrictedHasWeights
#print axioms recovery
#print axioms reextension
end KUOS.Architecture.DependentOriginationEtaV54
