import KUOS.Architecture.QiC60SharedEdgeStrictKuuCompletionV6_15

/-!
Qi v6.16 R1 candidate: exact joint strict reflection and boundary descent.
Use the already certified v6.15 typed presentations. Equality after taking
both local compositional closures need not reflect into the closure of
the joint witness relation. State the exact criterion and retain its failure.
BA-style representative descent is on full typed arrows, not scalar readouts.
The BB-style horizontal interface is conditional on actual typed whiskering,
its compatibility, and reflection; no new genuine four-cell is asserted.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV616
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV614
open KUOS.Architecture.QiC60SharedEdgeV615
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section
universe u v w

abbrev SelectedV616Hom (S : SelectedV615Data.{u}) (a b : Fin 9) :=
  selectedV615Object S a ⟶ selectedV615Object S b

/-- Reuse the BA-style path fold already instantiated in v6.15. -/
theorem selectedV616Step_surjective (S : SelectedV615Data.{u}) (a b : Fin 9) :
    Function.Surjective (fun f : S.Hom a b => selectedV615Step S f) := by
  intro f
  refine Quot.inductionOn f ?_
  intro p
  exact ⟨selectedV615Fold S p, selectedV615Fold_spec S p⟩

theorem selectedV616CommonJoint_step (e : Edge) (i : Bool) {a b : Fin 9}
    (f : SelectedV613Three a b) :
    (selectedV615CommonJointFunctor e i).map (selectedV615Step selectedV615CommonData f) =
      selectedV615Step (selectedV615JointData e i) f :=
  selectedV615StrictReceiver_step (selectedV615CommonJointReceiver e i) f

theorem selectedV616JointLocal_step (e : Edge) (i j : Bool) {a b : Fin 9}
    (f : SelectedV613Three a b) :
    (selectedV615JointLocalFunctor e i j).map (selectedV615Step (selectedV615JointData e i) f) =
      selectedV615Step (selectedV615LocalData e i j) (selectedV613Realize e i j f) :=
  selectedV615StrictReceiver_step (selectedV615JointLocalReceiver e i j) f

theorem selectedV616CommonJoint_surjective (e : Edge) (i : Bool) (a b : Fin 9) :
    Function.Surjective (fun f : SelectedV616Hom selectedV615CommonData a b =>
      (selectedV615CommonJointFunctor e i).map f) := by
  intro q
  obtain ⟨f, hf⟩ := selectedV616Step_surjective (selectedV615JointData e i) a b q
  exact ⟨selectedV615Step selectedV615CommonData f,
    (selectedV616CommonJoint_step e i f).trans hf⟩

abbrev SelectedV616Both (e : Edge) (i : Bool) (a b : Fin 9) :=
  (j : Bool) → SelectedV616Hom (selectedV615LocalData e i j) a b

def selectedV616BothMap (e : Edge) (i : Bool) {a b : Fin 9}
    (f : SelectedV616Hom (selectedV615JointData e i) a b) :
    SelectedV616Both e i a b :=
  fun j => (selectedV615JointLocalFunctor e i j).map f

def selectedV616BothRaw (e : Edge) (i : Bool) {a b : Fin 9}
    (f : SelectedV613Three a b) : SelectedV616Both e i a b :=
  fun j => selectedV615Step (selectedV615LocalData e i j) (selectedV613Realize e i j f)

theorem selectedV616Both_step (e : Edge) (i : Bool) {a b : Fin 9}
    (f : SelectedV613Three a b) :
    selectedV616BothMap e i (selectedV615Step (selectedV615JointData e i) f) =
      selectedV616BothRaw e i f := by
  funext j
  exact selectedV616JointLocal_step e i j f

theorem selectedV616Both_comp (e : Edge) (i : Bool) {a b c : Fin 9}
    (f : SelectedV616Hom (selectedV615JointData e i) a b)
    (g : SelectedV616Hom (selectedV615JointData e i) b c) (j : Bool) :
    selectedV616BothMap e i (f ≫ g) j =
      selectedV616BothMap e i f j ≫ selectedV616BothMap e i g j :=
  (selectedV615JointLocalFunctor e i j).map_comp f g

theorem selectedV616Both_factor (e : Edge) (i : Bool) {a b : Fin 9}
    (f : SelectedV616Hom selectedV615CommonData a b) (j : Bool) :
    selectedV616BothMap e i ((selectedV615CommonJointFunctor e i).map f) j =
      (selectedV615CommonLocalFunctor e i j).map f := rfl

/-- Exact image: both arrows must come from ONE common representative. -/
theorem selectedV616Both_range_iff (e : Edge) (i : Bool) (a b : Fin 9)
    (q : SelectedV616Both e i a b) :
    q ∈ Set.range (fun f : SelectedV616Hom (selectedV615JointData e i) a b =>
      selectedV616BothMap e i f) ↔ ∃ f : SelectedV613Three a b,
      selectedV616BothRaw e i f = q := by
  constructor
  · rintro ⟨f, hf⟩
    obtain ⟨g, hg⟩ := selectedV616Step_surjective (selectedV615JointData e i) a b f
    refine ⟨g, ?_⟩
    calc
      _ = selectedV616BothMap e i (selectedV615Step (selectedV615JointData e i) g) :=
        (selectedV616Both_step e i g).symm
      _ = q := (congrArg (fun z => selectedV616BothMap e i z) hg).trans hf
  · rintro ⟨f, hf⟩
    exact ⟨selectedV615Step (selectedV615JointData e i) f,
      (selectedV616Both_step e i f).trans hf⟩

/-- No reflection is inferred from the old, unsaturated joint setoid. -/
def SelectedV616Reflects (e : Edge) (i : Bool) (a b : Fin 9) : Prop :=
  ∀ f g : SelectedV613Three a b,
    selectedV616BothRaw e i f = selectedV616BothRaw e i g →
    selectedV615Step (selectedV615JointData e i) f =
      selectedV615Step (selectedV615JointData e i) g

theorem selectedV616JointFaithful_iff (e : Edge) (i : Bool) (a b : Fin 9) :
    Function.Injective (fun f : SelectedV616Hom (selectedV615JointData e i) a b =>
      selectedV616BothMap e i f) ↔ SelectedV616Reflects e i a b := by
  constructor
  · intro hi f g h
    apply hi
    exact (selectedV616Both_step e i f).trans (h.trans (selectedV616Both_step e i g).symm)
  · intro hr x y h
    obtain ⟨f, hf⟩ := selectedV616Step_surjective (selectedV615JointData e i) a b x
    obtain ⟨g, hg⟩ := selectedV616Step_surjective (selectedV615JointData e i) a b y
    subst x
    subst y
    apply hr f g
    exact (selectedV616Both_step e i f).symm.trans (h.trans (selectedV616Both_step e i g))

def SelectedV616Closure (S : SelectedV615Data.{u}) {a b : Fin 9}
    (f g : S.Hom a b) : Prop :=
  Kuu.Replaceable (selectedV615Relations S)
    (selectedV615RawArrow S f) (selectedV615RawArrow S g)

theorem selectedV616Closure_iff (S : SelectedV615Data.{u}) {a b : Fin 9}
    (f g : S.Hom a b) :
    SelectedV616Closure S f g ↔ selectedV615Step S f = selectedV615Step S g :=
  (selectedV615Step_exact S f g).symm

theorem selectedV616JointClosure_sound (e : Edge) (i j : Bool) {a b : Fin 9}
    {f g : SelectedV613Three a b}
    (h : SelectedV616Closure (selectedV615JointData e i) f g) :
    SelectedV616Closure (selectedV615LocalData e i j)
      (selectedV613Realize e i j f) (selectedV613Realize e i j g) := by
  apply (selectedV616Closure_iff _ _ _).mpr
  have he := (selectedV616Closure_iff _ _ _).mp h
  exact (selectedV616JointLocal_step e i j f).symm.trans
    ((congrArg (fun z => (selectedV615JointLocalFunctor e i j).map z) he).trans
      (selectedV616JointLocal_step e i j g))

theorem selectedV616Reflection_iff_closure (e : Edge) (i : Bool) (a b : Fin 9) :
    SelectedV616Reflects e i a b ↔ ∀ f g : SelectedV613Three a b,
      (∀ j : Bool, SelectedV616Closure (selectedV615LocalData e i j)
        (selectedV613Realize e i j f) (selectedV613Realize e i j g)) →
      SelectedV616Closure (selectedV615JointData e i) f g := by
  constructor
  · intro hr f g h
    apply (selectedV616Closure_iff _ _ _).mpr
    apply hr f g
    funext j
    exact (selectedV616Closure_iff _ _ _).mp (h j)
  · intro hr f g h
    apply (selectedV616Closure_iff _ _ _).mp
    apply hr f g
    intro j
    exact (selectedV616Closure_iff _ _ _).mpr (congrFun h j)

theorem selectedV616LocalObstruction (e : Edge) (i j : Bool) {a b : Fin 9}
    {f g : SelectedV613Three a b}
    (hne : ¬ SelectedV616Closure (selectedV615LocalData e i j)
      (selectedV613Realize e i j f) (selectedV613Realize e i j g)) :
    ¬ SelectedV616Closure (selectedV615JointData e i) f g :=
  fun h => hne (selectedV616JointClosure_sound e i j h)

/-- BA-style interface on a surjective typed hom realization. -/
theorem selectedV616UniqueDescent {A : Type u} {B : Type v} {C : Type w}
    (q : A → B) (hs : Function.Surjective q) (obs : A → C) :
    (∃! h : B → C, ∀ x, h (q x) = obs x) ↔
      ∀ x y, q x = q y → obs x = obs y := by
  constructor
  · rintro ⟨h, hh, _⟩ x y he
    exact (hh x).symm.trans ((congrArg h he).trans (hh y))
  · intro hr
    let h : B → C := fun b => obs (Classical.choose (hs b))
    have hh : ∀ x, h (q x) = obs x := by
      intro x
      exact hr _ _ (Classical.choose_spec (hs (q x)))
    refine ⟨h, hh, ?_⟩
    intro k hk
    funext b
    obtain ⟨x, hx⟩ := hs b
    subst b
    exact (hk x).trans (hh x).symm

theorem selectedV616JointBoundaryDescent_iff (e : Edge) (i : Bool) (a b : Fin 9)
    {B : Type v} (obs : SelectedV613Three a b → B) :
    (∃! h : SelectedV616Hom (selectedV615JointData e i) a b → B,
      ∀ f, h (selectedV615Step (selectedV615JointData e i) f) = obs f) ↔
    ∀ f g : SelectedV613Three a b,
      SelectedV616Closure (selectedV615JointData e i) f g → obs f = obs g := by
  have hd := selectedV616UniqueDescent
    (fun f : SelectedV613Three a b => selectedV615Step (selectedV615JointData e i) f)
    (selectedV616Step_surjective (selectedV615JointData e i) a b) obs
  constructor
  · intro he f g h
    exact hd.mp he f g ((selectedV616Closure_iff _ _ _).mp h)
  · intro hr
    apply hd.mpr
    intro f g h
    exact hr f g ((selectedV616Closure_iff _ _ _).mpr h)

/-- A genuine common four-cell still implies joint strict equality. -/
theorem selectedV616GenuineFour_sound (e : Edge) (i : Bool) {a b : Fin 9}
    {f g : SelectedV613Three a b} (w : SelectedV613Four f g) :
    selectedV615Step (selectedV615JointData e i) f =
      selectedV615Step (selectedV615JointData e i) g :=
  selectedV615Step_witness (selectedV615JointData e i)
    (fun j => ⟨selectedV613RealizeFour e i j w⟩)

/-- Conditional horizontal square reflection, with actual typed boundaries.
    A BB whiskering must first supply the two parallel arrows and their
    local compatibility; this theorem does not manufacture such whiskering. -/
theorem selectedV616Square_reflect (e : Edge) (i : Bool) {a b c d : Fin 9}
    (hr : SelectedV616Reflects e i a d)
    (f : SelectedV616Hom (selectedV615JointData e i) a b)
    (g : SelectedV616Hom (selectedV615JointData e i) b d)
    (h : SelectedV616Hom (selectedV615JointData e i) a c)
    (k : SelectedV616Hom (selectedV615JointData e i) c d)
    (hloc : ∀ j : Bool,
      selectedV616BothMap e i f j ≫ selectedV616BothMap e i g j =
        selectedV616BothMap e i h j ≫ selectedV616BothMap e i k j) :
    f ≫ g = h ≫ k := by
  apply (selectedV616JointFaithful_iff e i a d).mpr hr
  funext j
  exact (selectedV616Both_comp e i f g j).trans
    ((hloc j).trans (selectedV616Both_comp e i h k j).symm)

/-- The kernel of the common-to-joint map is precisely the joint closure. -/
theorem selectedV616CommonJoint_kernel_iff (e : Edge) (i : Bool) {a b : Fin 9}
    (f g : SelectedV613Three a b) :
    (selectedV615CommonJointFunctor e i).map (selectedV615Step selectedV615CommonData f) =
      (selectedV615CommonJointFunctor e i).map (selectedV615Step selectedV615CommonData g) ↔
      SelectedV616Closure (selectedV615JointData e i) f g := by
  rw [selectedV616CommonJoint_step e i f, selectedV616CommonJoint_step e i g]
  exact (selectedV616Closure_iff _ _ _).symm

#print axioms SelectedV616Hom
#print axioms selectedV616Step_surjective
#print axioms selectedV616CommonJoint_step
#print axioms selectedV616JointLocal_step
#print axioms selectedV616CommonJoint_surjective
#print axioms SelectedV616Both
#print axioms selectedV616BothMap
#print axioms selectedV616BothRaw
#print axioms selectedV616Both_step
#print axioms selectedV616Both_comp
#print axioms selectedV616Both_factor
#print axioms selectedV616Both_range_iff
#print axioms SelectedV616Reflects
#print axioms selectedV616JointFaithful_iff
#print axioms SelectedV616Closure
#print axioms selectedV616Closure_iff
#print axioms selectedV616JointClosure_sound
#print axioms selectedV616Reflection_iff_closure
#print axioms selectedV616LocalObstruction
#print axioms selectedV616UniqueDescent
#print axioms selectedV616JointBoundaryDescent_iff
#print axioms selectedV616GenuineFour_sound
#print axioms selectedV616Square_reflect
#print axioms selectedV616CommonJoint_kernel_iff

end
end KUOS.Architecture.QiC60SharedEdgeV616
