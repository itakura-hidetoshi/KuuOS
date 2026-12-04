import KUOS.Architecture.QiC60SharedEdgeWitnessQuotientCompositionV6_14
import Kuu.Strict
import Mathlib.CategoryTheory.SingleObj

/-!
Qi v6.15 R3 candidate: a strict Kuu completion of the actual shared-edge
three-cell presentations. The three declared relations are identity,
composition and a supplied genuine witness setoid. Reverse terms remain
raw generators; inverse laws are NOT adjoined in this minimal completion.
No equality of raw trees or original four-cell witnesses is asserted.
The AZ/BA path-fold construction is specialized to the existing common,
joint and local presentations, without a numerical observer defining
any of their equivalence relations.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV615
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV614
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section

universe u v w

structure SelectedV615Data where
  Hom : Fin 9 → Fin 9 → Type u
  ident : (a : Fin 9) → Hom a a
  comp : {a b c : Fin 9} → Hom a b → Hom b c → Hom a c
  witnesses : (a b : Fin 9) → Setoid (Hom a b)

structure SelectedV615Obj (_S : SelectedV615Data.{u}) where
  val : Fin 9

instance selectedV615Quiver (S : SelectedV615Data.{u}) : Quiver (SelectedV615Obj S) where
  Hom x y := S.Hom x.val y.val

def selectedV615RawArrow (S : SelectedV615Data.{u}) {a b : Fin 9}
    (f : S.Hom a b) : Quiver.Path (⟨a⟩ : SelectedV615Obj S) ⟨b⟩ :=
  Quiver.Hom.toPath f

inductive SelectedV615Rel (S : SelectedV615Data.{u}) :
    {x y : SelectedV615Obj S} → Quiver.Path x y → Quiver.Path x y → Prop where
  | ident (a : Fin 9) : SelectedV615Rel S
      (selectedV615RawArrow S (S.ident a))
      (Quiver.Path.nil : Quiver.Path (⟨a⟩ : SelectedV615Obj S) ⟨a⟩)
  | compose {a b c : Fin 9} (f : S.Hom a b) (g : S.Hom b c) :
      SelectedV615Rel S (selectedV615RawArrow S (S.comp f g))
        ((selectedV615RawArrow S f).comp (selectedV615RawArrow S g))
  | witness {a b : Fin 9} {f g : S.Hom a b} (h : (S.witnesses a b).r f g) :
      SelectedV615Rel S (selectedV615RawArrow S f) (selectedV615RawArrow S g)

def selectedV615Relations (S : SelectedV615Data.{u}) : Kuu.Relations (SelectedV615Obj S) :=
  fun {_ _} f g => SelectedV615Rel S f g

abbrev SelectedV615Space (S : SelectedV615Data.{u}) :=
  Kuu.Space (SelectedV615Obj S) (selectedV615Relations S)

def selectedV615Project (S : SelectedV615Data.{u}) :
    Kuu.Raw (SelectedV615Obj S) ⥤ SelectedV615Space S :=
  Kuu.project (SelectedV615Obj S) (selectedV615Relations S)

def selectedV615Object (S : SelectedV615Data.{u}) (a : Fin 9) : SelectedV615Space S :=
  (selectedV615Project S).obj ⟨a⟩

def selectedV615Step (S : SelectedV615Data.{u}) {a b : Fin 9}
    (f : S.Hom a b) : selectedV615Object S a ⟶ selectedV615Object S b :=
  (selectedV615Project S).map (selectedV615RawArrow S f)

theorem selectedV615Step_ident (S : SelectedV615Data.{u}) (a : Fin 9) :
    selectedV615Step S (S.ident a) = 𝟙 (selectedV615Object S a) := by
  calc
    _ = (selectedV615Project S).map
        (Quiver.Path.nil : Quiver.Path (⟨a⟩ : SelectedV615Obj S) ⟨a⟩) :=
      Kuu.declared_replacement (selectedV615Relations S) (.ident a)
    _ = _ := (selectedV615Project S).map_id ⟨a⟩

theorem selectedV615Step_comp (S : SelectedV615Data.{u}) {a b c : Fin 9}
    (f : S.Hom a b) (g : S.Hom b c) :
    selectedV615Step S (S.comp f g) = selectedV615Step S f ≫ selectedV615Step S g := by
  calc
    _ = (selectedV615Project S).map
        ((selectedV615RawArrow S f).comp (selectedV615RawArrow S g)) :=
      Kuu.declared_replacement (selectedV615Relations S) (.compose f g)
    _ = _ := (selectedV615Project S).map_comp _ _

theorem selectedV615Step_witness (S : SelectedV615Data.{u}) {a b : Fin 9}
    {f g : S.Hom a b} (h : (S.witnesses a b).r f g) :
    selectedV615Step S f = selectedV615Step S g :=
  Kuu.declared_replacement (selectedV615Relations S) (.witness h)

theorem selectedV615Step_exact (S : SelectedV615Data.{u}) {a b : Fin 9}
    (f g : S.Hom a b) : selectedV615Step S f = selectedV615Step S g ↔
      Kuu.Replaceable (selectedV615Relations S)
        (selectedV615RawArrow S f) (selectedV615RawArrow S g) :=
  Kuu.project_exact (selectedV615Relations S) _ _

theorem selectedV615Step_leftUnit (S : SelectedV615Data.{u}) {a b : Fin 9}
    (f : S.Hom a b) : selectedV615Step S (S.comp (S.ident a) f) = selectedV615Step S f := by
  rw [selectedV615Step_comp, selectedV615Step_ident, Category.id_comp]

theorem selectedV615Step_rightUnit (S : SelectedV615Data.{u}) {a b : Fin 9}
    (f : S.Hom a b) : selectedV615Step S (S.comp f (S.ident b)) = selectedV615Step S f := by
  rw [selectedV615Step_comp, selectedV615Step_ident, Category.comp_id]

theorem selectedV615Step_assoc (S : SelectedV615Data.{u}) {a b c d : Fin 9}
    (f : S.Hom a b) (g : S.Hom b c) (h : S.Hom c d) :
    selectedV615Step S (S.comp (S.comp f g) h) =
      selectedV615Step S (S.comp f (S.comp g h)) := by
  simp only [selectedV615Step_comp, Category.assoc]

/-- BA-style folding of strict paths back to actual typed terms. -/
def selectedV615Fold (S : SelectedV615Data.{u}) {x : SelectedV615Obj S} :
    {y : SelectedV615Obj S} → Quiver.Path x y → S.Hom x.val y.val
  | _, .nil => S.ident x.val
  | _, .cons p f => S.comp (selectedV615Fold S p) f

theorem selectedV615Fold_spec (S : SelectedV615Data.{u}) {x y : SelectedV615Obj S}
    (p : Quiver.Path x y) : selectedV615Step S (selectedV615Fold S p) =
      (selectedV615Project S).map p := by
  induction p with
  | nil => exact selectedV615Step_ident S _
  | cons p f ih =>
    calc
      _ = selectedV615Step S (selectedV615Fold S p) ≫ selectedV615Step S f :=
        selectedV615Step_comp S _ _
      _ = (selectedV615Project S).map p ≫
          (selectedV615Project S).map (selectedV615RawArrow S f) :=
        congrArg (fun k => k ≫ selectedV615Step S f) ih
      _ = _ := ((selectedV615Project S).map_comp p (selectedV615RawArrow S f)).symm

def selectedV615ClassMap (S : SelectedV615Data.{u}) (a b : Fin 9) :
    Quotient (S.witnesses a b) → (selectedV615Object S a ⟶ selectedV615Object S b) :=
  Quotient.lift (selectedV615Step S) (fun _ _ h => selectedV615Step_witness S h)

theorem selectedV615ClassMap_surjective (S : SelectedV615Data.{u}) (a b : Fin 9) :
    Function.Surjective (selectedV615ClassMap S a b) := by
  intro f
  refine Quot.inductionOn f ?_
  intro p
  exact ⟨Quotient.mk (S.witnesses a b) (selectedV615Fold S p), selectedV615Fold_spec S p⟩

/-- A receiver must respect independently declared boundary-typed laws. -/
structure SelectedV615Receiver (S : SelectedV615Data.{u}) (C : Type v) [Category.{w} C] where
  obj : Fin 9 → C
  map : ∀ {a b : Fin 9}, S.Hom a b → (obj a ⟶ obj b)
  map_ident : ∀ a, map (S.ident a) = 𝟙 (obj a)
  map_comp : ∀ {a b c : Fin 9} (f : S.Hom a b) (g : S.Hom b c),
    map (S.comp f g) = map f ≫ map g
  map_witness : ∀ {a b : Fin 9} {f g : S.Hom a b}, (S.witnesses a b).r f g → map f = map g

def selectedV615Prefunctor {S : SelectedV615Data.{u}} {C : Type v} [Category.{w} C]
    (R : SelectedV615Receiver S C) : SelectedV615Obj S ⥤q C where
  obj x := R.obj x.val
  map f := R.map f

def selectedV615RawReceiver {S : SelectedV615Data.{u}} {C : Type v} [Category.{w} C]
    (R : SelectedV615Receiver S C) : Kuu.Raw (SelectedV615Obj S) ⥤ C :=
  Paths.lift (selectedV615Prefunctor R)

theorem selectedV615RawReceiver_arrow {S : SelectedV615Data.{u}} {C : Type v} [Category.{w} C]
    (R : SelectedV615Receiver S C) {a b : Fin 9} (f : S.Hom a b) :
    (selectedV615RawReceiver R).map (selectedV615RawArrow S f) = R.map f :=
  Paths.lift_toPath (selectedV615Prefunctor R) f

theorem selectedV615Receiver_respects {S : SelectedV615Data.{u}} {C : Type v} [Category.{w} C]
    (R : SelectedV615Receiver S C) :
    Kuu.Respects (selectedV615Relations S) (selectedV615RawReceiver R) := by
  intro x y f g h
  cases h with
  | ident a =>
    change (selectedV615RawReceiver R).map (selectedV615RawArrow S (S.ident a)) =
      𝟙 (R.obj a)
    exact (selectedV615RawReceiver_arrow R (S.ident a)).trans (R.map_ident a)
  | compose f g =>
    calc
      _ = R.map f ≫ R.map g := (selectedV615RawReceiver_arrow R _).trans (R.map_comp f g)
      _ = (selectedV615RawReceiver R).map (selectedV615RawArrow S f) ≫
          (selectedV615RawReceiver R).map (selectedV615RawArrow S g) := by
        rw [selectedV615RawReceiver_arrow R f, selectedV615RawReceiver_arrow R g]; rfl
      _ = _ := ((selectedV615RawReceiver R).map_comp
        (selectedV615RawArrow S f) (selectedV615RawArrow S g)).symm
  | witness h =>
    simpa only [selectedV615RawReceiver_arrow] using R.map_witness h

def selectedV615StrictReceiver {S : SelectedV615Data.{u}} {C : Type v} [Category.{w} C]
    (R : SelectedV615Receiver S C) : SelectedV615Space S ⥤ C :=
  Kuu.descend (selectedV615Relations S) (selectedV615RawReceiver R)
    (selectedV615Receiver_respects R)

theorem selectedV615StrictReceiver_step {S : SelectedV615Data.{u}} {C : Type v} [Category.{w} C]
    (R : SelectedV615Receiver S C) {a b : Fin 9} (f : S.Hom a b) :
    (selectedV615StrictReceiver R).map (selectedV615Step S f) = R.map f :=
  selectedV615RawReceiver_arrow R f

theorem selectedV615Receiver_unique {S : SelectedV615Data.{u}} {C : Type v} [Category.{w} C]
    (R : SelectedV615Receiver S C) : ∃! F : SelectedV615Space S ⥤ C,
      selectedV615Project S ⋙ F = selectedV615RawReceiver R :=
  Kuu.observer_existsUnique (selectedV615Relations S) _ (selectedV615Receiver_respects R)

/-- Specialize the minimal envelope to the existing three genuine witness relations. -/
def selectedV615CommonData : SelectedV615Data where
  Hom := SelectedV613Three
  ident := SelectedV613Three.ident
  comp := fun f g => .trans f g
  witnesses := selectedV613Setoid

def selectedV615JointData (e : Edge) (i : Bool) : SelectedV615Data where
  Hom := SelectedV613Three
  ident := SelectedV613Three.ident
  comp := fun f g => .trans f g
  witnesses := selectedV614JointSetoid e i

def selectedV615LocalData (e : Edge) (i j : Bool) : SelectedV615Data where
  Hom := selectedV613LocalThree e i j
  ident := fun a => selectedV613Realize e i j (.ident a)
  comp := fun f g => .trans f g
  witnesses := selectedV613LocalSetoid e i j

theorem selectedV615CommonClass_notInjective {a b : Fin 9} (f : SelectedV613Three a b) :
    ¬ Function.Injective (selectedV615ClassMap selectedV615CommonData a b) := by
  intro hi
  apply selectedV614RightUnitClass_ne f
  apply hi
  exact selectedV615Step_rightUnit selectedV615CommonData f

theorem selectedV615CommonClass_comp {a b c : Fin 9}
    (f : selectedV614Common a b) (g : selectedV614Common b c) :
    selectedV615ClassMap selectedV615CommonData a c (selectedV614CommonCompose f g) =
      selectedV615ClassMap selectedV615CommonData a b f ≫
        selectedV615ClassMap selectedV615CommonData b c g := by
  refine Quotient.inductionOn f ?_
  intro x
  refine Quotient.inductionOn g ?_
  intro y
  exact selectedV615Step_comp selectedV615CommonData x y

def selectedV615CommonJointReceiver (e : Edge) (i : Bool) :
    SelectedV615Receiver selectedV615CommonData (SelectedV615Space (selectedV615JointData e i)) where
  obj := selectedV615Object (selectedV615JointData e i)
  map f := selectedV615Step (selectedV615JointData e i) f
  map_ident a := selectedV615Step_ident (selectedV615JointData e i) a
  map_comp f g := selectedV615Step_comp (selectedV615JointData e i) f g
  map_witness := by
    intro a b f g h
    rcases h with ⟨w⟩
    exact selectedV615Step_witness (selectedV615JointData e i)
      (fun j => ⟨selectedV613RealizeFour e i j w⟩)

def selectedV615JointLocalReceiver (e : Edge) (i j : Bool) :
    SelectedV615Receiver (selectedV615JointData e i) (SelectedV615Space (selectedV615LocalData e i j)) where
  obj := selectedV615Object (selectedV615LocalData e i j)
  map f := selectedV615Step (selectedV615LocalData e i j) (selectedV613Realize e i j f)
  map_ident a := selectedV615Step_ident (selectedV615LocalData e i j) a
  map_comp f g := selectedV615Step_comp (selectedV615LocalData e i j)
    (selectedV613Realize e i j f) (selectedV613Realize e i j g)
  map_witness := by
    intro a b f g h
    exact selectedV615Step_witness (selectedV615LocalData e i j) (h j)

def selectedV615CommonJointFunctor (e : Edge) (i : Bool) :=
  selectedV615StrictReceiver (selectedV615CommonJointReceiver e i)

def selectedV615JointLocalFunctor (e : Edge) (i j : Bool) :=
  selectedV615StrictReceiver (selectedV615JointLocalReceiver e i j)

def selectedV615CommonLocalFunctor (e : Edge) (i j : Bool) :=
  selectedV615CommonJointFunctor e i ⋙ selectedV615JointLocalFunctor e i j

theorem selectedV615CommonLocal_step (e : Edge) (i j : Bool) {a b : Fin 9}
    (f : SelectedV613Three a b) :
    (selectedV615CommonLocalFunctor e i j).map (selectedV615Step selectedV615CommonData f) =
      selectedV615Step (selectedV615LocalData e i j) (selectedV613Realize e i j f) := by
  change (selectedV615StrictReceiver (selectedV615JointLocalReceiver e i j)).map
    ((selectedV615StrictReceiver (selectedV615CommonJointReceiver e i)).map
      (selectedV615Step selectedV615CommonData f)) = _
  rw [selectedV615StrictReceiver_step]
  exact selectedV615StrictReceiver_step (selectedV615JointLocalReceiver e i j) f

/-- The native additive observations descend through strict Kuu only after
checking all declared relations. Opposite multiplication retains word order. -/
structure SelectedV615AddReadout (S : SelectedV615Data.{u}) (G : Type v) [AddMonoid G] where
  value : ∀ {a b : Fin 9}, S.Hom a b → G
  value_ident : ∀ a, value (S.ident a) = 0
  value_comp : ∀ {a b c : Fin 9} (f : S.Hom a b) (g : S.Hom b c),
    value (S.comp f g) = value f + value g
  value_witness : ∀ {a b : Fin 9} {f g : S.Hom a b}, (S.witnesses a b).r f g → value f = value g

def selectedV615AddReceiver {S : SelectedV615Data.{u}} {G : Type v} [AddMonoid G]
    (R : SelectedV615AddReadout S G) : SelectedV615Receiver S (SingleObj (Multiplicative G)ᵐᵒᵖ) where
  obj _ := SingleObj.star _
  map f := MulOpposite.op (Multiplicative.ofAdd (R.value f))
  map_ident := by
    intro a
    change MulOpposite.op (Multiplicative.ofAdd (R.value (S.ident a))) = (1 : (Multiplicative G)ᵐᵒᵖ)
    rw [R.value_ident, _root_.ofAdd_zero, MulOpposite.op_one]
  map_comp := by
    intro a b c f g
    change MulOpposite.op (Multiplicative.ofAdd (R.value (S.comp f g))) =
      MulOpposite.op (Multiplicative.ofAdd (R.value f + R.value g))
    exact congrArg (fun z : G => MulOpposite.op (Multiplicative.ofAdd z)) (R.value_comp f g)
  map_witness := by
    intro a b f g h
    exact congrArg (fun z : G => MulOpposite.op (Multiplicative.ofAdd z)) (R.value_witness h)

def selectedV615LocalModThree (e : Edge) (i j : Bool) :
    SelectedV615AddReadout (selectedV615LocalData e i j) (ZMod 3) where
  value f := nativeK5NaturalityCountModThree f.p94cGroupWord
  value_ident := by
    intro a
    change nativeK5NaturalityCountModThree 0 = 0
    exact map_zero _
  value_comp := by
    intro a b c f g
    change nativeK5NaturalityCountModThree (f.p94cGroupWord + g.p94cGroupWord) = _
    exact map_add _ _ _
  value_witness := by
    intro a b f g h
    rcases h with ⟨w⟩
    exact w.modThree_sound

abbrev SelectedV615WordQuotient := NativeK5UniversalWordQuotient (D := Site) (E := Site)

def selectedV615LocalWord (e : Edge) (i j : Bool) :
    SelectedV615AddReadout (selectedV615LocalData e i j) SelectedV615WordQuotient where
  value f := nativeK5UniversalWordClass (D := Site) (E := Site) f.p94cGroupWord
  value_ident := by
    intro a
    change nativeK5UniversalWordClass (D := Site) (E := Site) 0 = 0
    exact map_zero _
  value_comp := by
    intro a b c f g
    change nativeK5UniversalWordClass (D := Site) (E := Site) (f.p94cGroupWord + g.p94cGroupWord) = _
    exact map_add _ _ _
  value_witness := by
    intro a b f g h
    rcases h with ⟨w⟩
    exact (QuotientAddGroup.eq_iff_sub_mem).2 w.wordRelator_mem

def selectedV615ModThreeFunctor (e : Edge) (i j : Bool) :=
  selectedV615StrictReceiver (selectedV615AddReceiver (selectedV615LocalModThree e i j))

def selectedV615WordFunctor (e : Edge) (i j : Bool) :=
  selectedV615StrictReceiver (selectedV615AddReceiver (selectedV615LocalWord e i j))

theorem selectedV615Word_both (e : Edge) (i : Bool) {a b : Fin 9} (f : SelectedV613Three a b) :
    (selectedV615LocalWord e i false).value (selectedV613Realize e i false f) =
      (selectedV615LocalWord e i true).value (selectedV613Realize e i true f) :=
  congrArg (nativeK5UniversalWordClass (D := Site) (E := Site)) (selectedV613BothWords e i f)

/-- Use the existing strict Kuu natural-transformation descent on the
constructed carriers; this does not identify source four-cell terms. -/
def selectedV615DescendComparison (S : SelectedV615Data.{u}) {C : Type v} [Category.{w} C]
    {F G : SelectedV615Space S ⥤ C}
    (alpha : selectedV615Project S ⋙ F ⟶ selectedV615Project S ⋙ G) : F ⟶ G :=
  Kuu.descendComparison (selectedV615Relations S) alpha

theorem selectedV615DescendComparison_comp (S : SelectedV615Data.{u}) {C : Type v} [Category.{w} C]
    {F G H : SelectedV615Space S ⥤ C}
    (alpha : selectedV615Project S ⋙ F ⟶ selectedV615Project S ⋙ G)
    (beta : selectedV615Project S ⋙ G ⟶ selectedV615Project S ⋙ H) :
    selectedV615DescendComparison S (alpha ≫ beta) =
      selectedV615DescendComparison S alpha ≫ selectedV615DescendComparison S beta :=
  Kuu.descendComparison_comp (selectedV615Relations S) alpha beta

#print axioms SelectedV615Data
#print axioms SelectedV615Obj
#print axioms selectedV615Quiver
#print axioms selectedV615RawArrow
#print axioms SelectedV615Rel
#print axioms selectedV615Relations
#print axioms SelectedV615Space
#print axioms selectedV615Project
#print axioms selectedV615Object
#print axioms selectedV615Step
#print axioms selectedV615Step_ident
#print axioms selectedV615Step_comp
#print axioms selectedV615Step_witness
#print axioms selectedV615Step_exact
#print axioms selectedV615Step_leftUnit
#print axioms selectedV615Step_rightUnit
#print axioms selectedV615Step_assoc
#print axioms selectedV615Fold
#print axioms selectedV615Fold_spec
#print axioms selectedV615ClassMap
#print axioms selectedV615ClassMap_surjective
#print axioms SelectedV615Receiver
#print axioms selectedV615Prefunctor
#print axioms selectedV615RawReceiver
#print axioms selectedV615RawReceiver_arrow
#print axioms selectedV615Receiver_respects
#print axioms selectedV615StrictReceiver
#print axioms selectedV615StrictReceiver_step
#print axioms selectedV615Receiver_unique
#print axioms selectedV615CommonData
#print axioms selectedV615JointData
#print axioms selectedV615LocalData
#print axioms selectedV615CommonClass_notInjective
#print axioms selectedV615CommonClass_comp
#print axioms selectedV615CommonJointReceiver
#print axioms selectedV615JointLocalReceiver
#print axioms selectedV615CommonJointFunctor
#print axioms selectedV615JointLocalFunctor
#print axioms selectedV615CommonLocalFunctor
#print axioms selectedV615CommonLocal_step
#print axioms SelectedV615AddReadout
#print axioms selectedV615AddReceiver
#print axioms selectedV615LocalModThree
#print axioms SelectedV615WordQuotient
#print axioms selectedV615LocalWord
#print axioms selectedV615ModThreeFunctor
#print axioms selectedV615WordFunctor
#print axioms selectedV615Word_both
#print axioms selectedV615DescendComparison
#print axioms selectedV615DescendComparison_comp

end
end KUOS.Architecture.QiC60SharedEdgeV615
