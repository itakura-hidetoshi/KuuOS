import KUOS.Architecture.QiC60SharedEdgeNativeIncidenceCoherenceV6_24
import Mathlib.CategoryTheory.Limits.IsLimit

/-!
Qi v6.25 R1 candidate, not Lean-tested.
The genuine v6.23 Cat-valued incidence diagram has an explicit strict
ordinary categorical limit: the dependent product of ALL 360 native
flag categories. A coordinate is recovered from its own supporting face.
Prove the universal property for arbitrary cones in Cat, not only a
pointwise bijection. Keep all flag and polygon-sector types separate.
The global horizontal bifunctor and identities restrict exactly to
the independently certified v6.23/v6.24 local structures.
This is an ordinary Cat limit for this specific product diagram,
NOT a claim of arbitrary stack descent, geometric five-cell fillers,
a strict 3-category of original cells, or general hyperdescent.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV625
open CategoryTheory
open CategoryTheory.Limits
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV624
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section

abbrev SelectedV625Global (a b : Fin 9) :=
  (q : SelectedV623Flag) → SelectedV623Local q a b

def selectedV625Project (s : Site) (a b : Fin 9) :
    SelectedV625Global a b ⥤ SelectedV623Fibre s a b where
  obj X q := X q.val
  map f q := f q.val
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV625Project_restrict {s t : Site} (h : s ≤ t) (a b : Fin 9) :
    selectedV625Project s a b ⋙ selectedV623Restrict h a b =
      selectedV625Project t a b := rfl

/-- Each flag is recovered from its supporting face, without identifying
any two coordinates. -/
def selectedV625FaceEval (q : SelectedV623Flag) (a b : Fin 9) :
    SelectedV623Fibre (Site.face (selectedV623Face q)) a b ⥤
      SelectedV623Local q a b :=
  Pi.eval (fun r : SelectedV623Over (Site.face (selectedV623Face q)) =>
    SelectedV623Local r.val a b) ⟨q, le_rfl⟩

theorem selectedV625Project_faceEval (q : SelectedV623Flag) (a b : Fin 9) :
    selectedV625Project (Site.face (selectedV623Face q)) a b ⋙
      selectedV625FaceEval q a b =
    Pi.eval (fun r : SelectedV623Flag => SelectedV623Local r a b) q := rfl

def selectedV625Cone (a b : Fin 9) :
    Cone (selectedV623Diagram a b) where
  pt := Cat.of (SelectedV625Global a b)
  π :=
    { app s := (selectedV625Project s a b).toCatHom
      naturality {s t} f := by
        apply Cat.ext
        change 𝟭 (SelectedV625Global a b) ⋙ selectedV625Project t a b =
          selectedV625Project s a b ⋙ selectedV623Restrict (leOfHom f) a b
        exact (selectedV625Project_restrict (leOfHom f) a b).symm }

/-- A genuine functor out of an arbitrary cone point, recovered facewise. -/
def selectedV625LiftFunctor {a b : Fin 9}
    (T : Cone (selectedV623Diagram a b)) : T.pt ⥤ SelectedV625Global a b :=
  Functor.pi' (fun q : SelectedV623Flag =>
    (T.π.app (Site.face (selectedV623Face q))).toFunctor ⋙
      selectedV625FaceEval q a b)

def selectedV625Lift {a b : Fin 9}
    (T : Cone (selectedV623Diagram a b)) :
    T.pt ⟶ (selectedV625Cone a b).pt :=
  (selectedV625LiftFunctor T).toCatHom

theorem selectedV625Lift_fac {a b : Fin 9}
    (T : Cone (selectedV623Diagram a b)) (s : Site) :
    selectedV625Lift T ≫ (selectedV625Cone a b).π.app s = T.π.app s := by
  apply Cat.ext
  change selectedV625LiftFunctor T ⋙ selectedV625Project s a b =
    (T.π.app s).toFunctor
  apply Functor.pi_ext
  intro q
  have H := T.w (homOfLE q.property)
  have H' := congrArg
    (fun F : T.pt ⟶ (selectedV623Diagram a b).obj
        (Site.face (selectedV623Face q.val)) =>
      F.toFunctor ⋙ selectedV625FaceEval q.val a b) H
  exact H'.symm

theorem selectedV625Lift_uniq {a b : Fin 9}
    (T : Cone (selectedV623Diagram a b))
    (m : T.pt ⟶ (selectedV625Cone a b).pt)
    (h : ∀ s : Site, m ≫ (selectedV625Cone a b).π.app s = T.π.app s) :
    m = selectedV625Lift T := by
  apply Cat.ext
  change m.toFunctor = selectedV625LiftFunctor T
  apply Functor.pi_ext
  intro q
  exact congrArg
    (fun F : T.pt ⟶ (selectedV623Diagram a b).obj
        (Site.face (selectedV623Face q)) =>
      F.toFunctor ⋙ selectedV625FaceEval q a b)
    (h (Site.face (selectedV623Face q)))

/-- Strict ordinary limit in mathlib's actual category Cat. -/
def selectedV625IsLimit (a b : Fin 9) :
    IsLimit (selectedV625Cone a b) where
  lift := selectedV625Lift
  fac := selectedV625Lift_fac
  uniq := selectedV625Lift_uniq

theorem selectedV625Faces_obj_reflect {a b : Fin 9}
    (X Y : SelectedV625Global a b) :
    X = Y ↔ ∀ p : Polygon,
      (selectedV625Project (Site.face p) a b).obj X =
        (selectedV625Project (Site.face p) a b).obj Y := by
  constructor
  · intro h p
    exact congrArg (selectedV625Project (Site.face p) a b).obj h
  · intro h
    funext q
    exact congrArg
      (fun Z : SelectedV623Fibre (Site.face (selectedV623Face q)) a b =>
        Z ⟨q, le_rfl⟩) (h (selectedV623Face q))

theorem selectedV625Faces_hom_reflect {a b : Fin 9}
    {X Y : SelectedV625Global a b} (f g : X ⟶ Y) :
    f = g ↔ ∀ p : Polygon,
      (selectedV625Project (Site.face p) a b).map f =
        (selectedV625Project (Site.face p) a b).map g := by
  constructor
  · intro h p
    exact congrArg (selectedV625Project (Site.face p) a b).map h
  · intro h
    funext q
    exact congrArg
      (fun k : (selectedV625Project (Site.face (selectedV623Face q)) a b).obj X ⟶
          (selectedV625Project (Site.face (selectedV623Face q)) a b).obj Y =>
        k ⟨q, le_rfl⟩) (h (selectedV623Face q))

def selectedV625Horizontal (a b c : Fin 9) :
    (SelectedV625Global a b × SelectedV625Global b c) ⥤
      SelectedV625Global a c where
  obj X q := (selectedV623LocalHorizontal q a b c).obj (X.1 q, X.2 q)
  map f q := (selectedV623LocalHorizontal q a b c).map (f.1 q, f.2 q)
  map_id X := by
    funext q
    exact (selectedV623LocalHorizontal q a b c).map_id (X.1 q, X.2 q)
  map_comp {X Y Z} f g := by
    funext q
    exact (selectedV623LocalHorizontal q a b c).map_comp
      (X := (X.1 q, X.2 q)) (Y := (Y.1 q, Y.2 q)) (Z := (Z.1 q, Z.2 q))
      (f.1 q, f.2 q) (g.1 q, g.2 q)

theorem selectedV625Horizontal_project (s : Site) (a b c : Fin 9) :
    selectedV625Horizontal a b c ⋙ selectedV625Project s a c =
      (selectedV625Project s a b).prod (selectedV625Project s b c) ⋙
        selectedV623Horizontal s a b c := rfl

def selectedV625Identity (a : Fin 9) : SelectedV625Global a a :=
  fun q => nativeV622Object
    (KUOS.Architecture.QiC60SharedEdgeV621.nativeV621Id (selectedV624Route q a))

theorem selectedV625Identity_project (s : Site) (a : Fin 9) :
    (selectedV625Project s a a).obj (selectedV625Identity a) =
      selectedV624Identity s a := rfl

theorem selectedV625Hom_nonempty_iff {a b : Fin 9}
    (X Y : SelectedV625Global a b) :
    Nonempty (X ⟶ Y) ↔ ∀ q : SelectedV623Flag, Nonempty (X q ⟶ Y q) := by
  constructor
  · rintro ⟨f⟩ q
    exact ⟨f q⟩
  · intro h
    exact ⟨fun q => Classical.choice (h q)⟩

theorem selectedV625NoNOne {a : Fin 9}
    (X : SelectedV625Global a a) (q : SelectedV623Flag)
    (h : nativeK5NaturalityCount (X q).term.p94cGroupWord = 1) :
    ¬ Nonempty (X ⟶ selectedV625Identity a) := by
  intro k
  have hq := (selectedV625Hom_nonempty_iff X (selectedV625Identity a)).mp k q
  exact nativeV622NoNOne (X q).term h hq

#print axioms SelectedV625Global
#print axioms selectedV625Project
#print axioms selectedV625Project_restrict
#print axioms selectedV625FaceEval
#print axioms selectedV625Project_faceEval
#print axioms selectedV625Cone
#print axioms selectedV625LiftFunctor
#print axioms selectedV625Lift
#print axioms selectedV625Lift_fac
#print axioms selectedV625Lift_uniq
#print axioms selectedV625IsLimit
#print axioms selectedV625Faces_obj_reflect
#print axioms selectedV625Faces_hom_reflect
#print axioms selectedV625Horizontal
#print axioms selectedV625Horizontal_project
#print axioms selectedV625Identity
#print axioms selectedV625Identity_project
#print axioms selectedV625Hom_nonempty_iff
#print axioms selectedV625NoNOne

end
end KUOS.Architecture.QiC60SharedEdgeV625
