import KUOS.Architecture.QiC60StrictHorizontalComparisonDescentV6_66

/-!
Qi v6.67 R1 authored candidate, not yet certified.
The actual v6.26 native associator and unitors extend to natural
isomorphisms between the v6.66 receivers. Read their components on the
physical edges and recover them by v6.65 comparison descent.
Pentagon and triangle use the existing v6.21/v6.22 witness quotient
equations. No new replacement relation, strictification of native
objects, raw witness identification, or global strict 3-category.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV667
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV624
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

variable {a b c d e : Fin 9}

/-- The identity receiver uses the actual 360-flag identity family. -/
def selectedV667Unit (a : Fin 9) : SelectedV665Receiver a a where
  obj _ := selectedV625Identity a
  map _ := 𝟙 _
  map_id _ := rfl
  map_comp _ _ := (Category.id_comp _).symm

def selectedV667Assoc (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) (H : SelectedV665Receiver c d) :
    selectedV666Receiver (selectedV666Receiver F G) H ≅
      selectedV666Receiver F (selectedV666Receiver G H) :=
  NatIso.ofComponents
    (fun X => selectedV626Assoc (flag := fun q : SelectedV623Flag => q)
      (F.obj X) (G.obj X) (H.obj X))
    (by
      intro X Y f
      funext q
      exact nativeV622Assoc_natural
        (f := (F.obj X q).term) (f' := (F.obj Y q).term)
        (g := (G.obj X q).term) (g' := (G.obj Y q).term)
        (h := (H.obj X q).term) (h' := (H.obj Y q).term)
        (F.map f q) (G.map f q) (H.map f q))

def selectedV667Left (F : SelectedV665Receiver a b) :
    selectedV666Receiver (selectedV667Unit a) F ≅ F :=
  NatIso.ofComponents
    (fun X => selectedV626Left (flag := fun q : SelectedV623Flag => q) (F.obj X))
    (by
      intro X Y f
      funext q
      change nativeV622Comp
        (nativeV622HorizontalClass
          (nativeV621Class (.ident ((selectedV625Identity a) q).term)) (F.map f q))
        (nativeV621Class (.leftUnit (F.obj Y q).term)) =
        nativeV622Comp (nativeV621Class (.leftUnit (F.obj X q).term)) (F.map f q)
      rw [nativeV626Horizontal_pre]
      exact nativeV622Left_natural (F.map f q))

def selectedV667Right (F : SelectedV665Receiver a b) :
    selectedV666Receiver F (selectedV667Unit b) ≅ F :=
  NatIso.ofComponents
    (fun X => selectedV626Right (flag := fun q : SelectedV623Flag => q) (F.obj X))
    (by
      intro X Y f
      funext q
      change nativeV622Comp
        (nativeV622HorizontalClass (F.map f q)
          (nativeV621Class (.ident ((selectedV625Identity b) q).term)))
        (nativeV621Class (.rightUnit (F.obj Y q).term)) =
        nativeV622Comp (nativeV621Class (.rightUnit (F.obj X q).term)) (F.map f q)
      rw [nativeV626Horizontal_post]
      exact nativeV622Right_natural (F.map f q))

def selectedV667AssocLocal (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) (H : SelectedV665Receiver c d) :=
  selectedV665Read (selectedV667Assoc F G H).hom

def selectedV667LeftLocal (F : SelectedV665Receiver a b) :=
  selectedV665Read (selectedV667Left F).hom

def selectedV667RightLocal (F : SelectedV665Receiver a b) :=
  selectedV665Read (selectedV667Right F).hom

theorem selectedV667AssocLift (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) (H : SelectedV665Receiver c d) :
    selectedV665Lift (selectedV667AssocLocal F G H) = (selectedV667Assoc F G H).hom :=
  selectedV665Lift_read _

theorem selectedV667AssocInvLift (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) (H : SelectedV665Receiver c d) :
    selectedV665Lift (selectedV665Read (selectedV667Assoc F G H).inv) =
      (selectedV667Assoc F G H).inv :=
  selectedV665Lift_read _

theorem selectedV667LeftLift (F : SelectedV665Receiver a b) :
    selectedV665Lift (selectedV667LeftLocal F) = (selectedV667Left F).hom :=
  selectedV665Lift_read _

theorem selectedV667RightLift (F : SelectedV665Receiver a b) :
    selectedV665Lift (selectedV667RightLocal F) = (selectedV667Right F).hom :=
  selectedV665Lift_read _

/-- Coherence at the native comparison level, not equality of
differently parenthesized raw three-cell terms. -/
theorem selectedV667Pentagon (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) (H : SelectedV665Receiver c d)
    (I : SelectedV665Receiver d e) :
    (selectedV667Assoc (selectedV666Receiver F G) H I).hom ≫
      (selectedV667Assoc F G (selectedV666Receiver H I)).hom =
    (selectedV666GlobalHorizontal (selectedV667Assoc F G H).hom (𝟙 I) ≫
      (selectedV667Assoc F (selectedV666Receiver G H) I).hom) ≫
        selectedV666GlobalHorizontal (𝟙 F) (selectedV667Assoc G H I).hom := by
  apply NatTrans.ext
  funext X q
  let f := (F.obj X q).term
  let g := (G.obj X q).term
  let h := (H.obj X q).term
  let k := (I.obj X q).term
  change nativeV622Comp
      (nativeV621Class (.associator (.trans f g) h k))
      (nativeV621Class (.associator f g (.trans h k))) =
    nativeV622Comp
      (nativeV622Comp
        (nativeV622HorizontalClass (nativeV621Class (.associator f g h))
          (nativeV621Class (.ident k)))
        (nativeV621Class (.associator f (.trans g h) k)))
      (nativeV622HorizontalClass (nativeV621Class (.ident f))
        (nativeV621Class (.associator g h k)))
  rw [nativeV626Horizontal_post, nativeV626Horizontal_pre]
  exact nativeV622Pentagon f g h k

theorem selectedV667Triangle (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) :
    (selectedV667Assoc F (selectedV667Unit b) G).hom ≫
      selectedV666GlobalHorizontal (𝟙 F) (selectedV667Left G).hom =
    selectedV666GlobalHorizontal (selectedV667Right F).hom (𝟙 G) := by
  apply NatTrans.ext
  funext X q
  let f := (F.obj X q).term
  let g := (G.obj X q).term
  change nativeV622Comp
      (nativeV621Class (.associator f ((selectedV625Identity b) q).term g))
      (nativeV622HorizontalClass (nativeV621Class (.ident f))
        (nativeV621Class (.leftUnit g))) =
    nativeV622HorizontalClass (nativeV621Class (.rightUnit f))
      (nativeV621Class (.ident g))
  rw [nativeV626Horizontal_pre, nativeV626Horizontal_post]
  exact nativeV622Triangle f g

/-- Compose local compatible families first, then descend. -/
theorem selectedV667PentagonLift (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) (H : SelectedV665Receiver c d)
    (I : SelectedV665Receiver d e) :
    selectedV665Lift (selectedV665Comp
      (selectedV667AssocLocal (selectedV666Receiver F G) H I)
      (selectedV667AssocLocal F G (selectedV666Receiver H I))) =
    selectedV665Lift (selectedV665Comp
      (selectedV665Comp
        (selectedV666LocalHorizontal (selectedV667AssocLocal F G H) (selectedV665Id I))
        (selectedV667AssocLocal F (selectedV666Receiver G H) I))
      (selectedV666LocalHorizontal (selectedV665Id F) (selectedV667AssocLocal G H I))) := by
  simp only [selectedV665Lift_comp, selectedV666Lift_horizontal,
    selectedV665Lift_id, selectedV667AssocLift]
  exact selectedV667Pentagon F G H I

theorem selectedV667TriangleLift (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) :
    selectedV665Lift (selectedV665Comp
      (selectedV667AssocLocal F (selectedV667Unit b) G)
      (selectedV666LocalHorizontal (selectedV665Id F) (selectedV667LeftLocal G))) =
    selectedV665Lift
      (selectedV666LocalHorizontal (selectedV667RightLocal F) (selectedV665Id G)) := by
  simp only [selectedV665Lift_comp, selectedV666Lift_horizontal,
    selectedV665Lift_id, selectedV667AssocLift, selectedV667LeftLift, selectedV667RightLift]
  exact selectedV667Triangle F G

theorem selectedV667PentagonLocal (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) (H : SelectedV665Receiver c d)
    (I : SelectedV665Receiver d e) :
    selectedV665Comp
      (selectedV667AssocLocal (selectedV666Receiver F G) H I)
      (selectedV667AssocLocal F G (selectedV666Receiver H I)) =
    selectedV665Comp
      (selectedV665Comp
        (selectedV666LocalHorizontal (selectedV667AssocLocal F G H) (selectedV665Id I))
        (selectedV667AssocLocal F (selectedV666Receiver G H) I))
      (selectedV666LocalHorizontal (selectedV665Id F) (selectedV667AssocLocal G H I)) := by
  apply (selectedV665ComparisonEquiv _ _).symm.injective
  exact selectedV667PentagonLift F G H I

theorem selectedV667TriangleLocal (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) :
    selectedV665Comp (selectedV667AssocLocal F (selectedV667Unit b) G)
      (selectedV666LocalHorizontal (selectedV665Id F) (selectedV667LeftLocal G)) =
    selectedV666LocalHorizontal (selectedV667RightLocal F) (selectedV665Id G) := by
  apply (selectedV665ComparisonEquiv _ _).symm.injective
  exact selectedV667TriangleLift F G

theorem selectedV667AssocSite (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) (H : SelectedV665Receiver c d)
    (s : Site) (X : SelectedV664Space) :
    (selectedV625Project s a d).map ((selectedV667Assoc F G H).hom.app X) =
      (selectedV624AssocAt ((selectedV625Project s a b).obj (F.obj X))
        ((selectedV625Project s b c).obj (G.obj X))
        ((selectedV625Project s c d).obj (H.obj X))).hom := rfl

theorem selectedV667LeftSite (F : SelectedV665Receiver a b)
    (s : Site) (X : SelectedV664Space) :
    (selectedV625Project s a b).map ((selectedV667Left F).hom.app X) =
      (selectedV624LeftAt ((selectedV625Project s a b).obj (F.obj X))).hom := rfl

theorem selectedV667RightSite (F : SelectedV665Receiver a b)
    (s : Site) (X : SelectedV664Space) :
    (selectedV625Project s a b).map ((selectedV667Right F).hom.app X) =
      (selectedV624RightAt ((selectedV625Project s a b).obj (F.obj X))).hom := rfl

theorem selectedV667AssocRestrict (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) (H : SelectedV665Receiver c d)
    {s t : Site} (h : s ≤ t) :
    Functor.whiskerRight
      (Functor.whiskerRight (selectedV665Lift (selectedV667AssocLocal F G H))
        (selectedV625Project s a d)) (selectedV623Restrict h a d) =
    Functor.whiskerRight (selectedV665Lift (selectedV667AssocLocal F G H))
      (selectedV625Project t a d) :=
  selectedV665Restrict _ h

/-- A proposed replacement for the actual associator still has to meet
the genuine generator/flag criterion. -/
theorem selectedV667AssocObstruction (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) (H : SelectedV665Receiver c d)
    (η : SelectedV665Components
      (selectedV666Receiver (selectedV666Receiver F G) H)
      (selectedV666Receiver F (selectedV666Receiver G H)))
    (h : ¬ SelectedV665GeneratorNatural η) :
    ¬ ∃ α : selectedV666Receiver (selectedV666Receiver F G) H ⟶
      selectedV666Receiver F (selectedV666Receiver G H),
        ∀ x : Edge, α.app (selectedV664Project.obj x) = η x :=
  selectedV665Obstruction η h

#print axioms selectedV667Unit
#print axioms selectedV667Assoc
#print axioms selectedV667Left
#print axioms selectedV667Right
#print axioms selectedV667AssocLocal
#print axioms selectedV667LeftLocal
#print axioms selectedV667RightLocal
#print axioms selectedV667AssocLift
#print axioms selectedV667AssocInvLift
#print axioms selectedV667LeftLift
#print axioms selectedV667RightLift
#print axioms selectedV667Pentagon
#print axioms selectedV667Triangle
#print axioms selectedV667PentagonLift
#print axioms selectedV667TriangleLift
#print axioms selectedV667PentagonLocal
#print axioms selectedV667TriangleLocal
#print axioms selectedV667AssocSite
#print axioms selectedV667LeftSite
#print axioms selectedV667RightSite
#print axioms selectedV667AssocRestrict
#print axioms selectedV667AssocObstruction

end
end KUOS.Architecture.QiC60SharedEdgeV667
