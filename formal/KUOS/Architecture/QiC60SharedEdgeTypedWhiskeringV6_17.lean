import KUOS.Architecture.QiC60SharedEdgeStrictJointDescentV6_16

/-!
Qi v6.17 R1: genuine typed four-cell whiskering on proof-relevant path
categories. Actual local realization is checked on the generators.
The two horizontal witnesses remain distinct; their Peiffer observations
agree. Descent into an independently declared replacement quotient has
an exact compatibility condition. No new five-cell generator, equality
of four-cell proofs, or unconditional global strict 3-category is assumed.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV617
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV615
open KUOS.Architecture.QiC60SharedEdgeV616
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section
universe u v w z

structure SelectedV617Obj (a b : Fin 9) where
  val : SelectedV613Three a b

instance selectedV617Quiver (a b : Fin 9) : Quiver (SelectedV617Obj a b) where
  Hom x y := SelectedV613Four x.val y.val

structure SelectedV617LocalObj (e : Edge) (i j : Bool) (a b : Fin 9) where
  val : selectedV613LocalThree e i j a b

instance selectedV617LocalQuiver (e : Edge) (i j : Bool) (a b : Fin 9) :
    Quiver (SelectedV617LocalObj e i j a b) where
  Hom x y := NativeK5StructuralFourCell (faceAt e j) x.val y.val

def selectedV617Arrow {a b : Fin 9} {f g : SelectedV613Three a b}
    (alpha : SelectedV613Four f g) :
    Quiver.Path (⟨f⟩ : SelectedV617Obj a b) ⟨g⟩ :=
  Quiver.Hom.toPath alpha

def selectedV617LocalArrow (e : Edge) (i j : Bool) {a b : Fin 9}
    {f g : selectedV613LocalThree e i j a b}
    (alpha : NativeK5StructuralFourCell (faceAt e j) f g) :
    Quiver.Path (⟨f⟩ : SelectedV617LocalObj e i j a b) ⟨g⟩ :=
  Quiver.Hom.toPath alpha

/-- Genuine left and right whiskering, on the existing four-cell syntax. -/
def selectedV617LeftPre {a b c : Fin 9} (p : SelectedV613Three a b) :
    SelectedV617Obj b c ⥤q Kuu.Raw (SelectedV617Obj a c) where
  obj x := ⟨.trans p x.val⟩
  map alpha := selectedV617Arrow (.precompose p alpha)

def selectedV617RightPre {a b c : Fin 9} (s : SelectedV613Three b c) :
    SelectedV617Obj a b ⥤q Kuu.Raw (SelectedV617Obj a c) where
  obj x := ⟨.trans x.val s⟩
  map alpha := selectedV617Arrow (.postcompose alpha s)

def selectedV617Left {a b c : Fin 9} (p : SelectedV613Three a b) :
    Kuu.Raw (SelectedV617Obj b c) ⥤ Kuu.Raw (SelectedV617Obj a c) :=
  Paths.lift (selectedV617LeftPre p)

def selectedV617Right {a b c : Fin 9} (s : SelectedV613Three b c) :
    Kuu.Raw (SelectedV617Obj a b) ⥤ Kuu.Raw (SelectedV617Obj a c) :=
  Paths.lift (selectedV617RightPre s)

theorem selectedV617Left_arrow {a b c : Fin 9} (p : SelectedV613Three a b)
    {f g : SelectedV613Three b c} (alpha : SelectedV613Four f g) :
    (selectedV617Left p).map (selectedV617Arrow alpha) =
      selectedV617Arrow (.precompose p alpha) :=
  Paths.lift_toPath (selectedV617LeftPre p) alpha

theorem selectedV617Right_arrow {a b c : Fin 9} (s : SelectedV613Three b c)
    {f g : SelectedV613Three a b} (alpha : SelectedV613Four f g) :
    (selectedV617Right s).map (selectedV617Arrow alpha) =
      selectedV617Arrow (.postcompose alpha s) :=
  Paths.lift_toPath (selectedV617RightPre s) alpha

def selectedV617RealizePre (e : Edge) (i j : Bool) (a b : Fin 9) :
    SelectedV617Obj a b ⥤q Kuu.Raw (SelectedV617LocalObj e i j a b) where
  obj x := ⟨selectedV613Realize e i j x.val⟩
  map alpha := selectedV617LocalArrow e i j (selectedV613RealizeFour e i j alpha)

def selectedV617Realize (e : Edge) (i j : Bool) (a b : Fin 9) :
    Kuu.Raw (SelectedV617Obj a b) ⥤ Kuu.Raw (SelectedV617LocalObj e i j a b) :=
  Paths.lift (selectedV617RealizePre e i j a b)

theorem selectedV617Realize_arrow (e : Edge) (i j : Bool)
    {a b : Fin 9} {f g : SelectedV613Three a b} (alpha : SelectedV613Four f g) :
    (selectedV617Realize e i j a b).map (selectedV617Arrow alpha) =
      selectedV617LocalArrow e i j (selectedV613RealizeFour e i j alpha) :=
  Paths.lift_toPath (selectedV617RealizePre e i j a b) alpha

def selectedV617LocalLeftPre (e : Edge) (i j : Bool)
    {a b c : Fin 9} (p : selectedV613LocalThree e i j a b) :
    SelectedV617LocalObj e i j b c ⥤q Kuu.Raw (SelectedV617LocalObj e i j a c) where
  obj x := ⟨.trans p x.val⟩
  map alpha := selectedV617LocalArrow e i j (.precompose p alpha)

def selectedV617LocalRightPre (e : Edge) (i j : Bool)
    {a b c : Fin 9} (s : selectedV613LocalThree e i j b c) :
    SelectedV617LocalObj e i j a b ⥤q Kuu.Raw (SelectedV617LocalObj e i j a c) where
  obj x := ⟨.trans x.val s⟩
  map alpha := selectedV617LocalArrow e i j (.postcompose alpha s)

def selectedV617LocalLeft (e : Edge) (i j : Bool)
    {a b c : Fin 9} (p : selectedV613LocalThree e i j a b) :
    Kuu.Raw (SelectedV617LocalObj e i j b c) ⥤
      Kuu.Raw (SelectedV617LocalObj e i j a c) :=
  Paths.lift (selectedV617LocalLeftPre e i j p)

def selectedV617LocalRight (e : Edge) (i j : Bool)
    {a b c : Fin 9} (s : selectedV613LocalThree e i j b c) :
    Kuu.Raw (SelectedV617LocalObj e i j a b) ⥤
      Kuu.Raw (SelectedV617LocalObj e i j a c) :=
  Paths.lift (selectedV617LocalRightPre e i j s)

theorem selectedV617LocalLeft_arrow (e : Edge) (i j : Bool)
    {a b c : Fin 9} (p : selectedV613LocalThree e i j a b)
    {f g : selectedV613LocalThree e i j b c}
    (alpha : NativeK5StructuralFourCell (faceAt e j) f g) :
    (selectedV617LocalLeft e i j p).map (selectedV617LocalArrow e i j alpha) =
      selectedV617LocalArrow e i j (.precompose p alpha) :=
  Paths.lift_toPath (selectedV617LocalLeftPre e i j p) alpha

theorem selectedV617LocalRight_arrow (e : Edge) (i j : Bool)
    {a b c : Fin 9} (s : selectedV613LocalThree e i j b c)
    {f g : selectedV613LocalThree e i j a b}
    (alpha : NativeK5StructuralFourCell (faceAt e j) f g) :
    (selectedV617LocalRight e i j s).map (selectedV617LocalArrow e i j alpha) =
      selectedV617LocalArrow e i j (.postcompose alpha s) :=
  Paths.lift_toPath (selectedV617LocalRightPre e i j s) alpha

theorem selectedV617Left_realize (e : Edge) (i j : Bool)
    {a b c : Fin 9} (p : SelectedV613Three a b)
    {f g : SelectedV613Three b c} (alpha : SelectedV613Four f g) :
    (selectedV617Realize e i j a c).map
      ((selectedV617Left p).map (selectedV617Arrow alpha)) =
    (selectedV617LocalLeft e i j (selectedV613Realize e i j p)).map
      ((selectedV617Realize e i j b c).map (selectedV617Arrow alpha)) := by
  simp only [selectedV617Left_arrow, selectedV617Realize_arrow,
    selectedV617LocalLeft_arrow]; rfl

theorem selectedV617Right_realize (e : Edge) (i j : Bool)
    {a b c : Fin 9} (s : SelectedV613Three b c)
    {f g : SelectedV613Three a b} (alpha : SelectedV613Four f g) :
    (selectedV617Realize e i j a c).map
      ((selectedV617Right s).map (selectedV617Arrow alpha)) =
    (selectedV617LocalRight e i j (selectedV613Realize e i j s)).map
      ((selectedV617Realize e i j a b).map (selectedV617Arrow alpha)) := by
  simp only [selectedV617Right_arrow, selectedV617Realize_arrow,
    selectedV617LocalRight_arrow]; rfl

/-- The compatibility requirement applies to the independently declared
replacement closure, not to a newly manufactured observation kernel. -/
theorem selectedV617Descent_iff {V : Type u} [Quiver.{v} V]
    {W : Type w} [Quiver.{z} W] (R : Kuu.Relations V) (S : Kuu.Relations W)
    (F : Kuu.Raw V ⥤ Kuu.Raw W) :
    (∃! G : Kuu.Space V R ⥤ Kuu.Space W S,
      Kuu.project V R ⋙ G = F ⋙ Kuu.project W S) ↔
    ∀ (x y : Kuu.Raw V) (f g : x ⟶ y), R f g →
      Kuu.Replaceable S (F.map f) (F.map g) := by
  constructor
  · rintro ⟨G, hG, _⟩ x y f g h
    apply (Kuu.project_exact S _ _).mp
    change (F ⋙ Kuu.project W S).map f = (F ⋙ Kuu.project W S).map g
    rw [← hG]
    exact congrArg (fun k => G.map k) (Kuu.declared_replacement R h)
  · intro hc
    apply Kuu.observer_existsUnique R
    intro x y f g h
    exact (Kuu.project_exact S _ _).mpr (hc x y f g h)

theorem selectedV617Left_descent_iff {a b c : Fin 9}
    (p : SelectedV613Three a b)
    (R : Kuu.Relations (SelectedV617Obj b c))
    (S : Kuu.Relations (SelectedV617Obj a c)) :
    (∃! G : Kuu.Space (SelectedV617Obj b c) R ⥤ Kuu.Space (SelectedV617Obj a c) S,
      Kuu.project (SelectedV617Obj b c) R ⋙ G =
        selectedV617Left p ⋙ Kuu.project (SelectedV617Obj a c) S) ↔
    ∀ (x y : Kuu.Raw (SelectedV617Obj b c)) (f g : x ⟶ y), R f g →
      Kuu.Replaceable S ((selectedV617Left p).map f) ((selectedV617Left p).map g) :=
  selectedV617Descent_iff R S (selectedV617Left p)

theorem selectedV617Right_descent_iff {a b c : Fin 9}
    (s : SelectedV613Three b c)
    (R : Kuu.Relations (SelectedV617Obj a b))
    (S : Kuu.Relations (SelectedV617Obj a c)) :
    (∃! G : Kuu.Space (SelectedV617Obj a b) R ⥤ Kuu.Space (SelectedV617Obj a c) S,
      Kuu.project (SelectedV617Obj a b) R ⋙ G =
        selectedV617Right s ⋙ Kuu.project (SelectedV617Obj a c) S) ↔
    ∀ (x y : Kuu.Raw (SelectedV617Obj a b)) (f g : x ⟶ y), R f g →
      Kuu.Replaceable S ((selectedV617Right s).map f) ((selectedV617Right s).map g) :=
  selectedV617Descent_iff R S (selectedV617Right s)

/-- A structural discriminator, not a complete invariant of the proof. -/
def selectedV617LeadingTag {a b : Fin 9} {f g : SelectedV613Three a b}
    (alpha : SelectedV613Four f g) : Bool := by
  induction alpha with
  | pentagonator => exact false
  | ident _ => exact false
  | reverse _ ih => exact ih
  | trans _ _ ih _ => exact ih
  | precompose _ _ _ => exact false
  | postcompose _ _ _ => exact true

theorem selectedV617Horizontal_distinct {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    selectedV613HorizontalTarget alpha beta ≠ selectedV613HorizontalSource alpha beta := by
  intro he
  have ht := congrArg (fun w => selectedV617LeadingTag w) he
  change true = false at ht
  exact Bool.noConfusion ht

theorem selectedV617Horizontal_peiffer (e : Edge) (i j : Bool)
    {a b c : Fin 9} {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    (selectedV613RealizeFour e i j (selectedV613HorizontalTarget alpha beta)).toUniversalPeifferRelator =
      (selectedV613RealizeFour e i j (selectedV613HorizontalSource alpha beta)).toUniversalPeifferRelator :=
  selectedV613HorizontalPeiffer e i j alpha beta

theorem selectedV617Horizontal_strictBoundary (e : Edge) (i : Bool)
    {a b c : Fin 9} {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    selectedV615Step (selectedV615JointData e i) f ≫
        selectedV615Step (selectedV615JointData e i) h =
      selectedV615Step (selectedV615JointData e i) g ≫
        selectedV615Step (selectedV615JointData e i) k := by
  rw [← selectedV615Step_comp (selectedV615JointData e i) f h,
    ← selectedV615Step_comp (selectedV615JointData e i) g k]
  exact selectedV616GenuineFour_sound e i (selectedV613HorizontalTarget alpha beta)

/-- Exact proof-level obstruction: the two actual horizontal witnesses
can become equal only through the specified replacement closure. -/
theorem selectedV617Horizontal_exact {a b c : Fin 9}
    (R : Kuu.Relations (SelectedV617Obj a c))
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    (Kuu.project (SelectedV617Obj a c) R).map
      (selectedV617Arrow (selectedV613HorizontalTarget alpha beta)) =
    (Kuu.project (SelectedV617Obj a c) R).map
      (selectedV617Arrow (selectedV613HorizontalSource alpha beta)) ↔
    Kuu.Replaceable R
      (selectedV617Arrow (selectedV613HorizontalTarget alpha beta))
      (selectedV617Arrow (selectedV613HorizontalSource alpha beta)) :=
  Kuu.project_exact R _ _

/-- Four genuine composable four-cells.  This equality is in the existing
noncommutative Peiffer observer, NOT the free four-cell proof type. -/
theorem selectedV617MiddleFour_peiffer (e : Edge) (i j : Bool)
    {a b c : Fin 9} {f g l : SelectedV613Three a b} {h k m : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (alpha' : SelectedV613Four g l)
    (beta : SelectedV613Four h k) (beta' : SelectedV613Four k m) :
    (selectedV613RealizeFour e i j
      (selectedV613HorizontalTarget (.trans alpha alpha') (.trans beta beta'))).toUniversalPeifferRelator =
    (selectedV613RealizeFour e i j
      (.trans (selectedV613HorizontalTarget alpha beta)
        (selectedV613HorizontalTarget alpha' beta'))).toUniversalPeifferRelator := by
  rfl

#print axioms SelectedV617Obj
#print axioms selectedV617Quiver
#print axioms SelectedV617LocalObj
#print axioms selectedV617LocalQuiver
#print axioms selectedV617Arrow
#print axioms selectedV617LocalArrow
#print axioms selectedV617LeftPre
#print axioms selectedV617RightPre
#print axioms selectedV617Left
#print axioms selectedV617Right
#print axioms selectedV617Left_arrow
#print axioms selectedV617Right_arrow
#print axioms selectedV617RealizePre
#print axioms selectedV617Realize
#print axioms selectedV617Realize_arrow
#print axioms selectedV617LocalLeftPre
#print axioms selectedV617LocalRightPre
#print axioms selectedV617LocalLeft
#print axioms selectedV617LocalRight
#print axioms selectedV617LocalLeft_arrow
#print axioms selectedV617LocalRight_arrow
#print axioms selectedV617Left_realize
#print axioms selectedV617Right_realize
#print axioms selectedV617Descent_iff
#print axioms selectedV617Left_descent_iff
#print axioms selectedV617Right_descent_iff
#print axioms selectedV617LeadingTag
#print axioms selectedV617Horizontal_distinct
#print axioms selectedV617Horizontal_peiffer
#print axioms selectedV617Horizontal_strictBoundary
#print axioms selectedV617Horizontal_exact
#print axioms selectedV617MiddleFour_peiffer

end
end KUOS.Architecture.QiC60SharedEdgeV617
