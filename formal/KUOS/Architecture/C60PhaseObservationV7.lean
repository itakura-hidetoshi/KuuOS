import KUOS.Architecture.C60PhaseObservationV6
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: ring operations on pseudonatural descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV7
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
set_option maxHeartbeats 128000000
set_option maxRecDepth 32768
noncomputable section

open KUOS.Architecture.C60PhaseObservationV4 KUOS.Architecture.C60PhaseObservationV6
open KUOS.Architecture.DependentOriginationEtaV6

variable {ι : Type} (U : ι → Opens base60) (V : Opens base60)
  (j : ∀ i, U i ⟶ V) (h : V ≤ iSup U)
  {X Y : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)}
  {P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}}

/-- The five operation codes are addition, multiplication, negation, zero and one.
Unused arguments are ignored. Codes do not label positions in a pentagon. -/
def calcAt {W : Opens base60} (k : Fin 5) (a b : X ⟶ sectionStack W) : X ⟶ sectionStack W :=
  match k.val with
  | 0 => sumAt a b
  | 1 => mulAt a b
  | 2 => a ≫ oppositeMap W
  | 3 => unitAt X W 0
  | _ => unitAt X W 1

theorem calcCongr {W : Opens base60} (k : Fin 5) {a b c d : X ⟶ sectionStack W}
    (p : Nonempty (a ≅ c)) (q : Nonempty (b ≅ d)) :
    Nonempty (calcAt k a b ≅ calcAt k c d) := by
  rcases k with ⟨n, hn⟩
  have e : n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 := by omega
  rcases e with rfl | rfl | rfl | rfl | rfl
  · exact (binaryCongr p q).1
  · exact (binaryCongr p q).2
  · exact ⟨(Bicategory.postcomp X (oppositeMap W)).mapIso (Classical.choice p)⟩
  · exact ⟨Iso.refl _⟩
  · exact ⟨Iso.refl _⟩

theorem calcRestrict {W T : Opens base60} (r : T ⟶ W) (k : Fin 5)
    (a b : X ⟶ sectionStack W) :
    Nonempty ((calcAt k a b ≫ restrictStack r) ≅
      calcAt k (a ≫ restrictStack r) (b ≫ restrictStack r)) := by
  obtain ⟨p,q,s,t,u⟩ := restrictions r a b
  rcases k with ⟨n, hn⟩
  have e : n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 := by omega
  rcases e with rfl | rfl | rfl | rfl | rfl
  · exact p
  · exact q
  · exact s
  · exact t
  · exact u

theorem calcPull {W : Opens base60} (f : Y ⟶ X) (k : Fin 5) (a b : X ⟶ sectionStack W) :
    Nonempty (calcAt k (f ≫ a) (f ≫ b) ≅ (f ≫ calcAt k a b)) := by
  rcases k with ⟨n, hn⟩
  have e : n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 := by omega
  rcases e with rfl | rfl | rfl | rfl | rfl <;>
    exact (sectionTest _ _).mpr (fun _ _ => rfl)

def calcFamily (k : Fin 5) (a b : (compatibleFamily X U).FullSubcategory) :
    (compatibleFamily X U).FullSubcategory := by
  refine ⟨fun i => calcAt k (a.obj i) (b.obj i), ?_⟩
  intro i l
  obtain ⟨p⟩ := calcRestrict (infLELeft (U i) (U l)) k (a.obj i) (b.obj i)
  obtain ⟨q⟩ := calcRestrict (infLERight (U i) (U l)) k (a.obj l) (b.obj l)
  obtain ⟨e⟩ := calcCongr k (a.property i l) (b.property i l)
  exact ⟨p ≪≫ e ≪≫ q.symm⟩

theorem globalExt {C : Cat.{0,0}} {F G : C ⟶ Cat.of (X ⟶ sectionStack V)}
    (m n : F ⟶ G) : m = n := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply targetThin

def globalApp (k : Fin 5) (A B : P ⟶ Bicategory.yoneda₀ (sectionStack V))
    (Z : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ) :
    P.obj Z ⥤ (Z.unop ⟶ sectionStack V) where
  obj x := calcAt k ((A.app Z).toFunctor.obj x) ((B.app Z).toFunctor.obj x)
  map m := (Classical.choice (calcCongr k
    (isoFromMap _ V _ _ ((A.app Z).toFunctor.map m))
    (isoFromMap _ V _ _ ((B.app Z).toFunctor.map m)))).hom
  map_id _ := by apply targetThin
  map_comp _ _ := by apply targetThin

def globalOp (k : Fin 5) (A B : P ⟶ Bicategory.yoneda₀ (sectionStack V)) :
    P ⟶ Bicategory.yoneda₀ (sectionStack V) where
  app Z := (globalApp V k A B Z).toCatHom
  naturality {Z T} f := by
    apply Cat.Hom.isoMk
    refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
    exact (Classical.choice (calcCongr k
      ⟨(Cat.Hom.toNatIso (A.naturality f)).app x⟩
      ⟨(Cat.Hom.toNatIso (B.naturality f)).app x⟩)) ≪≫
        (Classical.choice (calcPull f.unop k ((A.app Z).toFunctor.obj x) ((B.app Z).toFunctor.obj x)))
  naturality_naturality _ := by apply globalExt
  naturality_id _ := by apply globalExt
  naturality_comp _ _ := by apply globalExt

def localApp (k : Fin 5) (A B : P ⟶ families U) (Z : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ) :
    P.obj Z ⥤ (compatibleFamily Z.unop U).FullSubcategory where
  obj x := calcFamily U k ((A.app Z).toFunctor.obj x) ((B.app Z).toFunctor.obj x)
  map m := ⟨fun i => (Classical.choice (calcCongr k
    (isoFromMap _ (U i) _ _ (((A.app Z).toFunctor.map m).hom i))
    (isoFromMap _ (U i) _ _ (((B.app Z).toFunctor.map m).hom i)))).hom⟩
  map_id _ := by apply familyThin
  map_comp _ _ := by apply familyThin

def localOp (k : Fin 5) (A B : P ⟶ families U) : P ⟶ families U where
  app Z := (localApp U k A B Z).toCatHom
  naturality {Z T} f := by
    apply componentIso
    intro x i
    exact (Classical.choice (calcCongr k
      (isoFromMap _ (U i) _ _ (((A.naturality f).hom.toNatTrans.app x).hom i))
      (isoFromMap _ (U i) _ _ (((B.naturality f).hom.toNatTrans.app x).hom i)))) ≪≫
      (Classical.choice (calcPull f.unop k (((A.app Z).toFunctor.obj x).obj i)
        (((B.app Z).toFunctor.obj x).obj i)))
  naturality_naturality _ := by apply familyCellExt
  naturality_id _ := by apply familyCellExt
  naturality_comp _ _ := by apply familyCellExt

def forward (k : Fin 5) (A B : P ⟶ Bicategory.yoneda₀ (sectionStack V)) :
    (globalOp V k A B ≫ (represented U V j h).hom) ≅
    localOp U k (A ≫ (represented U V j h).hom) (B ≫ (represented U V j h).hom) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
  apply componentIso
  intro x i
  exact Classical.choice (calcRestrict (j i) k ((A.app Z).toFunctor.obj x) ((B.app Z).toFunctor.obj x))

def backwardOp (k : Fin 5) (A B : P ⟶ families U) :
    (localOp U k A B ≫ (represented U V j h).inv) ≅
    globalOp V k (A ≫ (represented U V j h).inv) (B ≫ (represented U V j h).inv) := by
  let E := represented U V j h
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
  apply Cat.Hom.isoMk
  refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
  apply Classical.choice
  apply (jointFamily Z.unop U V j h _ _).mpr
  intro i
  let c := Cat.Hom.toNatIso (modificationAt E.counit Z)
  let arg := fun D : P ⟶ families U => (D.app Z).toFunctor.obj x
  let get := fun D : P ⟶ families U => (E.inv.app Z).toFunctor.obj (arg D)
  have lift (D : P ⟶ families U) :
      Nonempty ((get D ≫ restrictStack (j i)) ≅ (arg D).obj i) :=
    isoFromMap _ (U i) _ _ ((c.app (arg D)).hom.hom i)
  obtain ⟨p⟩ := lift (localOp U k A B)
  obtain ⟨q⟩ := calcCongr k (lift A) (lift B)
  obtain ⟨r⟩ := calcRestrict (j i) k (get A) (get B)
  exact ⟨p ≪≫ q.symm ≪≫ r.symm⟩

theorem globalParallel {A B : P ⟶ Bicategory.yoneda₀ (sectionStack V)} (m n : A ⟶ B) : m = n := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro Z
  apply globalExt

theorem globalLaws (a b c : P ⟶ Bicategory.yoneda₀ (sectionStack V)) :
    Nonempty (globalOp V 0 (globalOp V 0 a b) c ≅ globalOp V 0 a (globalOp V 0 b c)) ∧
    Nonempty (globalOp V 0 a b ≅ globalOp V 0 b a) ∧
    Nonempty (globalOp V 0 (globalOp V 3 a a) a ≅ a) ∧
    Nonempty (globalOp V 0 (globalOp V 2 a a) a ≅ globalOp V 3 a a) ∧
    Nonempty (globalOp V 1 (globalOp V 1 a b) c ≅ globalOp V 1 a (globalOp V 1 b c)) ∧
    Nonempty (globalOp V 1 a b ≅ globalOp V 1 b a) ∧
    Nonempty (globalOp V 1 (globalOp V 4 a a) a ≅ a) ∧
    Nonempty (globalOp V 1 a (globalOp V 0 b c) ≅ globalOp V 0 (globalOp V 1 a b) (globalOp V 1 a c)) := by
  have laws := fun (Z : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ) (x : P.obj Z) =>
    ringLaws ((a.app Z).toFunctor.obj x) ((b.app Z).toFunctor.obj x) ((c.app Z).toFunctor.obj x)
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  all_goals
    constructor
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
    apply Cat.Hom.isoMk
    refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
  · exact Classical.choice ((laws Z x).1)
  · exact Classical.choice ((laws Z x).2.1)
  · exact Classical.choice ((laws Z x).2.2.1)
  · exact Classical.choice ((laws Z x).2.2.2.1)
  · exact Classical.choice ((laws Z x).2.2.2.2.1)
  · exact Classical.choice ((laws Z x).2.2.2.2.2.1)
  · exact Classical.choice ((laws Z x).2.2.2.2.2.2.1)
  · exact Classical.choice ((laws Z x).2.2.2.2.2.2.2)

theorem localParallel {A B : P ⟶ families U} (m n : A ⟶ B) : m = n := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro Z
  apply familyCellExt

theorem localLaws (a b c : P ⟶ families U) :
    Nonempty (localOp U 0 (localOp U 0 a b) c ≅ localOp U 0 a (localOp U 0 b c)) ∧
    Nonempty (localOp U 0 a b ≅ localOp U 0 b a) ∧
    Nonempty (localOp U 0 (localOp U 3 a a) a ≅ a) ∧
    Nonempty (localOp U 0 (localOp U 2 a a) a ≅ localOp U 3 a a) ∧
    Nonempty (localOp U 1 (localOp U 1 a b) c ≅ localOp U 1 a (localOp U 1 b c)) ∧
    Nonempty (localOp U 1 a b ≅ localOp U 1 b a) ∧
    Nonempty (localOp U 1 (localOp U 4 a a) a ≅ a) ∧
    Nonempty (localOp U 1 a (localOp U 0 b c) ≅ localOp U 0 (localOp U 1 a b) (localOp U 1 a c)) := by
  have laws := fun (Z : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ) (x : P.obj Z) (i : ι) =>
    ringLaws (((a.app Z).toFunctor.obj x).obj i) (((b.app Z).toFunctor.obj x).obj i) (((c.app Z).toFunctor.obj x).obj i)
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  all_goals
    constructor
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
    apply componentIso
    intro x i
  · exact Classical.choice ((laws Z x i).1)
  · exact Classical.choice ((laws Z x i).2.1)
  · exact Classical.choice ((laws Z x i).2.2.1)
  · exact Classical.choice ((laws Z x i).2.2.2.1)
  · exact Classical.choice ((laws Z x i).2.2.2.2.1)
  · exact Classical.choice ((laws Z x i).2.2.2.2.2.1)
  · exact Classical.choice ((laws Z x i).2.2.2.2.2.2.1)
  · exact Classical.choice ((laws Z x i).2.2.2.2.2.2.2)

end
#print axioms calcAt
#print axioms calcCongr
#print axioms calcRestrict
#print axioms calcPull
#print axioms calcFamily
#print axioms globalExt
#print axioms globalApp
#print axioms globalOp
#print axioms localApp
#print axioms localOp
#print axioms forward
#print axioms backwardOp
#print axioms globalParallel
#print axioms globalLaws
#print axioms localParallel
#print axioms localLaws
end KUOS.Architecture.C60PhaseObservationV7
