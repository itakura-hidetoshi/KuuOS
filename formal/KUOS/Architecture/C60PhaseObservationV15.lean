import KUOS.Architecture.C60PhaseObservationV14
import KUOS.Architecture.DependentOriginationEtaV11
import Mathlib.Tactic.Ring

/-! C60 phase observations: a counterexample to automatic action.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV15
open CategoryTheory CategoryTheory.Bicategory Opposite TopologicalSpace TopologicalSpace.Opens
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.DependentOriginationEtaV3 KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.C60PhaseObservationV1 KUOS.Architecture.C60PhaseObservationV2
open KUOS.DependentOriginationHigherStackCarrierV2_9

open KUOS.Architecture.C60PhaseObservationV5
open KUOS.Architecture.DependentOriginationEtaV11

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 500000
set_option maxRecDepth 3072
noncomputable section

open KUOS.Architecture.C60PhaseObservationV4 KUOS.Architecture.C60PhaseObservationV6
open KUOS.Architecture.DependentOriginationEtaV6

open KUOS.Architecture.C60PhaseObservationV7 KUOS.Architecture.C60PhaseObservationV8

open KUOS.Architecture.C60PhaseObservationV9


open KUOS.Architecture.C60PhaseObservationV10

open KUOS.Architecture.C60PhaseObservationV11

open KUOS.Architecture.C60PhaseObservationV12

open KUOS.Architecture.C60PhaseObservationV13

open KUOS.Architecture.C60PhaseObservationV14

abbrev Probe := (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ
abbrev Gbl : Ambient := Bicategory.yoneda₀ (sectionStack ⊤)

structure Copy (Z : Probe) where
  vis : Gbl.obj Z
  aux : Gbl.obj Z

instance copyCat (Z : Probe) : Category.{0} (Copy Z) where
  Hom a b := a.vis ⟶ b.vis
  id a := 𝟙 a.vis
  comp m n := m ≫ n
  id_comp _ := by apply targetThin (V := ⊤)
  comp_id _ := by apply targetThin (V := ⊤)
  assoc _ _ _ := by apply targetThin (V := ⊤)

variable {Z T : Probe} {P : Ambient}

theorem copyThin {a b : Copy Z} (m n : a ⟶ b) : m = n :=
  targetThin (X := Z.unop) (V := ⊤) a.vis b.vis m n

theorem copyExt {C : Cat.{0,0}} {A B : C ⟶ Cat.of (Copy Z)} (m n : A ⟶ B) : m = n := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply copyThin

def copyIso {C : Cat.{0,0}} {A B : C ⟶ Cat.of (Copy Z)}
    (e : ∀ x : C, (A.toFunctor.obj x).vis ≅ (B.toFunctor.obj x).vis) : A ≅ B := by
  apply Cat.Hom.isoMk
  refine NatIso.ofComponents (fun x => ?_) (by intros; apply copyThin)
  exact ⟨(e x).hom, (e x).inv, (e x).hom_inv_id, (e x).inv_hom_id⟩

def moveCopy (f : Z ⟶ T) : Copy Z ⥤ Copy T where
  obj x := ⟨(Gbl.map f).toFunctor.obj x.vis, (Gbl.map f).toFunctor.obj x.aux⟩
  map m := (Gbl.map f).toFunctor.map m
  map_id x := (Gbl.map f).toFunctor.map_id x.vis
  map_comp m n := (Gbl.map f).toFunctor.map_comp m n

def moveCell {f g : Z ⟶ T} (e : f ⟶ g) : moveCopy f ⟶ moveCopy g where
  app x := (Gbl.map₂ e).toNatTrans.app x.vis
  naturality _ _ _ := by apply copyThin

def copied : Ambient where
  obj Z := Cat.of (Copy Z)
  map f := (moveCopy f).toCatHom
  map₂ e := (moveCell e).toCatHom₂
  map₂_id _ := by apply copyExt
  map₂_comp _ _ := by apply copyExt
  mapId Z := by
    apply copyIso
    intro x
    exact (Cat.Hom.toNatIso (Gbl.mapId Z)).app x.vis
  mapComp f g := by
    apply copyIso
    intro x
    exact (Cat.Hom.toNatIso (Gbl.mapComp f g)).app x.vis
  map₂_whisker_left := by intros; apply copyExt
  map₂_whisker_right _ _ := by apply copyExt
  map₂_associator _ _ _ := by apply copyExt
  map₂_left_unitor _ := by apply copyExt
  map₂_right_unitor _ := by apply copyExt

def packAt (a b : P ⟶ Gbl) (Z : Probe) : P.obj Z ⥤ Copy Z where
  obj x := ⟨(a.app Z).toFunctor.obj x, (b.app Z).toFunctor.obj x⟩
  map m := (a.app Z).toFunctor.map m
  map_id x := (a.app Z).toFunctor.map_id x
  map_comp m n := (a.app Z).toFunctor.map_comp m n

def pack (a b : P ⟶ Gbl) : P ⟶ copied where
  app Z := (packAt a b Z).toCatHom
  naturality {Z T} f := by
    apply copyIso
    intro x
    exact (Cat.Hom.toNatIso (a.naturality f)).app x
  naturality_naturality _ := by apply copyExt
  naturality_id _ := by apply copyExt
  naturality_comp _ _ := by apply copyExt

def forgetAt (Z : Probe) : Copy Z ⥤ Gbl.obj Z where
  obj x := x.vis
  map m := m
  map_id _ := rfl
  map_comp _ _ := rfl

def visible : copied ⟶ Gbl where
  app Z := (forgetAt Z).toCatHom
  naturality _ := by
    apply Cat.Hom.isoMk
    refine NatIso.ofComponents (fun _ => Iso.refl _) (by intros; apply targetThin)
  naturality_naturality _ := by apply globalExt
  naturality_id _ := by apply globalExt
  naturality_comp _ _ := by apply globalExt

theorem copyParallel {a b : P ⟶ copied} (m n : a ⟶ b) : m = n := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro Z
  apply copyExt

def embedCopy : Gbl ⟶ copied := pack (𝟙 Gbl) (scalar ⊤ Gbl 0)

def copyEquiv : Bicategory.Equivalence Gbl copied := by
  let u : 𝟙 Gbl ≅ (embedCopy ≫ visible) := by
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
    apply Cat.Hom.isoMk
    refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
    exact Iso.refl _
  let c : (visible ≫ embedCopy) ≅ 𝟙 copied := by
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply copyExt)
    apply copyIso
    intro x
    exact Iso.refl _
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := embedCopy) (g := visible) u c

def copyCoord (i : Fin 2) : square ⊤ ⟶ copied := coord ⊤ i ≫ copyEquiv.hom

theorem copySquare (P : Ambient) :
    (testSquare ⊤ copyCoord P).IsEquivalence := by
  let E := copyEquiv
  let T := (densityPost P E).symm
  let G := testSquare ⊤ (coord ⊤) P
  letI : G.IsEquivalence := powers P (Fin 2) (↥(ringSheaf.obj.obj (op ⊤)))
  let L := testSquare ⊤ copyCoord P
  letI : L.Faithful := ⟨fun {_ _} {m n} _ => parallel m n⟩
  letI : L.Full := by
    constructor
    intro a b m
    have k : G.obj a ⟶ G.obj b := fun i =>
      T.functor.preimage ((α_ a (coord ⊤ i) E.hom).hom ≫ m i ≫ (α_ b (coord ⊤ i) E.hom).inv)
    refine ⟨G.preimage k, ?_⟩
    funext i
    apply copyParallel
  letI : L.EssSurj := by
    constructor
    intro a
    let b := G.objPreimage (fun i => T.inverse.obj (a i))
    let e := G.objObjPreimageIso (fun i => T.inverse.obj (a i))
    refine ⟨b, ⟨?_⟩⟩
    apply CategoryTheory.Pi.isoMk
    intro i
    have ei : G.obj b i ≅ T.inverse.obj (a i) :=
      ⟨e.hom i, e.inv i, parallel _ _, parallel _ _⟩
    exact (α_ b (coord ⊤ i) E.hom).symm ≪≫ T.functor.mapIso ei ≪≫ T.counitIso.app (a i)
  change L.IsEquivalence
  exact ⟨inferInstance, inferInstance, inferInstance⟩

local notation "SiteB" => LocallyDiscrete ((PhysicalLocalizationᵒᵖ)ᵒᵖ)
local notation "underlyingB" => higherStackObjectVal (W := physicalMarks) localizedFaceAtlas

abbrev Sec := ↥(ringSheaf.obj.obj (op (⊤ : Opens base60)))

def readsAux (a : P ⟶ copied) (b : P ⟶ Gbl) : Prop :=
  ∀ (Z : Probe) (x : P.obj Z), ((a.app Z).toFunctor.obj x).aux = (b.app Z).toFunctor.obj x

def decode (a : P ⟶ copied) : P ⟶ Gbl := by
  classical
  exact if h : ∃ b, readsAux a b then Classical.choose h else scalar ⊤ P 0

def valAt (a : P ⟶ Gbl) (Z : Probe) (x : P.obj Z) (t : SiteB)
    (y : (underlyingB Z.unop).obj t) : Sec :=
  value (A := Sec) ((a.app Z).toFunctor.obj x) t y

variable (a b c : P ⟶ copied)

def front (a : P ⟶ copied) : P ⟶ Gbl := a ≫ visible

theorem isoTest : Nonempty (a ≅ b) ↔
    ∀ Z x t y, valAt (front a) Z x t y = valAt (front b) Z x t y := by
  constructor
  · rintro ⟨e⟩ Z x t y
    exact fromCell (A := Sec) ((e.hom.as.app Z).toNatTrans.app x) t y
  · intro h
    constructor
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply copyExt)
    apply copyIso
    intro x
    exact Classical.choice ((sectionTest _ _).mpr (h Z x))

def plusC (a b : P ⟶ copied) : P ⟶ copied :=
  pack (obsAdd ⊤ (front a) (front b)) (obsAdd ⊤ (decode a) (decode b))

def timesC (a b : P ⟶ copied) : P ⟶ copied :=
  pack (obsAdd ⊤ (obsMul ⊤ (front a) (front b)) (obsMul ⊤ (decode a) (decode b)))
    (obsAdd ⊤ (obsMul ⊤ (front a) (decode b)) (obsMul ⊤ (decode a) (front b)))

def negC (a : P ⟶ copied) : P ⟶ copied :=
  pack (obsNeg ⊤ (front a)) (obsNeg ⊤ (decode a))

def numC (P : Ambient) (r : Sec) : P ⟶ copied := pack (scalar ⊤ P r) (scalar ⊤ P 0)

variable (Z : Probe) (x : P.obj Z) (t : SiteB) (y : (underlyingB Z.unop).obj t)

theorem decoded (a : P ⟶ copied) (b : P ⟶ Gbl) (h : readsAux a b) :
    valAt (decode a) Z x t y = valAt b Z x t y := by
  classical
  have e : ∃ u, readsAux a u := ⟨b, h⟩
  have k : readsAux a (decode a) := by
    unfold decode
    rw [dif_pos e]
    exact Classical.choose_spec e
  unfold valAt
  rw [← k Z x, h Z x]

theorem visPlus :
    valAt (front (plusC a b)) Z x t y =
      valAt (front a) Z x t y + valAt (front b) Z x t y := rfl

theorem auxPlus :
    valAt (decode (plusC a b)) Z x t y =
      valAt (decode a) Z x t y + valAt (decode b) Z x t y := by
  exact decoded Z x t y (plusC a b) (obsAdd ⊤ (decode a) (decode b)) (fun _ _ => rfl)

theorem visTimes :
    valAt (front (timesC a b)) Z x t y =
      valAt (front a) Z x t y * valAt (front b) Z x t y + valAt (decode a) Z x t y * valAt (decode b) Z x t y := rfl

theorem auxTimes :
    valAt (decode (timesC a b)) Z x t y =
      valAt (front a) Z x t y * valAt (decode b) Z x t y + valAt (decode a) Z x t y * valAt (front b) Z x t y := by
  exact decoded Z x t y (timesC a b) (obsAdd ⊤ (obsMul ⊤ (front a) (decode b)) (obsMul ⊤ (decode a) (front b))) (fun _ _ => rfl)

theorem visNeg :
    valAt (front (negC a)) Z x t y =
      -valAt (front a) Z x t y := rfl

theorem auxNeg :
    valAt (decode (negC a)) Z x t y =
      -valAt (decode a) Z x t y := by
  exact decoded Z x t y (negC a) (obsNeg ⊤ (decode a)) (fun _ _ => rfl)

theorem visNum (r : Sec) :
    valAt (front (numC P r)) Z x t y =
      r := rfl

theorem auxNum (r : Sec) :
    valAt (decode (numC P r)) Z x t y =
      0 := by
  exact decoded Z x t y (numC P r) (scalar ⊤ P 0) (fun _ _ => rfl)

theorem auxCoord (q : P ⟶ square ⊤) (i : Fin 2) :
    valAt (decode (q ≫ copyCoord i)) Z x t y = 0 := by
  exact decoded Z x t y (q ≫ copyCoord i) (scalar ⊤ P 0) (fun _ _ => rfl)

theorem mulAssocAux (a b c u v w : Sec) :
    (a*b+u*v)*c + (a*v+u*b)*w = a*(b*c+v*w)+u*(b*w+v*c) := by ring

theorem mulCommAux (a b u v : Sec) :
    a*b+u*v = b*a+v*u := by ring

theorem mulDistAux (a b c u v w : Sec) :
    a*(b+c)+u*(v+w) = a*b+u*v+(a*c+u*w) := by ring

theorem productZero (a b u v : Sec) (h : u = 0) : a*b = a*b + u*v := by
  rw [h, zero_mul, add_zero]

theorem binaryMul (q : P ⟶ square ⊤) :
    Nonempty ((q ≫ ((observationObject ⊤).mul ≫ embedCopy)) ≅
      timesC (q ≫ copyCoord 0) (q ≫ copyCoord 1)) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  let a := q ≫ copyCoord 0
  let b := q ≫ copyCoord 1
  exact productZero (valAt (front a) Z x t y) (valAt (front b) Z x t y)
    (valAt (decode a) Z x t y) (valAt (decode b) Z x t y) (auxCoord Z x t y q 0)

theorem lawsC :
    Nonempty (plusC (plusC a b) c ≅ plusC a (plusC b c)) ∧
    Nonempty (plusC a b ≅ plusC b a) ∧
    Nonempty (plusC (numC P 0) a ≅ a) ∧
    Nonempty (plusC (negC a) a ≅ numC P 0) ∧
    Nonempty (timesC (timesC a b) c ≅ timesC a (timesC b c)) ∧
    Nonempty (timesC a b ≅ timesC b a) ∧
    Nonempty (timesC (numC P 1) a ≅ a) ∧
    Nonempty (timesC a (plusC b c) ≅ plusC (timesC a b) (timesC a c)) := by
    refine ⟨(isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_,
      (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_,
      (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_⟩
    all_goals intro Z x t y
    · exact add_assoc (valAt (front a) Z x t y) (valAt (front b) Z x t y) (valAt (front c) Z x t y)
    · exact add_comm (valAt (front a) Z x t y) (valAt (front b) Z x t y)
    · exact zero_add (valAt (front a) Z x t y)
    · exact neg_add_cancel (valAt (front a) Z x t y)
    · simp only [visTimes, auxTimes]
      apply mulAssocAux
    · simp only [visTimes]
      apply mulCommAux
    · simp only [visTimes, visNum, auxNum, one_mul, zero_mul, add_zero]
    · simp only [visTimes, visPlus, auxPlus]
      apply mulDistAux

theorem binaryAdd (q : P ⟶ square ⊤) :
    Nonempty ((q ≫ ((observationObject ⊤).add ≫ embedCopy)) ≅
      plusC (q ≫ copyCoord 0) (q ≫ copyCoord 1)) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  exact Eq.refl (valAt (front (q ≫ copyCoord 0)) Z x t y + valAt (front (q ≫ copyCoord 1)) Z x t y)

def nArrow : copied ⟶ copied := (visible ≫ (observationObject ⊤).neg) ≫ embedCopy

theorem unaryC : Nonempty ((a ≫ nArrow) ≅ negC a) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  exact Eq.refl (-valAt (front a) Z x t y)

def constArrow (r : Sec) : Bicategory.yoneda₀ (carrier Unit) ⟶ copied :=
  Bicategory.yoneda.map (numeral ⊤ r) ≫ embedCopy

theorem nullC (P : Ambient) (r : Sec) :
    Nonempty ((constant P () ≫ constArrow r) ≅ numC P r) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  exact Eq.refl r

def exampleRing : InternalRing ⊤ copied where
  proj := copyCoord
  universal := copySquare
  terminalIso _ a := terminalSource a
  terminalThin _ _ _ m n := parallel m n
  uniqueCell _ _ _ m n := copyParallel m n
  add := (observationObject ⊤).add ≫ embedCopy
  mul := (observationObject ⊤).mul ≫ embedCopy
  neg := nArrow
  zero := constArrow 0
  one := constArrow 1
  plusAt := plusC
  timesAt := timesC
  negAt := negC
  zeroAt P := numC P 0
  oneAt P := numC P 1
  binary _ q := ⟨binaryAdd q, binaryMul q⟩
  unary _ a := unaryC a
  nullary P := ⟨nullC P 0, nullC P 1⟩
  laws _ a b c := lawsC a b c

def hidden (P : Ambient) : P ⟶ copied := pack (scalar ⊤ P 0) (scalar ⊤ P 1)

theorem hiddenIso (P : Ambient) : Nonempty (hidden P ≅ numC P 0) :=
  by
    apply (isoTest _ _).mpr
    intro Z x t y
    exact Eq.refl (0 : Sec)

theorem separates (Z : Probe) (x : P.obj Z) (t : SiteB) (y : (underlyingB Z.unop).obj t) :
    ¬ Nonempty (timesC (hidden P) (hidden P) ≅ timesC (numC P 0) (numC P 0)) := by
  intro e
  have h := (isoTest _ _).mp e Z x t y
  have ha : valAt (decode (hidden P)) Z x t y = 1 :=
    decoded Z x t y (hidden P) (scalar ⊤ P 1) (fun _ _ => rfl)
  have hv : valAt (front (hidden P)) Z x t y = 0 := rfl
  simp only [visTimes, ha, hv, visNum, auxNum, zero_mul, one_mul, zero_add] at h
  let d : ↥(⊤ : Opens base60) := ⟨Dart.first (.northSpoke 0), trivial⟩
  have ne : (1 : ZMod 5) ≠ 0 := by decide
  exact ne (congrFun h d)

theorem failsActs : ¬ Acts exampleRing := by
  intro h
  let P := Bicategory.yoneda₀ (carrier Unit)
  let Z : Probe := op (carrier Unit)
  let t : SiteB := ⟨op (op ((⊤ : MorphismProperty Site).Q.obj (.vertex (.first (.northSpoke 0)))))⟩
  obtain ⟨e⟩ := hiddenIso P
  exact separates (P := P) Z (𝟙 (carrier Unit)) t (Discrete.mk ())
    (((actsIffStable exampleRing).mp h P _ _ _ _ e e).2)

theorem obstructionRealized :
    ∃ (P : Ambient) (a b : P ⟶ copied), (¬ Matches exampleRing a b) ∧
      ¬ ∃ q : P ⟶ square ⊤, q ≫ exampleRing.proj 0 = a ∧ q ≫ exampleRing.proj 1 = b :=
  (obstructionIff exampleRing).mp failsActs

theorem notAutomatic : ¬ ∀ (V : Opens base60) (F : Ambient) (R : InternalRing V F), Acts R :=
  fun h => failsActs (h ⊤ copied exampleRing)

end
#print axioms Probe
#print axioms Gbl
#print axioms Copy
#print axioms copyCat
#print axioms copyThin
#print axioms copyExt
#print axioms copyIso
#print axioms moveCopy
#print axioms moveCell
#print axioms copied
#print axioms packAt
#print axioms pack
#print axioms forgetAt
#print axioms visible
#print axioms copyParallel
#print axioms embedCopy
#print axioms copyEquiv
#print axioms copyCoord
#print axioms copySquare
#print axioms Sec
#print axioms readsAux
#print axioms decode
#print axioms valAt
#print axioms front
#print axioms isoTest
#print axioms plusC
#print axioms timesC
#print axioms negC
#print axioms numC
#print axioms decoded
#print axioms visPlus
#print axioms auxPlus
#print axioms visTimes
#print axioms auxTimes
#print axioms visNeg
#print axioms auxNeg
#print axioms visNum
#print axioms auxNum
#print axioms auxCoord
#print axioms mulAssocAux
#print axioms mulCommAux
#print axioms mulDistAux
#print axioms productZero
#print axioms binaryMul
#print axioms lawsC
#print axioms binaryAdd
#print axioms nArrow
#print axioms unaryC
#print axioms constArrow
#print axioms nullC
#print axioms exampleRing
#print axioms hidden
#print axioms hiddenIso
#print axioms separates
#print axioms failsActs
#print axioms obstructionRealized
#print axioms notAutomatic
end KUOS.Architecture.C60PhaseObservationV15
