import KUOS.Architecture.C60PhaseObservationV3

/-! C60 phase observations: commutative ring operations in DO, on generalized elements.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV4
open CategoryTheory CategoryTheory.Bicategory Opposite TopologicalSpace
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.DependentOriginationEtaV3 KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.C60PhaseObservationV1 KUOS.Architecture.C60PhaseObservationV2
open KUOS.DependentOriginationHigherStackCarrierV2_9

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 32000000
set_option maxRecDepth 16384
noncomputable section
local notation "SiteB" => LocallyDiscrete ((PhysicalLocalizationᵒᵖ)ᵒᵖ)
local notation "underlyingB" => higherStackObjectVal (W := physicalMarks) localizedFaceAtlas

/-- Same model as v1, allowing also pairs and the one-point type. -/
def constantSystem (A : Type) :
    Pseudofunctor (LocallyDiscrete ((PhysicalLocalizationᵒᵖ)ᵒᵖ)) Cat.{0,0} where
  obj _ := Cat.of (Discrete A)
  map _ := 𝟙 _
  map₂ _ := 𝟙 _
  map₂_id _ := by apply repCellExt
  map₂_comp _ _ := by apply repCellExt
  mapId _ := Iso.refl _
  mapComp _ _ := by apply repCatIso; intro i; rfl
  map₂_whisker_left := by intros; apply repCellExt
  map₂_whisker_right _ _ := by apply repCellExt
  map₂_associator _ _ _ := by apply repCellExt
  map₂_left_unitor _ := by apply repCellExt
  map₂_right_unitor _ := by apply repCellExt

def carrier (A : Type) : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas) :=
  ⟨constantSystem A, isStackOfGroupoid localizedFaceAtlas physicalIso physicalNonempty _⟩

variable {X : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)} {A B : Type}

theorem cellExt {C : Cat.{0,0}} {F G : C ⟶ Cat.of (Discrete A)} (m n : F ⟶ G) :
    m = n := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  exact @Subsingleton.elim _ (Discrete.instSubsingletonDiscreteHom (α := A)
      (F.toFunctor.obj x) (G.toFunctor.obj x)) _ _

def cellIso {C : Cat.{0,0}} {F G : C ⟶ Cat.of (Discrete A)}
    (h : ∀ x : C, (F.toFunctor.obj x).as = (G.toFunctor.obj x).as) : F ≅ G :=
  Cat.Hom.isoMk (NatIso.ofComponents
    (fun x => eqToIso (Discrete.ext (h x))) (by
      intro x y _
      exact @Subsingleton.elim _ (Discrete.instSubsingletonDiscreteHom (α := A)
      (F.toFunctor.obj x) (G.toFunctor.obj y)) _ _))

def value (a : X ⟶ carrier A) (t : SiteB) (x : (underlyingB X).obj t) : A :=
  ((a.hom.app t).toFunctor.obj x).as

theorem thin {a b : X ⟶ carrier A} (m n : a ⟶ b) : m = n := by
  apply InducedBicategory.hom₂_ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro t
  apply cellExt

theorem criterion (a b : X ⟶ carrier A) :
    Nonempty (a ≅ b) ↔ ∀ t x, value a t x = value b t x := by
  constructor
  · rintro ⟨i⟩ t x
    exact Discrete.eq_of_hom ((i.hom.hom.as.app t).toNatTrans.app x)
  · intro h
    constructor
    apply InducedBicategory.isoMk
    refine Pseudofunctor.StrongTrans.isoMk (fun t => cellIso (F := a.hom.app t) (G := b.hom.app t) (h t)) ?_
    intros
    apply cellExt

def liftData (f : ∀ t : SiteB, (underlyingB X).obj t → A)
    (m : ∀ t {x y : (underlyingB X).obj t}, (x ⟶ y) → f t x = f t y)
    (n : ∀ {t u : SiteB} (k : t ⟶ u) (x : (underlyingB X).obj t),
      f u (((underlyingB X).map k).toFunctor.obj x) = f t x) :
    underlyingB X ⟶ constantSystem A where
  app t := CategoryTheory.Functor.toCatHom
    { obj := fun x => Discrete.mk (f t x)
      map := fun k => eqToHom (congrArg Discrete.mk (m t k))
      map_id := by intros; exact Subsingleton.elim _ _
      map_comp := by intros; exact Subsingleton.elim _ _ }
  naturality k := by apply cellIso; exact n k
  naturality_naturality _ := by apply cellExt
  naturality_id _ := by apply cellExt
  naturality_comp _ _ := by apply cellExt

def point (X : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)) (a : A) : X ⟶ carrier A :=
  completion2MkHom (W := physicalMarks) localizedFaceAtlas (X := X) (Y := carrier A)
    (liftData (X := X) (fun _ _ => a) (by intros; rfl) (by intros; rfl))

def action (f : A → B) : carrier A ⟶ carrier B :=
  completion2MkHom (W := physicalMarks) localizedFaceAtlas (X := carrier A) (Y := carrier B)
    (liftData (X := carrier A) (fun _ x => f (@Discrete.as A x))
      (fun _ {_ _} k => congrArg f (Discrete.eq_of_hom k)) (by intros; rfl))

def pair (a : X ⟶ carrier A) (b : X ⟶ carrier B) : X ⟶ carrier (A × B) :=
  completion2MkHom (W := physicalMarks) localizedFaceAtlas (X := X) (Y := carrier (A × B))
    (liftData (X := X) (fun t x => (value a t x, value b t x))
      (fun t {_ _} k => Prod.ext
        (Discrete.eq_of_hom ((a.hom.app t).toFunctor.map k))
        (Discrete.eq_of_hom ((b.hom.app t).toFunctor.map k)))
      (fun k x => Prod.ext
        (Discrete.eq_of_hom ((a.hom.naturality k).hom.toNatTrans.app x))
        (Discrete.eq_of_hom ((b.hom.naturality k).hom.toNatTrans.app x))))

theorem terminal (a : X ⟶ carrier Unit) : Nonempty (a ≅ point X ()) :=
  (criterion a _).mpr (by intros; exact Subsingleton.elim _ _)

theorem productTest (p : X ⟶ carrier (A × B)) (a : X ⟶ carrier A) (b : X ⟶ carrier B) :
    Nonempty (p ≅ pair a b) ↔
    Nonempty ((p ≫ action Prod.fst) ≅ a) ∧ Nonempty ((p ≫ action Prod.snd) ≅ b) := by
  rw [criterion, criterion, criterion]
  constructor
  · intro h
    exact ⟨fun t x => congrArg Prod.fst (h t x), fun t x => congrArg Prod.snd (h t x)⟩
  · rintro ⟨h,k⟩ t x
    exact Prod.ext (h t x) (k t x)

variable {U V : Opens base60}


def plus (U : Opens base60) : carrier ((↥(ringSheaf.obj.obj (op U))) × (↥(ringSheaf.obj.obj (op U)))) ⟶ sectionStack U :=
  action (fun p : (↥(ringSheaf.obj.obj (op U))) × (↥(ringSheaf.obj.obj (op U))) => p.1 + p.2)

def times (U : Opens base60) : carrier ((↥(ringSheaf.obj.obj (op U))) × (↥(ringSheaf.obj.obj (op U)))) ⟶ sectionStack U :=
  action (fun p : (↥(ringSheaf.obj.obj (op U))) × (↥(ringSheaf.obj.obj (op U))) => p.1 * p.2)

def oppositeMap (U : Opens base60) : sectionStack U ⟶ sectionStack U :=
  action (fun p : (↥(ringSheaf.obj.obj (op U))) => -p)

def numeral (U : Opens base60) (r : (↥(ringSheaf.obj.obj (op U)))) : carrier Unit ⟶ sectionStack U :=
  point (carrier Unit) r

def sumAt (a b : X ⟶ sectionStack U) : X ⟶ sectionStack U :=
  pair (A := (↥(ringSheaf.obj.obj (op U)))) (B := (↥(ringSheaf.obj.obj (op U)))) a b ≫ plus U

def mulAt (a b : X ⟶ sectionStack U) : X ⟶ sectionStack U :=
  pair (A := (↥(ringSheaf.obj.obj (op U)))) (B := (↥(ringSheaf.obj.obj (op U)))) a b ≫ times U

def unitAt (X : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)) (U : Opens base60) (r : (↥(ringSheaf.obj.obj (op U)))) : X ⟶ sectionStack U :=
  point X () ≫ numeral U r

theorem sectionTest (a b : X ⟶ sectionStack U) :
    Nonempty (a ≅ b) ↔ ∀ t x, value (A := (↥(ringSheaf.obj.obj (op U)))) a t x = value (A := (↥(ringSheaf.obj.obj (op U)))) b t x :=
  criterion (A := (↥(ringSheaf.obj.obj (op U)))) a b

theorem ringLaws (a b c : X ⟶ sectionStack U) :
    Nonempty (sumAt (sumAt a b) c ≅ sumAt a (sumAt b c)) ∧
    Nonempty (sumAt a b ≅ sumAt b a) ∧
    Nonempty (sumAt (unitAt X U 0) a ≅ a) ∧
    Nonempty (sumAt (a ≫ oppositeMap U) a ≅ unitAt X U 0) ∧
    Nonempty (mulAt (mulAt a b) c ≅ mulAt a (mulAt b c)) ∧
    Nonempty (mulAt a b ≅ mulAt b a) ∧
    Nonempty (mulAt (unitAt X U 1) a ≅ a) ∧
    Nonempty (mulAt a (sumAt b c) ≅ sumAt (mulAt a b) (mulAt a c)) := by
  let f := fun p : X ⟶ sectionStack U => value (A := (↥(ringSheaf.obj.obj (op U)))) p
  refine ⟨(sectionTest _ _).mpr ?_, (sectionTest _ _).mpr ?_,
    (sectionTest _ _).mpr ?_, (sectionTest _ _).mpr ?_,
    (sectionTest _ _).mpr ?_, (sectionTest _ _).mpr ?_,
    (sectionTest _ _).mpr ?_, (sectionTest _ _).mpr ?_⟩
  · exact fun t x => add_assoc (f a t x) (f b t x) (f c t x)
  · exact fun t x => add_comm (f a t x) (f b t x)
  · exact fun t x => zero_add (f a t x)
  · exact fun t x => neg_add_cancel (f a t x)
  · exact fun t x => mul_assoc (f a t x) (f b t x) (f c t x)
  · exact fun t x => mul_comm (f a t x) (f b t x)
  · exact fun t x => one_mul (f a t x)
  · exact fun t x => mul_add (f a t x) (f b t x) (f c t x)

theorem restrictions (i : V ⟶ U) (a b : X ⟶ sectionStack U) :
    Nonempty ((sumAt a b ≫ restrictStack i) ≅ sumAt (a ≫ restrictStack i) (b ≫ restrictStack i)) ∧
    Nonempty ((mulAt a b ≫ restrictStack i) ≅ mulAt (a ≫ restrictStack i) (b ≫ restrictStack i)) ∧
    Nonempty (((a ≫ oppositeMap U) ≫ restrictStack i) ≅ ((a ≫ restrictStack i) ≫ oppositeMap V)) ∧
    Nonempty ((unitAt X U 0 ≫ restrictStack i) ≅ unitAt X V 0) ∧
    Nonempty ((unitAt X U 1 ≫ restrictStack i) ≅ unitAt X V 1) :=
  ⟨(sectionTest _ _).mpr (fun _ _ => rfl), (sectionTest _ _).mpr (fun _ _ => rfl),
   (sectionTest _ _).mpr (fun _ _ => rfl), (sectionTest _ _).mpr (fun _ _ => rfl),
   (sectionTest _ _).mpr (fun _ _ => rfl)⟩

/-- Equality up to modification of the inputs suffices for each binary operation. -/
theorem binaryCongr {a b c d : X ⟶ sectionStack U}
    (h : Nonempty (a ≅ c)) (k : Nonempty (b ≅ d)) :
    Nonempty (sumAt a b ≅ sumAt c d) ∧ Nonempty (mulAt a b ≅ mulAt c d) :=
  ⟨(sectionTest _ _).mpr (fun t x => congrArg₂ (· + ·)
      ((sectionTest _ _).mp h t x) ((sectionTest _ _).mp k t x)),
    (sectionTest _ _).mpr (fun t x => congrArg₂ (· * ·)
      ((sectionTest _ _).mp h t x) ((sectionTest _ _).mp k t x))⟩

open KUOS.Architecture.C60PhaseObservationV3

/-- Addition and multiplication of arbitrary matching families are computed by
restricting the operations on their effective global lifts. -/
theorem glueRing (s : Site) {ι : Type*} (W : ι → Opens base60)
    (j : ∀ i, W i ⟶ U) (cover : U ≤ iSup W)
    (a b : ∀ i, physicalEta.obj ⟨s⟩ ⟶ sectionStack (W i))
    (ha : matching s W a) (hb : matching s W b) :
    ∃ x y : physicalEta.obj ⟨s⟩ ⟶ sectionStack U, ∀ i,
      Nonempty ((x ≫ restrictStack (j i)) ≅ a i) ∧
      Nonempty ((y ≫ restrictStack (j i)) ≅ b i) ∧
      Nonempty ((sumAt x y ≫ restrictStack (j i)) ≅ sumAt (a i) (b i)) ∧
      Nonempty ((mulAt x y ≫ restrictStack (j i)) ≅ mulAt (a i) (b i)) := by
  obtain ⟨x, hx⟩ := (effective s W U j cover a).mp ha
  obtain ⟨y, hy⟩ := (effective s W U j cover b).mp hb
  refine ⟨x, y, fun i => ⟨hx i, hy i, ?_⟩⟩
  obtain ⟨⟨p⟩, ⟨q⟩, _⟩ := restrictions (j i) x y
  obtain ⟨⟨r⟩, ⟨t⟩⟩ := binaryCongr (hx i) (hy i)
  exact ⟨⟨p ≪≫ r⟩, ⟨q ≪≫ t⟩⟩

end
#print axioms constantSystem
#print axioms carrier
#print axioms cellExt
#print axioms cellIso
#print axioms value
#print axioms thin
#print axioms criterion
#print axioms liftData
#print axioms point
#print axioms action
#print axioms pair
#print axioms terminal
#print axioms productTest
#print axioms plus
#print axioms times
#print axioms oppositeMap
#print axioms numeral
#print axioms sumAt
#print axioms mulAt
#print axioms unitAt
#print axioms sectionTest
#print axioms ringLaws
#print axioms restrictions
#print axioms binaryCongr
#print axioms glueRing
end KUOS.Architecture.C60PhaseObservationV4
