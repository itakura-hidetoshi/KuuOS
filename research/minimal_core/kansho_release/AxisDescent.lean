import KUOS.Architecture.DependentOriginationEtaV122
namespace K14AxisDescent
open CategoryTheory CategoryTheory.Bicategory Opposite
open KUOS.Architecture.DependentOriginationEtaV22
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV115 (compareCover splitReflection)
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV118 (Arrows stackGen stackCriterionD stackToRaw stackToRawCriterion)
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w v t l


open KUOS.Architecture.DependentOriginationEtaV119
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV4 (isStackBot)


open KUOS.Architecture.DependentOriginationEtaV120
open Pseudofunctor.DescentData Pseudofunctor.LocallyDiscreteOpToCat


open KUOS.Architecture.DependentOriginationEtaV121


open KUOS.Architecture.DependentOriginationEtaV122
variable {C : Type u} [Category.{u} C] {X : C}
  {F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}} {R S : Sieve X}
  {D E : F.DescentData (legsOf R)}

def Compatible (a : ∀ {Y : C} (f : Y ⟶ X), S f → Part D E f) : Prop :=
  ∀ {Y Z : C} (f : Y ⟶ X) (hf : S f) (p : Z ⟶ Y) (q : Z ⟶ X)
    (k : p ≫ f = q) (hq : S q) (h : R q),
    readAt D E (a f hf) p q h k = readAt D E (a q hq) (𝟙 _) q h (Category.id_comp _)

def Extends (a : ∀ {Y : C} (f : Y ⟶ X), S f → Part D E f) (t : D ⟶ E) : Prop :=
  ∀ {Y : C} (f : Y ⟶ X) (hf : S f), shiftedMap (along f) (D := D) (E := E) t = a f hf

variable (a : ∀ {Y : C} (f : Y ⟶ X), S f → Part D E f)

theorem necessary (t : D ⟶ E) (ht : Extends (S := S) (D := D) (E := E) a t) :
    Compatible (S := S) (D := D) (E := E) a := by
  intro Y Z f hf p q k hq h
  rw [← ht f hf, ← ht q hq, readGlobal, readGlobal]

theorem obstruction (bad : ¬ Compatible (S := S) (D := D) (E := E) a) :
    ¬ ∃ t : D ⟶ E, Extends (S := S) (D := D) (E := E) a t := by
  rintro ⟨t,h⟩
  exact bad (necessary a t h)

variable (J : GrothendieckTopology C) [F.IsPrestack J] (hr : R ∈ J X) (hs : S ∈ J X)
include hr hs in
theorem criterion :
    Compatible (S := S) (D := D) (E := E) a ↔
    ∃! t : D ⟶ E, Extends (S := S) (D := D) (E := E) a t := by
  constructor
  · intro h
    exact glueParts (D := D) (E := E) (S := S) ⟨a,h⟩ J hr hs
  · rintro ⟨t,h,_⟩
    exact necessary a t h

include hr hs in
theorem family {I : Type w} (b : ∀ _ : I, ∀ {Y : C} (f : Y ⟶ X), S f → Part D E f) :
    (∀ i, Compatible (S := S) (D := D) (E := E) (b i)) ↔
    ∃! g : I → (D ⟶ E), ∀ i, Extends (S := S) (D := D) (E := E) (b i) (g i) := by
  constructor
  · intro ok
    have h := fun i => (criterion (D := D) (E := E) (b i) J hr hs).mp (ok i)
    choose g hg using fun i => (h i).exists
    refine ⟨g,hg,?_⟩
    intro z hz
    funext i
    exact (h i).unique (hz i) (hg i)
  · rintro ⟨g,h,_⟩ i
    exact necessary (b i) (g i) (h i)

#print axioms necessary
#print axioms obstruction
#print axioms criterion
#print axioms family
end
end K14AxisDescent
