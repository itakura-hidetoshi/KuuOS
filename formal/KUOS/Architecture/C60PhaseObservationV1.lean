import KUOS.Architecture.QiWuxingPentagonUnifiedV3_5
import KUOS.Architecture.DependentOriginationEtaV4
import Mathlib.Topology.Sheaves.SheafOfFunctions
import Mathlib.Algebra.Category.Ring.Limits
import Mathlib.Algebra.AddTorsor.Basic

/-! C60 phase charts, the sheaf of observations and its discrete DO probe.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

The opens are subsets of the actual darts. No inversion of a raw incidence
restriction is used. Only the section object is sent to the localized site.
-/
namespace KUOS.Architecture.C60PhaseObservationV1
open CategoryTheory Opposite TopologicalSpace
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.WuxingCyclicPaths KUOS.Architecture.WuxingPentagonUnified
open KUOS.Architecture.DependentOriginationEtaV3 KUOS.Architecture.DependentOriginationEtaV4
open KUOS.DependentOriginationHigherStackCarrierV2_9

set_option autoImplicit false
set_option maxHeartbeats 4000000
set_option maxRecDepth 4096
noncomputable section

def base60 : TopCat := @TopCat.of Dart ⊥

/-- Every physical cell sees precisely its incident vertices. -/
def support (s : Site) : Opens base60 :=
  ⟨{d : Dart | Site.vertex d ≤ s}, by trivial⟩

theorem supportMono {s t : Site} (h : s ≤ t) : support s ≤ support t :=
  fun d hd => le_trans (show Site.vertex d ≤ s from hd) h

/-- Actual pentagon sections, with no duplicate positions. -/
def chart (g : NativeC60FivePhaseGauge) (v : Vertex) :
    FivePhase ≃ ↥(support (.face (.pentagon v))) := by
  let f : Slot → ↥(support (.face (.pentagon v))) :=
    fun s => ⟨incidentDart v s, incidentDart_endpoint v s⟩
  refine (fivefoldSlotEquiv g v).trans (Equiv.ofBijective f ⟨?_, ?_⟩)
  · intro s t h
    have inj : ∀ w : Vertex, ∀ i j : Slot, incidentDart w i = incidentDart w j → i = j := by
      decide
    exact inj v s t (congrArg (fun x : ↥(support (.face (.pentagon v))) => x.val) h)
  · rintro ⟨d, hd⟩
    change Dart.endpoint d = v at hd
    have cover : ∀ x : Dart, ∃ i : Slot, incidentDart x.endpoint i = x := by decide
    obtain ⟨i, hi⟩ := cover d
    rw [hd] at hi
    exact ⟨i, Subtype.ext hi⟩

@[reducible]
def localTorsor (g : NativeC60FivePhaseGauge) (v : Vertex) :
    AddTorsor FivePhase ↥(support (.face (.pentagon v))) := by
  let e := chart g v
  exact {
    vadd := fun a x => e (a + e.symm x)
    vsub := fun x y => e.symm x - e.symm y
    nonempty := ⟨e 0⟩
    zero_vadd := by intro x; change e (0 + e.symm x) = x; simp
    add_vadd := by
      intro a b x
      change e (a + b + e.symm x) = e (a + e.symm (e (b + e.symm x)))
      simp [add_assoc]
    vsub_vadd' := by
      intro x y
      change e (e.symm x - e.symm y + e.symm y) = x
      simp
    vadd_vsub' := by
      intro a x
      change e.symm (e (a + e.symm x)) - e.symm x = a
      simp }

theorem changeFrame (g h : NativeC60FivePhaseGauge) (v : Vertex) (p : FivePhase) :
    chart g v p = chart h v (p + g v - h v) := by
  apply Subtype.ext
  change incidentDart v (nativeC60GaugeSlot g v p) =
    incidentDart v (nativeC60GaugeSlot h v (p + g v - h v))
  apply congrArg (incidentDart v)
  apply nativeC60SlotIndex_injective
  rw [nativeC60GaugeSlot_index, nativeC60GaugeSlot_index]
  change p + g v = p + g v - h v + h v
  exact (sub_add_cancel _ _).symm

/-- Pullback of all observations, with pointwise ring operations. -/
def observations : TopCat.Presheaf CommRingCat.{0} base60 where
  obj U := CommRingCat.of (U.unop → FivePhase)
  map {_ _} i := CommRingCat.ofHom {
    toFun := fun f => f ∘ i.unop
    map_one' := rfl
    map_mul' := fun _ _ => rfl
    map_zero' := rfl
    map_add' := fun _ _ => rfl }
  map_id _ := by apply CommRingCat.hom_ext; apply RingHom.ext; intro f; rfl
  map_comp _ _ := by apply CommRingCat.hom_ext; apply RingHom.ext; intro f; rfl

theorem observationsSheaf : observations.IsSheaf := by
  apply (CategoryTheory.Presheaf.isSheaf_iff_isSheaf_forget
    (Opens.grothendieckTopology base60) observations (forget CommRingCat)).mpr
  exact TopCat.Presheaf.toType_isSheaf base60 FivePhase

def ringSheaf : TopCat.Sheaf CommRingCat.{0} base60 :=
  ⟨observations, observationsSheaf⟩

def readChart (g : NativeC60FivePhaseGauge) (v : Vertex) :
    (observations.obj (op (support (.face (.pentagon v))))) ≃+* (FivePhase → FivePhase) where
  toFun f := fun p => f (chart g v p)
  invFun f := fun x => f ((chart g v).symm x)
  left_inv f := by funext x; exact congrArg f ((chart g v).apply_symm_apply x)
  right_inv f := by funext p; exact congrArg f ((chart g v).symm_apply_apply p)
  map_mul' _ _ := rfl
  map_add' _ _ := rfl

theorem readCovariant (g h : NativeC60FivePhaseGauge) (v : Vertex)
    (f : observations.obj (op (support (.face (.pentagon v))))) (p : FivePhase) :
    readChart g v f p = readChart h v f (p + g v - h v) :=
  congrArg f (changeFrame g h v p)

def sectionSystem (U : Opens base60) :
    Pseudofunctor (LocallyDiscrete ((PhysicalLocalizationᵒᵖ)ᵒᵖ)) Cat.{0,0} where
  obj _ := Cat.of (Discrete (ringSheaf.obj.obj (op U)))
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

def sectionStack (U : Opens base60) :
    DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas :=
  ⟨sectionSystem U, isStackOfGroupoid localizedFaceAtlas physicalIso physicalNonempty _⟩

def sectionEvaluation (s : Site) (U : Opens base60) :
    (physicalEta.obj ⟨s⟩ ⟶ sectionStack U) ≌ Discrete (ringSheaf.obj.obj (op U)) :=
  physicalEvaluation s (sectionStack U)

theorem detect (s : Site) (U : Opens base60) (f g : ringSheaf.obj.obj (op U)) :
    Nonempty ((sectionEvaluation s U).inverse.obj ⟨f⟩ ≅
      (sectionEvaluation s U).inverse.obj ⟨g⟩) ↔ f = g := by
  constructor
  · rintro ⟨i⟩
    let e := sectionEvaluation s U
    exact Discrete.eq_of_hom ((e.counitIso.app ⟨f⟩).symm ≪≫
      e.functor.mapIso i ≪≫ e.counitIso.app ⟨g⟩).hom
  · rintro rfl
    exact ⟨Iso.refl _⟩

/-- The twelve genuine chart readouts jointly detect the global DO class. -/
theorem globalTest (s : Site) (g : NativeC60FivePhaseGauge)
    (f h : ringSheaf.obj.obj (op ⊤)) :
    Nonempty ((sectionEvaluation s ⊤).inverse.obj ⟨f⟩ ≅
      (sectionEvaluation s ⊤).inverse.obj ⟨h⟩) ↔
    ∀ v : Vertex,
      let i : support (.face (.pentagon v)) ⟶ ⊤ := homOfLE le_top
      readChart g v (observations.map i.op f) = readChart g v (observations.map i.op h) := by
  rw [detect]
  constructor
  · rintro rfl v
    rfl
  · intro e
    funext x
    let d : Dart := x.val
    let y : ↥(support (.face (.pentagon (Dart.endpoint d)))) := ⟨d, rfl⟩
    exact congrFun ((readChart g (Dart.endpoint d)).injective (e (Dart.endpoint d))) y

end
#print axioms base60
#print axioms support
#print axioms supportMono
#print axioms chart
#print axioms localTorsor
#print axioms changeFrame
#print axioms observations
#print axioms observationsSheaf
#print axioms ringSheaf
#print axioms readChart
#print axioms readCovariant
#print axioms sectionSystem
#print axioms sectionStack
#print axioms sectionEvaluation
#print axioms detect
#print axioms globalTest
end KUOS.Architecture.C60PhaseObservationV1
